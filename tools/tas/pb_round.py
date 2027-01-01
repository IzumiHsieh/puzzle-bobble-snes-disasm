#!/usr/bin/env python3
"""Predict a Puzzle Bobble (SNES, J) 1P round start from an RNG seed.

  python3 pb_round.py LEVELS.json ROUND SEED [--board out.txt]

LEVELS.json is made from your ROM by pb_levels.py (or is assets/levels/levels.json).
SEED is the 16-bit value at $7E:0332 just BEFORE the level is loaded (0x... for hex).
--board writes the layout in pb_solver.py's text format (parity 0).
"""
import argparse, json

COLORS = 'black red yellow green purple orange blue white'.split()
SPECIAL = {'F': 0x9, 'W': 0xB, 'T': 0xA, 'S': 0xC}       # board values of specials
# 68 cells in load order: rows of 8 and 7 half-ball positions
CELLS = [(r, h) for r in range(9) for h in range(r % 2, 15, 2)]

def rng(seed):
    return (5*seed + 1) & 0xFFFF

def roll(seed, mask):                                     # $80:DBCF
    mask = mask or 0xFF
    colors = [c for c in range(8, 0, -1) if mask & (1 << (8-c))]
    v = seed >> 1
    v = ((v << 8) | (v >> 8)) & 0xFFFF
    return colors[((v ^ seed) >> 2) % len(colors)]

def reachable_mask(board):                                # $80:D689, parity 0
    mask, seen, todo = 0, set(), [(11, 1)]
    while todo:
        r, h = cell = todo.pop()
        # the scan also passes through one column outside each wall
        if cell in seen or not (0 <= r < 14 and -1 <= h <= 15):
            continue
        seen.add(cell)
        v = board.get(cell)
        if v is None:
            todo += [(r, h-2), (r, h+2), (r-1, h-1), (r-1, h+1), (r+1, h-1), (r+1, h+1)]
        elif v <= 8:
            mask |= 1 << (8-v)
    return mask

def predict(levels, rnd, seed):
    level = levels[str(rnd)]
    level_mask = sum(0x80 >> COLORS.index(c) for c in level['colors'])
    board = {}
    for r, h in CELLS:                                    # the game's load order
        ch = level['rows'][r][h:h+1]
        if ch == '?':
            seed = rng(seed)
            board[(r, h)] = roll(seed, level_mask)
        elif ch not in ('.', ''):
            board[(r, h)] = SPECIAL.get(ch) or int(ch)
    mask = 0x7F if rnd == 100 else reachable_mask(board)
    balls = []
    for _ in range(2):
        seed = rng(seed)
        balls.append(roll(seed, mask))
    seed = rng(rng(seed))        # $80:9DF6 also rolls two balls for player 2 (unused in 1P)
    return board, mask, balls, seed

def text(board):
    return ''.join(''.join(format(board[(r, h)], 'x') if (r, h) in board else '.' if h % 2 == r % 2 else ' '
                           for h in range(15)).rstrip() + '\n' for r in range(12))

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('levels')
    ap.add_argument('round', type=int, choices=range(1, 101), metavar='ROUND')
    ap.add_argument('seed', type=lambda s: int(s, 0))
    ap.add_argument('--board')
    a = ap.parse_args()
    with open(a.levels) as f:
        levels = json.load(f)
    board, mask, balls, seed = predict(levels, a.round, a.seed & 0xFFFF)
    print(text(board).rstrip())
    print(f'start mask: 0x{mask:02X}')
    print('current ball:', COLORS[balls[0]-1])
    print('next ball:   ', COLORS[balls[1]-1])
    print(f'seed afterwards: 0x{seed:04X}')
    if a.board:
        open(a.board, 'w').write(text(board))

if __name__ == '__main__':
    main()
