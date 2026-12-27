#!/usr/bin/env python3
"""Recalculate the checksum in the SNES header."""

import sys
import zlib

CHECKSUM = 0x7FDC


def main():
    path = sys.argv[1]
    with open(path, 'rb') as f:
        rom = bytearray(f.read())
    rom[CHECKSUM:CHECKSUM + 4] = b'\xff\xff\x00\x00'
    total = sum(rom) & 0xFFFF
    rom[CHECKSUM:CHECKSUM + 2] = (total ^ 0xFFFF).to_bytes(2, 'little')
    rom[CHECKSUM + 2:CHECKSUM + 4] = total.to_bytes(2, 'little')
    with open(path, 'wb') as f:
        f.write(rom)
    print('SNES checksum: 0x%04X  CRC32: 0x%08X' % (total, zlib.crc32(rom)))


if __name__ == '__main__':
    main()
