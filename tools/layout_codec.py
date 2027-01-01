"""Pictures of things that are put together from tiles by a tilemap: the boxes around the
boards, the signs (ROUND, READY, GO...) and the TOTAL plate (standard library only).

When one was edited, its tiles and its tilemaps are made again."""
import collections
import struct

from graphics_codec import (CLEAR, FLIPS, MAGENTA, UNUSED, _turn, distance, pack, pack_words,
                            read_picture, shade, unpack, words)
from text_codec import TextError


class TileSet:
    """Collects tiles. Equal and mirrored ones are stored once."""
    def __init__(self, most, what):
        self.tiles, self.known, self.most, self.what = [], {}, most, what

    def add(self, tile, mirror=True):
        """Tilemap word (tile number and flips) for a list of 64 color numbers."""
        tile = tuple(tile)
        word = self.known.get(tile)
        if word is None or word >= 0x4000 and not mirror:
            word = len(self.tiles)
            self.tiles.append(tile)
            for flips in FLIPS:
                self.known.setdefault(_turn(tile, flips), word | flips)
            self.known[tile] = word
        return word

    def pack(self, bpp):
        if len(self.tiles) > self.most:
            raise TextError('too many different squares of 8x8 pixels for %s: %d, there is room '
                            'for %d. Equal and mirrored ones count once'
                            % (self.what, len(self.tiles), self.most))
        data = pack(self.tiles, bpp)
        return data + bytes(-len(data) % 32)


class Painter:
    """Finds color numbers for edited pixels. Counts the ones that had to be guessed."""
    def __init__(self, old, new):
        self.old, self.new, self.guessed = old, new, 0

    def _find(self, color, numbers):
        if color == CLEAR:
            return None, 0
        for table in (self.new, self.old):
            for n in numbers:
                if shade(table[n]) == color:
                    return n, 0
        return min(numbers, key=lambda n: distance(self.new[n], color)), 1

    def convert(self, was, now, tile, palettes):
        """(palette, 64 color numbers) for a square. was, now: its pixels, tile: its color
        numbers before. palettes: [(numbers of the palette, number of its color 0)], the one
        that the square had comes first."""
        best = None
        for i, (numbers, base) in enumerate(palettes):
            cache, values, misses = {}, [], 0
            for a, b, v in zip(was, now, tile):
                if a == b and not i:
                    values.append(v)
                    continue
                if b not in cache:
                    cache[b] = self._find(b, numbers)
                n, miss = cache[b]
                values.append(0 if n is None else n - base)
                misses += miss
            if best is None or misses < best[0]:
                best = misses, i, values
        self.guessed += best[0]
        return best[1], best[2]

    def notes(self):
        return ['%d pixels had a color that they cannot use, and got the nearest one'
                % self.guessed] if self.guessed else []


def square(rows, x, y):
    return [c for row in rows[y:y + 8] for c in row[x:x + 8]]


def put(rows, x, y, pixels):
    for i in range(8):
        rows[y + i][x:x + 8] = pixels[8 * i:8 * i + 8]


def draw_colors(rows, colors, x=0, y=0):
    for n, c in enumerate(colors):
        put(rows, x + 8 * n, y, [shade(c)] * 64)


def read_colors(before, after, colors, x=0, y=0):
    """The colors after an edit of their squares."""
    result = list(colors)
    for n in range(len(colors)):
        color = collections.Counter(square(after, x + 8 * n, y)).most_common(1)[0][0]
        if color != square(before, x + 8 * n, y)[0]:
            result[n] = MAGENTA if color == CLEAR else color
    return result


# ----------------------------------------------------------------------------
# boxes
# ----------------------------------------------------------------------------

class Box:
    """path: picture for one board. tiles, maps: (box, ceiling, pillars). two: (path, tilemap of
    the box) for two boards, which use the same tiles, or None."""
    def __init__(self, path, tiles, maps, colors, two=None):
        self.path, self.tiles, self.maps, self.colors = 'boxes/' + path, tiles, maps, colors
        self.two = two and ('boxes/' + two[0], two[1])
        # the game has less room for the tiles of the box and the pillars with two boards
        self.most = (56, 12, 6) if two else (80, 12, 10)


