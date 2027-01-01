# Computer player

## In short

Code in `src/system/cpu_player.asm`.
Tested with 700 plans on random boards, with every level and difficulty.

- Tries angles 4-123, one per frame, then scores each reachable cell by the size of
  the color group there. No falling balls, next ball or attack size.
- No pair or match anywhere: it aims for the highest cell. Otherwise it goes through the cells
  from the top and remembers each new best score of 2 or more. If that happened only once, it
  takes that cell. If more often, it takes the best score, or sometimes the first cell of a
  fixed list (rows 9 and 10 first) that pops.
- In "danger" (a ball in row 6) it always takes the best score instead of the first popping
  cell, and uses a shorter delay.
- Difficulty: `$0b3a` (0-2) and the opponent pick waiting times and the chance of an aim error.
  See [speed and mistakes](#speed-and-mistakes).
- Calls the RNG up to 4 times per shot, usually 2.
- A two-ball lookahead (planner states 6 and 7) is not used.
- `CpuAddFalling` is not called either. It removes the group from a copy of the board and counts
  what would fall. With it the computer would have known about falling balls.

## Speed and mistakes

The option 敵のつよさ (`wDifficulty`: 0 weak, 1 normal, 2 strong) and the opponent choose 8 numbers
from `CpuParamTbl`. The [opponents](versus.md#against-the-computer) are 1 to 10.

**Speed.** The computer waits, and thinks at the same time. Thinking alone takes at least about 130
frames (see below), so the shorter waiting times make no difference. Frames from the moment when it could
shoot until it does, the middle one of about 20 to 30 shots each:

| Opponent | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| weak | 232 | 192 | 186 | 201 | 157 | 147 | 145 | 139 | 145 | 144 |
| normal | 178 | 176 | 146 | 161 | 146 | 141 | 146 | 153 | 138 | 142 |
| strong | 147 | 144 | 148 | 142 | 150 | 141 | 142 | 145 | 140 | 142 |

So from opponent 5 on, and for all of them with "strong", the speed is the same: two to three
seconds for each shot. What makes the later ones better is that they aim well.

**Mistakes.** The chance, out of 16, that it aims 3 steps too far to the left or 1 to the right:

| Opponent | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| weak | 9 | 7 | 7 | 6 | 5 | 4 | 3 | 3 | 1 | 2 |
| normal | 5 | 4 | 5 | 3 | 3 | 2 | 1 | 1 | 0 | 0 |
| strong | 3 | 3 | 2 | 2 | 1 | 1 | 0 | 0 | 0 | 0 |

**A worse choice.** The chance, out of 16, that it takes the first cell that pops instead of the best
one. This does not depend on the option:

| Opponent | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| | 7 | 4 | 8 | 2 | 1 | 3 | 5 | 2 | 1 | 4 |

The chances come from the table and the code. The times were measured in Snes9x.

## Two passes: enumerate angles, then score cells

Picking a shot is two passes over the planner's own state machine (one step per
frame, see below), and they count different things.

**Pass 1 -- enumerate (`CpuEnumerateAngles`, plan state 1): one angle per frame.**
`wCpuAngleCounter` (0-119) maps to an angle by `((c >> 1) | $40)`, mirrored with
`eor #$7f` on odd counters, which spirals out from centre: 64, 63, 65, 62, ...,
reaching 123 (counter 118) and 4 (counter 119) -- 120 angles, 4..123, never 124.
Each frame it shoots one angle (`CpuSimulateShot`) to a landing cell and, if that
cell has no angle yet, records the angle in `wCpuAngleByCell` (`$7ffc00`, indexed
by cell offset) and appends the cell to `wCpuCellList` (`$7fff00`). Because the
order is centre-out, the **first** angle to reach a cell -- the most central --
wins; later angles that land on a taken cell still cost a frame but add nothing.
The result is the set of **distinct reachable cells**, each tagged with one angle.

**Pass 2 -- score (`CpuScoreCells`, plan state 3): one reachable cell per frame.**
It walks `wCpuAngleByCell` by cell offset from `wCpuScoreCursor`, skipping empty
(unreachable) cells for free within the frame, and on each reachable cell scores
exactly one: `CpuScoreCell` drops the current ball there, runs `CountMatchGroup`
for the group size, takes the ball back, stores the size in `wCpuScoreByCell`
(`$7ffe00`), plus 8 if the group pops, and keeps the best. Then it returns, resuming at the next
cell next frame. So scoring takes **one frame per distinct reachable cell** -- not per angle, and
not per board cell.

So one plan is roughly `CpuPlanStart` (1 frame, merged with the first angle) +
~120 enumeration frames + `CpuScoreReset` (1) + *N* scoring frames (*N* = distinct
reachable cells) + `CpuPlanChoose` (1), then the driver aims and fires.

In a test with an injected board, enumeration ran one angle per
frame up to counter 119 with `wCpuCellsFound` climbing then plateauing at the
distinct-cell count, and scoring then ran one reachable cell per frame (e.g. 10
reachable cells took 10 scoring frames).

**The buffers** sit at the top of WRAM:

| Buffer | Address | Size | Holds |
|---|---|---|---|
| `wCpuAngleByCell` | `$7FFC00` | 256 B | one angle per cell offset; the dedup + scoring table. Both players use the same one |
| `wCpuScoreByCell` | `$7FFE00` | 256 B | the score of each cell: group size, plus 8 if it pops |
| `wCpuCellList` | `$7FFF00` | 256 B | the compact list of distinct reachable cells |

`wCpuCellList` is the last 256 bytes of WRAM, and the append in
`CpuEnumerateAngles` (`sta wCpuCellList,x` / `inx` / `inx`) has **no bounds
check**. It still cannot overflow: the landing cell is masked `and #$00fe` into
one of 128 slots and each slot is listed only once, so at most 128 two-byte
entries land in exactly the 256 bytes available -- safe by construction, not by a
check. (The list is only read by the unused two-ball lookahead, plan states 6/7;
the live scoring walks `wCpuAngleByCell` instead, so in normal play the list is
built every shot and never read.)

This is why the Dance glitch is paced **per reachable cell, not per angle**: pass 2
is the one that calls `CountMatchGroup`, so each scored cell is one `ClearVisited`
plus one re-mark of the shared `wBoardVisited`. Resuming the planner mid-pass-2
(the autoplay toggle) advances it one cell -- one clobber -- per frame.

## The planner is not a player state

Choosing the shot is **not** a step in the [player state
machine](../internals/engine.md#player-state-machine). It is a separate pair of machines in
`cpu_player.asm`, each with its own state variable, driven by `CpuUpdate` once per frame:

- `wCpuPlanState` -- the planner (`CpuDriveStateTbl`'s sibling table `CpuPlanStateTbl`:
  `CpuEnumerateAngles`, `CpuScoreCells`, ...). Decides *which* angle to shoot.
- `wCpuDriveState` -- the cannon driver (`CpuDriveStateTbl`: `CpuDriveStart`,
  `CpuDriveWait`, `CpuDriveWaitExtra`, `CpuDriveSteer`, `CpuDriveFire`).
  *Executes* the chosen angle.

`CpuUpdate` is called from `game_loop.asm` **before** `PlayerStateDispatch`, and
after the real pad has been read:

```
CpuUpdate:
        ldx     wCpuPlanState
        bmi     @skip                   ; planner frozen? skip the plan step
        jsr     (.loword(CpuPlanStateTbl),x)    ; one planner step
@skip:
        jsr     CpuDriveCannon          ; one driver step
```

The driver's only output is **fake joypad input**: `CpuDriveSteer` holds left or
right (`$0200`/`$0100` into `wJoyHeld`) until `wAimAngle` reaches the planned
`wCpuAimAngle`, then `CpuDriveFire` presses B (`$8000` into `wJoyPress`). Because
this runs before `PlayerStateDispatch`, the player machine then reads those bits
and cannot tell a CPU shot from a human one -- the fire press turns its state
0 -> 1 through the same `game_loop` path a human uses.

The two machines are tied together at three points:

- `wCpuAimReady` couples planner -> driver: the driver steers and fires only
  once the planner has set it.
- `State01_Aim` writes `wCpuPlanState = $FFFF` when a CPU player launches. That
  is the negative value `CpuUpdate`'s `bmi` tests, so the planner stops thinking
  while the ball is in flight and resolving.
- `State16_BossCheck` clears `wCpuPlanState` back to 0, waking the planner for
  the next shot.

So one CPU shot is: planner picks an angle -> driver steers and fires via the
fake pad -> player machine goes `0 -> 1 Aim` and freezes the planner at launch
-> the shot plays out through player states 2..12 -> state 16 resets the planner.
Toggling survival autoplay freezes/resumes `wCpuPlanState` mid-plan, which is
what lets the planner's scoring step overlap the paced board scan (state 9) on
the shared private stack -- see [The Dance glitch](../glitches/dance.md#the-dance-glitch).
