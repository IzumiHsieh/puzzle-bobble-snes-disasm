# Engine

How the code runs: player states, memory, frames and interrupts.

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
| 1 | Aim | shot requested; drops the request during the round start and the clear wait, otherwise computes launch velocity from the aim angle | 2 launched, else back to 0 |
| 2 | Flight | moves the ball each frame, bounces off the side walls; on arrival places it and checks the landing neighbour for a special | 3 normal · 14 special · 13/7 wild |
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
  [Ball color from the RNG](../gameplay/rng.md#ball-color-from-the-rng) -- the scan is not a side feature, it is a step of
  the normal loop.
- States 4, 6, 8, 11, 13 and 15 are the per-frame loops described above.
- `wHoldLossCheck` is set to `$FFFF` in Aim and cleared in the post-shot
  states, gating the "balls crossed the line -> game over" check so it does not
  fire mid-animation (not checked).
- The CPU planner plugs into this same machine at state 1 (it writes
  `wCpuPlanState = $FFFF` when it fires) and is cleared again at 16, so autoplay
  drives the ordinary fire path rather than a parallel one -- see
  [The planner is not a player
  state](../gameplay/computer-player.md#the-planner-is-not-a-player-state) under "Computer player".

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

NMI and IRQ jump through `$00a8` and `$00ac`, but neither is ever enabled: see
[Interrupts, tasks and frames](#interrupts-tasks-and-frames).

## Settings and records after a reset

The settings and records (`$0b20`-`$0b57`) stay in RAM when reset is pressed, if the signature at
`$0b5a` is intact. `InitSavedData` (`$8f:af97`) then checks every value, and sets all of them back
to the defaults if one is not possible.

Bug: `CheckBcd` (`$8f:ae6b`) rejects the digit 9 as well. One 9 in a best score, in a number of
wins or losses, or in the bubbles of the survival record is enough to lose all records and settings.
18 wins against the computer survive a reset, 19 do not.

The options have a fourth value, the sound mode (`wSoundMode`), which goes to the sound driver as
command `$fd` or `$fc`. The options screen neither shows it nor lets the player change it. Its
effect was not checked.

## Interrupts, tasks and frames

- **No interrupts are enabled.** `NMITIMEN` is only ever written with 1 (joypad
  auto-read) or 0, so NMI and IRQ never fire. Their vectors point to `$00A8` and
  `$00AC` in RAM, which hold `RTI`. Replacing those with `STP`
  changes nothing.
- The game waits for vblank by polling (`FrameEnd`), transfers to video memory,
  reads the pads, then runs its tasks. A frame that runs long just costs one
  more frame; nothing is transferred halfway. The RNG advances once per pass, so
  lag frames do not advance it.
- **One task** (the game) is ever started (`StartTask`, `WaitFrame`).
- `BRK` and `ABORT` jump to an endless loop; `COP` returns (`ABORT` not checked).
- Code in RAM: the two vectors, and an `MVN`+`RTL` stub built at `$7FE800`
  before each use. The game never sets `wVBlankHook`, but [ACE](../glitches/dance.md#ace) does.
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
  bytes of 128, private stacks about 310 bytes in versus mode and 552 bytes in one-player rounds
  (the color mask scan, down to `$19d7` for P1 and `$11d7` for P2).
