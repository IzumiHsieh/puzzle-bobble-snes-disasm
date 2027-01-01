"""The how-to-play screen: conversion between the ROM data and the files in
assets/text, tutorial.png and tutorial.txt (standard library only)."""
import struct
import zlib

from text_codec import TextError, pack_tiles, read_png, unpack_tiles

MESSAGES = 12               # the title is number 13 in the ROM's tables, the window comes last
WIDTH, HEIGHT = 14, 6       # tiles: the part of the window that the game redraws
TITLE_ROWS = 2
FIRST_ROW = 8               # screen row of that part
TEXT_COLUMN = 24            # screen column
MAX_TILES = 384             # from BG3 tile $280 to the last one a map word can name
MAX_STEPS = 23
# colors of the picture: clear (only outside the window's round corners), then BG3 palette 7
COLORS = [(0, 160, 0), (255, 255, 255), (8, 107, 173), (8, 57, 123)]
GRID, UNUSED = (255, 0, 255), (110, 110, 110)
PAPER, INK = 2, 1
LAST = MESSAGES             # index of the title in lists of messages

HEADER = '''\
# The how-to-play screen. Edit this file or tutorial.png, then run make.
#
# show MESSAGE FRAMES
#   Order and time of the messages. 60 frames are one second, message 0 is the
#   empty window. At most 23 of these lines. The last message stays.
#   The demo behind the window does not wait for the messages.
#
# text MESSAGE|one line of text
# title|text
#   Draws a message with the game's English font instead of using its picture.
#   At most 6 lines of 14 characters for a message, 2 for the title. Lines are
#   centered. For example (without the #):
#
# title|HOW TO PLAY
# text 1|Choose the
# text 1|direction with
# text 1|the lever
'''


class Tutorial:
    """font: tile data, maps: tilemaps one after another, tables: TutorialSizes,
    TutorialDims and TutorialRows, script: TutorialScript, column: of the title."""
    def __init__(self, font, maps, tables, script, column=27):
        self.font, self.maps, self.tables = font, maps, tables
        self.script, self.column = script, column


def _turn(tile, flips):
    return [tile[8 * (7 - y if flips & 0x8000 else y) + (7 - x if flips & 0x4000 else x)]
            for y in range(8) for x in range(8)]


def _blank(width, height):
    return [[PAPER] * (8 * width) for _ in range(8 * height)]


def _put(rows, tile, x, y):
    for n in range(8):
        rows[y + n][x:x + 8] = tile[8 * n:8 * n + 8]


def _tile(rows, x, y):
    return [v for row in rows[8 * y:8 * y + 8] for v in row[8 * x:8 * x + 8]]


