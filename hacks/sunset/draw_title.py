#!/usr/bin/env python3
"""Draw the background of the title screen into hacks/sunset/assets/title/background.png.

A big sun goes down into the sea behind the logo. There are two pictures, shown in turn: the
light on the water, the stars and the birds move. Left and right are mirrored where possible,
because a mirrored 8x8 square is stored once.

usage: hacks/sunset/draw_title.py
"""
import os
import random

from draw_backgrounds import HERE, Scene, balloon, pine, rgb, streaks, wave
from graphics_codec import picture

OUT = os.path.join(HERE, 'assets', 'title', 'background.png')
SEA, GROUND = 136, 166                  # first line of the water, and of the ground
SKY = rgb('3a2c6e'), rgb('5f3a82'), rgb('93467f'), rgb('c8566f'), rgb('ee7a55'), rgb('ffa552')
SUN = ((100, rgb('ffe9a8')), (108, rgb('ffcf7c')), (118, rgb('ffb765')))
TREE, LAND, EDGE = rgb('2c1838'), rgb('452450'), rgb('8a4468')
FAR, NEAR = rgb('a04468'), rgb('763258')
WATER, GLINT, LIGHT = rgb('7c3a6a'), rgb('d8665c'), rgb('ffcf7c')
STAR, BRIGHT = rgb('a898d8'), rgb('fff4d8')
BIRDS = ('o.....o', '.oo.oo.', '...o...'), ('.......', 'ooo.ooo', '...o...')


def draw(step):
    s = Scene('2c1838', 256)
    s.sky(*((c, y) for c, y in zip(SKY, (0, 24, 48, 72, 96, 120))), soft=16)
    for radius, color in reversed(SUN):
        s.disc(128, SEA, radius, color, lambda x, y: y < SEA)
    # clouds: dark ones in the sky, and bright ones over the sun
    for left, y, count, color in ((0, 48, 4, SKY[1]), (1, 72, 3, SKY[2]), (0, 104, 4, SKY[3]),
                                  (3, 112, 4, SKY[4]), (1, 88, 3, SKY[3])):
        streaks(s, color, ((left, y, count), (32 - left - count, y, count)))
    dice = random.Random(6)
    for n, (column, y) in enumerate(dice.sample([(c, y) for c in range(32) for y in (0, 8, 16, 32)
                                                 if y < 24 or not 4 < c < 27], 22)):
        kind = n % 4
        x = 8 * column + (2, 5, 3, 3)[kind]
        y += (2, 5, 3, 3)[kind]
        on = (n // 4 + step) % 2
        s.dot(x, y, BRIGHT if on else STAR)
        if kind == 3:
            for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1)) + (((-2, 0), (2, 0), (0, -2), (0, 2))
                                                                if on else ()):
                s.dot(x + dx, y + dy, STAR)
    balloon(s, 24, 48, 2, rgb('763258'), rgb('e2603f'), rgb('ffcf7c'))
    for x, y, first in ((216, 56, 0), (232, 64, 1), (224, 80, 1)):
        s.art(x, y + 2, BIRDS[(first + step) % 2], {'o': NEAR})

    s.land(lambda x: SEA - max(0, abs(x - 128 + .5) * .25 - 20 + wave(x, 256, (4, 3), (7, 2))), FAR)
    s.land(lambda x: SEA - max(0, (abs(x - 128 + .5) - 92) * .3 + wave(x, 256, (9, 1.5))), NEAR)
    # the lighthouse of rounds 44 to 50, far away
    for y in range(96, SEA):
        wide = 2 if y < 100 else 4 if y in (104, 105) else 3 + (y - 100) // 18
        for dx in range(wide):
            s.dot(232 + dx, y, LIGHT if 100 <= y < 104 and dx < 2 else TREE)
            s.dot(231 - dx, y, LIGHT if 100 <= y < 104 and dx < 2 else TREE)

    for y in range(SEA, GROUND + 10):                                   # the sea
        for x in range(256):
            s.dot(x, y, WATER)
    dice = random.Random(3)
    rows = [[(dice.randrange(4), dice.randrange(4, 8)) for _ in range(4)] for _ in range(6)]
    for y in range(SEA, GROUND + 10, 8):
        for column in range(16):
            kind = rows[dice.randrange(6)]
            for n in range(4):
                start, end = kind[(n + step) % 4]
                near = 8 * (15 - column) < 88 - (y - SEA) * .8
                color = LIGHT if near else GLINT
                if near or (n + step + column) % 2 == 0 and dice.random() < .7:
                    for dx in range(start, end):
                        s.dot(8 * column + dx, y + 2 * n, color)
                        s.dot(255 - 8 * column - dx, y + 2 * n, color)

    def top(x):
        return GROUND - 2 - wave(x, 256, (1, -3), (3, 2))
    s.land(top, LAND)                                                   # the hill in front
    for x in range(256):
        blade = (1, 3, 0, 2, 4, 1, 2, 0)[min(x % 16, 15 - x % 16)]
        for y in range(round(top(x)) - blade, round(top(x)) + 2):
            s.dot(x, y, EDGE if y > round(top(x)) - blade + 2 else LAND)
    for x, size in ((8, 64), (248, 64)):
        pine(s, x, GROUND + 6, size, TREE)
    for y in range(GROUND + 10, 256):
        for x in range(256):
            s.dot(x, y, LAND)
    return s.rows


if __name__ == '__main__':
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, 'wb') as f:
        f.write(picture(draw(0) + draw(1)))
