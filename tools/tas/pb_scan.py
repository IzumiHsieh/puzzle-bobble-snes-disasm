#!/usr/bin/env python3
"""Run one frame of the colour mask scan (color_mask.asm), recursion stack and all.

  python3 pb_scan.py BOARD [--parity 0|1] [--state STATE.json] [--visited VIS.bin]
                          [--out-state STATE.json] [--out-visited VIS.bin]

The scan (MaskScanStart / MaskScanResume -> MaskScanVisit) is a recursive
hex-grid flood that marks every cell it reaches in wBoardVisited and OR-s the
colour of each occupied cell into the mask. It runs on the 65816 stack and
yields after 96 visits (95 bodies; the 96th call yields), leaving its pending
call chain parked on the private stack to resume next frame. This reproduces
exactly one such frame:

  input  = board + the parked recursion stack + the visited array
  output = the recursion stack and visited array after the 96-visit budget

Feed --out-state / --out-visited back in as --state / --visited to step frame by
frame. With no --state it starts fresh (MaskScanStart): clears the visited
slice and seeds the flood at row 11, pos (wRowParity ^ 11) & 1 -- see
docs/glitches/flood-fills.md, "Scan coordinates and edges" for why the seed parity tracks
the board.

STATE.json records the stack as a list of [pos, row, ci] frames (ci = next
child to dispatch: -1 not yet entered, 0-5 dispatching that neighbour, 6 done),
innermost last -- the same chain the ROM parks on the private page. BOARD and
--parity/--visited use pb_solver.py's formats (256-byte $7F:D200 / $7F:D400
dumps, or a text board). page 0 (player 1).
"""
import argparse, json, sys

BUDGET = 96     # MaskScanVisit yields when the entry counter would reach 96
SEED_ROW = 11   # MaskScanStart: lda #$000b

# the six @visitNeighbors children, in dispatch order (same as MatchVisit/FloodAttached)
CHILD = [(-2, 0), (2, 0), (-1, -1), (1, -1), (-1, 1), (1, 1)]


def wordoff(row, pos):
    return ((row << 4) | (pos & 0xff)) & 0x1fe      # page 0; drops the parity bit


def rc(off, p):                                      # word offset -> (row, pos)
    r = off >> 4
    return r, (off & 14) | ((r ^ p) & 1)


def load_board(name, p):
    raw = open(name, 'rb').read()
    words = [0] * 128
    if len(raw) == 256:
        for i in range(0, 256, 2):
            words[i >> 1] = raw[i] | raw[i + 1] << 8
        return words
    for r, line in enumerate(raw.decode().splitlines()[:14]):
        for h, ch in enumerate(line[:15]):
            if ch in '. ':
                continue
            if h % 2 != (r ^ p) & 1:
                sys.exit(f'row {r}, pos {h}: wrong parity (check --parity)')
            words[wordoff(r, h) >> 1] = 0xFFFF if ch == '#' else int(ch, 16)
    return words


def load_visited(name):
    v = bytearray(256)
    if name:
        raw = open(name, 'rb').read()
        v[:len(raw)] = raw[:256]
    return v


def enter(pos, row, board, visited, mask):
    """MaskScanVisit body for one cell. Returns 'recurse' (reaches
    @visitNeighbors) or 'stop' (leaf: out of bounds / already visited / wall /
    occupied). Marks and harvests exactly as the ROM does."""
    if pos == -1 or pos == 15:
        return 'recurse'                 # quirk: @visitNeighbors without marking, no row check
    if pos < -1 or pos > 15:
        return 'stop'                    # MaskScanStop (pos <= -2 or >= 16)
    if row < 0 or row >= 14:
        return 'stop'                    # MaskScanStop (row out of 0..13)
    off = wordoff(row, pos)
    if visited[off] or visited[off + 1]:
        return 'stop'                    # @done: already visited (no re-mark)
    visited[off] = 1                     # MARK (16-bit 1; low byte is enough to flag)
    v = board[off >> 1]
    if v == 0:
        return 'recurse'                 # empty -> @visitNeighbors
    if v & 0x8000:
        return 'stop'                    # wall/border (negative): @done, no colour
    mask.add(v)                          # occupied: OR colour into the mask, @done
    return 'stop'


