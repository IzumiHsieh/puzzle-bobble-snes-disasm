#!/usr/bin/env python3
"""Count a board's hittable cells, or search for boards that maximise them.

  python3 pb_hittable.py PATHS.json BOARD [--parity 0|1]        # count one board
  python3 pb_hittable.py PATHS.json --search [--iters N] [--restarts R]
                         [--seed S] [--max-rows R] [--parity 0|1] [--out board.bin]

A "hittable cell" (a *spot*) is a distinct cell some aiming angle can land the
ball on -- one entry of the planner's reachable-cell list (wCpuAngleByCell /
wCpuCellList; see notes/findings.md, "Two passes"). The planner scores one spot
per frame, and in the Dance glitch each scored spot is one more frame the colour
mask scan descends the shared stack, so **the spot count is what paces the
descent toward the ACE target `$0AC0`** -- not the size or fullness of the board.
A full board (the survival start has 7 spots) or an empty one (~8) are both poor;
a sparse, craggy board catches shots at many depths and has far more.

Count mode prints the spot count and a grid with the hittable cells marked.
Search mode hill-climbs (simulated annealing) over connected boards -- after each
toggle it drops any cell no longer attached to the ceiling, exactly as the game
does -- and writes the best board found as a 256-byte wBoard dump that pb_dance
and the other tools read.

BOARD is a 256-byte dump of $7F:D200, or a text grid as used by pb_scan.py.
"""
import argparse, json, os, importlib.util, math, random

_D = os.path.dirname(os.path.abspath(__file__))


def _load(name):
    spec = importlib.util.spec_from_file_location(name, os.path.join(_D, name + '.py'))
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    return m


pbm = _load('pb_match')   # shoot()
pbs = _load('pb_scan')    # wordoff(), rc()

NEIGHBOURS = [(-1, -1), (-1, 1), (0, -2), (0, 2), (1, -1), (1, 1)]   # hex 6-neighbourhood
ROWS = 14                                                            # playfield rows 0..13


def hittable(occ, paths, p):
    """The set of distinct cells reachable by some angle 4..123 (the spots)."""
    board = {c: 3 for c in occ}
    spots = set()
    for ang in range(4, 124):
        _, _, land = pbm.shoot(paths, board, ang, p)
        spots.add(pbs.wordoff(land[0], land[1]))
    return spots


def attached(occ):
    """Cells still connected to the ceiling (row 0); the rest would drop."""
    occ = set(occ)
    seen, stack = set(), [c for c in occ if c[0] == 0]
    while stack:
        c = stack.pop()
        if c in seen:
            continue
        seen.add(c)
        for dr, dh in NEIGHBOURS:
            n = (c[0] + dr, c[1] + dh)
            if n in occ and n not in seen:
                stack.append(n)
    return seen


def cells_of(occ, p):
    return {pbs.rc(o, p) for o in occ}


def load_occ(name, p):
    """Occupied (row, pos) cells of a board file (256-byte dump or text grid)."""
    words = pbs.load_board(name, p)
    return {pbs.rc(2 * i, p) for i, w in enumerate(words) if w}


def to_bytes(occ, p, rng=None):
    buf = bytearray(256)
    for (r, h) in occ:
        buf[pbs.wordoff(r, h)] = rng.randint(1, 8) if rng else 3
    return bytes(buf)


def grid(occ, p, spots=None):
    """ASCII grid: O a ball, * a hittable empty cell, . an empty cell of this parity."""
    spots = spots or set()
    occ = set(occ)
    rows = max([r for r, _ in occ], default=0) + 2
    out = []
    for r in range(min(rows, ROWS)):
        line = []
        for h in range(15):
            if h % 2 != (r ^ p) & 1:
                line.append(' ')
            elif (r, h) in occ:
                line.append('O')
            elif pbs.wordoff(r, h) in spots:
                line.append('*')
            else:
                line.append('.')
        out.append(('' if (r ^ p) % 2 == 0 else ' ') + ' '.join(line))
    return '\n'.join(out)


def search(paths, p, iters, restarts, seed, max_rows):
    """Simulated annealing for a connected board with the most hittable cells."""
    rng = random.Random(seed)
    sites = [(r, h) for r in range(max_rows) for h in range(15) if h % 2 == (r ^ p) & 1]
    best_occ, best_n = set(), -1
    for _ in range(restarts):
        occ = set()
        for r in range(rng.randint(1, max_rows)):
            for h in range(15):
                if h % 2 == (r ^ p) & 1 and rng.random() < 0.15:
                    occ.add((r, h))
        occ = attached(occ)
        cur = len(hittable(occ, paths, p)) if occ else 0
        for it in range(iters):
            temp = 1.5 * (1 - it / iters) + 1e-3          # cooling schedule
            c = rng.choice(sites)
            cand = set(occ)
            cand.discard(c) if c in cand else cand.add(c)
            cand = attached(cand)                          # drop floaters, like the game
            if not cand:
                continue
            n = len(hittable(cand, paths, p))
            if n >= cur or rng.random() < math.exp((n - cur) / temp):
                occ, cur = cand, n
            if cur > best_n:
                best_occ, best_n = set(occ), cur
    return best_occ, best_n


def main():
    num = lambda s: int(s, 0)
    ap = argparse.ArgumentParser()
    ap.add_argument('paths')
    ap.add_argument('board', nargs='?', help='board to count (omit with --search)')
    ap.add_argument('--parity', type=int, choices=(0, 1), default=0)
    ap.add_argument('--search', action='store_true', help='search for a maximal board')
    ap.add_argument('--iters', type=int, default=800, help='moves per restart (search)')
    ap.add_argument('--restarts', type=int, default=60, help='random restarts (search)')
    ap.add_argument('--seed', type=num, default=1, help='RNG seed (search)')
    ap.add_argument('--max-rows', type=int, default=14, help='rows to use (search)')
    ap.add_argument('--out', help='write the best/loaded board as a 256-byte dump')
    a = ap.parse_args()
    paths = json.load(open(a.paths))['paths']
    p = a.parity

    if a.search:
        occ, n = search(paths, p, a.iters, a.restarts, a.seed, a.max_rows)
        spots = hittable(occ, paths, p)
        print(f'best: {n} hittable cells, {len(occ)} balls (parity {p})')
        print(grid(occ, p, spots))
        if a.out:
            open(a.out, 'wb').write(to_bytes(occ, p, random.Random(a.seed)))
            print(f'-> {a.out}')
        return

    if not a.board:
        ap.error('give a BOARD to count, or use --search')
    occ = load_occ(a.board, p)
    spots = hittable(occ, paths, p)
    print(f'{len(spots)} hittable cells, {len(occ)} balls (parity {p})')
    print(grid(occ, p, spots))
    if a.out:
        open(a.out, 'wb').write(to_bytes(occ, p))


if __name__ == '__main__':
    main()
