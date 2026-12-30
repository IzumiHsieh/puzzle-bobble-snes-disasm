#!/usr/bin/env python3
"""Simulate the Dance glitch: the planner's CountMatchGroup colliding with the
colour mask scan on the shared wBoardVisited, frame by frame.

  python3 pb_dance.py PATHS.json BOARD --angle N --ball N --frames N
                      [--parity 0|1] [--state SCAN.json] [--out-state ...] [--out-visited ...]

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

The planner scores reachable cells in ascending board-word order, as
CpuScoreCells does; --angle picks the cell scoring starts from (its landing
cell), --ball is the current ball it drops. Once the cells run out the planner
stops clearing and the scan just finishes. --state is the scan's parked
recursion stack (pb_scan.py's format); omit it to start the scan fresh with one
MaskScanStart frame before the glitch frames. See notes/findings.md,
"The Dance glitch".

Checked frame-by-frame against the ROM in Snes9x: the visited array, the stack
pointer (the descent) and the deep stack frames match exactly. One caveat it
does NOT model: CountMatchGroup runs on the same private stack, so each frame it
also overwrites the few shallowest frames (nearest MatchStackBase, up to its own
flood depth) of the parked scan stack with its own abandoned frames. That is
confined to the oldest/high-address end and never touches the descent, the
marks, or the deep frames heading for the ACE target -- but the stack contents
this tool reports for those top few frames are the scan's own, not the ROM's
clobbered bytes.
"""
import argparse, json, os, importlib.util, sys

_D = os.path.dirname(os.path.abspath(__file__))


def _load(name):
    spec = importlib.util.spec_from_file_location(name, os.path.join(_D, name + '.py'))
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    return m


pbm = _load('pb_match')   # shoot(), match_group(), load()
pbs = _load('pb_scan')    # load_board(), step_frame(), wordoff(), rc()


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('paths')
    ap.add_argument('board')
    ap.add_argument('--angle', type=int, required=True, choices=range(4, 125))
    ap.add_argument('--ball', type=int, required=True, choices=range(1, 9))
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

    # reachable cells (the ROM's nonzero wCpuAngleByCell), scored in word order
    reach = set()
    for ang in range(4, 125):
        _, _, land = pbm.shoot(paths, board_dict, ang, p)
        reach.add(pbs.wordoff(land[0], land[1]))
    _, _, start_land = pbm.shoot(paths, board_dict, a.angle, p)
    start_off = pbs.wordoff(start_land[0], start_land[1])
    candidates = [o for o in sorted(reach) if o >= start_off]

    # scan state: resume from --state, or start fresh (one MaskScanStart frame)
    visited = bytearray(256)
    if a.state:
        scan = json.load(open(a.state))
        scan.setdefault('mask', [])
        scan.setdefault('parity', p)
    else:
        scan = {'stack': [[(p ^ 11) & 1, 11, -1]], 'mask': [], 'parity': p}
        pbs.step_frame(board_words, visited, scan)     # MaskScanStart parks the stack

    print(f"parity {p}  ball {a.ball}  start angle {a.angle} -> cell {start_land}  "
          f"{len(candidates)} cells to score")
    print("frame | planner cell      grp | scan: visits yield  depth   SP     newly")
    for f in range(a.frames):
        if f < len(candidates):
            off = candidates[f]
            land = pbs.rc(off, p)
            placed = dict(board_dict); placed[land] = a.ball
            group = pbm.match_group(placed, land, a.ball, 0)
            visited = bytearray(256)                   # ClearVisited
            for (r, h) in group:
                visited[pbs.wordoff(r, h)] = 1          # CountMatchGroup marks the group
            cell_s, grp_s = str(land), len(group)
        else:
            cell_s, grp_s = '(scoring done)', 0         # planner idle: no clear, visited carries

        info = pbs.step_frame(board_words, visited, scan)
        depth = info['depth']
        sp = BASE - 6 * depth
        print(f"{f:5} | {cell_s:15} {grp_s:3} |  {info['bodies']:4}  {info['outcome']:8} "
              f"{depth:4}  ${sp:04X}  {info['newly_marked']:4}")
        if info['outcome'] == 'complete':
            print("scan completed"); break

    if a.out_state:
        json.dump(scan, open(a.out_state, 'w'))
    if a.out_visited:
        open(a.out_visited, 'wb').write(bytes(visited))


if __name__ == '__main__':
    main()
