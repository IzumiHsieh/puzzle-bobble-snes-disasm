#!/usr/bin/env python3
"""Generate a Puzzle Bobble (SNES, J) survival starting board from an RNG seed.

  python3 pb_survboard.py --seed S [--rows R] [--out board.bin] [--raw]

Survival mode fills the board with random rows at round init: LoadLevel sees
wSurvival set and jumps to FillRandomRows ($80D86F), which -- with wTwoBoards 0
and wDemoMode 0 -- rolls one cell at a time from cell $25 (37) down to 0, i.e.
five rows of 8+7+8+7+8 = 38 bubbles (random_rows.asm, the @oneBoard path).

Each cell is one RollColorFixedMask ($80DC81): it forces the colour mask to $FF
(all eight colours), advances the RNG once, and RollColor ($80DBCF) turns the
new seed into a colour:

    seed   = (5*seed + 1) & 0xFFFF            ; RngNext
    mix    = (byteswap(seed >> 1) ^ seed) >> 2
    colour = 8 - (mix % 8)                    ; 1..8

Cell Y is written to board byte offset (Y//15)*0x20 + (Y%15)*2 (table LevelCellOffset),
and the cells are rolled Y = 37, 36, ... 0, so the RNG is consumed in that order.

--seed is wRngSeed ($7E:0332) as read at round init, just before the board is
filled. Output is a 256-byte dump of wBoard ($7F:D200, player 1) that pb_scan,
pb_solver, pb_dance and the other tools read directly; --raw writes those bytes
to stdout, --out writes them to a file, and by default a colour grid is printed.
"""
import argparse, sys

NCOLS = 15                                               # board columns per 16-word row


def cell_offset(y):
    """Board byte offset for fill cell index Y (table LevelCellOffset / random_rows.asm)."""
    return (y // NCOLS) * 0x20 + (y % NCOLS) * 2


def row_cells(rows):
    """Number of fill cells for `rows` physical rows: 8, 7, 8, 7, ... summed."""
    return sum(8 if i % 2 == 0 else 7 for i in range(rows))


def generate(seed, cells):
    """Return a 256-byte wBoard image: `cells` bubbles rolled from `seed`.

    Rolls cell Y = cells-1 down to 0 (the ROM's order), one RngNext each.
    """
    board = bytearray(256)
    for y in range(cells - 1, -1, -1):
        seed = (5 * seed + 1) & 0xFFFF                   # RngNext
        hi = seed >> 1
        mix = ((((hi & 0xFF) << 8) | (hi >> 8)) ^ seed) >> 2   # byteswap, eor, >>2
        colour = 8 - (mix % 8)                           # mask $FF -> 8 colours
        board[cell_offset(y)] = colour                   # high byte stays 0
    return board


def grid(board, rows):
    """A staggered grid of colour indices 1..8 (. = empty): even rows 8 wide,
    odd rows 7 wide and indented, matching how the board sits on screen."""
    out, y = [], 0
    for r in range(rows):
        n = 8 if r % 2 == 0 else 7
        line = ' '.join(str(board[cell_offset(y + i)] or '.') for i in range(n))
        out.append(('' if r % 2 == 0 else '  ') + line)
        y += n
    return '\n'.join(out)


def main():
    num = lambda s: int(s, 0)
    ap = argparse.ArgumentParser()
    ap.add_argument('--seed', type=num, required=True,
                    help='wRngSeed ($0332) at round init, before the fill')
    ap.add_argument('--rows', type=int, default=5, help='physical rows to fill (default 5)')
    ap.add_argument('--out', help='write the 256-byte wBoard dump to this file')
    ap.add_argument('--raw', action='store_true', help='write the 256-byte dump to stdout')
    a = ap.parse_args()

    cells = row_cells(a.rows)
    board = generate(a.seed, cells)

    if a.raw:
        sys.stdout.buffer.write(bytes(board))
        return
    if a.out:
        open(a.out, 'wb').write(bytes(board))
    print(f'seed ${a.seed:04X}  {a.rows} rows  {cells} bubbles'
          + (f'  -> {a.out}' if a.out else ''))
    print(grid(board, a.rows))


if __name__ == '__main__':
    main()
