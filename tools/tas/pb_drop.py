#!/usr/bin/env python3
"""Predict the balls dropped from below (DropBallFromBelow, $80:A8BC).

  python3 pb_drop.py BOARD --seed S [--parity 0|1]                Super Drunk: 4 balls
  python3 pb_drop.py BOARD --seed S [--parity 0|1] --versus N     two-player attack

BOARD is the board that RECEIVES the balls: a 256-byte dump of $7F:D200 (player 2:
$7F:D300), or a text board as used by pb_solver.py.
--seed    $7E:0332 when the routine is first entered ($80:A8BC)
--parity  $7E:0856 (player 2: $0858)
--versus  the SENDER's pending attack count ($7E:08EE, player 2: $08F0)
--gap     RNG calls between one ball and the next, one value or a comma list.
          Default 2 for Super Drunk (vblank + the empty P2 glint) and 1 for
          two players. A glint pick on a board with balls adds one.
"""
import argparse

from pb_round import COLORS, rng
from pb_solver import load


def attack_size(pending):
    """Return (balls, ordered) for a two-player attack ($80:A50F)."""
    if pending >= 14:
        return 7, True                      # lanes 6..0, no random lane
    return pending // 2, False


def drop(board, seed, parity, count, ordered=False, no_black=False, gaps=(1,)):
    """Yield (lane, cell or None, color or None, seed afterwards) for each ball."""
    board = dict(board)
    used = set()
    for i in range(count):
        if i:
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
    a = ap.parse_args()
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
                 ordered, no_black, gaps)
    for i, (lane, cell, color, seed) in enumerate(balls, 1):
        print(f'{i:4}  {lane:4}  {str(cell or "full"):9}  '
              f'{COLORS[color-1] if color else "-":7}  0x{seed:04X}')


if __name__ == '__main__':
    main()
