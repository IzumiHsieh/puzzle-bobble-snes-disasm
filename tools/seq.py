"""Music and sound effects: conversion between the game's sequences and the text files in
assets/sound/music (standard library only).

A sequence is a list of pattern addresses, ended by 0, or by $00ff and an
address to jump to. A pattern holds 8 track addresses (0 = unused). A track is
a byte stream, described in docs/assets/sound.md.
"""
import struct

from text_codec import TextError

SEQUENCE_TABLE = 0x3400         # 40 addresses, sequence 1 first
COUNT = 40
# audio RAM for sequences. the original ones use $2300-$2f3e and $cc00-$fb56
PIECES = (0x21f6, 0x3000), (0xcc00, 0xff00)
QUARTER = 24                    # ticks. the tempo is in quarter notes per minute
DRUM_NOTE = 36                  # drums play like a c4
NOTES = "c c# d d# e f f# g g# a a# b".split()

# code: (name, number of argument bytes), from the driver's table at $1cad
COMMANDS = {
    0xe3: ("sync", 0), 0xe4: ("transpose_all", 1), 0xe5: ("tempo", 1),
    0xe6: ("tempo_fade", 2), 0xe7: ("master_volume", 1), 0xe8: ("master_fade", 2),
    0xeb: ("transpose", 1), 0xec: ("pan", 1), 0xed: ("pan_fade", 2),
    0xee: ("instrument", 1), 0xef: ("vibrato", 3), 0xf0: ("vibrato_fade", 1),
    0xf1: ("vibrato_off", 0), 0xf2: ("tremolo", 3), 0xf3: ("tremolo_off", 0),
    0xf4: ("volume", 1), 0xf5: ("volume_fade", 2), 0xf6: ("pitch_slide", 3),
    0xf7: ("pitch_envelope_to", 3), 0xf8: ("pitch_envelope_from", 3),
    0xf9: ("pitch_envelope_off", 0), 0xfa: ("echo", 3), 0xfb: ("echo_setup", 3),
    0xfc: ("echo_fade", 3), 0xfd: ("echo_off", 0), 0xfe: ("fine_tune", 1),
    0xff: ("drum_base", 1),
}


# from the game's requests (see docs/assets/sound.md); the others are unnamed
NAMES = {
    3: "shot", 4: "limit over", 5: "wall", 6: "pop", 7: "fall", 8: "rise", 9: "ceiling shake",
    10: "ceiling drop", 11: "menu 1", 12: "menu 2", 14: "challenger", 15: "ready", 16: "go",
    17: "lose", 18: "hurry count", 19: "continue count", 20: "pause", 21: "fire", 22: "thunder",
    23: "water", 25: "ending loop", 26: "super drunk falls", 32: "music 1P", 33: "stage clear",
    34: "continue screen", 35: "title", 36: "versus menu", 37: "ending",
    38: "music 2P", 39: "music super drunk", 40: "music survival",
}
MUSIC = range(32, 41)           # played on slot 0, the effects on slot 9
# nothing in the game asks for these, so a hack can use them for anything
SPARE = {1, 2, 13, 14, 19, 24, 27, 28, 29, 30, 31}
EFFECTS = set(range(1, 32)) - SPARE


# commands whose last number counts semitones up or down
SIGNED = "transpose", "transpose_all", "pitch_envelope_to", "pitch_envelope_from"


def note_name(code):
    return f"{NOTES[(code - 0x80) % 12]}{(code - 0x80) // 12 + 1}"


def word(aram, a):
    return struct.unpack_from("<H", aram, a)[0]


def order_list(aram, address):
    """(pattern addresses, address of the one it loops back to or None)."""
    patterns, where, a = [], {}, address
    while True:
        value = word(aram, a)
        if value == 0x00ff:
            target = word(aram, a + 2)
            return patterns, where.get(target, target)
        if value < 0x100:
            return patterns, None
        where[a] = len(patterns)
        patterns.append(value)
        a += 2


