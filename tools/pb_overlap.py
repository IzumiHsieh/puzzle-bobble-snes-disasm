#!/usr/bin/env python3
"""pb_overlap.py - co-resident DFS stack-overlap simulator, Puzzle Bobble (J) SNES.

Models the two 65816 DFS routines sharing player 1 private stack page (top $1BFF,
table $80:D66A[0]) in survival mode:

  SCAN    reachable-colors flood, state 9, entry $80:D689, body $80:D6E2.
          Capped: direct-page counter $D8, CMP #$60 = 96 node visits/frame, then
          saves SP to $BA (SEC RTL) and resumes next frame via saved SP at
          $089E,Y.  Seeds ONCE per activation ($0892,Y): pos = ($0856,X XOR 11)&1
          (parity, 0 or 1), row = 11.
          Classify ($80:D6E4): pos=$FFFF or pos=16 -> EXPAND (quirk: NO mark);
          pos bit15 or >16 -> pop; row bit15 or >=14 -> pop; mark($D400)!=0 -> pop;
          mark<-1; color($D200)==0 -> expand, else leaf-pop, color bit ORed into $B4.
          Mark page ZEROED per activation (STA $7FD400+X + MVN), only ~$FE bytes
          (~8 rows) - knob zero_full.

  PLANNER group counter, entry $80:D466, body $80:D4B9 (CountMatchGroup).
          UNcapped: full recursion per call, TCS to $1BFF and back via $B8.
          Classify: pos bit15 -> pop; pos >= $0F -> pop; row < $DC (ceiling) -> pop;
          row >= $0E -> pop; color != $B2 (target) -> pop; mark != 0 -> pop;
          mark<-mark+1; INC $B4; expand 6 children.
          Dispatcher $85:F6A3: BMI on $0AC0 (state index into jump table $85:F6E5)
          skips planner body.

Both push 6-byte frames PHA pos; PHA row; JSR body -> [ret][row @$03,S][pos @$05,S],
same 6-neighbor child order: (pos-2,row) (pos+2,row) (pos-1,row-1) (pos+1,row-1)
(pos-1,row+1) (pos+1,row+1).  Cell index = ((row<<4)|pos|page) & $01FE (bit 0
dropped: half-positions fold onto whole cells) into $D200/$D400.

Success pattern: page low-water mark descending ~135 B/frame for tens of frames,
halting when a negative return word is written over $0AC0 (planner state) or while
sweeping the recorder block $0A6E..$0A96 (wDemoMode/wDemoRecord/wDemoInputPtr).
"""
from __future__ import annotations
import random, sys
sys.setrecursionlimit(1_000_000)

BASE        = 0x1BFF
PAGE_BOTTOM = 0x0800
SCAN_CAP    = 96
SCAN_RET_SEED = 0xD6CE
SCAN_RETS   = [0xD739, 0xD746, 0xD753, 0xD760, 0xD76D, 0xD77A]
PLAN_RET_SEED = 0xD4AE
PLAN_RETS   = [0xD4F6, 0xD503, 0xD510, 0xD51D, 0xD52A, 0xD537]
DELTAS      = [(-2, 0), (2, 0), (-1, -1), (1, -1), (-1, 1), (1, 1)]
IO_BAND     = (0x0A6E, 0x0A97)
PLAN_STATE  = 0x0AC0


class Paused(Exception):
    pass


class RanOff(Exception):
    pass


class Shared:
    """One RAM image for the shared stack page (sparse, default 0)."""
    def __init__(self, log=None):
        self.mem = {}
        self.log = log if log is not None else []
    def rd(self, a):
        return self.mem.get(a, 0) | (self.mem.get(a + 1, 0) << 8)
    def wr(self, a, v):
        self.mem[a] = v & 0xFF
        self.mem[a + 1] = (v >> 8) & 0xFF


