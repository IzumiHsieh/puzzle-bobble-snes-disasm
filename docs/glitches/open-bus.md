# The open bus bug

This is about the [moving backgrounds](../assets/graphics.md#moving-backgrounds) of rounds 16-22
and 93-99.

Their speed is computed with `and $7f00`, which reads memory at `$80:7f00`. `and #$7f00` was surely
meant. Nothing is mapped there, so the result is whatever was last on the data bus (open bus). That
is the `$7f` from the instruction itself, twice: `$7f7f`, which happens to work almost like the
right constant. The background gains about one line more in 500 frames.

| Emulator | Value | |
|---|---|---|
| bsnes | `$7f7f`, rarely something else | seen in a build that logs the read |
| ares, Mesen 2, Mednafen Faust, MiSTer core | the same expected | from their source, not checked |
| Snes9x | always `$7f7f` | tested |
| Snes9x 2002 and 2005 (handheld versions) | always `$7f7f` | from their source, not checked |
| ZSNES (current port to C) | 0 | from its source, not checked |

*Rarely something else*: HDMA sets the split screen on every line. If it runs between the last byte
of the instruction and the read, its last byte is what stays on the bus. In bsnes that
happened in 9 of 17498 frames (`$0707`, `$077f`, `$017f`). Snes9x does not do this for the kinds
of HDMA that the game uses.

What the value changes, as frames of waiting after a clear at a given time (computed with the
formula of the game, which was right on 1680 frames):

| Cleared after | `$7f7f` | `$7f00` (meant) | 0 |
|---|---|---|---|
| 5 seconds (300 frames) | 107 | 107 | 128 |
| 10 seconds | 41 | 41 | 127 |
| 20 seconds | 34 | 35 | 126 |
| 30 seconds | 106 | 108 | 125 |

- With 0 the background practically stands still, and the wait is nearly always the longest one.
- One disturbed read costs at most 2 lines. In the first 30 seconds about 40% of them
  change the wait, by a frame or so. The RNG advances during the wait, so the next round
  then has other random balls.
- So a TAS of these rounds can lose sync between Snes9x and bsnes, although rarely.
- It cannot crash the game or damage anything: the value is used for this scroll only.

**Real hardware** was not tested. The console is known to keep the last value on the bus
([SNESdev wiki](https://snes.nesdev.org/wiki/Open_bus)), for about two frames, so `$7f7f` is
expected, with the same rare HDMA effect. A cartridge or flash cartridge can influence open bus.
