# Roadmap

Tick items off as they are done. Details of finished work go in the other files of `docs`.
Parts 1 to 4 are done.

## 1. ACE hunt: done

- [x] Arbitrary code execution from normal play: achieved in
      [izumi's TAS](https://toolassisted.run/runs/M100320/), summarized in `glitches/dance.md`.
      Nothing is left to do here.

## 2. Finishing the disassembly: done

- [x] Identify the large unnamed data blocks, in case any of them is code.
      Three are graphics: the character portraits (`Gfx_8D8000`), the aim arrow (`ArrowTiles`)
      and the rest of `BallTiles`. The fourth, `UnusedSoundData`, is sound data
      that nothing uses, followed by a leftover program (`sound_test.asm`)
- [x] Disassemble the code that was still included as data. The copy protection
      (`internals/leftovers.md`) runs at boot, and `reset.asm` has the interrupt handlers (a `brk` stops
      the game). The rest is never called
- [x] Two pieces of code were still hidden in the data and came up in a later search: a second
      sound test (`internals/leftovers.md`) and a routine of the computer player (`CpuAddFalling`)
- [x] Name all routines and all data labels

## 3. Testing what we claim: done

- [x] Check the round and RNG prediction scripts against the running game. `pb_round.py` and
      the losing row in `pb_solver.py` needed a fix
- [x] Check the claims about gameplay that come only from reading the code. What was not run
      is marked *not checked*. Claims that something is never used or never written cannot be proven
      this way
- [x] The same for graphics, text and sound

## 4. ROM hacking: done

- [x] Build edited sprites and backgrounds back into the ROM
- [x] The signs (ROUND, READY, GO), the score lettering, the TOTAL plate and the layout of the boxes
- [x] Build edited samples back into the ROM
- [x] Build edited music back into the ROM
- [x] Editable tutorial text

## 5. An example ROM hack

A small finished hack that shows what the tools can do: [the sunset hack](../hacks/sunset/README.md).

- [x] A level editor, for the original game and for hacks (`make editor`)
- [x] A way to build hacks next to the original game, each from its own folder (`make hack`)
- [x] Backgrounds: the sun goes down from one background to the next, and comes up again in round 100
- [x] Orange dragons: Bub in orange and Bob in violet
- [x] Boxes that go with each background, and signs in matching colors. The bubbles keep theirs, they are easy to tell apart
- [x] A title screen that goes with it
- [x] A set of our own levels, and new demos for the title loop
- [x] Our own music for everything: title, rounds, versus mode, GAME OVER, endings
- [x] Play it from start to end, and write down what was hard to do with the tools
      ([what we learned](../hacks/sunset/README.md#what-was-hard-to-do-with-the-tools))

The hack must not contain data from the original ROM. New pictures, levels and music can go in
as files. Changes to original art, like the orange dragons, go in as a script
([more about that](hacking/own-folder.md#publishing)).
