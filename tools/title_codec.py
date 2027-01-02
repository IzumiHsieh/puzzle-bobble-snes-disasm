"""The title logo, its background and the English lines of the title screen as editable files
(standard library only).

The logo is a 20x16 tilemap ($8E9FB3) over 4-bit tiles ($8E83B6) with one
palette of 16 colors ($8EA233), color 0 being transparent.

The background has two tilemaps of 32x32 ($8AE09F), shown in turn, over 4-bit tiles ($8ADFAD)
with two palettes of 16 colors ($8AF09F). Its picture has one above the other.
"""
import re
import struct
import zlib

from text_codec import read_png

WIDTH, HEIGHT = 160, 128
TILES = 245                     # as many as fit in video memory
CLEAR = (255, 0, 255)           # marks transparency in the picture
ROWS, COLUMNS = 28, 32          # of the screen
INTRO_COLOR = 0x4A54
BACK_SIZE = 256, 512            # two pictures of 256x256
BACK_FIRST = 246                # number of its first tile in video memory, after the logo
BACK_TILES = 266                # as many as fit before the letters


class TitleError(Exception):
    pass


def _rgb(color):
    return tuple(((v := color >> s & 31) << 3) | (v >> 2) for s in (0, 5, 10))


def _word(color):
    return color[0] >> 3 | color[1] >> 3 << 5 | color[2] >> 3 << 10


def _flip(tile, x, y):
    return bytes(tile[8 * (7 - r if y else r) + (7 - c if x else c)]
                 for r in range(8) for c in range(8))