# backgrounds 14 and 15 use the boxes of 11 and 5
BOXES = [Box(path, tiles, maps, colors, *two) for path, tiles, maps, colors, *two in (
    ('frame00', ('868000', '8689F7', '8688CB'), ('86840B', '868B13', '868975'), '86888B',
     ('against_computer', '86864B')),
    ('frame01', ('86955B', '869CE8', '869B72'), ('8698F2', '869E7F', '869C66'), '869B32'),
    ('frame02', ('86AABC', '86B23F', '86B13D'), ('86AEBD', '86B2CD', '86B1BD'), '86B0FD'),
    ('frame03', ('86BD0A', '86C423', '86C342'), ('86C0C2', '86C4CC', '86C3A1'), '86C302'),
    ('frame04', ('86CF0F', '86D86A', '86D792'), ('86D2D2', '86D966', '86D7E8'), '86D752',
     ('two_players', '86D512')),
    ('frame05', ('86E39A', '86EA31', '86E989'), ('86E709', '86EADC', '86E9AF'), '86E949'),
    ('frame06', ('878000', '878644', '878596'), ('878316', '8786DF', '8785C2'), '878556'),
    ('frame07', ('8791E7', '879864', '8797BB'), ('87953B', '8798F2', '8797E2'), '87977B'),
    ('frame08', ('87A339', '87AB48', '87AA1A'), ('87A79A', '87ABBE', '87AAC6'), '87A9DA'),
    ('frame09', ('87B78D', '87BEAF', '87BDD3'), ('87BB53', '87BF70', '87BE2D'), '87BD93'),
    ('frame10', ('87CA68', '87D082', '87CFD4'), ('87CD54', '87D11D', '87D000'), '87CF94'),
    ('frame11', ('87DC1D', '87E2F1', '87E1F1'), ('87DF71', '87E3E2', '87E26F'), '87E1B1'),
    ('frame12', ('888000', '8886E1', '88860B'), ('88838B', '8887AA', '88865F'), '8885CB'),
    ('frame13', ('889350', '889B07', '8899DC'), ('88975C', '889BA1', '889A85'), '88999C'))]

MAP_SIZES = 0x240, 0x60, 0x22
BPP = 4, 8, 8
SCREEN = 16                             # where the screen starts below the squares of color
BOX_PICTURE = 256, SCREEN + 232
# tiles of the turning wheel, as offsets in the tilemap rows from the one above the floor
WHEEL = (0x04, 0x42, 0x44, 0x80, 0x82, 0x84, 0x0a, 0x0c, 0x4a, 0x4c, 0x4e, 0x8a, 0x8c, 0x8e)
WHEEL_PLACES = (0xd8,), (0xc8, 0xe8)    # for one board, and for two
PLATE = [0xd8 + 0x40 * y + 2 * x for y in range(3) for x in range(8)]   # TOTAL, two boards


