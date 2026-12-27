#!/usr/bin/env python3
"""Export the level data from your ROM to JSON for pb_round.py.

  python3 pb_levels.py ROM pb_levels.json

Each level has its color mask (used for random balls) and its rows, drawn one
character per half-ball position:
  . empty   1-8 color   ? random   F fire   W water   T thunder   S Super Drunk
Colors: 1 black 2 red 3 yellow 4 green 5 purple 6 orange 7 blue 8 white.
"demo" is the intro, "100" is the Super Drunk stage.
"""
import json, sys

COLORS = 'black red yellow green purple orange blue white'.split()
SYMBOLS = '.12345678?FWTS'                    # nibbles 0-D

def level(rom, entry):
    data = rom[0x8200 + 35*entry : 0x8200 + 35*(entry+1)]
    nibbles = iter(n for b in data[1:] for n in (b >> 4, b & 15))
    rows = []
    for r in range(9):                        # rows of 8 and 7 balls, 68 cells
        line = [' '] * 15
        for h in range(r % 2, 15, 2):
            line[h] = SYMBOLS[next(nibbles)]
        rows.append(''.join(line).rstrip())
    colors = [COLORS[c-1] for c in range(1, 9) if data[0] & (1 << (8-c))]
    return {'mask': f'0x{data[0]:02X}', 'colors': colors, 'rows': rows}

def main():
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    with open(sys.argv[1], 'rb') as f:
        rom = f.read()
    if len(rom) % 1024 == 512:
        rom = rom[512:]
    levels = {'demo': level(rom, 0)}
    for rnd in range(1, 101):
        levels[str(rnd)] = level(rom, 1 if rnd == 100 else rnd + 1)
    with open(sys.argv[2], 'w') as f:
        json.dump(levels, f, indent=1)
        f.write('\n')

if __name__ == '__main__':
    main()
