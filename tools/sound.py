"""The sound data: upload blocks and BRR samples (standard library only).

The game keeps four streams in the format of the SPC700 boot loader: blocks of
(length, audio RAM address, bytes), ended by a zero length and a start address.
Streams 1 and 2 are always loaded. Stream 3 or 4 is loaded on top of them,
which replaces the last samples.
"""
import struct

SAMPLE_DIR = 0x3c00
INSTRUMENTS = 0x3200            # 6 bytes each: sample, ADSR1, ADSR2, gain, tune (big-endian)
NOTE_PITCH = 0x3000             # DSP pitch of each semitone
REFERENCE_NOTE = 48             # note used to pick a playback rate for the WAV files


def load(aram, stream):
    p = 0
    while True:
        length, address = struct.unpack_from("<HH", stream, p)
        if not length:
            return aram
        aram[address:address + length] = stream[p + 4:p + 4 + length]
        p += 4 + length


def mark(stream):
    """The same blocks with every data byte set to 1."""
    out, p = bytearray(stream), 0
    while True:
        length = struct.unpack_from("<H", out, p)[0]
        if not length:
            return out
        out[p + 4:p + 4 + length] = b"\x01" * length
        p += 4 + length


def decode_brr(aram, start):
    """16-bit samples and the number of bytes read, up to the end flag."""
    out, p, older, old = [], start, 0, 0
    while True:
        header = aram[p]
        shift, mode = header >> 4, header >> 2 & 3
        for i in range(16):
            n = aram[p + 1 + i // 2] >> (0 if i & 1 else 4) & 15
            n -= 16 if n & 8 else 0
            s = (n << shift) >> 1 if shift <= 12 else (-2048 if n < 0 else 0)
            if mode == 1:
                s += old + (-old >> 4)
            elif mode == 2:
                s += 2 * old + (-3 * old >> 5) - older + (older >> 4)
            elif mode == 3:
                s += 2 * old + (-13 * old >> 6) - older + (3 * older >> 4)
            s = max(-32768, min(32767, s))
            s = ((s + 16384) & 0x7fff) - 16384      # the DSP keeps 15 bits
            older, old = old, s
            out.append(s * 2)
        p += 9
        if header & 1:
            return out, p - start, bool(header & 2)


def instruments(aram):
    """sample number -> playback rate at the reference note."""
    pitch = struct.unpack_from("<H", aram, NOTE_PITCH + 2 * REFERENCE_NOTE)[0]
    rates = {}
    for i in range(18):
        entry = aram[INSTRUMENTS + 6 * i:INSTRUMENTS + 6 * i + 6]
        tune = entry[4] << 8 | entry[5]
        rates.setdefault(entry[0], round(32000 * (pitch * tune >> 8) / 0x1000))
    return rates


def wav(samples, rate, loop_start=None):
    data = struct.pack("<%dh" % len(samples), *samples)
    chunks = b"fmt " + struct.pack("<IHHIIHH", 16, 1, 1, rate, rate * 2, 2, 16)
    chunks += b"data" + struct.pack("<I", len(data)) + data
    if loop_start is not None:      # "smpl" chunk, so that editors show the loop
        chunks += b"smpl" + struct.pack("<I9I6I", 60, 0, 0, 10**9 // rate, 60, 0, 0, 0, 1, 0,
                                        0, 0, loop_start, len(samples) - 1, 0, 0)
    return b"RIFF" + struct.pack("<I", 4 + len(chunks)) + b"WAVE" + chunks


def boot_ram(streams):
    """Audio RAM with streams 1 to 3 loaded, as after booting."""
    aram = bytearray(0x10000)
    for stream in streams[:3]:
        load(aram, stream)
    return aram


def samples(streams):
    """(name, samples, rate, loop start or None) for streams 1 to 4."""
    seen = {}
    for suffix, last in (("", streams[2]), ("_b", streams[3])):
        aram = bytearray(0x10000)
        for stream in (streams[0], streams[1], last):
            load(aram, stream)
        rates = instruments(aram)
        loaded = bytearray(0x10000)
        for stream in (streams[0], streams[1], last):
            load(loaded, mark(stream))
        for i in range(20):
            start, loop = struct.unpack_from("<HH", aram, SAMPLE_DIR + 4 * i)
            if i not in rates or start == 0xffff or not loaded[start]:
                continue
            pcm, size, looped = decode_brr(aram, start)
            body = bytes(aram[start:start + size])
            if seen.get(i) == body:
                continue
            seen[i] = body
            loop_at = (loop - start) // 9 * 16 if looped else None
            yield f"{i:02d}{suffix}", pcm, rates.get(i, 32000), loop_at
