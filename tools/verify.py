#!/usr/bin/env python3
"""Compare the built ROM with the vanilla ROM."""

import sys

from romfile import find_vanilla, read_rom


def main():
    built = read_rom(sys.argv[1])
    vanilla = read_rom(find_vanilla())
    if built == vanilla:
        print('OK: identical to the vanilla ROM')
        return
    if len(built) != len(vanilla):
        print('size differs: built %d, vanilla %d' % (len(built), len(vanilla)))
    diff = [i for i, (a, b) in enumerate(zip(built, vanilla)) if a != b]
    print('%d bytes differ' % len(diff))
    for i in diff[:20]:
        addr = (0x80 + i // 0x8000) << 16 | 0x8000 | i % 0x8000
        print('  $%06X: built $%02x, vanilla $%02x' % (addr, built[i], vanilla[i]))
    if len(diff) > 20:
        print('  ...')
    sys.exit(1)


if __name__ == '__main__':
    main()
