# A hack in its own folder

A hack can have its own folder in `hacks`, with only the things that it changes. The original game
and any number of hacks can then be built from the same copy of this project, without moving files
around. [`hacks/sunset`](../../hacks/sunset/README.md) is an example.

```
make hack HACK=sunset
```

builds `build/rom/sunset.sfc`. To start your own, make a folder, for example `hacks/mine`. Use
letters, digits, `-` and `_` in the name.

## What goes in

All of these are optional. They have the same names and places as in the project:

| In `hacks/mine` | What happens with it |
|---|---|
| `levels.json` | its levels replace the original ones. Only put in the ones that you change |
| `assets/...` | the files replace the extracted ones, for example `assets/graphics/bubbles.png` |
| `src/...`, `include/...`, `cfg/...`, `tools/...` | the files replace those of the project, or are added |
| `hack.py` | a script that changes the extracted assets, see below |

- For levels, run `make editor HACK=mine`. It makes `levels.json` for you.
- To change a picture, music or text, copy the file from `assets` to the same place in
  `hacks/mine/assets` and edit the copy. What the files are is in the
  [other pages](README.md#what-to-edit).
- `assets/levels/levels.json` also works, but it has to have all levels.

## What the build does

`make hack` makes a copy of the project in `build/hacks/mine`, with the original data and the files of
the hack, and builds it. If nothing has changed since the last time, it uses that copy again. So
do not edit anything there, it gets lost with the next change.

- Your `assets` folder is not used and not changed. What you edit there is for `make` only.
- The ROM in `vanilla` is needed each time.
- Changes in `src` of the project are in every hack too, unless it has its own version of the file.
- `make clean` deletes the copy and the ROMs in `build`. It never touches `hacks`.

## Scripts

If there is a `hack.py`, it runs in the copy after the extraction, before the files in
`hacks/mine/assets` are added. There, `assets` has the original data, and the script can change
it. It can import everything in `tools`.

That is the way to change original art, for example its colors: the script has only your changes,
and not the art itself.

## Changing the code

Do not edit `src` itself for a hack: that is the original game, and every hack starts from it. Copy
the file to the same place in your folder and edit the copy:

```
mkdir -p hacks/mine/src/game
cp src/game/game_loop.asm hacks/mine/src/game/
make hack HACK=mine
```

Only your hack gets the change. `make` and `make verify` still build the original game, and other
hacks do not see it. If you already edited `src`, move the file to your folder and run
`git checkout src`.

- First look if an asset file already has what you need. `assets/title/title.txt` can stop the
  background of the title, and `assets/sound/round_music.txt` can change the music in later
  rounds.
- The copy does not get later changes of the project to the same file. Compare them after an
  update.
- If code gets longer or shorter, everything behind it moves, and some tables do not follow. So
  read [moving code](code.md#moving-code) first.

## Publishing

Everything in `assets` comes from the original ROM. So a file that you copied from there and
edited still has original data in it. Before you put your folder on the internet:

- new pictures, music and levels that you made yourself are fine as files
- use a script for changes to original art
- use `hacks/mine/levels.json` for levels. The editor leaves the original ones out

To share the finished game, make a patch (IPS or BPS) against the original ROM.
