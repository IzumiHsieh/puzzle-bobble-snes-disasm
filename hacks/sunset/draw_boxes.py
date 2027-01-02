"""Draws the box around the board for each background: wood, rope, bricks, snow and so on, to go
with the scenes of draw_backgrounds.py.

It runs while the hack is built and draws over the original pictures in assets/graphics/boxes. So
the bag, the wheel, NEXT and the line stay, and this file has no original art in it.

A box is made of these things. Each is a function that gives the color of a pixel as a letter of the
palette, or '.' for nothing:

- post(u, v): the pillars. u goes across (0-7), v along. The bar on top is the same, turned
- end(x, y): the lower end of the ceiling, 96x8 pixels. None: like the bar on top
- hang(x, y): what it hangs from, 96x24 pixels. Lines 0-15 repeat above it
- floor(x, y): 256x16 pixels

The posts end in a drawing of 12x8 pixels, which is 2 wider than the post on each side.
"""
import math
import os

from graphics_codec import MAGENTA, _png
from text_codec import read_png

SCREEN = 16                             # the screen starts here in the pictures
ONE, TWO = (72,), (8, 136)              # left side of the boxes, with one and two boards
LETTERS = 'abcdefghijklmno'             # color numbers 1 to 15


def shade(u, colors):
    """Light across something round, 8 pixels wide. colors: dark to light, 4 letters"""
    d, c, b, a = colors[0], colors[1], colors[2], colors[3]
    return (d, c, b, a, a, b, c, d)[u]


def log(colors, mark):
    """A round trunk with lines in its bark."""
    def post(u, v):
        if (u, v % 16) in ((2, 3), (2, 4), (3, 5), (5, 10), (5, 11), (4, 12), (3, 15)):
            return mark
        return shade(u, colors)
    return post


