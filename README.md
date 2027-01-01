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

`make progress` updates these numbers. What was done is in [`notes/roadmap.md`](notes/roadmap.md).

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
`assets/gfx` as the original stream (`.lz`) and a grayscale preview (`.png`).
Everything in `assets/gfx` is only to look at. The pictures to edit are in
`assets/graphics` (see [below](#editing-sprites-and-backgrounds)).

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
(see below). The signs
and the score during the game are [pictures](#editing-sprites-and-backgrounds).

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

## Editing Sprites and Backgrounds

`make rip` writes pictures to `assets/graphics`, and `make` builds the graphics from
them. Unedited, they give the original ROM. Keep the size of every picture.

| Picture | Contents |
|---|---|
| `backgrounds/bg00.png` to `bg15.png` | what is behind the board |
| `backgrounds/two_boards.png` | the same for two players |
| `boxes/frame00.png` to `frame13.png` | the box around the board: top, left pillar, floor, and the ceiling that comes down |
| `boxes/two_players.png`, `against_computer.png` | the boxes with two boards |
| `boxes/launcher.png` | the launcher and its wheel |
| `hud/signs.png` | ROUND, FINAL ROUND, ROUND CLEAR, READY, GO, the bonus signs and their digits |
| `hud/score.png` | digits and letters of the score, 1UP, 2UP, BUBBLE, and the gauge between two boards |
| `hud/total.png` | the TOTAL plate and its digits |
| `hud/gems.png` | the gems for rounds won |
| `bubbles.png` | bubbles on the board: the 8 colors, fire, thunder, water, Super Drunk |
| `sprites/common.png` | Bub and Bob, flying and falling bubbles, popping, effects |
| `sprites/bub_results.png` | Bub and Bob when they win or lose |
| `sprites/opponent01.png` to `opponent10.png`, `super_drunk.png` | the computer's characters |
| `sprites/arrow.png` | the arrow, from straight up to the side |
| `other/*.png` | menus, title, intro and endings, in gray |

Backgrounds by round: 1-8 `bg00`, 9-15 `bg04`, 16-22 `bg02`, 23-29 `bg03`, 30-36 `bg08`,
37-43 `bg05`, 44-50 `bg07`, 51-57 `bg12`, 58-64 `bg09`, 65-71 `bg11`, 72-78 `bg10`,
79-85 `bg14`, 86-92 `bg06`, 93-99 `bg01`, 100 `bg13`, survival `bg15`. The box has the same
number, but `bg14` uses `frame11` and `bg15` uses `frame05`.

**Backgrounds** can be drawn freely, with new colors:

- Each 8x8 square (on the 8 pixel grid) can use 3 colors and the background color, which is
  the same for the whole picture. Turn off anti-aliasing when drawing.
- At most 7 different sets of 3 colors: 5 in `bg00` and `bg01`, 6 in `bg02`, 4 in `bg15` and
  `two_boards`.
- At most 112 different squares: 84 in `two_boards`, 73 in `bg01` and `bg02`. Equal and
  mirrored ones count once, also in other colors.
- `bg01` and `bg02` scroll, and the ending shows them too. `bg12` holds the four steps of
  the turning gears, 64 lines each. The top line of the others is not visible.
- The darker area inside the board is part of the picture, so draw it too if you want it.

**Boxes** (`frame` and the two with two boards) are shown where they are on the screen, 16 pixels
lower. They can have any shape, but the board itself stays where it is:

- Draw with the 32 colors on top. Each 8x8 square of the top and the floor can use 15 of them,
  either from the first 16 or from the last 16. The launcher also uses the last 16.
- Magenta is see-through. Gray areas are not part of the box. The right pillar copies the left one, mirrored in some rounds.
- The block inside the board is the ceiling that comes down. Its two upper rows repeat, the lower
  ones are its end.
- Different 8x8 squares: 80 for the top and floor, 12 for the ceiling and 10 for the pillar.
  `frame00` and `against_computer` share their tiles, colors and pillars, and have 56 and 6.
  The same goes for `frame04` and `two_players`.

**Signs and the TOTAL plate** work in the same way:

- All signs together can use 76 different squares, and the original uses all of them. Letters that
  sit the same way on the 8 pixel grid are shared, so a new word may need others to be simpler.
  The build says how many squares there are.
- Signs keep their size. The game puts the digits in the empty places, so leave room for them.
- The plate can use 12 squares besides its digits. The gray places are where the digits go. The
  digits have no limit.

**The other pictures** are tiles in the order of the ROM:

- Magenta (or a transparent pixel) is see-through. Gray areas are not used.
- The squares on top are the colors. Draw with the ones the sprite already has. Any other
  color becomes the nearest one, and the build says how many pixels that affects.
- To change a color everywhere, fill its square on top. The drawing below can keep
  the old color. `launcher.png`, `bub_results.png`, `arrow.png`, `gems.png` and `total.png`
  borrow their colors from another picture, and the build says which.
- Many sprites come in several colors (Bob is Bub with other colors), but are drawn once.

Things to know:

- A bubble is drawn twice: in `bubbles.png` for the board, and in `sprites/common.png` for
  the launcher, in flight and when it falls. All bubbles in `bubbles.png` need the same
  outline, because the game stores only one.
- The pictures in `other` show which tiles there are, not how the game puts them together.
  Magenta is color number 0, and the grays are 1 (darkest) to 15 (white).
- Graphics that outgrow their place move to unused space in other banks. There is about
  22 KB of it, shared with the other edits described here. The largest piece is 15 KB.
- Back up your pictures: `assets` is not tracked.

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

The dragons, stars and the hand-drawn intro before the logo are in
`assets/graphics/other`. The credits keep their own copy of the copyright lines.

## Editing the Sound Samples

`make rip` writes the 19 sound samples to `assets/sound/samples` as WAV files, and `make`
builds the game's samples from them. Unedited, they give the original ROM. Replace or
edit a WAV file and keep its name. Uncompressed WAV files of any rate work. Stereo is
mixed to mono.

`samples.txt`, in the same place, has a line for each sample:

```
# sample rate loop attack decay sustain fade
07      auto auto   15     7      7     0
```

- `rate`: write a lower number here (in Hz) to save memory without converting the file.
  The sound gets duller, but the pitch stays the same.
- `loop`: where the sound repeats from, for notes that are held. `auto` reads it from the
  WAV file, but many programs drop it when they save. Then write the position here.
- The other four set how the volume changes during a note. The file explains them.

Things to know:

- **Pitch:** the music plays the samples as instruments. A new sound is in tune if, at its
  own rate, it has the same pitch as the old file.
- **Memory:** all samples together can have about 36800 bytes in the sound chip, and the
  original ones leave 1261. 16 values of a WAV file take 9 bytes. So a longer sample needs
  a lower rate, or others have to be shorter. The build says how much is left. When that is
  used up, it also fills a separate piece of 1968 bytes as well as it can.
- `16_b` takes the place of `16` and `17` in some rounds (listed in `samples.txt`).
- `build/sound` gets a WAV file of every edited sample as it will sound in the game.
- Editing 04, 05, 06 or 08 changes their tone a little, even if you only change the volume.
  Their short loops change after the first pass, and the WAV file only has the first one.
- Sound data that outgrows its place moves to the unused end of bank $8E.
- Back up your files: `assets` is not tracked.

## Editing the Music and Effects

`make rip` writes the 40 pieces of music and sound effects to `assets/sound/music` as text
files, and `make` builds them back in. Unedited, they give the original ROM. The music is
32 to 40.

```
order 0 1 0 2
loop 1

pattern 0
track 0:
  tempo(120) instrument(3) len=24,gate=7,vel=15 c4 e4 g4 rest
  len=48 c5 tie
track 1:
  instrument(11) len=96 c3 rest
```

- `order` lists the patterns in the order they play. `loop` is the place in that list where
  it goes on after the end, counted from 0. Without it, the piece plays once.
- A pattern has up to 8 tracks, which play together. Line breaks and `|` mean nothing, and
  lines that start with `#` are comments.
- `len` is the length of the notes that follow: 24 is a quarter note. `gate` (0-7) is how
  much of it sounds, and `vel` (0-15) how loud it is. Both can be left out.
- Notes go from `c1` to `b6`, with `#` for sharps: `c#4`. `tie` makes the note before it
  longer.
- `instrument(7)` plays sample 07. `drum_base(10)` makes `drum0` play sample 10, `drum1`
  sample 11 and so on.
- `tempo` is in quarter notes per minute. The other commands are described in
  [notes/presentation.md](notes/presentation.md#sequences).
- `same as 1` uses another piece. To give that number its own music, replace the line.

To listen without an emulator, open the files in `build/sound/spc` with any SPC player.
They are there after an edit, with your music and samples. The original ones are in
`assets/sound/spc`. An ffmpeg that has libgme can convert them:
`ffmpeg -i "35 title.spc" -t 60 title.mp3`.

Things to know:

- If a piece has several patterns or loops, give all tracks of a pattern the same length. The
  driver plays each track on its own, so they drift apart otherwise. The build warns.
- A track cannot pause for a pattern. Fill it with rests (or leave it out for the rest of the
  piece, if that does not loop).
- All pieces together can be about 16600 bytes, and the original ones leave 1566. Equal
  tracks are stored once. The build says how much is left. This memory is separate from the
  one for samples.
- Effects (1 to 31) can only use tracks 0 to 3. While they sound, those replace tracks 7, 6, 5
  and 4 of the music, in that order. A long note there stays silent until the next one, so
  the melody is safer in tracks 0 to 3.
- There is no echo: the chip has no memory left for it.
- Older versions of these tools wrote `assets/sound/sequences`. You can delete that folder.
- Back up your files: `assets` is not tracked.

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
