"""Editable menu text and font: conversion between the ROM data and the
files in assets/text (standard library only)."""
import collections
import os
import struct
import zlib

TOOLS = os.path.dirname(os.path.abspath(__file__))

CELL = 16       # size of one character in the sheet
PER_ROW = 16    # characters per row of the sheet
GRID = (255, 0, 255)
UNUSED = (110, 110, 110)
# the four colors of the 2-bit font
COLORS = [(60, 60, 120), (255, 255, 255), (0, 0, 0), (160, 160, 255)]


class TextError(Exception):
    pass


def _lines(name):
    with open(os.path.join(TOOLS, 'text', name), encoding='utf-8') as f:
        return [l.split() for l in f if l.strip() and not l.startswith('#')]


def load_charmap():
    """[(token, tilemap words)] with 2 words (narrow) or 4 (wide)."""
    return [(l[0], tuple(int(w, 16) for w in l[1:])) for l in _lines('menu_charmap.txt')]


def load_blocks():
    """[(offset in TextMaps, width)]"""
    return [(int(offset, 16), int(width)) for offset, width in _lines('menu_blocks.txt')]


# ----------------------------------------------------------------------------
# text
# ----------------------------------------------------------------------------

def _columns(maps, offset, width):
    """The (top, bottom) tilemap words of each column of one line."""
    word = lambda n: struct.unpack_from('<H', maps, offset + 2 * n)[0]
    return [(word(x), word(width + x)) for x in range(width)]


def decode(maps, offset, width, charmap):
    columns = _columns(maps, offset, width)
    wide = {g: t for t, g in reversed(charmap) if len(g) == 4}
    narrow = {g: t for t, g in reversed(charmap) if len(g) == 2}
    text, x = '', 0
    while x < width:
        top, bottom = columns[x]
        if x + 1 < width:
            pair = (top, columns[x + 1][0], bottom, columns[x + 1][1])
            if pair in wide:
                text, x = text + wide[pair], x + 2
                continue
        if (top, bottom) in narrow:
            text += narrow[top, bottom]
        elif top & 0x3ff in (0, 526) and bottom & 0x3ff in (0, 526):
            text += ' '
        else:
            raise TextError('unknown character at column %d of block %04x' % (x, offset))
        x += 1
    return text.rstrip(' ')


def encode(text, width, charmap):
    """Return the columns for a line of text, padded with blanks."""
    glyphs = {}
    for token, words in charmap:
        glyphs.setdefault(token, words)
    tokens = sorted(glyphs, key=len, reverse=True)
    columns, i = [], 0
    while i < len(text):
        if text[i] == ' ':
            columns.append((0, 0))
            i += 1
            continue
        token = next((t for t in tokens if text.startswith(t, i)), None)
        if token is None:
            raise TextError('the font has no character %r' % text[i])
        g = glyphs[token]
        columns += [g] if len(g) == 2 else [(g[0], g[2]), (g[1], g[3])]
        i += len(token)
    if len(columns) > width:
        raise TextError('too long: %d columns, the line has %d' % (len(columns), width))
    return columns + [(0, 0)] * (width - len(columns))


def text_file(maps):
    charmap = load_charmap()
    out = ['# Menu text. Edit what follows the "|", then run make.',
           '# The number before it is the width of the line: most characters',
           '# take 2 columns; a space and the characters ─ ｨ ｬ take 1.',
           '# Shorter text is padded with blanks on the right.', '']
    for offset, width in load_blocks():
        out.append('%04x %2d|%s' % (offset, width, decode(maps, offset, width, charmap)))
    return ('\n'.join(out) + '\n').encode('utf-8')


def build_maps(maps, text):
    """Apply an edited text file to the original TextMaps data. Lines that
    were not changed keep their original bytes."""
    charmap = load_charmap()
    widths = dict(load_blocks())
    out = bytearray(maps)
    for number, line in enumerate(text.lstrip('\ufeff').splitlines(), 1):
        if not line.strip() or line.startswith('#'):
            continue
        try:
            head, bar, content = line.partition('|')
            offset = int(head.split()[0], 16)
            width = widths[offset]
        except (ValueError, IndexError, KeyError):
            raise TextError('line %d: expected "offset width|text"' % number)
        content = content.rstrip(' ')
        if content == decode(maps, offset, width, charmap):
            continue
        try:
            columns = encode(content, width, charmap)
        except TextError as e:
            raise TextError('line %d: %s' % (number, e))
        for x, (top, bottom) in enumerate(columns):
            struct.pack_into('<H', out, offset + 2 * x, top)
            struct.pack_into('<H', out, offset + 2 * (width + x), bottom)
    return bytes(out)


