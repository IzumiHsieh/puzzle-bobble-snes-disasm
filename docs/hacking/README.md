# Making ROM hacks

Build the project once (see the [main README](../../README.md#building)). That creates `assets`,
with the files below. There are two ways to go on:

- **Quick:** edit the files in `assets`, run `make`, and play `build/rom/puzzle-bobble.sfc`.
- **In its own folder:** put what you change in `hacks/mine` and run `make hack HACK=mine`. The
  original game stays as it is, you can have several hacks, and git can track them. See
  [a hack in its own folder](own-folder.md).

## What to edit

| To change | Edit | Read |
|---|---|---|
| levels | `assets/levels/levels.json`, or run `make editor` | [levels](levels.md) |
| backgrounds, boxes, signs, bubbles, characters, colors | `assets/graphics` | [graphics](graphics.md) |
| menus, how-to-play screen, title, credits | `assets/text`, `assets/title`, `assets/credits` | [text](text.md) |
| music and sound effects | `assets/sound/music` | [sound](sound.md#music-and-effects) |
| sound samples | `assets/sound/samples` | [sound](sound.md#samples) |
| how the game works | `src` | [code](code.md) |

## What goes for all of them

- **Back up your files.** `assets` is not tracked by git, and `make distclean` deletes it. Folders
  in `hacks` are safe from that.
- Files that you do not change give the original data, byte for byte. `make verify` tells you
  whether the whole ROM is still the original.
- To get an original file back, delete it and run `make rip`. It only creates files that are missing.
- If something is not possible, the build stops and says why, with the file and the line or the
  place in the picture.
- Data that outgrows its place moves to unused space in the ROM. There is about 22 KB, most of it
  (15 KB) at the end of bank $8E, and all kinds of edits share it.
- `assets/gfx` and `assets/sound/spc` are only to look at and listen to. The build does not use
  changes there.
- `assets` is made from the original ROM, so do not publish it. Share your hack as a patch
  (IPS or BPS) against the original ROM. What can go on the internet from a folder in `hacks` is
  [here](own-folder.md#publishing).

## Known traps

- Rounds 12, 17 and 19 are also played by the demos of the title loop, with recorded buttons. If
  you change those levels, the demos play badly.
- The same happens if you change how the random numbers are used.
- Wild shots in levels with special balls need [a fix](levels.md#wild-shots-and-special-balls).
