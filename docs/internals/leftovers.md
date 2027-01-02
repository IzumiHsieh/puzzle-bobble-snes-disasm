# Copy protection and leftovers

## Copy protection

The first thing the game does after the hardware setup is `CheckCopier` (`$8f:f359`). The
cartridge has no save memory, but the copiers of the time usually did. If a byte at `$70:0000`
keeps what is written to it, the game shows a warning that the "game pak" is not designed for
the console, and stops until reset. To see it, set the save memory size in a copy of the ROM:
file offsets `$7fd6` = 2 and `$7fd8` = 3.

After the warning text comes `HiddenMessage` (`$8f:f460`), in romanized Japanese, which the game
never shows. The exact text (380 characters with the space at the end, then a 0):

```
Nee Chotto, doushite kopii nanka suruno? ROM ni kawatte oshioki yo!! Kono bunshow wo yomu towa, onushimo nakanaka waru yo noo. E? Kopii surunja nakattanda. Korya mata shitsurei shimashita. Yoikono minna, geemuno kopii nante yatcha damedayo! Geemuno kopii nante, waruiojisanno surukoto dakarane. Sorekara, kono geemuwo kattekudasatta kata, arigato gozaimasu. Korekaramo yoroshiku! 
```

In Japanese script (our reading):

> ねえ、ちょっと、どうしてコピーなんかするの？ ROMにかわっておしおきよ!!
> この文章を読むとは、おぬしもなかなかワルよのぉ。え？ コピーするんじゃなかったんだ。
> こりゃまた失礼しました。よい子のみんな、ゲームのコピーなんてやっちゃダメだよ！
> ゲームのコピーなんて、悪いおじさんのすることだからね。
> それから、このゲームを買ってくださった方、ありがとうございます。これからもよろしく！

Translation:

> Hey, wait a minute, why are you copying this? In the name of the ROM, I'll punish you!!
> If you're reading this, you must be quite a rascal yourself. Huh? You weren't going to copy it?
> Oh, I do beg your pardon. All you good children, you mustn't copy games! Copying games is
> something bad old men do. And to everyone who bought this game: thank you very much.
> We hope you'll keep supporting us!

"In the name of the ROM, I'll punish you" is a play on Sailor Moon's catchphrase, with ROM in
place of the moon. "You must be quite a rascal yourself" is a stock villain's line from
Japanese period dramas.

The rest of the bank is filled with a piece of text from the source of the sound data
(`LeftoverSourceText`). Bank `$8b` ends with another one.

## Leftover debug code

None of this is called:

- `CheckTaskStacks` (`$85:89c5`) checks a mark at the end of each task's stack. If one was
  overwritten, it writes `TASK_ERR` and the task number on the screen and stops the game. The
  marks themselves are still set at boot. It would not have noticed the Dance glitch (not checked): the
  private stacks start below the marks and grow away from them.
- `DrawSpriteGroup` (`$85:84fa`) draws a group of sprites, optionally mirrored.
- `CpuChooseBestScore` (`$85:fa02`) is another way for the computer player to choose its shot.
- `LoadStageSpritePal` (`$8c:faf0`) loads one of three extra palettes, chosen by round.
- `DrawBallCounters` (`$80:c022`) writes the ball count at the top of the screen.
- `CpuAddFalling` (`$85:fbcb`) counts the bubbles that a shot would drop. See [Computer
  player](../gameplay/computer-player.md#in-short).
- The sound tests are [below](#leftover-sound-tests).

## Leftover sound tests

There are two. Nothing calls either of them.

### The sound menu

`SoundMenu` (`$8b:f877`, `sound_menu.asm`) comes right after the sound data
of bank `$8b`: `Sound test  Ver.0.30`, `1994/09/16`. It is complete: if the
title screen is made to jump to it, it plays effects and music, stops them, and leaves. Up and down
choose the line, left and right the sound, any other button plays it. It gives the names that
the developers used. The meanings in the last column are our reading of them:

| Number (hex) | Name | Meaning |
|---|---|---|
| 03 | `Hassha` | shot |
| 04 | `Rimit over` | limit over |
| 05 | `Flame hit` | frame hit: the bubble hits the wall |
| 06 | `Shometu` | vanishing |
| 07 | `Rakka` | falling |
| 08 | `Ukiagari` | rising |
| 09 | `Furue` | shaking |
| 0a | `Tenjyo rakka` | the ceiling comes down |
| 0b, 0c | `Score1`, `Score2` | |
| 0e | `Rannyu` | a challenger joins |
| 0f, 10, 11 | `Ready`, `Go!`, `Out!` | |
| 12 | `Hearly count` | hurry countdown |
| 13 | `Continue count` | |
| 14 | `Coin` | the game plays it for pause |
| 15, 16, 17 | `Fire bubble`, `Thunder bubble`, `Water bubble` | |
| 19 | `Star` | |
| 1a | `Boss fall` | |
| 1b | `tenjo rakka type2` | the ceiling again. in the table, but the menu stops before it |
| 1c-1f | (no name) | the same |
| 20, 26 | `BGM1`, `Bgm2` | |
| 21, 22, 23 | `Clear`, `Game over`, `Title` | |
| 24 | `Continue(name?)` | |
| 25 | `Ending` | |
| 27 | `Boss bgm` | |
| 28 | `Kiroku ni cho-sen` | challenge the record: survival |

Its Bub and Bob pictures (`MenuBubTiles`, 4 KB) are not used by anything else.

The rest of bank `$8b` (`LeftoverSourceLines`) is not padding but **text**: 15 lines of assembler
source with the bytes for `$d3c8`-`$d43f`, where sequences are in audio RAM. They do not match the
sequences of the game.

### The older program

`UnusedSoundData` (`$85:8b73`) is a fifth stream that nothing uses. It has its own driver
(4520 bytes, 78 fewer than the final one) and much less music, so it is probably older.
Edited graphics that need more room replace it.

After it comes a small program that nothing calls (`sound_test.asm`):

- `SoundTest` (`$85:b711`) shows `PROGRAM Ver001`, `Tana-B & Magical SUGI chan` and
  `Aug.9,1994 TAITO CORPORATION`, and plays sequence 1 when Start is pressed.
- `SoundTestDump` (`$85:b6f5`) shows 128 bytes of audio RAM from `$ce00` in hex. That is
  where the unused stream puts its sequences; the final one puts them at `$cc00`.

Both still draw their text if the title screen is made to jump to them, but
`SoundTestDump` cannot return: it ends with a `plp` that has no `php`.
