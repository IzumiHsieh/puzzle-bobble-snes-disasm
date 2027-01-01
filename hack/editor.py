#!/usr/bin/env python3
"""The level editor for the hack (make editor in this branch).

It shows the graphics of the hack, writes hack/levels.json and builds the hack. That file only
gets the levels that are not the original ones, so it has no data of the original ROM.
"""
import json
import os
import sys

import build
sys.path.insert(0, os.path.join(build.ROOT, 'tools'))
import level_editor                     # noqa: E402


def parse(data):
    return build.add_levels(data.decode('utf-8-sig'))


def dump(levels):
    with open(build.ORIGINAL) as f:
        original = json.load(f)
    return (json.dumps({n: v for n, v in levels.items() if v != original[n]}, indent=1)
            + '\n').encode()


if __name__ == '__main__':
    build.prepare()
    level_editor.LEVELS = 'hack/levels.json'
    level_editor.ASSETS = 'build/sunset/assets'
    level_editor.BUILD, level_editor.ROM = ['make', 'sunset'], 'build/rom/sunset.sfc'
    level_editor.parse, level_editor.dump = parse, dump
    level_editor.main()
