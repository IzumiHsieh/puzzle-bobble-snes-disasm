# The sunset hack

An example of what the tools in this project can do. It is only in this branch and not finished
yet. What is left is in the [roadmap](../docs/roadmap.md#5-an-example-rom-hack).

```
make sunset
```

builds it as `build/rom/sunset.sfc`. It needs the original ROM in `vanilla`, like the rest of the
project. The hack gets its own copy of everything in `build/sunset`, so your `assets` folder is
not touched, and `make` and `make verify` still build the original game.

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
  the new colors only, so the branch has no data of the original ROM.
- `build.py` puts it all together.

## What was hard to do with the tools

- The dragons have colors in 10 more places outside of the rounds (menu, title, the drawings
  before it, portraits, credits). No picture in `assets/graphics` has those, so `recolor.py` changes them by
  address.
- HURRY UP and the countdown share their yellow with the spikes of the dragon. With red spikes
  they were hard to read.
- The backgrounds of rounds 16-22 and 93-99 are also in the ending, so they have to fit there too.
