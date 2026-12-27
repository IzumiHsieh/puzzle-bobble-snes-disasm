# Gameplay findings

From static reading of the code unless marked *checked*.

## RNG
- `seed = 5*seed + 1`. One call per video frame in `VBlank_Update`, paused or not (*checked* by log).
- `GlintUpdate` adds one call per board whenever it picks a new spot, never while paused
  (*checked* by log). In one player the empty P2 board picks every frame.
- Round start: random level cells, P1's two balls, then two unused P2 balls.

## Balls
- Cell values: 1-8 colors, 9 fire, 10 thunder, 11 water, 12 boss. `$ffff` is solid ceiling.
- Water recolors to the rarest color on the board (ties: lowest number).
- Fire clears itself and nine cells in its row and the two above. None below.
- A shot ball >= 9 removes every ball matching its first neighbor. Survival mode gives one
  after 48 removed balls of one color.
- The shot's landing cell comes from precomputed paths in bank `$81`, per angle and parity.

## Passwords
- 25 bits XORed with the sixth character: checksum, total deaths (1-999), round (1-100).
  No board data.
- The round number is the round played: 1 is round 1, 100 is the Super Drunk stage.
- Level data is at `$81:8200` (file offset `$8200`), 35 bytes per entry. Entry 0 is the
  scripted intro demo, entry 1 is Super Drunk, and round N (1-99) is entry N+1. The last
  entry ends at `$8FCE`, just before the shot path tables.
- Total deaths (`wPasswordValue`) goes up when a stage is lost (*checked*) and the game
  stops it at 99. The decoder accepts up to 999.

## Survival refill
- At exactly 1 ball left, `SurvivalRefillCheck` starts `State15_SurvivalRefill`, which
  writes 30 random balls into rows 0-3.
- The last ball is overwritten but stays counted, so after the first refill `wBallCount`
  is 1 higher than the board. Clearing the board then refills as intended.
- Before the first refill, popping the last balls in one shot should reach 0, skip the
  refill and start the normal stage clear. Not tested.

## Stage end
- Clear: `wBallCount` = 0, background wait (`BackgroundAnim`), then `wClearTimer`.
- Background wait by style: 0 none; 1 up to ~127 frames (rounds 16-22, 93-99);
  2 up to 30 frames (rounds 51-57, gears). The gears cycle is 40 frames, but any of the
  10 frames of step 0 is accepted, which gives the roughly 30-frame rule. Not yet timed
  in an emulator.

## ACE
None found. Not ruled out: interrupt timing, sprite writers and NMI uploads were not fully read.

## Tools (`tools/tas`)
| Script | Use |
|---|---|
| `pb_paths.py` | export path tables from your ROM |
| `pb_solver.py` | landing cell for every angle on a board |
| `pb_round.py` | level layout and first balls from a seed (not compared with the game) |
| `pb_rng.py` | seed prediction across frames and pauses (not compared with the game) |
| `pb_password.py` | decode and encode passwords (not tried in the game) |

## Computer player (`src/system/cpu_player.asm`)
From static reading.
- Tries angles 4-123, one per frame, then scores each reachable cell by the size of the
  color group there. No falling balls, next ball or attack size.
- "Danger" (a ball in row 6) always takes the best score and uses a shorter delay.
- Difficulty: `$0b3a` (0-2) and the opponent level pick thinking delays and the chance
  of an aim error of -3 or +1.
- Calls the RNG up to 4 times per shot.
- A two-ball lookahead (planner states 6 and 7) appears unused.
