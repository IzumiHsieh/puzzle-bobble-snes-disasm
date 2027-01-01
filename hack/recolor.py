"""Changes to the original art: orange and violet dragons, and boxes and signs in the light of
the evening. Only colors change. They are the squares on top of each picture, so this script
has no original data in it."""
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', 'tools'))
from gfx import _png                    # noqa: E402
from graphics_codec import address      # noqa: E402
from romfile import parse_range         # noqa: E402
from text_codec import read_png         # noqa: E402

# sprites/common.png has 8 rows of 16 colors. Number 0 is not visible
BUB = {5: '6b1c08', 6: 'a8380c', 7: 'dc5c14', 8: 'ff8c28', 9: 'ffcc7c'}      # dark to light
BOB = {5: '34246c', 6: '5840a4', 7: '7c64d0', 8: 'a490f4', 9: 'd8d0ff'}

# The dragons outside of the rounds have colors of their own. No picture in assets/graphics has
# them, so they are changed in the extracted data: (address, {number of the color: color})
OTHER_DRAGONS = (
    ('83FBBE', BUB),                                                            # menu
    ('8DFB25', BUB),                                                            # GOOD NIGHT
    ('8DD7E8', {2: BUB[5], 3: BUB[6], 4: BUB[7], 5: BUB[8]}),                   # portraits
    ('8DD808', {2: BOB[6], 3: BOB[7], 4: BOB[8], 5: BOB[9]}),
    ('8DD908', {2: BUB[5], 3: BUB[6], 4: BUB[7], 5: BUB[8]}),
    ('8DD928', {1: BOB[5], 2: BOB[6], 3: BOB[7], 4: BOB[8], 5: BOB[9]}),
    ('8DECB9', BUB),                                                            # credits
    ('89D846', {6: BUB[6], 7: BUB[7], 8: BUB[8], 9: BUB[9]}),                   # title
    ('89D866', {6: BOB[6], 7: BOB[7], 8: BOB[8], 9: BOB[9]}),
    # the drawings before the title have a list of small palettes
    ('89CA0D', {**{n: BUB[8] for n in (2, 6, 10)}, **{n: BOB[8] for n in (22, 26, 30)}}),
)

# the light on each box, in percent of red, green and blue
LIGHT = {'frame00': (100, 84, 84), 'frame04': (100, 78, 80), 'frame02': (92, 76, 96),
         'frame03': (98, 72, 74), 'frame08': (92, 66, 76), 'frame05': (80, 64, 84),
         'frame07': (72, 62, 90), 'frame12': (88, 68, 84), 'frame09': (60, 62, 92),
         'frame11': (74, 74, 100), 'frame10': (66, 70, 100), 'frame06': (60, 72, 92),
         'frame01': (62, 64, 100), 'frame13': (100, 88, 88)}
# hud/score.png: 2UP and 1UP, light and dark
PLAYERS = {4: 'c4b4ff', 5: '5c44a8', 6: 'ffa040', 7: 'a8440c'}
# hud/signs.png: letters, their shadow, sign
SIGNS = 'fff4d8', 'f08850', '8c2c58'


def _rgb(text):
    return tuple(int(text[n:n + 2], 16) for n in (0, 2, 4))


def _edit(path, change):
    """change: takes {(column, row): color} of the squares on top, returns the new colors."""
    with open(path, 'rb') as f:
        width, height, rows = read_png(f.read())
    rows = [[tuple(c) for c in row] for row in rows]
    for (column, row), color in change(
            lambda column, row: rows[8 * row + 4][8 * column + 4][:3]).items():
        for line in rows[8 * row:8 * row + 8]:
            line[8 * column:8 * column + 8] = [tuple(color) + (255,)] * 8
    with open(path, 'wb') as f:
        f.write(_png(width, height, [b''.join(bytes(c[:3]) for c in row) for row in rows]))


def _patch(name, colors):
    """Change colors in an extracted file. name: their address in the ROM"""
    with open(os.path.join(HERE, '..', 'tools', 'rip_list.json')) as f:
        files = [(parse_range(i['range']), i['asset_path'])
                 for i in json.load(f)['assets'] if i['type'] == 'raw']
    place = address(name)
    first, path = next((first, path) for (first, size), path in files
                       if first <= place < first + size)
    with open(path, 'r+b') as f:
        for n, color in colors.items():
            r, g, b = (v * 31 // 255 for v in _rgb(color))
            f.seek(place - first + 2 * n)
            f.write((r | g << 5 | b << 10).to_bytes(2, 'little'))


def recolor():
    """Runs in the copy of the project that becomes the hack."""
    graphics = 'assets/graphics'
    for name, colors in OTHER_DRAGONS:
        _patch(name, colors)
    _edit(graphics + '/sprites/common.png', lambda get: {
        (n, row): _rgb(c) for row, colors in ((5, BUB), (6, BOB)) for n, c in colors.items()})
    for name, light in LIGHT.items():
        _edit('%s/boxes/%s.png' % (graphics, name), lambda get: {
            (n, 0): [v * part // 100 for v, part in zip(get(n, 0), light)]
            for n in range(1, 16) if get(n, 0) != (255, 0, 255)})
    _edit(graphics + '/hud/signs.png', lambda get: {(n, 0): _rgb(c) for n, c in enumerate(SIGNS)})
    _edit(graphics + '/hud/score.png', lambda get: {(n, 0): _rgb(c) for n, c in PLAYERS.items()})
