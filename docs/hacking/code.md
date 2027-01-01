# Code

The [ROM map](../internals/rom-map.md) says which file has what. Each module (`game`, `system`, `demo`,
`menu`, `data`) is one object file. `src/<module>/<module>_main.asm` includes its files in ROM order, so
the order matters.

## Names

- A number in a name, as in `Gfx_8ADFAD`, is the address in the original ROM. To rename
  something, replace it everywhere under `src`, `include`, `assets/ptr` and
  `tools/ptr_symbols.json`.
- `@scanLoop` and the like are local labels. In the main gameplay files they were
  named from what the code does. Elsewhere they were generated from the branches
  that reach them, so read those as a description of control flow:
  - `@loop`, `@countLoop`, `@wait`: the top of a loop.
  - `@ifX`: reached by branching when X is true.
  - `@skipIfX`: also reached by falling through, so X skips the lines above.
  - `@join`: several different paths meet here.
- `longa`, `shorta`, `longi`, `shorti`, `longai` and `shortai` are single
  `rep` / `sep` instructions that also set the assembler's register sizes.
- Hardware registers start with `h`, RAM variables with `w`.

## Moving code

Labels, branches, jump tables and most data references are symbolic, so code
can move. Some things to know first:

- [`unresolved-pointers.txt`](../internals/unresolved-pointers.txt) lists immediate values that are
  still plain numbers. Some are ROM pointers.
- Addresses inside the extracted data do not follow either. If code before them gets longer or
  shorter, the game reads the wrong place. These tables have such addresses, and there may be more:

  | File | Tables |
  |---|---|
  | `game/char_anim.asm` | `CharAnimTbl`, `ResultAnimTbl` |
  | `system/cpu_char.asm` | `OppFrameTbls`, `OppScripts`, `OppResultScripts` |
  | `system/oam.asm` | `SpriteSlotLists` |
  | `system/special_effect.asm` | `FireFrames`, `ThunderFrames` |
  | `system/tutorial.asm` | `TutorialShiftPtrs` |
  | `system/boss.asm` | `BossFrames` |
  | `demo/demo_script.asm` | `DemoInputPtrs`, `DemoBallPtrs` |
  | `menu/gfx_util.asm` | most of its lists and animations |
  | `menu/password.asm` | `GlyphTbl`, `MessageGroupTbl`, `MenuBoxTbl` |
  | `menu/text.asm` | `PortraitMapTbl` |
  | `menu/logo.asm` | `TitleBobAnim`, `TitleBubAnim` |
  | `menu/ending_scenes.asm` | `CongratulationsLists` |
  | `menu/sound_menu.asm` | `SoundMenuSeTbl`, `SoundMenuBgmTbl` |

- The safe way is to keep the size. Replace the old lines with a `jsl` to a new routine and fill the
  rest with `nop`. Put the routine after everything else in a bank, for example in a new file at
  the end of `system_main.asm`, where about 220 bytes are free. `round_music.asm` is made like that.
- Look at every screen after a change, not only at the one that you changed.
- A bank only has room to grow if it ends in `$ff` padding, which is trimmed
  during extraction. Otherwise the linker reports an overflow, and something
  has to move to another bank.