class Board:
    """Colors ($D200) and marks ($D400), 16x16 index space, rows 0..13 used."""
    def __init__(self, rng, fill=0.5, ncolors=4, clustered=False):
        self.color = [[0]*16 for _ in range(16)]
        self.mark  = [[0]*16 for _ in range(16)]
        if clustered:
            # blob growth: realistic Puzzle Bobble clustering
            for r in range(14):
                for p in range(16):
                    if rng.random() < fill:
                        nb = [self.color[r+dr][p+dp]
                              for dp, dr in DELTAS
                              if 0 <= r+dr < 14 and 0 <= p+dp < 16
                              and self.color[r+dr][p+dp]]
                        self.color[r][p] = rng.choice(nb) if nb and rng.random() < 0.75 \
                            else rng.randint(1, ncolors)
        else:
            for r in range(14):
                for p in range(16):
                    if rng.random() < fill:
                        self.color[r][p] = rng.randint(1, ncolors)
        rows = [r for r in range(14) if any(self.color[r])]
        self.ceiling = min(rows) if rows else 0

    def mutate(self, rng, k=3, scroll=False):
        # survival dynamics between frames: balls pop (color->0), board scrolls
        occ = [(r, p) for r in range(14) for p in range(16) if self.color[r][p]]
        rng.shuffle(occ)
        for r, p in occ[:k]:
            self.color[r][p] = 0
        if scroll:
            self.color = [[rng.randint(1, 4) if rng.random() < 0.7 else 0]*16
                          for _ in range(2)] + self.color[:12] + [[0]*16]*2
            self.mark = [[0]*16 for _ in range(16)]
        rows = [r for r in range(14) if any(self.color[r])]
        self.ceiling = min(rows) if rows else 0
    @staticmethod
    def cell(row, pos):
        idx = ((row << 4) | pos) & 0x1FE
        return (idx >> 4) & 0xF, idx & 0xF


class Task:
    def __init__(self, sh, base=BASE):
        self.sh = sh
        self.base = base
        self.SP = base
    def pushw(self, v):
        self.SP -= 2
        if self.SP < PAGE_BOTTOM:
            raise RanOff()
        self.sh.wr(self.SP + 1, v)
    def frame(self):
        return self.sh.rd(self.SP + 3), self.sh.rd(self.SP + 5)  # row, pos
    def push_frame(self, ret, row, pos):
        self.pushw(pos)
        self.pushw(row)
        self.pushw(ret)
    def io_sweep(self, who, frame_no):
        lo, hi = self.SP + 1, self.SP + 6
        if lo <= PLAN_STATE <= hi:
            v = self.sh.rd(PLAN_STATE)
            self.sh.log.append(('plan_state_hit', frame_no, who, self.SP, v))
        a, b = IO_BAND
        if lo <= b and hi >= a:
            self.sh.log.append(('io_sweep', frame_no, who, self.SP,
                                self.sh.rd(0x0A6E), self.sh.rd(0x0A86),
                                self.sh.rd(0x0A94), self.sh.rd(0x0A96)))


class Scan(Task):
    def __init__(self, sh, rng, zero_full=True):
        super().__init__(sh)
        self.rng = rng
        self.zero_full = zero_full
        self.active = False
        self.seeded = False
        self.done = False
        self.steps = 0
        self.parity = 0
        self.b4 = 0
    def activate(self):
        self.active = True
        self.seeded = False
        self.done = False
        self.steps = 0
        self.b4 = 0
    def seed(self, board, frame_no):
        rows = 16 if self.zero_full else 8  # MVN clears only ~$FE bytes
        for r in range(rows):
            for p in range(16):
                board.mark[r][p] = 0
        self.SP = self.base
        pos = self.parity ^ 1
        self.push_frame(SCAN_RET_SEED, 11, pos)
        self.io_sweep('scan_seed', frame_no)
        self.seeded = True
        self.parity ^= 1
    def run_frame(self, board, frame_no):
        if not self.active or self.done:
            return
        if not self.seeded:
            self.seed(board, frame_no)
        self.steps = 0
        try:
            self.process(board, frame_no)
        except Paused:
            return  # SP parked mid-DFS; resume next frame
        self.SP = self.base  # PLA;PLA + TCS restore; state 10
        self.done = True
        self.active = False
    def process(self, board, frame_no):
        if self.steps >= SCAN_CAP:
            raise Paused()  # $D8 cap -> save SP, SEC RTL
        self.steps += 1
        row, pos = self.frame()
        p = (pos + 1) & 0xFFFF
        if p == 0 or pos == 16:
            self.quirks = getattr(self, 'quirks', 0) + 1
            self._expand(board, row, pos, frame_no)
        elif (pos & 0x8000) or pos > 16:
            pass
        elif (row & 0x8000) or row >= 14:
            pass
        else:
            r, c = Board.cell(row, pos)
            if board.mark[r][c]:
                pass
            else:
                board.mark[r][c] = 1
                if board.color[r][c] == 0:
                    self._expand(board, row, pos, frame_no)
                else:
                    self.b4 |= 1 << ((board.color[r][c] - 1) & 7)
        self.SP += 2  # RTS
    def _expand(self, board, row, pos, frame_no):
        for i, (dp, dr) in enumerate(DELTAS):
            self.push_frame(SCAN_RETS[i], (row + dr) & 0xFFFF, (pos + dp) & 0xFFFF)
            self.io_sweep('scan', frame_no)
            self.process(board, frame_no)
            self.SP += 4  # PLA;PLA


