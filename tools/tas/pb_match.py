#!/usr/bin/env python3
"""Simulate the CPU planner's CountMatchGroup visited marks for one shot.

  python3 pb_match.py PATHS.json BOARD --angle N --ball N [--parity 0|1] [--ceiling R]

The planner scores a candidate by dropping the current ball on the cell a shot
at that angle reaches, then running CountMatchGroup (match.asm) from there. This
reproduces what that flood leaves in wBoardVisited:

  1. shoot the angle (CpuSimulateShot) to find the landing cell;
  2. place the current ball there (CpuScoreCell does `sta wBoard,x`);
  3. flood the connected same-colour group from it (MatchVisit), marking every
     cell it reaches -- that marked set IS the wBoardVisited the planner hands
     to the colour mask scan in the Dance glitch.

CountMatchGroup clears the whole visited slice first, so every cell not printed
below reads 0 afterwards. The landing cell is always marked (the placed ball
matches its own colour), even though CpuScoreCell then restores wBoard there to
empty -- so that one marked cell ends up empty but flagged visited, which is the
mark that actually perturbs the scan (see notes/findings.md, "The Dance glitch").

PATHS.json is from pb_paths.py; BOARD and --parity/--ball are as in pb_solver.py.
"""
import argparse, json, sys

COLORS = 'black red yellow green purple orange blue white'.split()


def pos(cell, p):                         # table/dump byte -> (row, half-column)
    r = cell >> 4
    return r, (cell & 14) | ((r ^ p) & 1)


def neighbours(rc):                       # the six hex neighbours, in MatchVisit order
    r, h = rc
    return [(r, h - 2), (r, h + 2),
            (r - 1, h - 1), (r + 1, h - 1),
            (r - 1, h + 1), (r + 1, h + 1)]


def shoot(paths, board, angle, p):        # CpuSimulateShot: walk to the landing cell
    for hit, t, land in paths[str(p)][str(angle)]:
        hit = tuple(hit) if hit else None
        if hit is None or board.get(hit):
            return hit, t, tuple(land)


def match_group(board, land, ball, ceiling):
    """Replicate CountMatchGroup/MatchVisit from the landing cell.

    Returns the visited cells in MatchVisit's depth-first order. The board here
    already has the ball placed at `land`. Bounds match MatchVisit: pos 0..14,
    row ceiling..13; the flood only steps into same-colour cells.
    """
    visited, order = set(), []

    def visit(rc):
        r, h = rc
        if h < 0 or h >= 15:              # pos bounds (bmi / cmp #$000f bcs)
            return
        if r < ceiling or r >= 14:        # row bounds (cmp $dc bmi / cmp #$000e bcs)
            return
        if board.get(rc) != ball:         # cmp $b2 bne: different colour (or empty) stops
            return
        if rc in visited:                 # wBoardVisited already set
            return
        visited.add(rc)
        order.append(rc)
        for n in neighbours(rc):
            visit(n)

    visit(land)
    return order


def load(name, p):                        # same board formats as pb_solver.py
    raw = open(name, 'rb').read()
    board = {}
    if len(raw) == 256:
        for i in range(0, 256, 2):
            v = raw[i] | raw[i + 1] << 8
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


def render(board, visited, land):
    """One line per row, 15 half-positions, each a 3-char cell:
    ' x ' a ball/empty ('.' empty, 1-8/9-d colour, '#' ceiling),
    '[x]' a visited cell, '<x>' the landing cell."""
    rows = max([r for r, h in board] + [r for r, h in visited] + [land[0]], default=0)
    out = []
    for r in range(rows + 1):
        cells = []
        for h in range(15):
            rc = (r, h)
            v = board.get(rc)
            ch = '.' if v is None else ('#' if v == 0xFFFF else '%x' % v)
            if rc == land:
                cells.append(f'<{ch}>')
            elif rc in visited:
                cells.append(f'[{ch}]')
            else:
                cells.append(f' {ch} ')
        out.append(''.join(cells))
    return '\n'.join(out)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('paths')
    ap.add_argument('board')
    ap.add_argument('--angle', type=int, required=True, choices=range(4, 125))
    ap.add_argument('--ball', type=int, required=True, choices=range(1, 9))
    ap.add_argument('--parity', type=int, choices=(0, 1), default=0)
    ap.add_argument('--ceiling', type=int, default=0,
                    help='wCeilingRow ($08E2); normally 0')
    a = ap.parse_args()

    with open(a.paths) as f:
        paths = json.load(f)['paths']
    board = load(a.board, a.parity)

    hit, t, land = shoot(paths, board, a.angle, a.parity)
    placed = dict(board)
    placed[land] = a.ball                 # CpuScoreCell: sta wBoard,x
    order = match_group(placed, land, a.ball, a.ceiling)

    print(f'ball:    {COLORS[a.ball-1]} ({a.ball})')
    print(f'angle:   {a.angle}  ~{2*t+1} frames')
    print(f'landing: {land}  via {hit or "ceiling"}')
    print(f'group size ($B4): {len(order)}   (3+ would pop)')
    print(f'visited marks left by CountMatchGroup ({len(order)} cells):')
    print('  ' + ', '.join(str(c) for c in order))
    print()
    print(render(placed, set(order), land))
    print()
    print('key: <*> landing cell (ball placed then removed, mark stays), '
          '[x] visited, x unmarked')


if __name__ == '__main__':
    main()
