# The Dance glitch and ACE

The flood fills and their stack are described in full in [flood-fills.md](flood-fills.md).

## The Dance glitch
Entering the autoplay code at the right moments makes the color mask scan's stack grow every
frame, until it overwrites other variables. It needs survival mode, where that code works.
It is the first step of the [ACE](#ace) run.

It is called the Dance glitch because of how it goes: autoplay is turned on and off in a set
sequence, like dance steps, and then the planner and the scan take turns on the same stack,
frame after frame, as if they were dancing on it.

### Why it happens
After each shot, the color mask scan (player state 9) floods the empty cells of the board. It
stops after 96 steps, leaves its stack where it is and resumes on the next frame. Two things
go wrong if the [computer player's planner](../gameplay/computer-player.md#two-passes-enumerate-angles-then-score-cells)
rates cells while the scan is suspended:

- To rate a cell, the planner calls `CountMatchGroup`, which clears `wBoardVisited`. The scan
  uses the same table, so it loses its marks.
- `CpuUpdate` runs before the player state, so this happens before the scan resumes, on every
  frame. The scan finds every cell unvisited, floods the board again from where it was, and
  stops deeper than before.

It lasts one frame per cell on the planner's list. Both also use the same
[private stack](flood-fills.md#three-flood-fills-share-one-private-stack), but that is not the cause:
`CountMatchGroup` starts from the top and finishes in one call.

Normally this cannot happen, because firing stops the planner. In survival mode the autoplay
code turns the planner on and off for the human player's own board. Turning it off freezes the
planner, and turning it on again lets it carry on from the same place, even in state 9.

### How to do it
1. Pause, enter the [autoplay code](../gameplay/rounds.md#codes-entered-while-paused) and unpause. The planner tests its 120 angles to list the
   cells a ball can reach, one angle per frame.
2. When it is about to rate the cells (`wCpuPlanState`, `$0AC0`, becomes 6), turn autoplay off
   with the same code. The planner keeps running while the game is paused, so start a few
   frames early. Any cell rated before this is one frame less later.
3. Fire by hand. While the player state is 9, pause, enter the code again and unpause.

The result depends on the board and on where the ball is fired, because there are two boards:

- the planner's list comes from the board **before** the shot;
- the scan runs on the board **after** it. This one also changes during the glitch: after
  rating a cell, the planner empties it, even if it held a ball.

### Building the list from several boards
The more cells on the list, the deeper the stack goes. A sparse, uneven board has the most,
but takes many shots to build. The list can also be collected from several boards along the
way:

- each angle is tested on the board as it is on that frame, and a cell stays on the list even
  if a ball lands on it later;
- the list is lost if autoplay is on when a ball is fired (`State01_Aim`) or when its shot ends
  (`State16_BossCheck`).

So, for each shot:

1. Aim and fire with autoplay off. Aiming by hand does not work while it is on.
2. Turn autoplay on while the ball is in the air. The planner tests angles before and after the
   ball lands.
3. Turn it off before player state 16. Entering the code takes 9 frames at one button per
   frame, and the planner goes on testing during them.

On the last shot, leave it on and pause in state 9. The scan stops, but the planner does not.
Unpause when `wCpuPlanState` is 6, and the glitch starts. The ACE run spreads the 120 angles
over four shots: 38, 34, 30 and 18.

### What the stack overwrites
Each level of the scan is 6 bytes. For level `n`, counting from 0, with `base` = `$1BFF` for
player 1 and `$13FF` for player 2:

| Address | Holds |
|---|---|
| `base - 1 - 6n` | pos |
| `base - 3 - 6n` | row |
| `base - 5 - 6n` | return address (`$D738`, `$D745`, `$D752`, `$D75F`, `$D76C` or `$D779`) |

The two bases are `$800` bytes apart, which is not a multiple of 6, so the same variable gets a
different kind of value for each player. These belong to the
[input recorder](../gameplay/rounds.md#demos-and-tutorial):

| Variable | Address | Player 1 | Player 2 |
|---|---|---|---|
| `wDemoInputPtr` | `$0A94` / `$0A96` | pos, level 743 | row, level 401 |
| `wDemoRecord` | `$0A86` | row, level 745 | pos, level 404 |
| `wStartHeld` | `$0A72` | return address, level 748 | row, level 407 |
| `wDemoMode` | `$0A6E` | row, level 749 | pos, level 408 |

Player 2's stack is much closer to them. A solo game started with controller 2 uses it.

There are two limits:

- **`$0AEB`:** the button masks and the planner's variables are there and below. Once the stack
  has reached them, the next frame can freeze the game. So the last frame has to start above
  `$0AEB` and go all the way to the recorder's variables.
- **`$09FF`:** if the stack gets this far, it overwrites `wMessageActive`, and the game cannot
  be paused on that frame. Recording needs that pause: see [ACE](#ace).

`wCpuDriveState` (`$0AD6`) is also in the way, and `CpuDriveCannon` jumps through a table with it
without a range check. With player 1's stack, a value of 9 jumps to `$0000` in RAM. Nothing
useful was found there, and ACE does not need it.

To see it frame by frame, use the scripts in `tools/tas`. Both were *checked* in Snes9x:

- `pb_dance.py` simulates the glitch for a board and a shot. It shows the depth of the stack on
  each frame and what is left in the recorder's variables.
- `pb_recorder.py` searches for a board where one shot turns on the recorder.

## ACE
**Arbitrary code execution is possible, using only button presses.** izumi's TAS does it, and
serves as the proof of concept: [Puzzle Bobble in 00:16.306](https://toolassisted.run/runs/M100320/).
It goes from power-on to the credits with four shots. *Checked* in Snes9x and Mesen.

In short:

1. In survival mode, [the Dance glitch](#the-dance-glitch) grows the color mask
   scan's stack down into the demo variables. The game is started with controller 2, because
   player 2's stack is closer to them.
2. That turns on the [unused input recorder](../gameplay/rounds.md#demos-and-tutorial), with a pointer near the
   start of RAM. Pausing on that exact frame keeps the game from ending the "demo".
3. The recorder has no end check, so each change of buttons writes 4 more bytes, up to
   `wVBlankHook` (`$038c`). The game jumps through that pointer once per frame when it is
   not 0.
4. It now points to the recorded buttons, which are a small program. The program marks the
   round as cleared with the stage number past 100, and the game plays its own ending.

The run's page has the details: the stack layout, how the board was found, and the payload.
