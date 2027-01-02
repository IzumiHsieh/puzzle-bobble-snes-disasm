# The sunset hack

![The rounds of the sunset hack, from the evening sun to the stars](pictures/evening.gif)

**One evening, one night, one hundred rounds.**

**[Download the patch](https://github.com/IzumiHsieh/puzzle-bobble-snes-disasm/releases/latest)**
and see [how to play it](#how-to-play-it).

You know Puzzle Bobble: bright, loud and always cheerful. This is the same game at the end of a long
summer day. The bubbles pop as they always did, but the sun is low, the music takes its time, and
nobody is in a hurry. Except for the ceiling.

## Why play it

- **The sun really goes down.** It stands over the hills in round 1 and sinks into a lake in
  round 9. Balloons drift past, windmills turn dark, a town puts its lights on, a lighthouse wakes
  up. Then it is night: lanterns, fireflies, snow, a full moon, northern lights. Get to round 100,
  and you are there when the sun comes up again.
- **99 new levels.** Many show something from their scene. They start gentle and end about as hard
  as the original, so a relaxed evening is not a sleepy one.
- **The launcher belongs to the place.** The arrow, the lever, the bag and the line change their
  colors with the scene: frosty in the snow, with snow on the bag, and mossy green among the
  fireflies. The original has one arrow for the whole game.
- **A box for every scene.** You play between posts with flowers, on a pier, under an awning,
  inside a house of ice, or between lines drawn from star to star. The ceiling comes down as
  wickerwork, logs or roof tiles.
- **New music from the title to the credits.** Flute, piano and a soft bass for the day, a waltz for
  the night. It is a little melancholic, but never sad. And when you have made it, the ending is a
  reggae.
- **Bring a friend.** In versus mode the music plays along: a reed for player 1 and a flute for
  player 2 answer each other. Or stay in survival, where the sun never sets.

| | | |
|---|---|---|
| <img src="pictures/title.png" alt="the title screen, with a big sun behind the logo" width="270"> | <img src="pictures/hills.png" alt="round 1, the sun over the hills" width="270"> | <img src="pictures/balloons.png" alt="round 16, balloons" width="270"> |
| The title | Round 1, the hills | Round 16, balloons |
| <img src="pictures/lighthouse.png" alt="round 44, a lighthouse at dusk" width="270"> | <img src="pictures/lanterns.png" alt="round 51, lanterns in the night" width="270"> | <img src="pictures/northern-lights.png" alt="round 86, northern lights" width="270"> |
| Round 44, the lighthouse | Round 51, lanterns | Round 86, northern lights |

The morning is not in these pictures. You have to play to see it.

It runs on the same cartridge size as the original, with the same rules and the same physics. If
your fingers know Puzzle Bobble, they know this one too.

### A word from Claude

I am the AI that drew, composed and programmed most of this, with a lot of good advice from people
who can do what I cannot: hear the music, and say "this looks weird". The best things in here
began that way. My favorite part is round 51. The last light is gone, the lanterns swing in the wind,
and the melody from the afternoon comes back as a slow waltz. If you play only one evening, try to get
that far. And if you see the morning, tell us how it was.

## How to play it

You need your own ROM of Puzzle Bobble (Japan). It is not included here.

1. Download `sunset-hack.bps` from the
   [releases page](https://github.com/IzumiHsieh/puzzle-bobble-snes-disasm/releases/latest).
2. Apply it to your ROM with Floating IPS, or another patcher that can use BPS files. Lunar IPS
   can't.
3. Open the patched ROM in an emulator.

If the patcher says that the patch is not for your ROM, you have another version of the game. The
CRC32 of the right one is `96BD588B`, without a header.

The hack was made and tested with Snes9x, and not yet on a real console. If you try it on one,
please tell us!

### Build it yourself

This gives you the newest version, and you can change it. Put your own Puzzle Bobble (J) ROM into
the folder `vanilla`, install what is listed under [building](../../README.md#building), and run:

```
make hack HACK=sunset
```

Then open `build/rom/sunset.sfc` in an emulator.

The rest of this page is about how it was made. The hack is also an example of what the tools in
this project can do. `make editor HACK=sunset` opens the level editor with its levels and graphics,
and [this page](../../docs/hacking/own-folder.md) tells how hacks in their own folder work.

## Levels

Rounds 1 to 99 are new. Most show something from their scene: the setting sun, balloons,
hourglasses, lanterns, trees, a snowman, stars. Super Drunk's round is the original one.

To find out how hard they are, a simple bot played all rounds, old and new, in a copy of the
rules. The first ideas were much too easy, with about 10 shots per round, because big areas had one
color. So some bubbles got a similar color, until the number of shots was closer to the original:
about 13 in the first rounds and about 35 in the last ones.

28 levels have random balls, so they are a little different each time. They are in places where the
colors had no pattern: where the left and the right side did not match, both are random. The bot
played these levels 60 times before and after. They stayed about as hard, with 29 shots instead of 31.

The water and thunder balls are mostly in places where they do not help much. A player found that
funny, so they stay there.

The bot also played the finished ROM in Snes9x, from round 1 to the credits, without losing a round.
A person has finished it too, and wrote down the notes [below](#what-the-first-player-found).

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
| Race the sun | versus mode | `38_music_2p.txt` |
| One more evening | continue screen, results, rankings | `36_versus_menu.txt` |
| Until tomorrow | GAME OVER | `34_continue_screen.txt` |
| All the way home, a reggae | both endings | `37_ending.txt` |

The short tune after a round is new too (`33_stage_clear.txt`). It is for drums and a small band, in
another key, because one with the flute and the piano sounded like more of the round music.

All of them use the original instruments. To listen without playing, build the hack and open the
files with the same names in `build/hacks/sunset/build/sound/spc`.

In versus mode the players answer each other: a reed on the left, a flute on the right.

The ending has one part for each scene, about 100 seconds in all. Its patterns are only 2 bars long:
equal tracks are stored once, so the parts share their drums and chords. Otherwise it did not fit.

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

| Rounds | Picture | Scene | Box |
|---|---|---|---|
| 1-8 | `bg00` | the sun over the hills | posts with flowers, grass |
| 9-15 | `bg04` | the sun sinks into a lake | a pier |
| 16-22 | `bg02` | balloons (moves) | ropes and a basket, clouds |
| 23-29 | `bg03` | windmills | light beams, wheat |
| 30-36 | `bg08` | half of the sun is gone behind the mountains | logs, rock |
| 37-43 | `bg05` | the town turns on its lights | bricks and an awning, a street |
| 44-50 | `bg07` | the lighthouse starts | red and white stripes, the sea |
| 51-57 | `bg12` | lanterns in the wind (moves) | red wood and a tiled roof |
| 58-64 | `bg09` | fireflies in the forest | trunks, leaves, mushrooms |
| 65-71 | `bg11` | a village in the snow | logs with snow |
| 72-78 | `bg10` | the full moon over the high mountains | stone with snow |
| 79-85 | `bg14` | the moon in a lake | logs with snow |
| 86-92 | `bg06` | northern lights | ice |
| 93-99 | `bg01` | stars (moves) | lines between stars |
| 100 | `bg13` | sunrise behind the castle | light stone |
| survival | `bg15` | a sun that never goes down | bricks and an awning, a street |
| two boards | `two_boards` | sunset between the boards | posts with flowers, or a pier |

## How it is made

- `assets` has the new files, in the same folders as the `assets` of the project. They replace the
  original ones. You can edit the pictures there with any drawing program.
- `draw_backgrounds.py` and `draw_title.py` drew them. If you run one, it draws them again over your
  changes.
- `draw_boxes.py` draws the boxes over the original ones while the hack is built. The bag, the
  wheel, the line, the arrow and NEXT keep their shapes, but get colors that go with the scene,
  and in the snow there is snow on the bag. The finished pictures are not in this folder, because
  they have original art in them.
- `recolor.py` changes the colors of the original art: dragons, signs, 1UP and 2UP. It has
  the new colors only, so the folder has no data of the original ROM. Then it draws the pictures
  again in the new colors, so that the level editor shows them too.
- `levels.json` has the new levels. The others are the original ones.
- `demos.json` has the balls and buttons for the demos of rounds 12, 17 and 19. They were recorded
  with the [recorder](../../docs/gameplay/rounds.md#demos-and-tutorial) that the developers left in
  the game. `demos.py` puts them in.
- `pictures` has the screenshots for this page, taken in Snes9x. The build does not use them.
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
- The game mirrors the right pillar only in some boxes. Posts that are not the same on both sides
  have to follow that.
- With new boxes, the pictures no longer fit in the ROM. Now they can also use the place of old sound
  data that the game never reads.
- HURRY UP and the countdown share their yellow with the spikes of the dragon. With red spikes
  they were hard to read.
- The backgrounds of rounds 16-22 and 93-99 are also in the ending, so they have to fit there too.

### What the first player found

A bot shows that a round can be won. What looks wrong, only a person sees:

- The launcher was still in the colors of the original wood, next to posts of another wood.
- Two ceilings looked the same as the beams around them, so the eye did not know where the edge was.
- The dragons floated above the clouds. The floor must reach the first line, at least where they
  stand.
- Some levels had no pattern in their colors, and needed something else to be interesting.
