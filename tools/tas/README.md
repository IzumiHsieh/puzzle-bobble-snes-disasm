# TAS scripts

All of them were compared with the game in Snes9x, except the two that only export data.

| Script | Use |
|---|---|
| `pb_paths.py` | export path tables from your ROM |
| `pb_solver.py` | landing cell for every angle on a board, and what pops and falls |
| `pb_match.py` | the planner's CountMatchGroup visited marks for a shot at a given angle |
| `pb_scan.py` | one frame of the colour mask scan: recursion stack and visited array in, same out |
| `pb_dance.py` | the Dance glitch for a board and the cell a ball is fired at: the planner rates the cells of the board before the shot, the scan runs on the board after it. Either player's stack; shows the stack going down and what is left in the demo variables |
| `pb_survboard.py` | survival starting board (five random rows) from a seed (byte-exact) |
| `pb_recorder.py` | find a board where one shot with the Dance glitch turns on the input recorder, or try every shot on a board |
| `pb_levels.py` | export level data from your ROM |
| `pb_round.py` | level layout and first balls from a seed |
| `pb_rng.py` | seed prediction across frames and pauses |
| `pb_drop.py` | balls dropped from below (two players need the right `--gap`) |
| `pb_password.py` | decode and encode passwords, in kana or romaji |
