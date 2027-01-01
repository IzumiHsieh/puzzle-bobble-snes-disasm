"""Graphics decompression and PNG preview (standard library only)."""
import struct
import zlib


def decompress(data):
    """Unpack a stream in the format of DecompressGfx ($8F8EBF)."""
    blocks = data[0] | data[1] << 8
    pos = 2
    out = bytearray()
    for _ in range(blocks):
        mask = int.from_bytes(data[pos:pos + 4], 'big')
        fill = data[pos + 4]
        pos += 5
        for bit in range(31, -1, -1):
            if mask >> bit & 1:
                out.append(fill)
            else:
                out.append(data[pos])
                pos += 1
    return bytes(out)


def tiles_png(data, bpp=4, columns=16):
    """SNES tiles (2 or 4 bpp) as a grayscale indexed PNG (no game palettes)."""
    size = 8 * bpp
    count = len(data) // size
    width, height = columns * 8, (count + columns - 1) // columns * 8
    pixels = [bytearray(width) for _ in range(height)]
    for t in range(count):
        tile = data[t * size:(t + 1) * size]
        for y in range(8):
            planes = [tile[16 * pair + 2 * y + i] for pair in range(bpp // 2) for i in (0, 1)]
            for x in range(8):
                value = sum((p >> (7 - x) & 1) << n for n, p in enumerate(planes))
                pixels[t // columns * 8 + y][t % columns * 8 + x] = value

    def chunk(kind, body):
        return (struct.pack('>I', len(body)) + kind + body
                + struct.pack('>I', zlib.crc32(kind + body)))

    step = 255 // ((1 << bpp) - 1)
    palette = bytes(v * step for v in range(1 << bpp) for _ in range(3))
    rows = b''.join(b'\0' + bytes(row) for row in pixels)
    return (b'\x89PNG\r\n\x1a\n'
            + chunk(b'IHDR', struct.pack('>IIBBBBB', width, height, 8, 3, 0, 0, 0))
            + chunk(b'PLTE', palette)
            + chunk(b'IDAT', zlib.compress(rows, 9))
            + chunk(b'IEND', b''))


def _offset(address):
    return (address >> 16 & 0x7f) * 0x8000 + (address & 0x7fff)


def _png(width, height, rgb_rows):
    def chunk(kind, body):
        return (struct.pack('>I', len(body)) + kind + body
                + struct.pack('>I', zlib.crc32(kind + body)))
    raw = b''.join(b'\0' + bytes(row) for row in rgb_rows)
    return (b'\x89PNG\r\n\x1a\n'
            + chunk(b'IHDR', struct.pack('>IIBBBBB', width, height, 8, 2, 0, 0, 0))
            + chunk(b'IDAT', zlib.compress(raw, 9))
            + chunk(b'IEND', b''))


def background_png(rom, index):
    """Draw the one-board scenery of background `index` as the game loads it."""
    return _png(256, 224, _background_rows(rom, index))


def _background_rows(rom, index):
    def pointer(table):
        entry = _offset(table + 6 * index)
        return _offset(int.from_bytes(rom[entry:entry + 3], 'little'))

    def word(offset):
        return rom[offset] | rom[offset + 1] << 8

    # 2-bit tiles (16 bytes each), tile numbers in the map are offset by $bb
    start = pointer(0x80C85F)
    tiles = decompress(rom[start:start + 0x1000])
    first_tile = 0x5e0 // 8
    colors = [word(pointer(0x80C8BF) + 2 * n) for n in range(32)]
    tilemap = pointer(0x80C91F)

    rows = [bytearray(256 * 3) for _ in range(224)]
    for cell in range(32 * 28):
        entry = word(tilemap + 2 * cell)
        if entry:
            entry = (entry + 0xbb) & 0xffff
        number = (entry & 0x3ff) - first_tile
        tile = tiles[number * 16:number * 16 + 16] if number >= 0 else b''
        palette = entry >> 10 & 7
        for y in range(8):
            line = 7 - y if entry & 0x8000 else y
            for x in range(8):
                bit = x if entry & 0x4000 else 7 - x
                value = 0
                if len(tile) == 16:
                    value = (tile[2 * line] >> bit & 1) | (tile[2 * line + 1] >> bit & 1) << 1
                color = colors[palette * 4 + value] if value else colors[0]
                pos = (cell % 32 * 8 + x) * 3
                rows[cell // 32 * 8 + y][pos:pos + 3] = bytes(
                    (color >> shift & 31) * 255 // 31 for shift in (0, 5, 10))
    return rows


# ---- sprites ----------------------------------------------------------------

BACKDROP = bytes((90, 90, 100))
OBJ_PALETTES = (0x88F7B9, 0x88F7D9, 0x88F7F9, 0x88F819,
                0x82D37F, 0x82D39F, 0x83FBDE, 0x82D3BF)


def _palette(rom, address):
    start = _offset(address)
    colors = []
    for n in range(16):
        c = rom[start + 2 * n] | rom[start + 2 * n + 1] << 8
        colors.append(bytes((c >> s & 31) * 255 // 31 for s in (0, 5, 10)))
    return colors


def _stream(rom, address):
    start = _offset(address)
    return decompress(rom[start:start + 0x8000])


def _canvas(width, height):
    return [bytearray(BACKDROP * width) for _ in range(height)]


def _draw(rows, art, number, x, y, colors, size=8, flip_x=False, flip_y=False):
    for ty in range(size // 8):
        for tx in range(size // 8):
            start = (number + ty * 16 + tx) * 32
            tile = art[start:start + 32]
            if len(tile) < 32:
                continue
            for j in range(8):
                planes = (tile[2 * j], tile[2 * j + 1], tile[16 + 2 * j], tile[17 + 2 * j])
                for i in range(8):
                    value = sum((p >> (7 - i) & 1) << n for n, p in enumerate(planes))
                    px, py = tx * 8 + i, ty * 8 + j
                    px = size - 1 - px if flip_x else px
                    py = size - 1 - py if flip_y else py
                    px, py = x + px, y + py
                    if value and 0 <= py < len(rows) and 0 <= px * 3 < len(rows[0]):
                        rows[py][px * 3:px * 3 + 3] = colors[value]


def _sheet(art, colors):
    height = (len(art) // 32 + 15) // 16 * 8
    rows = _canvas(128, height)
    for t in range(len(art) // 32):
        _draw(rows, art, t, t % 16 * 8, t // 16 * 8, colors)
    return _png(128, height, rows)


def sprite_pngs(rom):
    """Yield (name, png) for the common sheet, the opponents and Bub and Bob."""
    common = _stream(rom, 0x82A634)
    palettes = [_palette(rom, a) for a in OBJ_PALETTES]
    for n, colors in enumerate(palettes):
        yield 'common_palette%d' % n, _sheet(common, colors)

    for n in range(11):                                   # CharArtTbl
        entry = _offset(0x85BEA7) + 6 * n
        art = int.from_bytes(rom[entry:entry + 3], 'little')
        colors = int.from_bytes(rom[entry + 3:entry + 6], 'little')
        yield 'opponent%02d' % n, _sheet(_stream(rom, art), _palette(rom, colors))

    def word(address):
        start = _offset(address)
        return rom[start] | rom[start + 1] << 8

    # the result screen loads OppArt00 over tiles $50-$8f of the common sheet
    # ($6500 in VRAM). the frames of the win and lose animations expect it
    result_art = _stream(rom, 0x848A31)
    swapped = common[:0x50 * 32] + result_art + common[0x50 * 32 + len(result_art):]
    result_frames = set(range(13, 23)) | set(range(34, 58))

    def frame_sheet(table, count, base, art_for, colors_for):
        rows = _canvas(10 * 48, (count + 9) // 10 * 48)
        for frame in range(count):
            for part in (3, 2, 1, 0):
                position = word(table + 16 * frame + 4 * part)
                attr = word(table + 16 * frame + 4 * part + 2) ^ base
                if position & 0x8000:
                    continue
                art, number = art_for(frame, attr & 0x1ff)
                _draw(rows, art, number,
                      frame % 10 * 48 + (position & 0xff) - 4,
                      frame // 10 * 48 + (position >> 8) - 4,
                      colors_for(attr), 16 if part == 1 else 8,
                      bool(attr & 0x4000), bool(attr & 0x8000))
        return _png(10 * 48, len(rows), rows)

    # Bub and Bob: CharFrameSprites, 58 frames of four sprites, the second 16x16
    for name, base in (('bub', word(0x80E333)), ('bob', word(0x80E335))):
        yield name + '_frames', frame_sheet(
            0x80E527, 58, base,
            lambda frame, tile: (swapped if frame in result_frames else common, tile),
            lambda attr: palettes[attr >> 9 & 7])

    # opponents: two frame tables each (OppFrameTbls), own art at tile $180
    starts = [word(0x85DDA4 + 2 * i) for i in range(20)]
    base = word(0x85C2C8)
    for n in range(1, 11):
        entry = _offset(0x85BEA7) + 6 * n
        art = _stream(rom, int.from_bytes(rom[entry:entry + 3], 'little'))
        colors = _palette(rom, int.from_bytes(rom[entry + 3:entry + 6], 'little'))
        for layer in (0, 1):
            start = starts[2 * (n - 1) + layer]
            end = min([s for s in starts if s > start] + [0xDDA4])
            yield 'opponent%02d_frames%d' % (n, layer), frame_sheet(
                0x850000 | start, (end - start) // 16, base,
                lambda frame, tile: (art, tile - 0x180) if tile >= 0x180 else (common, tile),
                lambda attr: colors if attr & 0x1ff >= 0x180 else palettes[attr >> 9 & 7])


# ---- playfield: bubbles, box, launcher wheel and arrow ----------------------

BALL_TILES = 0x88A8B9       # 1536 bytes per cell value, 4 pre-shifted images
BALL_MASK = 0x8383A2        # 4 images, a zero pixel means "draw the bubble"
FRAME_TILES = 0x8389A2      # 4-bit tiles for the launcher, VRAM tile 4 onwards
WHEEL_MAPS = 0x839002       # 24 frames of 14 tilemap words
ARROW_TILES = 0x8392C2      # 64 frames of 11 tiles
ARROW_OFFSETS = 0x80AC5A    # per angle: offset into ARROW_TILES
ARROW_POSITIONS = 0x80AD5A  # per angle: 11 position words
BOX_MAPS = 0x80C61F         # per background: tilemap of the top bar and floor
PILLAR_MAPS = 0x80C7FF      # per background: tilemap of one side pillar
BACKGROUND_STYLES = 0x80C97F


def _word(rom, address):
    start = _offset(address)
    return rom[start] | rom[start + 1] << 8


def _long(rom, address):
    start = _offset(address)
    return int.from_bytes(rom[start:start + 3], 'little')


def _screen_colors(rom, index):
    """The 256 colors of a one-player round, as LoadRoundPalettes and the sprites set them."""
    words = [0] * 256

    def put(first, address, count):
        words[first:first + count] = [_word(rom, address + 2 * n) for n in range(count)]

    put(32, _long(rom, 0x80C5BF + 6 * index), 32)
    put(0, _long(rom, 0x80C8BF + 6 * index), 32)
    put(28, 0x829B63, 4)
    for n, address in enumerate(OBJ_PALETTES):
        put(128 + 16 * n, address, 16)
        if n < 4:
            put(64 + 16 * n, address, 16)
    return [bytes((c >> s & 31) * 255 // 31 for s in (0, 5, 10)) for c in words]


def _tile(data, number, bpp):
    """One tile as 8 rows of 8 color numbers."""
    tile = data[number * 8 * bpp:(number + 1) * 8 * bpp]
    if len(tile) < 8 * bpp:
        return [[0] * 8 for _ in range(8)]
    return [[sum((tile[16 * (p // 2) + 2 * y + (p & 1)] >> (7 - x) & 1) << p
                 for p in range(bpp)) for x in range(8)] for y in range(8)]


def _plot(rows, x, y, color):
    if 0 <= y < len(rows) and 0 <= x < len(rows[0]) // 3:
        rows[y][3 * x:3 * x + 3] = color


def _put_tile(rows, pixels, x, y, colors, base=0, flip_x=False, flip_y=False):
    for py in range(8):
        for px in range(8):
            value = pixels[7 - py if flip_y else py][7 - px if flip_x else px]
            if value:
                _plot(rows, x + px, y + py, colors[base + value])


def _draw_ball(rows, rom, value, x, y, colors):
    """Cell value 1-12. The image is 3 x 2 tiles, stored column by column."""
    art = rom[_offset(BALL_TILES) + 1536 * value:][:384]
    mask = rom[_offset(BALL_MASK):][:384]
    for t in range(6):
        pixels, holes = _tile(art, t, 8), _tile(mask, t, 8)
        for py in range(8):
            for px in range(8):
                if not holes[py][px]:
                    _plot(rows, x + t // 2 * 8 + px, y + t % 2 * 8 + py,
                          colors[pixels[py][px]])


# blocks of ObjPalBoss that the game uses for cell value 12 on the Super Drunk
# stage: health 9-12, 5-8, 1-4, 0, and the flash after a hit
BOSS_BUBBLE_COLORS = (0x180, 0x1a0, 0x1c0, 0x1e0, 0x100)
BOSS_PALETTES = 0x88F739


def bubbles_png(rom):
    """Top row: board images of cell values 1 to 11. Middle row: value 12, the
    bubbles around Super Drunk, in the order above. Bottom row: the three frames of
    the wild shot, a sprite that is also value 12 while loaded and in flight."""
    colors = _screen_colors(rom, 0)
    rows = _canvas(11 * 20, 60)
    for value in range(1, 12):
        _draw_ball(rows, rom, value, (value - 1) * 20 + 2, 2, colors)
    for n, block in enumerate(BOSS_BUBBLE_COLORS):
        boss = list(colors)
        boss[64:80] = _palette(rom, BOSS_PALETTES + block)
        _draw_ball(rows, rom, 12, n * 20 + 2, 22, boss)
    # BallSpriteTiles gives value 12 tile $166, sprite palette 2. $082c adds 0, 2 or 4
    common = _stream(rom, 0x82A634)
    for n in range(3):
        _draw(rows, common, 0x166 + 2 * n, n * 20 + 2, 42,
              _palette(rom, OBJ_PALETTES[2]), size=16)
    return _png(11 * 20, 60, rows)


def _draw_arrow(rows, rom, angle, colors, dx=0, dy=0):
    index = (angle ^ 0x7f) & 0x7f
    flip = bool((angle ^ 0x7f) & 0x40)
    art = rom[_offset(ARROW_TILES) + _word(rom, ARROW_OFFSETS + 2 * index):][:11 * 32]
    for n in range(11):
        position = (_word(rom, ARROW_POSITIONS + 22 * index + 2 * n) + 0x9158) & 0xffff
        _put_tile(rows, _tile(art, n, 4), (position & 0xff) + dx,
                  (position >> 8) + dy, colors, 128 + 16 * 4, flip)


def arrow_png(rom):
    """The arrow at every 12th angle, from 4 (far left) to 124."""
    colors = _screen_colors(rom, 0)
    angles = range(4, 125, 12)
    rows = _canvas(len(angles) * 64, 96)
    for n, angle in enumerate(angles):
        # the pivot is at about (128, 166) on the screen
        _draw_arrow(rows, rom, angle, colors, n * 64 + 32 - 128, 48 - 166)
    return _png(len(angles) * 64, 96, rows)


def playfield_png(rom, index, angle=64):
    """Scenery, box, launcher wheel and arrow of a one-player round."""
    colors = _screen_colors(rom, index)
    # the scenery layer is not scrolled, so it shows one line higher than the box
    rows = _background_rows(rom, index)
    rows = rows[1:] + rows[-1:]

    vram = bytearray(0x10000)

    def upload(word_address, data):
        vram[2 * word_address:2 * word_address + len(data)] = data

    start = _offset(FRAME_TILES)
    upload(0x0040, rom[start:start + 0x660])
    upload(0x0960, _stream(rom, _long(rom, 0x80C55F + 6 * index))[:0xA00])
    upload(0x1000, _stream(rom, _long(rom, 0x80C73F + 6 * index))[:0x280])

    def cell(entry, column, row):
        # below the box the game scrolls the layer up by 24 lines
        y = row * 8 if row < 21 else row * 8 - 24
        _put_tile(rows, _tile(vram, entry & 0x3ff, 4), column * 8, y, colors,
                  (entry >> 10 & 7) * 16, entry & 0x4000, entry & 0x8000)

    box = _long(rom, BOX_MAPS + 6 * index)
    for first_row, offset, count in ((3, 0, 0x20), (24, 0x100, 0xA0), (29, 0x40, 0x60)):
        for n in range(count):
            entry = _word(rom, box + offset + 2 * n)
            if entry:
                cell(entry + 0x895, n % 32, first_row + n // 32)

    # side pillars: a 17-row map of 256-color tiles, mirrored for the right side
    pillar = _long(rom, PILLAR_MAPS + 6 * index)
    mirror = (_word(rom, BACKGROUND_STYLES + 2 * index) & 0x10) << 10
    for n in range(17):
        entry = _word(rom, pillar + 2 * n)
        if entry:
            entry += 0x7f
        for column, value in ((9, entry), (22, entry ^ mirror)):
            if value & 0x3ff:
                pixels = _tile(vram[0x2000:], (value & 0x3ff) - 0x80, 8)
                _put_tile(rows, pixels, column * 8, (4 + n) * 8, colors, 0,
                          value & 0x4000, value & 0x8000)

    frame = ((angle & 0x7e) % 0x30) // 2
    offsets = (0x004, 0x042, 0x044, 0x080, 0x082, 0x084, 0x00a,
               0x00c, 0x04a, 0x04c, 0x04e, 0x08a, 0x08c, 0x08e)
    for n, offset in enumerate(offsets):
        word = 0x5ee0 - 0x5c00 + (0xd8 + offset) // 2
        entry = (_word(rom, WHEEL_MAPS + 28 * frame + 2 * n) + 0x0c03) & 0xffff
        cell(entry, word % 32, word // 32)

    _draw_arrow(rows, rom, angle, colors)
    return _png(256, 224, rows)


# ---- menu text --------------------------------------------------------------

MENU_FONT = 0x89D886        # 2-bit tiles; tile number n in a map is tile n-1 here
TEXT_MAPS = 0x89E8C1        # tilemap rectangles for characters and sentences
MESSAGE_GROUPS = 0x8F9678   # 11 lists of pointers to message records
MESSAGE_END = 0x8F9676      # end of the last list
GLYPHS = 0x8F9304           # offset into TEXT_MAPS of each password character


def _text_block(rows, rom, font, offset, x, y, width, height):
    colors = [bytes(c) for c in ((60, 60, 120), (255, 255, 255), (0, 0, 0), (160, 160, 255))]
    for n in range(width * height):
        entry = _word(rom, TEXT_MAPS + offset + 2 * n)
        number = (entry & 0x3ff) - 1
        if number >= 0:
            _put_tile(rows, _tile(font, number, 2), x + n % width * 8, y + n // width * 8,
                      colors, 0, entry & 0x4000, entry & 0x8000)


def _messages(rom):
    """(width, height, offset) of every block the message lists point to."""
    starts = [_word(rom, MESSAGE_GROUPS + 2 * n) for n in range(11)]
    records = []
    for start, end in zip(starts, starts[1:] + [MESSAGE_END & 0xffff]):
        records += [_word(rom, 0x8F0000 + a) for a in range(start, end, 2)]
    order = sorted(set(records))
    seen = []
    for record in records:
        # a record is a screen position, then one pointer per variant
        after = order.index(record) + 1
        end = order[after] if after < len(order) else record + 4
        for pointer in range(record + 2, end, 2):
            header = 0x8F0000 + _word(rom, 0x8F0000 + pointer)
            block = tuple(_word(rom, header + 2 * n) for n in range(3))
            if block not in seen and block[0] <= 32 and block[1] <= 28:
                seen.append(block)
    return seen


def text_pngs(rom):
    """Yield (name, png): the password characters and every menu message."""
    font = _stream(rom, MENU_FONT)

    def canvas(width, height):
        return [bytearray((60, 60, 120) * width) for _ in range(height)]

    rows = canvas(8 * 20, 4 * 20)
    for code in range(32):
        _text_block(rows, rom, font, _word(rom, GLYPHS + 2 * code),
                    code % 8 * 20 + 2, code // 8 * 20 + 2, 2, 2)
    yield 'password_characters', _png(8 * 20, 4 * 20, rows)

    placed, x, y, tallest = [], 0, 0, 0
    for width, height, offset in _messages(rom):
        if x + width * 8 > 800:
            x, y, tallest = 0, y + tallest + 6, 0
        placed.append((offset, x, y, width, height))
        x, tallest = x + width * 8 + 16, max(tallest, height * 8)
    rows = canvas(800, y + tallest)
    for block in placed:
        _text_block(rows, rom, font, *block)
    yield 'menu_messages', _png(800, y + tallest, rows)