def track(aram, a):
    """One token per event. A leading number sets the length of what follows."""
    out = []
    while True:
        b = aram[a]
        a += 1
        if b == 0:
            return out
        if b < 0x80:
            token = f"len={b}"
            if 0 < aram[a] < 0x80:
                token += f",gate={aram[a] >> 4 & 7},vel={aram[a] & 15}"
                a += 1
        elif b < 0xc8:
            token = note_name(b)
        elif b < 0xdc:
            token = f"drum{b - 0xc8}"
        elif b == 0xe9:
            token = "tie"
        elif b == 0xea:
            token = "rest"
        elif b in COMMANDS:
            name, count = COMMANDS[b]
            args = list(aram[a:a + count])
            if name in SIGNED:
                args[-1] = (args[-1] + 128) % 256 - 128
            elif name == "pitch_slide":
                args[2] = note_name(args[2])
            args = ",".join(map(str, args))
            token = f"{name}({args})" if count else name
            a += count
        else:
            token = f"unknown(${b:02x})"
        out.append(token)


def title(number):
    return NAMES.get(number, f"sequence {number}")


def file_name(number):
    return "%02d_%s" % (number, title(number).replace(" ", "_").lower())


def _ticks(token):
    """New note length set by a token (or None), and if it is a note, rest or tie."""
    if token.startswith("len="):
        return int(token[4:].split(",")[0]), False
    return None, token in ("rest", "tie") or token.startswith("drum") and token[4:].isdigit() \
        or token[-1].isdigit() and token.rstrip("0123456789") in NOTES


def _track_lines(tokens, length):
    """Text lines of a track, a bar of four quarter notes each where that works."""
    lines, line, time = [], "", 0
    for token in tokens:
        if line and len(line) + 1 + len(token) > 90:
            lines.append(line)
            line = ""
        line += (" " if line else "") + token
        new, sounds = _ticks(token)
        length = new or length
        if sounds:
            time += length
            if time % (4 * QUARTER) == 0:
                lines.append(line)
                line = ""
    return lines + ([line] if line else []), length


def to_text(aram, number):
    address = word(aram, SEQUENCE_TABLE + 2 * (number - 1))
    lines = [f"# {number}: {title(number)}", ""]
    for other in range(1, number):
        if word(aram, SEQUENCE_TABLE + 2 * (other - 1)) == address:
            return "\n".join(lines + [f"same as {other}"]) + "\n"
    patterns, loop = order_list(aram, address)
    different = list(dict.fromkeys(patterns))
    lines.append("order " + " ".join(str(different.index(p)) for p in patterns))
    if loop is not None:
        lines.append(f"loop {loop}")
    lengths = [0] * 8
    for i, p in enumerate(different):
        lines += ["", f"pattern {i}"]
        for t in range(8):
            start = word(aram, p + 2 * t)
            if start:
                text, lengths[t] = _track_lines(track(aram, start), lengths[t])
                lines.append(f"track {t}:")
                lines += ["  " + line for line in text]
    return "\n".join(lines) + "\n"


# ----------------------------------------------------------------------------
# text to sequences
# ----------------------------------------------------------------------------

CODES = {name: (code, count) for code, (name, count) in COMMANDS.items()}


def _number(text, low, high, what):
    try:
        value = int(text)
    except ValueError:
        raise TextError(f"{what} must be a number, not {text!r}")
    if not low <= value <= high:
        raise TextError(f"{what} must be {low} to {high}, not {value}")
    return value


def _note(text):
    name = text.rstrip("0123456789")
    if name not in NOTES or text == name:
        return None
    return 0x80 + NOTES.index(name) + 12 * (_number(text[len(name):], 1, 6, "the octave") - 1)


