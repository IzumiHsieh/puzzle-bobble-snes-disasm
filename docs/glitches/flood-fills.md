# The flood fills

The code behind [the Dance glitch](dance.md), in full detail. `pb_scan.py` and
`pb_match.py` ([TAS scripts](../../tools/tas/README.md)) do the same as the first two, and gave the same
stack and the same `wBoardVisited` as the game.

## Three flood fills share one private stack

The board has three separate flood fills, each with its own copy of the
recursion -- they are not one shared routine with parameters:

| | Color mask scan | `CountMatchGroup` | `FindFloating` |
|---|---|---|---|
| recursive body | `MaskScanVisit` (`color_mask.asm`) | `MatchVisit` (`match.asm`) | `FloodAttached` (`floating.asm`) |
| starts from | row 11, below the board | the cell in `$B0` | 8 positions along the ceiling row |
| spreads through | empty cells | cells of the same value as `$B2` | any occupied cell |
| produces | color bitmask in `$B4` | group size in `$B4` (3+ pops) | see below |
| `wBoardVisited` first | cleared | cleared (`ClearVisited`) | filled with a copy of the board |
| can pause? | **yes** | no | no |

All three are the same hex-grid DFS: six neighbours per cell (left `pos-2`,
right `pos+2`, then the four diagonals at `pos±1` with `row±1`), each visited
by a real `jsr` to the body, so the recursion lives on the 65816 stack.

The mask scan only *recurses through* empty cells. When `MaskScanVisit` reaches
an occupied cell it ORs that ball's colour into `$B4` and returns without
pushing any neighbours -- a ball is a leaf: visited and harvested, never
expanded. A wall/border cell (negative `wBoard`) is a leaf too, with no colour
recorded. Only empty cells reach `@visitNeighbors` and push the six neighbour
frames, plus the two quirk nodes (raw `pos` = `$FFFF`/-1 or 15, which the
check sees as `pos+1` = 0 or 16) that expand without marking -- see
"Scan coordinates and edges" below. So the scan walks the open-space region and records the colour of
each ball on its boundary without passing *through* it; a ball fully enclosed
behind others of a different colour is never reached, which is why it never
shows up in the mask.

`FindFloating` uses `wBoardVisited` the other way round -- not as visited flags
but as a work copy of the board that is also the output. `FindFloating` copies
the whole board over `wBoardVisited` first, so every ball starts nonzero
("assumed floating") and every empty cell 0. Then `FloodAttached` floods from
the ceiling through occupied cells and, at each ball it reaches, writes 0 back:

```
        lda     .loword(wBoard),x
        beq     @done                   ; empty: can't flood through it, stop
        lda     .loword(wBoardVisited),x
        beq     @done                   ; already 0: stop (visited, or was empty)
        lda     #$0000
        sta     .loword(wBoardVisited),x ; reached from the ceiling -> clear it
```

Writing 0 does two jobs at once: it is the "already visited, don't recurse
again" guard (the second `beq` above), and it permanently records "this ball is
attached, i.e. *not* floating". When the flood finishes, the cells **still
nonzero** in `wBoardVisited` are exactly the balls it never reached --
disconnected from the ceiling, i.e. floating -- and the caller reads them
straight back (`player_state.asm`: `lda f:wBoardVisited,x ; still marked =
floating`). Seeding with the board is what makes the result self-contained:
the leftovers *are* the floating set, with no cross-referencing. Note the
polarity is opposite to the mask scan, where `wBoardVisited` starts cleared and
nonzero means "visited"; here nonzero means "not yet proven attached", and the
routine is a process of elimination. (The empty-cell `wBoard` check is partly
redundant with the `wBoardVisited` one at flood start, since an empty cell is 0
in both, but the two checks keep "stop at empty" and "stop if already cleared"
as separate meanings.)

All three switch the stack pointer onto the player's private page before they
start and restore the caller's on the way out:

```
        tsc
        sta     $b8                     ; save the caller's SP
        lda     f:MatchStackBase,x      ; $1BFF for P1, $13FF for P2
        tcs                             ; run on the private page
        ...
        lda     $b8
        tcs                             ; restore the caller's SP
```

Each recursive frame is **6 bytes**, lowest address (most recently pushed) to
highest: return address (`$01,s`), row (`$03,s`), pos (`$05,s`). A neighbour is
entered by pushing its pos then its row then `jsr`; the first call (from
`MaskScanStart`, `CountMatchGroup` or the ceiling loop) pushes pos then row the
same way. So a dump of the private page is a repeating `[retaddr][row][pos]`
pattern, one triple per pending level, innermost next to the live SP.

Frames are popped as each branch returns, so depth rises and falls during a
run; it does not only grow. Sharing the page is safe precisely because
`CountMatchGroup` and `FindFloating` finish in one call and leave nothing
behind. The mask scan is the exception: `MaskScanVisit` yields after 96 visits
(`$D8` budget) with its pending frames still on the page, to resume next frame
(see below). That is the only one of the three whose frames outlive the call,
and the only reason the page is ever occupied when another of the three starts.

Watching the depth on an emulator: the mask scan's saved SP lives at `$BA`
(direct page) while a resume is in flight, and the player state machine keeps
the per-player copy that survives between frames at `$089E` (P1) / `$08A0`
(P2) -- `State09_BoardScan` reloads `$BA` from it before each `MaskScanResume`
and stores it back after each yield. Depth in bytes is `MatchStackBase` minus
that SP (`$1BFF - SP` for P1, `$13FF - SP` for P2); the pending frames occupy
`SP+1` up to the base.

## Scan coordinates and edges

Each frame carries `(row, pos)`. `MaskScanVisit` turns them into a board word
offset with

