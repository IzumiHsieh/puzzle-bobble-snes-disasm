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
