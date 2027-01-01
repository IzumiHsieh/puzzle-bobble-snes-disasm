# Graphics

How to edit them is in [docs/hacking/graphics.md](../hacking/graphics.md).

## Graphics and palettes
- Screen setup is Mode 1. Compressed art (`DecompressGfx`) unpacks in 32-byte blocks: one
  4-bit tile, or two 2-bit tiles.
- Round backgrounds are a 2-bit layer: art at VRAM `$05e0`, a raw 32x28 tilemap (the game
  adds `$bb` to each nonzero entry, which gives the tile number) and 32 colors from color 0.
  Colors 28-31 are then replaced by `$82:9b63`, the same for all backgrounds.
- Tables at `$80:c55f`-`$80:c91f` (`round_bg.asm`) hold a one-board and a two-board pointer
  for each of 16 backgrounds. Background 12 is the gears (rounds 51-57), 15 is survival.
- Palettes are 15-bit words, red in the low bits. `wPalBuf` (`$061a`) is the shadow copy.
- Sprite palettes (colors 128-255): 0-3 at `$88:f7b9` on, 4 `$82:d37f`, 5 Bub `$82:d39f`,
  6 Bob `$83:fbde`, 7 `$82:d3bf`. On the Super Drunk stage 7 is not loaded, his own colors
  (`BossPal`) replace those of the other player, and background colors 64-79 come from `$88:f739`.
- The common sprite sheet (`$82:a634`) loads at VRAM `$6000`. Bub and Bob share frames
  (`CharFrameSprites`); only the palette differs.
- Opponents 0-10: `CharArtTbl` (`$85:bea7`) pairs compressed art with a 16-color palette.

`make rip` also draws pictures that are only to look at, in `assets/gfx`: `backgrounds` (the scenery),
`playfield` (scenery, box and launcher together, bubbles and arrow), `sprites` (the sheets in each
palette, and the assembled frames of Bub, Bob and the opponents) and `text`. The others are in gray.

## Moving backgrounds
The scenery moves in rounds 16-22, 51-57 and 93-99 (`BackgroundAnim`, `warning.asm`). No picture is
redrawn: only the vertical scroll position `wBgAnimStep` changes, which `PlayfieldVBlank` copies
into the HDMA tables for BG2 and BG3.

**Gears and chains** (rounds 51-57, style 2). The tilemap is 256 lines high and holds the same
scenery four times, 64 lines each, with the gears and chains a little further on in each. Every 10
frames the map jumps by 64 lines, so beams and walls seem to stand still while gears and chains
turn. A cycle takes 40 frames. At any moment the four rows of gears on the screen show four
different steps. After a clear, the game waits for step 0.

