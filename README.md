# Puzzle Bobble (J) Disassembly

A disassembly of the Super Famicom version of Puzzle Bobble that rebuilds the
ROM. The layout follows <https://github.com/everything8215/ff6>.

The source contains code only. All graphics, sound, levels and tables are
extracted from your own ROM, so no ROM data needs to be distributed.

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
| `notes` | ROM map, original listing header, open questions |
| `assets` | created by `make rip` |

Compressed graphics are listed in `tools/gfx_list.json`, labeled `Gfx_` in
`src/data`, and unpacked by `DecompressGfx`. `make rip` writes each one to
`assets/gfx` as the stream the build includes (`.lz`) and a grayscale preview
(`.png`). Editing a preview does not change the build.

Each module is one object file. `src/<module>/<module>_main.asm` includes the
other files in ROM order, so the order matters.

## Conventions

- `L_80C182` and `D_80C539` are unnamed code and data. The number is the
  address in the original ROM. To name one, replace it everywhere under `src`,
  `include`, `assets/ptr` and `tools/ptr_symbols.json`.
- `@c1dd` is a local label, named after the low 16 bits of its address.
- `longa`, `shorta`, `longi`, `shorti`, `longai` and `shortai` are single
  `rep` / `sep` instructions that also set the assembler's register sizes.
- Hardware registers start with `h`, RAM variables with `w`.

## Changing the Code

Labels, branches, jump tables and most data references are symbolic, so code
can move. Two things to know first:

- `notes/unresolved-pointers.txt` lists immediate values that are still plain
  numbers. Some are ROM pointers. Pointers stored inside the extracted data are
  not symbolic either. Test well after moving anything.
- A bank only has room to grow if it ends in `$ff` padding, which is trimmed
  during extraction. Otherwise the linker reports an overflow, and something
  has to move to another bank.