def _box_cells(two):
    """[(kind: 0 box, 1 ceiling, 2 pillar, position in its tilemap, x, y, hidden)]"""
    covered = {(a + b) // 2 - 32 for a in WHEEL_PLACES[two] for b in WHEEL}
    if two:
        covered |= {a // 2 - 32 for a in PLATE}
    cells = [(0, n, 8 * n, 24, False) for n in range(32)]
    cells += [(0, 0x80 + n, n % 32 * 8, 168 + n // 32 * 8, n in covered) for n in range(0xa0)]
    cells += [(0, 0x20 + n, n % 32 * 8, 208 + n // 32 * 8, False) for n in range(0x60)]
    if not two:
        # the ceiling as it comes down: two rows that repeat, and the two at the lower end
        cells += [(1, n, 80 + n % 12 * 8, 56 + n // 12 * 8, False) for n in range(48)]
        cells += [(2, n, 72, 32 + 8 * n, False) for n in range(17)]
    return cells


def _box_data(box, data):
    """(tiles, tilemaps of the picture(s), 32 colors). tilemaps: [(box, ceiling, pillar)]"""
    tiles = [unpack(data.stream(name), bpp) for name, bpp in zip(box.tiles, BPP)]
    maps = [[words(data.plain(name, size)) for name, size in zip(box.maps, MAP_SIZES)]]
    if box.two:
        maps.append([words(data.plain(box.two[1], MAP_SIZES[0]))])
    return tiles, maps, words(data.plain(box.colors, 64))


def _box_square(tiles, kind, entry):
    """(64 color numbers, 64 numbers in the list of 32 colors or None) of a tilemap word"""
    if not entry & 0x3ff:
        return [0] * 64, [None] * 64
    tile = _turn(tiles[kind][(entry & 0x3ff) - 1], entry)
    first = -32 if kind else 16 * (entry >> 10 & 1)
    return tile, [first + v if v else None for v in tile]


def draw_box(box, data):
    """Rows of pixels of one or two pictures."""
    tiles, maps, colors = _box_data(box, data)
    result = []
    for two, tilemaps in enumerate(maps):
        rows = [[UNUSED] * BOX_PICTURE[0] for _ in range(BOX_PICTURE[1])]
        if not two:
            draw_colors(rows, colors)
        for kind, n, x, y, hidden in _box_cells(two):
            if not hidden:
                numbers = _box_square(tiles, kind, tilemaps[kind][n])[1]
                put(rows, x, SCREEN + y, [CLEAR if c is None else shade(colors[c])
                                          for c in numbers])
        result.append(rows)
    return result


def build_box(box, data, pngs, palettes):
    """({stream: tiles}, {address: data}, notes) for edited pictures"""
    before = draw_box(box, data)
    after = [read_picture(png, rows) for png, rows in zip(pngs, before)]
    if before == after:
        return {}, {}, []
    tiles, maps, old = _box_data(box, data)
    new = read_colors(before[0], after[0], old)
    plain = {}
    if new != old:
        plain[box.colors] = palettes[box.colors] = pack_words(new)
    painter = Painter(old, new)
    sets = [TileSet(most, what) for most, what in zip(
        box.most, ('the box and floor', 'the ceiling', 'the side pillars'))]
    changed = [False] * 3
    plans = []
    for two, tilemaps in enumerate(maps):
        for kind, n, x, y, hidden in _box_cells(two):
            entry = tilemaps[kind][n]
            tile = _box_square(tiles, kind, entry)[0]
            was, now = (square(r[two], x, SCREEN + y) for r in (before, after))
            palette = entry >> 10 & 1
            if not hidden and was != now:
                changed[kind] = True
                if kind:
                    _, tile = painter.convert(was, now, tile, [(range(32), -32)])
                else:
                    order = [palette, 1 - palette]
                    i, tile = painter.convert(was, now, tile, [
                        (range(16 * p + 1, 16 * p + 16), 16 * p) for p in order])
                    palette = order[i]
            # what the wheel or the plate always covers needs no tiles
            plans.append((two, kind, n, [0] * 64 if hidden else tile, palette))
    result = {}
    for kind in range(3):
        if not changed[kind]:
            continue
        for two, k, n, tile, palette in plans:
            if k == kind:
                blank = not any(tile)
                maps[two][kind][n] = 0 if blank else (
                    sets[kind].add(tile) + 1 | (0 if kind else palette << 10))
        result[box.tiles[kind]] = sets[kind].pack(BPP[kind])
        plain[box.maps[kind]] = pack_words(maps[0][kind])
        if box.two and not kind:
            plain[box.two[1]] = pack_words(maps[1][0])
    return result, plain, painter.notes()


# ----------------------------------------------------------------------------
# signs
# ----------------------------------------------------------------------------

SIGN_TILES, SIGN_MAPS, SIGN_COLORS = '828BB5', '828F2F', '829B63'
SIGN_WORDS = 1562
SIGN_MOST = 76
# (position in the tilemaps, width, height, x, y): a place for each sign in the picture
SIGNS = ((0x000, 12, 7, 232, 16), (0x0a8, 12, 7, 336, 16), (0x150, 24, 4, 232, 80),
         (0x210, 18, 7, 232, 120), (0x30c, 18, 7, 232, 184), (0x408, 18, 7, 232, 248),
         (0x504, 20, 2, 232, 312), (0x554, 12, 4, 232, 336), (0x5b4, 12, 4, 336, 336),
         (0x614, 28, 7, 0, 16), (0x79c, 28, 7, 0, 80), (0x924, 28, 7, 0, 144),
         (0xaac, 28, 7, 0, 208))
SIGN_PICTURE = 432, 368


def _sign_cells():
    for start, width, height, left, top in SIGNS:
        for i in range(width * height):
            yield start // 2 + i, left + i % width * 8, top + i // width * 8


def _sign_data(data):
    return (unpack(data.stream(SIGN_TILES), 2), words(data.plain(SIGN_MAPS, 2 * SIGN_WORDS)),
            words(data.plain(SIGN_COLORS, 8)))


def draw_signs(data):
    tiles, tilemap, colors = _sign_data(data)
    rows = [[UNUSED] * SIGN_PICTURE[0] for _ in range(SIGN_PICTURE[1])]
    draw_colors(rows, colors[1:])
    for n, x, y in _sign_cells():
        tile = _turn(tiles[(tilemap[n] & 0x3ff) - 1], tilemap[n])
        put(rows, x, y, [shade(colors[v]) if v else CLEAR for v in tile])
    return rows


def build_signs(data, png, palettes):
    before = draw_signs(data)
    after = read_picture(png, before)
    if before == after:
        return {}, {}, []
    tiles, tilemap, old = _sign_data(data)
    new = old[:1] + read_colors(before, after, old[1:])
    painter = Painter(old, new)
    tile_set = TileSet(SIGN_MOST, 'the signs')
    changed = False
    for n, x, y in _sign_cells():
        tile = _turn(tiles[(tilemap[n] & 0x3ff) - 1], tilemap[n])
        was, now = square(before, x, y), square(after, x, y)
        if was != now:
            changed = True
            _, tile = painter.convert(was, now, tile, [(range(1, 4), 0)])
        tilemap[n] = tile_set.add(tile) + 1
    plain = {SIGN_COLORS: pack_words(new)} if new != old else {}
    if not changed:
        return {}, plain, []
    plain[SIGN_MAPS] = pack_words(tilemap)
    return {SIGN_TILES: tile_set.pack(2)}, plain, painter.notes()


# ----------------------------------------------------------------------------
# TOTAL plate
# ----------------------------------------------------------------------------

PLATE_TILES, PLATE_MAP, DIGIT_MAP = '838000', '85F5F2', '85F622'
PLATE_COLORS = '8688AB'                 # second half of the colors of boxes/frame00.png
PLATE_MOST = 12                         # besides the 8 places of the digits
PLATE_LOADED, PLATE_ALL = 20, 32
PLATE_PICTURE = 96, 48
DIGIT_CELLS = (9, 10, 13, 14, 17, 18, 21, 22)


def _plate_data(data):
    return (unpack(data.stream(PLATE_TILES), 4), words(data.plain(PLATE_MAP, 48)),
            words(data.plain(DIGIT_MAP, 40)), words(data.plain(PLATE_COLORS, 32)))


def _plate_cells(plate, digits):
    """[(is it a digit, position in its tilemap, tilemap word, x, y)]"""
    cells = [(False, n, plate[n], n % 8 * 8, n // 8 * 8)
             for n in range(24) if n not in DIGIT_CELLS]
    return cells + [(True, n, digits[n], n % 10 * 9, 32 + n // 10 * 8) for n in range(20)]


def draw_plate(data):
    tiles, plate, digits, colors = _plate_data(data)
    rows = [[UNUSED] * PLATE_PICTURE[0] for _ in range(PLATE_PICTURE[1])]
    for _, _, entry, x, y in _plate_cells(plate, digits):
        tile = _turn(tiles[entry & 0x3ff], entry)
        put(rows, x, y, [shade(colors[v]) if v else CLEAR for v in tile])
    return rows


def build_plate(data, png, palettes):
    before = draw_plate(data)
    after = read_picture(png, before)
    if before == after:
        return {}, {}, []
    tiles, plate, digits, old = _plate_data(data)
    new = old
    if '86888B' in palettes:
        new = words(palettes['86888B'])[16:]
    painter = Painter(old, new)
    frame = TileSet(PLATE_MOST, 'the squares of the plate around the digits')
    halves = []
    for digit, n, entry, x, y in _plate_cells(plate, digits):
        tile = _turn(tiles[entry & 0x3ff], entry)
        was, now = square(before, x, y), square(after, x, y)
        if was != now:
            _, tile = painter.convert(was, now, tile, [(range(1, 16), 0)])
        if digit:
            halves.append(tuple(tile))
        else:
            plate[n] = frame.add(tile)
    frame.pack(4)
    # only the first 20 tiles are sent to the screen. 8 of them get the digits of the moment, so
    # what is in the ROM there is free for the pictures of digits
    result = frame.tiles + [(0,) * 64] * (PLATE_MOST - len(frame.tiles)) + halves
    for i, n in enumerate(DIGIT_CELLS):
        plate[n] = PLATE_MOST + i
    digits = [PLATE_MOST + n for n in range(20)]
    assert len(result) == PLATE_ALL
    return ({PLATE_TILES: pack(result, 4)},
            {PLATE_MAP: pack_words(plate), DIGIT_MAP: pack_words(digits)}, painter.notes())


# ----------------------------------------------------------------------------

def plain_items():
    """[(address, size)] of what is not compressed: tilemaps and colors."""
    result = [(SIGN_MAPS, 2 * SIGN_WORDS), (SIGN_COLORS, 8), (PLATE_MAP, 48), (DIGIT_MAP, 40)]
    for box in BOXES:
        result += list(zip(box.maps, MAP_SIZES)) + [(box.colors, 64)]
        if box.two:
            result.append((box.two[1], MAP_SIZES[0]))
    return result


def titles():
    """{stream: path of the picture it is in}"""
    result = {name: box.path for box in BOXES for name in box.tiles}
    result.update({SIGN_TILES: 'hud/signs', PLATE_TILES: 'hud/total'})
    return result


def paths():
    """[(paths of its pictures, function to draw, function to build)]. Draw takes the data and
    returns rows of pixels for each picture, build takes (data, PNG files, palettes)."""
    result = []
    for box in BOXES:
        names = [box.path] + ([box.two[0]] if box.two else [])
        result.append((names, lambda data, b=box: draw_box(b, data),
                       lambda data, pngs, palettes, b=box: build_box(b, data, pngs, palettes)))
    for name, draw, build in (('hud/signs', draw_signs, build_signs),
                              ('hud/total', draw_plate, build_plate)):
        result.append(([name], lambda data, f=draw: [f(data)],
                       lambda data, pngs, palettes, f=build: f(data, pngs[0], palettes)))
    return result
