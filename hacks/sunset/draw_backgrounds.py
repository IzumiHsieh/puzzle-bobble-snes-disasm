#!/usr/bin/env python3
"""Draw the backgrounds of the sunset hack into hacks/sunset/assets/graphics/backgrounds.

The evening goes on from one group of rounds to the next. Every picture follows the rules in
docs/hacking/graphics.md: 8x8 squares with 3 colors and the one behind everything (here the
dark foreground, FRONT), and few different squares. That is why the hills are mirrored and
repeat: an equal or mirrored square is stored once.

usage: hacks/sunset/draw_backgrounds.py [name ...]
"""
import math
import os
import random
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'tools'))
from graphics_codec import picture      # noqa: E402

OUT = os.path.join(HERE, 'assets', 'graphics', 'backgrounds')
BOARD = (80, 32, 176, 224)              # the part behind the board, which is darker
BAYER = (0, 8, 2, 10), (12, 4, 14, 6), (3, 11, 1, 9), (15, 7, 13, 5)


def rgb(text):
    r, g, b = (int(text[n:n + 2], 16) * 31 // 255 for n in (0, 2, 4))
    return r | g << 5 | b << 10


def mix(a, b, part):
    """Color a with a part of color b."""
    return sum(round((a >> s & 31) * (1 - part) + (b >> s & 31) * part) << s for s in (0, 5, 10))


def wave(x, period, *parts):
    """A curve that repeats after `period` and is mirrored in its middle.
    parts: (how often it goes up and down in a period, how high)"""
    return sum(high * math.cos(2 * math.pi * times * (x + .5) / period) for times, high in parts)


class Scene:
    def __init__(self, front, height=224):
        self.front, self.height = rgb(front), height
        self.rows = [[self.front] * 256 for _ in range(height)]

    def dot(self, x, y, color):
        if 0 <= y < self.height:
            self.rows[y][x % 256] = color

    def art(self, x, y, lines, colors):
        """A small drawing. colors: {character: color}"""
        for dy, line in enumerate(lines):
            for dx, c in enumerate(line):
                if c in colors:
                    self.dot(x + dx, y + dy, colors[c])

    def sky(self, *stops, soft=16):
        """stops: (color, line where it begins). The change before it takes `soft` lines."""
        for y in range(self.height):
            n = max(i for i, (_, top) in enumerate(stops) if y >= top or i == 0)
            for x in range(256):
                c = stops[n][0]
                if n + 1 < len(stops) and y >= stops[n + 1][1] - soft:
                    part = (y - stops[n + 1][1] + soft + .5) / soft
                    if BAYER[y % 4][x % 4] + .5 < part * 16:
                        c = stops[n + 1][0]
                self.rows[y][x] = c

    def disc(self, cx, cy, radius, color, test=lambda x, y: True):
        for y in range(cy - radius, cy + radius):
            for x in range(cx - radius, cx + radius):
                if (x - cx + .5) ** 2 + (y - cy + .5) ** 2 < radius ** 2 and test(x, y):
                    self.dot(x, y, color)

    def land(self, top, color, where=range(256)):
        """Fill everything below the line y = top(x)."""
        for x in where:
            for y in range(max(0, round(top(x))), self.height):
                self.dot(x, y, color)

    def dim(self, colors, areas=(BOARD,)):
        """Make the part behind the board darker. colors: {color: darker one}"""
        for left, top, right, bottom in areas:
            for row in self.rows[top:min(bottom, self.height)]:
                row[left:right] = [colors.get(c, c) for c in row[left:right]]


def pine(scene, x, bottom, size, color):
    """A fir tree, mirrored around x."""
    for n in range(size):
        y, step = bottom - size + n, size // 4
        wide = 1 + (n % step) * .55 + n // step * size / 22 if n < size - 3 else 1
        for dx in range(round(wide)):
            scene.dot(x + dx, y, color)
            scene.dot(x - 1 - dx, y, color)


SPARKLE = ('...o...', '...o...', '..ooo..', 'ooo*ooo', '..ooo..', '...o...', '...o...')


def stars(scene, color, bright, top, bottom, count, seed, free=lambda x, y: True):
    """Stars in few different squares: 5 small kinds and a big one."""
    dice = random.Random(seed)
    spots = [(x, y) for y in range(top, bottom, 8) for x in range(0, 256, 8) if free(x, y)]
    for n, (x, y) in enumerate(dice.sample(spots, count)):
        if n % 9 == 0:
            scene.art(x, y, SPARKLE, {'o': color, '*': bright})
        else:
            dx, dy = ((1, 2), (5, 1), (3, 5), (6, 6), (2, 3))[n % 5]
            scene.dot(x + dx, y + dy, bright if n % 5 < 2 else color)


# small drawings. o: dark, *: light
BIRD = ('o.....o', '.oo.oo.', '...o...')
MILL = ('.....oooooo.....', '....oooooooo....', '....oooooooo....', '...oooooooooo...',
        '...oooooooooo...', '...oooo**oooo...', '...oooo**oooo...', '...oooooooooo...')


def streaks(scene, color, spots, over=None):
    """Long flat clouds, in pieces of 8 pixels: (column, line, how many columns)."""
    for left, y, count in spots:
        for n in range(count):
            for x in range(8):
                k = x if n == 0 else 7 - x if n == count - 1 else 7
                thick = 3 if k > 5 else 2 if k > 3 else 1 if k > 0 else 0
                for dy in range(thick):
                    yy = y + 3 - thick // 2 + dy
                    if over is None or scene.rows[yy][(8 * (left + n) + x) % 256] in over:
                        scene.dot(8 * (left + n) + x, yy, color)


def water(scene, top, base, dashes, seed):
    """Water below the line `top`, with lines of light. dashes: (color, left, right, part)"""
    for y in range(top, scene.height):
        for x in range(256):
            scene.dot(x, y, base)
    for color, left, right, part in dashes:
        dice = random.Random(seed)
        kinds = [[(dice.randrange(3), dice.randrange(5, 8)) for _ in range(4)] for _ in range(4)]
        for y in range(top, scene.height, 8):
            for x in range(left, right, 8):
                if dice.random() < part:
                    for n, (start, end) in enumerate(dice.choice(kinds)):
                        if n % 2 == 0 or part > .8:
                            for dx in range(start, end):
                                scene.dot(x + dx, y + 2 * n, color)


SCENES = {}


def scene(function):
    SCENES[function.__name__] = function
    return function


@scene
def bg00():
    """Rounds 1-8: the sun over the hills."""
    s = Scene('24142f')
    plum, rose, orange, gold = rgb('6b3f86'), rgb('c0507a'), rgb('f57f4a'), rgb('ffc765')
    sun, far = rgb('fff3bd'), rgb('a8405f')
    s.sky((plum, 0), (rose, 48), (orange, 96), (gold, 136))
    s.disc(216, 120, 28, sun)
    streaks(s, orange, ((25, 120, 5), (23, 136, 4), (1, 112, 6), (5, 128, 4)), (sun, gold, orange))
    streaks(s, rose, ((0, 72, 5), (26, 64, 6), (3, 88, 4), (23, 80, 5)), (orange, rose))
    s.land(lambda x: 156 + wave(x, 128, (1, 6), (2, 4), (3, 2)), far)
    s.land(lambda x: 182 + wave(x + 32, 128, (1, 7), (3, 2)), s.front)
    for x in (8, 24, 40, 200, 240):
        pine(s, x, 190, 24, s.front)
    s.dim({plum: rgb('38264f'), rose: rgb('5c2e50'), orange: rgb('7c3e48'), gold: rgb('7c3e48'),
           sun: rgb('7c3e48'), far: rgb('4b2340')})
    return s


@scene
def bg04():
    """Rounds 9-15: the sun sinks into a lake."""
    s = Scene('231329')
    rose, orange, gold = rgb('b8486f'), rgb('f0703f'), rgb('ffb24d')
    sun, far, sea, deep = rgb('fff0a8'), rgb('96405f'), rgb('c65a55'), rgb('8b3a5c')
    s.sky((rose, 0), (orange, 56), (gold, 112))
    s.disc(40, 136, 32, sun)
    streaks(s, orange, ((0, 112, 6), (4, 120, 5), (22, 112, 7), (26, 96, 5)), (sun, gold, orange))
    streaks(s, rose, ((24, 48, 6), (1, 64, 6), (28, 72, 4)), (orange, rose))
    s.land(lambda x: 130 + wave(x, 128, (1, 5), (2, 2)), far, range(72, 256))
    water(s, 136, deep, ((sea, 0, 256, .55),), 3)
    for y in range(136, 192, 8):
        for n, dx in enumerate((3, 0, 2, 5)):
            wide = 24 - (y - 136) // 8 * 2 - dx
            for x in range(40 - wide, 40 + wide):
                s.dot(x, y + 2 * n, gold)
    s.land(lambda x: 200 + wave(x, 64, (1, 3), (3, 1)), s.front)
    for x in (200, 216, 248):
        pine(s, x, 208, 48 if x == 216 else 32, s.front)
    for x in range(1, 72, 5):                                           # reeds
        for y in range(184 + x * 7 % 11, 208):
            s.dot(x + (y < 192), y, s.front)
    s.dim({rose: rgb('4f2744'), orange: rgb('6b3440'), gold: rgb('7e4444'), sun: rgb('7e4444'),
           far: rgb('432038'), sea: rgb('5a2c42'), deep: rgb('3d1d38')})
    return s


def balloon(s, cx, top, size, dark, light, high):
    """A hot-air balloon, mirrored around cx. size: 4 (32x40 pixels) or 2 (16x24)"""
    r = 4 * size
    for y in range(2 * r):
        v = (y - r + .5) / r
        wide = math.sqrt(1 - v * v) * r if v < .2 else r * (.98 - (v - .2) ** 1.5 * .95)
        for dx in range(round(wide)):
            stripe = (dx + .5) / max(wide, 1) * 2.5
            c = high if stripe < .5 else dark if stripe < 1.5 else light
            s.dot(cx + dx, top + y, c)
            s.dot(cx - 1 - dx, top + y, c)
    for y in range(size):
        for dx in range(size):
            if y > 1 or dx == size - 1:
                s.dot(cx + dx, top + 2 * r + y, dark)
                s.dot(cx - 1 - dx, top + 2 * r + y, dark)


def cloud(s, left, top, width, parts, colors):
    """Round heaps on a flat bottom. parts: (middle, radius). colors: light edge, body, base"""
    edge, body, low = colors
    bottom = top + max(r for _, r in parts)
    for y in range(top, bottom):
        for x in range(width):
            inside = [r - math.hypot(x - cx + .5, y - bottom + .5) for cx, r in parts]
            if max(inside) > 0:
                s.dot(left + x, y, edge if max(inside) < 2 and y < bottom - 3 else
                      low if y >= bottom - 2 or (y >= bottom - 5 and (x + y) % 2) else body)


@scene
def bg02():
    """Rounds 16-22: balloons and clouds. This one scrolls, so top and bottom have to fit."""
    s = Scene('5c3468', 256)
    heap = rgb('e88a86'), rgb('b05c80'), rgb('87487a')
    far = rgb('7a4578')
    big = 64, ((14, 11), (30, 22), (48, 14)), heap
    small = 32, ((9, 8), (19, 12)), heap
    for x, y, shape in ((0, 24, big), (192, 72, big), (16, 136, small), (184, 176, big),
                        (8, 208, big), (216, 8, small), (80, 64, small), (136, 152, small),
                        (88, 232, small)):
        bottom = max(r for _, r in shape[1])
        cloud(s, x, y + (-bottom % 8), *shape)
    red = rgb('8c2f4c'), rgb('e2603f'), rgb('ffd27a')
    blue = rgb('46336e'), rgb('7d68b8'), rgb('ffd27a')
    green = rgb('3c4a5c'), rgb('5d9a86'), rgb('ffd27a')
    for x, y, size, colors in ((40, 72, 4, red), (224, 120, 4, blue), (48, 160, 2, blue),
                               (216, 40, 2, green), (24, 232, 2, green), (200, 216, 4, green),
                               (120, 104, 2, red), (152, 16, 2, blue), (232, 208, 2, red)):
        balloon(s, x, y, size, *colors)
    streaks(s, far, ((7, 8, 7), (21, 56, 6), (8, 88, 6), (21, 152, 6), (9, 136, 6), (1, 192, 7),
                     (17, 184, 5), (11, 248, 5)))
    return s


@scene
def bg03():
    """Rounds 23-29: windmills, and the sun touches the fields."""
    s = Scene('200f24')
    plum, rose, orange = rgb('7a3a78'), rgb('c64a5e'), rgb('f58a45')
    sun, far, field = rgb('ffdf8c'), rgb('83304f'), rgb('52223c')
    s.sky((plum, 0), (rose, 56), (orange, 112))
    s.disc(208, 144, 40, sun)
    streaks(s, rose, ((22, 120, 6), (26, 136, 5), (1, 128, 5), (4, 136, 5)), (sun, orange))
    streaks(s, plum, ((0, 80, 6), (25, 72, 6), (22, 88, 5), (5, 96, 4)), (rose,))
    s.land(lambda x: 148 + wave(x, 128, (1, 3), (2, 2)), far)
    s.land(lambda x: 168 + wave(x + 64, 128, (1, 4), (3, 1)), field)
    for y in range(176, 208, 8):                                        # rows of corn
        for x in range(0, 256, 8):
            for dx, dy in ((1, 1), (2, 0), (2, 1), (2, 2), (5, 4), (6, 3), (6, 5), (6, 4)):
                s.dot(x + dx, y + dy, s.front if y > 180 or (dx + dy) % 2 else far)
    s.land(lambda x: 202 + wave(x, 32, (1, 1)), s.front)
    for cx, bottom, big in ((40, 184, 2), (232, 168, 1)):
        high = 36 * big + 4 * (big == 1)
        for y in range(high):                                           # tower
            for dx in range(round(3 * big + y * 3 * big / high)):
                s.dot(cx + dx, bottom - high + y, s.front)
                s.dot(cx - 1 - dx, bottom - high + y, s.front)
        for k in range(3 * big, 18 * big):                              # sails
            for w in range(4 * big if k > 6 * big else 1):
                lattice = w == 0 or w == 4 * big - 1 or k % 4 == 0 or k == 18 * big - 1
                if lattice:
                    for a, b in ((k, -k + w), (-k + w, -k), (-k, k - w), (k - w, k)):
                        s.dot(cx + a - (a < 0), bottom - high + 2 * big + b - (b < 0), s.front)
    s.dim({plum: rgb('37203e'), rose: rgb('58263c'), orange: rgb('6e3a38'), sun: rgb('6e3a38'),
           far: rgb('3a1a30'), field: rgb('2e1428')})
    return s


def peaks(x, period, *tops):
    """A line of pointed mountains. tops: (middle, height, steepness)"""
    return max(h - abs((x - m + period / 2) % period - period / 2 + .5) * k for m, h, k in tops)


@scene
def bg08():
    """Rounds 30-36: half of the sun is gone behind the mountains."""
    s = Scene('1d0f26')
    plum, wine, red, orange = rgb('5b2f74'), rgb('98386c'), rgb('dc4f4c'), rgb('ff9a4a')
    sun, far, middle = rgb('ffd880'), rgb('a03a58'), rgb('5d2348')
    s.sky((plum, 0), (wine, 48), (red, 88), (orange, 128))
    s.disc(40, 152, 32, sun)
    streaks(s, red, ((3, 136, 5), (0, 128, 4), (24, 128, 6)), (sun, orange))
    streaks(s, wine, ((24, 96, 7), (1, 88, 5), (27, 104, 5)), (red,))
    s.land(lambda x: 168 - peaks(x, 128, (8, 24, 1), (48, 32, 1), (96, 40, 1)), far)
    s.land(lambda x: 200 - peaks(x, 128, (24, 32, 1), (80, 40, 1), (112, 24, 1)), middle)
    s.land(lambda x: 200 + wave(x, 64, (1, 4), (2, 2)), s.front)
    for x in (16, 40, 192, 232):
        pine(s, x, 204, 24, s.front)
    s.dim({plum: rgb('2c1a3e'), wine: rgb('451f3e'), red: rgb('602a38'), orange: rgb('753c38'),
           sun: rgb('753c38'), far: rgb('471c34'), middle: rgb('2f142c')})
    return s


@scene
def bg05():
    """Rounds 37-43: the town turns on its lights."""
    s = Scene('180e26')
    night, plum, red, orange = rgb('3f2a6a'), rgb('7c3478'), rgb('c44560'), rgb('f28a4e')
    far, lamp = rgb('5a2858'), rgb('ffd978')
    s.sky((night, 0), (plum, 56), (red, 104), (orange, 144))
    streaks(s, plum, ((0, 112, 6), (25, 120, 7), (4, 128, 5)), (red,))
    streaks(s, red, ((23, 144, 5), (1, 152, 6)), (orange,))
    dice = random.Random(4)
    far_tops = (144, 128, 152, 136, 160, 144, 152, 136) * 2             # houses far away
    for left, top in zip(range(0, 256, 16), far_tops):
        for y in range(top, 208):
            for x in range(left, left + 16):
                s.dot(x, y, far)
    near = ((0, 2, 168), (2, 3, 144), (5, 2, 176), (7, 3, 160), (10, 4, 184), (14, 4, 176),
            (18, 4, 184), (22, 2, 152), (24, 3, 168), (27, 2, 136), (29, 3, 176))
    for column, wide, top in near:
        for y in range(top, 224):
            for x in range(8 * column, 8 * (column + wide)):
                s.dot(x, y, s.front)
        for y in range(top + 8, 208, 8):
            for n in range(column, column + wide):
                if dice.random() < .55:
                    for dx, dy in ((2, 2), (3, 2), (2, 3), (3, 3), (2, 4), (3, 4)):
                        s.dot(8 * n + dx, y + dy, lamp)
                        if (n + y // 8) % 2:
                            s.dot(8 * n + dx + 3, y + dy, lamp)
    for cx, top in ((28, 144), (224, 136)):                             # a pointed roof, an aerial
        for y in range(16):
            for dx in range(y // 2 + 1 if cx == 28 else (1 if y < 12 else 3)):
                s.dot(cx + dx, top - 16 + y, s.front)
                s.dot(cx - 1 - dx, top - 16 + y, s.front)
    s.dim({night: rgb('201840'), plum: rgb('381d40'), red: rgb('522436'), orange: rgb('643a3a'),
           far: rgb('2b1634'), lamp: rgb('7a5a3c')})
    return s


@scene
def bg07():
    """Rounds 44-50: the last light over the sea, and the lighthouse starts."""
    s = Scene('120b22')
    night, plum, rose = rgb('2f2a62'), rgb('5e3478'), rgb('a8446e')
    beam, lamp = rgb('8a5f96'), rgb('ffe9a0')
    sea, glint = rgb('262050'), rgb('8a3c68')
    s.sky((night, 0), (plum, 40), (rose, 128))
    stars(s, rgb('7d78b8'), rgb('e8e4ff'), 0, 24, 14, 5)
    water(s, 152, sea, ((glint, 0, 256, .5),), 8)
    for x in range(56, 256):                                            # the beam
        wide = (x - 48) / 8
        for y in range(round(68 - wide), round(68 + wide)):
            s.dot(x, y, beam)
    for y in range(152):                                                # the tower
        wide = 6 + y // 24
        for dx in range(wide):
            for x in (48 + dx, 47 - dx):
                s.dot(x, 72 + y, s.front)
    for y, wide in ((58, 2), (59, 4), (60, 6), (61, 7), (73, 9), (74, 9), (75, 9), (76, 7)):
        for dx in range(wide):
            s.dot(48 + dx, y, s.front)
            s.dot(47 - dx, y, s.front)
    for y in range(62, 73):
        for dx in range(6):
            c = s.front if dx == 5 else lamp
            s.dot(48 + dx, y, c)
            s.dot(47 - dx, y, c)
    s.land(lambda x: 186 - wave(x - 48, 256, (1, 20), (2, 10)) + wave(x, 32, (1, 2)), s.front,
           range(0, 120))
    s.land(lambda x: 204 + wave(x, 64, (1, 3)), s.front)
    s.dim({night: rgb('191838'), plum: rgb('2d1d40'), rose: rgb('4a2340'), beam: rgb('40294e'),
           sea: rgb('15122e'), glint: rgb('3a1c38')})
    return s


@scene
def bg12():
    """Rounds 51-57: lanterns in the wind. The same 64 lines four times, one for each step."""
    s = Scene('1b1336', 256)
    dark, rope = rgb('2a1c4c'), rgb('5a4478')
    red, glow, light = rgb('b8383c'), rgb('ff9a48'), rgb('fff0b0')
    for y in range(256):                                                # a wall of planks
        for x in range(256):
            if x % 64 == 0 or y % 64 == 56:
                s.dot(x, y, dark)
    sway = (0, 2, 0, -2)
    for step in range(4):
        top = 64 * step
        for x in range(256):
            s.dot(x, top + 9 - round(wave(x, 64, (1, 5)) * 1), rope)
            s.dot(x, top + 10 - round(wave(x, 64, (1, 5)) * 1), rope)
        for cx in (32, 96, 160, 224):
            move = sway[step] if cx % 128 == 32 else -sway[step]
            for y in range(40):
                shift = round(move * y / 24)
                yy = top + 14 + y
                if y < 6:
                    s.dot(cx + shift, yy, rope)
                elif y < 30:                                            # a paper lantern
                    v = (y - 18) / 12
                    wide = round(11 * math.sqrt(max(0, 1 - v * v * .8)))
                    for dx in range(-wide, wide):
                        k = abs(dx + .5)
                        c = red if y in (6, 7, 28, 29) or k > 8 or y % 5 == 0 else (
                            light if k < 4 and 12 < y < 25 else glow)
                        s.dot(cx + dx + shift, yy, c)
                elif y < 37 and y % 2 == 0:
                    s.dot(cx + shift, yy, red)
                    s.dot(cx + shift - 1, yy, red)
    s.dim({red: rgb('4c1c30'), glow: rgb('6e3a34'), light: rgb('8a5a44'), rope: rgb('2f2448'),
           dark: rgb('120c24')}, ((80, 0, 176, 256),))
    return s


@scene
def bg09():
    """Rounds 58-64: fireflies in the forest."""
    s = Scene('0b0c1e')
    sky, mist, trunk, leaf = rgb('3b3f86'), rgb('2a3070'), rgb('1a1d4a'), rgb('141638')
    fly, halo = rgb('f4ff9a'), rgb('7fa05a')
    s.sky((sky, 0), (mist, 112), (trunk, 176), soft=32)
    for cx in (16, 56, 80, 112, 144, 176, 208, 248):                    # thin trees far away
        for y in range(0, 208):
            for dx in range(3 if y < 184 else 3 + (y - 184) // 8):
                s.dot(cx + dx, y, trunk)
                s.dot(cx - 1 - dx, y, trunk)
    for cx, wide in ((32, 8), (224, 8), (128, 8), (192, 8)):
        for y in range(0, 208):
            bend = max(0, y - 176) ** 2 // 90 + max(0, 56 - y) ** 2 // 220
            for dx in range(wide + bend):
                s.dot(cx + dx, y, s.front)
                s.dot(cx - 1 - dx, y, s.front)
    for x in range(256):                                                # the roof of leaves
        for y in range(round(26 + wave(x, 64, (1, 6), (3, 4)) + 3 * (x % 4 == 0))):
            s.dot(x, y, s.front)
    s.land(lambda x: 196 + wave(x, 64, (1, 3), (3, 2)) - 4 * (x % 5 == 0), s.front)
    dice = random.Random(7)
    spots = [(x, y) for x in range(0, 256, 8) for y in range(56, 192, 8)
             if all(s.rows[y + j][x + i] not in (s.front,) for i in range(8) for j in range(8))
             and len({s.rows[y + j][x + i] for i in range(8) for j in range(8)}) == 1]
    for y in range(56, 192, 8):                                         # two in a row at most
        line = [spot for spot in spots if spot[1] == y]
        spots = [spot for spot in spots if spot[1] != y] + dice.sample(line, min(2, len(line)))
    for x, y in spots:
        s.art(x, y, ('........', '...oo...', '..o**o..', '..o**o..', '...oo...'),
              {'o': halo, '*': fly})
    s.dim({sky: rgb('1f2150'), mist: rgb('191c44'), trunk: rgb('111330'), halo: rgb('3c4a3a'),
           fly: rgb('84905a')})
    return s


def house(s, left, ground, windows, snow, lamp, wall):
    """A small house with snow on its roof, mirrored: 32 pixels wide, 40 high."""
    cx = left + 16
    for y in range(40):
        wide = min(16, 1 + y) if y < 18 else 13
        for dx in range(wide):
            c = snow if y < 18 and dx >= wide - 4 else wall
            s.dot(cx + dx, ground - 40 + y, c)
            s.dot(cx - 1 - dx, ground - 40 + y, c)
    for dx, dy in windows:
        for y in range(6):
            for x in range(5):
                if x != 2 and y != 2:
                    s.dot(cx + dx + x, ground - 40 + dy + y, lamp)


@scene
def bg11():
    """Rounds 65-71: a village in the snow, and the first stars."""
    s = Scene('101230')
    night, blue, mauve = rgb('1f2560'), rgb('35408a'), rgb('6a5aa0')
    star, white, lamp = rgb('8f95d8'), rgb('f4f4ff'), rgb('ffc860')
    snow, shade = rgb('a9b4e6'), rgb('5560a8')
    s.sky((night, 0), (blue, 72), (mauve, 128))
    stars(s, star, white, 8, 56, 30, 11, lambda x, y: x < 192)
    s.disc(216, 48, 16, white, lambda x, y: (x - 223) ** 2 + (y - 44) ** 2 > 196)
    s.land(lambda x: 160 - peaks(x, 128, (24, 24, .5), (88, 32, .5)), shade)
    for x in (8, 72, 184, 248):
        pine(s, x, 176, 32, s.front)
    for left, windows in ((16, ((-8, 22), (3, 22))), (208, ((-8, 22), (3, 22))),
                          (112, ((-8, 22), (3, 22)))):
        house(s, left, 184, windows, snow, lamp, s.front)
    s.land(lambda x: 182 + wave(x, 128, (1, 3), (2, 2)), snow)
    s.land(lambda x: 198 + wave(x + 32, 128, (1, 4), (3, 1)), shade)
    s.dim({night: rgb('12153a'), blue: rgb('1c2250'), mauve: rgb('322c5a'), star: rgb('2c3468'),
           white: rgb('2c3468'), lamp: rgb('7a5f3c'), snow: rgb('4a5088'), shade: rgb('272c5c')})
    return s


@scene
def bg10():
    """Rounds 72-78: the full moon over the high mountains."""
    s = Scene('0c0f28')
    night, blue, far = rgb('1a2058'), rgb('2c3c80'), rgb('3f5298')
    star, white, moon, spot = rgb('7f8ad0'), rgb('f0f4ff'), rgb('f6f0d0'), rgb('d3cba8')
    rock, snow = rgb('1a2250'), rgb('c8d4f6')
    s.sky((night, 0), (blue, 96), (far, 128), soft=24)
    stars(s, star, white, 0, 64, 34, 21, lambda x, y: x < 176)
    s.disc(208, 48, 24, moon)
    for x, y, r in ((200, 40, 6), (216, 56, 4), (212, 36, 3), (202, 58, 3)):
        s.disc(x, y, r, spot)
    for tops, low in ((((40, 72, 1), (104, 48, 1)), 200),):
        for x in range(256):
            high = peaks(x, 128, *tops)
            edge = low - high
            for y in range(round(edge), s.height):
                cx = 40 if high == peaks(x, 128, tops[0]) else 104
                deep = 20 if cx == 40 else 12
                part = abs((x - cx + 64) % 128 - 64 + .5)
                jag = (3, 6, 2, 5)[int(part) // 2 % 4]
                s.dot(x, y, snow if y < low - (72 if cx == 40 else 48) + deep + jag else rock)
    s.land(lambda x: 192 + wave(x, 64, (1, 4), (2, 3)), s.front)
    for x in (8, 32, 72, 184, 216, 240):
        pine(s, x, 200, 32 if x % 16 else 24, s.front)
    s.dim({night: rgb('10143a'), blue: rgb('191f4a'), far: rgb('242e60'), star: rgb('2c366c'),
           white: rgb('2c366c'), rock: rgb('10153a'), snow: rgb('4c5684')})
    return s


@scene
def bg14():
    """Rounds 79-85: the moon in a still lake. The lower half is the upper one, mirrored."""
    s = Scene('080a1e')
    night, blue, glow = rgb('131848'), rgb('1e2c6a'), rgb('34508e')
    star, white, moon = rgb('6f7cc4'), rgb('eef2ff'), rgb('fdf6d8')
    s.sky((night, 0), (blue, 40), (glow, 88), soft=24)
    stars(s, star, white, 0, 48, 26, 33, lambda x, y: not 8 <= x < 72)
    s.disc(40, 56, 24, moon)
    s.land(lambda x: 104 - peaks(x, 128, (8, 8, .5), (72, 16, .5), (112, 24, .5)), s.front)
    for x in (8, 24, 184, 200, 248):
        pine(s, x, 112, 24 if x % 16 else 32, s.front)
    for y in range(112, 224):                                           # the lake
        for x in range(256):
            c = s.rows[223 - y][x]
            s.rows[y][x] = s.front if y % 4 == 3 and c != s.front else c
    s.dim({night: rgb('0c1030'), blue: rgb('131b42'), glow: rgb('1e2c58'), star: rgb('222c5c'),
           white: rgb('222c5c'), moon: rgb('4a4c5c')})
    return s


@scene
def bg06():
    """Rounds 86-92: northern lights."""
    s = Scene('060a1c')
    night, teal, green = rgb('0e1438'), rgb('17566a'), rgb('3fc08a')
    violet, star, hill = rgb('4a3a90'), rgb('b4c0f0'), rgb('0e2440')
    s.sky((night, 0))
    stars(s, star, star, 0, 160, 26, 41, lambda x, y: not 24 <= y < 136)
    for x in range(256):
        low = 104 + wave(x, 64, (1, 14), (2, 6))
        fold = 1 + .35 * wave(x, 16, (1, 1))
        for y in range(round(low - 64), round(low) + 6):
            part = (low - y) / (64 * (.75 + .25 * fold)) * 16
            thick = BAYER[y % 4][min(x % 8, 7 - x % 8)]                 # mirrored too
            if y > low:
                c = green if thick < 8 - (y - low) * 2 else None
            elif part < 5:
                c = green if thick + .5 > part * 1.6 else teal
            elif part < 10:
                c = teal if thick + .5 > (part - 5) * 3.2 else violet
            else:
                c = violet if thick + .5 > (part - 10) * 3 else None
            if c is not None:
                s.dot(x, y, c)
    for y in range(0, 168, 8):                                          # a square has 3 colors
        for x in range(0, 256, 8):
            if len({c for row in s.rows[y:y + 8] for c in row[x:x + 8]}) > 3:
                for row in s.rows[y:y + 8]:
                    row[x:x + 8] = [teal if c == violet else c for c in row[x:x + 8]]
    s.land(lambda x: 184 - peaks(x, 128, (24, 24, .5), (72, 16, .5), (112, 32, .5)), hill)
    s.land(lambda x: 198 + wave(x, 64, (1, 3), (2, 2)), s.front)
    for x in (8, 48, 72, 192, 208, 240):
        pine(s, x, 206, 32 if x % 16 else 40, s.front)
    s.dim({night: rgb('0a0e28'), teal: rgb('102e40'), green: rgb('1f5a50'), violet: rgb('1f1c48'),
           star: rgb('102e40'), hill: rgb('102e40')})
    return s


@scene
def bg01():
    """Rounds 93-99: stars, and things from the way here drawn with them. This one scrolls."""
    s = Scene('0a0a26', 256)
    line, star, white, band = rgb('37397c'), rgb('7a80d0'), rgb('f4f4ff'), rgb('13133a')
    figures = (
        # a balloon, a windmill and a lighthouse
        (16, 32, ((16, 0), (30, 12), (26, 28), (20, 38), (12, 38), (6, 28), (2, 12)),
         ((0, 1), (1, 2), (2, 3), (3, 4), (4, 5), (5, 6), (6, 0))),
        (192, 88, ((20, 20), (4, 4), (36, 4), (4, 36), (36, 36), (12, 60), (28, 60)),
         ((0, 1), (0, 2), (0, 3), (0, 4), (0, 5), (0, 6), (5, 6))),
        (24, 160, ((4, 52), (20, 52), (16, 12), (8, 12), (12, 2), (44, 2), (44, 20)),
         ((0, 1), (1, 2), (2, 3), (3, 0), (3, 4), (4, 2), (2, 5), (2, 6))))
    for left, top, points, lines in figures:
        for a, b in lines:
            (x1, y1), (x2, y2) = points[a], points[b]
            steps = max(abs(x2 - x1), abs(y2 - y1))
            for n in range(0, steps + 1):
                s.dot(left + round(x1 + (x2 - x1) * n / steps),
                      top + round(y1 + (y2 - y1) * n / steps), line)
        for x, y in points:
            for dx, dy in ((0, -1), (-1, 0), (1, 0), (0, 1)):
                s.dot(left + x + dx, top + y + dy, star)
            s.dot(left + x, top + y, white)
    empty = {(x, y) for y in range(0, 256, 8) for x in range(0, 256, 8)
             if all(s.rows[y + j][x + i] == s.front for i in range(8) for j in range(8))}
    stars(s, star, white, 0, 256, 110, 93, lambda x, y: (x, y) in empty)
    return s


@scene
def bg13():
    """Round 100: the night is over. The sun comes up behind Super Drunk's castle."""
    s = Scene('1a1430')
    blue, mauve, pink, gold = rgb('3a5a9e'), rgb('8c76b8'), rgb('f29aa0'), rgb('ffd88c')
    sun, far = rgb('fffbe0'), rgb('7a5a90')
    s.sky((blue, 0), (mauve, 56), (pink, 104), (gold, 144))
    s.disc(216, 168, 24, sun)
    streaks(s, pink, ((0, 64, 6), (24, 72, 7), (2, 88, 5)), (mauve,))
    streaks(s, mauve, ((26, 112, 5), (1, 120, 7)), (pink,))
    for x, y in ((24, 32), (36, 24), (200, 40), (216, 32), (232, 48)):
        s.art(x, y, BIRD, {'o': s.front})
    s.land(lambda x: 168 - peaks(x, 128, (24, 16, .5), (88, 8, .5)), far)
    for cx, top, wide in ((16, 136, 8), (56, 104, 12), (36, 160, 20), (88, 160, 24), (128, 136, 16),
                          (168, 160, 24)):                              # the castle
        for y in range(top, 224):
            for dx in range(wide):
                if y >= top + 4 or dx // 4 % 2 == (wide // 4 + 1) % 2:
                    s.dot(cx + dx, y, s.front)
                    s.dot(cx - 1 - dx, y, s.front)
    for cx, top, high in ((16, 136, 24), (56, 104, 32)):                # roofs with a flag
        for y in range(high):
            for dx in range(y * (10 if high == 24 else 14) // high + 1):
                s.dot(cx + dx, top - high + y + 4, s.front)
                s.dot(cx - 1 - dx, top - high + y + 4, s.front)
    for x, y in ((52, 120), (52, 144), (12, 152)):
        s.art(x, y, ('..oooo..', '.oooooo.', '.oooooo.', '.oooooo.', '.oooooo.', '.oooooo.'),
              {'o': gold})
    s.land(lambda x: 196 + wave(x, 64, (1, 4), (3, 2)), s.front)
    for x in (192, 208, 240):
        pine(s, x, 204, 24, s.front)
    s.dim({blue: rgb('1e2c56'), mauve: rgb('3e3460'), pink: rgb('6c4460'), gold: rgb('7c5c58'),
           sun: rgb('7c5c58'), far: rgb('382a50')})
    return s


def big_sun(s, cx, cy, radius, top, bottom):
    """A sun with two colors and gaps that grow towards the bottom."""
    def part(x, y):
        below = y - cy
        return below < 0 or below % 16 >= 2 + below // 16 * 2
    s.disc(cx, cy, radius, top, lambda x, y: part(x, y) and y < cy)
    s.disc(cx, cy, radius, bottom, lambda x, y: part(x, y) and y >= cy)
    for y in range(cy - 16, cy):
        for x in range(cx - radius, cx + radius):
            if s.rows[y][x] == top and BAYER[y % 4][x % 4] + .5 < y - cy + 16:
                s.dot(x, y, bottom)


@scene
def bg15():
    """Survival: a sun that never goes down."""
    s = Scene('1e0f2c')
    sky, gold, orange = rgb('6a2c6c'), rgb('ffc95c'), rgb('f26a48')
    s.sky((sky, 0))
    big_sun(s, 128, 112, 96, gold, orange)
    s.land(lambda x: 184 + wave(x, 128, (1, 6), (3, 3)), s.front)
    for x in (8, 32, 48, 200, 232, 248):
        pine(s, x, 192, 40 if x % 16 else 24, s.front)
    s.dim({sky: rgb('2f1838'), gold: rgb('6b4238'), orange: rgb('5c2a34')})
    return s


@scene
def two_boards():
    """Two players and the computer: the sun goes down between the two boards."""
    s = Scene('1e0f2c')
    plum, rose, orange, sun = rgb('5c3278'), rgb('b0446c'), rgb('f27c4a'), rgb('ffdc88')
    far = rgb('7c2e54')
    s.sky((plum, 0), (rose, 56), (orange, 120))
    s.disc(128, 136, 32, sun)
    s.land(lambda x: 156 + wave(x, 128, (1, 6), (2, 3)), far)
    s.land(lambda x: 184 + wave(x + 32, 128, (1, 5), (3, 2)), s.front)
    for x in (8, 128, 248):
        pine(s, x, 192, 32, s.front)
    dark = {plum: rgb('2b1a3c'), rose: rgb('4c2440'), orange: rgb('683838'), sun: rgb('683838'),
            far: rgb('38182e')}
    s.dim(dark, ((16, 32, 112, 224), (144, 32, 240, 224)))
    return s



def main():
    os.makedirs(OUT, exist_ok=True)
    for name in sys.argv[1:] or SCENES:
        with open(os.path.join(OUT, name + '.png'), 'wb') as f:
            f.write(picture(SCENES[name]().rows))


if __name__ == '__main__':
    main()