def _encode(token):
    """The bytes of one token."""
    if token.startswith("len="):
        values = dict.fromkeys(("len", "gate", "vel"))
        for part in token.split(","):
            name, _, value = part.partition("=")
            if name not in values:
                raise TextError(f"unknown word {token!r}")
            values[name] = value
        out = [_number(values["len"], 1, 127, "len")]
        if values["gate"] is not None or values["vel"] is not None:
            if None in values.values():
                raise TextError("gate and vel go together, as in len=24,gate=7,vel=15")
            out.append(_number(values["gate"], 0, 7, "gate") << 4
                       | _number(values["vel"], 0, 15, "vel"))
            if not out[1]:
                raise TextError("gate=0 with vel=0 is not possible")
        return bytes(out)
    if token in ("tie", "rest"):
        return b"\xe9" if token == "tie" else b"\xea"
    note = _note(token)
    if note:
        return bytes([note])
    if token.startswith("drum") and token[4:].isdigit():
        return bytes([0xc8 + _number(token[4:], 0, 19, "the drum")])
    name, bracket, rest = token.partition("(")
    if name not in CODES or bracket and not rest.endswith(")"):
        raise TextError(f"unknown word {token!r}")
    if name.startswith("echo"):
        raise TextError("echo does not work in this game, all of its memory is in use")
    code, count = CODES[name]
    args = rest[:-1].split(",") if bracket else []
    if len(args) != count:
        raise TextError(f"{name} needs {count} numbers in brackets")
    out = [code]
    for i, arg in enumerate(args):
        if name == "pitch_slide" and i == 2:
            out.append(_note(arg) or _number(arg, 0x80, 0xc7, "the note of pitch_slide"))
        elif name == "instrument":
            out.append(_number(arg, 0, 17, name))
        elif name in SIGNED and i == count - 1:
            out.append(_number(arg, -128, 255, name) & 255)
        else:
            out.append(_number(arg, 0, 255, name))
    return bytes(out)


class Sequence:
    """order: pattern numbers, loop: position in it or None, patterns: {number: 8 tracks},
    each None or bytes. Or only `same`, the number of another sequence."""
    def __init__(self):
        self.order, self.loop, self.patterns, self.same = None, None, {}, None

    def __eq__(self, other):
        return vars(self) == vars(other)


def parse(text):
    result, pattern, tokens = Sequence(), None, None
    for number, line in enumerate(text.lstrip("\ufeff").splitlines(), 1):
        words = line.replace("|", " ").split()
        if not words or line.lstrip().startswith("#"):
            continue
        try:
            if words[:2] == ["same", "as"] and len(words) == 3:
                result.same = _number(words[2], 1, COUNT, "the sequence")
            elif words[0] == "order" and len(words) > 1:
                result.order = [_number(w, 0, 255, "a pattern") for w in words[1:]]
            elif words[0] == "loop" and len(words) == 2:
                result.loop = _number(words[1], 0, 255, "loop")
            elif words[0] == "pattern" and len(words) == 2:
                n = _number(words[1], 0, 255, "the pattern")
                if n in result.patterns:
                    raise TextError(f"pattern {n} is there twice")
                pattern = result.patterns[n] = [None] * 8
                tokens = None
            elif words[0] == "track":
                head, colon, rest = line.replace("|", " ").partition(":")
                if pattern is None or not colon or len(head.split()) != 2:
                    raise TextError('expected "track NUMBER:" inside a pattern')
                n = _number(head.split()[1], 0, 7, "the track")
                if pattern[n] is not None:
                    raise TextError(f"track {n} is there twice")
                tokens, pattern[n] = n, b"".join(map(_encode, rest.split()))
            elif tokens is not None:
                pattern[tokens] += b"".join(map(_encode, words))
            else:
                raise TextError(f"unknown word {words[0]!r}")
        except TextError as e:
            raise TextError(f"line {number}: {e}")
    if result.same is not None:
        if result.order or result.patterns:
            raise TextError('"same as" cannot have music of its own')
        return result
    if not result.order:
        raise TextError('no "order" line')
    for n in result.order:
        if n not in result.patterns:
            raise TextError(f"there is no pattern {n}")
    if result.loop is not None and result.loop >= len(result.order):
        raise TextError(f"loop is a position in the order, 0 to {len(result.order) - 1}")
    return result


