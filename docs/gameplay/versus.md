# Versus mode

対戦で勝負だ‼ in the menu: two boards, against the computer (こんぴゅーたさん) or another player
(に ん げ ん さま). Most rules are the same for both. How the computer picks its shots is in
[computer player](computer-player.md).

## A round

- **Start:** 5 full rows, 38 random bubbles, of all 8 colors between two players. Both players get the same board, mirrored, and the same
  first two balls. After that, each player's balls come from the colors on his own board.
- **You win** if the other player has a bubble below the line (row 11), or if your own board is empty.
  Winning with an empty board counts at once, even if the other player's bubbles were on their way.
- **Draw:** both lose, or both win, in the same frame.
- There are no points, and no aim guide, not even with the code.
- There are no special bubbles and no wild shots.

### Attacks

Removing bubbles sends some to the other player. The game counts in half bubbles:

- Popped: 2 for each bubble of the group, minus a cost.
- Fallen: a number for each bubble that falls.

| | Cost of popping | For each fallen bubble |
|---|---|---|
| Handicap 1 | 3 | 4 |
| Handicap 2 | 5 | 3 |
| Handicap 3 | 6 | 3 |
| Handicap 4 | 6 | 2 |
| Handicap 5 | 6 | 2 |
| Against the computer, both sides | 6 | 3 |

So at handicap 3 and against the computer, a group of 3 sends nothing, each popped bubble more sends
one, and each fallen bubble one and a half. Letting bubbles fall is the better attack.

- The bar between the boards shows what is waiting: one symbol for 7 bubbles and another for 1. The
  left column is what player 1 will get.
- Nothing arrives while you wait. The bubbles come **after your next shot**, from below, up to 7 at
  a time. The rest stays for the shots after that. A half bubble also stays until it is a whole one.
- If nothing was waiting when you shot, what the other player sends during the flight comes one
  shot later. If at least one whole bubble was already waiting, it all comes together.
- Attacks do not cancel each other out.
- The bubbles can have any of the 8 colors, also those that are not on the boards against the
  first opponents. Lanes and colors are in
  [balls dropped from below](rng.md#balls-dropped-from-below).

### The ceiling

It comes down after a number of shots, and a new random row comes in at the top. As in the
[one-player rounds](rounds.md#game-level), that number is the colors on your board plus a number, counted
again at each drop. The game level in the options has no effect here.

| Handicap | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|
| Added to the colors | 5 | 4 | 3 | 2 | 0 |

| Opponent | 1-2 | 3-5 | 6-9 | 10 |
|---|---|---|---|---|
| Added to the colors, both sides | 5 | 4 | 3 | 2 |

### HURRY UP

If you do not shoot, the warning appears after a while, counts down from 5, and then the ball is shot.
The whole time is about 640 frames (almost 11 seconds). Between two players, a handicap makes it
shorter:

| Handicap | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|
| Frames less | 0 | 30 | 90 | 160 | 240 |

## Two players

Before a match, both players choose a handicap from 1 (easiest) to 5 (hardest). The first time it is 3
for both, and after a match it starts with what you had.

**Length of a match** (2P対戦 in the options): 1, 3 (the default), 5 or 7 rounds (`wMatchLength`).

- You need more than half of them: 1, 2, 3 or 4 wins. The match ends as soon as one player has them.
- Draws count as rounds. If nobody has enough wins after all rounds, there is one more, and it has
  the FINAL ROUND sign. After that one the match is over, even if it still has no winner.

The gems at the top are the rounds won in this match. TOTAL at the bottom is for all matches since
you chose the mode, and goes up to 99. After a match, a screen shows the wins (勝), losses (敗),
draws (分) and win rate (勝率) of both, counted in rounds. A draw lowers the win rate of both. スタート
is for another match, starting with the handicaps, and おしまい ends.

## Against the computer

- The joypad that chooses the mode is the one that plays. With joypad 1 you are Bub on the left, with
  joypad 2 Bob on the right.
- There are 10 opponents. To go on to the next one you need 2 wins, and a match has 3 rounds at most.
  The match length in the options has no effect.
- **Only the last round counts** if nobody has 2 wins after 3 rounds. Two draws and a win are enough, and
  so are a loss, a draw and a win. But after a win, a loss and a draw you are out, and also after a win,
  a draw and a loss.
- After a lost match you can continue (するぞ‼) against the same opponent, as often as you like. There is no
  password.
- After the tenth opponent comes an [ending](../assets/text.md#endings-credits-and-tutorial-text).

| | Opponent | Name | Colors | Not used |
|---|---|---|---|---|
| 1 | ぜんちゃん | Zen-chan | 5 | black, purple, white |
| 2 | まいた | Mighta | 6 | black, white |
| 3 | もんすた | Monsta | 6 | black, white |
| 4 | ぷるぷる | Pulpul | 7 | black |
| 5 | ばねぼう | Banebou | 7 | black |
| 6 | ひでごんす | Hidegons | 7 | black |
| 7 | いんべーだ | Invader | 8 | |
| 8 | どらんく | Drunk | 8 | |
| 9 | らすかる | Rascal | 8 | |
| 10 | すかる | Skel | 8 | |

The colors (`CpuColorMasks`) are for the board at the start and the rows that the ceiling brings.

The opponents differ in the colors, the ceiling, and how fast and how well they shoot. The
option 敵のつよさ (strength of the computer: weak, normal, strong) changes only the last two. The
numbers are in [computer player](computer-player.md#speed-and-mistakes). Attacks are the same for all.

## Records

After each round the game compares the result since the mode was chosen with the best one: more rounds won
is better, and with as many wins, fewer losses and draws. There is one record against the
computer and one for two players, where the better of the two counts. They are shown on the
records screen.

## In the code

| What | Where |
|---|---|
| mode, `wTwoBoards` = 2 | `ModeDispatch` (`main.asm`) |
| opponent, `wCpuLevel` = 1 to 10, in the slot of the computer's player | `ModeMenu`, `MoveCurtain` (`vs_menu.asm`) |
| rounds and the end of a match, `wWins`, `wStage` | `PlayGame` (`game_loop.asm`) |
| who has lost, `wRoundResult`: 1 player 1, 2 player 2, 3 both | `CheckBoardLost` (`bottom_check.asm`) |
| counting attacks, `wAttackNew`, `wAttackPending` | `TakePopAttackCost`, `AddFallAttack` (`drop_timer.asm`) |
| receiving them | `State00_Idle`, `State10_Attack` (`player_state.asm`) |
| wins, draws, TOTAL | `CountMatchResult` (`result_gfx.asm`) |
| handicaps, `wHandicap` = 1 to 5 | `HandicapScreen` (`handicap.asm`) |
| records | `UpdateRecords` (`score.asm`) |

Why only the last round counts against the computer: after the match, `VersusScreen` gets `wRoundResult`,
which is from that round, and not the wins.

## How it was checked

In Snes9x, the end of the match was tested with set results: 12 series against the computer, and 3 for each
length with two players. So were all ten opponents up to the ending, the times of HURRY UP, and when attacks
arrive. Attacks and the ceiling were tested with 1000 shots at every handicap and against every opponent.
The records come from reading the code.
