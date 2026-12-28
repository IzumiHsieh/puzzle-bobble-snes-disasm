"""Level data as editable JSON and back (standard library only).

101 entries of 35 bytes: a color mask, then one nibble for each of 68 cells
(9 rows, alternately 8 and 7 balls).
"""
import json

COLORS = 'black red yellow green purple orange blue white'.split()
SYMBOLS = '.12345678?FWTS'                    # nibbles 0-D
ENTRY = 35
# entry order: the demo, Super Drunk (round 100), then rounds 1-99
NAMES = ['demo', '100'] + [str(n) for n in range(1, 100)]
ORDER = ['demo'] + [str(n) for n in range(1, 101)]
# cells in data order as (row, half ball position)
CELLS = [(r, h) for r in range(9) for h in range(r % 2, 15, 2)]


class LevelError(Exception):
    pass


def decode_entry(data):
    nibbles = iter(n for b in data[1:] for n in (b >> 4, b & 15))
    rows = []
    for r in range(9):
        line = [' '] * 15
        for h in range(r % 2, 15, 2):
            line[h] = SYMBOLS[next(nibbles)]
        rows.append(''.join(line).rstrip())
    colors = [name for i, name in enumerate(COLORS) if data[0] & (0x80 >> i)]
    return {'colors': colors, 'rows': rows}


def decode(data):
    """{name: level} for the whole level data."""
    entries = {name: decode_entry(data[ENTRY * i:ENTRY * (i + 1)])
               for i, name in enumerate(NAMES)}
    return {name: entries[name] for name in ORDER}


def to_json(data):
    return json.dumps(decode(data), indent=1) + '\n'


def encode_entry(name, level):
    where = 'level "%s"' % name
    if not isinstance(level, dict) or set(level) != {'colors', 'rows'}:
        raise LevelError('%s must have "colors" and "rows"' % where)
    mask = 0
    for color in level['colors']:
        if color not in COLORS:
            raise LevelError('%s: unknown color "%s" (use %s)' % (where, color, ', '.join(COLORS)))
        mask |= 0x80 >> COLORS.index(color)
    rows = level['rows']
    if len(rows) > 9:
        raise LevelError('%s has %d rows, the limit is 9' % (where, len(rows)))
    cells = {}
    for r, line in enumerate(rows):
        for h, symbol in enumerate(line):
            if symbol == ' ':
                continue
            at = '%s, row %d, column %d' % (where, r + 1, h + 1)
            if h > 14 or h % 2 != r % 2:
                raise LevelError('%s: no cell here. Odd rows start in column 1, '
                                 'even rows in column 2, then every other column' % at)
            if symbol not in SYMBOLS:
                raise LevelError('%s: unknown symbol "%s"' % (at, symbol))
            cells[r, h] = SYMBOLS.index(symbol)
    nibbles = [cells.get(cell, 0) for cell in CELLS]
    return bytes([mask]) + bytes(a << 4 | b for a, b in zip(nibbles[::2], nibbles[1::2]))


def encode(levels):
    missing = [n for n in ORDER if n not in levels]
    extra = [n for n in levels if n not in ORDER]
    if missing or extra:
        raise LevelError('the file needs "demo" and "1" to "100" (missing: %s; unknown: %s)'
                         % (' '.join(missing) or 'none', ' '.join(extra) or 'none'))
    return b''.join(encode_entry(name, levels[name]) for name in NAMES)


def warnings(levels):
    """Things that build but are probably mistakes."""
    notes = []
    for name in ORDER[1:]:
        balls = {(r, h) for r, line in enumerate(levels[name]['rows'])
                 for h, symbol in enumerate(line) if symbol not in ' .'}
        if not balls:
            notes.append('level "%s" has no balls, it is cleared as soon as it starts' % name)
        if name != '100' and any('S' in line for line in levels[name]['rows']):
            notes.append('level "%s": S (Super Drunk) belongs in level "100"' % name)
        hanging, todo = set(), [b for b in balls if b[0] == 0]
        while todo:
            r, h = cell = todo.pop()
            if cell not in hanging:
                hanging.add(cell)
                todo += [n for n in ((r, h - 2), (r, h + 2), (r - 1, h - 1), (r - 1, h + 1),
                                     (r + 1, h - 1), (r + 1, h + 1)) if n in balls]
        if balls - hanging:
            notes.append('level "%s": %d balls do not hang from the ceiling'
                         % (name, len(balls - hanging)))
    return notes