# ----------------------------------------------------------------------------
# font
# ----------------------------------------------------------------------------

def unpack_tiles(data):
    """2-bit tiles to lists of 64 color numbers."""
    return [[(data[t + 2 * y] >> (7 - x) & 1) | (data[t + 2 * y + 1] >> (7 - x) & 1) << 1
             for y in range(8) for x in range(8)] for t in range(0, len(data), 16)]


def pack_tiles(tiles):
    out = bytearray()
    for tile in tiles:
        for y in range(8):
            for plane in range(2):
                out.append(sum((tile[8 * y + x] >> plane & 1) << (7 - x) for x in range(8)))
    return bytes(out)


def cells(count):
    """The cells of the sheet: (name, [(tile, x, y, flip x, flip y)]).

    One cell per character, then the tiles no character uses (window frames,
    symbols), four to a cell.
    """
    result, used = [], set()
    for token, words in load_charmap():
        places = [(0, 0), (0, 8)] if len(words) == 2 else [(0, 0), (8, 0), (0, 8), (8, 8)]
        uses = [((w & 0x3ff) - 1, x, y, bool(w & 0x4000), bool(w & 0x8000))
                for w, (x, y) in zip(words, places) if 0 < w & 0x3ff <= count]
        used.update(u[0] for u in uses)
        result.append((token, uses))
    spare = [t for t in range(count) if t not in used]
    for i in range(0, len(spare), 4):
        uses = [(t, n % 2 * 8, n // 2 * 8, False, False)
                for n, t in enumerate(spare[i:i + 4])]
        result.append(('loose tiles %d-%d' % (spare[i], uses[-1][0]), uses))
    return result


def _origin(n):
    return 1 + n % PER_ROW * (CELL + 1), 1 + n // PER_ROW * (CELL + 1)


def _sheet_size(count_cells):
    rows = (count_cells + PER_ROW - 1) // PER_ROW
    return PER_ROW * (CELL + 1) + 1, rows * (CELL + 1) + 1


def _turn(tile, flip_x, flip_y):
    return [tile[8 * (7 - y if flip_y else y) + (7 - x if flip_x else x)]
            for y in range(8) for x in range(8)]


def font_sheet(font):
    """The editable picture of the font, as an indexed PNG."""
    tiles = unpack_tiles(font)
    layout = cells(len(tiles))
    width, height = _sheet_size(len(layout))
    rows = [bytearray([4]) * width for _ in range(height)]
    for n, (_, uses) in enumerate(layout):
        left, top = _origin(n)
        for y in range(CELL):
            rows[top + y][left:left + CELL] = bytes([5]) * CELL
        for t, dx, dy, flip_x, flip_y in uses:
            pixels = _turn(tiles[t], flip_x, flip_y)
            for y in range(8):
                rows[top + dy + y][left + dx:left + dx + 8] = bytes(pixels[8 * y:8 * y + 8])

    def chunk(kind, body):
        return (struct.pack('>I', len(body)) + kind + body
                + struct.pack('>I', zlib.crc32(kind + body)))
    palette = b''.join(bytes(c) for c in COLORS + [GRID, UNUSED])
    return (b'\x89PNG\r\n\x1a\n'
            + chunk(b'IHDR', struct.pack('>IIBBBBB', width, height, 8, 3, 0, 0, 0))
            + chunk(b'PLTE', palette)
            + chunk(b'IDAT', zlib.compress(b''.join(b'\0' + bytes(r) for r in rows), 9))
            + chunk(b'IEND', b''))


def read_png(data):
    """Any non-interlaced PNG as (width, height, rows of RGBA tuples)."""
    if data[:8] != b'\x89PNG\r\n\x1a\n':
        raise TextError('not a PNG file')
    pos, idat, palette, alpha = 8, b'', [], b''
    while pos < len(data):
        length, kind = struct.unpack_from('>I4s', data, pos)
        body = data[pos + 8:pos + 8 + length]
        pos += 12 + length
        if kind == b'IHDR':
            width, height, depth, color, _, _, interlace = struct.unpack('>IIBBBBB', body)
        elif kind == b'PLTE':
            palette = [tuple(body[i:i + 3]) for i in range(0, len(body), 3)]
        elif kind == b'tRNS':
            alpha = body
        elif kind == b'IDAT':
            idat += body
    channels = {0: 1, 2: 3, 3: 1, 4: 2, 6: 4}[color]
    if interlace or depth == 16 or (depth < 8 and channels != 1):
        raise TextError('save the PNG without interlacing, with 8 bits per channel or a palette')
    raw = zlib.decompress(idat)
    stride = (width * channels * depth + 7) // 8
    step = max(1, channels * depth // 8)
    previous, rows, pos = bytearray(stride), [], 0
    for _ in range(height):
        method, line = raw[pos], bytearray(raw[pos + 1:pos + 1 + stride])
        pos += 1 + stride
        for i in range(stride):
            a = line[i - step] if i >= step else 0
            b = previous[i]
            c = previous[i - step] if i >= step else 0
            if method == 1:
                line[i] = (line[i] + a) & 255
            elif method == 2:
                line[i] = (line[i] + b) & 255
            elif method == 3:
                line[i] = (line[i] + (a + b) // 2) & 255
            elif method == 4:
                p = a + b - c
                best = min((abs(p - a), 0, a), (abs(p - b), 1, b), (abs(p - c), 2, c))[2]
                line[i] = (line[i] + best) & 255
        previous = line
        if depth < 8:
            values = [line[i * depth // 8] >> (8 - depth - i * depth % 8) & ((1 << depth) - 1)
                      for i in range(width)]
            if color == 0:
                values = [v * 255 // ((1 << depth) - 1) for v in values]
        else:
            values = line
        row = []
        for x in range(width):
            v = values[x * channels:(x + 1) * channels]
            if color == 3:
                i = v[0]
                row.append(palette[i] + (alpha[i] if i < len(alpha) else 255,))
            elif color in (0, 4):
                row.append((v[0], v[0], v[0], v[1] if color == 4 else 255))
            else:
                row.append((v[0], v[1], v[2], v[3] if color == 6 else 255))
        rows.append(row)
    return width, height, rows


def read_font_sheet(png, original):
    """Return (font data, notes) for an edited sheet.

    Characters can share a tile. A tile takes the pixels of whichever
    characters changed it; it is an error if two changed it differently.
    """
    tiles = unpack_tiles(original)
    layout = cells(len(tiles))
    width, height, rows = read_png(png)
    if (width, height) != _sheet_size(len(layout)):
        raise TextError('the font picture must stay %dx%d pixels' % _sheet_size(len(layout)))
    cache = {}

    def color(rgba):
        if rgba not in cache:
            cache[rgba] = 0 if rgba[3] < 128 else min(
                range(4), key=lambda i: sum((a - b) ** 2 for a, b in zip(rgba, COLORS[i])))
        return cache[rgba]

    changes, users = {}, collections.defaultdict(list)
    for n, (name, uses) in enumerate(layout):
        left, top = _origin(n)
        for t, dx, dy, flip_x, flip_y in uses:
            if name not in users[t]:
                users[t].append(name)
            pixels = [color(rows[top + dy + y][left + dx + x])
                      for y in range(8) for x in range(8)]
            pixels = _turn(pixels, flip_x, flip_y)
            if pixels == tiles[t]:
                continue
            if t in changes and changes[t][0] != pixels:
                raise TextError(
                    'font tile %d is shared, and "%s" and "%s" now draw it '
                    'differently (all users: %s)' % (t, changes[t][1], name, ' '.join(users[t])))
            changes[t] = (pixels, name)
    notes = []
    for t, (pixels, name) in sorted(changes.items()):
        if len(users[t]) > 1:
            notes.append('tile %d changed in "%s" is also part of: %s'
                         % (t, name, ' '.join(u for u in users[t] if u != name)))
        tiles[t] = pixels
    return pack_tiles(tiles), notes


def compress(data):
    """Pack data for DecompressGfx. Gives the same bytes as the game's own
    compressed font."""
    out = bytearray(struct.pack('<H', len(data) // 32))
    for i in range(0, len(data), 32):
        block = data[i:i + 32]
        fill = collections.Counter(block).most_common(1)[0][0]
        mask, literals = 0, bytearray()
        for n, value in enumerate(block):
            if value == fill:
                mask |= 1 << (31 - n)
            else:
                literals.append(value)
        out += mask.to_bytes(4, 'big') + bytes([fill]) + literals
    return bytes(out)
