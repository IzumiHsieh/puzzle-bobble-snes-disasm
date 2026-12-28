#!/usr/bin/env python3
"""Turn assets/levels/levels.json into the level data the assembly includes."""

import json
import os
import sys

from level_codec import LevelError, encode, warnings

SOURCE = 'assets/levels/levels.json'
OUT = 'build/levels/level_data.bin'


def main():
    try:
        with open(SOURCE, encoding='utf-8-sig') as f:
            levels = json.load(f)
        data = encode(levels)
    except (OSError, ValueError, TypeError, LevelError) as e:
        sys.exit('%s: %s' % (SOURCE, e))
    for note in warnings(levels):
        print('%s: warning: %s' % (SOURCE, note))
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, 'wb') as f:
        f.write(data)


if __name__ == '__main__':
    main()
