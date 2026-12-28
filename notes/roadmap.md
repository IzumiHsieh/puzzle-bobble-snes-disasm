# Roadmap

Tick items off as they are done. Details of finished work go in `findings.md`.

## 1. ACE hunt

- [x] Interrupts and tasks (no interrupts are enabled; one stack overlap found)
- [ ] **Stack overlap follow-up** (`findings.md`, "Stack overlap")
  - [ ] Find the largest number of cells the planner can score on a real board
  - [ ] Check every variable in `$0A6E-$13FF` for one that leads to a jump
  - [ ] Reach the overlap from normal play, without editing memory
- [ ] Reset: what survives a warm boot, and resetting in the middle of an update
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
