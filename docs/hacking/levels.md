# Levels

`assets/levels/levels.json` has all the levels: `"1"` to `"99"`, `"100"` for Super Drunk, and
`"demo"` for the how-to-play demo, whose moves are scripted for its own layout. The number of levels
is fixed. Two-player and survival boards are random and not stored.

```json
"1": {
 "colors": ["red", "blue"],
 "rows": [
  "2 2 F W T ? 7 7",
  " 2           7"
 ]
}
```

- Up to 9 rows, from the ceiling down, with 8 and 7 balls in turn. Odd rows start in column 1 and
  even rows in column 2, then every other column. Missing rows are empty.

| Character | Ball |
|---|---|
| `1` to `8` | black, red, yellow, green, purple, orange, blue, white |
| `?` | a random color out of the level's `colors` (all eight if the list is empty) |
| `F`, `W`, `T` | fire, water, thunder |
| `S` | Super Drunk's bubbles |
| `.` or space | empty |

- `colors` is only used for `?`.
- Balls that do not hang from the ceiling stay in the air until the game next checks for falling
  balls. The build warns about them.

## Wild shots and special balls

The original game never has both in the same mode: only survival gives wild shots, and its boards
have no special balls. If your hack does, a wild shot next to a special ball goes wrong. The effect
runs, but the falling check is skipped, so balls that lost their support stay in the air. The
color of the next ball can also come from the old board.

The cause: `LandWildBall` (`src/game/player_state.asm`) sets state 14, which waits for the effect, and
then branches to `@toAfterShot`, which overwrites it with 7. To fix it, replace the first
`bra @toAfterShot`, right after state 14 is set, with

```
        rts
        nop                     ; only to keep the size
```

Without the fix, balls stayed in the air in 15 of 112 such shots. With it, 142 of 142 gave the
right board.
