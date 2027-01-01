#!/usr/bin/env python3
"""Find boards where one shot with the Dance glitch turns on the input recorder.

  python3 pb_recorder.py PATHS.json BOARD [--player 1|2] [--parity 0|1]
  python3 pb_recorder.py PATHS.json --search [--player 1|2] [--parity 0|1]
                         [--seed S] [--restarts R] [--iters N] [--max-rows R]
                         [--pointer N,N,...] [--out board.bin]

The game has an input recorder that nothing turns on (docs/gameplay/rounds.md, "Demos and
tutorial"). In the Dance glitch the stack of the color mask scan grows down over its
variables, and the recorder runs if it leaves:

  wDemoRecord   ($0A86)        2
  wDemoMode     ($0A6E)        2 or more
  wDemoInputPtr ($0A94/$0A96)  where the entries will be written: 0 or more here

What lands there is a position, a row or a return address of one level of the flood
fill, depending on the variable and on the player. So it takes the right board AND the
right depth. It must not go too deep either: wMessageActive ($09FE) has to
stay 0, or the game cannot be paused on that frame, and it leaves the "demo" at once.

Three things decide the result:

  - the board before the shot gives the planner's list of cells. Each one is one more
    frame for the scan to go deeper. A full board has few (7 at the start of survival)
    and so does an empty one (about 8). A sparse, craggy board has the most;
  - the board after the shot is what the scan floods, so the cell the ball is fired at
    matters too;
  - the last frame has to go from above $0AEB to the recorder's variables at once,
    because the game breaks if it runs a frame with the stack in between.

With BOARD, every shot is tried and the ones that turn on the recorder are listed.
With --search, simulated annealing looks for such a board and shot. It changes one to
three balls at a time, drops whatever is no longer attached to the ceiling, and scores
the depth first, then how close the three values are. --pointer accepts only some values
of wDemoInputPtr.

This uses a single board. The list can also be built from several boards along the way,
which takes fewer shots: see "Building the list from several boards" in
docs/glitches/dance.md. The published ACE run does that.

The timing is given as --from-cell and --scan-frames of pb_dance.py, which does the
simulation. A board found here still has to be built in the game.

BOARD is a 256-byte dump of $7F:D200, or a text grid as in pb_scan.py.
"""
import argparse, json, os, importlib.util, math, random, sys

_D = os.path.dirname(os.path.abspath(__file__))


def _load(name):
    spec = importlib.util.spec_from_file_location(name, os.path.join(_D, name + '.py'))
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    return m


pbm = _load('pb_match')   # neighbours(), match_group()
pbs = _load('pb_scan')    # load_board(), wordoff(), rc()
pbd = _load('pb_dance')   # Dance, reachable(), variables(), BASE, LIMIT

LAST_ROW = 10             # a ball that stops lower loses the round
FROM = range(4)           # cells rated before the planner is frozen, in the order tried
SCAN = range(1, 6)        # frames the scan runs before the planner comes back
MESSAGE = 0x09FE          # wMessageActive: pausing is off while it is not 0


def dance(words, cells, ball, p, player, from_cell, scan_frames):
    """Run the glitch to its end. words is the board after the shot."""
    d = pbd.Dance(list(words), cells[from_cell:], ball, p, player, scan_frames)
    while not d.ended and d.index < len(d.cells):
        d.step()
    return d


def values(d, player):
    """What is left in the recorder's variables, or None if the stack did not get there."""
    if d.lowest() > 0x0A6E:
        return None
    v = {name: d.word(addr)[0] for name, addr in pbd.variables(player)}
    v['too deep'] = d.lowest() <= MESSAGE + 1
    return v


def arms(v, pointers):
    """Does this turn on the recorder?"""
    return (v is not None and not v['too deep'] and v['wDemoRecord'] == 2 and v['wDemoMode'] >= 2
            and (v['wDemoInputPtr'] in pointers if pointers else v['wDemoInputPtr'] >= 0))


