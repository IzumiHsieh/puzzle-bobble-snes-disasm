#!/usr/bin/env python3
"""Predict the balls dropped from below (DropBallFromBelow, $80:A8BC).

  python3 pb_drop.py BOARD --seed S [--parity 0|1]                Super Drunk: 4 balls
  python3 pb_drop.py BOARD --seed S [--parity 0|1] --versus N     two-player attack

For Super Drunk, give the glint state and every gap is computed exactly:

  python3 pb_drop.py BOARD --seed S --glint SPOT,TIMER,STEP    ($7E:09E0, 09D8, 09D4)

BOARD is the board that RECEIVES the balls: a 256-byte dump of $7F:D200 (player 2:
$7F:D300), or a text board as used by pb_solver.py.
--seed    $7E:0332 when the routine is first entered ($80:A8BC). That is the value
          after that frame's vblank call: one call after the previous frame's end.
--parity  $7E:0856 (player 2: $0858)
--versus  the SENDER's pending attack count ($7E:08EE, player 2: $08F0)
--glint   Super Drunk only, read when the routine is first entered. The three
          gaps then follow from player 1's glint, instead of --gap.
--gap     RNG calls between one ball and the next, one value or a comma list.
          Default 2 for Super Drunk (vblank + the empty P2 glint) and 1 for
          two players. A glint pick on a board with balls adds one, so with two
          players the default is right in fewer than half of the attacks.
"""
import argparse

from pb_rng import Glint
from pb_round import COLORS, rng
from pb_solver import load


def attack_size(pending):
    """Return (balls, ordered) for a two-player attack ($80:A50F)."""
    if pending >= 14:
        return 7, True                      # lanes 6..0, no random lane
    return pending // 2, False


def glint_between(spot, timer, step):
    """What runs after a ball in Super Drunk: both glints, then the next vblank."""
    glint = Glint(spot & 0xFF, timer, step)

    def between(board, seed):
        cells = {16*r + (h & ~1) for (r, h), value in board.items() if value}
        seed, _ = glint.update(cells, seed)
        return rng(rng(seed))                   # player 2 (empty) picks, then vblank
    return between


def drop(board, seed, parity, count, ordered=False, no_black=False, gaps=(1,),
         between=None):
    """Yield (lane, cell or None, color or None, seed afterwards) for each ball."""
    board = dict(board)
    used = set()
    for i in range(count):
        if i and between:
            seed = between(board, seed)
        elif i:
            for _ in range(gaps[min(i, len(gaps)) - 1]):
                seed = rng(seed)
        if ordered:
            lane = count - 1 - i
        else:
            lane = max((seed >> 2 & 7) - 1, 0)
            while lane in used:
                lane = (lane + 1) % 7
            used.add(lane)
        # a lane zigzags between half-positions 2*lane+1 and 2*lane+2.
        # climb from row 11 while the cells are empty
        cell = None
        for row in range(11, -1, -1):
            here = (row, 2*lane + (1 if (row ^ parity) & 1 else 2))
            if board.get(here):
                break
            cell = here
        color = None
        if cell:                            # no RNG call if the lane is full
            while True:
                seed = rng(seed)
                color = (seed & 7) + 1
                if not (no_black and color == 1):
                    break
            board[cell] = color
        yield lane, cell, color, seed


def main():
    num = lambda s: int(s, 0)
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('board')
    ap.add_argument('--seed', type=num, required=True)
    ap.add_argument('--parity', type=int, choices=(0, 1), default=0)
    ap.add_argument('--versus', type=num, metavar='N')
    ap.add_argument('--gap', type=lambda s: [int(x) for x in s.split(',')])
    ap.add_argument('--glint', type=lambda s: [num(x) for x in s.split(',')],
                    metavar='SPOT,TIMER,STEP')
    a = ap.parse_args()
    if a.glint and (a.versus is not None or a.gap or len(a.glint) != 3):
        ap.error('--glint takes three values and works only for Super Drunk, without --gap')
    between = glint_between(*a.glint) if a.glint else None
    if a.versus is None:
        count, ordered, no_black, gaps = 4, False, True, a.gap or [2]
    else:
        count, ordered = attack_size(a.versus)
        no_black, gaps = False, a.gap or [1]
    if not count:
        print('no balls')
        return
    print('ball  lane  (row,pos)  color    seed after')
    balls = drop(load(a.board, a.parity), a.seed & 0xFFFF, a.parity, count,
                 ordered, no_black, gaps, between)
    for i, (lane, cell, color, seed) in enumerate(balls, 1):
        print(f'{i:4}  {lane:4}  {str(cell or "full"):9}  '
              f'{COLORS[color-1] if color else "-":7}  0x{seed:04X}')


if __name__ == '__main__':
    main()
