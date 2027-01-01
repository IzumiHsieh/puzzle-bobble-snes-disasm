# Rounds and modes

## Points
With one board.
- Popped at once (`AddPopScore`): 30 for 3, then double for each one more: 60, 120, 240, 480, 960
  and 1920 for 9. From 10 on it is 380 for each bubble, so 10 give 3800.
- Fallen (`AddFallScore`): 20 for 1, double for each one more, up to 1310720 for 17. More give
  the same.
- Time (`GetTimeBonus`):

  | Seconds | Points |
  |---|---|
  | up to 10 | 30000 |
  | up to 20 | 20000 |
  | up to 30 | 12000 |
  | up to 40 | 8000 |
  | up to 60 | 5000 |
  | up to 80 | 3000 |
  | up to 100 | 2000 |
  | up to 120 | 1000 |
  | more | 500 |

## Game level
The difficulty of the one-player rounds. It is ゲームレベル in the options and only changes one thing:
how many shots you have before the ceiling comes down. Every shot counts, also those that pop
something.

**Shots = colors on the board + a number for the game level** (`wDropSetting`, `$0b38`):

| Game level | `wDropSetting` | 1 color | 2 | 3 | 4 | 5 | 6 | 7 | 8 colors |
|---|---|---|---|---|---|---|---|---|---|
| 1, やさしい (easy) | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 |
| 2, ふつう (normal), the default | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 |
| 3, むずかしい (hard) | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |

- Only colors that the [color mask scan](../glitches/flood-fills.md) reaches count, so not those that
  are enclosed by other bubbles. Special bubbles are not a color.
- The number is set when the round starts and again at each drop, and not in between. So if you
  remove a color, it gets shorter only after the next drop.
- At a drop, the game counts the colors before it looks at what the last shot changed. If that
  shot removes a color, the color still counts once more.
