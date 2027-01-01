"""Editable sound samples: from WAV files to the sound chip's format, BRR, and the upload
streams of the game (standard library only). tools/sound.py does the opposite."""
import math
import struct

import seq
import sound
from text_codec import TextError

COUNT = 18
NAMES = ['%02d' % n for n in range(COUNT)] + ['16_b']
SHARED = range(16)                      # in both banks. 16 and 17 come with the bank

# audio RAM for samples. the sample directory is between the two pieces
MAIN = 0x3c50, 0xcc00
USUAL_START = 0x4000                    # where the original samples start
SPARE = 0x3450, 0x3c00
# ROM space of the streams
ROOMS = 0x5f58, 0x64b0, 0x16a0, 0xbba

HEADER = '''\
# The sound samples. Edit the WAV files or the numbers here, then run make.
#
# rate    auto: the WAV file's own. Or a number in Hz: the sample is converted.
#         Fewer Hz take less memory, but sound duller. The pitch stays the same.
# loop    auto: what the WAV file says. Many programs do not save that. Then write the
#         position here, in samples of the WAV file, or none. It repeats to the end.
# attack 0-15, decay 0-7, sustain 0-7, fade 0-31: how the volume changes while a note plays.
#         attack 15 is immediate. decay leads to the sustain level, 7 is full volume.
#         fade 0 keeps that level, 31 is the fastest.
#
# 16_b replaces 16 in rounds 3, 12, 16, 28, 33, 43, 49, 57, 68, 73, 78, 87, 93 and 98.
#
# sample rate loop attack decay sustain fade
'''


class Sample:
    """brr: the encoded sample, loop: offset of the block it repeats from, or None."""
    def __init__(self, brr, loop):
        self.brr, self.loop = brr, loop


# ----------------------------------------------------------------------------
# WAV files
# ----------------------------------------------------------------------------

