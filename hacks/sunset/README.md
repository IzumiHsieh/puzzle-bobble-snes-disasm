# The sunset hack

An example of what the tools in this project can do. It is not finished yet. What is left is in
the [roadmap](../../docs/roadmap.md#5-an-example-rom-hack).

```
make hack HACK=sunset
make editor HACK=sunset
```

The first one builds it as `build/rom/sunset.sfc`. The second one opens the level editor with its
levels and graphics. How hacks in their own folder work is in
[this page](../../docs/hacking/own-folder.md).

## Levels

Rounds 1 to 99 are new. Most show something from their scene: the setting sun, balloons,
hourglasses, lanterns, trees, a snowman, stars. Super Drunk's round is the original one.

To find out how hard they are, a simple bot played all rounds, old and new, in a copy of the
rules. The first ideas were much too easy, with about 10 shots per round, because big areas had one
color. So some bubbles got a similar color, until the number of shots was closer to the original:
about 13 in the first rounds and about 35 in the last ones.

The bot also played the finished ROM in Snes9x, from round 1 to the credits, without losing a round.

Rounds 12, 17 and 19 are also in the demos of the title loop. If you change them, the recorded
shots in `demos.json` miss.

## The story in the backgrounds

| Rounds | Picture | Scene |
|---|---|---|
| 1-8 | `bg00` | the sun over the hills |
| 9-15 | `bg04` | the sun sinks into a lake |
| 16-22 | `bg02` | balloons (moves) |
| 23-29 | `bg03` | windmills |
| 30-36 | `bg08` | half of the sun is gone behind the mountains |
| 37-43 | `bg05` | the town turns on its lights |
| 44-50 | `bg07` | the lighthouse starts |
| 51-57 | `bg12` | lanterns in the wind (moves) |
| 58-64 | `bg09` | fireflies in the forest |
| 65-71 | `bg11` | a village in the snow |
| 72-78 | `bg10` | the full moon over the high mountains |
| 79-85 | `bg14` | the moon in a lake |
| 86-92 | `bg06` | northern lights |
| 93-99 | `bg01` | stars (moves) |
| 100 | `bg13` | sunrise behind the castle |
| survival | `bg15` | a sun that never goes down |
| two boards | `two_boards` | sunset between the boards |

## How it is made

- `assets` has the new files, in the same folders as the `assets` of the project. They replace the
  original ones. You can edit the pictures there with any drawing program.
- `draw_backgrounds.py` drew them. If you run it, it draws them again over your changes.
- `recolor.py` changes the colors of the original art: dragons, boxes, signs, 1UP and 2UP. It has
  the new colors only, so the folder has no data of the original ROM. Then it draws the pictures
  again in the new colors, so that the level editor shows them too.
- `levels.json` has the new levels. The others are the original ones.
- `demos.json` has the balls and buttons for the demos of rounds 12, 17 and 19. They were recorded
  with the [recorder](../../docs/gameplay/rounds.md#demos-and-tutorial) that the developers left in
  the game. `demos.py` puts them in.
- `hack.py` runs the two scripts when the hack is built.

## What was hard to do with the tools

- The dragons have colors in 10 more places outside of the rounds (menu, title, the drawings
  before it, portraits, credits). No picture in `assets/graphics` has those, so `recolor.py`
  changes them by address.
- New levels in rounds 12, 17 and 19 need new demos, and there is no tool to record them.
- HURRY UP and the countdown share their yellow with the spikes of the dragon. With red spikes
  they were hard to read.
- The backgrounds of rounds 16-22 and 93-99 are also in the ending, so they have to fit there too.