def score(d, v, pointers):
    """Higher is closer. Depth counts until the variables are reached, then their values."""
    if v is None:
        return min(d.depth(), (d.base - pbd.LIMIT) // 6)
    s = 800 - 6 * min(abs(v['wDemoRecord'] - 2), 8)
    s += 20 if v['wDemoMode'] >= 2 else 0
    s -= 40 if v['too deep'] else 0
    s += 20 - 4 * min(min(abs(v['wDemoInputPtr'] - x) for x in pointers) if pointers
                      else -min(v['wDemoInputPtr'], 0), 5)
    return s


def attached(occ):
    """The cells connected to the ceiling. The rest would fall."""
    seen, todo = set(), [c for c in occ if c[0] == 0]
    while todo:
        c = todo.pop()
        if c not in seen:
            seen.add(c)
            todo += [n for n in pbm.neighbours(c) if n in occ and n not in seen]
    return seen


def color(occ, shot, rng):
    """Give the balls colors so that nothing pops: {cell: color} and the fired ball."""
    ball = rng.randint(1, 8)
    board = {}
    near = set(pbm.neighbours(shot))
    for c in sorted(occ):
        options = [v for v in range(1, 9) if not (c in near and v == ball)]
        rng.shuffle(options)
        for v in options:
            board[c] = v
            if len(pbm.match_group(board, c, v, 0)) < 3:
                break
    return board, ball


def to_words(board):
    words = [0] * 128
    for c, v in board.items():
        words[pbs.wordoff(*c) >> 1] = v
    return words


def search(paths, p, player, pointers, seed, restarts, iters, max_rows):
    """Returns (occupied cells, shot offset, from_cell, scan_frames), or None."""
    rng = random.Random(seed)
    sites = [(r, h) for r in range(max_rows) for h in range(15) if h % 2 == (r ^ p) & 1]
    best = -1

    def evaluate(occ, pick, from_cell, scan_frames):
        # colors do not matter as long as nothing pops, so use one for every ball
        board = {c: 3 for c in occ}
        cells = sorted(pbd.reachable(paths, board, p))
        shots = [o for o in cells if o >> 4 <= LAST_ROW]
        if not shots or from_cell >= len(cells):
            return -1, None, None
        shot = shots[int(pick * len(shots))]
        board[pbs.rc(shot, p)] = 1
        d = dance(to_words(board), cells, 1, p, player, from_cell, scan_frames)
        v = values(d, player)
        return score(d, v, pointers), shot, arms(v, pointers)

    for n in range(restarts):
        occ = attached({c for c in sites if rng.random() < (0.7 if c[0] == 0 else 0.25)})
        state = (occ, rng.random(), 0, 1)
        cur = evaluate(*state)[0]
        for i in range(iters):
            occ, pick, from_cell, scan_frames = state
            kind = rng.random()
            if kind < 0.7:
                occ = set(occ)
                for _ in range(rng.choice((1, 1, 1, 2, 2, 3))):
                    occ ^= {rng.choice(sites)}
                occ = attached(occ)
            elif kind < 0.85:
                pick = rng.random()
            elif kind < 0.92:
                from_cell = rng.choice(FROM)
            else:
                scan_frames = rng.choice(SCAN)
            new = (occ, pick, from_cell, scan_frames)
            s, shot, found = evaluate(*new)
            if found:
                return occ, shot, from_cell, scan_frames
            if s >= cur or rng.random() < math.exp((s - cur) / (30 * 0.03 ** (i / iters))):
                state, cur = new, s
            best = max(best, s)
        print(f'restart {n + 1}: nothing yet, best score {best}', file=sys.stderr)
    return None


def grid(board, p, cells=(), shot=None):
    """The board: 1-8 balls, * a cell the planner lists, @ the shot, . empty."""
    rows = max([r for r, _ in board] + [pbs.rc(o, p)[0] for o in cells], default=0) + 1
    out = []
    for r in range(rows):
        line = ''
        for h in range(15):
            if h % 2 != (r ^ p) & 1:
                line += ' '
            elif (r, h) in board:
                line += '#' if board[r, h] & 0x8000 else '%x' % board[r, h]
            else:
                o = pbs.wordoff(r, h)
                line += '@' if o == shot else '*' if o in cells else '.'
        out.append('  ' + line)
    return '\n'.join(out)


def describe(v, d, player):
    out = []
    for name, addr in pbd.variables(player):
        x, kind, level = d.word(addr)
        text = '?' if x is None else f'${x:04X}' if x > 255 else str(x)
        out.append(f'  {name:14} ${addr:04X} = {text:6} ({kind}, level {level})')
    return '\n'.join(out)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('paths')
    ap.add_argument('board', nargs='?', help='board to try every shot on (omit with --search)')
    ap.add_argument('--player', type=int, choices=(1, 2), default=1, help='whose stack (default 1)')
    ap.add_argument('--parity', type=int, choices=(0, 1), default=0)
    ap.add_argument('--pointer', type=lambda s: {int(x) for x in s.split(',')}, metavar='N,N,...',
                    help='accept only these values of wDemoInputPtr')
    ap.add_argument('--search', action='store_true', help='search for a board')
    ap.add_argument('--seed', type=lambda s: int(s, 0), default=1)
    ap.add_argument('--restarts', type=int, default=50)
    ap.add_argument('--iters', type=int, default=4000, help='changes tried per restart')
    ap.add_argument('--max-rows', type=int, default=LAST_ROW + 1, help='rows to put balls in')
    ap.add_argument('--out', help='write the board found, as a 256-byte dump')
    a = ap.parse_args()
    if a.search == bool(a.board):
        ap.error('give a BOARD, or use --search')
    if not 1 <= a.max_rows <= LAST_ROW + 1:
        ap.error(f'--max-rows must be 1-{LAST_ROW + 1}')
    paths = json.load(open(a.paths))['paths']
    p, player = a.parity, a.player

    if a.board:
        words = pbs.load_board(a.board, p)
        board = {pbs.rc(2 * i, p): w for i, w in enumerate(words) if w}
        reach = pbd.reachable(paths, board, p)
        cells = sorted(reach)
        print(f'{len(cells)} cells for the planner, {len(board)} balls, parity {p}')
        print(grid(board, p, cells) + '\n')
        deepest, hits = 0, []
        for o in cells:
            if o >> 4 > LAST_ROW:
                continue
            after = to_words(board)
            after[o >> 1] = 9                            # no color: the ball is taken to stick
            for scan_frames in SCAN:
                for from_cell in FROM:
                    if from_cell >= len(cells):
                        continue
                    d = dance(after, cells, 9, p, player, from_cell, scan_frames)
                    deepest = max(deepest, d.depth())
                    v = values(d, player)
                    if arms(v, a.pointer):
                        hits.append((o, from_cell, scan_frames, v))
        print(f'player {player}: {len(hits)} way(s) to turn on the recorder, if the ball pops nothing')
        for o, from_cell, scan_frames, v in hits:
            print('  --cell %d,%d' % pbs.rc(o, p) + f' (angle {reach[o]})  --from-cell {from_cell}  '
                  f'--scan-frames {scan_frames}:  wDemoMode {v["wDemoMode"]}, wDemoInputPtr {v["wDemoInputPtr"]}')
        if not hits:
            print(f'  deepest: {deepest} levels, down to ${pbd.BASE[player] - 6 * deepest + 1:04X}')
        return

    found = search(paths, p, player, a.pointer, a.seed, a.restarts, a.iters, a.max_rows)
    if not found:
        sys.exit('nothing found: try another --seed, or more --restarts')
    occ, shot, from_cell, scan_frames = found
    land = pbs.rc(shot, p)
    board, ball = color(occ, land, random.Random(a.seed))
    reach = pbd.reachable(paths, board, p)
    cells = sorted(reach)
    after, popped, _ = pbd.after_shot(board, land, ball)
    d = dance(to_words(after), cells, ball, p, player, from_cell, scan_frames)
    v = values(d, player)
    if popped or not arms(v, a.pointer):                 # cannot happen unless the coloring failed
        sys.exit('the colors chosen change the result: try another --seed')
    print(f'{len(cells)} cells for the planner (*), {len(board)} balls, parity {p}, player {player}')
    print(grid(board, p, cells, shot) + '\n')
    print(f'fire ball {ball} at angle {reach[shot]}: it lands on %d,%d (@)' % land)
    print(f'freeze the planner after it has rated {from_cell} cell(s); let the scan run '
          f'{scan_frames} frame(s) first')
    print(f'the recorder is on after {d.index} more frame(s):')
    print(describe(v, d, player))
    if v['wStartHeld']:
        print('press Start on that last frame: the pause skips the check that ends a demo')
    if a.out:
        buf = bytearray()
        for w in to_words(board):
            buf += bytes((w & 0xff, w >> 8))
        open(a.out, 'wb').write(buf)
        print(f'\n-> {a.out}. To see every frame:')
        print(f'  python3 pb_dance.py {a.paths} {a.out} --ball {ball} --cell %d,%d' % land
              + f' --player {player} --parity {p} --from-cell {from_cell} --scan-frames {scan_frames}')


if __name__ == '__main__':
    main()
