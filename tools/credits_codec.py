"""The credits script as an editable text file (standard library only).

The script at $8FC10A has 8 bytes per entry: screen position, pointer to a
zero-terminated ASCII string, tile attribute, and the number of 8 pixel rows
before the next entry ($FFFF ends it). An entry on the same row as the one
before it has a position relative to that one.
"""
import struct

SCRIPT = 0xC10A             # address of the script in bank $8F
SCRIPT_SIZE = 804           # bytes of the script and its strings
COLORS = {'red': 0x3400, 'yellow': 0x3800, 'white': 0x3C00}
COLUMNS = 31                # the game never erases the 32nd column
END_LENGTH = 7              # room for the "THE END" string


class CreditsError(Exception):
    pass


def decode(script, shared):
    """[(color, column, rows, text)]. shared maps the addresses of strings
    outside the script to their bytes."""
    names = {value: name for name, value in COLORS.items()}
    entries, column, i = [], 0, 0
    while True:
        position, pointer, attribute, rows = struct.unpack_from('<4H', script, i)
        column = (column + position // 2) & 0xFFFF
        if pointer in shared:
            text = shared[pointer]
        else:
            start = pointer - SCRIPT
            text = script[start:script.index(b'\0', start)]
        last = rows == 0xFFFF
        entries.append((names[attribute], column if column < 0x8000 else column - 0x10000,
                        0 if last else rows, text.decode('ascii').replace('@', '\xa9')))
        if last:
            return entries
        if rows:
            column = 0
        i += 8


def original_assembly(script, shared, path):
    """ca65 source for the original script. Its bytes are in the file `path`, but the addresses of
    the strings are labels, so that code before it can get longer. shared: {address: label}"""
    lines, i = ['CreditsScript:'], 0
    while True:
        words = struct.unpack_from('<4H', script, i)
        pointer = shared.get(words[1], 'CreditsScript + $%x' % (words[1] - SCRIPT))
        lines.append('        .word   $%04x, .loword(%s), $%04x, $%04x' % (
            words[0], pointer, *words[2:]))
        i += 8
        if words[3] == 0xFFFF:
            break
    return '\n'.join(lines) + '\n        .incbin "%s", $%04x\n' % (path, i)


def to_text(script, shared, end):
    out = ['# The credits, one line of text per row of this file:',
           '#   color column rows|text',
           '# color   red, yellow or white',
           '# column  0 is the left edge; a line can use columns 0 to 30',
           '# rows    8 pixel rows from this line to the next; 0 puts the next one',
           '#         on the same row (the last line\'s value is not used)',
           '# The line starting "end|" is the text that closes the versus ending.', '']
    out += ['%-6s %2d %2d|%s' % entry for entry in decode(script, shared)]
    out += ['', 'end|' + end.split(b'\0')[0].decode('ascii')]
    return ('\n'.join(out) + '\n').encode('utf-8')


def _ascii(text, number):
    text = text.replace('\xa9', '@')
    if any(not 32 <= ord(c) < 127 for c in text):
        raise CreditsError('line %d: only plain ASCII and \xa9 can be shown' % number)
    return text.encode('ascii')


def parse(text):
    """Return (entries, end text) from the edited file."""
    entries, end = [], None
    for number, line in enumerate(text.lstrip('\ufeff').splitlines(), 1):
        if not line.strip() or line.startswith('#'):
            continue
        head, bar, content = line.partition('|')
        content = content.rstrip()
        if bar and head.strip() == 'end':
            end = _ascii(content, number)
            if len(end) > END_LENGTH:
                raise CreditsError('line %d: the end text is limited to %d characters'
                                   % (number, END_LENGTH))
            continue
        fields = head.split()
        if not bar or len(fields) != 3 or fields[0] not in COLORS \
                or not fields[1].isdigit() or not fields[2].isdigit():
            raise CreditsError('line %d: expected "color column rows|text"' % number)
        color, column, rows = fields[0], int(fields[1]), int(fields[2])
        if column + len(content) > COLUMNS:
            raise CreditsError('line %d: the text ends past column %d' % (number, COLUMNS - 1))
        if rows > 255:
            raise CreditsError('line %d: at most 255 rows' % number)
        _ascii(content, number)
        entries.append((color, column, rows, content))
    if not entries or end is None:
        raise CreditsError('the file needs at least one line of credits and the "end|" line')
    entries[-1] = entries[-1][:2] + (0,) + entries[-1][3:]
    return entries, end


def assembly(entries):
    """Return (ca65 source, size in bytes) for a script and its strings."""
    strings, lines, column = {}, ['CreditsScript:'], 0
    for n, (color, x, rows, text) in enumerate(entries):
        data = text.replace('\xa9', '@').encode('ascii')
        label = strings.setdefault(data, 'CreditsText%d' % len(strings))
        lines.append('        .word   $%04x, .loword(%s), $%04x, $%04x' % (
            (x - column) * 2 & 0xFFFF, label, COLORS[color],
            0xFFFF if n == len(entries) - 1 else rows))
        column = 0 if rows else x
    for data, label in strings.items():
        lines.append('%s:\n        .byte   %s' % (label, ', '.join('$%02x' % b for b in data + b'\0')))
    size = 8 * len(entries) + sum(len(data) + 1 for data in strings)
    return '\n'.join(lines) + '\n', size
