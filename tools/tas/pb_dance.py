#!/usr/bin/env python3
"""Simulate the Dance glitch in survival mode, frame by frame.

  python3 pb_dance.py PATHS.json BOARD --ball N (--cell ROW,POS | --angle N)
                      [--player 1|2] [--parity 0|1] [--from-cell N]
                      [--scan-frames N] [--cells "R,P R,P ..."] [--frames N]
                      [--show-stack] [--out-state FILE] [--out-visited FILE]

BOARD is the board BEFORE the shot, and --cell (or --angle) is where the ball is
fired. Both are needed, because the two halves of the glitch use different boards:

  - the planner's list of cells comes from the board before the shot. It tests its
    angles, is frozen by turning autoplay off, and keeps that list;
  - the color mask scan runs on the board after the shot, with the ball in place
    (and with any balls it popped or dropped gone).

Each frame then does what the game does, in the same order:

  1. the planner rates the next cell on its list (CpuScoreCell). It puts the ball
     there, clears wBoardVisited and marks the connected group (CountMatchGroup),
     then writes 0 to the cell. A ball that was already in the cell is erased, so
     the board can change during the glitch;
  2. the scan resumes for 96 visits. Its marks are gone, so it floods the board
     again and its stack goes deeper.

The planner rates cells in ascending board-word order. --from-cell is the index of
the first one it rates with the scan running; the cells before it are taken as rated
before the shot. --scan-frames is how many frames the scan runs before the planner
comes back (default 1).

--cells replaces the planner's list. Use it when the list was built from more than
one board: turning autoplay off in the middle of the 120 test shots keeps the
partial list, and the rest can be tested on later boards.

The stack is player 1's ($1BFF down) or player 2's ($13FF down, a solo game started
with controller 2). The simulation ends with the frame in which the stack reaches
$0AEB. The button masks and the planner's variables are there and below, so after that
frame the game misbehaves or freezes. To get past them and into the demo variables, the
stack has to do it all in that one frame. The values it leaves there are shown at the
end (see notes/findings.md, "The Dance glitch" and "ACE").

Not simulated: a ceiling drop or new row caused by the shot, and special balls.

PATHS.json is from pb_paths.py. BOARD is a 256-byte dump of $7F:D200 or a text grid,
as in pb_solver.py. ROW is 0-13 from the top, POS is 0-14 in half balls.
"""
import argparse, json, os, importlib.util

_D = os.path.dirname(os.path.abspath(__file__))


def _load(name):
    spec = importlib.util.spec_from_file_location(name, os.path.join(_D, name + '.py'))
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    return m


pbm = _load('pb_match')   # shoot(), match_group(), neighbours()
pbs = _load('pb_scan')    # load_board(), step_frame(), wordoff(), rc(), CHILD

BASE = {1: 0x1BFF, 2: 0x13FF}             # MatchStackBase
LIMIT = 0x0AEB                            # the button masks and the planner's variables are here and below
# return address pushed by each of the six calls in MaskScanVisit
RETADDR = (0xD738, 0xD745, 0xD752, 0xD75F, 0xD76C, 0xD779)


def variables(player):
    """The variables that matter for ACE, by address."""
    return [('wDemoInputPtr', 0x0A94 + 2 * (player - 1)), ('wDemoRecord', 0x0A86),
            ('wStartHeld', 0x0A72), ('wDemoMode', 0x0A6E)]


def reachable(paths, board, p):
    """The planner's list: {word offset: angle} of the cells that angles 4-123 reach."""
    cells = {}
    for ang in range(4, 124):
        _, _, land = pbm.shoot(paths, board, ang, p)
        cells.setdefault(pbs.wordoff(*land), ang)
    return cells


def after_shot(board, land, ball):
    """The board once the ball has landed, popped its group and dropped the rest.
    board is {(row, pos): value}. Returns (new board, popped, fallen)."""
    new = dict(board)
    new[land] = ball
    group = pbm.match_group(new, land, ball, 0)
    if len(group) < 3:
        return new, 0, 0
    for c in group:
        del new[c]
    held, todo = set(), [c for c in new if c[0] == 0]
    while todo:
        c = todo.pop()
        if c not in held:
            held.add(c)
            todo += [n for n in pbm.neighbours(c) if n in new]
    fallen = len(new) - len(held)
    return {c: v for c, v in new.items() if c in held}, len(group), fallen