def striped(first, second, size):
    return lambda u, v: shade(u, first if v // size % 2 == 0 else second)


def rope(dark, middle, light):
    """Twisted, with a period of 8."""
    def post(u, v):
        if u in (0, 7):
            return '.' if (v + (u == 7) * 4) % 8 < 2 else dark
        k = (v + u) % 8
        return dark if k == 0 else light if k in (3, 4) and u < 5 else middle
    return post


def planks(colors, nail):
    """A flat beam, with a joint every 32 pixels."""
    d, c, b, a = colors
    def post(u, v):
        k = v % 32
        if u == 0 or u == 7 or k == 31:
            return d
        if k in (3, 27) and u == 3:
            return nail
        if u == 1:
            return a
        return c if u == 6 or (u == 4 and 8 <= k < 22) or (u == 3 and 12 <= k < 17) else b
    return post


def bricks(mortar, dark, light, edge):
    def post(u, v):
        row, k = v // 4 % 2, v % 4
        if u in (0, 7):
            return mortar
        if k == 3 or u == (3 if row else 5):
            return mortar
        return edge if k == 0 else light if u < 4 else dark
    return post


def banded(post, band, edge):
    """Metal bands around a post."""
    return lambda u, v: band if v % 32 in (13, 14, 15) and 0 < u < 7 else (
        edge if v % 32 in (12, 16) else post(u, v))


def stones(colors, period=16):
    """Cut blocks."""
    d, c, b, a = colors
    def post(u, v):
        k = v % period
        if k == period - 1 or u == 0 or u == 7:
            return d
        if k == 0 or u == 1:
            return a
        return c if u == 6 or k == period - 2 else b
    return post


def snowy(post, snow, shadow):
    """Snow that sticks to the left side."""
    wide = (2, 3, 3, 2, 2, 1, 1, 1, 2, 2, 3, 3, 4, 3, 3, 2)
    def new(u, v):
        w = wide[v % 16]
        return snow if u < w else shadow if u == w else post(u, v)
    return new


def ice(colors, glint):
    d, c, b, a = colors
    def post(u, v):
        k = (v + 2 * u) % 16
        if u in (0, 7):
            return c
        if u == 1:
            return a
        return glint if k == 4 else a if k in (5, 9) else d if u == 6 else b if k > 9 else c
    return post


def starry(line, star, white, glow, period=32):
    """A line from star to star, with a glow on both sides."""
    def post(u, v):
        k = v % period - period // 2
        x = u - 3
        if k == 0 and x == 0:
            return white
        if abs(k) + abs(x) <= 2 and (k == 0 or x == 0):
            return star
        if abs(k) <= 3:
            return '.'
        return line if x in (0, 1) else glow if x in (-1, 2) else '.'
    return post


def vine(post, dark, light, flower):
    """Leaves that climb up a post."""
    def new(u, v):
        k = v % 32
        x = round(3.5 + 2.6 * math.sin(2 * math.pi * k / 32))
        if u == x:
            return dark
        for top, left in ((3, 1), (11, 5), (19, 4), (27, 0)):
            if 0 <= k - top < 3 and 0 <= u - left < 3 and (k - top, u - left) not in ((0, 0), (2, 2)):
                return light if k - top < 2 else dark
        if (k, u) in ((14, 1), (15, 0), (15, 1), (15, 2), (16, 1)):
            return flower
        return post(u, v)
    return new


# what the ceiling hangs from ---------------------------------------------------------------

def ropes(post, places=(12, 76)):
    def hang(x, y):
        for left in places:
            if left <= x < left + 8:
                return post(x - left, y)
        return '.'
    return hang


def roof(dark, middle, light):
    """Round tiles, 8 pixels high. The rows are shifted, with a period of 16."""
    def hang(x, y):
        k, u = y % 8, (x + y // 8 % 2 * 4) % 8
        edge = 7 if 2 <= u <= 5 else 6 if u in (1, 6) else 4
        if k == edge or (u in (0, 7) and k > 3):
            return dark
        return light if k < 2 and 1 < u < 5 else dark if k > edge else middle
    return hang


def leaves(dark, middle, light):
    def hang(x, y):
        k, u = y % 8, (x + y // 8 % 2 * 4) % 8
        high = (5, 7, 7, 6, 4, 6, 7, 6)[u]
        if k > high:
            return dark
        return light if (u, k) in ((1, 3), (2, 2), (2, 3), (5, 2), (6, 3), (6, 1)) else (
            dark if (u, k) in ((3, 5), (4, 3), (7, 4), (0, 1)) else middle)
    return hang


def cloth(first, second, low):
    """An awning with stripes, 16 wide. low: color of its shadow"""
    def hang(x, y):
        c = first if x // 8 % 2 == 0 else second
        return low if y in (22, 23) and x % 8 in (0, 7) else c
    return hang


def wicker(dark, middle, light):
    def hang(x, y):
        a, b = x // 4 % 2, y // 4 % 2
        k = (x if a == b else y) % 4
        return dark if k == 3 else light if k == 1 else middle
    return hang


def wall(post):
    """The material of the pillars, one on top of the other."""
    return lambda x, y: post(y % 8, x + y // 8 % 2 * 5)


def log_ends(dark, bark, wood, light):
    """A pile of thick logs, seen from their round ends, with a period of 16."""
    def hang(x, y):
        far = math.hypot(x % 16 - 7.5, (y + 8) % 16 - 7.5)
        if far > 8:
            return dark
        if far > 6.3:
            return bark
        return light if far > 5.2 or 2.4 < far < 3.7 else bark if far < 1 else wood
    return hang


def crystals(colors, glint):
    """Cut ice: diamonds that catch the light from the top left, with a period of 16."""
    d, c, b, a = colors
    def hang(x, y):
        u, v = x % 16 - 7.5, y % 16 - 7.5
        if abs(u) + abs(v) > 8:                                         # the ones in between
            u, v = u - math.copysign(8, u), v - math.copysign(8, v)
        if (u, v) in ((-1.5, -3.5), (-2.5, -2.5), (-3.5, -1.5)):
            return glint
        return (a if u < 0 else b) if v < 0 else (c if u < 0 else d)
    return hang


# floors ------------------------------------------------------------------------------------

BLADES = (3, 1, 2, 0, 2, 3, 1, 2, 1, 3, 0, 1, 3, 2, 1, 2)


def grass(light, dark, soil, low, spot, flower=None):
    """Grass on soil, with a period of 64."""
    spots = ((9, 9), (25, 12), (38, 8), (50, 13), (59, 10))
    def floor(x, y):
        u = x % 64
        if y < BLADES[u % 16]:
            return '.'
        if flower and (u - 20, y) in ((0, 1), (1, 1), (0, 2), (1, 2)):
            return flower
        if y < 4:
            return light
        if y < 5 + BLADES[(u * 5 + 3) % 16]:
            return dark
        if any(0 <= u - a < 3 and y - b in (0, 1) for a, b in spots):
            return spot
        return low if y > 13 else soil
    return floor


def boards(colors, gap, size=16):
    """Boards, seen from the front."""
    d, c, b, a = colors
    def floor(x, y):
        k = x % size
        if k == size - 1:
            return gap
        if y == 0:
            return a
        if y == 15 or y == 7:
            return d
        if y in (3, 11) and k in (2, size - 4):
            return d
        return b if y < 7 else c
    return floor


def puffs(edge, body, low):
    """Two rows of clouds. The tops are only 2 pixels deep, because the dragons stand on them."""
    def top(x, puffs, period):
        return min(y + r - math.sqrt(max(0, r * r - d * d)) for m, r, y in puffs
                   for d in [(x - m + period / 2) % period - period / 2 + .5] if abs(d) < r)

    def floor(x, y):
        back = top(x, ((8, 20, 0), (24, 20, 0), (40, 24, 0), (54, 16, 0)), 64)
        front = top(x, ((0, 10, 6), (17, 9, 7), (32, 11, 5), (48, 9, 7)), 64)
        if y >= front - .5:
            return edge if y < front + 1.5 else body if y < front + 7 else low
        if y < min(back, 2) - .5:
            return '.'
        return edge if y < back + 1.5 else low if y > front - 2.5 else body
    return floor


def wheat(light, middle, dark, soil):
    def floor(x, y):
        u = x % 32
        k = u % 4
        top = (1, 3, 0, 2, 1, 2, 0, 3)[u // 4]
        if y < top or (k == 3 and y < top + 5):
            return '.' if y < 4 else dark
        if y < top + 5:
            return light if (k + y) % 2 == 0 else middle
        return middle if k == 1 and y < 12 else dark if y < 13 else soil
    return floor


def rocks(colors, period=32):
    """A ledge of broken stone."""
    d, c, b, a = colors
    joints = {16: ((0, 9), (9, 16)), 32: ((0, 11), (11, 19), (19, 32))}[period]
    def floor(x, y):
        row = y // 8
        u = (x + row * 13) % period
        left, right = next((p, q) for p, q in joints if p <= u < q)
        k = y % 8
        if u == left or k == 7 or (k == 0 and u in (left + 1, right - 1)):
            return d
        return a if k == 0 or (k == 1 and u < left + 4) else c if k > 4 or u > right - 3 else b
    return floor


def waves(crest, light, sea, deep):
    def floor(x, y):
        high = 1.2 + .9 * math.cos(2 * math.pi * x / 32)
        if y < high - .9:
            return '.'
        if y < high + 1:
            return crest
        second = 9 + 1.6 * math.cos(2 * math.pi * (x + 12) / 32)
        return light if abs(y - second) < .8 else sea if y < second else deep
    return floor


def drift(snow, shade_, blue):
    def floor(x, y):
        high = .7 + .6 * math.cos(2 * math.pi * x / 64) + .4 * math.cos(2 * math.pi * x / 32 + 1)
        if y < high - 1:
            return '.'
        low = 9 + 2 * math.cos(2 * math.pi * (x + 20) / 64)
        return snow if y < low else shade_ if y < low + 2 or (x + y) % 2 and y < low + 4 else blue
    return floor


def moss(post_floor, light, dark, red, white):
    """Mushrooms."""
    cap = ('..rrrr..', '.rwrrwr.', 'rrrrrrrr', '..wwww..', '..wwww..')
    def floor(x, y):
        u = x % 64 - 40
        if 0 <= u < 8 and y < 5 and cap[y][u] != '.':
            return red if cap[y][u] == 'r' else white
        return post_floor(x, y)
    return floor


def sparkling(dark, line, star, white):
    """A thin hill with stars on it."""
    spots = {(6, 6): star, (21, 10): white, (37, 7): star, (52, 12): star, (60, 5): white,
             (29, 13): star, (45, 4): star}
    def floor(x, y):
        high = .5 + .5 * math.cos(2 * math.pi * x / 64)
        if y < high:
            return '.'
        return line if y < high + 1 else spots.get((x % 64, y), dark)
    return floor


# tops of the posts -------------------------------------------------------------------------
# 0-4: dark to light, in the letters of the box. '.': what is behind. ' ': nothing

BLOCK = (' 0000000000 ', '044444443310', '043333332210', '022222222110', ' 0000000000 ',
         '..01111110..', '............', '............')
BALL = ('   000000   ', ' 0044443300 ', '044444333220', '044333332210', '043333322210',
        '022222222110', ' 0011111100 ', '..00000000..')
SNOW = ('   444444   ', ' 4444444443 ', '444444444433', '444444443332', '344444433322',
        ' 3343.33422 ', '.33...3..2..', '............')
TOWER = ('0000 00 0000', '0430 43 0420', '043004300420', '044444444320', '033333322210',
         ' 0000000000 ', '..01111110..', '............')
STAR = ('     33     ', '     33     ', '  3  44  3  ', '   344443   ', '334444444433',
        '   344443   ', '  3  44  3  ', '     33     ')

# the boxes ---------------------------------------------------------------------------------
# name: palette (up to 15 colors), post, end, hang, floor, top, letters of its 5 shades

WOOD = 'abcd'
BOXES = {
    # rounds 1-8 and against the computer, the hills: posts with flowers
    'frame00': ('3a1a22 6e3428 9c5430 cc8040 2e4a34 5c7c3c ffb8c0 8c9c48 4c6c38 6a3a34 4a2630 8c5444 f4b468',
                vine(log(WOOD, 'b'), 'e', 'f', 'g'), log(WOOD, 'b'), ropes(rope('b', 'c', 'd')),
                grass('h', 'i', 'j', 'k', 'l', 'g'), BLOCK, 'abcdm'),
    # 9-15 and two players, the lake: a pier
    'frame04': ('2c1626 64304a 9a4c50 d88458 4c2038 f0b878 7a5040',
                log(WOOD, 'b'), planks(WOOD, 'f'), ropes(rope('e', 'g', 'f')),
                boards(WOOD, 'e'), BALL, 'abcdf'),
    # 16-22, balloons: ropes and a basket, over the clouds
    'frame02': ('4a2838 80503c b87c48 e8b468 f4c8b0 e0908c b46480',
                rope('b', 'c', 'd'), planks('abcd', 'b'), wicker('b', 'c', 'd'),
                puffs('e', 'f', 'g'), BALL, 'abccd'),
    # 23-29, windmills: light beams and wheat
    'frame03': ('34181e 7c4238 b8785c ecc08c f8c860 cc8434 7c4428 462028 fce4bc',
                planks(WOOD, 'a'), planks(WOOD, 'a'), ropes(planks(WOOD, 'a'), (16, 72)),
                wheat('e', 'f', 'g', 'h'), BLOCK, 'abcdi'),
    # 30-36, mountains: pine and rock
    'frame08': ('2a1420 582a30 84443a b46c48 34203a 5c3450 8c4c60 c47868 e09468',
                log(WOOD, 'a'), log(WOOD, 'a'), log_ends('a', 'b', 'c', 'd'), rocks('efgh'), BLOCK, 'abcdi'),
    # 37-43 and survival, the town: bricks and an awning, over a street
    'frame05': ('241428 5c2838 8c4040 b86450 9c3448 d8a088 401828 2e2440 4c3c60 6c5880 9480a0',
                bricks('a', 'b', 'c', 'd'), bricks('a', 'b', 'c', 'd'), cloth('e', 'f', 'g'),
                rocks('hijk', 16), BLOCK, 'abcdf'),
    # 44-50, the lighthouse: its stripes, over the sea
    'frame07': ('381c3c 742c48 b04450 dc7060 4c4470 8c84b0 c8c0dc f4eef8 9088d0 5c58ac 343484 242460',
                striped(WOOD, 'efgh', 16), planks('efgh', 'b'), ropes(rope('e', 'f', 'g')),
                waves('h', 'i', 'j', 'l'), BALL, 'abcdh'),
    # 51-57, lanterns: red wood and a tiled roof
    'frame12': ('30101c 701c28 a83030 dc5c3c f0b848 241838 44306c 6c5098 3c2028 64382c 8c5838 ffe8a8',
                banded(striped(WOOD, WOOD, 16), 'e', 'a'), planks(WOOD, 'e'), roof('f', 'g', 'h'),
                boards('ijkd', 'i'), BLOCK, 'ajkel'),
    # 58-64, fireflies: trunks, leaves and mushrooms
    'frame09': ('0c1020 1e2848 344070 54669c 142c34 28504c 4c8060 1c2440 2c3858 b85870 f0e0d0',
                log(WOOD, 'a'), log(WOOD, 'a'), leaves('e', 'f', 'g'),
                moss(grass('g', 'f', 'i', 'h', 'd'), 'g', 'f', 'j', 'k'), BALL, 'aeffg'),
    # 65-71 and 79-85, snow: logs in the snow
    'frame11': ('141430 343058 54487c 7c6ca0 f4f6ff a8b4e8 6c7cc0 48549c',
                snowy(log(WOOD, 'a'), 'e', 'f'), snowy(log(WOOD, 'a'), 'e', 'f'),
                wall(log(WOOD, 'a')), drift('e', 'f', 'g'), SNOW, 'abgfe'),
    # 72-78, high mountains: cut stone with snow
    'frame10': ('10163c 2c3a74 4c62a4 7c94d0 f0f6ff b4c8f4 2c3c78 1c2858',
                snowy(stones(WOOD), 'e', 'f'), snowy(stones(WOOD), 'e', 'f'),
                rocks(WOOD), drift('e', 'f', 'c'), SNOW, 'abcfe'),
    # 86-92, northern lights: ice
    'frame06': ('0c2c44 1c5468 3c8c94 88d0c4 e8fff4 14384c',
                ice(WOOD, 'e'), ice(WOOD, 'e'), crystals(WOOD, 'e'), rocks(WOOD), BLOCK, 'abcde'),
    # 93-99, stars: lines between them
    'frame01': ('0e0e2c 7078dc a8b0f8 f8f8ff 34388c',
                starry('b', 'c', 'd', 'e'), starry('b', 'c', 'd', 'e'),
                ropes(starry('b', 'c', 'd', 'e', 16)),
                sparkling('a', 'b', 'c', 'd'), STAR, 'abbcd'),
    # 100, the castle: light stone
    'frame13': ('4a3458 84688c bc9cac f0d4c4 ffe4a0 d8a45c 6c5078',
                stones(WOOD), stones(WOOD), rocks(WOOD), rocks(WOOD), TOWER, 'abcdd'),
}
# Colors of the bag, the wheel, the line and NEXT, and of the arrow and the lever. From dark to light: 7 of wood or cloth, then the outline, a small
# accent, a middle one, 4 of the line, and NEXT
GEAR = {
    # the first scenes: the wood of their posts
    'frame00': '3a1a22 5c2a26 844228 b06a38 d8924c f0bc7c fce4bc 24101a b83030 6e3428 '
               '8c5020 bc8430 e4b44c fce898 f4f070',
    'frame04': '2c1626 4c2438 74384c a45450 d07c58 ecb080 fce0bc 1e0e1c c03848 5c2c44 '
               '8c4840 c07848 eca860 fce0a0 f8f080',
    'frame02': '3a2030 5e3838 8a583e b47e4a dca85e f0cc90 fcecc8 281624 c03848 6c4438 '
               '90603c c09044 ecbc58 fceca8 f8f080',
    'frame03': '34181e 5a2e2c 8a5040 b4785a dca47a f0cca0 fcecd0 241016 b83038 6c3a34 '
               '945838 c89040 f0c058 fcecb0 f8f080',
    'frame08': '2a1420 461f2a 6a3434 965440 c07c50 e0a878 f8dcb4 1c0c16 c03848 582a30 '
               '884838 b87440 e4a850 fce09c f8f080',
    # the town: brown with violet
    'frame05': '2c142c 44223c 6c3850 96586a b88a90 d6bab4 f0e4dc 1c1020 e04848 583048 '
               '703048 a84c50 e08058 f8b878 f8d870',
    # the lighthouse: painted wood, and a line in the colors of the tower
    'frame07': '1e1638 322654 54487c 7c70a4 aca4c8 d4d0e4 f4f2fa 141028 dc5c54 40346c '
               '742c48 b04450 e88478 f8dcd4 f8e890',
    # lanterns: dark red wood
    'frame12': '300c18 4e1420 7e2828 ac4838 d08458 e4b88c f6e6cc 1a0c1c f0b848 641c24 '
               '784818 b07c28 e0b040 f8e088 f8e070',
    # fireflies: old wood with moss, and a line that glows like them
    'frame09': '141a30 22303c 3c4c4c 5c7460 90a47c c0cca0 ecf0d0 0c1020 b85870 304040 '
               '40582c 6c8c34 a4c848 e4fc90 e4fc70',
    # snow and ice: cold wood, and a line of ice
    'frame11': '1e1a40 302c60 4c4884 706ea8 9c9ccc c8cce8 f4f6ff 141430 e05c7c 403c74 '
               '40589c 6488cc 98bcf0 e0f0ff fff0a0',
    'frame10': '101a40 1e3060 385088 5c7cb0 8cacd4 bcd4f0 f4faff 0c1230 e05c7c 2c4074 '
               '305c9c 5090cc 88c4f0 dcf4ff fff0a0',
    'frame06': '082834 104450 246c74 449c98 80c8bc b8e8d8 f0fff8 061c28 e86c8c 185860 '
               '2c98a0 50c8c0 90f0dc ecfff8 f0ffa0',
    # stars: the same violet as their lines
    'frame01': '16163c 26265c 404090 6464bc 9494e0 c4c4f4 f6f6ff 0c0c28 e070a0 34347c '
               '5c60c8 888cec b8bcff f4f4ff fff0a0',
    # the castle: weathered wood next to light stone
    'frame13': '342038 503450 78586c a48490 ccb0ac e6d4c8 faf2e8 241830 d84c50 644460 '
               '785028 ac7c3c dcb05c fce8a4 fce890',
}
SNOWED = 'frame10', 'frame11'           # with snow on the bag
# brightness of the 15 colors of the arrow, in percent: they become the 7 of the wood
ARROW = 100, 12, 20, 28, 35, 44, 52, 50, 58, 64, 76, 78, 82, 90, 96
SHARED = {'frame11': (11, 14), 'frame05': (5, 15)}      # boxes of two backgrounds

# the game mirrors the right pillar of these. The pieces below and above it are in the picture
MIRRORED = 'frame00', 'frame01', 'frame06', 'frame07', 'frame10', 'frame12'
TWO_BOARDS = {'frame00': 'against_computer', 'frame04': 'two_players'}
ARROW_PLACES = {'frame00': 'computer', 'frame04': 'two players'}


def _rgb(text):
    """The nearest color that the console has, as it is in the pictures."""
    return bytes((int(text[n:n + 2], 16) * 31 + 127) // 255 * 255 // 31 for n in (0, 2, 4))


def _blend(ramp, part):
    """A color of the ramp, 0 to 100 percent from dark to light."""
    at = part / 100 * (len(ramp) - 1)
    n = min(int(at), len(ramp) - 2)
    return bytes(round(a + (b - a) * (at - n)) for a, b in zip(ramp[n], ramp[n + 1]))


def arrow_colors():
    """The file assets/graphics/arrow_colors.txt"""
    lines = []
    for name, colors in GEAR.items():
        ramp = [bytes.fromhex(c) for c in colors.split()[:7]]
        places = [str(n) for n in SHARED.get(name, (int(name[-2:]),))]
        if name in ARROW_PLACES:
            places.append(ARROW_PLACES[name])
        for place in places:
            lines.append('%s|%s' % (place, ' '.join(_blend(ramp, part).hex() for part in ARROW)))
    return '\n'.join(lines) + '\n'


def _snow_on_bag(rows):
    """Snow on top of the bag, and on its opening."""
    white, shadow = (rows[0][8 * n] for n in (23, 22))
    clear = bytes((255, 0, 255))
    for x in range(58, 87):
        top = next((y for y in range(184, 208) if rows[SCREEN + y][x] != clear), None)
        if top is not None and top < 200:
            deep = (3, 4, 4, 3, 3, 2, 3, 4, 5, 4, 3, 3, 2, 2, 3, 4)[x % 16]
            for y in range(deep):
                rows[SCREEN + top + y][x] = shadow if y == deep - 1 else white


def _draw(path, lefts, design, mirrored):
    colors, post, end, hang, floor, top, shades = design
    colors = dict(zip(LETTERS, map(_rgb, colors.split())))
    clear = bytes((255, 0, 255))
    with open(path, 'rb') as f:
        width, height, rows = read_png(f.read())
    rows = [[bytes(p[:3]) for p in row] for row in rows]

    def put(x, y, letter):
        rows[SCREEN + y][x] = clear if letter == '.' else colors[letter]

    for n in range(8 * 15):                                             # its colors
        for y in range(8):
            rows[y][8 + n] = colors.get(LETTERS[n // 8], clear)
    name = os.path.basename(path)[:-4]
    old = [rows[0][8 * n] for n in range(17, 32)]
    gear = GEAR[next((n for n, other in TWO_BOARDS.items() if other == name), name)]
    new = dict(zip(old, map(_rgb, gear.split())))
    for y in list(range(8)) + list(range(SCREEN + 168, height)):
        for x in range(136 if y < 8 else 0, 256):
            rows[y][x] = new.get(rows[y][x], rows[y][x])
    if name in SNOWED:
        _snow_on_bag(rows)
    for x in range(256):
        for y in range(16):
            put(x, 208 + y, floor(x, y))
    for left in lefts:
        right = left + 104

        def right_post(u, v):
            return post(7 - u if mirrored else u, v)
        for x in range(left, right + 8):
            for y in range(8):
                u = x - left
                put(x, 24 + y, post(u, 24 + y) if u < 8 else
                    right_post(u - 104, 24 + y) if u >= 104 else post(y, u))
        for side in (left, right):                                      # the tops of the posts
            for y, line in enumerate(top):
                for u, c in enumerate(line, -2):
                    inner = u > 7 if side == left else u < 0
                    if c != '.' and not (c == ' ' and inner):
                        put(side + u, 24 + y, '.' if c == ' ' else shades[int(c)])
        for side, pillar in ((left, post), (right, right_post)):
            # the part below 168 is its own piece. the bag covers it, or the other player's
            for y in list(range(168, 184)) + list(range(224, 232)):
                for u in range(8):
                    put(side + u, y, pillar(u, y))
    if len(lefts) == 1:
        for y in range(184, 208):
            for u in range(8):
                put(right + u, y, right_post(u, y))
        for y in range(32, 168):
            for u in range(8):
                put(left + u, y, post(u, y))
        for x in range(96):
            for y in range(24):
                put(80 + x, 56 + y, hang(x, y))
            for y in range(8):
                put(80 + x, 80 + y, end(y, x))
    with open(path, 'wb') as f:
        f.write(_png(width, height, [b''.join(row) for row in rows]))


def draw_boxes(folder='assets/graphics/boxes'):
    """Runs in the copy of the project that becomes the hack."""
    for name, design in BOXES.items():
        _draw('%s/%s.png' % (folder, name), ONE, design, name in MIRRORED)
        if name in TWO_BOARDS:
            _draw('%s/%s.png' % (folder, TWO_BOARDS[name]), TWO, design,
                  name in MIRRORED)
    with open(folder + '/../arrow_colors.txt', 'w') as f:
        f.write(arrow_colors())