def read_wav(data):
    """(values from -1 to 1, rate, loop (start, end) or None). Several channels are mixed."""
    if data[:4] != b'RIFF' or data[8:12] != b'WAVE':
        raise TextError('not a WAV file')
    pos, form, body, loop = 12, None, None, None
    while pos + 8 <= len(data):
        kind, length = struct.unpack_from('<4sI', data, pos)
        chunk = data[pos + 8:pos + 8 + length]
        pos += 8 + length + length % 2
        if kind == b'fmt ':
            form = struct.unpack_from('<HHIIHH', chunk)
            if form[0] == 0xfffe and len(chunk) >= 26:      # the real format comes later
                form = struct.unpack_from('<H', chunk, 24) + form[1:]
        elif kind == b'data':
            body = chunk
        elif kind == b'smpl' and len(chunk) >= 60 and struct.unpack_from('<I', chunk, 28)[0]:
            start, end = struct.unpack_from('<II', chunk, 44)
            loop = start, end + 1
    if form is None or body is None:
        raise TextError('the WAV file has no sound')
    code, channels, rate, _, _, bits = form
    size = bits // 8
    body = body[:len(body) // size * size] if size else b''
    if code == 1 and bits == 8:
        values = [(v - 128) / 128 for v in body]
    elif code == 1 and bits in (16, 24, 32):
        values = [int.from_bytes(body[i:i + size], 'little', signed=True) / (1 << bits - 1)
                  for i in range(0, len(body), size)]
    elif code == 3 and bits in (32, 64):
        values = list(struct.unpack('<%d%s' % (len(body) // size, 'f' if bits == 32 else 'd'), body))
    else:
        raise TextError('save the WAV file as uncompressed PCM, for example 16 bits')
    if not channels or not rate:
        raise TextError('the WAV file is damaged')
    if channels > 1:
        values = [sum(values[i:i + channels]) / channels
                  for i in range(0, len(values) // channels * channels, channels)]
    if not values:
        raise TextError('the WAV file is empty')
    return values, rate, loop


def resample(values, count, loop=None):
    """The same sound in `count` values. After the end it goes on at `loop`, if given."""
    if count == len(values):
        return list(values)
    step = len(values) / count
    cut = min(1, 1 / step)
    reach = 16 / cut
    size, result = len(values), []
    for n in range(count):
        middle, total, weight = n * step, 0, 0
        for i in range(math.ceil(middle - reach), math.floor(middle + reach) + 1):
            x = (i - middle) * cut
            w = (math.sin(math.pi * x) / (math.pi * x) if x else 1) * (
                0.5 + 0.5 * math.cos(math.pi * x / 16))
            weight += w
            if i >= size and loop is not None:
                i = loop + (i - size) % (size - loop)
            if 0 <= i < size:
                total += w * values[i]
        result.append(total / weight)
    return result


# ----------------------------------------------------------------------------
# BRR
# ----------------------------------------------------------------------------

def _predict(mode, old, older):
    if mode == 1:
        return old + (-old >> 4)
    if mode == 2:
        return 2 * old + (-3 * old >> 5) - older + (older >> 4)
    if mode == 3:
        return 2 * old + (-13 * old >> 6) - older + (3 * older >> 4)
    return 0


def _encode(pcm, loop, restart):
    """restart: the block at `loop` does not depend on the values before it."""
    out, old, older = bytearray(), 0, 0
    for start in range(0, len(pcm), 16):
        target = [v >> 1 for v in pcm[start:start + 16]]
        best = None
        for mode in ((0,) if not start or start == loop and restart else (0, 1, 2, 3)):
            for shift in range(13):
                a, b, error, digits = old, older, 0, []
                for want in target:
                    guess = _predict(mode, a, b)
                    digit = ((want - guess) * 2 + (1 << shift >> 1)) >> shift
                    digit = max(-8, min(7, digit))
                    value = max(-32768, min(32767, ((digit << shift) >> 1) + guess))
                    value = ((value + 16384) & 0x7fff) - 16384      # like the chip: 15 bits
                    error += (value - want) ** 2
                    if best and error >= best[0]:
                        break
                    digits.append(digit & 15)
                    a, b = value, a
                else:
                    best = error, mode, shift, digits, a, b
        _, mode, shift, digits, old, older = best
        last = start + 16 >= len(pcm)
        out.append(shift << 4 | mode << 2 | (loop is not None) << 1 | last)
        out += bytes(digits[i] << 4 | digits[i + 1] for i in range(0, 16, 2))
    return bytes(out)


def _loop_error(brr, pcm, loop):
    """How far the loop is off when it plays for the second and third time."""
    size, start = len(pcm) - loop, loop // 16 * 9
    body = bytearray(brr + 2 * brr[start:])
    for end in (len(brr), 2 * len(brr) - start):
        body[end - 9] &= ~1                     # goes on here
    heard = sound.decode_brr(body, 0)[0]
    return sum((a - b) ** 2 for a, b in zip(heard[len(pcm):], pcm[loop:] * 2)) / size


def encode_brr(pcm, loop=None):
    """pcm: 16-bit values, a multiple of 16 of them. loop: the one it repeats from."""
    first = _encode(pcm, loop, True)
    if not loop:
        return first
    # where a loop comes back, the values before it are not quite the same. often that is
    # less bad than a block that starts over
    return min(first, _encode(pcm, loop, False), key=lambda brr: _loop_error(brr, pcm, loop))


# ----------------------------------------------------------------------------
# the game's data
# ----------------------------------------------------------------------------

def blocks(stream):
    """([(address, bytes)], start address) of an upload stream."""
    result, pos = [], 0
    while True:
        length, where = struct.unpack_from('<HH', stream, pos)
        if not length:
            return result, where
        result.append((where, bytes(stream[pos + 4:pos + 4 + length])))
        pos += 4 + length


def pack_blocks(items, start):
    return b''.join(struct.pack('<HH', len(data), where) + data
                    for where, data in items) + struct.pack('<HH', 0, start)


SEQUENCES = 0x2300, 0xcc00              # blocks of the first stream


def replace_sequences(stream, items, table):
    """The first stream with other music. items, table: from seq.build."""
    old, start = blocks(stream)
    old = [(where, table if where == seq.SEQUENCE_TABLE else data)
           for where, data in old if where not in SEQUENCES]
    return pack_blocks(old + items, start)


def _banks(streams):
    """Audio RAM with bank A, and with bank B."""
    result = []
    for last in streams[2:4]:
        aram = bytearray(0x10000)
        for stream in (streams[0], streams[1], last):
            sound.load(aram, stream)
        result.append(aram)
    return result


def _instrument(name):
    """(bank, address) of an instrument. Each one plays the sample with its number."""
    return name.endswith('_b'), sound.INSTRUMENTS + 6 * int(name[:2])


def original_instruments(streams):
    """{name: sample, ADSR1, ADSR2, gain and tune}"""
    banks, result = _banks(streams), {}
    for name in NAMES:
        bank, where = _instrument(name)
        result[name] = bytes(banks[bank][where:where + 6])
    return result


def play_rate(streams, tune):
    """Rate for a WAV file, the same way as in sound.py."""
    return round(32000 * _pitch(_banks(streams)[0], sound.REFERENCE_NOTE, tune) / 0x1000)


def text_file(streams):
    lines = []
    for name, entry in original_instruments(streams).items():
        first, second = entry[1:3]
        lines.append('%-6s  auto auto %4d %5d %6d %5d'
                     % (name, first & 15, first >> 4 & 7, second >> 5, second & 31))
    return (HEADER + '\n'.join(lines) + '\n').encode()


def parse_text(text):
    """{name: (rate or None, loop: None = auto, -1 = none, or a position, two ADSR bytes)}"""
    result = {}
    for number, line in enumerate(text.lstrip('\ufeff').splitlines(), 1):
        words = line.split()
        if not words or words[0].startswith('#'):
            continue
        try:
            name, rate, loop = words[:3]
            values = [int(w) for w in words[3:]]
            if name not in NAMES or len(values) != 4:
                raise ValueError
            rate = None if rate == 'auto' else int(rate)
            loop = None if loop == 'auto' else -1 if loop == 'none' else int(loop)
        except ValueError:
            raise TextError('samples.txt, line %d: expected "sample rate loop attack decay sustain fade"' % number)
        if any(not 0 <= v <= most for v, most in zip(values, (15, 7, 7, 31))):
            raise TextError('samples.txt, line %d: attack is 0-15, decay 0-7, sustain 0-7 and fade 0-31' % number)
        if rate is not None and not 1000 <= rate <= 128000:
            raise TextError('samples.txt, line %d: the rate must be 1000 to 128000' % number)
        if loop is not None and loop < -1:
            raise TextError('samples.txt, line %d: the loop is a position, auto or none' % number)
        attack, decay, sustain, fade = values
        result[name] = rate, loop, bytes((0x80 | decay << 4 | attack, sustain << 5 | fade))
    missing = [n for n in NAMES if n not in result]
    if missing:
        raise TextError('samples.txt has no line for sample %s' % missing[0])
    return result


def _pitch(aram, note, tune):
    return struct.unpack_from('<H', aram, sound.NOTE_PITCH + 2 * note)[0] * tune >> 8


def highest_notes(aram):
    """{instrument: highest note that a sequence plays with it}"""
    result = {}
    for number in range(40):
        patterns, _ = seq.order_list(aram, seq.word(aram, seq.SEQUENCE_TABLE + 2 * number))
        instrument, transpose, drums = [0] * 8, [0] * 8, 0
        for pattern in patterns:
            for t in range(8):
                start = seq.word(aram, pattern + 2 * t)
                for token in seq.track(aram, start) if start else ():
                    command, _, value = token.partition('(')
                    octave = command.lstrip('abcdefg#')
                    if command == 'instrument':
                        instrument[t] = int(value[:-1])
                    elif command == 'transpose':
                        transpose[t] = int(value[:-1])
                    elif command == 'drum_base':
                        drums = int(value[:-1])
                    elif command.startswith('drum'):
                        instrument[t] = drums + int(command[4:])
                        i, note = instrument[t], seq.DRUM_NOTE + transpose[t]
                        result[i] = max(result.get(i, 0), min(note, 83))
                    elif octave.isdigit() and command != octave:
                        note = (seq.NOTES.index(command[:-len(octave)])
                                + 12 * (int(octave) - 1) + transpose[t])
                        i = instrument[t]
                        result[i] = max(result.get(i, 0), min(note, 83))
    return result


def _convert(name, wav, settings, original, tune, aram, top):
    """(Sample, tune, notes) for an edited WAV file. original: (pcm, rate, loop, Sample)"""
    values, rate, loop = read_wav(wav)
    notes = []
    want_rate, want_loop, _ = settings
    pcm, old_rate, old_loop, sample = original
    same = rate == old_rate and [round(v * 32768) for v in values] == pcm
    old_end = (old_loop, len(pcm)) if old_loop is not None else None
    if want_loop is None and same and loop is None:
        loop = old_end                          # only resaved, by a program without loops
    elif want_loop is not None:
        loop = None if want_loop < 0 else (want_loop, len(values))
    if same and loop == old_end and want_rate in (None, old_rate):
        return sample, tune, notes
    if loop is None and old_loop is not None and want_loop is None:
        notes.append('no loop: the WAV file has none, so it plays once. See samples.txt')

    if loop:
        if not 0 <= loop[0] < loop[1] <= len(values):
            raise TextError('the loop is outside the sound, which has %d samples' % len(values))
        values, loop = values[:loop[1]], loop[0]
    base = rate / old_rate                      # how much faster it must play
    target = want_rate or rate
    # the chip plays at most at 128000 Hz
    most = max(1, 0x3fff / max(1, _pitch(aram, top, tune))) * old_rate
    if target > most:
        target = most
        notes.append('converted to %d Hz, because the music plays it too high for more' % most)
    scale = target / rate
    if loop is not None:
        # a loop must be made of whole blocks of 16
        size = len(values) - loop
        new = max(16, round(size * scale / 16) * 16)
        scale = new / size
        count = round(loop * scale) + new
        stretch = count / len(values)
        values = resample(values, count, loop)
        loop = count - new
        front = -loop % 16
        values, loop = [0] * front + values, loop + front
        base *= stretch
    else:
        count = max(1, round(len(values) * scale))
        stretch = count / len(values)
        values = resample(values, count)
        values += [0] * (-count % 16)
        base *= stretch
    new_tune = round(tune * base)
    if not 1 <= new_tune <= 0xffff:
        raise TextError('the rate of the WAV file is too %s' % ('high' if new_tune else 'low'))
    loud = sum(abs(v) > 1 for v in values)
    if loud:
        notes.append('too loud in %d places, and clipped there' % loud)
    data = [max(-32768, min(32767, round(v * 32768))) for v in values]
    return Sample(encode_brr(data, loop), None if loop is None else loop // 16 * 9), new_tune, notes


def _originals(streams):
    """{name: (pcm, rate, loop, Sample)}"""
    result, banks = {}, _banks(streams)
    for name, pcm, rate, loop in sound.samples(streams):
        aram = banks[name.endswith('_b')]
        start = struct.unpack_from('<H', aram, sound.SAMPLE_DIR + 4 * int(name[:2]))[0]
        body = bytes(aram[start:start + len(pcm) // 16 * 9])
        result[name] = ([v for v in pcm], rate, loop,
                        Sample(body, None if loop is None else loop // 16 * 9))
    return result


def convert(streams, wavs, text):
    """({name: Sample}, {name: 6 bytes of its instrument}, changed names, {name: notes})"""
    settings, originals = parse_text(text), _originals(streams)
    banks = _banks(streams)
    tops = highest_notes(banks[0])
    result, instruments, changed, notes = {}, {}, [], {}
    for name, entry in original_instruments(streams).items():
        bank = name.endswith('_b')
        try:
            sample, tune, notes[name] = _convert(
                name, wavs[name], settings[name], originals[name],
                entry[4] << 8 | entry[5], banks[bank], tops.get(int(name[:2]), 48))
        except TextError as e:
            raise TextError('%s.wav: %s' % (name, e))
        result[name] = sample
        instruments[name] = entry[:1] + settings[name][2] + entry[3:4] + bytes(
            (tune >> 8, tune & 255))
        if sample is not originals[name][3]:
            changed.append(name)
    return result, instruments, changed, notes


def _place(samples):
    """({name: address}, free bytes) in audio RAM."""
    shared = [NAMES[n] for n in SHARED]
    size = {n: len(s.brr) for n, s in samples.items()}
    bank = max(size['16'] + size['17'], size['16_b'])
    need = sum(size[n] for n in shared) + bank
    start = USUAL_START if need <= MAIN[1] - USUAL_START else MAIN[0]
    spare, room = [], SPARE[1] - SPARE[0]
    if need > MAIN[1] - start:
        # fill the small piece as well as possible
        fills = {0: []}
        for name in shared:
            for total, names in list(fills.items()):
                if total + size[name] <= room:
                    fills.setdefault(total + size[name], names + [name])
        spare = fills[max(fills)]
        need -= sum(size[n] for n in spare)
    free = MAIN[1] - MAIN[0] - need
    if free < 0:
        big = sorted(size, key=size.get, reverse=True)[:4]
        raise TextError('the samples are %d bytes too big for the sound chip. Make some shorter, '
                        'or give them a lower rate in samples.txt. The biggest: %s'
                        % (-free, ', '.join('%s (%d bytes)' % (n, size[n]) for n in big)))
    places, pos = {}, SPARE[0]
    for name in spare:
        places[name], pos = pos, pos + size[name]
    pos = start
    for name in shared:
        if name not in places:
            places[name], pos = pos, pos + size[name]
    places['16'] = places['16_b'] = pos
    places['17'] = pos + size['16']
    return places, free


def _split(items, room):
    """(what fits in `room` bytes of a stream, the rest)"""
    now, rest = [], []
    for where, data in items:
        part = max(0, min(len(data), room - 4))
        if part:
            now.append((where, data[:part]))
            room -= 4 + part
        if part < len(data):
            rest.append((where + part, data[part:]))
    return now, rest


def build_streams(streams, samples, instruments):
    """(the four streams, which of 3 and 4 need another place, free audio RAM)"""
    places, free = _place(samples)

    def entry(name):
        where, sample = places[name], samples[name]
        # samples that do not loop never use the second address
        return struct.pack('<HH', where, where + (len(sample.brr) if sample.loop is None
                                                  else sample.loop))

    shared = [NAMES[n] for n in SHARED]
    directory = b''.join(entry(NAMES[n]) for n in range(COUNT)) + b'\xff' * 8
    chunks = []                                 # neighbors in one block
    for name in sorted(shared, key=places.get):
        if chunks and chunks[-1][0] + len(chunks[-1][1]) == places[name]:
            chunks[-1] = chunks[-1][0], chunks[-1][1] + samples[name].brr
        else:
            chunks.append((places[name], samples[name].brr))
    first, first_start = blocks(streams[0])
    fixed = [b for b in first if b[0] not in (sound.SAMPLE_DIR, USUAL_START)]
    fixed.append((sound.SAMPLE_DIR, directory))

    last = []
    for stream, names, own in ((streams[2], NAMES[:18], ('16', '17')),
                               (streams[3], NAMES[:16] + ['16_b'], ('16_b',))):
        table = b''.join(instruments[n] for n in names)
        old = next(data for where, data in blocks(stream)[0] if where == sound.INSTRUMENTS)
        items = [(places[own[0]], b''.join(samples[n].brr for n in own)),
                 (sound.INSTRUMENTS, table + old[len(table):])]
        if samples['16'].loop is not None or samples['16_b'].loop is not None:
            items.append((sound.SAMPLE_DIR + 4 * 16, entry(own[0])))
        last.append(pack_blocks(items, blocks(stream)[1]))

    for moved in ((), (4,), (3,), (3, 4)):
        if any(len(last[n - 3]) > ROOMS[n - 1] for n in (3, 4) if n not in moved):
            continue
        rooms = [ROOMS[0] + (ROOMS[2] if 3 in moved else 0) - 4,
                 ROOMS[1] + (ROOMS[3] if 4 in moved else 0) - 4]
        one, rest = _split(chunks, rooms[0] - sum(4 + len(data) for _, data in fixed))
        two, rest = _split(rest, rooms[1])
        if not rest:
            return ([pack_blocks(fixed + one, first_start),
                     pack_blocks(two, blocks(streams[1])[1])] + last, moved, free)
    raise TextError('the samples do not fit in the ROM. Make some shorter')
