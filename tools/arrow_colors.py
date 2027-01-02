"""Colors of the arrow and the lever for each background, as a text file (standard library only)."""
import re
import struct

BACKGROUNDS = 16
COLORS = 15
TWO_BOARDS = {'two players': 16, 'computer': 17}
EMPTY = """# The arrow, the lever and its handle have the same colors in all rounds, those of
# sprites/arrow.png. For other colors with a background, add a line with the number of the
# background and its 15 colors, in the order of arrow.png:
#   11|eeeeee 5a3929 6a4a31 ...
# With two boards, write "two players" or "computer" in place of the number.
"""


class ArrowColorsError(Exception):
    pass


def parse(text):
    """{place in the table: [15 colors as the console has them]}"""
    found = {}
    for number, line in enumerate(text.lstrip('\ufeff').splitlines(), 1):
        line = line.split('#')[0].strip()
        if not line:
            continue
        head, _, rest = line.partition('|')
        colors = rest.lower().split()
        place = ' '.join(head.lower().split())
        if place in TWO_BOARDS:
            place = TWO_BOARDS[place]
        elif place.isdecimal() and int(place) < BACKGROUNDS:
            place = int(place)
        else:
            raise ArrowColorsError('line %d: expected the number of a background, 0 to %d, or %s'
                                   % (number, BACKGROUNDS - 1, ' or '.join(TWO_BOARDS)))
        if len(colors) != COLORS or not all(re.fullmatch('[0-9a-f]{6}', c) for c in colors):
            raise ArrowColorsError('line %d: expected %d colors like 5a3929' % (number, COLORS))
        if place in found:
            raise ArrowColorsError('line %d: %s is there twice' % (number, head.strip()))
        found[place] = [r | g << 5 | b << 10 for r, g, b in (
            ((v * 31 + 127) // 255 for v in bytes.fromhex(c)) for c in colors)]
    return found


def table(found, palette):
    """The palettes of all backgrounds, then two players and computer. palette: the normal one"""
    return b''.join(palette[:2] + struct.pack('<15H', *found[n]) if n in found else palette
                    for n in range(BACKGROUNDS + len(TWO_BOARDS)))