def step_frame(board, visited, state, mem=None):
    """Advance the scan by one 96-visit frame. Mutates visited and state.

    mem, if given, records what is written to the stack: {level: (pos, row, ci)},
    ci being the child whose call pushed it. Entries stay after the call returns,
    like the bytes in RAM."""
    stack = state['stack']
    mask = set(state['mask'])
    budget = bodies = 0
    marked_before = sum(1 for i in range(0, 256, 2) if visited[i] or visited[i + 1])
    outcome = 'complete'
    while stack:
        top = stack[-1]
        pos, row, ci = top
        if ci == -1:                     # a call that has been dispatched but not entered
            budget += 1
            if budget == BUDGET:         # the 96th entry yields, body not run
                outcome = 'yielded'
                break
            bodies += 1
            if enter(pos, row, board, visited, mask) == 'recurse':
                top[2] = 0               # reached @visitNeighbors: now open
            else:
                stack.pop()              # leaf: this call returns immediately
        elif ci >= 6:
            stack.pop()                  # all six children done: return to parent
        else:
            cp, cr = pos + CHILD[ci][0], row + CHILD[ci][1]
            top[2] = ci + 1              # parent resumes at the next child after this returns
            stack.append([cp, cr, -1])   # dispatch child ci (push its args; jsr)
            if mem is not None:
                mem[len(stack) - 1] = (cp, cr, ci)
    state['stack'] = stack
    state['mask'] = sorted(mask)
    marked_after = sum(1 for i in range(0, 256, 2) if visited[i] or visited[i + 1])
    return dict(bodies=bodies, outcome=outcome,
                newly_marked=marked_after - marked_before, depth=len(stack))


def render(board, visited, state, p):
    rows = 14
    out = []
    for r in range(rows):
        cells = []
        for h in range(15):
            if h % 2 != (r ^ p) & 1:
                continue
            off = wordoff(r, h)
            v = board[off >> 1]
            ch = '.' if v == 0 else ('#' if v & 0x8000 else '%x' % v)
            cells.append(f'[{ch}]' if (visited[off] or visited[off + 1]) else f' {ch} ')
        if any(c.strip(' ') not in ('.', '') for c in cells) or r >= SEED_ROW:
            out.append('r%2d ' % r + ''.join(cells))
    return '\n'.join(out)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('board')
    ap.add_argument('--parity', type=int, choices=(0, 1), default=0)
    ap.add_argument('--state', help='STATE.json to resume from; omit to start fresh')
    ap.add_argument('--visited', help='256-byte wBoardVisited dump to resume from')
    ap.add_argument('--out-state', help='write the stack/mask state here for the next frame')
    ap.add_argument('--out-visited', help='write the 256-byte wBoardVisited here')
    a = ap.parse_args()

    board = load_board(a.board, a.parity)

    if a.state:
        state = json.load(open(a.state))
        state.setdefault('mask', [])
        visited = load_visited(a.visited)
        fresh = False
    else:
        # MaskScanStart: clear the visited slice, seed at row 11 / parity pos
        seed_pos = (a.parity ^ SEED_ROW) & 1
        state = {'stack': [[seed_pos, SEED_ROW, -1]], 'mask': [], 'parity': a.parity}
        visited = bytearray(256)
        fresh = True

    p = state.get('parity', a.parity)
    info = step_frame(board, visited, state)

    base = 0x1BFF                              # P1 private-stack base (P2 = $13FF)
    sp = base - 6 * info['depth']
    print(f"start:    {'fresh (MaskScanStart)' if fresh else 'resume'}  parity {p}")
    print(f"this frame: {info['bodies']} visits run, {info['outcome']}, "
          f"{info['newly_marked']} cells newly marked")
    print(f"stack after: {info['depth']} frames "
          f"({6*info['depth']} bytes, SP ~ ${sp:04X})   mask colours: {state['mask']}")
    print("stack (outermost first; ci = next child, -1 = pending):")
    for pos, row, ci in state['stack']:
        print(f"   ({row:2},{pos:3})  ci={ci}")
    print()
    print(render(board, visited, state, p))

    if a.out_state:
        json.dump(state, open(a.out_state, 'w'))
    if a.out_visited:
        open(a.out_visited, 'wb').write(bytes(visited))


if __name__ == '__main__':
    main()
