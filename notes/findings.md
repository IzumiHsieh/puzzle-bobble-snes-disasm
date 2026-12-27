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
