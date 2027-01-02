# Text

The signs (ROUND, READY, GO) and the score during the game are
[pictures](graphics.md#signs-and-the-total-plate).

## Menu text and font

Two files in `assets/text`:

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

- Characters share some of their 8x8 tiles, so changing one can change another;
  the build prints which. If two cells draw a shared tile differently, it stops.
- A new character can't be added without code changes: the game loads exactly
  526 tiles. A new one has to take over the tiles of one you don't need.
- If `menu_charmap.txt` changes, the old picture may no longer match it. Move
  `assets/text` away and run `make rip` to get a new one.

## How-to-play screen

Two files for the demo that explains the game:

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

## Title screen

Three files in `assets/title`:

- `logo.png`: the logo, 160x128 pixels. Magenta (or a transparent pixel) lets
  the background show through.
  - At most 15 colors besides transparency. Turn off anti-aliasing and smooth
    brushes when drawing.
  - At most 245 different 8x8 tiles (mirrored copies count once, blank ones are
    free). The original uses all 245, so new detail in empty areas needs other
    areas to become blank or repeat.
- `background.png`: what is behind the logo, the original stars on green. It has two pictures of
  256x256 pixels, one above the other. The game shows them in turn, each for 16 frames.
  - Each picture repeats in both directions, because the background scrolls. The screen shows
    224 lines at a time.
  - At most 15 colors in each 8x8 square, and about 30 in all: the squares have to fit in two
    palettes of 15. The build says if they do not.
  - At most 266 different 8x8 squares in both pictures together (mirrored copies count once).
  - With `scroll|off` in `title.txt` it stands still. Then the top 224 lines are on the screen, and
    the others are never seen.
- `title.txt`: `PUSH START` and the two copyright lines, each with its screen
  row and column. It also has three settings:
  - `scroll`, on or off: does the background move.
  - `intro_color`: the color around the logo while it appears.
  - `long_music`, on or off. The original stops the title music half a second after the title
    appears. With `on` it can go on until the demo starts, about 16 seconds after the intro begins.

The dragons and the hand-drawn intro before the logo are
[gray pictures](graphics.md#sprites-and-the-other-pictures) in `assets/graphics/other`. The credits
keep their own copy of the copyright lines. `stars.png` is for
the hidden sound menu, which has the same stars.

## Credits

Each line of `assets/credits/credits.txt` is one string:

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