class Planner(Task):
    """Transient: TCS to BASE, one uncapped CountMatchGroup call, TCS back.
    Popped-frame bytes remain in the page; the scan re-reads them as frames
    when it resumes deeper than the planner peak.  That is the overlap."""
    def __init__(self, sh, rng, calls_per_frame=1):
        super().__init__(sh)
        self.rng = rng
        self.target = 1
        self.count = 0
        self.calls_per_frame = calls_per_frame
    def run_frame(self, board, frame_no):
        for _ in range(self.calls_per_frame):
            roots = [(r, p) for r in range(14) for p in range(16)
                     if board.color[r][p] == self.target]
            if not roots:
                return
            r, p = self.rng.choice(roots)
            self.SP = self.base
            self.count = 0
            self.push_frame(PLAN_RET_SEED, r, p)
            self.io_sweep('plan_seed', frame_no)
            self.process(board, frame_no)
            self.SP = self.base  # TCS back via $B8
    def process(self, board, frame_no):
        row, pos = self.frame()
        ok = False
        if not (pos & 0x8000) and pos < 0x0F:
            if row >= board.ceiling and row < 0x0E:
                r, c = Board.cell(row, pos)
                if board.color[r][c] == self.target and board.mark[r][c] == 0:
                    ok = True
        if ok:
            r, c = Board.cell(row, pos)
            board.mark[r][c] += 1
            self.count += 1
            for i, (dp, dr) in enumerate(DELTAS):
                self.push_frame(PLAN_RETS[i], (row + dr) & 0xFFFF, (pos + dp) & 0xFFFF)
                self.io_sweep('plan', frame_no)
                self.process(board, frame_no)
                self.SP += 4
        self.SP += 2


def ff_reset_marks(board):
    # $80:D53A FindFloating: COPY board to $D400, flood from ceiling row through
    # OCCUPIED cells zeroing what it reaches (falling detection). Consequence:
    # empty cells read 0 = "unvisited" for the scan -> it refloods them every
    # falling frame. Occupied-unreachable keep their color value (nonzero=visited).
    reach = [[False]*16 for _ in range(16)]
    stack = [(0, p) for p in range(16) if board.color[0][p]]
    for r, p in stack:
        reach[r][p] = True
    while stack:
        r, p = stack.pop()
        for dp, dr in DELTAS:
            nr, np_ = r+dr, p+dp
            if 0 <= nr < 14 and 0 <= np_ < 16 and not reach[nr][np_] \
                    and board.color[nr][np_]:
                reach[nr][np_] = True
                stack.append((nr, np_))
    for r in range(16):
        for p in range(16):
            v = board.color[r][p]
            board.mark[r][p] = 0 if (v == 0 or reach[r][p]) else v


def run(seed=0, fill=0.5, planner='transient', planner_every=1, order='scan_first',
        zero_full=True, max_frames=120, ncolors=4, clustered=False,
        mutate=0, scroll=False, repeat_activation=0, plan_calls=1, ff_reset=0):
    rng = random.Random(seed)
    log = []
    sh = Shared(log)
    board = Board(rng, fill, ncolors)
    scan = Scan(sh, rng, zero_full)
    scan.activate()
    plan = Planner(sh, rng, plan_calls) if planner != 'off' else None
    trace = []
    halt = None
    for f in range(max_frames):
        try:
            if order == 'scan_first':
                scan.run_frame(board, f)
                if plan and f % planner_every == 0:
                    plan.run_frame(board, f)
            else:
                if plan and f % planner_every == 0:
                    plan.run_frame(board, f)
                scan.run_frame(board, f)
        except RanOff:
            halt = ('ran_off', f)
            break
        if mutate or scroll:
            board.mutate(rng, k=mutate, scroll=scroll)
        if ff_reset and f % ff_reset == 0:
            ff_reset_marks(board)
        if repeat_activation and scan.done and f % repeat_activation == 0:
            scan.activate()
        low = min(scan.SP, plan.SP if plan else BASE)
        trace.append(low)
        for e in log:
            if e[0] == 'plan_state_hit' and e[2].startswith('scan') and (e[4] & 0x8000):
                halt = ('plan_state_negative', f, e)
        if halt:
            break
        if scan.done:
            break
    return {'trace': trace, 'halt': halt, 'scan_done': scan.done,
            'io_events': [e for e in log if e[0] == 'io_sweep'], 'log': log,
            'scan_quirks': getattr(scan, 'quirks', 0)}


if __name__ == '__main__':
    import json
    r = run(seed=int(sys.argv[1]) if len(sys.argv) > 1 else 0)
    print(json.dumps({k: v for k, v in r.items() if k != 'log'}))
