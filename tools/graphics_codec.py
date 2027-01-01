"""Editable graphics: conversion between the ROM data and the pictures in
assets/graphics (standard library only).

Four kinds of pictures:
- sheets: tiles as they are stored, 16 to a row, in the colors the game uses
- sprites/arrow.png: the arrow in all its directions
- bubbles.png: one picture per bubble. The game stores each one four times,
  shifted by 0, 2, 4 and 6 pixels
- backgrounds: whole screens, cut into tiles again when they were edited
"""
import collections
import itertools
import json
import os
import struct

from gfx import _png, decompress
from text_codec import TextError, read_png

TOOLS = os.path.dirname(os.path.abspath(__file__))

# pixels of a picture are 15-bit colors, or one of these
CLEAR, UNUSED = -1, -2
MARKS = {CLEAR: (255, 0, 255), UNUSED: (110, 110, 110)}
MAGENTA = 0x7c1f            # CLEAR as a 15-bit color


def address(name):
    """Position in the ROM of an address written as in gfx_list.json."""
    value = int(name, 16)
    return (value >> 16 & 0x7f) * 0x8000 + (value & 0x7fff)


def words(data):
    return list(struct.unpack('<%dH' % (len(data) // 2), data))


def pack_words(values):
    return struct.pack('<%dH' % len(values), *values)


def streams():
    """{address: entry} of the compressed tiles in gfx_list.json."""
    with open(os.path.join(TOOLS, 'gfx_list.json')) as f:
        return {i['address']: i for i in json.load(f) if i.get('type', 'tiles') == 'tiles'}


# ----------------------------------------------------------------------------
# pictures
# ----------------------------------------------------------------------------

def picture(rows):
    """PNG file of rows of pixels."""
    cache = dict(MARKS)
    for row in rows:
        for c in row:
            if c not in cache:
                cache[c] = tuple((c >> s & 31) * 255 // 31 for s in (0, 5, 10))
    return _png(len(rows[0]), len(rows), [b''.join(bytes(cache[c]) for c in row) for row in rows])


def read_picture(png, rows):
    """The pixels of an edited picture that was like `rows` before."""
    width, height, image = read_png(png)
    if (width, height) != (len(rows[0]), len(rows)):
        raise TextError('the picture must stay %dx%d pixels' % (len(rows[0]), len(rows)))
    cache = {}
    for row in image:
        for rgba in row:
            if rgba not in cache:
                r, g, b = ((v * 31 + 127) // 255 for v in rgba[:3])
                cache[rgba] = r | g << 5 | b << 10
                if rgba[3] < 128 or cache[rgba] == MAGENTA:
                    cache[rgba] = CLEAR
    return [[UNUSED if was == UNUSED else cache[rgba] for was, rgba in zip(line, row)]
            for line, row in zip(rows, image)]


def shade(color):
    """A color of the game as a pixel. Its own magenta, which nothing visible uses, is CLEAR."""
    color &= 0x7fff
    return CLEAR if color == MAGENTA else color


def distance(a, b):
    return sum(((a >> s & 31) - (b >> s & 31)) ** 2 for s in (0, 5, 10))


def unpack(data, bpp):
    """Tiles as lists of 64 color numbers."""
    size, result = 8 * bpp, []
    for start in range(0, len(data), size):
        tile = []
        for y in range(8):
            planes = [data[start + 16 * (p // 2) + 2 * y + (p & 1)] for p in range(bpp)]
            tile += [sum((plane >> x & 1) << p for p, plane in enumerate(planes))
                     for x in range(7, -1, -1)]
        result.append(tile)
    return result


def pack(tiles, bpp):
    out = bytearray()
    for tile in tiles:
        for pair in range(0, bpp, 2):
            for y in range(8):
                for p in (pair, pair + 1):
                    out.append(sum((v >> p & 1) << (7 - x)
                                   for x, v in enumerate(tile[8 * y:8 * y + 8])))
    return bytes(out)


class Colors:
    """Finds the color number for a pixel of an edited picture."""
    def __init__(self, old, new, numbers):
        self.old, self.new = old, new       # {color number: color}, before and after
        self.numbers = numbers              # the ones that new pixels can use
        self.cache, self.guessed = {}, 0

    def find(self, color):
        if color not in self.cache:
            for table in (self.new, self.old):
                exact = [n for n in self.numbers if table[n] & 0x7fff == color]
                if exact:
                    self.cache[color] = exact[0], 0
                    break
            else:
                best = min(self.numbers, key=lambda n: distance(self.new[n], color))
                self.cache[color] = best, 1
        number, guess = self.cache[color]
        self.guessed += guess
        return number


# ----------------------------------------------------------------------------
# sheets
# ----------------------------------------------------------------------------

class Zone:
    """Tiles of one sheet. name: address in gfx_list.json, or of plain data if size is given.
    palette: per tile, the number of its first color in the sheet's list of colors."""
    def __init__(self, name, bpp=4, size=None, palette=None):
        self.name, self.bpp, self.size, self.palette = name, bpp, size, palette
        # the 256-color tiles of the boxes use colors 32-63
        self.low, self.colors = (32, 32) if bpp == 8 else (0, 1 << bpp)

    def first(self, tile):
        return self.palette[tile] if self.palette else 0


class Sheet:
    """colors: [(address, count)] shown as squares on top. They can be changed there, unless
    `owner` names the picture that has them."""
    def __init__(self, path, zones, colors=(), owner=None):
        self.path, self.zones, self.colors, self.owner = path, zones, colors, owner


def box_palettes(data, boxmap):
    """Palette of each tile of a box, from its tilemap: {tile: first color}."""
    result = collections.defaultdict(int)
    for entry in words(data.plain(boxmap, 0x240)):
        if entry:
            result[(entry & 0x3ff) - 1] = 16 * ((entry + 0x895 >> 10 & 7) - 2)
    return result


SPRITE_COLORS = [(a, 16) for a in ('88F7B9', '88F7D9', '88F7F9', '88F819',
                                   '82D37F', '82D39F', '83FBDE', '82D3BF')]
# palette of each row of tiles in the common sprite sheet, as seen while the game runs.
# many sprites come in several colors, this is one of them. Bob (6) is drawn like Bub (5)
SPRITE_PALETTES = '''
5555555555555555 4444444444444433 1144334444444433 5555555555555555 5555555555555555
5555555555555555 5555555555555555 5555555555555555 5555555555555555 5555555555555555
1111111111111111 1111111111111111 1111111100000000 1111111100000000 1111111122222222
1111111122222222 3333333300001111 3333333300001111 2222333333555555 2222333333555555
5555555555555555 5555555555555555 5555552222222222 5555552222222222 7777777777777777
7777777777777777 7777777777111122 7777777777111122 2222112222222222 2222112222222222
2222222222222222 2222222222222222'''.replace('\n', '').replace(' ', '')

OPPONENTS = (('849136', '849CB9'), ('849CD9', '84A7CA'), ('84A7EA', '84AE1E'),
             ('84AE3E', '84B9B9'), ('84B9D9', '84C5B7'), ('84C5D7', '84D2CF'),
             ('84D2EF', '84DF24'), ('84DF44', '84EB47'), ('84EB67', '84F183'),
             ('84F1A3', '84F898'))

# per background: tiles of the box, its tilemap, 256-color tiles of the ceiling and of
# the side pillars, 32 colors. backgrounds 14 and 15 use the boxes of 11 and 5
BOXES = (('868000', '86840B', '8689F7', '8688CB', '86888B'),
         ('86955B', '8698F2', '869CE8', '869B72', '869B32'),
         ('86AABC', '86AEBD', '86B23F', '86B13D', '86B0FD'),
         ('86BD0A', '86C0C2', '86C423', '86C342', '86C302'),
         ('86CF0F', '86D2D2', '86D86A', '86D792', '86D752'),
         ('86E39A', '86E709', '86EA31', '86E989', '86E949'),
         ('878000', '878316', '878644', '878596', '878556'),
         ('8791E7', '87953B', '879864', '8797BB', '87977B'),
         ('87A339', '87A79A', '87AB48', '87AA1A', '87A9DA'),
         ('87B78D', '87BB53', '87BEAF', '87BDD3', '87BD93'),
         ('87CA68', '87CD54', '87D082', '87CFD4', '87CF94'),
         ('87DC1D', '87DF71', '87E2F1', '87E1F1', '87E1B1'),
         ('888000', '88838B', '8886E1', '88860B', '8885CB'),
         ('889350', '88975C', '889B07', '8899DC', '88999C'))

# the rest, in gray, because their colors are not known per tile
OTHERS = {'829B6B': 'result_letters', '82A1BF': 'draw_letters', '82D645': 'tutorial_lever',
          '898000': 'intro_picture', '89CA5D': 'title_two_tiles', '89CAB1': 'title_dragons',
          '8A8000': 'ending_art', '8ADFAD': 'stars', '8D8000': 'portraits',
          '8DD968': 'ending_sprites', '8DED7D': 'small_font', '8DF323': 'versus_letters',
          '8DF4A8': 'continue_letters', '8E8000': 'menu_boxes', '8EA253': 'curtain',
          '8EB7AC': 'night_house'}


def sheets(data):
    result = [
        Sheet('sprites/common', [Zone('82A634', palette=[16 * int(c) for c in SPRITE_PALETTES])],
              SPRITE_COLORS),
        Sheet('sprites/bub_results', [Zone('848A31')], [('82D39F', 16)], 'sprites/common'),
        Sheet('sprites/super_drunk', [Zone('82F339')], [('82FE1C', 32), ('82FE5C', 16)]),
        Sheet('boxes/launcher', [Zone('8389A2', size=0x660, palette=[16] * 51)],
              [('86888B', 32)], 'boxes/box00'),
    ]
    for n, (art, colors) in enumerate(OPPONENTS, 1):
        result.append(Sheet('sprites/opponent%02d' % n, [Zone(art)], [(colors, 16)]))
    for n, (box, boxmap, ceiling, pillars, colors) in enumerate(BOXES):
        result.append(Sheet('boxes/box%02d' % n,
                            [Zone(box, palette=box_palettes(data, boxmap)),
                             Zone(ceiling, 8), Zone(pillars, 8)], [(colors, 32)]))
    for name, title in OTHERS.items():
        result.append(Sheet('other/' + title, [Zone(name)]))
    return result


def _layout(sheet, tiles):
    """Top pixel row of the tiles of each zone, and the height of the picture."""
    top = sum(8 * ((count + 15) // 16) for _, count in sheet.colors)
    tops = []
    for zone in tiles:
        top += 8 if top else 0
        tops.append(top)
        top += 8 * ((len(zone) + 15) // 16)
    return tops, top


def _squares(sheet):
    """(number of the color, x, y) of the squares on top."""
    number, top = 0, 0
    for _, count in sheet.colors:
        for n in range(count):
            yield number + n, n % 16 * 8, top + n // 16 * 8
        number, top = number + count, top + (count + 15) // 16 * 8


def _sheet_colors(sheet, read):
    if not sheet.colors:
        return [0x421 * (31 * n // 15) for n in range(16)]
    return [c for name, count in sheet.colors for c in words(read(name, 2 * count))]


def _sheet_tiles(sheet, data):
    return [unpack(data.plain(z.name, z.size) if z.size else data.stream(z.name), z.bpp)
            for z in sheet.zones]


def draw_sheet(sheet, data):
    """Pixels of a sheet with the original graphics."""
    colors, tiles = _sheet_colors(sheet, data.plain), _sheet_tiles(sheet, data)
    tops, height = _layout(sheet, tiles)
    rows = [[UNUSED] * 128 for _ in range(height)]
    for number, x, y in _squares(sheet):
        for line in rows[y:y + 8]:
            line[x:x + 8] = [shade(colors[number])] * 8
    for zone, top, art in zip(sheet.zones, tops, tiles):
        for t, tile in enumerate(art):
            first, x, y = zone.first(t) - zone.low, t % 16 * 8, top + t // 16 * 8
            for line in range(8):
                rows[y + line][x:x + 8] = [shade(colors[first + v]) if v else CLEAR
                                           for v in tile[8 * line:8 * line + 8]]
    return rows


def build_sheet(sheet, data, png, palettes):
    """({address: tiles}, notes) for an edited sheet, only with what has changed. New colors
    are added to `palettes` by address."""
    before = draw_sheet(sheet, data)
    after = read_picture(png, before)
    if after == before:
        return {}, []
    old = _sheet_colors(sheet, data.plain)
    new = list(old)
    for number, x, y in _squares(sheet):
        cell = [c for line in after[y:y + 8] for c in line[x:x + 8]]
        color = collections.Counter(cell).most_common(1)[0][0]
        if color != shade(old[number]):
            if sheet.owner:
                raise TextError('change these colors in %s.png instead' % sheet.owner)
            new[number] = MAGENTA if color == CLEAR else color
    if sheet.owner:
        new = _sheet_colors(sheet, lambda name, size: palettes.get(name, data.plain(name, size)))
    elif new != old:
        number = 0
        for name, count in sheet.colors:
            if new[number:number + count] != old[number:number + count]:
                palettes[name] = pack_words(new[number:number + count])
            number += count

    result, guessed = {}, 0
    tiles = _sheet_tiles(sheet, data)
    for zone, top, art in zip(sheet.zones, _layout(sheet, tiles)[0], tiles):
        finders, changed = {}, False
        for t, tile in enumerate(art):
            x, y = t % 16 * 8, top + t // 16 * 8
            was = [c for line in before[y:y + 8] for c in line[x:x + 8]]
            now = [c for line in after[y:y + 8] for c in line[x:x + 8]]
            if was == now:
                continue
            first = zone.first(t)
            if first not in finders:
                numbers = range(zone.low or 1, zone.low + zone.colors)
                finders[first] = Colors({n: old[first + n - zone.low] for n in numbers},
                                        {n: new[first + n - zone.low] for n in numbers}, numbers)
            for i in range(64):
                if now[i] != was[i]:
                    tile[i] = 0 if now[i] == CLEAR else finders[first].find(now[i])
            changed = True
        guessed += sum(f.guessed for f in finders.values())
        if changed:
            result[zone.name] = pack(art, zone.bpp)
    notes = ['%d pixels had a color that their tile cannot use, and got the nearest one'
             % guessed] if guessed else []
    return result, notes


# ----------------------------------------------------------------------------
# bubbles on the board
# ----------------------------------------------------------------------------

BALLS, BALL_SIZE = '88A8B9', 1536       # per cell value
BALL_COUNT = 12
MASK = '8383A2'                         # 0 = part of the bubble
BALL_COLORS = SPRITE_COLORS[:4]         # colors 128-191
BOSS_COLORS = '88F8B9'                  # colors 64-79 for value 12, with Super Drunk's health full
SHIFTS = (0, 2, 4, 6)
BALL_W, BALL_H = 12, 14                 # the board has no room for bigger ones


def _ball_tables(read):
    """{color number: color} for bubbles 1-11, and for 12."""
    normal = [c for name, _ in BALL_COLORS for c in words(read(name, 32))]
    return (dict(enumerate(normal, 128)), dict(enumerate(words(read(BOSS_COLORS, 32)), 64)))


def _ball_pixels(data):
    """12x14 color numbers of each bubble, from the image that is not shifted."""
    result = []
    for value in range(1, BALL_COUNT + 1):
        start = BALL_SIZE * value
        art = unpack(data.plain(BALLS, BALL_SIZE * (BALL_COUNT + 1))[start:start + 256], 8)
        result.append([art[x // 8 * 2 + y // 8][y % 8 * 8 + x % 8]
                       for y in range(BALL_H) for x in range(BALL_W)])
    return result


def draw_bubbles(data):
    tables = _ball_tables(data.plain)
    rows = [[UNUSED] * ((BALL_W + 1) * BALL_COUNT + 1) for _ in range(BALL_H + 2)]
    for n, pixels in enumerate(_ball_pixels(data)):
        table = tables[n == BALL_COUNT - 1]
        left = 1 + (BALL_W + 1) * n
        for y in range(BALL_H):
            rows[1 + y][left:left + BALL_W] = [
                shade(table[v]) if v else CLEAR for v in pixels[BALL_W * y:BALL_W * (y + 1)]]
    return rows


def _shifted(pixels, shift):
    """A bubble moved to the right in 24x16 pixels, as 8-bit tiles in the game's order."""
    tiles = [[0] * 64 for _ in range(6)]
    for i, v in enumerate(pixels):
        x, y = i % BALL_W + shift, i // BALL_W
        tiles[x // 8 * 2 + y // 8][y % 8 * 8 + x % 8] = v
    return tiles


def build_bubbles(data, png, palettes):
    """({address: data}, notes)"""
    before = draw_bubbles(data)
    after = read_picture(png, before)
    if after == before:
        return {}, []
    old = _ball_tables(data.plain)
    new = _ball_tables(lambda name, size: palettes.get(name, data.plain(name, size)))
    shapes, guessed = [], 0
    out = bytearray(data.plain(BALLS, BALL_SIZE * (BALL_COUNT + 1)))
    for n, pixels in enumerate(_ball_pixels(data)):
        kind = n == BALL_COUNT - 1
        finder = Colors(old[kind], new[kind], [v for v in old[kind] if v % 16])
        for i in range(BALL_W * BALL_H):
            x, y = 1 + (BALL_W + 1) * n + i % BALL_W, 1 + i // BALL_W
            if after[y][x] != before[y][x]:
                pixels[i] = 0 if after[y][x] == CLEAR else finder.find(after[y][x])
        guessed += finder.guessed
        shapes.append(tuple(v != 0 for v in pixels))
        out[BALL_SIZE * (n + 1):BALL_SIZE * (n + 2)] = b''.join(
            pack(_shifted(pixels, s), 8) for s in SHIFTS)
    usual = collections.Counter(shapes).most_common(1)[0][0]
    odd = [n + 1 for n, shape in enumerate(shapes) if shape != usual]
    if odd:
        raise TextError('all bubbles must have the same outline, and %s differ from the others '
                        '(the game has one outline for all)' % ', '.join(map(str, odd)))
    mask = b''.join(pack([[0 if v else 255 for v in tile] for tile in _shifted(shapes[0], s)], 8)
                    for s in SHIFTS)
    notes = ['%d pixels had a color that bubbles cannot use, and got the nearest one'
             % guessed] if guessed else []
    return {BALLS: bytes(out), MASK: mask}, notes


# ----------------------------------------------------------------------------
# arrow of the launcher
# ----------------------------------------------------------------------------

ARROW, ARROW_FRAMES, ARROW_TILES = '8392C2', 64, 11
ARROW_OFFSETS, ARROW_POSITIONS = '80AC5A', '80AD5A'
ARROW_COLORS = '82D37F'
ARROW_CELL = 65                         # 64 pixels and a line
ARROW_LEFT, ARROW_TOP = 100, 147        # screen position of a cell


def _arrow_spots(data):
    """Per frame, straight up first: the picture position and the number of its 11 tiles.
    The ones that come first are in front."""
    offsets = words(data.plain(ARROW_OFFSETS, 2 * ARROW_FRAMES))
    places = words(data.plain(ARROW_POSITIONS, 22 * ARROW_FRAMES))
    result = []
    for n in range(ARROW_FRAMES):
        index = ARROW_FRAMES - 1 - n
        spots = []
        for i in range(ARROW_TILES):
            place = (places[ARROW_TILES * index + i] + 0x9158) & 0xffff
            # the launcher is at about (128, 166) on the screen
            spots.append((1 + n % 8 * ARROW_CELL + (place & 0xff) - ARROW_LEFT,
                          1 + n // 8 * ARROW_CELL + (place >> 8) - ARROW_TOP,
                          offsets[index] // 32 + i))
        result.append(spots)
    return result


def _draw_arrow(data, tiles):
    colors = words(data.plain(ARROW_COLORS, 32))
    size = 8 * ARROW_CELL + 1
    rows = [[UNUSED] * size for _ in range(size)]
    for spots in _arrow_spots(data):
        for left, top, number in reversed(spots):
            for i, v in enumerate(tiles[number]):
                x, y = left + i % 8, top + i // 8
                if v:
                    rows[y][x] = shade(colors[v])
                elif rows[y][x] == UNUSED:
                    rows[y][x] = CLEAR
    return rows


def draw_arrow(data):
    return _draw_arrow(data, unpack(data.plain(ARROW, 0x5800), 4))


def build_arrow(data, png, palettes):
    """({address: tiles}, notes)"""
    before = draw_arrow(data)
    after = read_picture(png, before)
    if after == before:
        return {}, []
    old = words(data.plain(ARROW_COLORS, 32))
    new = words(palettes.get(ARROW_COLORS, data.plain(ARROW_COLORS, 32)))
    finder = Colors(old, new, range(1, 16))
    tiles = unpack(data.plain(ARROW, 0x5800), 4)
    for spots in _arrow_spots(data):
        done = set()
        for left, top, number in spots:
            for i in range(64):
                x, y = left + i % 8, top + i // 8
                if after[y][x] != before[y][x]:
                    # the tile in front gets the pixel, the ones behind it become clear
                    tiles[number][i] = (0 if after[y][x] == CLEAR or (x, y) in done
                                        else finder.find(after[y][x]))
                    done.add((x, y))
    notes = ['%d pixels had a color that the arrow cannot use, and got the nearest one'
             % finder.guessed] if finder.guessed else []
    return {ARROW: pack(tiles, 4)}, notes


# ----------------------------------------------------------------------------
# backgrounds
# ----------------------------------------------------------------------------

class Background:
    """rows: of the tilemap, 32 for the ones that move. palettes: how many of 4 colors the
    picture can use. Palette 7 belongs to the game, and some have less data."""
    def __init__(self, path, tiles, tilemap, colors, rows=28, palettes=7, count=32, most=112):
        self.path, self.tiles, self.tilemap, self.colors = path, tiles, tilemap, colors
        self.rows, self.palettes, self.count, self.most = rows, palettes, count, most


# the endings show 1 and 2 too, and have room for 73 tiles and for fewer palettes
BACKGROUNDS = [Background('backgrounds/' + name, *rest, **limits) for name, rest, limits in (
    ('bg00', ('868BD3', '868E33', '869533'), dict(palettes=5, count=20)),
    ('bg01', ('869F3F', '86A294', '86AA94'), dict(palettes=5, count=20, rows=32, most=73)),
    ('bg02', ('86B38D', '86B4CA', '86BCCA'), dict(palettes=6, rows=32, most=73)),
    ('bg03', ('86C58C', '86C7CF', '86CECF'), {}),
    ('bg04', ('86DA26', '86DC5A', '86E35A'), {}),
    ('bg05', ('86EB9C', '86ECD9', '86F3D9'), {}),
    ('bg06', ('87879F', '878AA7', '8791A7'), {}),
    ('bg07', ('8799B2', '879BF9', '87A2F9'), {}),
    ('bg08', ('87AC7E', '87B04D', '87B74D'), {}),
    ('bg09', ('87C030', '87C328', '87CA28'), {}),
    ('bg10', ('87D1DD', '87D4DD', '87DBDD'), {}),
    ('bg11', ('87E4A2', '87E90E', '87F00E'), {}),
    ('bg12', ('88886A', '888B10', '889310'), dict(rows=32)),
    ('bg13', ('889C61', '88A179', '88A879'), {}),
    ('bg14', ('87F04E', '87F317', '87FA17'), {}),
    ('bg15', ('848000', '848311', '848A11'), dict(palettes=4, count=16)),
    ('two_boards', ('828000', '828495', '828B95'), dict(most=84)))]
FLIPS = (0, 0x4000, 0x8000, 0xc000)


def _turn(tile, flips):
    rows = [tile[n:n + 8] for n in range(0, 64, 8)]
    if flips & 0x8000:
        rows.reverse()
    return tuple(v for row in rows for v in (row[::-1] if flips & 0x4000 else row))


def _background(background, data):
    return (unpack(data.stream(background.tiles), 2),
            words(data.plain(background.tilemap, 64 * background.rows)),
            words(data.plain(background.colors, 2 * background.count)))


def draw_background(background, data):
    tiles, entries, colors = _background(background, data)
    rows = [[colors[0] & 0x7fff] * 256 for _ in range(8 * background.rows)]
    for n, entry in enumerate(entries):
        if entry & 0x3ff:
            tile = _turn(tiles[(entry & 0x3ff) - 1], entry)
            first, x, y = entry >> 10 & 7, n % 32 * 8, n // 32 * 8
            for i, v in enumerate(tile):
                if v:
                    rows[y + i // 8][x + i % 8] = colors[4 * first + v] & 0x7fff
    return rows


def _fill(palettes, groups):
    """Place groups of up to 3 colors in palettes of 3, given as sets that may already have
    colors. Returns the palettes, or None."""
    groups = [g for g in groups if not any(g < h for h in groups)]
    groups.sort(key=lambda g: (-len(g), sorted(g)))
    tries = [20000]

    def place(todo, now):
        todo = [g for g in todo if not any(g <= p for p in now)]
        if not todo:
            return now
        tries[0] -= 1
        if tries[0] < 0:
            return None
        # the group with the fewest places first
        best = None
        for g in todo:
            fits = [n for n, p in enumerate(now) if len(g | p) <= 3]
            if not fits:
                return None
            if best is None or len(fits) < len(best[1]):
                best = g, fits
        g, fits = best
        seen = set()
        for n in sorted(fits, key=lambda n: len(g - now[n]) - len(g & now[n])):
            if now[n] in seen:          # several empty palettes are the same choice
                continue
            seen.add(now[n])
            result = place([h for h in todo if h != g],
                           now[:n] + [now[n] | g] + now[n + 1:])
            if result or tries[0] < 0:
                return result
        return None

    return place(groups, list(palettes))


def _brightness(c):
    return 3 * (c & 31) + 6 * (c >> 5 & 31) + (c >> 10 & 31)


def _number_colors(fixed, filled, squares):
    """[{1-3: color}] for the palettes. `fixed` has the numbers that must stay. The other colors
    get the numbers that let the most squares of different palettes share their tile.
    squares: {64 colors: the set of them without the background color}"""
    homes = [[] for _ in filled]
    for pixels, group in squares.items():
        homes[next(n for n, p in enumerate(filled) if group <= p)].append(pixels)

    def shapes(number, palette):
        numbers = {c: v for v, c in palette.items()}
        result = set()
        for pixels in homes[number]:
            tile = tuple(numbers.get(c, 0) for c in pixels)
            result.add(min(_turn(tile, flips) for flips in FLIPS))
        return result

    choices, palettes = [], []
    for have, want in zip(fixed, filled):
        colors = sorted((c for c in want if c >= 0 and c not in have.values()), key=_brightness)
        places = [v for v in (1, 2, 3) if v not in have]
        choices.append([{**have, **dict(zip(order, colors))}
                        for order in itertools.permutations(places, len(colors))])
        palettes.append(choices[-1][0])
    drawn = [[shapes(n, palette) for palette in options] for n, options in enumerate(choices)]
    now = [options[0] for options in drawn]
    for _ in range(4):
        before = list(now)
        for n in sorted(range(len(now)), key=lambda n: -len(homes[n])):
            others = set().union(*(now[:n] + now[n + 1:]))
            best = max(range(len(drawn[n])), key=lambda i: len(drawn[n][i] & others))
            if len(drawn[n][best] & others) > len(now[n] & others):
                now[n], palettes[n] = drawn[n][best], choices[n][best]
        if now == before:
            break
    return palettes


def build_background(background, data, png):
    """(tiles, tilemap, colors) for an edited picture, or None if it was not edited."""
    before = draw_background(background, data)
    after = read_picture(png, before)
    if after == before:
        return None
    tiles, entries, colors = _background(background, data)
    colors = [c & 0x7fff for c in colors]

    def cell(rows, n):
        x, y = n % 32 * 8, n // 32 * 8
        return tuple(c for row in rows[y:y + 8] for c in row[x:x + 8])

    cells = [cell(after, n) for n in range(len(entries))]
    if any(CLEAR in c for c in set(cells)):
        raise TextError('a background cannot have transparent (or magenta) pixels')
    same = [c == cell(before, n) for n, c in enumerate(cells)]
    used = {c: frozenset(c) for c in set(cells)}

    # the color behind everything is part of every palette
    common = [c for c, _ in collections.Counter(
        color for group in used.values() for color in group).most_common(8)]
    backs = [colors[0]] + [c for c in common if c != colors[0]]
    backs = [c for c in backs if all(len(g - {c}) <= 3 for g in used.values())]
    if not backs:
        bad = [n for n, c in enumerate(cells) if len(used[c] - {colors[0]}) > 3]
        places = ', '.join('(%d, %d)' % (n % 32 * 8, n // 32 * 8) for n in bad[:6])
        raise TextError('squares of 8x8 pixels with too many colors: %d, at %s%s. A square can '
                        'use 3 and the background color'
                        % (len(bad), places, ' and more' if len(bad) > 6 else ''))

    for back in backs:
        # first keep the colors that the unchanged parts use, then start over
        kept = [{} for _ in range(background.palettes)]
        if back == colors[0]:
            for entry, unchanged in zip(entries, same):
                if unchanged and entry & 0x3ff:
                    palette = entry >> 10 & 7
                    for v in set(tiles[(entry & 0x3ff) - 1]) - {0}:
                        kept[palette][v] = colors[4 * palette + v]
        for fixed in ([kept, [{}] * len(kept)] if any(kept) else [kept]):
            keep = any(fixed)
            # an unchanged square can be drawn with colors its palette has twice
            groups = {used[c] - {back} for c, s in zip(cells, same) if not (keep and s)}
            sets = [frozenset(f.values()) if len(f) == len(set(f.values()))
                    else frozenset(list(f.values()) + [-1 - n for n in range(len(f) - len(
                        set(f.values())))]) for f in fixed]
            filled = _fill(sets, groups - {frozenset()})
            if filled:
                break
        if filled:
            break
    else:
        raise TextError('the picture needs more than %d palettes. Each 8x8 square uses one '
                        'palette: 3 colors and the background color. Use fewer combinations '
                        'of colors' % background.palettes)

    squares = {c: used[c] - {back} for c in used if used[c] != {back}}
    palettes = _number_colors(fixed, filled, squares)

    result, known, new_map = [], {}, []

    def add(tile):
        number = len(result)
        result.append(tile)
        for flips in FLIPS:
            known.setdefault(_turn(tile, flips), (number + 1) | flips)

    plan = [None] * len(cells)
    for n, entry in enumerate(entries):
        if keep and same[n]:
            tile = tuple(tiles[(entry & 0x3ff) - 1]) if entry & 0x3ff else None
            plan[n] = tile and (_turn(tile, entry), entry & 0x1c00)
            if tile and tile not in known:
                add(tile)
    for n, pixels in enumerate(cells):
        if plan[n] is None and used[pixels] != {back}:
            options = []
            for p, palette in enumerate(palettes):
                if used[pixels] - {back} <= set(palette.values()):
                    number = {c: v for v, c in palette.items()}
                    number[back] = 0
                    options.append((tuple(number[c] for c in pixels), p << 10))
            plan[n] = next((o for o in options if o[0] in known), options[0])
            if plan[n][0] not in known:
                add(plan[n][0])
        new_map.append(known[plan[n][0]] | plan[n][1] if plan[n] else 0)
    if len(result) > background.most:
        raise TextError('the picture needs %d different squares of 8x8 pixels, there is room '
                        'for %d. Equal and mirrored ones count once'
                        % (len(result), background.most))
    new_colors = words(data.plain(background.colors, 2 * background.count))
    if back != colors[0]:
        new_colors[0] = back
    for p, palette in enumerate(palettes):
        for v, c in palette.items():
            if colors[4 * p + v] != c:
                new_colors[4 * p + v] = c
    art = pack(result, 2)
    return art + bytes(-len(art) % 32), pack_words(new_map), pack_words(new_colors)


# ----------------------------------------------------------------------------
# data
# ----------------------------------------------------------------------------

class RomData:
    """The original graphics, from a ROM."""
    def __init__(self, rom):
        self.rom = rom

    def plain(self, name, size):
        return self.rom[address(name):address(name) + size]

    def stream(self, name):
        return decompress(self.rom[address(name):address(name) + 0x8000])


def pictures(data):
    """(path, PNG) of every picture to edit."""
    for background in BACKGROUNDS:
        yield background.path, picture(draw_background(background, data))
    for sheet in sheets(data):
        yield sheet.path, picture(draw_sheet(sheet, data))
    yield 'sprites/arrow', picture(draw_arrow(data))
    yield 'bubbles', picture(draw_bubbles(data))
