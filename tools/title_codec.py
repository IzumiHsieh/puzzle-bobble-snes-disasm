"""The title logo and the English lines of the title screen as editable files
(standard library only).

The logo is a 20x16 tilemap ($8E9FB3) over 4-bit tiles ($8E83B6) with one
palette of 16 colors ($8EA233), color 0 being transparent.
"""
import struct
import zlib

from text_codec import read_png

WIDTH, HEIGHT = 160, 128
TILES = 245                     # as many as fit in video memory
CLEAR = (255, 0, 255)           # marks transparency in the picture
ROWS, COLUMNS = 28, 32          # of the screen


class TitleError(Exception):
    pass


def _rgb(color):
    return tuple(((v := color >> s & 31) << 3) | (v >> 2) for s in (0, 5, 10))


def _word(color):
    return color[0] >> 3 | color[1] >> 3 << 5 | color[2] >> 3 << 10


def _flip(tile, x, y):
    return bytes(tile[8 * (7 - r if y else r) + (7 - c if x else c)]
                 for r in range(8) for c in range(8))


def render(art, tilemap):
    """The logo as color numbers, one byte per pixel."""
    pixels = [bytearray(WIDTH) for _ in range(HEIGHT)]
    for i, entry in enumerate(struct.unpack('<320H', tilemap)):
        number = (entry & 0x3FF) - 1
        if number < 0:
            continue
        data = art[32 * number:32 * number + 32]
        tile = bytes(sum((data[2 * r + (p & 1) + (16 if p > 1 else 0)] >> (7 - c) & 1) << p
                         for p in range(4)) for r in range(8) for c in range(8))
        tile = _flip(tile, entry & 0x4000, entry & 0x8000)
        for r in range(8):
            x, y = i % 20 * 8, i // 20 * 8
            pixels[y + r][x:x + 8] = tile[8 * r:8 * r + 8]
    return pixels


def logo_png(art, tilemap, palette):
    def chunk(kind, body):
        return (struct.pack('>I', len(body)) + kind + body
                + struct.pack('>I', zlib.crc32(kind + body)))
    colors = [CLEAR] + [_rgb(c) for c in struct.unpack('<16H', palette)[1:]]
    rows = b''.join(b'\0' + bytes(r) for r in render(art, tilemap))
    return (b'\x89PNG\r\n\x1a\n'
            + chunk(b'IHDR', struct.pack('>IIBBBBB', WIDTH, HEIGHT, 8, 3, 0, 0, 0))
            + chunk(b'PLTE', b''.join(bytes(c) for c in colors))
            + chunk(b'IDAT', zlib.compress(rows, 9))
            + chunk(b'IEND', b''))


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
            if tile not in known:
                tiles.append(tile)
                for fx in (0, 1):
                    for fy in (0, 1):
                        known.setdefault(_flip(tile, fx, fy),
                                         len(tiles) | fx * 0x4000 | fy * 0x8000)
            entries.append(known[tile])
    if len(tiles) > TILES:
        raise TitleError('the logo needs %d different 8x8 tiles, the limit is %d; repeat '
                         'or blank more areas' % (len(tiles), TILES))
    data = bytearray()
    for tile in tiles + [bytes(64)] * (TILES - len(tiles)):
        for planes in ((0, 1), (2, 3)):
            for r in range(8):
                for p in planes:
                    data.append(sum((tile[8 * r + c] >> p & 1) << (7 - c) for c in range(8)))
    return bytes(data), struct.pack('<320H', *entries), struct.pack('<16H', *colors)


# ----------------------------------------------------------------------------
# text
# ----------------------------------------------------------------------------

def text_file(lines):
    """lines: [(row, column, text)] for the prompt and the two copyright lines."""
    out = ['# The English text of the title screen: row column|text',
           '# Three lines, in this order: the blinking prompt, then two fixed lines.',
           '# Rows 0-27, columns 0-31. ASCII, plus \xa9.', '']
    out += ['%2d %2d|%s' % line for line in lines]
    return ('\n'.join(out) + '\n').encode('utf-8')


def parse_text(text):
    lines = []
    for number, line in enumerate(text.lstrip('\ufeff').splitlines(), 1):
        if not line.strip() or line.startswith('#'):
            continue
        head, bar, content = line.partition('|')
        content = content.rstrip()
        fields = head.split()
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
    return lines