def render(art, tilemap, width=WIDTH, height=HEIGHT, first=1):
    """The picture as color numbers, one byte per pixel. Those of the second palette are 16 higher.
    first: number of the first tile"""
    pixels = [bytearray(width) for _ in range(height)]
    columns = width // 8
    for i, entry in enumerate(struct.unpack('<%dH' % (len(tilemap) // 2), tilemap)):
        number = (entry & 0x3FF) - first
        if number < 0:
            continue
        high = entry >> 6 & 0x10
        data = art[32 * number:32 * number + 32]
        tile = bytes(sum((data[2 * r + (p & 1) + (16 if p > 1 else 0)] >> (7 - c) & 1) << p
                         for p in range(4)) for r in range(8) for c in range(8))
        tile = _flip(tile, entry & 0x4000, entry & 0x8000)
        for r in range(8):
            x, y = i % columns * 8, i // columns * 8
            pixels[y + r][x:x + 8] = bytes(c and c + high for c in tile[8 * r:8 * r + 8])
    return pixels


def _png(pixels, palette):
    """PNG of color numbers. Number 0 is transparent."""
    def chunk(kind, body):
        return (struct.pack('>I', len(body)) + kind + body
                + struct.pack('>I', zlib.crc32(kind + body)))
    colors = [CLEAR] + [_rgb(c) for c in struct.unpack('<%dH' % (len(palette) // 2), palette)[1:]]
    rows = b''.join(b'\0' + bytes(r) for r in pixels)
    return (b'\x89PNG\r\n\x1a\n'
            + chunk(b'IHDR', struct.pack('>IIBBBBB', len(pixels[0]), len(pixels), 8, 3, 0, 0, 0))
            + chunk(b'PLTE', b''.join(bytes(c) for c in colors))
            + chunk(b'IDAT', zlib.compress(rows, 9))
            + chunk(b'IEND', b''))


def logo_png(art, tilemap, palette):
    return _png(render(art, tilemap), palette)


def title_background_png(art, tilemaps, palettes):
    return _png(render(art, tilemaps, *BACK_SIZE, BACK_FIRST), palettes)


def _pack_tile(tile):
    return bytes(sum((tile[8 * r + c] >> p & 1) << (7 - c) for c in range(8))
                 for planes in ((0, 1), (2, 3)) for r in range(8) for p in planes)


def _add_tile(tiles, known, tile, first):
    """The tilemap entry of a tile. Equal and mirrored ones are stored once."""
    if tile not in known:
        for fx in (0, 1):
            for fy in (0, 1):
                known.setdefault(_flip(tile, fx, fy),
                                 first + len(tiles) | fx * 0x4000 | fy * 0x8000)
        tiles.append(tile)
    return known[tile]


def _two_palettes(groups):
    """Divide sets of colors into two palettes of 15, or return None."""
    groups = sorted({g for g in groups if not any(g < other for other in groups)},
                    key=lambda g: (-len(g), sorted(g)))
    tries = 0

    def place(n, palettes):
        nonlocal tries
        tries += 1
        if n == len(groups) or tries > 20000:
            return palettes if n == len(groups) else None
        order = sorted((0, 1), key=lambda p: len(groups[n] - palettes[p]))
        if palettes[0] == palettes[1]:
            order = order[:1]
        for p in order:
            bigger = palettes[p] | groups[n]
            if len(bigger) <= 15:
                result = place(n + 1, [bigger if q == p else palettes[q] for q in (0, 1)])
                if result:
                    return result
        return None
    return place(0, [frozenset(), frozenset()])


def read_background(png, art, tilemaps, palettes):
    """Return (art, tilemaps, palettes) for an edited picture, or None if it shows the same as
    the original."""
    width, height, rows = read_png(png)
    if (width, height) != BACK_SIZE:
        raise TitleError('the background must stay %dx%d pixels' % BACK_SIZE)
    cache = {p: None if p[3] < 128 or p[:3] == CLEAR else _word(p) for p in set().union(*rows)}
    image = [[cache[p] for p in row] for row in rows]
    old = [None] + list(struct.unpack('<32H', palettes))[1:]
    if image == [[old[i] for i in row] for row in render(art, tilemaps, *BACK_SIZE, BACK_FIRST)]:
        return None

    squares = [[c for row in image[y:y + 8] for c in row[x:x + 8]]
               for y in range(0, height, 8) for x in range(0, width, 8)]
    groups = {frozenset(s) - {None} for s in squares}
    if max(map(len, groups)) > 15:
        raise TitleError('a square of 8x8 pixels has more than 15 colors')
    used = _two_palettes(groups)
    if not used:
        raise TitleError('the background has %d colors. They do not fit in two palettes of 15 so '
                         'that each square of 8x8 pixels uses only one; use fewer'
                         % len(frozenset().union(*groups)))
    tables = [sorted(p) for p in used]
    tiles, known, entries = [], {}, []
    for square in squares:
        p = 0 if frozenset(square) - {None} <= used[0] else 1
        index = {c: n for n, c in enumerate(tables[p], 1)}
        tile = bytes(0 if c is None else index[c] for c in square)
        entries.append(_add_tile(tiles, known, tile, BACK_FIRST) | p << 10)
    if len(tiles) > BACK_TILES:
        raise TitleError('the background needs %d different 8x8 tiles, the limit is %d; repeat '
                         'or blank more areas' % (len(tiles), BACK_TILES))
    return (b''.join(map(_pack_tile, tiles)), struct.pack('<2048H', *entries),
            b''.join(struct.pack('<16H', 0, *(t + [0] * (15 - len(t)))) for t in tables))


def read_logo(png, art, tilemap, palette):
    """Return (art, tilemap, palette) for an edited picture, or None if it
    shows the same as the original."""
    width, height, rows = read_png(png)
    if (width, height) != (WIDTH, HEIGHT):
        raise TitleError('the logo must stay %dx%d pixels' % (WIDTH, HEIGHT))
    image = [[None if p[3] < 128 or p[:3] == CLEAR else _word(p) for p in row] for row in rows]
    old = list(struct.unpack('<16H', palette))
    if image == [[None if i == 0 else old[i] for i in row] for row in render(art, tilemap)]:
        return None

    used = sorted({c for row in image for c in row if c is not None})
    if all(c in old[1:] for c in used):
        colors = old
    elif len(used) <= 15:
        colors = old[:1] + used + [0] * (15 - len(used))
    else:
        raise TitleError('the logo has %d colors (of the SNES\'s 32768), the limit is 15 '
                         'plus transparency' % len(used))
    index = {c: i for i, c in reversed(list(enumerate(colors))) if i}
    index[None] = 0

    tiles, known, entries = [], {bytes(64): 0}, []
    for y in range(0, HEIGHT, 8):
        for x in range(0, WIDTH, 8):
            tile = bytes(index[image[y + r][x + c]] for r in range(8) for c in range(8))
            entries.append(_add_tile(tiles, known, tile, 1))
    if len(tiles) > TILES:
        raise TitleError('the logo needs %d different 8x8 tiles, the limit is %d; repeat '
                         'or blank more areas' % (len(tiles), TILES))
    data = b''.join(map(_pack_tile, tiles + [bytes(64)] * (TILES - len(tiles))))
    return data, struct.pack('<320H', *entries), struct.pack('<16H', *colors)


# ----------------------------------------------------------------------------
# text
# ----------------------------------------------------------------------------

def text_file(lines):
    """lines: [(row, column, text)] for the prompt and the two copyright lines."""
    out = ['# The English text of the title screen: row column|text',
           '# Three lines, in this order: the blinking prompt, then two fixed lines.',
           '# Rows 0-27, columns 0-31. ASCII, plus \xa9.', '']
    out += ['%2d %2d|%s' % line for line in lines]
    out += ['', '# scroll: does the background move, on or off',
            '# intro_color: what is around the logo while it appears',
            '# long_music: off stops the music half a second after the title appears', 'scroll|on',
            'intro_color|%02x%02x%02x' % _rgb(INTRO_COLOR), 'long_music|off']
    return ('\n'.join(out) + '\n').encode('utf-8')


def parse_text(text):
    """Return the three lines [(row, column, text)], and the settings."""
    lines, settings = [], {'scroll': True, 'intro_color': INTRO_COLOR, 'long_music': False}
    for number, line in enumerate(text.lstrip('\ufeff').splitlines(), 1):
        if not line.strip() or line.startswith('#'):
            continue
        head, bar, content = line.partition('|')
        content = content.rstrip()
        fields = head.split()
        if head.strip() in settings:
            value = content.strip().lower()
            if head.strip() != 'intro_color' and value in ('on', 'off'):
                settings[head.strip()] = value == 'on'
            elif head.strip() == 'intro_color' and re.fullmatch('[0-9a-f]{6}', value):
                settings['intro_color'] = _word(bytes.fromhex(value))
            else:
                raise TitleError('line %d: expected on or off, or for intro_color a '
                                 'color like a59494' % number)
            continue
        if not bar or len(fields) != 2 or not all(f.isdigit() for f in fields):
            raise TitleError('line %d: expected "row column|text"' % number)
        row, column = int(fields[0]), int(fields[1])
        if row >= ROWS or column + len(content) > COLUMNS:
            raise TitleError('line %d: the text is off the screen' % number)
        if any(not 32 <= ord(c) < 127 for c in content.replace('\xa9', '@')):
            raise TitleError('line %d: only plain ASCII and \xa9 can be shown' % number)
        lines.append((row, column, content.replace('\xa9', '@')))
    if len(lines) != 3:
        raise TitleError('the file needs exactly three lines of text')
    return lines, settings
