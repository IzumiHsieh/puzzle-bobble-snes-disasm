"""Sound sequences as readable text (standard library only).

A sequence is a list of pattern addresses, ended by 0, or by $00ff and an
address to jump to. A pattern holds 8 track addresses (0 = unused). A track is
a byte stream, described in notes/presentation.md.
"""
import struct

SEQUENCE_TABLE = 0x3400         # 40 addresses, sequence 1 first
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


# from the game's requests (see notes/presentation.md); the others are unnamed
NAMES = {
    3: "shot", 5: "flight", 6: "pop", 9: "ceiling shake", 10: "ceiling drop",
    11: "menu", 12: "menu", 15: "ready", 16: "go", 17: "lose", 20: "pause",
    21: "fire", 22: "thunder", 23: "water", 25: "ending loop",
    26: "super drunk effect", 32: "music 1P", 33: "stage clear",
    34: "continue screen", 35: "title", 36: "versus menu", 37: "ending",
    38: "music 2P", 39: "music super drunk", 40: "music survival",
}
MUSIC = range(32, 41)           # played on slot 0, the effects on slot 9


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
            n = b - 0x80
            token = f"{NOTES[n % 12]}{n // 12 + 1}"
        elif b < 0xdc:
            token = f"drum{b - 0xc8}"
        elif b == 0xe9:
            token = "tie"
        elif b == 0xea:
            token = "rest"
        elif b in COMMANDS:
            name, count = COMMANDS[b]
            args = ",".join(str(x) for x in aram[a:a + count])
            token = f"{name}({args})" if count else name
            a += count
        else:
            token = f"unknown(${b:02x})"
        out.append(token)


def to_text(aram, number):
    address = word(aram, SEQUENCE_TABLE + 2 * (number - 1))
    patterns, loop = order_list(aram, address)
    lines = [f"sequence {number} at ${address:04x}"]
    for i, p in enumerate(patterns):
        lines.append(f"pattern {i} at ${p:04x}")
        for t in range(8):
            start = word(aram, p + 2 * t)
            if start:
                lines.append(f"  track {t}: " + " ".join(track(aram, start)))
    lines.append("end" if loop is None else f"loop to pattern {loop}")
    return "\n".join(lines) + "\n"
