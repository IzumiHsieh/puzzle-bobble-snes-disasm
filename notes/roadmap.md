# Roadmap

Tick items off as they are done. Details of finished work go in `findings.md`.

## 1. ACE hunt: done

- [x] Arbitrary code execution from normal play: achieved in
      [izumi's TAS](https://toolassisted.run/runs/M100320/), summarized in `findings.md`, "ACE".
      Nothing is left to do here.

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
