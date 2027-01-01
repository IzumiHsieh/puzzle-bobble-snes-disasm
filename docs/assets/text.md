# Text, endings and title screen

How to edit them is in [docs/hacking/text.md](../hacking/text.md).

## Text and fonts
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
back, `$22` done and `$23` cancel (not checked).

## Endings, credits and tutorial text

Two endings share the credits (`ScrollCredits`):

- **Story** (`StoryEnding`): clearing round 100. Picture scenes (rectangles listed in
  `EndingPanels`), credits, "GOOD NIGHT", results.
- **Versus** (`VersusEnding`): beating the tenth computer opponent. Credits over a night
  sky. Then a house on a hill rises into view, its lights go out, and `TheEndText` appears.

"CONGRATULATIONS" and "GOOD NIGHT" are not stored as strings.

The story ending is a list of 9 scenes. `$04d4` is the scene and `$04d2` the frame in it. The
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
last line has to be drawn by row 119 (the original: 113).

**English font**: `$8d:ed7d`, 2-bit ASCII from `$20`, drawn as tile `$180` + character by
`DrawAsciiString`. `@` is the copyright sign.

**How-to-play text**: Japanese, drawn like the menu messages, with its own font at
`$82:da4e`.

- `TutorialScript` (`$8c:f0fe`): pairs of message number and frames; 0 is blank; a
  negative number ends it.
- `TutorialMaps` (`$82:ee75`): the messages as tile rectangles, one after another.
  A map word's low 10 bits are the font tile + 1.
- `TutorialSizes`, `TutorialDims`, `TutorialRows` (`$85:ec50`): bytes, width and
  height, and screen row of each message.

**Tutorial.** The backgrounds and sprites are moved 64 pixels to the left to make room for
the window. It clears the board in 4 shots, then keeps firing straight up until it loses.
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

## Title screen

- **Logo**: a 20x16 tilemap (`TitleLogoMap`, `$8e:9fb3`) on BG1 at column 6, row 3,
  over 245 4-bit tiles (`Gfx_8E83B6`). The loader adds palette 2
  (`TitleLogoPalette`, `$8e:a233`). The tiles end where the star tiles begin in
  video memory (`$0f60`).
- **Background**: two tilemaps of 32x32 (`TitleStarMaps`, `$8a:e09f`) on BG2, shown in turn for 16
  frames each, over 11 tiles (`Gfx_8ADFAD`) with palettes 4 and 5 (`TitleStarPals`, `$8a:f09f`). It moves
  one pixel per frame, down and to the left. Video memory from `$1010` to `$1fff` is free on this
  screen, so an edited background has room for 266 tiles.
- **English lines**: ASCII on BG3, drawn by `DrawAsciiString` at fixed offsets
  (row x 64 + column x 2). The prompt blinks by drawing spaces over it.
- The logo fades in from the hand-drawn intro of Bub and Bob, which has its own
  2-bit frames (`IntroMaps`, `$89:aacd`, and `IntroInMaps`, `$89:c0ad`).
