# Presentation, assets and attract mode

Graphics, palettes, sprites, playfield tiles, text and fonts, endings and
credits, the title screen, and the sound engine. Split out of `findings.md`,
which keeps gameplay, mechanics, the demo/tutorial subsystem and the
glitch/ACE work. Same conventions: from static reading of the code unless
marked *checked*.

## Graphics and palettes
*Checked* in Snes9x for every one-player background: video memory, colors and sprite palettes are
as described, and the pictures made by `make rip` are the same as the screen outside the board.

- Screen setup is Mode 1. Compressed art (`DecompressGfx`) unpacks in 32-byte blocks: one
  4-bit tile, or two 2-bit tiles.
- Round backgrounds are a 2-bit layer: art at VRAM `$05e0`, a raw 32x28 tilemap (the game
  adds `$bb` to each nonzero entry, which gives the tile number) and 32 colors from color 0.
  Colors 28-31 are then replaced by `$82:9b63`, the same for all backgrounds.
- Tables at `$80:c55f`-`$80:c91f` (`round_bg.asm`) hold a one-board and a two-board pointer
  for each of 16 backgrounds. Background 12 is the gears (rounds 51-57), 15 is survival.
- Palettes are 15-bit words, red in the low bits. `wPalBuf` (`$061a`) is the shadow copy.
- `make rip` draws the one-board scenery to `assets/gfx/backgrounds`. The preview shows the
  scenery layer only, without the frame, HUD or sprites. Two-board art is labeled but not drawn.
- Sprite palettes (colors 128-255): 0-3 at `$88:f7b9` on, 4 `$82:d37f`, 5 Bub `$82:d39f`,
  6 Bob `$83:fbde`, 7 `$82:d3bf`. On the Super Drunk stage 7 is not loaded, his own colors
  (`BossPal`) replace those of the other player, and background colors 64-79 come from `$88:f739`.
- The common sprite sheet (`$82:a634`) loads at VRAM `$6000`. Bub and Bob share frames
  (`CharFrameSprites`); only the palette differs.
- Opponents 0-10: `CharArtTbl` (`$85:bea7`) pairs compressed art with a 16-color palette.
- `make rip` draws these to `assets/gfx/sprites`. Opponent frames are assembled too
  (`opponentNN_frames0/1.png`), and `common_palette*.png` shows the whole sheet in each palette.
- Still grayscale: other art (menus, title, endings).

## Moving backgrounds
The scenery moves in rounds 16-22, 51-57 and 93-99 (`BackgroundAnim`, `warning.asm`). No picture is
redrawn: only the vertical scroll position `wBgAnimStep` changes, which `PlayfieldVBlank` copies
into the HDMA tables for BG2 and BG3. *Checked* in Snes9x.

**Gears and chains** (rounds 51-57, style 2). The tilemap is 256 lines high and holds the same
scenery four times, 64 lines each, with the gears and chains a little further on in each. Every 10
frames the map jumps by 64 lines, so beams and walls seem to stand still while gears and chains
turn. A cycle takes 40 frames. At any moment the four rows of gears on the screen show four
different steps. After a clear, the game waits for step 0.

