# Roadmap

Tick items off as they are done. Details of finished work go in `findings.md`.

## 1. ACE hunt

  - [x] Interrupts and tasks (no interrupts are enabled; one stack overlap found)
  - [x]  Model the scan's 6-byte stack frames to know which slot lands on `$0A94`, `$0A86`, `$0A6E` (done: `tools/pb_overlap.py`)
  - [ ]  Emulator-check the sim's halt prediction (~33 frames of overlap, SP parked near `$0ABF`, negative `$D7xx` word at `$0AC0`, planner frozen by the BMI at `$85:F6A3`)
  - [ ]  Search boards leaving `wDemoMode` negative, `wDemoRecord` = 2 and `wDemoInputPtr` ≤ $18 at once; the sim shows this aligns only at stack phase SP = 3 (mod 6)
  - [ ] **Stack overlap follow-up** (`findings.md`, "Stack overlap")
  - [x] Spots needed and available (20-30 needed; one board can give 29)
  - [x] Which jumps are reachable (only the cannon driver, `$0AD6`)
  - [ ] Find a board leaving `$0AD6` = 17, `$0AD8` = `$D76C` (faster model of the scan)
  - [ ] See what controls the bytes at the `JMP ($nnD7)` targets
  - [ ] Follow the ROM targets for the other `$0AD6` values (13, 15 and 16 are common columns)
  - [ ] Check indexes and pointers in `$0990-$1BFF` that are used for writes
  - [ ] Reproduce from normal play, without editing memory
  - [ ] **Recorder × stack overlap** (`findings.md`, "Recorder × stack overlap")
  - [ ] Model the scan's 6-byte stack frames to know which slot lands on `$0A94`, `$0A86`, `$0A6E`
  - [ ] Search boards leaving `wDemoMode` negative, `wDemoRecord` = 2 and `wDemoInputPtr` ≤ $18 at once
  - [ ] In an emulator, confirm the record branch fires in state 9 (button bytes appearing at `$0000`-`$0100`) and frames still advance
  - [ ] Trace SP per frame and time a stack return-address overwrite (`$0080`-style `RTL` into the stream)
  - [ ] Design a payload for the entry charset (`[op, $00, m16, m16]`); check `JSR $00xx` via a $20 at entry byte 3
  - [ ] Check whether the walk can be aimed at free RAM (`$0E00`-`$1FFF`) instead of across the stack, or stopped before `$2000`
- [ ] Reset: what survives a warm boot, and resetting in the middle of an update
      (does `$0A86` survive, arming the recorder after a reset?)
- [ ] Unchecked writes: ranking and name entry, round end, pause, ending,
      special effect scripts, video transfer queues
- [ ] Two players: attacks and anything that touches both boards at once

## 2. Finishing the disassembly

- [ ] Identify the large unnamed data blocks, in case any of them is code
      (`D_8D8000`, `D_8392C2`, `D_88A8C9`, `D_858B73`)
- [ ] Name the remaining `L_xxxxxx` routines, one subsystem at a time
      (most are in the ending, menu and board graphics code)

## 3. Testing what we claim

- [ ] Check the round and RNG prediction scripts against the running game
- [ ] Check the claims in `findings.md` that come only from reading the code

## 4. ROM hacking (optional)

- [ ] Build edited sprites and backgrounds back into the ROM
- [ ] Build edited music and samples back into the ROM
- [ ] Editable tutorial text