def planner_stack_image(words, off, ball, p):
    """The frames CountMatchGroup leaves on the shared stack: {level: (pos, row, None)}.

    It starts from the top of the stack, so it overwrites the scan's outermost frames.
    Those are only read again if the scan unwinds all the way."""
    row, pos = pbs.rc(off, p)
    seen, mem = set(), {}
    st = [[pos, row, -1]]
    while st:
        top = st[-1]
        pos, row, ci = top
        if ci == -1:
            mem[len(st) - 1] = (pos, row, None)
            o = pbs.wordoff(row, pos) if 0 <= pos <= 14 and 0 <= row < 14 else None
            if o is None or words[o >> 1] != ball or o in seen:
                st.pop()
            else:
                seen.add(o)
                top[2] = 0
        elif ci >= 6:
            st.pop()
        else:
            top[2] = ci + 1
            st.append([pos + pbs.CHILD[ci][0], row + pbs.CHILD[ci][1], -1])
    return mem, seen


class Dance:
    """words: the board after the shot, as 128 words. It is modified.
    cells: the word offsets the planner will rate, in order."""

    def __init__(self, words, cells, ball, p, player=1, scan_frames=1):
        self.words, self.cells, self.ball, self.p = words, list(cells), ball, p
        self.base = BASE[player]
        self.visited = bytearray(256)
        start = ((p ^ pbs.SEED_ROW) & 1, pbs.SEED_ROW)
        self.scan = {'stack': [[*start, -1]], 'mask': [], 'parity': p}
        self.mem = {0: (*start, None)}
        self.index = 0
        self.ended = None
        for _ in range(scan_frames):              # MaskScanStart, then plain resumes
            info = pbs.step_frame(words, self.visited, self.scan, self.mem)
            if info['outcome'] == 'complete':
                self.ended = 'the scan finished before the planner came back'
                break

    def depth(self):
        """Levels written so far, the deepest the stack has been."""
        return max(self.mem) + 1

    def lowest(self):
        """Lowest address written so far."""
        return self.base - 6 * self.depth() + 1

    def step(self):
        """One frame. Returns (cell offset or None, group size, erased a ball, scan info)."""
        off, group, erased = None, 0, False
        if self.index < len(self.cells):
            off = self.cells[self.index]
            self.index += 1
            erased = self.words[off >> 1] != 0
            self.words[off >> 1] = self.ball
            image, marks = planner_stack_image(self.words, off, self.ball, self.p)
            self.words[off >> 1] = 0
            self.mem.update(image)
            self.visited[:] = bytes(256)
            for o in marks:
                self.visited[o] = 1
            group = len(marks)
        info = pbs.step_frame(self.words, self.visited, self.scan, self.mem)
        if self.lowest() <= LIMIT:
            self.ended = 'the stack has overwritten variables the game is using'
        elif info['outcome'] == 'complete':
            self.ended = 'the scan finished'
        return off, group, erased, info

    def word(self, addr):
        """(value, kind, level) the stack left at an even address, or None."""
        level, part = divmod(self.base - 1 - addr, 6)
        if level not in self.mem:
            return None
        pos, row, ci = self.mem[level]
        if part == 0:
            return pos, 'pos', level
        if part == 2:
            return row, 'row', level
        return (RETADDR[ci] if ci is not None else None), 'return address', level


