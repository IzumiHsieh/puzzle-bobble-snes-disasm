# Puzzle Bobble (J) Disassembly

A disassembly of the Super Famicom version of Puzzle Bobble that rebuilds the
ROM. The layout follows <https://github.com/everything8215/ff6>.

The source contains code only. All graphics, sound, levels and tables are
extracted from your own ROM, so no ROM data needs to be distributed.

## Progress

All code is disassembled and the build is identical to the original ROM. What is left is
giving everything a name and a description:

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

`make progress` updates these numbers. The next steps are in [`notes/roadmap.md`](notes/roadmap.md).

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
| `notes` | ROM map, original listing header, open questions |
| `assets` | created by `make rip` |

Compressed graphics are listed in `tools/gfx_list.json`, labeled `Gfx_` in
`src/data`, and unpacked by `DecompressGfx`. `make rip` writes each one to
`assets/gfx` as the stream the build includes (`.lz`) and a grayscale preview
(`.png`). Editing a preview does not change the build.

## Editing the Menu Text and Font

The build reads two files that `make rip` creates in `assets/text`. Edit them
and run `make`. Unedited, they give the original ROM.

- `menu_text.txt`: one line per menu message, `offset width|text`. Change the
  text after the `|`. The width is in 8 pixel columns: most characters take 2,
  a space and `─ ｨ ｬ` take 1. Shorter text is padded on the right (add spaces
  on the left to center it). Longer text, or a character the font lacks, stops
  the build. Buttons are written `{A} {B} {X} {Y} {L} {R} {+}`.
- `menu_font.png`: one 16x16 cell per character, 16 cells a row, in the order
  of `tools/text/menu_charmap.txt`; the last cells hold loose tiles such as
  window frames. Keep the size and use its first four colors (other colors
  become the nearest one).

Things to know:

- **Back up your edits.** `assets` is not tracked by git, and `make distclean`
  deletes it.
- Characters share some of their 8x8 tiles, so changing one can change another;
  the build prints which. If two cells draw a shared tile differently, it stops.
- A new character can't be added without code changes: the game loads exactly
  526 tiles. A new one has to take over the tiles of one you don't need.
- If the edited font no longer fits its 4155 bytes, the build moves it to the
  unused end of bank $8E.
- If `menu_charmap.txt` changes, the old picture may no longer match it. Move
  `assets/text` away and run `make rip` to get a new one.

The title screen's English text and the how-to-play screen have their own files
(see below). The in-game HUD is stored differently and is not covered.

## Editing the How-to-Play Screen

`make rip` also writes two files for the demo that explains the game. Edit one or
both and run `make`. Unedited, they give the original ROM.

- `assets/text/tutorial.txt`: which message is shown when, and for how long. A
  message can also be typed here. It is then drawn with the game's English font
  instead of its picture, centered, with up to 6 lines of 14 characters:

  ```
  title|HOW TO PLAY
  text 1|Choose the
  text 1|direction with
  text 1|the lever
  ```

- `assets/text/tutorial.png`: what each message looks like, for any other language
  or font. Messages 1 to 12 from left to right and top to bottom, then the title
  and the four tiles of the window frame (corner, top, left, inside). Draw anywhere
  inside a cell, but keep the size of the picture. Use its white and its two blues
  (other colors become the nearest one). The green is transparent.

Things to know:

- All messages together can use 384 different 8x8 tiles. Equal and mirrored tiles
  count once. The original uses 330. If there are too many, the build stops and says
  how many.
- The demo behind the window is scripted and does not wait for the messages, so
  very different times no longer match what it shows.
- Data that no longer fits its place moves to the unused end of bank $8E.

Each module is one object file. `src/<module>/<module>_main.asm` includes the
other files in ROM order, so the order matters.

## Editing Levels

