# Puzzle Bobble (J) Disassembly

A disassembly of the Super Famicom version of Puzzle Bobble that rebuilds the ROM, and tools to
change it: levels, graphics, text, music and sound.

The repository has the code only. Graphics, sound, levels and tables are extracted from your own
ROM, so no ROM data is distributed. Only the screenshots of the example hack show the game's art.
The layout follows <https://github.com/everything8215/ff6>.

## Where to Look

| You want to | Read |
|---|---|
| make a ROM hack | [`docs/hacking`](docs/hacking/README.md), and [an example](#hacks) |
| know how the game plays | [board and balls](docs/gameplay/board.md), [rounds and modes](docs/gameplay/rounds.md), [versus mode](docs/gameplay/versus.md), [random numbers](docs/gameplay/rng.md), [computer player](docs/gameplay/computer-player.md) |
| know how things are stored | [graphics](docs/assets/graphics.md), [text and endings](docs/assets/text.md), [sound](docs/assets/sound.md) |
| make a TAS | [scripts](tools/tas/README.md), [the Dance glitch and ACE](docs/glitches/dance.md), [its flood fills in detail](docs/glitches/flood-fills.md), [the open bus bug](docs/glitches/open-bus.md), [small bugs](docs/glitches/small-bugs.md) |
| read the code | [ROM map](docs/internals/rom-map.md), [engine](docs/internals/engine.md), [naming rules](docs/hacking/code.md) |
| see what the developers left behind | [hidden message, sound tests, debug code](docs/internals/leftovers.md) |

Nearly everything in `docs` was checked in an emulator, mostly Snes9x. What was not says *not
checked*. That nothing uses or calls something always comes from reading the code, because playing
cannot show it. Real hardware was not tested.

What was done and what comes next is in the [roadmap](docs/roadmap.md).

## Building

Install:

- GNU Make
- cc65 (`ca65` and `ld65`): <https://cc65.github.io>
- Python 3, without extra packages

On Windows, use WSL, MSYS2 or Cygwin.

Copy an unmodified Puzzle Bobble (J) ROM into `vanilla`, then:

| Command | Result |
|---|---|
| `make` | extracts the data the first time, then builds `build/rom/puzzle-bobble.sfc` |
| `make hack HACK=sunset` | builds the hack in `hacks/sunset` as `build/rom/sunset.sfc` |
| `make editor` | opens the [level editor](docs/hacking/levels.md#the-level-editor) in your web browser, for the original game and for hacks |
| `make verify` | compares the build with your ROM, byte for byte |
| `make rip` | extracts any missing data files again, keeps the ones you edited |
| `make progress` | counts what has no name yet and updates the numbers above |
| `make clean` | deletes `build` |
| `make distclean` | also deletes `assets`, including edited files |

Extraction first checks the ROM against a hash of each code region, and stops
with a list of the regions that differ if it is another version.

`build/rom` also gets a map, a label file and a `.dbg` file for debuggers.
`build/lst` has listings with the assembled bytes.

## Hacks

A ROM hack can have its own folder in `hacks`, with only the things that it changes. The original
game and the hacks are built from the same files and do not get in each other's way:

```
make                     the original game: build/rom/puzzle-bobble.sfc
make hack HACK=sunset    a hack:            build/rom/sunset.sfc
```

### Play the sunset hack

[![Rounds of the sunset hack, from evening to night](hacks/sunset/pictures/evening.gif)](hacks/sunset/README.md)

[**The sunset hack**](hacks/sunset/README.md) is Puzzle Bobble at the end of a summer day. The sun goes
down over 99 new levels, the night brings lanterns, snow and northern lights, and in round 100 it is
morning. It has new music, and even the arrow changes its colors with the scene. If you like
the original but want a quieter evening with it, give it a try!

**Just want to play?** You don't have to build anything. Download `sunset-hack.bps` from the
[releases page](https://github.com/IzumiHsieh/puzzle-bobble-snes-disasm/releases/latest) and
apply it to your own ROM with Floating IPS. [More about that](hacks/sunset/README.md#how-to-play-it).

It is also the example for the tools here. How to make your own hack is in
[a hack in its own folder](docs/hacking/own-folder.md).

## Folders

| Path | Contents |
|---|---|
| `src/game` | bank $80: main program and gameplay |
| `src/system` | bank $85: init, interrupts, sound, score, effects, CPU player |
| `src/demo` | bank $8C: demo playback, bonuses, boss clear |
| `src/menu` | bank $8F: title, menus, password, ending |
| `src/data` | the other banks, raw data |
| `include` | macros, hardware registers, RAM symbols, shared symbols |
| `cfg` | linker configuration |
| `tools` | extraction, conversion and compare scripts, and scripts for TASes |
| `docs` | documentation |
| `hacks` | ROM hacks, each in its own folder |
| `assets` | created by `make rip`: the files to edit, and pictures and sounds to look at or listen to |

## Progress

All code is disassembled, everything has a name, and the build is identical to the original ROM.

<!-- progress: written by "make progress" -->
**0 of 532 routines have no name yet** (100% named).

| Part | Contents | Routines | Unnamed | Named |
|---|---|---|---|---|
| `src/game` | gameplay | 222 | 0 | 100% |
| `src/system` | system, sound, computer player | 160 | 0 | 100% |
| `src/demo` | demos, bonuses | 19 | 0 | 100% |
| `src/menu` | title, menus, ending | 131 | 0 | 100% |

0 data labels have no name yet either.
<!-- /progress -->

`make progress` updates these numbers.
