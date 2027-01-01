# Levels

## The level editor

```
make editor
```

opens a page in your web browser, with the real graphics of each round, also the ones you have
edited. Ctrl+C in the terminal ends it. It runs on your computer only, and nothing goes online.

The menu at the top left chooses what you edit:

- **the original game** is the `assets` folder. It saves to `assets/levels/levels.json` and builds
  `build/rom/puzzle-bobble.sfc`.
- **a hack** is a folder in `hacks` ([how that works](own-folder.md)). The editor shows its
  graphics, saves to its `levels.json` and builds its ROM. That file only gets the levels that are
  not the original ones.

`make editor HACK=sunset` starts with a hack. To start a new one, make an empty folder in `hacks`
first. If you edit the pictures of a hack while the editor runs, reload the page.

- Choose a ball and click or drag on the board. The right mouse button removes balls. The other keys
  are listed on the page, under "Mouse and keys".
- **Save levels** writes the file. **Save and build the ROM** also runs the build.
- Balls that do not hang from the ceiling get a red frame.
- Random balls show a question mark. Their colors are chosen at the side, for each level.
- If no page opens, go to the address that the terminal shows.
- To use another port: `python3 tools/level_editor.py 8000`.

## The file

The editor is optional. `assets/levels/levels.json` is a text file with all the levels: `"1"` to
`"99"`, `"100"` for Super Drunk, and `"demo"` for the how-to-play demo, whose moves are scripted for
its own layout. The number of levels is fixed. Two-player and survival boards are random and not
stored. The `levels.json` of a [hack in its own folder](own-folder.md) looks the same, but only needs
the levels that it changes.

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
