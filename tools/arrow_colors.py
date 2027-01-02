"""Colors of the arrow and the lever for each background, as a text file (standard library only)."""
import re
import struct

BACKGROUNDS = 16
COLORS = 15
EMPTY = """# The arrow, the lever and its handle have the same colors in all rounds, those of
# sprites/arrow.png. For other colors with a background, add a line with the number of the
# background and its 15 colors, in the order of arrow.png:
#   11|eeeeee 5a3929 6a4a31 ...
# With two boards they always have the normal ones.
"""


class ArrowColorsError(Exception):
    pass


def parse(text):
    """{number of the background: [15 colors as the console has them]}"""
    found = {}
    for number, line in enumerate(text.lstrip('\ufeff').splitlines(), 1):
        line = line.split('#')[0].strip()
        if not line:
            continue
        head, _, rest = line.partition('|')
        colors = rest.lower().split()
        if not head.strip().isdecimal() or int(head) >= BACKGROUNDS:
            raise ArrowColorsError('line %d: expected the number of a background, 0 to %d'
                                   % (number, BACKGROUNDS - 1))
        if len(colors) != COLORS or not all(re.fullmatch('[0-9a-f]{6}', c) for c in colors):
            raise ArrowColorsError('line %d: expected %d colors like 5a3929' % (number, COLORS))
        if int(head) in found:
            raise ArrowColorsError('line %d: background %d is there twice' % (number, int(head)))
        found[int(head)] = [r | g << 5 | b << 10 for r, g, b in (
            ((v * 31 + 127) // 255 for v in bytes.fromhex(c)) for c in colors)]
    return found


def table(found, palette):
    """The palettes of all backgrounds, and the normal one for two boards. palette: its 32 bytes"""
    return b''.join(palette[:2] + struct.pack('<15H', *found[n]) if n in found else palette
                    for n in range(BACKGROUNDS)) + palette