`make rip` also writes `assets/levels/levels.json`, and `make` builds the levels
from it. Unedited, it gives the original ROM. Levels `"1"` to `"100"` are the
1-player rounds (`"100"` is Super Drunk) and `"demo"` is the intro, whose moves
are scripted for its own layout. Rounds 12, 17 and 19 are also played by scripted
demos, which will look wrong if you change those levels. Two-player and survival boards are random and
are not stored.

```json
"1": {
 "colors": ["red", "blue"],
 "rows": [
  "2 2 F W T ? 7 7",
  " 2           7"
 ]
}
```

- Up to 9 rows, from the ceiling down, holding 8 and 7 balls in turn. Odd rows
  start in column 1 and even rows in column 2, then every other column. Missing
  rows are empty.
- `1`-`8` are colors: 1 black, 2 red, 3 yellow, 4 green, 5 purple, 6 orange,
  7 blue, 8 white. `.` or a space is empty.
- `?` is a random color out of the level's `colors` (all eight if the list is
  empty). `colors` affects nothing else.
- `F` fire, `W` water, `T` thunder, `S` Super Drunk.
- If a hack also brings wild shots to levels with special balls, fix the bug
  described in [notes/findings.md](notes/findings.md#balls-and-specials) first.
- Balls that do not hang from the ceiling stay in the air until the game next
  checks for falling balls. The build warns about them.
- The number of levels is fixed. Back up your file: `assets` is not tracked.

## Editing the Credits

`make rip` writes `assets/credits/credits.txt`, and `make` builds the credits
from it. Unedited, it gives the original ROM. Each line is one string:

```
#   color column rows|text
yellow 11  2|DIRECTOR
white   8  5|SHOJI TAKAHASHI
end|THE END
```

- `color` is `red`, `yellow` or `white`. A line can use columns 0 to 30.
- `rows` is the distance in 8 pixel rows to the next line; 0 puts the next one
  on the same row.
- The text is ASCII, plus `©` (it takes the place of `@`).
- `end|` closes the versus ending, at most 7 characters.
- Both endings show the same credits, on fixed timers. The last line can come
  at most 119 rows after the first; the original uses 113. Past that, the build
  warns. To add more than 6 rows, shorten other gaps.
- The copyright lines here do not change the title screen's.

## Editing the Title Screen

`make rip` writes two files to `assets/title`, and `make` builds from them.
Unedited, they give the original ROM.

- `logo.png`: the logo, 160x128 pixels. Magenta (or a transparent pixel) lets
  the background show through.
  - At most 15 colors besides transparency. Turn off anti-aliasing and smooth
    brushes when drawing.
  - At most 245 different 8x8 tiles (mirrored copies count once, blank ones are
    free). The original uses all 245, so new detail in empty areas needs other
    areas to become blank or repeat.
- `title.txt`: `PUSH START` and the two copyright lines, each with its screen
  row and column.

The dragons, stars, background and the hand-drawn intro before the logo are not
covered. The credits keep their own copy of the copyright lines.

## Sound

`make rip` also writes the sound samples to `assets/sound/samples` (WAV) and the
40 music and effect sequences to `assets/sound/sequences` (text) and
`assets/sound/spc` (to play in any SPC player, or convert with an ffmpeg that has
libgme: `ffmpeg -i "35 title.spc" -t 60 title.mp3`). The build does not read
them back yet. The format is in
[notes/findings.md](notes/findings.md).

What is still to be done: [notes/roadmap.md](notes/roadmap.md).

## Conventions

- A number in a name, as in `Gfx_8ADFAD`, is the address in the original ROM. To rename
  something, replace it everywhere under `src`, `include`, `assets/ptr` and
  `tools/ptr_symbols.json`.
- `@scanLoop` and the like are local labels. In the main gameplay files they were
  named from what the code does. Elsewhere they were generated from the branches
  that reach them, so read those as a description of control flow:
  - `@loop`, `@countLoop`, `@wait`: the top of a loop.
  - `@ifX`: reached by branching when X is true.
  - `@skipIfX`: also reached by falling through, so X skips the lines above.
  - `@join`: several different paths meet here.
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
