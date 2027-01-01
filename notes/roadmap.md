# Roadmap

Tick items off as they are done. Details of finished work go in `findings.md`.
Everything planned so far is done.

## 1. ACE hunt: done

- [x] Arbitrary code execution from normal play: achieved in
      [izumi's TAS](https://toolassisted.run/runs/M100320/), summarized in `findings.md`, "ACE".
      Nothing is left to do here.

## 2. Finishing the disassembly: done

- [x] Identify the large unnamed data blocks, in case any of them is code.
      Three are graphics: the character portraits (`Gfx_8D8000`), the aim arrow (`ArrowTiles`)
      and the rest of `BallTiles`. The fourth, `UnusedSoundData`, is sound data
      that nothing uses, followed by a leftover program (`sound_test.asm`)
- [x] Disassemble the code that was still included as data. The copy protection
      (`presentation.md`) runs at boot, and `reset.asm` has the interrupt handlers (a `brk` stops
      the game). The rest is never called
- [x] Two pieces of code were still hidden in the data and came up in a later search: a second
      sound test (`presentation.md`) and a routine of the computer player (`CpuAddFalling`)
- [x] Name all routines and all data labels

## 3. Testing what we claim: done

- [x] Check the round and RNG prediction scripts against the running game. `pb_round.py` and
      the losing row in `pb_solver.py` needed a fix
- [x] Check the claims in `findings.md` that come only from reading the code. What was run is
      marked *checked*. Claims that something is never used or never written cannot be proven
      this way
- [x] The same for `presentation.md`

## 4. ROM hacking: done

- [x] Build edited sprites and backgrounds back into the ROM
- [x] The signs (ROUND, READY, GO), the score lettering, the TOTAL plate and the layout of the boxes
- [x] Build edited samples back into the ROM
- [x] Build edited music back into the ROM
- [x] Editable tutorial text
