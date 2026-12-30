#!/usr/bin/env python3
"""Simulate the Dance glitch: the planner's CountMatchGroup colliding with the
colour mask scan on the shared wBoardVisited, frame by frame.

  python3 pb_dance.py PATHS.json BOARD --ball N --frames N
                      [--from-cell N] [--parity 0|1] [--state SCAN.json]
                      [--out-state ...] [--out-visited ...]

Each frame reproduces what the survival autoplay glitch does, in the order the
game runs them (CpuUpdate before PlayerStateDispatch):

  1. the planner scores one candidate cell: it clears the whole wBoardVisited
     slice (ClearVisited) and floods the connected same-colour group from that
     cell (CountMatchGroup), leaving only that group marked;
  2. the colour mask scan then runs one 96-visit frame (MaskScanResume) over
     that visited array, its recursion stack persisting from last frame.

Because the visited marks are wiped every frame, the parked scan refloods and
its stack descends -- the multi-KB growth of the glitch. The scan's visited
output is transient (re-cleared next frame); the thing that accumulates is the
stack, reported as depth and as the stack pointer below MatchStackBase ($1BFF
for player 1).

The planner scores reachable cells in ascending board-word order, one per frame,
as CpuScoreCells does; --from-cell is a 0-based index into that order -- the cell
the planner resumes scoring on when autoplay is re-enabled, which is what the
glitch actually controls. The default, 0, scores every reachable cell. --ball is
the current ball it drops. Once the cells run out the planner stops clearing and
the scan just finishes. --state is the scan's parked
recursion stack (pb_scan.py's format); omit it to start the scan fresh with one
MaskScanStart frame before the glitch frames. See notes/findings.md,
"The Dance glitch".

CountMatchGroup runs on the same private stack, so each frame it also
overwrites the few shallowest frames (nearest MatchStackBase, up to its own
flood depth) of the parked scan stack with its own abandoned frames. The tool
models this: the scan's own recursion drives execution (visited, descent), and
the planner's stack image is overlaid on those shallow slots for the reported
stack -- so the final stack is the actual clobbered memory. The clobber is
confined to the oldest/high-address end and never touches the descent, the
marks, or the deep frames heading for the ACE target.

Checked frame-by-frame against the ROM in Snes9x. While the planner is feeding
the glitch every frame (the stack descending toward the ACE target) the visited
array, the stack pointer and every stack frame -- deep and clobbered alike --
match exactly. The one thing this does not reproduce: if you stop scoring and
let the scan drain all the way out, the ROM eventually unwinds back into the
clobbered seed frames and executes the planner's leftover return addresses --
the ACE path itself -- which finishes the drain a frame sooner than this static
model. That only shows up in the final drain, never during active glitching.
"""
import argparse, json, os, importlib.util, sys

_D = os.path.dirname(os.path.abspath(__file__))


def _load(name):
    spec = importlib.util.spec_from_file_location(name, os.path.join(_D, name + '.py'))
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    return m


pbm = _load('pb_match')   # shoot(), match_group(), load()
pbs = _load('pb_scan')    # load_board(), step_frame(), wordoff(), rc(), CHILD


