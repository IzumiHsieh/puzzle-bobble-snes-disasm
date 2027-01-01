# Levels

## Editing Levels

`make rip` also writes `assets/levels/levels.json`, and `make` builds the levels
from it. Unedited, it gives the original ROM. Levels `"1"` to `"100"` are the
1-player rounds (`"100"` is Super Drunk) and `"demo"` is the intro, whose moves
are scripted for its own layout. Rounds 12, 17 and 19 are also played by scripted
demos, which will look wrong if you change those levels. Two-player and survival boards are random and
are not stored.

```json
"1": {
 "colors": ["red", "blue"],
 "rows": [
  "2 2 F W T ? 7 7",
  " 2           7"
 ]
}
```

- Up to 9 rows, from the ceiling down, holding 8 and 7 balls in turn. Odd rows
  start in column 1 and even rows in column 2, then every other column. Missing
  rows are empty.
- `1`-`8` are colors: 1 black, 2 red, 3 yellow, 4 green, 5 purple, 6 orange,
  7 blue, 8 white. `.` or a space is empty.
- `?` is a random color out of the level's `colors` (all eight if the list is
  empty). `colors` affects nothing else.
- `F` fire, `W` water, `T` thunder, `S` Super Drunk.
- If a hack also brings wild shots to levels with special balls, fix the bug
  described in [docs/gameplay/board.md](../gameplay/board.md#balls-and-specials) first.
- Balls that do not hang from the ceiling stay in the air until the game next
  checks for falling balls. The build warns about them.
- The number of levels is fixed. Back up your file: `assets` is not tracked.
