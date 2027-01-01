# Roadmap

Tick items off as they are done. Details of finished work go in `findings.md`.

## 1. ACE hunt: done

- [x] Arbitrary code execution from normal play: achieved in
      [izumi's TAS](https://toolassisted.run/runs/M100320/), summarized in `findings.md`, "ACE".
      Nothing is left to do here.

## 2. Finishing the disassembly

- [x] Identify the large unnamed data blocks, in case any of them is code.
      Three are graphics: the character portraits (`Gfx_8D8000`), the aim arrow (`ArrowTiles`)
      and the rest of `BallTiles` (`D_88A8C9`). The fourth, `UnusedSoundData`, is sound data
      that nothing uses, followed by a leftover program (`sound_test.asm`)
- [x] Disassemble the code that was still included as data. The copy protection
      (`presentation.md`) runs at boot, and `reset.asm` has the interrupt handlers (a `brk` stops
      the game). The rest is never called
- [ ] Name the remaining `L_xxxxxx` routines, one subsystem at a time
      (`src/game` and `src/menu` are done; `src/system` and a few in `src/demo` are left)

## 3. Testing what we claim

- [ ] Check the round and RNG prediction scripts against the running game
- [ ] Check the claims in `findings.md` that come only from reading the code

## 4. ROM hacking (optional)

- [ ] Build edited sprites and backgrounds back into the ROM
- [ ] Build edited music and samples back into the ROM
- [ ] Editable tutorial text
