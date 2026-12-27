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
    assert pos == len(data), 'stream length does not match'
    return bytes(out)


def tiles_png(data, columns=16):
    """4bpp SNES tiles as a grayscale indexed PNG (game palettes not applied)."""
    count = len(data) // 32
    width, height = columns * 8, (count + columns - 1) // columns * 8
    pixels = [bytearray(width) for _ in range(height)]
    for t in range(count):
        tile = data[t * 32:t * 32 + 32]
        for y in range(8):
            planes = (tile[2 * y], tile[2 * y + 1], tile[16 + 2 * y], tile[17 + 2 * y])
            for x in range(8):
                value = sum((p >> (7 - x) & 1) << n for n, p in enumerate(planes))
                pixels[t // columns * 8 + y][t % columns * 8 + x] = value

    def chunk(kind, body):
        return (struct.pack('>I', len(body)) + kind + body
                + struct.pack('>I', zlib.crc32(kind + body)))

    palette = bytes(v * 17 for v in range(16) for _ in range(3))
    rows = b''.join(b'\0' + bytes(row) for row in pixels)
    return (b'\x89PNG\r\n\x1a\n'
            + chunk(b'IHDR', struct.pack('>IIBBBBB', width, height, 8, 3, 0, 0, 0))
            + chunk(b'PLTE', palette)
            + chunk(b'IDAT', zlib.compress(rows, 9))
            + chunk(b'IEND', b''))