def main():
    def cell(s):
        row, pos = (int(x) for x in s.split(','))
        return row, pos

    ap = argparse.ArgumentParser()
    ap.add_argument('paths')
    ap.add_argument('board', help='the board before the shot')
    ap.add_argument('--ball', type=int, required=True, choices=range(1, 9), help='the ball that is fired')
    shot = ap.add_mutually_exclusive_group(required=True)
    shot.add_argument('--cell', type=cell, metavar='ROW,POS', help='cell the ball lands on')
    shot.add_argument('--angle', type=int, choices=range(4, 125), metavar='4-124', help='angle it is fired at')
    ap.add_argument('--player', type=int, choices=(1, 2), default=1, help='whose stack (default 1)')
    ap.add_argument('--parity', type=int, choices=(0, 1), default=0)
    ap.add_argument('--from-cell', type=int, default=0, metavar='N',
                    help='index of the first cell rated with the scan running (default 0)')
    ap.add_argument('--scan-frames', type=int, default=1, metavar='N',
                    help='frames the scan runs before the planner comes back (default 1)')
    ap.add_argument('--cells', type=lambda s: [cell(c) for c in s.split()], metavar='"R,P R,P ..."',
                    help="the planner's list, if it was not built from BOARD alone")
    ap.add_argument('--frames', type=int, help='stop after N frames (default: when the cells run out)')
    ap.add_argument('--show-stack', action='store_true', help='print the final stack')
    ap.add_argument('--out-state', help='write the scan state, in pb_scan.py format')
    ap.add_argument('--out-visited')
    a = ap.parse_args()
    if a.scan_frames < 1:
        ap.error('--scan-frames must be at least 1')

    paths = json.load(open(a.paths))['paths']
    p = a.parity
    words = pbs.load_board(a.board, p)
    before = {pbs.rc(2 * i, p): w for i, w in enumerate(words) if w}

    reach = reachable(paths, before, p)
    if a.angle is not None:
        land = tuple(pbm.shoot(paths, before, a.angle, p)[2])
        angle = a.angle
    else:
        land = a.cell
        angle = reach.get(pbs.wordoff(*land)) if pbs.rc(pbs.wordoff(*land), p) == land else None
        if angle is None:
            ap.error(f'no angle reaches {land}. Reachable: '
                     + ' '.join('%d,%d' % pbs.rc(o, p) for o in sorted(reach)))
    for c in a.cells or []:
        if not (0 <= c[0] < 14 and 0 <= c[1] < 15 and pbs.rc(pbs.wordoff(*c), p) == c):
            ap.error(f'--cells: {c} is not a cell of this board (check --parity)')
    order = sorted({pbs.wordoff(*c) for c in a.cells} if a.cells else reach)
    if not 0 <= a.from_cell < len(order):
        ap.error(f'--from-cell must be 0-{len(order) - 1}: the list has {len(order)} cells')

    after, popped, fallen = after_shot(before, land, a.ball)
    words = [0] * 128
    for c, v in after.items():
        words[pbs.wordoff(*c) >> 1] = v
    what = f'pops {popped}, {fallen} fall' if popped else 'sticks'
    print(f'player {a.player}  parity {p}  ball {a.ball} at angle {angle} lands on {land}: {what}')
    print(f'planner: {len(order)} cells{" (given)" if a.cells else " from the board before the shot"}, '
          f'{len(order) - a.from_cell} to rate')

    d = Dance(words, order[a.from_cell:], a.ball, p, a.player, a.scan_frames)
    print(f'scan: {a.scan_frames} frame(s) alone, {len(d.scan["stack"])} levels deep\n')
    print('frame  planner cell  group   scan      levels    SP')
    f = 0
    while not d.ended and (f < a.frames if a.frames is not None else d.index < len(d.cells)):
        off, group, erased, info = d.step()
        name = '%d,%d' % pbs.rc(off, p) if off is not None else '(done)'
        print(f'{f:5}  {name:12}  {group:5}   {info["outcome"]:8}  {info["depth"]:6}   '
              f'${d.base - 6 * info["depth"]:04X}{"   erased a ball" if erased else ""}')
        f += 1
    print(f'\nended: {d.ended or "no cells left to rate" if d.index >= len(d.cells) else d.ended or "frame limit"}')
    print(f'lowest address written: ${d.lowest():04X} ({d.depth()} levels)')

    found = [(n, addr, d.word(addr)) for n, addr in variables(a.player)]
    if any(w for _, _, w in found):
        print('\nleft in the demo variables:')
        for n, addr, w in found:
            if w:
                v = '?' if w[0] is None else f'${w[0]:04X}' if w[0] > 255 else str(w[0])
                print(f'  {n:14} ${addr:04X} = {v:6} ({w[1]}, level {w[2]})')

    if a.show_stack:
        print('\nstack, innermost first (ci = next neighbor to visit):')
        for level in range(len(d.scan['stack']) - 1, -1, -1):
            pos, row, _ = d.mem[level]
            print(f'  {level:4}  ({row:2},{pos:3})  ci={d.scan["stack"][level][2]}')
    if a.out_state:
        json.dump(d.scan, open(a.out_state, 'w'))
    if a.out_visited:
        open(a.out_visited, 'wb').write(bytes(d.visited))


if __name__ == '__main__':
    main()
