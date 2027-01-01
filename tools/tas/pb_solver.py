#!/usr/bin/env python3
"""Puzzle Bobble (SNES, J) shot solver, using path tables extracted from the ROM.

  python3 pb_solver.py PATHS.json BOARD [--parity 0|1] [--ball N]

BOARD is either a 256-byte dump of $7F:D200 (player 1), or a text file with up to
12 lines of 15 characters, one per half-ball position: '.' empty, 1-8 colors,
'9','a'-'d' special values, '#' solid ceiling. Spaces at line ends are optional.
--parity is the byte at $7E:0856. --ball is the byte at $7E:0862.
"""
import argparse, json, sys

COLORS = 'black red yellow green purple orange blue white'.split()

def pos(cell, p):                         # table byte -> (row, half-column)
    r = cell >> 4
    return r, (cell & 14) | ((r ^ p) & 1)

def neighbours(rc):
    r, h = rc
    return [(r, h-2), (r, h+2), (r-1, h-1), (r-1, h+1), (r+1, h-1), (r+1, h+1)]

def shoot(paths, board, angle, p):
    for hit, t, land in paths[str(p)][str(angle)]:
        hit = tuple(hit) if hit else None
        if hit is None or board.get(hit):
            return hit, t, tuple(land)

def effect(board, land, ball):
    """Return (popped, fallen) for a normal color. Specials are not simulated."""
    b = dict(board); b[land] = ball
    group, todo = {land}, [land]
    while todo:
        for n in neighbours(todo.pop()):
            if n not in group and b.get(n) == ball:
                group.add(n); todo.append(n)
    if len(group) < 3:
        return 0, 0
    for c in group:
        del b[c]
    ceiling = min((r for (r, h), v in board.items() if v != 0xFFFF), default=0)
    held = {c for c in b if c[0] == ceiling}
    todo = list(held)
    while todo:
        for n in neighbours(todo.pop()):
            if n in b and n not in held and n[0] >= ceiling:
                held.add(n); todo.append(n)
    fallen = sum(1 for c, v in b.items() if c not in held and v != 0xFFFF and c[0] >= ceiling)
    return len(group), fallen

def load(name, p):
    raw = open(name, 'rb').read()
    board = {}
    if len(raw) == 256:
        for i in range(0, 256, 2):
            v = raw[i] | raw[i+1] << 8
            if v:
                board[pos(i, p)] = v
        return board
    for r, line in enumerate(raw.decode().splitlines()[:12]):
        for h, ch in enumerate(line[:15]):
            if ch in '. ':
                continue
            if h % 2 != (r ^ p) & 1:
                sys.exit(f'row {r}, position {h}: wrong parity (check --parity)')
            board[(r, h)] = 0xFFFF if ch == '#' else int(ch, 16)
    return board

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('paths'); ap.add_argument('board')
    ap.add_argument('--parity', type=int, choices=(0, 1), default=0)
    ap.add_argument('--ball', type=int, choices=range(1, 9))
    a = ap.parse_args()
    with open(a.paths) as f:
        paths = json.load(f)['paths']
    board = load(a.board, a.parity)
    groups = {}                                # landing cell -> [(time, angle, hit)]
    for ang in range(4, 125):
        hit, t, land = shoot(paths, board, ang, a.parity)
        groups.setdefault(land, []).append((t, ang, hit))
    if a.ball:
        print('ball:', COLORS[a.ball-1])
    print('land (row,pos) | fastest angle | ~frames | hit | popped fallen | all angles')
    rows = []
    for land, shots in groups.items():
        t, ang, hit = min(shots, key=lambda s: (s[0], s[1]))
        pop, fall = effect(board, land, a.ball) if a.ball else (0, 0)
        rows.append((-(pop+fall), t, land, ang, hit, pop, fall, [s[1] for s in shots]))
    for _, t, land, ang, hit, pop, fall, angs in sorted(rows, key=lambda r: r[:3]):
        # a ball that stays in row 11 loses. without --ball it is not known if it pops
        flag = '' if land[0] < 11 or pop else '  (LOSES)' if a.ball else '  (LOSES unless it pops)'
        print(f'{str(land):14} | {ang:3} | {2*t+1:4} | {str(hit or "ceiling"):8} | {pop:2} {fall:2} | {angs}{flag}')

if __name__ == '__main__':
    main()
