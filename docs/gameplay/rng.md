# Random numbers

## RNG
*Checked* in Snes9x: `pb_rng.py` gave the right seed on every frame of 300 runs of 120 frames,
each with a pause.

- `seed = 5*seed + 1` (16 bits, at `$0332`).
- One call per video frame in `VBlank_Update` (`$85:843e`), paused or not
  (*checked* by log).
- `GlintUpdate` (`$80:fd05`) adds one call per board whenever it picks a new spot,
  never while paused (*checked* by log). In one player the empty P2 board picks
  every frame.
- Glint RAM: spot `$09e0`, step timer `$09d8`, step `$09d4`; delays at `$80:fd63`.
- Round start: random level cells, P1's two balls, then two unused P2 balls.

## Ball color from the RNG
`RollColor` (`$80:dbcf`), used for your own balls and for random level cells:

```
r = (byteswap(seed >> 1) ^ seed) >> 2        # seed = $0332, not advanced here
n = number of bits set in the mask (1-8)
k = r % n
color = the k-th color (from 0) in the mask, counting from 8 (white) down to 1 (black)
```

- Mask bit for color `c` is `$80 >> (c-1)`: bit 0 is white, bit 7 is black.
- Which mask (`wColorMask`):
  - in play: colors of the balls reachable from below (flood fill from the bottom);
  - level loading: the level's mask byte;
  - boss stage (`wBossFlag`): forced to `$7f` (no black);
  - a mask of 0 becomes `$ff`. In play the scan never stores 0: if it reaches no ball, as on an
    empty board, the old mask stays (*checked*).
- When the RNG is advanced:
  - level cells with nibble 9: `RngNext`, then roll, one cell at a time in load order;
  - first two balls of a round: `RngNext` before each roll;
  - each later next ball: no `RngNext`, it uses the seed as it is at that frame.
- New top rows (survival, two players) use `RollColorFixedMask`: `RngNext`, then the
  same formula with a fixed mask (`$ff`, `$7f` on the boss stage, or from `$80:dcd8`
  by CPU level in a two-player game against the computer).
- Balls dropped from below do not use this formula (next section).
- *Checked* in Snes9x: the start of all 100 rounds with four seeds each (`pb_round.py`), 400 next
  balls in play, and 555 new top rows in survival, with two players and against every computer
  level.

## Balls dropped from below
`DropBallFromBelow` (`$80:a8bc`), one ball per frame. Script: `tools/tas/pb_drop.py`.

- Lane: `max((seed >> 2 & 7) - 1, 0)`, then the next free lane (mod 7). No lane is used
  twice in one drop.
- Lane `L` zigzags between half-positions `2L+1` and `2L+2`. The ball climbs from row 11
  while cells are empty. Position 0 is never filled.
- Color: `RngNext`, then `(seed & 7) + 1`. On the boss stage black is rerolled.
- Super Drunk: 4 balls, after the third hit on him or after 8 shots.
- Timing (*checked* in Snes9x): one ball on each of four frames in a row. The routine reads
  the seed after that frame's vblank call. Between balls the RNG is advanced by the color
  roll, player 1's glint, player 2's pick and the next vblank.
- `pb_drop.py --glint` (*checked*): lane, color and cell of all 4 balls were right in 1000
  of 1000 Super Drunk drops. With the fixed default gap of 2, about 80% were.
- Two players: the sender's pending count `$08ee` gives the size (only when the snapshot
  in `$08f2` is 2 or more). 14 or more: 7 balls in lanes 6 down to 0, and 14 is taken
  off. Otherwise `count // 2` balls in random lanes, and the odd ball stays pending.
  *Checked* in Snes9x: number, lanes, colors, cells and what stays pending, in 500 cases, 417 of them with balls.
  `pb_drop.py --versus` needs the right gaps for that: with the default of 1, fewer than half
  of the attacks were right, because the glint of both boards adds calls.
- How an attack is counted, in half balls: 2 for each popped bubble, minus a cost
  (`PopAttackCost`), plus a number for each bubble that falls (`FallAttackGain`). So 3 popped
  bubbles send nothing at a cost of 6.

  | | Cost | Per falling bubble | Ceiling: shots added to the number of colors |
  |---|---|---|---|
  | Handicap 1 | 3 | 4 | 5 |
  | Handicap 2 | 5 | 3 | 4 |
  | Handicap 3 | 6 | 3 | 3 |
  | Handicap 4 | 6 | 2 | 2 |
  | Handicap 5 | 6 | 2 | 0 |
  | Against the computer | 6 | 3 | 5 down to 2, by opponent |

  *Checked* in Snes9x: 1000 shots at every handicap and against every computer level.
