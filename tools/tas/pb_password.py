#!/usr/bin/env python3
"""Puzzle Bobble (SNES, J) password decoder/encoder ($8F:9004).

  python3 pb_password.py decode C1 C2 C3 C4 C5 C6     # characters 0-31
  python3 pb_password.py encode ROUND DEATHS [--key K]

While the password screen is open, the six characters are 16-bit words at
  $7E:052A, 052C, 052E, 0530, 0532, 0534   ($20 = blank)
$7E:04D8 is the code under the cursor, $7E:04EC the text position.
$7E:0536-0540 holds the last submitted entry.
"""
import argparse

# DEATHS: total stages lost in the run ($7E:09F8; the game stops counting at 99)
# order in which the 25 bits are taken: characters 5,4,3,2,1,5,4,... (LSB of each first)
ORDER = [(4 - i % 5, i // 5) for i in range(25)]

def checksum(rnd, deaths):
    return (sum((rnd >> s) & 15 for s in (0, 4)) +
            sum((deaths >> s) & 15 for s in (0, 4, 8))) & 0x7F

def decode(chars):
    """Return (round, deaths), or None if the game rejects the password."""
    v = [c ^ chars[5] for c in chars[:5]]
    bits = 0
    for char, bit in ORDER:
        bits = bits << 1 | (v[char] >> bit) & 1
    check, deaths, rnd = bits >> 18, (bits >> 7) & 0x7FF, bits & 0x7F
    ok = check == checksum(rnd, deaths) and 1 <= rnd <= 100 and 1 <= deaths <= 999
    return (rnd, deaths) if ok else None

def encode(rnd, deaths, key=0):
    bits = checksum(rnd, deaths) << 18 | deaths << 7 | rnd
    v = [0]*5
    for i, (char, bit) in enumerate(ORDER):
        v[char] |= ((bits >> (24 - i)) & 1) << bit
    return [c ^ key for c in v] + [key]

def main():
    ap = argparse.ArgumentParser()
    sub = ap.add_subparsers(dest='cmd', required=True)
    d = sub.add_parser('decode'); d.add_argument('chars', type=lambda s: int(s, 0), nargs=6)
    e = sub.add_parser('encode'); e.add_argument('round', type=int); e.add_argument('deaths', type=int)
    e.add_argument('--key', type=int, default=0, choices=range(32), metavar='0-31')
    a = ap.parse_args()
    if a.cmd == 'decode':
        if not all(0 <= c < 32 for c in a.chars):
            ap.error('characters are 0-31')
        r = decode(a.chars)
        print('rejected' if r is None else f'round {r[0]}, deaths {r[1]}')
    else:
        if not (1 <= a.round <= 100 and 1 <= a.deaths <= 999):
            ap.error('round is 1-100, deaths is 1-999')
        print(*encode(a.round, a.deaths, a.key))

if __name__ == '__main__':
    main()
