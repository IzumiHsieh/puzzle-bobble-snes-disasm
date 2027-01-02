# Sound

To listen without an emulator, open the files in `build/sound/spc` with any SPC player. They are
there after an edit, with your music and samples. The original ones are in `assets/sound/spc`. An
ffmpeg that has libgme can convert them: `ffmpeg -i "35 title.spc" -t 60 title.mp3`.

How the sound chip and the driver work is in [docs/assets/sound.md](../assets/sound.md).

## Samples

The 19 samples are WAV files in `assets/sound/samples`. Replace or edit one and keep its name.
Uncompressed WAV files of any rate work. Stereo is mixed to mono.

`samples.txt`, in the same place, has a line for each sample:

```
# sample rate loop attack decay sustain fade
07      auto auto   15     7      7     0
```

- `rate`: write a lower number here (in Hz) to save memory without converting the file.
  The sound gets duller, but the pitch stays the same.
- `loop`: where the sound repeats from, for notes that are held. `auto` reads it from the
  WAV file, but many programs drop it when they save. Then write the position here.
- The other four set how the volume changes during a note. The file explains them.

Things to know:

- **Pitch:** the music plays the samples as instruments. A new sound is in tune if, at its
  own rate, it has the same pitch as the old file.
- **Memory:** all samples together can have about 36800 bytes in the sound chip, and the
  original ones leave 1261. 16 values of a WAV file take 9 bytes. So a longer sample needs
  a lower rate, or others have to be shorter. The build says how much is left. When that is
  used up, it also fills a separate piece of 1968 bytes as well as it can.
- `16_b` takes the place of `16` and `17` in some rounds (listed in `samples.txt`).
- `build/sound` gets a WAV file of every edited sample as it will sound in the game.
- Editing 04, 05, 06 or 08 changes their tone a little, even if you only change the volume.
  Their short loops change after the first pass, and the WAV file only has the first one.

## Music and effects

The 40 pieces are text files in `assets/sound/music`. 1 to 31 are effects, 32 to 40 music.

```
order 0 1 0 2
loop 1

pattern 0
track 0:
  tempo(120) instrument(3) len=24,gate=7,vel=15 c4 e4 g4 rest
  len=48 c5 tie
track 1:
  instrument(11) len=96 c3 rest
```

- `order` lists the patterns in the order they play. `loop` is the place in that list where
  it goes on after the end, counted from 0. Without it, the piece plays once.
- A pattern has up to 8 tracks, which play together. Line breaks and `|` mean nothing, and
  lines that start with `#` are comments.
- `len` is the length of the notes that follow: 24 is a quarter note. `gate` (0-7) is how
  much of it sounds, and `vel` (0-15) how loud it is. Both can be left out.
- Notes go from `c1` to `b6`, with `#` for sharps: `c#4`. `tie` makes the note before it
  longer.
- `instrument(7)` plays sample 07. `drum_base(10)` makes `drum0` play sample 10, `drum1`
  sample 11 and so on.
- `tempo` is in quarter notes per minute. The other commands are in
  [this table](../assets/sound.md#commands).
- `same as 1` uses another piece. To give that number its own music, replace the line.

Things to know:

- If a piece has several patterns or loops, give all tracks of a pattern the same length. The
  driver plays each track on its own, so they drift apart otherwise. The build warns.
- A track cannot pause for a pattern. Fill it with rests (or leave it out for the rest of the
  piece, if that does not loop).
- All pieces together can be about 16600 bytes, and the original ones leave 1566. Equal
  tracks are stored once, so short patterns with the same drums save a lot. The build says how much
  is left. This memory is separate from the
  one for samples.
- Effects (1 to 31) can only use tracks 0 to 3. While they sound, those replace tracks 7, 6, 5
  and 4 of the music, in that order. A long note there stays silent until the next one, so
  the melody is safer in tracks 0 to 3.
- Instruments 06 and 07 are a little flat. `fine_tune(49)` and `fine_tune(64)` correct that. 07 is the
  bass. With `transpose(7)`, a `c3` in the text sounds as C2.
- For more music than the game has, use a number that it never asks for: 1, 2, 13, 14, 19, 24 or 27 to
  31. `assets/sound/round_music.txt` says which music plays in which mode, and it can start another
  one in a later round, for example `51|31`.
- There is no echo: the chip has no memory left for it.
- Older versions of these tools wrote `assets/sound/sequences`. You can delete that folder.
