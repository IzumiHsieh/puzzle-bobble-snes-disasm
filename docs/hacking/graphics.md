# Graphics

The pictures are in `assets/graphics`. Keep the size of every picture. Any program works
that saves normal PNG files (8 bits per channel or a palette, not interlaced).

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
| `arrow_colors.txt` | other colors for the arrow and the lever with some backgrounds |
| `other/*.png` | menus, title, intro and endings, in gray |

Which background is in which round: 1-8 `bg00`, 9-15 `bg04`, 16-22 `bg02`, 23-29 `bg03`, 30-36 `bg08`,
37-43 `bg05`, 44-50 `bg07`, 51-57 `bg12`, 58-64 `bg09`, 65-71 `bg11`, 72-78 `bg10`,
79-85 `bg14`, 86-92 `bg06`, 93-99 `bg01`, 100 `bg13`, survival `bg15`. The box has the same
number, but `bg14` uses `frame11` and `bg15` uses `frame05`.

## Backgrounds

They can be drawn freely, with new colors:

- Each 8x8 square (on the 8 pixel grid) can use 3 colors and the background color, which is
  the same for the whole picture. Turn off anti-aliasing when drawing.
- At most 7 different sets of 3 colors: 5 in `bg00` and `bg01`, 6 in `bg02`, 4 in `bg15` and
  `two_boards`.
- At most 112 different squares: 84 in `two_boards`, 73 in `bg01` and `bg02`. Equal and
  mirrored ones count once, also in other colors.
- `bg01` and `bg02` scroll, and the ending shows them too. `bg12` holds the four steps of
  the turning gears, 64 lines each. The top line of the others is not visible.
- The darker area inside the board is part of the picture, so draw it too if you want it.

## Boxes

`frame00` to `frame13` and the two for two boards show the box where it is on the screen, 16 pixels
lower. It can have any shape, but the board itself stays where it is:

- Draw with the 32 colors on top. Each 8x8 square of the top and the floor can use 15 of them,
  either from the first 16 or from the last 16. The launcher also uses the last 16.
- Magenta is see-through. Gray areas are not part of the box. The right pillar copies the left
  one. With one board, it is mirrored in `frame00`, `01`, `06`, `07`, `10` and `12`. Its part below
  the line is in the picture, so draw that mirrored too.
- The block inside the board is the ceiling that comes down. Its two upper rows repeat, the lower
  ones are its end.
- Different 8x8 squares: 80 for the top and floor, 12 for the ceiling and 10 for the pillar.
  `frame00` and `against_computer` share their tiles, colors and pillars, and have 56 and 6.
  The same goes for `frame04` and `two_players`.

The bag, the wheel, the line and NEXT use the last 16 colors, and each box has its own. So they
can look different in each background. The arrow, the lever and its handle are sprites with the
colors of `sprites/arrow.png`. `arrow_colors.txt` can give them other colors for a background: a
line has its number and the 15 colors, for example `11|eeeeee 5a3929 ...`. With two boards, write
`two players` or `computer` in place of the number. `hacks/sunset` uses both.

## Signs and the TOTAL plate

- All signs together can use 76 different squares, and the original uses all of them. Letters that
  sit the same way on the 8 pixel grid are shared, so a new word may need others to be simpler.
  The build says how many squares there are.
- Signs keep their size. The game puts the digits in the empty places, so leave room for them.
- The plate can use 12 squares besides its digits. The gray places are where the digits go. The
  digits have no limit.

## Sprites and the other pictures

These are tiles in the order of the ROM:

- Magenta (or a transparent pixel) is see-through. Gray areas are not used.
- The squares on top are the colors. Draw with the ones the sprite already has. Any other
  color becomes the nearest one, and the build says how many pixels that affects.
- To change a color everywhere, fill its square on top. The drawing below can keep
  the old color. `launcher.png`, `bub_results.png`, `arrow.png`, `gems.png` and `total.png`
  borrow their colors from another picture, and the build says which.
- Many sprites come in several colors (Bob is Bub with other colors), but are drawn once.
- A bubble is drawn twice: in `bubbles.png` for the board, and in `sprites/common.png` for
  the launcher, in flight and when it falls. All bubbles in `bubbles.png` need the same
  outline, because the game stores only one.
- The pictures in `other` show which tiles there are, not how the game puts them together.
  Magenta is color number 0, and the grays are 1 (darkest) to 15 (white).
