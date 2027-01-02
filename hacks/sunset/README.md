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

## Music

| Piece | Where | File in `assets/sound/music` |
|---|---|---|
| Title | intro and title | `35_title.txt` |
| Golden hour | rounds 1 to 50 | `32_music_1p.txt` |
| Lanterns, in 3/4 | rounds 51 to 99 | `31_sequence_31.txt` |
| First light | Super Drunk | `39_music_super_drunk.txt` |
| The sun that never sets | survival | `40_music_survival.txt` |

The short tune after a round is new too (`33_stage_clear.txt`). It is for drums and a small band, in
another key, because one with the flute and the piano sounded like more of the round music.

All of them use the original instruments. The menus, versus mode, the continue screen and the
ending still have the original music. To listen without playing, build the hack and open the files
with the same names in `build/hacks/sunset/build/sound/spc`.

The title music follows the intro: one bar for Bub, one for Bob, and a slower one until the title
appears. `long_music|on` in `title.txt` lets it go on after that.

The original game has one piece for all rounds. Number 31 is one that it never plays, and
`assets/sound/round_music.txt` starts it in round 51.

## Title screen

The sun goes down into the sea behind the logo, with a balloon and the lighthouse from the rounds.
The light on the water, the stars and the birds move. The letters and the cloud of the logo have
new colors, and so do the drawings of Bub and Bob before the title.

`draw_title.py` draws the background, and `recolor.py` changes the colors. `title.txt` stops the
scrolling.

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
- `draw_backgrounds.py` and `draw_title.py` drew them. If you run one, it draws them again over your
  changes.
- `recolor.py` changes the colors of the original art: dragons, boxes, signs, 1UP and 2UP. It has
  the new colors only, so the folder has no data of the original ROM. Then it draws the pictures
  again in the new colors, so that the level editor shows them too.
- `levels.json` has the new levels. The others are the original ones.
- `demos.json` has the balls and buttons for the demos of rounds 12, 17 and 19. They were recorded
  with the [recorder](../../docs/gameplay/rounds.md#demos-and-tutorial) that the developers left in
  the game. `demos.py` puts them in.
- There are no changes to the code. All of it is in assets, and in scripts that change assets.
- `hack.py` runs the scripts when the hack is built.

## What was hard to do with the tools

- The dragons have colors in 10 more places outside of the rounds (menu, title, the drawings
  before it, portraits, credits). No picture in `assets/graphics` has those, so `recolor.py`
  changes them by address.
- New levels in rounds 12, 17 and 19 need new demos, and there is no tool to record them.
- The background of the title was not a picture that could be edited. Now it is one,
  `assets/title/background.png`.
- Two of the instruments are a little flat: 07 by 64/256 of a semitone and 06 by 49/256.
  `fine_tune` corrects that.
- HURRY UP and the countdown share their yellow with the spikes of the dragon. With red spikes
  they were hard to read.
- The backgrounds of rounds 16-22 and 93-99 are also in the ending, so they have to fit there too.
