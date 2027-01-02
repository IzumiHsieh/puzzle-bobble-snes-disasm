# Sound

How to edit music, effects and samples is in [docs/hacking/sound.md](../hacking/sound.md).

## Requests

`QueueSound` (`$85:b8bb`) takes three values from `$b0`, `$b4` and `$b6` and puts
them in an 8-entry queue (a request is dropped if the next entry is still in
use). `UpdateSound` (`$85:b8ed`) sends one entry when the sound chip has
acknowledged the last one: `$b0` to `$2140`, `$b4` to `$2142`, `$b6` to `$2143`,
and a toggling bit to `$2141`. It also counts down a delayed effect
(`$0830` frames, effect `$0832`).

With `$b0` = 0, `$b4` is a slot and `$b6` a sequence number from 1 to 40
(0 stops the slot):

| Slot | Use in the game |
|---|---|
| 0 | music |
| 2 | pause: `$94` pauses and plays sequence 20, `$14` resumes |
| 9 | sound effects |

With `$b0` of `$f0` or more it is a command to the driver:

| `$b0` | Command |
|---|---|
| `$ff` | reset to the boot loader, before loading another sample bank |
| `$fe` | receive an upload |
| `$fd`, `$fc` | set a flag from bit 0 (sent by the settings screens; not checked) |
| `$fb`, `$fa` | write, read audio RAM (not checked) |
| `$f9`, `$f8` | write, read a DSP register (not checked) |
| `$f4` | main volume: `$b4` left, `$b6` right, 0 to `$7f`. Sent at the start with `$7f` for both |
| `$f0`-`$f3` | fade slot 0-3: `$b4` is the duration, `$b6` the target |

## Data

`UploadSoundData` (`$85:8b10`) sends a stream of blocks (length, address, bytes),
ended by a zero length and a start address.

| Stream | ROM | Loaded | Contents |
|---|---|---|---|
| `SoundData1` | `$8b:8000` | at boot | driver, tables, sequences, first samples |
| `SoundData2` | `$8c:8000` | at boot | samples |
| `SoundData3` | `$8b:df58` | at boot | last samples, their instruments (bank A) |
| `SoundData4` | `$8c:e4b0` | per round | replaces bank A (bank B) |

`ReloadSoundBank` picks bank B in one-player rounds 3, 12, 16, 28, 33, 43, 49,
57, 68, 73, 78, 87, 93 and 98 (bit table `SoundBankBRounds`).

### Audio RAM

| Address | Contents |
|---|---|
| `$1000` | driver (also its entry point) |
| `$2300`, `$cc00` | sequences |
| `$3000` | DSP pitch of 84 semitones |
| `$3200` | instruments: sample, ADSR1, ADSR2, GAIN, tune (16-bit, big-endian) |
| `$3400` | 40 sequence pointers |
| `$3c00` | sample directory (start, loop) |
| `$4000`-`$cacf` | BRR samples |

Nothing is loaded at `$3450`-`$3bff`, `$3c50`-`$3fff` and `$fb57`-`$feff`, and the driver does not
write there. Edited samples use the first two.

## Sequences

A sequence is a list of pattern addresses, ended by 0, or by `$00ff` and an
address to loop back to. A pattern is 8 track addresses (0 = unused). A track is
a byte stream:

| Byte | Meaning |
|---|---|
| `$00` | end of the track, go to the next pattern |
| `$01`-`$7f` | length in ticks of the following notes; an optional second byte below `$80` sets gate (bits 4-6) and volume (bits 0-3) |
| `$80`-`$c7` | note (C1 upwards) |
| `$c8`-`$db` | drum: instrument `drum_base` + n |
| `$e9`, `$ea` | tie, rest |
| `$e3`-`$ff` | commands, see below |

### Commands

With the names that the text files use (`tools/seq.py` converts them). The fades,
`fine_tune`, vibrato, tremolo, slides and pitch envelopes come from the driver code. How they sound was
not checked.

| Command | Meaning |
|---|---|
| `tempo(n)`, `tempo_fade(ticks, n)` | quarter notes (24 ticks) per minute |
| `master_volume(n)`, `master_fade(ticks, n)` | volume of the whole sequence, 0-255 |
| `transpose_all(n)` | semitones, for the whole sequence |
| `instrument(n)` | the entry at `$3200`, 0-17 |
| `volume(n)`, `volume_fade(ticks, n)` | volume of the track, 0-255 |
| `pan(n)`, `pan_fade(ticks, n)` | 0 right, 10 middle, 20 left |
| `transpose(n)`, `fine_tune(n)` | semitones, and 1/256 of a semitone upwards |
| `vibrato(delay, speed, depth)`, `vibrato_fade(n)`, `vibrato_off` | trembling pitch |
| `tremolo(delay, speed, depth)`, `tremolo_off` | trembling volume |
| `pitch_slide(delay, ticks, note)` | right after a note: slides to another one |
| `pitch_envelope_to(delay, ticks, n)`, `pitch_envelope_from(delay, ticks, n)`, `pitch_envelope_off` | every note slides by n semitones, away from its pitch or towards it |
| `drum_base(n)` | instrument of `drum0`. drums play like a `c4` |
| `echo...` | there, but the echo buffer has no size, and no sequence uses them |
| `sync` | counts up a variable of the driver. no sequence uses it |

`gate` picks the part of the length that sounds: 20, 40, 50, 60, 70, 80, 90 or 98%. `vel` picks one
of 16 volumes. Both tables are at `$3300`.

### Tracks and voices

Each track goes through the list of patterns on its own. At the end of its data it goes to its next
pattern at once, whatever the others do. If it has no data there, it skips that pattern instead of
waiting, and two such patterns in a row end it (two in a row not checked).

An effect gets up to four voices, from the last one down: its tracks 0 to 3 replace tracks 7 to 4 of
the music while they sound.

## What the numbers are

From the places that request them. Not checked in the game: 4, 8, 11, 15, 16, 18, 25, 26 and 33-38.
Effects use slot 9 and music uses slot 0.

| Number | Used for |
|---|---|
| 3 | shooting (`State01_Aim`) |
| 4 | the line is crossed with two players (`LoseSequenceTwoPlayers`) |
| 5 | bouncing off a side wall (`State02_Flight`) |
| 6 | popping a group |
| 7 | balls fall |
| 8 | balls rise from below |
| 9 | ceiling shaking before it comes down (`warning.asm`) |
| 10 | ceiling coming down |
| 15, 16 | voice: "Ready" (round sign), "Go" (just before the first shot, and when balls rise from below) |
| 11, 12 | menus; also a moment after a pop (11) and after a fall (12) |
| 17 | losing |
| 18 | the hurry countdown |
| 20 | pause |
| 21, 22, 23 | fire, thunder, water |
| 25 | looping effect in the ending |
| 26 | Super Drunk falls (`boss.asm`) |
| 32 | music: one-player stages |
| 33 | stage clear |
| 34 | GAME OVER, after the answer "no" on the continue screen |
| 36 | continue screen, results of versus mode, rankings |
| 35 | title |
| 37 | ending |
| 38 | music: two players |
| 39 | music: Super Drunk |
| 40 | music: survival |
| 1, 2, 13, 14, 19, 24, 27-31 | nothing requests them |

1-3, 23-24 and 26-31 are identical sequences. 13 sets its volume to 0, so it is
silent.

A note's pitch is `pitch[note] * tune / 256`, so a sample has no rate of its own.
The WAV files use note 48.
