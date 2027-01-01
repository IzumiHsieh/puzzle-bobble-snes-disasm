# Findings

From static reading of the code unless marked *checked*. P2 copies of per-player
variables are usually at +2.

Contents: [Board](#board) · [Balls and specials](#balls-and-specials) ·
[Shooting, popping and falling](#shooting-popping-and-falling) · [Aiming and shooting](#aiming-and-shooting) ·
[Player state machine](#player-state-machine) ·
[RNG](#rng) · [Ball color](#ball-color-from-the-rng) ·
[Balls from below](#balls-dropped-from-below) ·
[Levels and passwords](#levels-and-passwords) · [Stage end](#stage-end) ·
[Survival mode](#survival-mode) · [Computer player](#computer-player) ·
[Demos and tutorial](#demos-and-tutorial) · [RAM](#ram) ·
[Interrupts, tasks and frames](#interrupts-tasks-and-frames) ·
[ACE](#ace) · [Tools](#tools)

Graphics, sprites, playfield tiles, text and fonts, endings and credits, the
title screen and sound are in [`presentation.md`](presentation.md).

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
  it right). `$08be` follows the aim angle but is never 64.
- **Water** recolors to the rarest color on the board (ties: lowest number).
- **Wild shot** (value 9 or more): removes every ball matching its first neighbor,
  or sets off that neighbor if it is special.
- Effect scripts are at `$85:e7ab`-`$85:e86a`.

## Shooting, popping and falling
- No live collision. The landing cell comes from paths in bank `$81`, chosen by angle
  and parity: the first occupied cell on the list decides where the ball stops.
- Popping: a group of 3 or more of the same value.
- Falling: copy the board to `$7f:d400`, flood from the ceiling row clearing every
  occupied cell reached, then drop what is left, one ball per frame.

## Aiming and shooting
From static reading.
- `wAimAngle` (`$08ba`) is 4-124, 64 is straight up. Only two places write it: round
  setup (64) and the steering code in `game_loop.asm`.
- Steering sums the inputs (up to +-4) but moves only one step, then clamps to 4-124,
  so even a bad value would be pulled back. The computer player uses the same path.
- No nearby indexed store or block copy reaching `$08ba` was found.
- `wPlayerState` 1 means a shot was requested and can wait while launching is blocked.
  For logging real shots, watch for 2 being written, or execution of `$80:a08c`.

## Player state machine

Each board is driven by a small state machine in `src/game/player_state.asm`,
one instance per player. `PlayerStateDispatch` runs once per player per frame
(`y = wPlayer`, so 0 or 2 -- the two boards step independently):

```
        ldy     wPlayer
        lda     wPlayerState,y          ; $0852,y
        asl     a
        tax
        jsr     (.loword(PlayerStateTbl),x)
```

Each handler does one frame's slice of work and writes `wPlayerState,y` to pick
the next frame's state. A step that takes time -- the ball in flight, the board
scan, removing a group -- just leaves the state unchanged and returns, so it is
re-entered next frame until it finishes. The removal states deliberately
process **one ball per frame** (saving a board offset in `wBallsToDrop` or
`$0896` and resuming there), which is why a big clear cascades instead of
vanishing at once.

Entry: round init sets state 0. In `game_loop.asm` pressing fire while the
state is 0 bumps it to 1; a scripted/forced shot sets `wForcedShot`, which
state 0 turns into a jump to state 1.

The normal shot, with no match, runs:

```
0 Idle -> 1 Aim -> 2 Flight -> 3 Resolve -> 7 AfterShot -> 9 BoardScan
       -> 10 Attack -> (11) -> 12 NextBall -> 16 BossCheck -> 0
```

A matching shot inserts the pop/drop states between 3 and 7:

```
3 Resolve -> 4 (pop matched) -> 5 MarkFloating -> 6 DropFloating -> 7 AfterShot
```

| # | Name | Does | Goes to |
|---|---|---|---|
| 0 | Idle | resting between shots; snapshots the pending attack | 1 on fire/forced, else 0 |
| 1 | Aim | shot requested; waits out round-start / clear-wait blocks, then computes launch velocity from the aim angle | 2 launched, else back to 0 |
| 2 | Flight | moves the ball each frame, bounces off the side walls; on arrival places it and checks the landing neighbour for a special | 3 normal · 14 special · 13/14/7 wild |
| 3 | Resolve | `CountMatchGroup` from the landing cell | 4 if group >= 3, else 7 |
| 4 | (pop) | removes the matched cells one per frame, spawning falling sprites | 5 |
| 5 | MarkFloating | `FindFloating` marks the now-detached balls | 6 |
| 6 | DropFloating | drops the marked balls one per frame, awards the fall bonus | 7 |
| 7 | AfterShot | clears flags; counts down and drops the ceiling a row; in survival/2P queues a new top row | 8 or 9 |
| 8 | NewTopRow | fills the new top row, one ball per frame, right to left | 9 |
| 9 | BoardScan | the frame-paced reachable-colour mask scan (feeds the next colour roll) | 10 |
| 10 | Attack | works out how many balls to send the opponent, sets up the drop | runs into 11 |
| 11 | AttackDrop | drops attack balls from below, one per frame | 11 more · 12 · 16 boss |
| 12 | NextBall | next ball becomes current, rolls a new next ball, resets the shot position | 16, or 15 if survival emptied the board |
| 13 | RemoveChain | wild ball: removes every ball of the first neighbour's colour, one per frame | 5 |
| 14 | (special wait) | waits for the special effect to finish, then a match check from the landing cell | 5 |
| 15 | SurvivalRefill | survival empty-board refill: ~120-frame wait, then refills rows 0-3 one cell per frame | 16 |
| 16 | BossCheck | boss-stage housekeeping and attack/drop timing; clears the CPU plan state | 0, or boss handling |

Notes:

- The board scan runs on **every** shot (state 9, between resolving and
  attacking), which is what keeps `wColorMask` current for the colour roll in
  "Ball color from the RNG" -- the scan is not a side feature, it is a step of
  the normal loop.
- States 4, 6, 8, 11, 13 and 15 are the per-frame loops described above.
- `wHoldLossCheck` is set to `$FFFF` in Aim and cleared in the post-shot
  states, gating the "balls crossed the line -> game over" check so it does not
  fire mid-animation.
- The CPU planner plugs into this same machine at state 1 (it writes
  `wCpuPlanState = $FFFF` when it fires) and is cleared again at 16, so autoplay
  drives the ordinary fire path rather than a parallel one -- see
  [The planner is not a player state](#the-planner-is-not-a-player-state) under
  "Computer player".

## Codes entered while paused

*Checked in an emulator.* Pause, press the buttons one at a time, then unpause.
Code: `pause_code.asm`.

| Buttons | Effect |
|---|---|
| B, A, L, A, B, A, R, A | toggles the aim guide (the blinking dots) |
| Up, Left, Down, X, Y, B, A | survival mode only: the computer plays; enter again to stop |

**When the guide is on by default:** only in the first stage after starting or
continuing a one-player game, and only below round 51. Clearing a stage turns it
off (`wAimGuide`), and so does every later clear, so the code has to be entered
again in each stage where the guide is wanted.

The presses go into an 8-entry ring (`wPauseCodeBuf`) that is cleared on each
pause. The first code must therefore end on the 8th, 16th, ... press. The second
is 7 presses with the 8th entry still empty, so it must be the first thing
pressed after pausing.

## RNG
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
  - a mask of 0 becomes `$ff`.
- When the RNG is advanced:
  - level cells with nibble 9: `RngNext`, then roll, one cell at a time in load order;
  - first two balls of a round: `RngNext` before each roll;
  - each later next ball: no `RngNext`, it uses the seed as it is at that frame.
- New top rows (survival, two players) use `RollColorFixedMask`: `RngNext`, then the
  same formula with a fixed mask (`$ff`, `$7f` on the boss stage, or from `$80:dcd8`
  by CPU level in a two-player game against the computer).
- Balls dropped from below do not use this formula (next section).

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

## Levels and passwords
- Level data is at `$81:8200` (file offset `$8200`), 35 bytes per entry: a color mask,
  then one nibble per cell. Entry 0 is the scripted intro demo, entry 1 is Super
  Drunk, and round N (1-99) is entry N+1. The last entry ends at `$8fce`, just before
  the shot path tables. The build makes it from `assets/levels/levels.json`.
- A password is 25 bits XORed with the sixth character: checksum, total deaths
  (1-999) and round (1-100). No board data.
- The round number is the round played: 1 is round 1, 100 is the Super Drunk stage.
- Total deaths (`$09f8`) goes up when a stage is lost (*checked*) and the game stops
  it at 99. The decoder accepts up to 999.
- Characters on the password screen are words at `$052a`-`$0534`.

## Stage end
- Clear (not survival): `wBallCount` = 0, background wait (`BackgroundAnim`), then
  `wClearTimer`.
- Loss: a ball below the limit sets `$0994`.
- Background wait by style: 0 none; 1 up to ~127 frames (rounds 16-22, 93-99);
  2 up to 30 frames (rounds 51-57, gears). The gears cycle is 40 frames, but any of
  the 10 frames of step 0 is accepted, which gives the roughly 30-frame rule. Not yet
  timed in an emulator.

## Survival mode
- Third menu option; `$0a48` is nonzero.
- Starting board: `LoadLevel` sees survival set and jumps into `FillRandomRows`
  (`$80:d86f`). With one board and no demo it rolls cell `$25` (37) down to 0 --
  five rows of 8+7+8+7+8 = 38 balls -- one `RollColorFixedMask` each (mask forced
  to `$ff`, so the byteswap formula above over all 8 colors). Cell `Y` is written
  to board byte offset `(Y//15)*$20 + (Y%15)*2` (table `$80:da83`), so the RNG is
  consumed in that cell order. This is *not* the refill formula below. *Checked*
  in Snes9x: `pb_survboard.py` reproduced the board byte-for-byte for the real
  seed and for 10 forced seeds. Script: `tools/tas/pb_survboard.py`.
- `wBallCount` is the number of balls + 1 (added at round start; *checked* in play).
- A count of 1 therefore means an empty board: `SurvivalRefillCheck` starts
  `State15_SurvivalRefill`, which writes 30 random balls into rows 0-3.
- *Checked* in Snes9x (50 refills): 30 balls, one per frame, left to right and row by row
  (the unused slot of a 7-ball row takes a frame too), each `(seed & 7) + 1`. The count
  ends at 31 and no stage clear starts. One ball left on the ceiling does not refill.
- The count can't reach 0, so clearing the board does not start a stage clear.
- New top rows are random from all 8 colors.
- Shots between ceiling drops = colors in the mask (`$08b2`, 1-8) + `$0a46`; countdown in
  `$08d2`. Every shot counts, popping or not. See "Ceiling drop interval" below.
- 48 removed balls of one color (counts at `$0a4a`) give a wild shot (`$0a5e`).

### Ceiling drop interval
*Checked* in Snes9x: 200 random shots with 17 drops all matched the countdown rule; the
`$0a46` changes were checked from each of the values 4, 3, 2 and 1.

- `$0a46` starts at 4. The menu writes 5, but round init (`$85:e8cc`) overwrites it.
- State 7 takes 1 from the countdown on every shot. At 0 the ceiling drops and
  `ReloadDropCountdown` (`$80:ab10`) sets it to `$08b2 + $0a46`. The ceiling shakes
  while it is below 3.
- The reload runs before the board scan (state 9), so it uses the color count from
  before the shot that caused the drop. Colors that shot exposes or removes only
  count at a later reload.
- `$0a46` changes in two places. Neither touches the current countdown:

| event | `$0a46` |
|---|---|
| every 256 removed balls (`CountForWildBall`, count at `$0a5a`) | 4 → 3 → 2 → 1 → 2 → 1 ... |
| empty board (`SurvivalRefillCheck`) | 4, 3, 2 or 1 → 2 |

- The first only resets a result of 0 to 2, so it does reach 1 and then alternates.
  The shortest interval is 2 shots: one color, with `$0a46` at 1.
- The refill does not rescan the board or reset the count at `$0a5a`.
- Balls a wild ball removes directly (state 13) do not add to `$0a5a` or to the
  per-color counts. Balls that fall as a result do.

## Computer player
Code in `src/system/cpu_player.asm`.
- Tries angles 4-123, one per frame, then scores each reachable cell by the size of
  the color group there. No falling balls, next ball or attack size.
- In "danger" (a ball in row 6) it prefers the best score over the first popping
  shot, and uses a shorter delay.
- Difficulty: `$0b3a` (0-2) and the opponent level pick thinking delays and the chance
  of an aim error of -3 or +1.
- Calls the RNG up to 4 times per shot.
- A two-ball lookahead (planner states 6 and 7) appears unused.

### Two passes: enumerate angles, then score cells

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
(`$7ffe00`), and keeps the best. Then it returns, resuming at the next cell next
frame. So scoring takes **one frame per distinct reachable cell** -- not per angle,
and not per board cell.

So one plan is roughly `CpuPlanStart` (1 frame, merged with the first angle) +
~120 enumeration frames + `CpuScoreReset` (1) + *N* scoring frames (*N* = distinct
reachable cells) + `CpuPlanChoose` (1), then the driver aims and fires.

*Checked* in Snes9x (CPU driving an injected board): enumeration ran one angle per
frame up to counter 119 with `wCpuCellsFound` climbing then plateauing at the
distinct-cell count, and scoring then ran one reachable cell per frame (e.g. 10
reachable cells took 10 scoring frames).

**The buffers** sit at the top of WRAM:

| Buffer | Address | Size | Holds |
|---|---|---|---|
| `wCpuAngleByCell` | `$7FFC00` | 256 B | one angle per cell offset; the dedup + scoring table. Both players use the same one |
| `wCpuScoreByCell` | `$7FFE00` | 256 B | the group size scored at each cell |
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

### The planner is not a player state

Choosing the shot is **not** a step in the [player state machine](#player-state-machine).
It is a separate pair of machines in `cpu_player.asm`, each with its own state
variable, driven by `CpuUpdate` once per frame:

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
the shared private stack -- see "The Dance glitch" under
[Interrupts, tasks and frames](#interrupts-tasks-and-frames).

## Demos and tutorial
Code in `src/system/tutorial.asm`, `src/system/demo_input.asm` and
`src/demo/demo_script.asm`. The loop, the messages and the lists were *checked* in Snes9x.

**Attract loop** (`AttractLoop`): title, tutorial, one demo, records, and again. The demo is
the next of the four each time (`wAttractStep`). Start goes back to the title.

| `wDemoMode` | Demo | Ends |
|---|---|---|
| 1 | tutorial, level entry 0 | when the player loses |
| 2 | two players, fixed boards | after 1200 frames |
| 3 | round 19 | after 900 frames |
| 4 | round 17 | after 900 frames |
| 5 | round 12 | after 900 frames |

A demo is the normal game with these parts replaced:

- **Joypad** (`DemoInputOverride`): a stream of (frames, buttons held). The last buttons
  stay held at the end. Buttons always use the default assignment, not the player's.
- **Held balls** (`DemoBallOverride`): a list of colors. The game still rolls, so the RNG
  advances as usual.
- **Two-player boards** (`InitDemoBoards`, `NextDemoCell`): 9 rows, one nibble per cell.
- **Balls from below** (`ScriptedOverride`): 19 pairs of lane and color. Player 2 takes
  all 19 and player 1 the first 7.
- The round signs, their voices and the computer player are off. A shot is allowed before
  the round starts. The aim guide is on in the tutorial only. The tutorial has no HUD and
  its ceiling never drops.

The lists are exactly as long as their demo needs, and only the tutorial's ball list has an
end marker. A longer demo reads what follows. The two-player demo already does: player 2's
last "next" ball is the first word of round 19's list.

In the two-player demo `wBallCount` starts at 69 for both players, because empty cells are
counted too. The boards have 37 and 25 balls.

**Tutorial.** Its screen layout and the how-to-play message text are in
[`presentation.md`](presentation.md#endings-credits-and-tutorial-text).

**Unused input recorder.** `wDemoRecord` (`$0a86`) is read by the demo code, but no code
that sets it was found; it is 0 in normal play. It works in
`wDemoMode` 2-5, and with any other value except 0 and 1:

| Value | Effect |
|---|---|
| 0 | play the stream in the ROM |
| 1 | play the recording at `$0c00` (P1) and `$0d00` (P2) |
| 2 | clear the buffers, let the joypads play, and record them there |

The recording has the format of the ROM's streams, and those are `$100` bytes each, padded
with `$ffff` like a cleared buffer. So the demos were probably recorded with it.
*Checked* in Snes9x on round 19: with 2 set in memory as the demo starts, input was
recorded, and with 1 the recording gave the same aim, balls and board on all 904 frames.
The end of a buffer is not checked: player 1's 65th entry goes into player 2's buffer.
[ACE](#ace) turns it on with the Dance glitch.

## Presentation and assets

Graphics, palettes, sprites, playfield tiles, text and fonts, endings and
credits, the title screen and sound are in [`presentation.md`](presentation.md).

## RAM
The full list of named variables is in `include/ram.inc`. Code that still uses a
plain address has a purpose that is not known yet.

| Address | Use |
|---|---|
| `$0332` | RNG seed |
| `$0822` | current player × 2 |
| `$0852` | player state |
| `$0856` | row parity |
| `$0862`, `$086e` | current and next ball |
| `$087a` | landing cell |
| `$0892` | balls left to drop |
| `$08a2` | ball count (+1 in survival) |
| `$08ae` | color mask |
| `$08ba` | aim angle |
| `$097a` | balls per color (for water) |
| `$0aaa` | boss flag, also excludes black |
| `$0aac`, `$0aae`, `$0ab0` | boss health, shot count, hit count |

NMI and IRQ jump through `$00a8` and `$00ac`; the handlers' entry points are not
confirmed.

## Interrupts, tasks and frames

- **No interrupts are enabled.** `NMITIMEN` is only ever written with 1 (joypad
  auto-read) or 0, so NMI and IRQ never fire. Their vectors point to `$00A8` and
  `$00AC` in RAM, which hold `RTI`. *Checked:* replacing those with `STP`
  changes nothing.
- The game waits for vblank by polling (`FrameEnd`), transfers to video memory,
  reads the pads, then runs its tasks. A frame that runs long just costs one
  more frame; nothing is transferred halfway. The RNG advances once per pass, so
  lag frames do not advance it.
- **One task** (the game) is ever started (`StartTask`, `WaitFrame`).
- `BRK` and `ABORT` jump to an endless loop; `COP` returns.
- Code in RAM: the two vectors, and an `MVN`+`RTL` stub built at `$7FE800`
  before each use. The game never sets `wVBlankHook`, but [ACE](#ace) does.
- `CountMatchGroup`, `FindFloating` and the color mask scan move the stack
  pointer to a private stack per player (`MatchStackBase`, `$80:D66A`): `$1BFF`
  for P1, `$13FF` for P2. "P1" here just means `wPlayer` = 0, which is not
  always the human in seat 1: `ModeDispatch` (`main.asm`) sends 1-player and
  survival games started by confirming the mode menu with controller 2 down
  the `wPlayer` = 2 path for the whole game, private stack included -- the
  usual way to play as Bob instead of Bub without a second human playing.
- `FindFloating` has a second call site besides the normal post-shot one in
  `State05_MarkFloating`: `BossClearStep` (`$8C:F9A5`, boss_clear.asm), reached
  from `State16_BossCheck` once a boss dies, calls it once after its
  cell-by-cell clear cinematic finishes.
- Deepest stack use seen in play, survival, versus and boss states: task 40
  bytes of 128, private stacks about 310 bytes.

### Three flood fills share one private stack

The board has three separate flood fills, each with its own copy of the
recursion -- they are not one shared routine with parameters:

| | Color mask scan | `CountMatchGroup` | `FindFloating` |
|---|---|---|---|
| recursive body | `MaskScanVisit` (`color_mask.asm`) | `MatchVisit` (`match.asm`) | `FloodAttached` (`floating.asm`) |
| starts from | row 11, below the board | the cell in `$B0` | 8 positions along the ceiling row |
| spreads through | empty cells | cells of the same value as `$B2` | any occupied cell |
| produces | color bitmask in `$B4` | group size in `$B4` (3+ pops) | see below |
| `wBoardVisited` first | cleared | cleared (`ClearVisited`) | filled with a copy of the board |
| can pause? | **yes** | no | no |

All three are the same hex-grid DFS: six neighbours per cell (left `pos-2`,
right `pos+2`, then the four diagonals at `pos±1` with `row±1`), each visited
by a real `jsr` to the body, so the recursion lives on the 65816 stack.

The mask scan only *recurses through* empty cells. When `MaskScanVisit` reaches
an occupied cell it ORs that ball's colour into `$B4` and returns without
pushing any neighbours -- a ball is a leaf: visited and harvested, never
expanded. A wall/border cell (negative `wBoard`) is a leaf too, with no colour
recorded. Only empty cells reach `@visitNeighbors` and push the six neighbour
frames, plus the two quirk nodes (raw `pos` = `$FFFF`/-1 or 15, which the
check sees as `pos+1` = 0 or 16) that expand without marking -- see
"Scan coordinates and edges" below. So the scan walks the open-space region and records the colour of
each ball on its boundary without passing *through* it; a ball fully enclosed
behind others of a different colour is never reached, which is why it never
shows up in the mask.

`FindFloating` uses `wBoardVisited` the other way round -- not as visited flags
but as a work copy of the board that is also the output. `FindFloating` copies
the whole board over `wBoardVisited` first, so every ball starts nonzero
("assumed floating") and every empty cell 0. Then `FloodAttached` floods from
the ceiling through occupied cells and, at each ball it reaches, writes 0 back:

```
        lda     .loword(wBoard),x
        beq     @done                   ; empty: can't flood through it, stop
        lda     .loword(wBoardVisited),x
        beq     @done                   ; already 0: stop (visited, or was empty)
        lda     #$0000
        sta     .loword(wBoardVisited),x ; reached from the ceiling -> clear it
```

Writing 0 does two jobs at once: it is the "already visited, don't recurse
again" guard (the second `beq` above), and it permanently records "this ball is
attached, i.e. *not* floating". When the flood finishes, the cells **still
nonzero** in `wBoardVisited` are exactly the balls it never reached --
disconnected from the ceiling, i.e. floating -- and the caller reads them
straight back (`player_state.asm`: `lda f:wBoardVisited,x ; still marked =
floating`). Seeding with the board is what makes the result self-contained:
the leftovers *are* the floating set, with no cross-referencing. Note the
polarity is opposite to the mask scan, where `wBoardVisited` starts cleared and
nonzero means "visited"; here nonzero means "not yet proven attached", and the
routine is a process of elimination. (The empty-cell `wBoard` check is partly
redundant with the `wBoardVisited` one at flood start, since an empty cell is 0
in both, but the two checks keep "stop at empty" and "stop if already cleared"
as separate meanings.)

All three switch the stack pointer onto the player's private page before they
start and restore the caller's on the way out:

```
        tsc
        sta     $b8                     ; save the caller's SP
        lda     f:MatchStackBase,x      ; $1BFF for P1, $13FF for P2
        tcs                             ; run on the private page
        ...
        lda     $b8
        tcs                             ; restore the caller's SP
```

Each recursive frame is **6 bytes**, lowest address (most recently pushed) to
highest: return address (`$01,s`), row (`$03,s`), pos (`$05,s`). A neighbour is
entered by pushing its pos then its row then `jsr`; the first call (from
`MaskScanStart`, `CountMatchGroup` or the ceiling loop) pushes pos then row the
same way. So a dump of the private page is a repeating `[retaddr][row][pos]`
pattern, one triple per pending level, innermost next to the live SP.

Frames are popped as each branch returns, so depth rises and falls during a
run; it does not only grow. Sharing the page is safe precisely because
`CountMatchGroup` and `FindFloating` finish in one call and leave nothing
behind. The mask scan is the exception: `MaskScanVisit` yields after 96 visits
(`$D8` budget) with its pending frames still on the page, to resume next frame
(see below). That is the only one of the three whose frames outlive the call,
and the only reason the page is ever occupied when another of the three starts.

Watching the depth on an emulator: the mask scan's saved SP lives at `$BA`
(direct page) while a resume is in flight, and the player state machine keeps
the per-player copy that survives between frames at `$089E` (P1) / `$08A0`
(P2) -- `State09_BoardScan` reloads `$BA` from it before each `MaskScanResume`
and stores it back after each yield. Depth in bytes is `MatchStackBase` minus
that SP (`$1BFF - SP` for P1, `$13FF - SP` for P2); the pending frames occupy
`SP+1` up to the base.

### Scan coordinates and edges

Each frame carries `(row, pos)`. `MaskScanVisit` turns them into a board word
offset with

```
        lda     $03,s           ; row
        asl a  asl a  asl a  asl a   ; row * 16
        ora     $05,s           ; | pos
        ora     $b0             ; | player page ($0000 P1, $0100 P2)
        and     #$01fe          ; keep bits 1-8, drop bit 0 (parity)
```

so the word is `((row << 4) | pos | page) & $1FE`. The page is 16 bytes (8
words) per row; `$b0` is the per-player board stride. Dropping bit 0 is the
hex-grid trick: `pos` and `pos±1` fold onto the same word, so `pos` is not a
plain column -- it steps by **2** between same-row neighbours and by **1** on
the diagonals, and even/odd `pos` are the two staggered hex rows.

`pos` is bounds-checked on `pos+1` (hence the "incremented pos" in the notes):

| `pos` | `pos+1` | outcome |
|---|---|---|
| ≤ −2 | negative | **stop** (`MaskScanStop`, bare `rts`) |
| −1 (`$FFFF`) | 0 | **quirk**: expand without marking |
| 0 … 14 | 1 … 15 | normal: mark, read `wBoard`, maybe recurse |
| 15 | 16 | **quirk**: expand without marking |
| ≥ 16 | > 16 | **stop** |

`row` is checked directly: `bmi` stops `row` < 0, `cmp #$000e`/`bcs` stops
`row` ≥ 14, so rows 0-13 proceed.

So the edges are not clamped per-direction; they fall out of these two tests
applied to every cell. There is a **hard wall** at `row ∉ [0,13]` and
`pos ∉ [−1,15]`, and a **permeable one-column seam** at `pos` −1 and 15 -- the
phantom edge columns the stagger creates (the 8th cell on a 7-wide odd row, and
the mirror below column 0), where no real ball sits. A seam cell jumps straight
to `@visitNeighbors`, skipping the `wBoardVisited` mark, the `wBoard` read and
any colour harvest: the flood passes through it to stay connected along the
edge. It carries no visited mark, but that alone does not make it grow without
bound: a seam cell is reachable from only three in-range cells -- its same-row
neighbour and the two diagonals (`(−1,r)` from `(1,r)`, `(0,r−1)`, `(0,r+1)`;
`(15,r)` from `(13,r)`, `(14,r−1)`, `(14,r+1)`) -- and those are ordinary cells
that do get marked. So on a static board a seam cell is entered at most three
times and then its parents stop feeding it; the seam adds a bounded handful of
frames, not unbounded depth. The sustained cross-frame growth under "Why the
scan keeps descending" comes from reflooding clearing the real cells' marks,
not from the seam.

`@visitNeighbors` pushes the six hex neighbours, each as `(pos', row')` then a
`jsr`, and each child re-runs the whole gauntlet above. This table is in visit
order -- the code recurses into them top to bottom:

| neighbour | `(pos, row)` |
|---|---|
| left | `(pos−2, row)` |
| right | `(pos+2, row)` |
| up-left | `(pos−1, row−1)` |
| up-right | `(pos+1, row−1)` |
| down-left | `(pos−1, row+1)` |
| down-right | `(pos+1, row+1)` |

`MatchVisit` and `FloodAttached` use the identical offsets in the identical
order and the identical index math; they differ only in the
`wBoard`/`wBoardVisited` test in the middle (see the table above).

All six offsets preserve `(pos + row) mod 2`: the `±2` horizontal moves keep it,
and each diagonal changes `pos` and `row` by 1 apiece, so their sum's parity is
unchanged. The flood therefore never leaves the lattice it starts on -- cells of
one `(pos+row)` parity never reach the other. That is why the seed is
parity-dependent. `MaskScanStart` fixes the seed row at 11 but derives its pos
from the board parity:

```
        lda     #$000b          ; row = 11
        lda     wRowParity,x
        eor     $be
        and     #$0001
        sta     $bc             ; pos = (wRowParity ^ 11) & 1
```

That lands the seed in the `(pos+row) ≡ wRowParity` class -- the lattice the real
cells occupy (their pos parity is the same `(wRowParity ^ row) & 1`). `wRowParity`
flips every time the ceiling drops a row and the stagger shifts, and the seed
flips with it, so the scan always walks the real-cell lattice rather than the
phantom half-cell positions between them.

The 96-visit budget (`$D8`) is charged at the very top of `MaskScanVisit`,
before any of the bounds tests, so **every call costs one unit the moment it is
entered** -- an out-of-bounds cell, a quirk cell, an already-visited cell, an
empty cell and an occupied cell all consume a unit alike; the counter measures
call attempts, not cells usefully reached. The only call that does not spend a
unit is the one that finds the budget already full, which yields instead.

Counting exactly: `$D8` resets to 0, and a call runs its body only while the
incremented value stays below 96, so the calls that set `$D8` to 1..95 execute
and the 96th call yields -- **95 visits per frame**, on every frame but the last
(which finishes early). This bounds *calls*, not stack growth. The stack rises on
a descent and falls on every `rts`, so the depth parked at a yield is just the
DFS depth of that 96th cell; what the parked stack gains from one frame to the
next is `depth(this yield) − depth(last yield)`, set by how those 95 visits split
between descending and backtracking -- board- and reflood-dependent, not `95/6`.
In the Dance glitch it runs well above a sixth of the budget: `($1BFF − $0A6B)/33
≈ 136` bytes, about **22-23 cells per frame**, not 16.

### The Dance glitch (survival mode)

Earlier notes called this the *stack overlap*; it is renamed because, as
**What actually couples them** below explains, the shared `wBoardVisited` array
-- not the shared stack -- is what drives it. The name reflects the trigger
instead: a set sequence of survival-autoplay toggles, the "dance" in the repro
below.

The color mask scan (state 9) stops after 96 steps and continues next frame,
keeping its stack in the current player's private page (`$1BFF` for `wPlayer`
0, `$13FF` for `wPlayer` 2 -- see "Interrupts, tasks and frames" above; a solo
game started with controller 2, such as playing as Bob, uses `$13FF` for all
of this, not `$1BFF`). The computer player's `CountMatchGroup` uses the same
page and clears the same visited marks. If both run in the same frames, the
scan is made to revisit cells and goes **deeper every frame** (about 100-200
bytes).

**What actually couples them.** The two share two things -- the private stack
page and the `wBoardVisited` slice -- but only the second drives the descent.
`CountMatchGroup` resets `S` to the page top, runs to completion and restores
the caller's `S`, so its own stack use is self-cleaning and leaves nothing
parked: a single-frame flood on the shared page is harmless by itself. The
damage is that it calls `ClearVisited`, wiping the visited marks the suspended
scan depends on. `CpuUpdate` (hence the planner's `CountMatchGroup`) runs near
the top of the frame, *before* `PlayerStateDispatch`, so each frame the marks
are cleared first and then `State09_BoardScan` resumes, finds every cell
unvisited again, refloods the region, and -- because `MaskScanResume` restores
its parked SP without reloading `MatchStackBase` -- parks deeper than it was.
So the coupling that matters is the shared visited array plus the scan's
non-resetting resume, not the shared stack. The planner clears only while in
its scoring phase (`CpuScoreCells`, one reachable cell per frame): `CpuScoreCell`
drops the ball into each candidate, calls `CountMatchGroup` whatever the result,
and removes it, so the clear is unconditional per candidate, not gated on a pop.
Enumeration (`CpuEnumerateAngles`) never touches `wBoardVisited`, which is why
step 2 below must freeze the planner specifically during the scoring of cells.

Static analysis finds no symbol or address literal anywhere in `$0E00`-`$13FF`
or `$1400`-`$1BFF` (the span below either private stack's base, down to
`wDemoRecordBuf` at `$0C00`): as far as this disassembly's coverage shows,
both stacks grow into unclaimed WRAM.

Normally they never overlap: the planner stops when a ball is fired. The survival
autoplay code breaks this, because turning it off freezes the planner and turning
it on resumes it wherever it was. (The planner also keeps running while paused.)

1. Survival mode: pause, enter the autoplay code, unpause.
2. While it is still working out a shot, turn it off with the same code. It must
   be frozen just before or during the scoring of cells.
3. Fire by hand. While the player state (`$7E0852`) is 9, pause.
4. Enter the code again and unpause.

The overlap lasts one frame per cell left to score. Stack depth is visible in
`$7E089E` while the state is 9.

*Checked in the emulator:*

- Real button presses, board as found: overlaps and the game carries on.
- Real button presses, jagged board written into memory: 19 cells, stack down
  to `$11A3`. No visible damage (that area is P2's unused stack).
- Planner forced to score 128 cells by editing memory: the stack reaches `$0A6B`
  after about 33 frames. `wCpuPlanState` becomes `$D745` and `wDemoMode`
  `$FFFF`, and the player stays stuck in state 9 while the game loop runs.

#### Two boards

The planner and the scan do not see the same board:

- the planner's list of cells comes from the board **before** the shot (or from several
  boards, if it was frozen in the middle of its 120 test shots);
- the scan runs on the board **after** the shot, with the new ball in place.

So the result depends on a board *and* the cell the ball is fired at. The board also
changes during the glitch: after rating a cell, `CpuScoreCell` writes 0 to it, which erases
any ball that was already there. The fired ball's own cell is usually on the list.

`pb_dance.py` simulates this. *Checked* in Snes9x: 1106 random boards written into memory,
for both players, with the same stack pointer and board on all 16532 frames. The stack
contents were also the same at the end, except for a few words below `$0B00` that the game
itself changes, such as `$0AEC`. It also gives the demo variables left by two runs made with
button presses only, one per player.

#### Building the list from several boards

One board can have enough cells by itself (`pb_recorder.py` finds such boards), but it takes
many shots to build one. The list can also be collected from several boards along the way,
because the planner keeps its place when autoplay is turned off:

- it tests one angle per frame, 120 in all, from the middle outwards (64, 63, 65, 62, ...),
  each on the board as it is on that frame;
- the list is only cleared when the planner starts over. That happens when a shot ends
  (`State16_BossCheck`) with autoplay on. Firing with autoplay on also loses it, because
  `State01_Aim` then stops the planner;
- a cell stays listed even if a ball lands on it later.

So autoplay has to be off when a ball is fired and when its shot ends, and can be on in
between:

1. Fire by hand with autoplay off.
2. With the ball in the air, turn autoplay on. The planner tests angles on the board without
   the ball, and then with it once it has landed.
3. Turn autoplay off before the shot ends (player state 16). Entering the code takes 9 frames
   at one button per frame, and the planner goes on testing during them.
4. Aim and fire the next ball, and repeat. Each new ball gives the next angles new cells to
   find. Aiming by hand does not work while autoplay is on.
5. On the last shot, leave autoplay on. When the player state is 9, pause: the scan stops but
   the planner does not. Once all 120 angles are tested and `wCpuPlanState` (`$0AC0`) is 6, it
   is about to rate cells. Unpause, and the glitch starts.

If the last angles are tested just as the scan starts, the pause only has to last a couple of
frames. The [ACE](#ace) run does this with four shots, which cover 38, 34, 30 and 18 angles.
It collects 17 cells. The board before its last shot has only 12 by itself.

#### How deep it goes, and what it reaches

A **spot** is a *hittable cell*: a distinct cell some angle can land the ball on
-- one entry of the planner's reachable-cell list (see "Two passes" above). The
descent runs one frame per spot, so its length is set by the **number of hittable
cells per shot, which is a property of the board's shape, not its fullness**. Both
extremes are poor: a full board hides everything behind one front row, and an
empty board reaches only the ceiling row. *Checked* in Snes9x / the simulator: the
survival starting board (five full rows) has just **7** spots and drives the stack
pointer only to `$1653`, and an empty board has ~8; a sparse board with scattered
overhangs catches shots at many depths, and a search
reached **31** spots on a connected board (parity 1), whose Dance descent lands
the stack pointer at `$0B6D` -- only ~173 bytes (~29 frames) short of `$0AC0`.
So fuller is worse, and a good Dance board is sparse and craggy, not big. Note
the spot count sets how *many* frames descend, but the depth *per* frame (~23
stack entries, ~140 bytes) is board-dependent too, so two boards with the same
spot count can end at different depths.

So the number of spots is not what to search for. What matters is where the last frame ends
and what it leaves there.

One spot scored is one frame of overlap. **20-30 spots are enough** for player 1's stack to
pass `$0AD6`, and about 10-20 for player 2's. Connected boards with 29-31 spots exist, and [several
boards](#building-the-list-from-several-boards) could give up to 97.

Once the stack has reached `$0AEB`, the next frame can go wrong: the button masks
(`$0AE0`-`$0AEA`) and the planner's variables are there and below. *Checked* in Snes9x: in
runs with extra cells on the list, every frame that started with the stack above that was
normal, and many that started below it were not (in the two looked at, the game froze). So
the last frame has to go all the way to the variables it is aimed at.

**Turning on the input recorder with one board.** `pb_recorder.py` searches for a board and a
shot that leave `wDemoRecord` = 2, `wDemoMode` >= 2 and `wDemoInputPtr` >= 0. The stack must
also stop above `$09FF`: if it reaches `wMessageActive` (`$09FE`), the game cannot be paused
on that frame, and it leaves the "demo" before anything is recorded. Player 2 boards are
found in seconds, one of them with only 4 balls. Player 1 boards take longer, mostly because
`wDemoRecord` is a row there, so the scan has to pass through row 2 at the right depth.
*Checked* in Snes9x: 40 boards for player 2 and 7 for player 1 were written into memory, and
the rest was done with button presses. All of them started the recorder, at the address the
script gave.

The descent stops around `$0990`: once the stack passes `wCpuPlanState` (`$0AC0`)
it always holds a return address (`$D7xx`, negative) there, so the planner stops
being called.

Stack frames are 6 bytes, so each variable always gets the same kind of value:
column (-3..18), row (-2..15) or return address. The kinds given in this section are for
player 1. The two stacks start `$800` bytes apart, which is not a multiple of 6, so on player 2's stack each
variable gets a different kind.

Indirect jumps in the game, and whether the overlap can steer them:

| Jump | Index | Result |
|---|---|---|
| `CpuDriveStateTbl` (cannon driver) | `wCpuDriveState` `$0AD6`, column | **no range check** |
| `CpuPlanStateTbl` (planner) | `wCpuPlanState` `$0AC0`, return address | negative, skipped |
| `PlayerStateTbl` | `wPlayerState` `$0852` | out of reach |
| `wVBlankHook` | `$038C` | out of the stack's reach, but the input recorder gets there: see [ACE](#ace) |
| `BallPhaseTbl` | masked | safe |

`jsr (CpuDriveStateTbl,x)` with `$0AD6` =

- **9: jumps to `$85:0000`, RAM.** Direct page, all zeros: `BRK`, freeze.
- **12: jumps to `$85:0ADC`, RAM.** Every path ends in `BRK`.
- **17: jumps to `$85:0AD6`, RAM.** Almost every path ends in `BRK`. The exception:
  `$0AD8` = `$D76C` executes `JMP ($nnD7)`, where `nn` is the low byte of
  `$0ADA` (a row). `$02D7` held `$019C` (the sprite table) and `$0CD7` held
  `$01D7` (same area) in one test.
- 6-8, 10, 11, 13-16, 18, -3..-1: ROM or unmapped addresses. Not examined.

The driver runs only if `$0AEC`, `wStartCountdown` and `wClearWait` are 0.

*Checked in the emulator* (boards and the planner's spot list written into memory):

- Random boards arm 9 or 12 about once in 150-300.
- With a marker program written at `$0000`, value 9 ran it: **the console executes
  code from RAM.** Without the marker it freezes.
- 17 with the driver enabled: 2 times in 19107 boards, both with `$0AD8` = `$D75F`.
  `$D76C` has not been seen.

This jump was not needed for [ACE](#ace), which uses the input recorder instead. No board was
found that makes it run bytes the player chooses.

### Terminology: "the scan" and "the planner" are not CPU-vs-player

"The scan" (`color_mask.asm`'s `MaskScanStart`/`MaskScanResume`, player state 9,
and the synchronous `ColorMaskScanSync` run once per player at round start) is
generic per-player machinery. Every player goes through it, human-controlled or
not -- it has no CPU-specific code path and no special knowledge of the planner.

"The planner" (`cpu_player.asm`: `CpuUpdate`, the `CpuPlanStateTbl` states, `CpuSimulateShot`,
`CpuScoreCell`) runs for whichever player slot has `wCpuLevel` nonzero for that
slot. In versus mode that is a real second, computer-controlled opponent. In
survival mode it is usually the *same* slot as the human: the autoplay toggle
in `game_loop.asm` sets `wCpuLevel,x` with `x = wPlayer`, the human's own
index, not a different player's. "The CPU player" in the survival repro below
is this same mechanism reusing the versus-mode opponent code on the human's
own board, not a separate entity.

So the Dance glitch is not "the CPU's scan colliding with the player's scan" --
there is only one scan per player, never a CPU-only one -- and in survival mode
specifically it is usually one player's own scan colliding with that same
player's own autoplay-driven planner, both reading and writing the one private
stack page and `wBoardVisited` slice that belongs to that player.

### Why the scan keeps descending

Two ingredients, pinned down by disassembling the routines a simulator of the
overlap models (`tools/pb_overlap.py`):

- `FindFloating` copies the whole board over `wBoardVisited` (`$7F:D400`) and
  then clears the cells attached to the ceiling. Afterwards every empty cell
  reads 0, which to `MaskScanVisit` means "unvisited": a suspended scan
  (state 9, flag `$0892` set) refloods the emptied region on the next frame
  and parks its stack deeper. But `FindFloating` itself only runs once per
  shot that pops something (`State05_MarkFloating`, reached only when
  `CountMatchGroup` finds 3+ matched cells in `State03_Resolve`) -- a miss
  calls it zero times, a pop calls it exactly once, however many balls popped
  (`State04_S04` pops one ball per frame but only reaches `State05` once, at
  the end; see also its other call site above) -- so by itself this is a
  one-time reflood, not a per-frame one: good for roughly one extra pass over
  the board on top of the scan's own, not the sustained descent below.
  The actual per-frame reflood is `CountMatchGroup`'s own `ClearVisited` call,
  driven once per frame by the planner's `CpuScoreCell` for as long as it has
  cells left to score: that is what paces the descent at about 100-200 bytes
  per frame, for as many frames as the planner spends scoring (see "How deep
  it goes" below for a real run, and `tools/pb_overlap.py`'s `ff_reset`
  option, which is a knob for trying different reflood rates in the
  simulator, not a measured call frequency, for this one as well).
  A static board cannot do this: the scan's live depth is bounded by the
  visited page (14 rows x 16 pos = 224 cells, at most ~2.7 KB even counting
  the quirks below), short of the ~4.4 KB needed to reach `$0AC0`.
- `MaskScanVisit` expands WITHOUT marking when raw pos is `$FFFF` (-1) or 15
  (the `beq @visitNeighbors` fires on the incremented pos, `pos+1` = 0 or 16;
  see "Scan coordinates and edges"). These seam cells carry no visited mark,
  but that alone does not grow the stack without bound: each is reachable from
  only three in-range, markable cells (its same-row neighbour and the two
  diagonals), so each is entered at most three times and then starves. They
  add a bounded handful of frames -- enough to amplify a reflood, never to
  create unbounded growth on their own. The sustained descent is the reflood
  below.

`MaskScanResume` re-enters at the step-counter reset (`stz $D8`), so every
resumed frame gets a fresh 96-visit budget while the stack stays parked.

With the board-copy convention the sim reproduces the documented end state:
the scan's live band sweeps `$0AC0` carrying a negative `$D7xx`-class return
word, `CpuUpdate`'s BMI freezes the planner, and the total descent is
`$1BFF - $0ABF = 4412` bytes (the measured `$0A6B` after ~33 frames is
~4500, about 135 bytes per frame either way).

The same descent crosses `$0A6E-$0A96`, where the input recorder's variables are. That is
what [ACE](#ace) uses.

## ACE
**Arbitrary code execution is possible, using only button presses.** izumi's TAS does it, and
serves as the proof of concept: [Puzzle Bobble in 00:16.306](https://toolassisted.run/runs/M100320/).
It goes from power-on to the credits with four shots. *Checked* in Snes9x and Mesen.

In short:

1. In survival mode, [the Dance glitch](#the-dance-glitch-survival-mode) grows the color mask
   scan's stack down into the demo variables. The game is started with controller 2, because
   player 2's stack is closer to them.
2. That turns on the [unused input recorder](#demos-and-tutorial), with a pointer near the
   start of RAM. Pausing on that exact frame keeps the game from ending the "demo".
3. The recorder has no end check, so each change of buttons writes 4 more bytes, up to
   `wVBlankHook` (`$038c`). The game jumps through that pointer once per frame when it is
   not 0.
4. It now points to the recorded buttons, which are a small program. The program marks the
   round as cleared with the stage number past 100, and the game plays its own ending.

The run's page has the details: the stack layout, how the board was found, and the payload.

## Tools
In `tools/tas`.

| Script | Use |
|---|---|
| `pb_paths.py` | export path tables from your ROM |
| `pb_solver.py` | landing cell for every angle on a board |
| `pb_match.py` | the planner's CountMatchGroup visited marks for a shot at a given angle |
| `pb_scan.py` | one frame of the colour mask scan: recursion stack and visited array in, same out (checked in Snes9x) |
| `pb_dance.py` | the Dance glitch for a board and the cell a ball is fired at: the planner rates the cells of the board before the shot, the scan runs on the board after it. Either player's stack; shows the stack going down and what is left in the demo variables (checked in Snes9x) |
| `pb_survboard.py` | survival starting board (five random rows) from a seed (checked in Snes9x, byte-exact) |
| `pb_recorder.py` | find a board where one shot with the Dance glitch turns on the input recorder, or try every shot on a board (checked in Snes9x) |
| `pb_levels.py` | export level data from your ROM |
| `pb_round.py` | level layout and first balls from a seed (not compared with the game) |
| `pb_rng.py` | seed prediction across frames and pauses (not compared with the game) |
| `pb_drop.py` | balls dropped from below (Super Drunk checked in Snes9x, two players not) |
| `pb_password.py` | decode and encode passwords, in kana or romaji (checked in Snes9x) |