def planner_stack_image(board_words, land, ball, ceiling=0):
    """The frames CountMatchGroup leaves on the shared private stack.

    CountMatchGroup resets S to MatchStackBase and runs MatchVisit (match.asm),
    which floods the connected same-colour group from the candidate cell. As it
    recurses it writes [retaddr, row, pos] frames down from the base; when it
    returns those bytes stay, overwriting the scan's shallowest parked frames.
    Simulating that DFS and keeping the last value written at each stack slot
    gives the image it leaves. Returns {slot: (pos, row)}, slot 0 nearest the
    base (outermost), one entry per stack level MatchVisit reached.

    MatchVisit has no quirk cells; its bounds are pos 0..14, row ceiling..13,
    and it only descends into same-colour, not-yet-visited cells.
    """
    pw = list(board_words)
    pw[pbs.wordoff(land[0], land[1]) >> 1] = ball     # CpuScoreCell places the ball
    seen, mem = set(), {}
    st = [[land[1], land[0], -1]]                      # [pos, row, ci]; land is (row, pos)
    while st:
        top = st[-1]
        pos, row, ci = top
        depth = len(st) - 1
        if ci == -1:
            mem[depth] = (pos, row)                   # this frame's bytes at its slot
            leaf = True
            if 0 <= pos <= 14 and ceiling <= row < 14:
                off = pbs.wordoff(row, pos)
                if pw[off >> 1] == ball and off not in seen:
                    seen.add(off); leaf = False
            if leaf:
                st.pop()
            else:
                top[2] = 0
        elif ci >= 6:
            st.pop()
        else:
            top[2] = ci + 1
            st.append([pos + pbs.CHILD[ci][0], row + pbs.CHILD[ci][1], -1])
    return mem


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('paths')
    ap.add_argument('board')
    ap.add_argument('--ball', type=int, required=True, choices=range(1, 9))
    # the planner scores reachable cells one per frame in ascending board-word
    # order (CpuScoreCells). --from-cell is a 0-based index into that order: the
    # cell it resumes on when autoplay flips back on. 0 scores every cell.
    ap.add_argument('--from-cell', type=int, default=0, metavar='N',
                    help='0-based index into the scoring order to resume from (default 0: all cells)')
    ap.add_argument('--frames', type=int, required=True)
    ap.add_argument('--parity', type=int, choices=(0, 1), default=0)
    ap.add_argument('--state', help='scan recursion stack to resume from (pb_scan.py state)')
    ap.add_argument('--out-state')
    ap.add_argument('--out-visited')
    a = ap.parse_args()

    paths = json.load(open(a.paths))['paths']
    board_dict = pbm.load(a.board, a.parity)          # {(row,pos): colour} for the planner
    board_words = pbs.load_board(a.board, a.parity)    # word array for the scan
    p = a.parity
    BASE = 0x1BFF                                      # player-1 private stack base

    # Enumeration finds the distinct reachable cells: it tries angles 4..123
    # (CpuEnumerateAngles, one angle/frame, not 124) and keeps the cells they
    # land on. Scoring (CpuScoreCells) then walks those cells one per frame in
    # ascending board-word order.
    reach = set()
    for ang in range(4, 124):
        _, _, land = pbm.shoot(paths, board_dict, ang, p)
        reach.add(pbs.wordoff(land[0], land[1]))
    order = sorted(reach)                                # the scoring order
    if not 0 <= a.from_cell <= len(order):
        ap.error(f'--from-cell must be 0..{len(order)} for this board '
                 f'({len(order)} reachable cells)')
    candidates = order[a.from_cell:]                     # resume scoring from this cell

    # scan state: resume from --state, or start fresh (one MaskScanStart frame).
    # clobber = {slot: (pos,row)} left by the planner on the shared stack's
    # shallowest frames; it persists until the scan unwinds past those slots.
    visited = bytearray(256)
    if a.state:
        scan = json.load(open(a.state))
        scan.setdefault('mask', [])
        scan.setdefault('parity', p)
        clobber = {int(k): tuple(v) for k, v in scan.get('clobber', {}).items()}
    else:
        scan = {'stack': [[(p ^ 11) & 1, 11, -1]], 'mask': [], 'parity': p}
        clobber = {}
        pbs.step_frame(board_words, visited, scan)     # MaskScanStart parks the stack

    start_cell = pbs.rc(candidates[0], p) if candidates else None
    print(f"parity {p}  ball {a.ball}  from cell #{a.from_cell} ({start_cell})  "
          f"{len(candidates)} of {len(order)} reachable cells to score")
    print("frame | planner cell      grp | scan: visits yield  depth   SP     newly  clob")
    for f in range(a.frames):
        if f < len(candidates):
            off = candidates[f]
            land = pbs.rc(off, p)
            placed = dict(board_dict); placed[land] = a.ball
            group = pbm.match_group(placed, land, a.ball, 0)
            visited = bytearray(256)                   # ClearVisited
            for (r, h) in group:
                visited[pbs.wordoff(r, h)] = 1          # CountMatchGroup marks the group
            for slot, pr in planner_stack_image(board_words, land, a.ball).items():
                clobber[slot] = pr                      # ...and overwrites shallow scan frames
            cell_s, grp_s = str(land), len(group)
        else:
            cell_s, grp_s = '(scoring done)', 0         # planner idle: no clear, no clobber

        info = pbs.step_frame(board_words, visited, scan)
        depth = info['depth']
        sp = BASE - 6 * depth
        nclob = sum(1 for s in clobber if s < depth)
        print(f"{f:5} | {cell_s:15} {grp_s:3} |  {info['bodies']:4}  {info['outcome']:8} "
              f"{depth:4}  ${sp:04X}  {info['newly_marked']:4}  {nclob:4}")
        if info['outcome'] == 'complete':
            print("scan completed"); break

    # reported stack: the scan's own frames with the planner's clobber overlaid
    # on the shallow (near-base) slots -- this is the actual stack memory.
    reported = [list(fr) for fr in scan['stack']]
    for slot, (pos, row) in clobber.items():
        if slot < len(reported):
            reported[slot][0], reported[slot][1] = pos, row
    print(f"\nfinal stack: {len(reported)} frames, "
          f"{sum(1 for s in clobber if s < len(reported))} clobbered by the planner "
          f"(nearest the base). innermost first:")
    for pos, row, ci in reversed(reported):
        print(f"   ({row:2},{pos:3})  ci={ci}")

    scan['clobber'] = {str(k): list(v) for k, v in clobber.items()}
    if a.out_state:
        json.dump(scan, open(a.out_state, 'w'))
    if a.out_visited:
        open(a.out_visited, 'wb').write(bytes(visited))


if __name__ == '__main__':
    main()