def pictures(tutorial):
    """Pixel rows of messages 1-12, the title, and the 4 window tiles."""
    tiles = unpack_tiles(tutorial.font)
    sizes = struct.unpack_from('<14H', tutorial.tables)
    tops = struct.unpack_from('<12H', tutorial.tables, 56)
    result, pos = [], 0
    for n, size in enumerate(sizes):
        width, height = tutorial.tables[28 + 2 * n], tutorial.tables[29 + 2 * n]
        words = struct.unpack_from('<%dH' % (size // 2), tutorial.maps, pos)
        pos += size
        if n < MESSAGES:
            rows, left, top = _blank(WIDTH, HEIGHT), 0, tops[n] - FIRST_ROW
        elif n == LAST:
            rows, left, top = _blank(WIDTH, TITLE_ROWS), tutorial.column - TEXT_COLUMN, 0
        else:
            rows, left, top, width = _blank(4, 1), 0, 0, 4
        for i, word in enumerate(words):
            _put(rows, _turn(tiles[(word & 0x3ff) - 1], word),
                 8 * (left + i % width), 8 * (top + i // width))
        result.append(rows)
    return result


# ----------------------------------------------------------------------------
# picture file: 2 columns of cells with a line between them
# ----------------------------------------------------------------------------

CELL_W, CELL_H = 8 * WIDTH, 8 * HEIGHT
SHEET = 2 * (CELL_W + 1) + 1, 7 * (CELL_H + 1) + 1


def _origin(n):
    return 1 + n % 2 * (CELL_W + 1), 1 + n // 2 * (CELL_H + 1)


def sheet(tutorial):
    """tutorial.png, as an indexed PNG."""
    width, height = SHEET
    image = [bytearray([4]) * width for _ in range(height)]
    for n, rows in enumerate(pictures(tutorial)):
        left, top = _origin(n)
        for y in range(CELL_H):
            image[top + y][left:left + CELL_W] = bytes([5]) * CELL_W
        for y, row in enumerate(rows):
            image[top + y][left:left + len(row)] = bytes(row)

    def chunk(kind, body):
        return (struct.pack('>I', len(body)) + kind + body
                + struct.pack('>I', zlib.crc32(kind + body)))
    palette = b''.join(bytes(c) for c in COLORS + [GRID, UNUSED])
    return (b'\x89PNG\r\n\x1a\n'
            + chunk(b'IHDR', struct.pack('>IIBBBBB', width, height, 8, 3, 0, 0, 0))
            + chunk(b'PLTE', palette)
            + chunk(b'IDAT', zlib.compress(b''.join(b'\0' + bytes(r) for r in image), 9))
            + chunk(b'IEND', b''))


def read_sheet(png):
    width, height, image = read_png(png)
    if (width, height) != SHEET:
        raise TextError('the picture must stay %dx%d pixels' % SHEET)
    cache, result = {}, []

    def color(rgba):
        if rgba not in cache:
            cache[rgba] = 0 if rgba[3] < 128 else min(
                range(4), key=lambda i: sum((a - b) ** 2 for a, b in zip(rgba, COLORS[i])))
        return cache[rgba]

    for n in range(MESSAGES + 2):
        w, h = (WIDTH, HEIGHT) if n < MESSAGES else (WIDTH, TITLE_ROWS) if n == LAST else (4, 1)
        left, top = _origin(n)
        result.append([[color(image[top + y][left + x]) for x in range(8 * w)]
                       for y in range(8 * h)])
    return result


# ----------------------------------------------------------------------------
# text file
# ----------------------------------------------------------------------------

def text_file(tutorial):
    words = struct.unpack('<%dh' % (len(tutorial.script) // 2), tutorial.script)
    lines = []
    for message, frames in zip(words[::2], words[1::2]):
        if message < 0:
            break
        lines.append('show %d %d' % (message, frames))
    return (HEADER + '\n' + '\n'.join(lines) + '\n').encode('utf-8')


def parse_text(text):
    """Return (TutorialScript, {message index: lines of text})."""
    steps, texts = [], {}
    for number, line in enumerate(text.lstrip('\ufeff').splitlines(), 1):
        if not line.strip() or line.startswith('#'):
            continue
        try:
            head, bar, content = line.partition('|')
            words = head.split()
            if words[0] == 'show' and not bar:
                message, frames = (int(w) for w in words[1:])
                if not 0 <= message <= MESSAGES:
                    raise TextError('there are messages 0 to %d' % MESSAGES)
                if not 1 <= frames <= 32767:
                    raise TextError('the time must be 1 to 32767 frames')
                steps.append((message, frames))
                continue
            if words == ['title'] and bar:
                index, most = LAST, TITLE_ROWS
            elif words[0] == 'text' and bar and len(words) == 2:
                index, most = int(words[1]) - 1, HEIGHT
                if not 0 <= index < MESSAGES:
                    raise TextError('there are messages 1 to %d' % MESSAGES)
            else:
                raise ValueError
            content = content.strip()
            if len(content) > WIDTH:
                raise TextError('too long: %d characters, a line has %d' % (len(content), WIDTH))
            bad = [c for c in content if not ' ' <= c <= '~']
            if bad:
                raise TextError('the English font has no character %r' % bad[0])
            texts.setdefault(index, []).append(content)
            if len(texts[index]) > most:
                raise TextError('too many lines, the most is %d' % most)
        except TextError as e:
            raise TextError('line %d: %s' % (number, e))
        except ValueError:
            raise TextError('line %d: expected "show MESSAGE FRAMES", "text MESSAGE|..." '
                            'or "title|..."' % number)
    if not steps:
        raise TextError('no "show" lines')
    if len(steps) > MAX_STEPS:
        raise TextError('%d "show" lines, there is room for %d' % (len(steps), MAX_STEPS))
    script = b''.join(struct.pack('<hh', *s) for s in steps) + struct.pack('<h', -1)
    return script.ljust(4 * MAX_STEPS + 2, b'\xff'), texts


def draw_text(lines, height, inside, english):
    """Centered text on window background. Few lines get a blank row between them."""
    glyphs = unpack_tiles(english)
    rows = _blank(WIDTH, height)
    for y in range(height):
        for x in range(WIDTH):
            _put(rows, inside, 8 * x, 8 * y)
    step = 16 if 2 * len(lines) - 1 <= height else 8
    used = step * (len(lines) - 1) + 8
    top = (8 * height - used) // 2
    if height > TITLE_ROWS:
        top &= ~7                   # whole tiles, so that letters can share them
    for n, line in enumerate(lines):
        left = (WIDTH - len(line)) // 2
        for x, char in enumerate(line):
            for i, v in enumerate(glyphs[ord(char) - 32]):
                if v == 1:          # the letter without its outline
                    rows[top + step * n + i // 8][8 * (left + x) + i % 8] = INK
    return rows


# ----------------------------------------------------------------------------
# building
# ----------------------------------------------------------------------------

def _pack(images, script):
    """Cut the pictures into tiles, sharing equal and mirrored ones."""
    tiles, known = [], {}

    def word(tile, flip=True):
        key = tuple(tile)
        for flips in (0, 0x4000, 0x8000, 0xc000) if flip else (0,):
            if (key, flips) in known:
                return known[key, flips] + 1 | flips
        number = len(tiles)
        tiles.append(tile)
        for flips in (0, 0x4000, 0x8000, 0xc000):
            known.setdefault((tuple(_turn(tile, flips)), flips), number)
        return number + 1

    window = [_tile(images[-1], x, 0) for x in range(4)]
    inside = window[3]
    maps, sizes, dims, tops = [], [], [], []
    column = 0
    for n, rows in enumerate(images[:-1]):
        height = HEIGHT if n < MESSAGES else TITLE_ROWS
        cells = [[_tile(rows, x, y) for x in range(WIDTH)] for y in range(height)]
        used_y = [y for y in range(height) if any(c != inside for c in cells[y])] or [0]
        first, last, left, right = used_y[0], used_y[-1], 0, WIDTH - 1
        if n == LAST:               # its place in the window is not in a table
            first, last = 0, TITLE_ROWS - 1
            used_x = [x for x in range(WIDTH) if any(row[x] != inside for row in cells)] or [0]
            left, right = used_x[0], used_x[-1]
            column = TEXT_COLUMN + left
        else:
            tops.append(FIRST_ROW + first)
        words = [word(cells[y][x]) for y in range(first, last + 1) for x in range(left, right + 1)]
        maps += words
        sizes.append(2 * len(words))
        dims += [right - left + 1, last - first + 1]
    maps += [word(t, flip=False) for t in window]      # the game adds the flips of the window
    sizes.append(8)
    dims += [4, 1]
    if len(tiles) > MAX_TILES:
        raise TextError('the pictures need %d different tiles of 8x8 pixels, there is room for %d. '
                        'Text lines, or letters on the same 8 pixel grid, need fewer'
                        % (len(tiles), MAX_TILES))
    font = pack_tiles(tiles)
    font += bytes(-len(font) % 32)  # packed in blocks of 32 bytes
    return Tutorial(font, struct.pack('<%dH' % len(maps), *maps),
                    struct.pack('<14H28B12H', *sizes, *dims, *tops), script, column)


def build(original, png, text, english):
    """Apply the two files to the original. Unedited, they give the same data."""
    images = read_sheet(png)
    script, texts = parse_text(text)
    if images == pictures(original) and not texts:
        return Tutorial(original.font, original.maps, original.tables, script, original.column)
    inside = _tile(images[-1], 3, 0)
    for index, lines in texts.items():
        images[index] = draw_text(lines, TITLE_ROWS if index == LAST else HEIGHT, inside, english)
    return _pack(images, script)