def _time(data, length):
    """(ticks of a track, note length after it)"""
    total, a = 0, 0
    while a < len(data):
        b = data[a]
        a += 1
        if b < 0x80:
            length = b
            if a < len(data) and data[a] < 0x80:
                a += 1
        elif b < 0xdc or b in (0xe9, 0xea):
            if not length:
                raise TextError("the first note has no len")
            total += length
        else:
            a += COMMANDS[b][1]
    return total, length


def check(sequence):
    """Notes about tracks that do not stay together. What the driver cannot play, or what would
    stop the sound chip, is an error."""
    order, notes, lengths, totals = sequence.order, [], [0] * 8, [0] * 8
    for t in range(8):
        there = [sequence.patterns[n][t] is not None for n in order]
        count = sum(there)
        # the driver goes on to the next pattern at once, or ends the track for good. only
        # leaving for the rest of the music is safe
        if count and count < len(order) and (sequence.loop is not None or not all(there[:count])):
            raise TextError(f"track {t} is missing in pattern {order[there.index(False)]}. Fill it "
                            "with rests, because a track cannot pause")
    for i, n in enumerate(order):
        times = {}
        for t, data in enumerate(sequence.patterns[n]):
            if data is not None:
                try:
                    times[t], lengths[t] = _time(data, lengths[t])
                except TextError as e:
                    raise TextError(f"pattern {n}, track {t}: {e}")
                if sequence.loop is not None and i >= sequence.loop:
                    totals[t] += times[t]
        if (len(order) > 1 or sequence.loop is not None) and len(set(times.values())) > 1:
            notes.append(f"the tracks of pattern {n} have different lengths and will drift apart: "
                         + ", ".join(f"{t}: {time}" for t, time in times.items()))
    if sequence.loop is not None:
        for t in range(8):
            if sequence.patterns[order[0]][t] is not None and not totals[t]:
                raise TextError(f"track {t} repeats for ever without a note or rest")
    return list(dict.fromkeys(notes))


def build(sequences):
    """Place {number: Sequence}. Returns (blocks of audio RAM: [(address, bytes)], the table
    of 40 addresses, free bytes)."""
    parts = {}                  # contents -> address. equal ones are stored once
    free = [[start, end] for start, end in PIECES]
    memory = bytearray(0x10000)
    missing = []

    def place(size):
        for piece in free:
            if piece[1] - piece[0] >= size:
                piece[0] += size
                return piece[0] - size
        missing.append(size)
        return 0

    def store(data):
        if data not in parts:
            parts[data] = where = place(len(data))
            memory[where:where + len(data)] = data
        return parts[data]

    own = {n: s for n, s in sequences.items() if s.same is None}
    # the long ones first, so that the short ones fill what is left
    tracks = {t + b"\0" for s in own.values() for n in set(s.order)
              for t in s.patterns[n] if t is not None}
    for data in sorted(tracks, key=lambda d: (-len(d), d)):
        store(data)
    table = {}
    for number, s in own.items():
        where = {n: store(b"".join(struct.pack("<H", store(t + b"\0") if t is not None else 0)
                                   for t in s.patterns[n])) for n in s.order}
        size = 2 * len(s.order) + (2 if s.loop is None else 4)
        table[number] = start = place(size)
        order = struct.pack("<%dH" % len(s.order), *(where[n] for n in s.order))
        order += b"\0\0" if s.loop is None else struct.pack("<HH", 0xff, start + 2 * s.loop)
        memory[start:start + size] = order
    if missing:
        raise TextError("the music and effects are %d bytes too big for the sound chip. Make some "
                        "shorter, or repeat patterns in the order" % sum(missing))
    for number, s in sequences.items():
        target, steps = number, 0
        while sequences[target].same is not None:
            target, steps = sequences[target].same, steps + 1
            if steps > COUNT:
                raise TextError(f"sequence {number} is the same as itself")
        table[number] = table[target]
    blocks = [(start, bytes(memory[start:piece[0]]))
              for (start, _), piece in zip(PIECES, free) if piece[0] > start]
    return (blocks, struct.pack("<%dH" % COUNT, *(table[n] for n in range(1, COUNT + 1))),
            sum(end - start for start, end in free))