```
        lda     $03,s           ; row
        asl a  asl a  asl a  asl a   ; row * 16
        ora     $05,s           ; | pos
        ora     $b0             ; | player page ($0000 P1, $0100 P2)
        and     #$01fe          ; keep bits 1-8, drop bit 0 (parity)
```

so the word is `((row << 4) | pos | page) & $1FE`. The page is 16 bytes (8
words) per row; `$b0` is the per-player board stride. Dropping bit 0 is the
hex-grid trick: `pos` and `pos±1` fold onto the same word, so `pos` is not a
plain column -- it steps by **2** between same-row neighbours and by **1** on
the diagonals, and even/odd `pos` are the two staggered hex rows.

`pos` is bounds-checked on `pos+1` (hence the "incremented pos" in the notes):

| `pos` | `pos+1` | outcome |
|---|---|---|
| ≤ −2 | negative | **stop** (`MaskScanStop`, bare `rts`) |
| −1 (`$FFFF`) | 0 | **quirk**: expand without marking |
| 0 … 14 | 1 … 15 | normal: mark, read `wBoard`, maybe recurse |
| 15 | 16 | **quirk**: expand without marking |
| ≥ 16 | > 16 | **stop** |

`row` is checked directly: `bmi` stops `row` < 0, `cmp #$000e`/`bcs` stops
`row` ≥ 14, so rows 0-13 proceed.

So the edges are not clamped per-direction; they fall out of these two tests
applied to every cell. There is a **hard wall** at `row ∉ [0,13]` and
`pos ∉ [−1,15]`, and a **permeable one-column seam** at `pos` −1 and 15 -- the
phantom edge columns the stagger creates (the 8th cell on a 7-wide odd row, and
the mirror below column 0), where no real ball sits. A seam cell jumps straight
to `@visitNeighbors`, skipping the `wBoardVisited` mark, the `wBoard` read and
any colour harvest: the flood passes through it to stay connected along the
edge. It carries no visited mark, but that alone does not make it grow without
bound: a seam cell is reachable from only three in-range cells -- its same-row
neighbour and the two diagonals (`(−1,r)` from `(1,r)`, `(0,r−1)`, `(0,r+1)`;
`(15,r)` from `(13,r)`, `(14,r−1)`, `(14,r+1)`) -- and those are ordinary cells
that do get marked. So on a static board a seam cell is entered at most three
times and then its parents stop feeding it; the seam adds a bounded handful of
frames, not unbounded depth. The growth in [the Dance glitch](dance.md#the-dance-glitch) comes
from the real cells losing their marks, not from the seam.

`@visitNeighbors` pushes the six hex neighbours, each as `(pos', row')` then a
`jsr`, and each child re-runs the whole gauntlet above. This table is in visit
order -- the code recurses into them top to bottom:

| neighbour | `(pos, row)` |
|---|---|
| left | `(pos−2, row)` |
| right | `(pos+2, row)` |
| up-left | `(pos−1, row−1)` |
| up-right | `(pos+1, row−1)` |
| down-left | `(pos−1, row+1)` |
| down-right | `(pos+1, row+1)` |

`MatchVisit` and `FloodAttached` use the identical offsets in the identical
order and the identical index math; they differ only in the
`wBoard`/`wBoardVisited` test in the middle (see the table above).

All six offsets preserve `(pos + row) mod 2`: the `±2` horizontal moves keep it,
and each diagonal changes `pos` and `row` by 1 apiece, so their sum's parity is
unchanged. The flood therefore never leaves the lattice it starts on -- cells of
one `(pos+row)` parity never reach the other. That is why the seed is
parity-dependent. `MaskScanStart` fixes the seed row at 11 but derives its pos
from the board parity:

```
        lda     #$000b          ; row = 11
        lda     wRowParity,x
        eor     $be
        and     #$0001
        sta     $bc             ; pos = (wRowParity ^ 11) & 1
```

The `and` keeps only bit 0, so **the seed's pos can only be 0 or 1**: 1 when `wRowParity` is 0, and 0
when it is 1. The scan therefore always starts at the left end of row 11, never in the middle or under
the launcher. Both values even give the same word, `$00b0` (`$01b0` for player 2), because the index
drops bit 0. What differs is the pos that the six neighbours are counted from.

That lands the seed in the `(pos+row) ≡ wRowParity` class -- the lattice the real
cells occupy (their pos parity is the same `(wRowParity ^ row) & 1`). `wRowParity`
flips every time the ceiling drops a row and the stagger shifts, and the seed
flips with it, so the scan always walks the real-cell lattice rather than the
phantom half-cell positions between them.

The 96-visit budget (`$D8`) is charged at the very top of `MaskScanVisit`,
before any of the bounds tests, so **every call costs one unit the moment it is
entered** -- an out-of-bounds cell, a quirk cell, an already-visited cell, an
empty cell and an occupied cell all consume a unit alike; the counter measures
call attempts, not cells usefully reached. The only call that does not spend a
unit is the one that finds the budget already full, which yields instead.

Counting exactly: `$D8` resets to 0, and a call runs its body only while the
incremented value stays below 96, so the calls that set `$D8` to 1..95 execute
and the 96th call yields -- **95 visits per frame**, on every frame but the last
(which finishes early). In 250 scans it took 4 to 10 frames. This bounds *calls*,
not stack growth. The stack rises on
a descent and falls on every `rts`, so the depth parked at a yield is just the
DFS depth of that 96th cell; what the parked stack gains from one frame to the
next is `depth(this yield) − depth(last yield)`, set by how those 95 visits split
between descending and backtracking -- board- and reflood-dependent, not `95/6`.
