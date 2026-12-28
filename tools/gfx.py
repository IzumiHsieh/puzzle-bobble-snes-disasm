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
    return _png(256, 224, rows)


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

    # opponents: two frame tables each (D_85DDA4), own art at tile $180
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
