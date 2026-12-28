#!/usr/bin/env python3
"""Puzzle Bobble (SNES, J) password decoder/encoder ($8F:9004).

  python3 pb_password.py decode あいうえおか              # kana,
  python3 pb_password.py decode a i u e o ka              # romaji,
  python3 pb_password.py decode 0 1 2 3 4 5               # or codes 0-31
  python3 pb_password.py encode ROUND DEATHS [--key K]
  python3 pb_password.py table                            # code of each character

A character's code is its place in the on-screen grid, row by row. The blank
circle is $20.

While the password screen is open, the six characters are 16-bit words at
  $7E:052A, 052C, 052E, 0530, 0532, 0534   ($20 = blank)
$7E:04D8 is the code under the cursor, $7E:04EC the text position.
$7E:0536-0540 holds the last submitted entry.
"""
import argparse

# DEATHS: total stages lost in the run ($7E:09F8; the game stops counting at 99)
# order in which the 25 bits are taken: characters 5,4,3,2,1,5,4,... (LSB of each first)
ORDER = [(4 - i % 5, i // 5) for i in range(25)]

KANA = 'あいうえおかきくけこさしすせそたちつてとなにぬねのはひふへほまみ'
ROMAJI = ('a i u e o ka ki ku ke ko sa shi su se so ta chi tsu te to '
          'na ni nu ne no ha hi fu he ho ma mi').split()
ALIASES = {'si': 'shi', 'ti': 'chi', 'tu': 'tsu', 'hu': 'fu'}

def parse(words):
    """Six character codes from kana, romaji or numbers."""
    codes = []
    for word in words:
        if all(c in KANA for c in word):
            codes += [KANA.index(c) for c in word]
            continue
        name = ALIASES.get(word.lower(), word.lower())
        if name in ROMAJI:
            codes.append(ROMAJI.index(name))
        else:
            value = int(word, 0)                # ValueError if it is none of these
            if not 0 <= value < 32:
                raise ValueError(word)
            codes.append(value)
    if len(codes) != 6:
        raise ValueError('need six characters')
    return codes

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
    d = sub.add_parser('decode'); d.add_argument('chars', nargs='+')
    sub.add_parser('table')
    e = sub.add_parser('encode'); e.add_argument('round', type=int); e.add_argument('deaths', type=int)
    e.add_argument('--key', type=int, default=0, choices=range(32), metavar='0-31')
    a = ap.parse_args()
    if a.cmd == 'table':
        for code, (kana, name) in enumerate(zip(KANA, ROMAJI)):
            print(f'{code:2}  0x{code:02X}  {kana}  {name}')
    elif a.cmd == 'decode':
        try:
            codes = parse(a.chars)
        except ValueError:
            ap.error('give six characters: kana, romaji or codes 0-31')
        r = decode(codes)
        print('rejected' if r is None else f'round {r[0]}, deaths {r[1]}')
    else:
        if not (1 <= a.round <= 100 and 1 <= a.deaths <= 999):
            ap.error('round is 1-100, deaths is 1-999')
        codes = encode(a.round, a.deaths, a.key)
        print(''.join(KANA[c] for c in codes))
        print(*(ROMAJI[c] for c in codes))
        print(*codes)

if __name__ == '__main__':
    main()
