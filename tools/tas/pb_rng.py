#!/usr/bin/env python3
"""Predict the Puzzle Bobble (SNES, J) RNG seed in one-player mode.

  python3 pb_rng.py BOARD --seed S --spot P --timer T --step N [--frames 60]
                    [--pause START:LENGTH ...] [--parity 0|1] [--glint-first]

Read at a frame boundary:  --seed $7E:0332  --spot $7E:09E0 (16 bit)
                           --timer $7E:09D8 --step $7E:09D4
BOARD: 256-byte dump of $7F:D200, or a text board as used by pb_solver.py.
Each frame: vblank advances the seed, then player 1's glint, then player 2's.
Use --glint-first if your values were read between the vblank call and the glint.
Assumes the board does not change, no lag frames, and player 2's board is empty.
"""
import argparse

DELAYS = [6, 6, 6, 0]                                   # table $80:FD63

def rng(s):
    return (5*s + 1) & 0xFFFF

def load(name, parity):
    """Return the set of occupied cell offsets."""
    raw = open(name, 'rb').read()
    if len(raw) == 256:
        return {i for i in range(0, 256, 2) if raw[i] or raw[i+1]}
    cells = set()
    for r, line in enumerate(raw.decode().splitlines()[:14]):
        for h, ch in enumerate(line[:15]):
            if ch not in '. ':
                if h % 2 != (r ^ parity) & 1:
                    raise SystemExit(f'row {r}, position {h}: wrong parity (check --parity)')
                cells.add(16*r + (h & ~1))
    return cells

class Glint:                                            # $80:FCE4, player 1
    def __init__(self, spot, timer, step):
        self.spot, self.timer, self.step = spot, timer, step

    def update(self, cells, seed):
        if self.spot in cells and self.timer:
            self.timer -= 1
            if self.timer:
                return seed, False
            self.step += 1
            self.timer = DELAYS[self.step]
            if self.timer:
                return seed, False
        seed = rng(seed)
        self.spot = ((seed & 0x7F)*2) % 0xA0 + 0x10
        self.step, self.timer = 0, DELAYS[0]
        return seed, True

def simulate(cells, seed, glint, frames, paused=(), glint_first=False):
    """Yield (frame, seed, number of calls, player 1 picked a new spot)."""
    for f in range(1, frames+1):
        calls, picked = 0, False
        running = f not in paused

        def game():
            nonlocal seed, calls, picked
            if running:
                seed, picked = glint.update(cells, seed)
                seed = rng(seed)                        # player 2: empty board, always picks
                calls += picked + 1

        def vblank():
            nonlocal seed, calls
            seed = rng(seed)
            calls += 1

        for part in ((game, vblank) if glint_first else (vblank, game)):
            part()
        yield f, seed, calls, picked

def main():
    num = lambda s: int(s, 0)
    ap = argparse.ArgumentParser()
    ap.add_argument('board')
    for n in ('seed', 'spot', 'timer', 'step'):
        ap.add_argument('--'+n, type=num, required=True)
    ap.add_argument('--frames', type=int, default=60)
    ap.add_argument('--pause', action='append', default=[], metavar='START:LENGTH')
    ap.add_argument('--parity', type=int, choices=(0, 1), default=0)
    ap.add_argument('--glint-first', action='store_true')
    a = ap.parse_args()
    paused = set()
    for p in a.pause:
        start, length = map(int, p.split(':'))
        paused.update(range(start, start+length))
    glint = Glint(a.spot & 0xFF, a.timer, a.step)
    print('frame  seed   calls  note')
    for f, seed, calls, picked in simulate(load(a.board, a.parity), a.seed, glint,
                                           a.frames, paused, a.glint_first):
        note = 'paused' if f in paused else f'new spot 0x{glint.spot:02X}' if picked else ''
        print(f'{f:5}  {seed:04X}   {calls:5}  {note}')

if __name__ == '__main__':
    main()