- The ceiling shakes when one or two shots are left.
- The time limit for a shot does not depend on it. It is the same in [all modes](board.md#hurry-up).
- In round 100 the ceiling does not come down. Super Drunk sends bubbles from below instead.
- The setting stays after a reset, as long as the saved options are valid.
- The strength of the computer (敵のつよさ) is a separate option and has no effect here. Survival has
  [its own rule](#ceiling-drop-interval), and so does [versus mode](versus.md#the-ceiling).
- Tested with 389 drops in the original levels, with all three settings. All came at the shot in the
  table. 8 colors were not checked, and neither was 1 color with game level 1.

## Special bonus
- After round 100: 1000000, 10000000 or 50000000 points for game levels 1, 2 and 3.
  Only 500000 if any round was lost on the way.
- Survival, for an empty board: 500000 the first time, 1000000 the second time,
  10000000 from then on.

## Levels and passwords
- Level data is at `$81:8200` (file offset `$8200`), 35 bytes per entry: a color mask,
  then one nibble per cell. Entry 0 is the scripted intro demo, entry 1 is Super
  Drunk, and round N (1-99) is entry N+1. The last entry ends at `$8fce`, just before
  the shot path tables. The build makes it from `assets/levels/levels.json`.
- A password is 25 bits XORed with the sixth character: checksum, total deaths
  (1-999) and round (1-100). No board data.
- The round number is the round played: 1 is round 1, 100 is the Super Drunk stage.
- Total deaths (`$09f8`) goes up when a stage is lost. The game stops it at 99
  (not checked), but the decoder accepts up to 999.
- Characters on the password screen are words at `$052a`-`$0534`.
- Entering the same wrong password again changes the message: 1st time "the password is
  wrong" (パスワードがちがうよ), 2nd time "I told you, the password is wrong"
  (パスワードがちがうってば), from the 3rd time on only dots. Another password starts over (not checked).

## Stage end
- Clear (not survival): `wBallCount` = 0, background wait (`BackgroundAnim`), then
  `wClearTimer`.
- Loss: a ball in row 11 sets `$0994` (`CheckBoardLost`).
- Background wait by style. `step` is `wBgAnimStep`, `count`
  the low byte of `wBgAnimCount`, both when the wait starts:

  | Style | Rounds | Frames |
  |---|---|---|
  | 0 | the others | 1 |
  | 1 | 16-22, 93-99 | `(256 - (step & $fe)) / 2`, so 1 to 128 |
  | 2 | 51-57 (gears) | 1 if `step` is 0, otherwise `(4 - step / $40) * 10 - count + 1`, so 2 to 31 |

- Style 1 has a bug that can make this wait differ by a frame or two between emulators. See
  [The open bus bug](../glitches/open-bus.md).

## Survival mode
- Third menu option; `$0a48` is nonzero.
- Starting board: `LoadLevel` sees survival set and jumps into `FillRandomRows`
  (`$80:d86f`). With one board and no demo it rolls cell `$25` (37) down to 0 --
  five rows of 8+7+8+7+8 = 38 balls -- one `RollColorFixedMask` each (mask forced
  to `$ff`, so the [usual formula](rng.md#ball-color-from-the-rng) over all 8 colors). Cell `Y` is written
  to board byte offset `(Y//15)*$20 + (Y%15)*2` (table `$80:da83`), so the RNG is
  consumed in that cell order. This is *not* the refill formula below. Script:
  `tools/tas/pb_survboard.py`, which gives the same board byte for byte.
- `wBallCount` is the number of balls + 1 (added at round start).
- A count of 1 therefore means an empty board: `SurvivalRefillCheck` starts
  `State15_SurvivalRefill`, which writes 30 random balls into rows 0-3.
- The refill: 30 balls, one per frame, left to right and row by row
  (the unused slot of a 7-ball row takes a frame too), each `(seed & 7) + 1`. The count
  ends at 31 and no stage clear starts. One ball left on the ceiling does not refill.
- The count can't reach 0, so clearing the board does not start a stage clear.
- New top rows are random from all 8 colors.
- Shots between ceiling drops = colors in the mask (`$08b2`, 1-8) + `$0a46`; countdown in
  `$08d2`. Every shot counts, popping or not. See "Ceiling drop interval" below.
- There is a time limit for each shot, as in [all modes](board.md#hurry-up).
- 48 removed balls of one color (counts at `$0a4a`) give a wild shot (`$0a5e`) as the next ball.

### Ceiling drop interval
- `$0a46` starts at 4. The menu writes 5, but round init (`$85:e8cc`) overwrites it.
- State 7 takes 1 from the countdown on every shot. At 0 the ceiling drops and
  `ReloadDropCountdown` (`$80:ab10`) sets it to `$08b2 + $0a46`. The ceiling shakes
  while it is below 3.
- The reload runs before the board scan (state 9), so it uses the color count from
  before the shot that caused the drop. Colors that shot exposes or removes only
  count at a later reload.
- `$0a46` changes in two places. Neither touches the current countdown:

| event | `$0a46` |
|---|---|
| every 256 removed balls (`CountForWildBall`, count at `$0a5a`) | 4 → 3 → 2 → 1 → 2 → 1 ... |
| empty board (`SurvivalRefillCheck`) | 4, 3, 2 or 1 → 2 |

- The first only resets a result of 0 to 2, so it does reach 1 and then alternates.
  The shortest interval is 2 shots: one color, with `$0a46` at 1.
- The refill does not rescan the board or reset the count at `$0a5a`.
- Balls a wild ball removes directly (state 13) do not add to `$0a5a` or to the
  per-color counts. Balls that fall as a result do.

## Codes entered while paused

Pause, press the buttons one at a time, then unpause.
Code: `pause_code.asm`.

| Buttons | Effect |
|---|---|
| B, A, L, A, B, A, R, A | toggles the aim guide (the blinking dots) |
| Up, Left, Down, X, Y, B, A | survival mode only: the computer plays; enter again to stop |

**When the guide is on by default:** only in the first stage after starting or
continuing a one-player game, and only below round 51. Clearing a stage turns it
off (`wAimGuide`), and so does every later clear, so the code has to be entered
again in each stage where the guide is wanted.

The presses go into an 8-entry ring (`wPauseCodeBuf`) that is cleared on each
pause. The first code must therefore end on the 8th, 16th, ... press. The second
is 7 presses with the 8th entry still empty, so it must be the first thing
pressed after pausing.

## Demos and tutorial
Code in `src/system/tutorial.asm`, `src/system/demo_input.asm` and
`src/demo/demo_script.asm`.

**Attract loop** (`AttractLoop`): title, tutorial, one demo, records, and again. The demo is
the next of the four each time (`wAttractStep`). Start goes back to the title.

| `wDemoMode` | Demo | Ends |
|---|---|---|
| 1 | tutorial, level entry 0 | when the player loses |
| 2 | two players, fixed boards | after 1200 frames |
| 3 | round 19 | after 900 frames |
| 4 | round 17 | after 900 frames |
| 5 | round 12 | after 900 frames |

The demos of rounds 12, 17 and 19 use the levels of the game, with buttons recorded for them. So a
change to one of those levels, or to anything that moves the ball colors or the RNG, makes the demo
miss.

A demo is the normal game with these parts replaced:

- **Joypad** (`DemoInputOverride`): a stream of (frames, buttons held). The last buttons
  stay held at the end. Buttons always use the default assignment, not the player's.
- **Held balls** (`DemoBallOverride`): a list of colors. The game still rolls, so the RNG
  advances as usual.
- **Two-player boards** (`InitDemoBoards`, `NextDemoCell`): 9 rows, one nibble per cell.
- **Balls from below** (`ScriptedOverride`): 19 pairs of lane and color. Player 2 takes
  all 19 and player 1 the first 7.
- The round signs, their voices and the computer player are off. A shot is allowed before
  the round starts. The aim guide is on in the tutorial only. The tutorial has no HUD and
  its ceiling never drops.

The lists are exactly as long as their demo needs, and only the tutorial's ball list has an
end marker. A longer demo reads what follows. The two-player demo already does: player 2's
last "next" ball is the first word of round 19's list.

In the two-player demo `wBallCount` starts at 69 for both players, because empty cells are
counted too. The boards have 37 and 25 balls.

**Tutorial.** Its screen layout and the how-to-play message text are in
[`assets/text.md`](../assets/text.md#endings-credits-and-tutorial-text).

**Unused input recorder.** `wDemoRecord` (`$0a86`) is read by the demo code, but no code
that sets it was found; it is 0 in normal play. It works in
`wDemoMode` 2-5 (only 3 was tested), and with any other value except 0 and 1:

| Value | Effect |
|---|---|
| 0 | play the stream in the ROM |
| 1 | play the recording at `$0c00` (P1) and `$0d00` (P2) |
| 2 | clear the buffers, let the joypads play, and record them there |

The recording has the format of the ROM's streams, and those are `$100` bytes each, padded
with `$ffff` like a cleared buffer. So the demos were probably recorded with it.
Tested on round 19: with 2 set in memory as the demo starts, input was recorded, and with 1 the
recording gave the same aim, balls and board on all 904 frames.
The game does not look for the end of a buffer: player 1's 65th entry goes into player 2's buffer.
[ACE](../glitches/dance.md#ace) turns it on with the Dance glitch.