**Bubbles** (16-22) **and night sky** (93-99, both style 1). The scenery scrolls up. The speed
starts at almost 0, grows for 2048 frames (34 seconds) to 2 lines per frame, falls again for 2048,
and so on. After a clear it scrolls on at 2 lines per frame until it is back at position 0. That is
the wait listed under [Stage end](../gameplay/rounds.md#stage-end). The speed is a little off because of
[a bug](../glitches/open-bus.md).

## Sprites
- Shadow sprite memory: `wOamBuf` `$0112`-`$0311` (128 sprites, 4 bytes each), high
  table `$0312`-`$0331`. The RNG seed at `$0332` follows directly.
- **Slot allocator** (`src/system/oam.asm`), used for falling balls and effects:
  `SpriteSlotReset`, then write at `wSprOffset` and call `SpriteSlotSmall` or
  `SpriteSlotLarge`; `SpriteSlotFinish` hides what is left. Slots come in groups of 8
  from `SpriteSlotLists`: 80 sprites with one board, 64 with two, all below 100. It
  wraps at the end, so too many objects overwrite earlier sprites (some vanish) and
  nothing overflows (not checked).
- **Characters** (`char_anim.asm`) use fixed slots. A frame is 4 sprites from
  `CharFrameSprites`, sometimes 2 more from `CharExtraSprites`, each a position word and
  a tile/attribute word. Player 2 is mirrored.
- Launcher, held balls and glint also use fixed slots.
- **A popped bubble** leaves two things behind: the burst (`SpawnPop`, 16 frames) and the
  monster that was inside (`SpawnBallSprite`), which hops up and falls out of the board. Each
  color has its own monster with 4 pictures (`MonsterTiles`).
- **Two sets of drawing code.** `wAltSprites` is set when a round starts and never cleared in
  the game, so the falling balls, bursts, aim guide and low rows are always drawn by
  `sprite_alt.asm`, which uses the slot allocator. The older versions with fixed slots are
  still there (`DrawFallingBalls`, `DrawPops`, `DrawBoardSprites`), but only jump to the new ones
  (not checked).
- **The hurry warning** (`HurryScript`) starts after 300 frames without a shot, then counts
  down from 5 (about 310 more frames) and shoots. In a match between two players handicaps 2 to 5
  shorten the wait by 30, 90, 160 and 240 frames.

### Aim guide
- The game draws it with `DrawAimGuideAlt`, which takes its sprites from the slot allocator. It
  never shows more than 47 dots.
- The older version in `DrawAimGuide` is not used, and was not checked. It writes dots from sprite 0
  with its own index and no bounds check.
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
  art. Drawn with the gameplay sheet they show stray squares.
- Opponents have their own two frame tables (`$85:dda4`), with art at tile `$180`.
- Both builders write fixed sprite slots, so neither can overflow sprite memory (not checked).

The sprite code of the menus, endings, pause and the end of a round was not looked at closely.

## Playfield graphics
- **Screen split** (`SetupPlayfieldHdma`): lines 32-165 are in video mode 4. BG1 is a
  256-color picture of the board that the game draws itself in bank `$7f`, BG2 is the
  2-bit scenery. The rest of the screen is in mode 1.
- **Bubbles** (`BallTiles`, `$88:a8b9`): not tiles on a grid. `BlitBall` copies them into
  the picture. Each cell value 1-12 has 1536 bytes: four 24x16 images, shifted right by
  0, 2, 4 and 6 pixels. `BallMask` is shared by all of them. Values above 12 have no
  image, so they would draw unrelated data (not checked).
- **Super Drunk bubbles** are cell value 12. Only
  colors 64-79 change (`ObjPalBoss`, `UpdateBossBubbleColors`). A hit
  flashes for 5 frames, then shows the color for the new health: 9-12, 5-8, 1-4 or 0.
- **Super Drunk** (`boss.asm`) has 8 pictures made of sprites and 4 animations (`BossAnims`):
  - idle: two pictures, 16 frames each
  - attack, after 8 shots since the last one, or after every third hit: he waves his staff, and
    after 69 frames balls rise from below
  - hit: he shakes for 32 frames
  - beaten: he shakes for 96 frames, turns blue for 90, then flips upside down, jumps and
    falls off the screen. While he shakes, the 16 bubbles around him pop one by one, and
    the rest of the board falls
- Round 100 ends with a fade to white and then to black, 32 steps each (`UpdateWhiteFade`).
  Then the ending starts (the length is not checked).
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
  color itself is in `wCurBall` and `wNextBall`.
- **Wild shot**: also value 12, but drawn as a sprite (`BallSpriteTiles`, tiles `$166`,
  `$168` and `$16a`, sprite palette 2), changing every 8 frames. It never uses the board
  image of value 12.
- **Ceiling drop** (`ScrollBoardMap`): a row of bubbles is 12 lines high, but a tilemap only
  moves by 8. So the map moves down by 16 lines, and a scroll offset per tile column (mode 4)
  takes 4, 8 and 12 lines back. On every fourth drop the map stays and the offset goes back to 0.
- **Box**: the top bar and floor are 4-bit tiles (`BgHudTilesTbl`) placed by `BoxMapTbl`.
  The side pillars are 256-color tiles (`BgTiles1000Tbl`) placed by `PillarMapTbl`. The
  right one is mirrored in some rounds (bit 4 of `BackgroundStyleTbl`). Backgrounds 14 and 15 share
  the boxes of 11 and 5, and all others have their own.
- **Launcher wheel**: background tiles (`LauncherTiles`), 24 tilemap frames (`WheelMaps`).
  It repeats every 48 angle steps.
- **Arrow**: 11 sprites of 8x8 (`ArrowTiles`, `ArrowOffsetTbl`, `ArrowPosTbl`), one frame
  for each distance from the middle (0-60), mirrored for the other side.

The drawing code (`BlitBall` and the address math before it) is safe against odd
positions: both coordinates are masked to 8-pixel steps below 256, so writes stay inside
`$7f:0000-c1ff` (the canvas itself ends at `$8fff`) and the copy buffer at `$7f:c800-cc7f`.
The board (`$7f:d200`) and the code in RAM (`$7f:e800`) are out of reach. Tested with 400
calls at random positions.
