"""Changes to the original art: orange and violet dragons, and boxes and signs in the light of
the evening. Only colors change, so this script has no original data in it."""
import json
import os
import zlib

from build_graphics import AssetData
from graphics_codec import MAGENTA, address, pictures
from layout_codec import BOXES, SIGN_COLORS
from romfile import parse_range

# {number in their palette: color}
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
    ('89D826', {4: '24103a', 5: '30183e', 6: '3a1e46', 7: '40224c'}),            # their shadows
    # the drawings before the title have a list of small palettes
    ('89CA0D', {**{n: BUB[8] for n in (2, 6, 10)}, **{n: BOB[8] for n in (22, 26, 30)}}),
)

# the light on each box, in percent of red, green and blue
LIGHT = {'frame00': (100, 84, 84), 'frame04': (100, 78, 80), 'frame02': (92, 76, 96),
         'frame03': (98, 72, 74), 'frame08': (92, 66, 76), 'frame05': (80, 64, 84),
         'frame07': (72, 62, 90), 'frame12': (88, 68, 84), 'frame09': (60, 62, 92),
         'frame11': (74, 74, 100), 'frame10': (66, 70, 100), 'frame06': (60, 72, 92),
         'frame01': (62, 64, 100), 'frame13': (100, 88, 88)}
# numbers in the palette of hud/score.png: 2UP and 1UP, light and dark
PLAYERS = {4: 'c4b4ff', 5: '5c44a8', 6: 'ffa040', 7: 'a8440c'}
# hud/signs.png: letters, their shadow, sign
SIGNS = 'fff4d8', 'f08850', '8c2c58'


# the logo of the title: letters in the light of the sun, on an evening cloud. {old: new}
LOGO = {1: '1c0c30', 2: '34184c', 3: '5a3078', 4: 'a4609c', 5: 'd88a9c', 6: '8c5096', 7: '5c3886',
        8: 'ffe9a8', 9: '8c4484', 10: '9c2c30', 11: 'e85c34', 12: 'f88c40', 13: 'ffb45c',
        14: 'ffdc98', 15: 'fff8e0'}
# the drawings before the title, and the title before its background appears: (address, {...})
INTRO = (('89CA0D', {**{n: '5f3a82' for n in (0, 4, 8, 16)}, **{n: 'f08850' for n in (11, 18)}}),
         ('89CA35', {**{n: '5f3a82' for n in (0, 4, 8, 12, 16)},
                     **{n: 'f08850' for n in (11, 15, 19)}}))


def _rgb(text):
    return tuple(int(text[n:n + 2], 16) for n in (0, 2, 4))


def _patch(name, colors):
    """Change colors in the extracted data. name: their address in the ROM. colors: {number: new
    color as text, or percent of red, green and blue}"""
    with open('tools/rip_list.json') as f:
        files = [(parse_range(i['range']), i['asset_path'])
                 for i in json.load(f)['assets'] if i['type'] == 'raw']
    place = address(name)
    first, path = next((first, path) for (first, size), path in files
                       if first <= place < first + size)
    with open(path, 'r+b') as f:
        for n, color in colors.items():
            f.seek(place - first + 2 * n)
            if isinstance(color, str):
                rgb = _rgb(color)
            else:
                old = int.from_bytes(f.read(2), 'little')
                if old == MAGENTA:      # not used
                    continue
                rgb = [(old >> s & 31) * 255 // 31 * part // 100
                       for s, part in zip((0, 5, 10), color)]
                f.seek(place - first + 2 * n)
            r, g, b = ((v * 31 + 127) // 255 for v in rgb)
            f.write((r | g << 5 | b << 10).to_bytes(2, 'little'))


def _logo():
    """Give the picture of the logo a new palette."""
    path = 'assets/title/logo.png'
    with open(path, 'rb') as f:
        png = f.read()
    start = png.index(b'PLTE')
    size = int.from_bytes(png[start - 4:start], 'big')
    colors = bytearray(png[start + 4:start + 4 + size])
    for n, color in LOGO.items():
        colors[3 * n:3 * n + 3] = _rgb(color)
    chunk = b'PLTE' + colors
    with open(path, 'wb') as f:
        f.write(png[:start] + chunk + zlib.crc32(chunk).to_bytes(4, 'big')
                + png[start + 8 + size:])


def recolor():
    """Runs in the copy of the project that becomes the hack."""
    for name, colors in OTHER_DRAGONS:
        _patch(name, colors)
    _patch('82D39F', BUB)
    _patch('83FBDE', BOB)
    for name, colors in INTRO:
        _patch(name, colors)
    _logo()
    for box in BOXES:
        light = LIGHT[os.path.basename(box.path)]
        _patch(box.colors, {n: light for n in range(1, 16)})
    _patch(SIGN_COLORS, {n: color for n, color in enumerate(SIGNS, 1)})
    _patch('83EB9E', PLAYERS)
    # draw all pictures again, so that they have the new colors too
    for path, png in pictures(AssetData()):
        with open('assets/graphics/%s.png' % path, 'wb') as f:
            f.write(png)
