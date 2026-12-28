#!/usr/bin/env python3
"""Export the level data from your ROM to JSON for pb_round.py.

  python3 pb_levels.py ROM pb_levels.json

Each level has the colors its random balls can take and its rows, drawn one
character per half-ball position:
  . empty   1-8 color   ? random   F fire   W water   T thunder   S Super Drunk
Colors: 1 black 2 red 3 yellow 4 green 5 purple 6 orange 7 blue 8 white.
"demo" is the intro, "100" is the Super Drunk stage.

"make rip" writes the same file to assets/levels/levels.json, which the build
reads back, so pb_round.py can also predict rounds of an edited game.
"""
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
from level_codec import to_json

def main():
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    with open(sys.argv[1], 'rb') as f:
        rom = f.read()
    if len(rom) % 1024 == 512:
        rom = rom[512:]
    with open(sys.argv[2], 'w') as f:
        f.write(to_json(rom[0x8200:0x8200 + 35 * 101]))

if __name__ == '__main__':
    main()
