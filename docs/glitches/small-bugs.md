# Small bugs

Bugs that a player does not notice, or hardly. Most of them came up while the game was translated to C for
the [PC port](https://github.com/IzumiHsieh/puzzle-bobble-pc), because a comparison with the original
stops at every byte that is different. Checked in LakeSnes with the original ROM, unless it says
something else.

Bugs with a page of their own: [the Dance glitch](dance.md), [the open bus bug](open-bus.md).
Others are where they belong: [HURRY UP in the demo](../gameplay/board.md#hurry-up),
[wild shots and special balls](../hacking/levels.md#wild-shots-and-special-balls),
[the digit 9 in best scores](../internals/engine.md).

## The ceiling of the demo with two players

`SetDropCountdown` (`drop_timer.asm`) adds a number for the handicap to the number of colors. In the demo the
handicap is 0. The two routines after it, `TakePopAttackCost` and `AddFallAttack`, know that and use 3 in
demos, but this one does not. So it reads from before the start of its table: the index is `$fffe`, which is
added to the long address `$80:ab97`, and the number comes from `$81:ab95`.

- Both boards start with 26255 shots until the ceiling comes down, so it cannot in that demo.
- HURRY UP at once in the same demo has the same cause.
- **Fix:** use 3 when `wDemoMode` is not 0, as the other two do. The demo has only 5 and 7 shots, so
  maybe nobody would see a difference (not checked).

## A wrong write after the boss

When Super Drunk is beaten, `State16_BossCheck` calls `BossClearUpdate` in every frame, and then writes 16 to
`wPlayerState,y`. But `BossClearUpdate` does not keep Y. While the bubbles around him pop and fall, Y comes
back as `$40` from `RedrawCell`, so the write goes to `$0892` (`wBallsToDrop`). After `FindFloating` it
is `$d500` once, and the write goes to the ROM.

- 23 wrong writes in the run that was checked, as player 1. Nothing reads the variable anymore, and the
  state is 16 already, so nothing happens.
- **Fix:** `ldy wPlayer` after the call.

## The arrow of the player who is not there

With one board, `wArrowTiles` of the other player stays 0. The transfers in vblank (`board_gfx.asm`) do not
look at that. So in every frame of the game, `$160` bytes from `$00:0000` go to the place of his arrow in
video memory: the direct page, the stack page and the first variables.

- VRAM `$60b0` in a game as player 1, and `$6000` as player 2. No sprite uses these tiles then, so nobody
  sees it.
- For a TAS it is a small window: video memory has a copy of these variables.

## A byte that nobody set

`ReloadSoundBank` (`sound_restart.asm`) sends command `$ff` to the sound program and sets only `$b0`.
`QueueSound` also takes `$b4` and `$b6`, so it sends what other routines left there. The command does
not need them.

## Carry between additions

`MoveEffectsDown` (`glint.asm`) moves six variables down with the board and clears the carry only before the
first one. If a position went over `$ffff`, the next variable would get 1 too much. Only from reading
the code: it did not happen in any test.
