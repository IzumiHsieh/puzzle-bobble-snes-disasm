# TAS scripts

## Tools
In `tools/tas`.

| Script | Use |
|---|---|
| `pb_paths.py` | export path tables from your ROM |
| `pb_solver.py` | landing cell for every angle on a board, and what pops and falls (checked in Snes9x) |
| `pb_match.py` | the planner's CountMatchGroup visited marks for a shot at a given angle (checked in Snes9x) |
| `pb_scan.py` | one frame of the colour mask scan: recursion stack and visited array in, same out (checked in Snes9x) |
| `pb_dance.py` | the Dance glitch for a board and the cell a ball is fired at: the planner rates the cells of the board before the shot, the scan runs on the board after it. Either player's stack; shows the stack going down and what is left in the demo variables (checked in Snes9x) |
| `pb_survboard.py` | survival starting board (five random rows) from a seed (checked in Snes9x, byte-exact) |
| `pb_recorder.py` | find a board where one shot with the Dance glitch turns on the input recorder, or try every shot on a board (checked in Snes9x) |
| `pb_levels.py` | export level data from your ROM |
| `pb_round.py` | level layout and first balls from a seed (checked in Snes9x, all rounds) |
| `pb_rng.py` | seed prediction across frames and pauses (checked in Snes9x) |
| `pb_drop.py` | balls dropped from below (checked in Snes9x; two players need the right `--gap`) |
| `pb_password.py` | decode and encode passwords, in kana or romaji (checked in Snes9x) |
