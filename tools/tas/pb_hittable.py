#!/usr/bin/env python3
"""Count a board's hittable cells, or search for boards that maximise them.

  python3 pb_hittable.py PATHS.json BOARD [--parity 0|1]        # report one board
  python3 pb_hittable.py PATHS.json --search [--score spots|depth]
                         [--iters N] [--restarts R] [--seed S] [--max-rows R]
                         [--parity 0|1] [--player 1|2] [--out board.bin]

A "hittable cell" (a *spot*) is a distinct cell some aiming angle can land the
ball on -- one entry of the planner's reachable-cell list (wCpuAngleByCell /
wCpuCellList; see notes/findings.md, "Two passes"). The planner rates one spot
per frame, and in the Dance glitch each rated spot is one more frame the color
mask scan goes deeper, so **the spot count is what paces the descent** -- not the
size or fullness of the board. A full board (the survival start has 7 spots) or an
empty one (~8) are both poor; a sparse, craggy board catches shots at many depths
and has far more.

The depth also depends on the shot that is fired: the spots come from the board
before it, and the scan runs on the board after it (see pb_dance.py). So depth is
given for a board and a shot. The ball is taken to stick without popping anything.

Count mode prints the spot count, the shot that goes deepest, and a grid with the
hittable cells marked. Search mode hill-climbs (simulated annealing) over connected
boards -- after each toggle it drops any cell no longer attached to the ceiling,
exactly as the game does -- and, for depth, over the shot too. It writes the best
board found as a 256-byte wBoard dump that pb_dance and the other tools read.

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
pbd = _load('pb_dance')   # Dance, BASE, LIMIT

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


def dance_depth(occ, spots, shot, p, player):
    """Levels the Dance glitch puts on the stack, for a board and the cell the ball
    lands on (a word offset from spots). Colors do not matter as long as nothing pops,
    so every ball gets a value that is not the fired ball's.

    The simulation stops with the frame that reaches pbd.LIMIT, as in pb_dance.py. That
    frame can still go far past it, which is how the demo variables are reached."""
    words = [0] * 128
    for c in occ:
        words[pbs.wordoff(*c) >> 1] = 3
    words[shot >> 1] = 1
    d = pbd.Dance(words, sorted(spots), 1, p, player)
    while not d.ended and d.index < len(d.cells):
        d.step()
    return d.depth()


def usable(spots):
    """The spots that do not lose the round (row 11 and below is past the line)."""
    return sorted(o for o in spots if o >> 4 <= 10)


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


def search(paths, p, iters, restarts, seed, max_rows, objective, hot):
    """Simulated annealing for a connected board that maximises `objective(occ, pick)`.

    `objective` returns the score to maximise (spot count or dance depth); `pick`, from
    0 to 1, chooses the shot among the board's spots. `hot` is the starting temperature,
    scaled to the objective's range. Returns (board, pick, score).
    """
    rng = random.Random(seed)
    sites = [(r, h) for r in range(max_rows) for h in range(15) if h % 2 == (r ^ p) & 1]
    best_pick = 0
    best_occ, best_n = set(), -1
    for _ in range(restarts):
        occ = set()
        for r in range(rng.randint(1, max_rows)):
            for h in range(15):
                if h % 2 == (r ^ p) & 1 and rng.random() < 0.15:
                    occ.add((r, h))
        occ = attached(occ)
        pick = rng.random()
        cur = objective(occ, pick) if occ else 0
        for it in range(iters):
            temp = hot * (1 - it / iters) + 1e-3          # cooling schedule
            cand = set(occ)
            for _ in range(rng.choice((1, 1, 1, 2, 2, 3))):   # 1-3 cell moves
                c = rng.choice(sites)
                cand.discard(c) if c in cand else cand.add(c)
            cand = attached(cand)                          # drop floaters, like the game
            if not cand:
                continue
            new = rng.random() if rng.random() < 0.3 else pick
            n = objective(cand, new)
            if n >= cur or rng.random() < math.exp((n - cur) / temp):
                occ, pick, cur = cand, new, n
            if cur > best_n:
                best_occ, best_pick, best_n = set(occ), pick, cur
    return best_occ, best_pick, best_n


def main():
    num = lambda s: int(s, 0)
    ap = argparse.ArgumentParser()
    ap.add_argument('paths')
    ap.add_argument('board', nargs='?', help='board to count (omit with --search)')
    ap.add_argument('--parity', type=int, choices=(0, 1), default=0)
    ap.add_argument('--player', type=int, choices=(1, 2), default=1,
                    help='whose stack, for the depth (default 1)')
    ap.add_argument('--search', action='store_true', help='search for a maximal board')
    ap.add_argument('--score', choices=('spots', 'depth'), default='spots',
                    help="what to maximise: hittable-cell count, or Dance descent depth")
    ap.add_argument('--iters', type=int, default=800, help='moves per restart (search)')
    ap.add_argument('--restarts', type=int, default=60, help='random restarts (search)')
    ap.add_argument('--seed', type=num, default=1, help='RNG seed (search)')
    ap.add_argument('--max-rows', type=int, default=14, help='rows to use (search)')
    ap.add_argument('--out', help='write the best/loaded board as a 256-byte dump')
    a = ap.parse_args()
    paths = json.load(open(a.paths))['paths']
    p = a.parity
    mode = 0x0A6E                                        # wDemoMode, what ACE has to reach

    def shot_of(spots, pick):
        u = usable(spots)
        return u[min(int(pick * len(u)), len(u) - 1)] if u else None

    def depth_of(occ, pick):
        spots = hittable(occ, paths, p)
        shot = shot_of(spots, pick)
        return dance_depth(occ, spots, shot, p, a.player) if shot is not None else 0

    def report(occ, pick=None):
        spots = hittable(occ, paths, p)
        print(f'{len(spots)} hittable cells, {len(occ)} balls, parity {p}')
        shots = usable(spots) if pick is None else [shot_of(spots, pick)]
        if shots and shots[0] is not None:
            depth, shot = max((dance_depth(occ, spots, o, p, a.player), -o) for o in shots)
            low = pbd.BASE[a.player] - 6 * depth + 1
            if low <= mode:
                note = 'reaches wDemoMode'
            elif low <= pbd.LIMIT:
                note = f'stops between ${pbd.LIMIT:04X} and wDemoMode'
            else:
                note = f'{low - pbd.LIMIT} bytes above ${pbd.LIMIT:04X}'
            print(f'deepest Dance, player {a.player}: fire at %d,%d: {depth} levels, '
                  f'down to ${low:04X} ({note})' % pbs.rc(-shot, p))
        print(grid(occ, p, spots))

    if a.search:
        objective = (depth_of if a.score == 'depth'
                     else (lambda occ, pick: len(hittable(occ, paths, p))))
        hot = 40.0 if a.score == 'depth' else 1.5        # temperature for the score's range
        occ, pick, n = search(paths, p, a.iters, a.restarts, a.seed, a.max_rows, objective, hot)
        print(f'best by {a.score}:')
        report(occ, pick if a.score == 'depth' else None)
        if a.out:
            open(a.out, 'wb').write(to_bytes(occ, p, random.Random(a.seed)))
            print(f'-> {a.out}')
        return

    if not a.board:
        ap.error('give a BOARD to count, or use --search')
    occ = load_occ(a.board, p)
    report(occ)
    if a.out:
        open(a.out, 'wb').write(to_bytes(occ, p))


if __name__ == '__main__':
    main()
