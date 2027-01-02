# Board and balls

Variables that exist for each player are usually 2 bytes apart: player 2 is at +2.

## Board
- P1 at `$7f:d200`, P2 at `$7f:d300`. Row 0 is the top. 16 bytes (8 words) per row.
- A position `pos` (0-14) counts half-ball widths within a row.
  Address = board + `16*row + 2*(pos >> 1)`.
- `pos & 1 == (row ^ $0856) & 1`. 0 is a row of 8, 1 a row of 7 (8th word unused).
- Neighbors of (row, pos): (row, pos±2), (row-1, pos±1), (row+1, pos±1).
  In memory, word `i` of an 8 row touches words `i-1` and `i` above and below;
  in a 7 row, words `i` and `i+1`.
- Ceiling drop: parity `$0856` flips, rows move down one, and the new top row is
  `$ffff` (survival and two-player add balls instead).

## Balls and specials
| Cell value | Meaning | Level data nibble |
|---|---|---|
| 1-8 | black, red, yellow, green, purple, orange, blue, white | 1-8 |
| 9 | fire | A |
| 10 | thunder | C |
| 11 | water | B |
| 12 | Super Drunk bubbles; the wild shot has this value too, but its own sprite | D |
| `$ffff` | solid ceiling | |

Bit 15 set means a cell never matches a color. Level nibble 0 is empty, 9 is random.

- **Fire** clears itself and nine cells: two beside it, four in the row above and
  three two rows above. None below.
- **Thunder** clears along its row. Bit 6 of `$08be` picks the side (aim left sends
  it right). `$08be` follows the aim angle but skips 64, so a shot straight up uses the side
  aimed at before. At the start of a round it is 64, and then thunder goes left.
- **Water** recolors to the rarest color on the board (ties: lowest number).
- **Wild shot** (value 9 or more): removes every ball matching its first neighbor,
  or sets off that neighbor if it is special.
- The game never has a wild shot next to a special ball. If a hack does, it needs
  [a fix](../hacking/levels.md#wild-shots-and-special-balls).
- Points: 1000 for hitting a special ball, 800 for each ball that fire or thunder removes,
  500 for each ball that water recolors. The special ball itself gives nothing more.
- Tested with about 900 shots at special balls and 700 wild shots on random boards: all gave the
  predicted board, ball count and score.
- Effect scripts are at `$85:e7ab`-`$85:e86a`.

## Shooting, popping and falling
- No live collision. The landing cell comes from paths in bank `$81`, chosen by angle
  and parity: the first occupied cell on the list decides where the ball stops.
- Popping: a group of 3 or more of the same value.
- A ball that stays in row 11 loses the round. One that lands there and pops does not.
  With two players, an empty board wins.
- Each bounce off a side wall gives 50 points.
- Falling: copy the board to `$7f:d400`, flood from the ceiling row clearing every
  occupied cell reached, then drop what is left, one ball per frame.
- Tested with 1500 shots on random boards: landing cell, flight time, board, ball count, score,
  color mask and order of the states were all as predicted.

## Aiming and shooting
- `wAimAngle` (`$08ba`) is 4-124, 64 is straight up. Only two places write it: round
  setup (64) and the steering code in `game_loop.asm`.
- Steering sums the inputs (up to +-4) but moves only one step, then clamps to 4-124,
  so even a bad value is pulled back. The computer player uses the same path.
- `wPlayerState` 1 means a shot was requested. It is handled in the same frame: the ball leaves
  (state 2), or, while launching is blocked, the state goes back to 0 and the press is lost.
  For logging real shots, watch for 2 being written, or execution of `$80:a08c`.

## HURRY UP

If you wait too long, the ball is shot for you. This works the same in all modes, also for the
computer:

- After 300 frames the character gets impatient and HURRY UP appears. Then a countdown goes from 5
  to 1, and the ball leaves. All of it takes 644 frames, almost 11 seconds.
- Time only counts while you can shoot, so not while a ball is flying, bubbles fall or the ceiling
  comes down. It starts again with each shot. It does not run before the round starts, or
  after a clear.
- Between two players, a [handicap](versus.md#hurry-up) makes the first part shorter.
- In the demo with two players, HURRY UP appears at once. That is a bug: the handicap is 0 there, so
  `GetHurryDelay` reads outside of its table, at `$81:ee20`, and the time becomes negative.
  [The ceiling has the same bug](../glitches/small-bugs.md#the-ceiling-of-the-demo-with-two-players).
- The code is `UpdateLauncherAnim` with `HurryScript` (`launcher_anim.asm`), and the forced shot is
  `wForcedShot`.
- Measured in Snes9x in one-player rounds, against Super Drunk, in survival and in versus mode.
