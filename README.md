# Puzzle Bobble (J) Disassembly

A disassembly of the Super Famicom version of Puzzle Bobble that rebuilds the
ROM. The layout follows <https://github.com/everything8215/ff6>.

The source contains code only. All graphics, sound, levels and tables are
extracted from your own ROM, so no ROM data needs to be distributed.

## Progress

All code is disassembled, everything has a name, and the build is identical to the original
ROM. Graphics, text, levels, music and samples can be edited (see below).

<!-- progress: written by "make progress" -->
**0 of 530 routines have no name yet** (100% named).

| Part | Contents | Routines | Unnamed | Named |
|---|---|---|---|---|
| `src/game` | gameplay | 221 | 0 | 100% |
| `src/system` | system, sound, computer player | 159 | 0 | 100% |
| `src/demo` | demos, bonuses | 19 | 0 | 100% |
| `src/menu` | title, menus, ending | 131 | 0 | 100% |

0 data labels have no name yet either.
<!-- /progress -->

`make progress` updates these numbers. What was done is in [`docs/roadmap.md`](docs/roadmap.md).

## Build Instructions

Install:

- GNU Make
- cc65 (`ca65` and `ld65`): <https://cc65.github.io>
- Python 3 (standard library only)

On Windows, use WSL, MSYS2 or Cygwin.

Copy an unmodified Puzzle Bobble (J) ROM into `vanilla`, then:

| Command | Result |
|---|---|
| `make` | extracts the data the first time, then builds `build/rom/puzzle-bobble.sfc` |
| `make verify` | compares the build with your ROM, byte for byte |
| `make rip` | extracts any missing data files again, keeps the ones you edited |
| `make progress` | counts what has no name yet and updates the numbers above |
| `make clean` | deletes `build` |
| `make distclean` | also deletes `assets`, including edited files |

Extraction first checks the ROM against a hash of each code region, and stops
with a list of the regions that differ if it is another version.

`build/rom` also gets a map, a label file and a `.dbg` file for debuggers.
`build/lst` has listings with the assembled bytes.

## Layout

| Path | Contents |
|---|---|
| `src/game` | bank $80: main program and gameplay |
| `src/system` | bank $85: init, interrupts, sound, score, effects, CPU player |
| `src/demo` | bank $8C: demo playback, bonuses, boss clear |
| `src/menu` | bank $8F: title, menus, password, ending |
| `src/data` | the other banks, raw data |
| `include` | macros, hardware registers, RAM symbols, shared symbols |
| `cfg` | linker configuration |
| `tools` | extraction, checksum and compare scripts |
| `docs` | how the game works, how to change it, glitches, ROM map |
| `assets` | created by `make rip` |

Compressed graphics are listed in `tools/gfx_list.json`, labeled `Gfx_` in
`src/data`, and unpacked by `DecompressGfx`. `make rip` writes each one to
`assets/gfx` as the original stream (`.lz`) and a grayscale preview (`.png`).
Everything in `assets/gfx` is only to look at. The pictures to edit are in
`assets/graphics` (see [below](docs/hacking/graphics.md#editing-sprites-and-backgrounds)).
