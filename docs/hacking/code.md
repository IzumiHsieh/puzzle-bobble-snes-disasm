# Code

The [ROM map](../internals/rom-map.md) says which file has what. Each module (`game`, `system`, `demo`,
`menu`, `data`) is one object file. `src/<module>/<module>_main.asm` includes its files in ROM order, so
the order matters.

## Names

- A number in a name, as in `Gfx_8ADFAD`, is the address in the original ROM. To rename
  something, replace it everywhere under `src`, `include`, `assets/ptr`,
  `tools/ptr_symbols.json` and `tools/rip_list.json`.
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

Code can get longer or shorter. Everything that points to code or data in the code banks (`game`,
`system`, `demo`, `menu`) is a label, so it follows. To test this, every source file was moved to
another address, and the pictures were compared with the original in Snes9x with the same buttons: the title
loop, menus, all modes, both endings, and a whole game of the sunset hack. All were the same,
except for the demo below.

- Tables with addresses are in `assets/ptr`. The extraction writes them with labels, from the list
  in `tools/rip_list.json` (type `table`).
- If you write a new table, use `.addr` or `.faraddr` with labels, not numbers.
- Immediate values from `$8000` up that are still numbers are no ROM addresses. They are
  positions, tiles, or addresses in video memory and RAM.
- Data in the other banks was not moved in the test.
- In the demo with two players, HURRY UP can come later or not at all after a change. The
  [original reads outside of a table](../gameplay/board.md#hurry-up) there. Real games are not affected.
- A bank only has room to grow if it ends in `$ff` padding, which is trimmed
  during extraction. Otherwise the linker reports an overflow, and something
  has to move to another bank.
- Bank `$8f` (`menu`) is full. To make room, delete `LeftoverSourceText` in `copy_protection.asm`: 2595
  bytes of the developers' source code that nothing uses.