**Bubbles** (16-22) **and night sky** (93-99, both style 1). The scenery scrolls up. The speed
starts at almost 0, grows for 2048 frames (34 seconds) to 2 lines per frame, falls again for 2048,
and so on. After a clear it scrolls on at 2 lines per frame until it is back at position 0. That is
the wait listed in [`findings.md`](findings.md#stage-end).

### The open bus bug
The speed is computed with `and $7f00`, which reads memory at `$80:7f00`. `and #$7f00` was surely
meant. Nothing is mapped there, so the result is whatever was last on the data bus (open bus). That
is the `$7f` from the instruction itself, twice: `$7f7f`, which happens to work almost like the
right constant. The background gains about one line more in 500 frames.

| Emulator | Value | |
|---|---|---|
| bsnes | `$7f7f`, rarely something else | *checked* with a build that logs the read |
| ares, Mesen 2, Mednafen Faust, MiSTer core | the same expected | from their source |
| Snes9x | always `$7f7f` | *checked* |
| Snes9x 2002 and 2005 (handheld versions) | always `$7f7f` | from their source |
| ZSNES (current port to C) | 0 | from its source |

*Rarely something else*: HDMA sets the split screen on every line. If it runs between the last byte
of the instruction and the read, its last byte is what stays on the bus. In bsnes that
happened in 9 of 17498 frames (`$0707`, `$077f`, `$017f`). Snes9x does not do this for the kinds
of HDMA that the game uses.

What the value changes, as frames of waiting after a clear at a given time (computed with the
formula of the game, which was *checked* on 1680 frames):

| Cleared after | `$7f7f` | `$7f00` (meant) | 0 |
|---|---|---|---|
| 5 seconds (300 frames) | 107 | 107 | 128 |
| 10 seconds | 41 | 41 | 127 |
| 20 seconds | 34 | 35 | 126 |
| 30 seconds | 106 | 108 | 125 |

- With 0 the background practically stands still, and the wait is nearly always the longest one.
- One disturbed read costs at most 2 lines. In the first 30 seconds about 40% of them
  change the wait, by a frame or so. The RNG advances during the wait, so the next round
  then has other random balls.
- So a TAS of these rounds can lose sync between Snes9x and bsnes, although rarely.
- It cannot crash the game or damage anything: the value is used for this scroll only.

**Real hardware** was not tested. The console is known to keep the last value on the bus
([SNESdev wiki](https://snes.nesdev.org/wiki/Open_bus)), for about two frames, so `$7f7f` is
expected, with the same rare HDMA effect. A cartridge or flash cartridge can influence open bus.

## Sprites
- Shadow sprite memory: `wOamBuf` `$0112`-`$0311` (128 sprites, 4 bytes each), high
  table `$0312`-`$0331`. The RNG seed at `$0332` follows directly.
- **Slot allocator** (`src/system/oam.asm`), used for falling balls and effects:
  `SpriteSlotReset`, then write at `wSprOffset` and call `SpriteSlotSmall` or
  `SpriteSlotLarge`; `SpriteSlotFinish` hides what is left. Slots come in groups of 8
  from `SpriteSlotLists`: 80 sprites with one board, 64 with two, all below 100. It
  wraps at the end, so too many objects overwrite earlier sprites (some vanish) and
  nothing overflows.
- **Characters** (`char_anim.asm`) use fixed slots. A frame is 4 sprites from
  `CharFrameSprites`, sometimes 2 more from `CharExtraSprites`, each a position word and
  a tile/attribute word. Player 2 is mirrored.
- Launcher, held balls and glint also use fixed slots.
- **A popped bubble** leaves two things behind: the burst (`SpawnPop`, 16 frames, *checked*) and the
  monster that was inside (`SpawnBallSprite`), which hops up and falls out of the board. Each
  color has its own monster with 4 pictures (`MonsterTiles`).
- **Two sets of drawing code.** `wAltSprites` is set when a round starts and never cleared in
  the game, so the falling balls, bursts, aim guide and low rows are always drawn by
  `sprite_alt.asm`, which uses the slot allocator. The older versions with fixed slots are
  still there (`DrawFallingBalls`, `DrawPops`, `DrawBoardSprites`), but only jump to the new ones.
- **The hurry warning** (`HurryScript`) starts after 300 frames without a shot, then counts
  down from 5 (about 310 more frames) and shoots. In a match between two players handicaps 2 to 5
  shorten the wait by 30, 90, 160 and 240 frames. *Checked* in Snes9x.

### Aim guide
- The game draws it with `DrawAimGuideAlt`, which takes its sprites from the slot allocator. It
  never shows more than 47 dots (*checked* for every angle).
- The older version in `DrawAimGuide` is not used. It writes dots from sprite 0 with its own index
  and no bounds check.
- It then hides slots until the index equals `$c0` (48 sprites). At 49 dots or more the
  test is never met in time and the loop writes `$e000` through memory, seed included.
- With angles 4-124 the distance cutoff limits it to 47 dots too, so even there this would not
  be reachable.

### Character frames
- Each dragon or opponent is drawn as two layers, each with its own frame number and
  animation script (4 bytes per step: frame, duration; `$ffff` ends, other negative
  words jump).
- The result screen loads Bub art (`OppArt00`) to VRAM `$6500`, over tiles `$50`-`$8f`.
  Win frames (15-22, 43-57) and lose frames (13-14, 34-41) of `CharFrameSprites` are meant for that
  art (*checked*). Drawn
  with the gameplay sheet they show stray squares.
- Opponents have their own two frame tables (`$85:dda4`), with art at tile `$180`.
- Both builders write fixed sprite slots, so neither can overflow sprite memory.

Not checked closely: menu, ending, pause and other round-end sprite code.

## Playfield graphics
`make rip` draws these into `assets/gfx/playfield`.

- **Screen split** (`SetupPlayfieldHdma`): lines 32-165 are in video mode 4. BG1 is a
  256-color picture of the board that the game draws itself in bank `$7f`, BG2 is the
  2-bit scenery. The rest of the screen is in mode 1.
- **Bubbles** (`BallTiles`, `$88:a8b9`): not tiles on a grid. `BlitBall` copies them into
  the picture. Each cell value 1-12 has 1536 bytes: four 24x16 images, shifted right by
  0, 2, 4 and 6 pixels. `BallMask` is shared by all of them. Values above 12 have no
  image, so they would draw unrelated data.
- **Super Drunk bubbles** are cell value 12. Only
  colors 64-79 change (`ObjPalBoss`, `UpdateBossBubbleColors`). *Checked* in Snes9x: a hit
  flashes for 5 frames, then shows the color for the new health: 9-12, 5-8, 1-4 or 0.
- **Super Drunk** (`boss.asm`) has 8 pictures made of sprites and 4 animations (`BossAnims`).
  *Checked* in Snes9x:
  - idle: two pictures, 16 frames each
  - attack, after 8 shots since the last one, or after every third hit: he waves his staff, and after 69 frames
    balls rise from below
  - hit: he shakes for 32 frames
  - beaten: he shakes for 96 frames, turns blue for 90, then flips upside down, jumps and
    falls off the screen. While he shakes, the 16 bubbles around him pop one by one, and
    the rest of the board falls
- Round 100 ends with a fade to white and then to black, 32 steps each (`UpdateWhiteFade`).
  Then the ending starts.
- **Balls as sprites** (`BallSpriteTiles`, `$80:9e82`): one word per value, tile and palette.
  The colors are stored in pairs that share a palette: red/orange, yellow/green,
  blue/purple and white/black, at tiles `$108`-`$10e` and `$120`-`$126`.
- **Loaded and next ball** (`DrawHeldBalls`): two sprites next to each other, at a fixed
  place in `wOamBuf` (`HeldBallOamOffsets`). The low byte of their tile numbers is at:

  | | Loaded | Next |
  |---|---|---|
  | One board, player 1 | `$0214` | `$0218` |
  | One board, player 2 | `$021c` | `$0220` |
  | Two boards, player 1 | `$0194` | `$0198` |
  | Two boards, player 2 | `$019c` | `$01a0` |

  So `$0214`, known from RAM watching as the "current bubble color" (red 8, orange 10,
  yellow 12, green 14, blue 32, purple 34, white 36, black 38), is a tile number. The
  color itself is in `wCurBall` and `wNextBall`. *Checked* in Snes9x.
- **Wild shot**: also value 12, but drawn as a sprite (`BallSpriteTiles`, tiles `$166`,
  `$168` and `$16a`, sprite palette 2), changing every 8 frames. It never uses the board
  image of value 12. *Checked* in Snes9x.
- **Ceiling drop** (`ScrollBoardMap`): a row of bubbles is 12 lines high, but a tilemap only
  moves by 8. So the map moves down by 16 lines, and a scroll offset per tile column (mode 4)
  takes 4, 8 and 12 lines back. On every fourth drop the map stays and the offset goes back to 0.
  *Checked* in Snes9x.
- **Box**: the top bar and floor are 4-bit tiles (`BgHudTilesTbl`) placed by `BoxMapTbl`.
  The side pillars are 256-color tiles (`BgTiles1000Tbl`) placed by `PillarMapTbl`, mirrored
  for the right side. Each background has its own.
- **Launcher wheel**: background tiles (`LauncherTiles`), 24 tilemap frames (`WheelMaps`).
  It repeats every 48 angle steps (*checked*).
- **Arrow**: 11 sprites of 8x8 (`ArrowTiles`, `ArrowOffsetTbl`, `ArrowPosTbl`), one frame
  for each distance from the middle (0-60), mirrored for the other side. *Checked* in Snes9x.

The drawing code (`BlitBall` and the address math before it) is safe against odd
positions: both coordinates are masked to 8-pixel steps below 256, so writes stay inside
`$7f:0000-c1ff` (the canvas itself ends at `$8fff`) and the copy buffer at `$7f:c800-cc7f`.
The board (`$7f:d200`) and the code in RAM (`$7f:e800`) are out of reach. *Checked* with 400 calls
at random positions.

## Text and fonts
`make rip` draws these into `assets/gfx/text`, and writes an editable copy of
the text and font to `assets/text` that the build reads back (see the README).

- **Menus have no character codes for sentences.** Each message is a stored tilemap
  rectangle (`TextMaps`), listed in `MessageGroupTbl` and drawn by `DrawMessage`.
- **Menu font**: 2-bit tiles, `$89:d886`. The tutorial has its own set at `$82:da4e`.
- **Single characters** (password entry) go through `GlyphTbl` and `DrawGlyph`;
  numbers through `DigitGlyphTbl` and `DrawNumber`.
- **English text** (title screen, "THE END") is ASCII, drawn by `DrawAsciiString`.
- In-game HUD lettering is separate tile art (`ScoreTiles`), not this font. The signs are
  tilemaps (`SignTbl`, `SignMaps`) of their own 76 tiles (`SignTiles`), drawn into the scenery layer.

Password characters (code = row x 8 + column, as on the entry screen):

| Code | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
|---|---|---|---|---|---|---|---|---|
| `$00` | あ a | い i | う u | え e | お o | か ka | き ki | く ku |
| `$08` | け ke | こ ko | さ sa | し shi | す su | せ se | そ so | た ta |
| `$10` | ち chi | つ tsu | て te | と to | な na | に ni | ぬ nu | ね ne |
| `$18` | の no | は ha | ひ hi | ふ fu | へ he | ほ ho | ま ma | み mi |

Other values in the entry: `$20` blank circle. The cursor (`$04d8`) also has `$20` forward, `$21`
back, `$22` done and `$23` cancel.

*Checked* in Snes9x: 44 passwords made by `pb_password.py` loaded the right round and
total deaths.

## Endings, credits and tutorial text

Two endings share the credits (`ScrollCredits`):

- **Story** (`StoryEnding`): clearing round 100. Picture scenes (rectangles listed in
  `EndingPanels`), credits, "GOOD NIGHT", results.
- **Versus** (`VersusEnding`): beating the tenth computer opponent. Credits over a night
  sky. Then a house on a hill rises into view, its lights go out, and `TheEndText` appears.

"CONGRATULATIONS" and "GOOD NIGHT" are not stored as strings.

The story ending is a list of 9 scenes (*checked*, with their lengths). `$04d4` is the scene and `$04d2` the frame in it. The
credits scroll from scene 2 on.

| Scene | Routine | Frames | Contents |
|---|---|---|---|
| 0 | `FallScene` | 600 | Bub and Bob fall through bubbles onto the grass |
| 1 | `TreasureScene` | 1920 | a treasure chest, a book that comes down, CONGRATULATIONS |
| 2 | `PanelScene` | 840 | picture 0: Bub and Bob hold up the book |
| 3 | `LauncherScene` | 900 | Bub and Bob at the launcher, monsters floating down |
| 4 | `PanelScene` | 840 | picture 1 |
| 5 | `PanelScene` | 840 | picture 2 |
| 6 | `ParadeScene` | 960 | a parade of monsters, then Bub and Bob |
| 7 | `PanelScene` | 840 | picture 3: group photo |
| 8 | `BookScene` | 1200 | the book shuts on Bub, Bob and a monster, GOOD NIGHT |

**Credits script** (`CreditsScript`, `$8f:c10a`): 46 entries of four words, then the
strings (804 bytes together).

| Word | Meaning |
|---|---|
| position | tilemap offset in the new row (column x 2) |
| pointer | zero-terminated ASCII string, in the script's bank |
| attribute | `$3400` red, `$3800` yellow, `$3c00` white |
| rows | 8 pixel rows before the next entry; `$ffff` ends the script |

With 0 rows the next entry is on the same row and its position is added to this one.
The text scrolls 1 pixel every 4 frames. Only 31 of the 32 columns are erased. The
versus ending scrolls 151 rows, and a row is erased 32 rows after it is drawn, so the
last line has to be drawn by row 119 (the original: 113). *Checked* in Snes9x.

**English font**: `$8d:ed7d`, 2-bit ASCII from `$20`, drawn as tile `$180` + character by
`DrawAsciiString`. `@` is the copyright sign.

**How-to-play text**: Japanese, drawn like the menu messages, with its own font at
`$82:da4e`. It can be edited (see the README).

- `TutorialScript` (`$8c:f0fe`): pairs of message number and frames; 0 is blank; a
  negative number ends it.
- `TutorialMaps` (`$82:ee75`): the messages as tile rectangles, one after another.
  A map word's low 10 bits are the font tile + 1.
- `TutorialSizes`, `TutorialDims`, `TutorialRows` (`$85:ec50`): bytes, width and
  height, and screen row of each message.

**Tutorial.** The backgrounds and sprites are moved 64 pixels to the left to make room for
the window. It clears the board in 4 shots, then keeps firing straight up until it loses (*checked*).
The picture is an arcade lever and button, not a joypad. Titled あそび方, "how to play":

| No. | Text | Meaning |
|---|---|---|
| 1 | レバーで撃ち出す方向をきめて | Choose the direction with the lever |
| 2 | ボタンで発射だ! | Fire with the button! |
| 3 | 同じ色が3つ以上くっつくと消えるよ | 3 or more of a color together disappear |
| 4 | (ちょっとうれしいかな) | (That feels kind of nice) |
| 5 | 同時にたくさん消したり | Clear many at once |
| 6 | まとめて落とすと高得点!! | or drop a bunch for a high score!! |
| 7 | (もっとうれしいかも) | (That may feel even nicer) |
| 8 | 全てのバブルを消したら | Clear all the bubbles |
| 9 | ラウンドクリア!! | and the round is clear!! |
| 10 | しかし!バブルがラインを超えちゃうと・・・ | But if the bubbles cross the line... |
| 11 | (ががーん) | (Oh no) |
| 12 | ゲーム オーバー! | Game over! |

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
  marks themselves are still set at boot. It would not have noticed the Dance glitch: the
  private stacks start below the marks and grow away from them.
- `DrawSpriteGroup` (`$85:84fa`) draws a group of sprites, optionally mirrored.
- `CpuChooseBestScore` (`$85:fa02`) is another way for the computer player to choose its shot.
- `LoadStageSpritePal` (`$8c:faf0`) loads one of three extra palettes, chosen by round.
- `DrawBallCounters` (`$80:c022`) writes the ball count at the top of the screen.
- `CpuAddFalling` (`$85:fbcb`) counts the bubbles that a shot would drop. See `findings.md`.
- The sound tests are described under [Sound](#leftover-sound-tests).

## Attract demos

The attract loop replays three normal rounds -- 19, 17 and 12 -- as one-player
demos (`wDemoMode` 3/4/5), and the tutorial plays level entry 0. These use the
game's own level data with a scripted joypad stream timed to the original
layout, so editing one of those levels -- or anything that shifts ball colours
or the RNG -- desyncs its demo: the recorded aim no longer lands where it did.
The two-player demo (`wDemoMode` 2) uses its own embedded boards instead. The
full subsystem (input format, overrides, the unused recorder) is under
"Demos and tutorial" in [`findings.md`](findings.md#demos-and-tutorial).

## Title screen

- **Logo**: a 20x16 tilemap (`TitleLogoMap`, `$8e:9fb3`) on BG1 at column 6, row 3,
  over 245 4-bit tiles (`Gfx_8E83B6`). The loader adds palette 2
  (`TitleLogoPalette`, `$8e:a233`). The tiles end where the star tiles begin in
  video memory (`$0f60`).
- **English lines**: ASCII on BG3, drawn by `DrawAsciiString` at fixed offsets
  (row x 64 + column x 2). The prompt blinks by drawing spaces over it.
- The logo fades in from the hand-drawn intro of Bub and Bob, which has its own
  2-bit frames (`IntroMaps`, `$89:aacd`, and `IntroInMaps`, `$89:c0ad`).

## Sound

### Requests

`QueueSound` (`$85:b8bb`) takes three values from `$b0`, `$b4` and `$b6` and puts
them in an 8-entry queue (a request is dropped if the next entry is still in
use, *checked*). `UpdateSound` (`$85:b8ed`) sends one entry when the sound chip has
acknowledged the last one: `$b0` to `$2140`, `$b4` to `$2142`, `$b6` to `$2143`,
and a toggling bit to `$2141`. It also counts down a delayed effect
(`$0830` frames, effect `$0832`).

With `$b0` = 0, `$b4` is a slot and `$b6` a sequence number from 1 to 40
(0 stops the slot):

| Slot | Use in the game |
|---|---|
| 0 | music |
| 2 | pause: `$94` pauses and plays sequence 20, `$14` resumes |
| 9 | sound effects |

With `$b0` of `$f0` or more it is a command to the driver:

| `$b0` | Command (from the driver code) |
|---|---|
| `$ff` | reset to the boot loader, before loading another sample bank |
| `$fe` | receive an upload |
| `$fd`, `$fc` | set a flag from bit 0 (sent by the settings screens) |
| `$fb`, `$fa` | write, read audio RAM |
| `$f9`, `$f8` | write, read a DSP register |
| `$f4` | main volume: `$b4` left, `$b6` right, 0 to `$7f`. Sent at the start with `$7f` for both (*checked* by measuring the output) |
| `$f0`-`$f3` | fade slot 0-3: `$b4` is the duration, `$b6` the target |

### Data

`UploadSoundData` (`$85:8b10`) sends a stream of blocks (length, address, bytes),
ended by a zero length and a start address.

| Stream | ROM | Loaded | Contents |
|---|---|---|---|
| `SoundData1` | `$8b:8000` | at boot | driver, tables, sequences, first samples |
| `SoundData2` | `$8c:8000` | at boot | samples |
| `SoundData3` | `$8b:df58` | at boot | last samples, their instruments (bank A) |
| `SoundData4` | `$8c:e4b0` | per round | replaces bank A (bank B) |

`ReloadSoundBank` picks bank B in one-player rounds 3, 12, 16, 28, 33, 43, 49,
57, 68, 73, 78, 87, 93 and 98 (bit table `SoundBankBRounds`). *Checked* in Snes9x on all rounds.

### Leftover sound tests

There are two. Nothing calls either of them.

**The sound menu** (`SoundMenu`, `$8b:f877`, `sound_menu.asm`) comes right after the sound data
of bank `$8b`: `Sound test  Ver.0.30`, `1994/09/16`. It is complete. *Checked* in Snes9x by making
the title screen jump to it: it plays effects and music, stops them, and leaves. Up and down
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

The rest of bank `$8b` (`LeftoverSourceLines`) is not padding but **text**: 15 lines of assembler source with the bytes
for `$d3c8`-`$d43f`, where sequences are in audio RAM. They do not match the sequences of the game.

**The older program**

`UnusedSoundData` (`$85:8b73`) is a fifth stream that nothing uses. It has its own driver
(4520 bytes, 78 fewer than the final one) and much less music, so it is probably older.

After it comes a small program that nothing calls (`sound_test.asm`):

- `SoundTest` (`$85:b711`) shows `PROGRAM Ver001`, `Tana-B & Magical SUGI chan` and
  `Aug.9,1994 TAITO CORPORATION`, and plays sequence 1 when Start is pressed.
- `SoundTestDump` (`$85:b6f5`) shows 128 bytes of audio RAM from `$ce00` in hex. That is
  where the unused stream puts its sequences; the final one puts them at `$cc00`.

Both still draw their text if the title screen is made to jump to them, but
`SoundTestDump` cannot return: it ends with a `plp` that has no `php`.

| Audio RAM | Contents |
|---|---|
| `$1000` | driver (also its entry point) |
| `$2300`, `$cc00` | sequences |
| `$3000` | DSP pitch of 84 semitones |
| `$3200` | instruments: sample, ADSR1, ADSR2, GAIN, tune (16-bit, big-endian) |
| `$3400` | 40 sequence pointers |
| `$3c00` | sample directory (start, loop) |
| `$4000`-`$cacf` | BRR samples |

Nothing is loaded at `$3450`-`$3bff`, `$3c50`-`$3fff` and `$fb57`-`$feff`, and the driver does not
write there (*checked* in Snes9x during the attract mode and a game). Edited samples use the first two.

### Sequences

A sequence is a list of pattern addresses, ended by 0, or by `$00ff` and an
address to loop back to. A pattern is 8 track addresses (0 = unused). A track is
a byte stream:

| Byte | Meaning |
|---|---|
| `$00` | end of the track, go to the next pattern |
| `$01`-`$7f` | length in ticks of the following notes; an optional second byte below `$80` sets gate (bits 4-6) and volume (bits 0-3) |
| `$80`-`$c7` | note (C1 upwards) |
| `$c8`-`$db` | drum: instrument `drum_base` + n |
| `$e9`, `$ea` | tie, rest |
| `$e3`-`$ff` | commands, see below |

`tools/seq.py` converts sequences to text and back. The commands, with the names it uses. From the
driver code, and *checked* in Snes9x for tempo, pan, transpose and the order of patterns:

| Command | Meaning |
|---|---|
| `tempo(n)`, `tempo_fade(ticks, n)` | quarter notes (24 ticks) per minute |
| `master_volume(n)`, `master_fade(ticks, n)` | volume of the whole sequence, 0-255 |
| `transpose_all(n)` | semitones, for the whole sequence |
| `instrument(n)` | the entry at `$3200`, 0-17 |
| `volume(n)`, `volume_fade(ticks, n)` | volume of the track, 0-255 |
| `pan(n)`, `pan_fade(ticks, n)` | 0 right, 10 middle, 20 left |
| `transpose(n)`, `fine_tune(n)` | semitones, and 1/256 of a semitone upwards |
| `vibrato(delay, speed, depth)`, `vibrato_fade(n)`, `vibrato_off` | trembling pitch |
| `tremolo(delay, speed, depth)`, `tremolo_off` | trembling volume |
| `pitch_slide(delay, ticks, note)` | right after a note: slides to another one |
| `pitch_envelope_to(delay, ticks, n)`, `pitch_envelope_from(delay, ticks, n)`, `pitch_envelope_off` | every note slides by n semitones, away from its pitch or towards it |
| `drum_base(n)` | instrument of `drum0`. drums play like a `c4` |
| `echo...` | there, but the echo buffer has no size, and no sequence uses them |
| `sync` | counts up a variable of the driver. no sequence uses it |

`gate` picks the part of the length that sounds: 20, 40, 50, 60, 70, 80, 90 or 98%. `vel` picks one
of 16 volumes. Both tables are at `$3300`.

Each track goes through the list of patterns on its own. At the end of its data it goes to its next
pattern at once, whatever the others do. If it has no data there, it skips that pattern instead of
waiting, and two such patterns in a row end it (*checked* for one pattern).

An effect gets up to four voices, from the last one down: its tracks 0 to 3 replace tracks 7 to 4 of
the music while they sound (*checked* with a test tune that has a different note in each track).

### What the numbers are

From the places that request them, and *checked* in Snes9x for 3, 5-7, 9, 10, 12, 17, 20-23 and the
music of one player, Super Drunk and survival. Effects use slot 9 and music uses slot 0.

| Number | Used for |
|---|---|
| 3 | shooting (`State01_Aim`) |
| 4 | the line is crossed with two players (`LoseSequenceTwoPlayers`) |
| 5 | bouncing off a side wall (`State02_Flight`) |
| 6 | popping a group |
| 7 | balls fall |
| 8 | balls rise from below |
| 9 | ceiling shaking before it comes down (`warning.asm`) |
| 10 | ceiling coming down |
| 15, 16 | voice: "Ready" (round sign), "Go" (just before the first shot, and when balls rise from below) |
| 11, 12 | menus; also a moment after a pop (11) and after a fall (12) |
| 17 | losing |
| 18 | the hurry countdown |
| 20 | pause |
| 21, 22, 23 | fire, thunder, water |
| 25 | looping effect in the ending |
| 26 | Super Drunk falls (`boss.asm`) |
| 32 | music: one-player stages |
| 33 | stage clear |
| 34, 36 | continue and versus menu screens |
| 35 | title |
| 37 | ending |
| 38 | music: two players |
| 39 | music: Super Drunk |
| 40 | music: survival |
| 1, 2, 13, 14, 19, 24, 27-31 | nothing requests them |

1-3, 23-24 and 26-31 are identical sequences. 13 sets its volume to 0, so it is
silent.

A note's pitch is `pitch[note] * tune / 256`, so a sample has no rate of its own.
The WAV files use note 48.
