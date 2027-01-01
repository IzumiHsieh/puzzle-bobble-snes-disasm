# Text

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
and the score during the game are [pictures](graphics.md#editing-sprites-and-backgrounds).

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
