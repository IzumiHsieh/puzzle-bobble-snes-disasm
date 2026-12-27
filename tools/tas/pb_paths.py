#!/usr/bin/env python3
"""Export the shot path tables from your ROM to JSON for pb_solver.py.

  python3 pb_paths.py ROM pb_paths.json
"""
import json, sys

def pos(cell, parity):
    r = cell >> 4
    return [r, (cell & 14) | ((r ^ parity) & 1)]

def main():
    rom = open(sys.argv[1], 'rb').read()
    if len(rom) % 1024 == 512:
        rom = rom[512:]
    paths = {}
    for p, table in enumerate((0x8FCF, 0xC819)):
        paths[str(p)] = {}
        for angle in range(4, 125):
            y = int.from_bytes(rom[table+2*angle:table+2*angle+2], 'little')
            steps = []
            while True:
                c, t, land = rom[y:y+3]
                steps.append([None if c == 0xFF else pos(c, p), t, pos(land, p)])
                if c == 0xFF:
                    break
                y += 3
            paths[str(p)][str(angle)] = steps
    with open(sys.argv[2], 'w') as f:
        json.dump({'paths': paths}, f)

if __name__ == '__main__':
    main()
