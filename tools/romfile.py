"""Shared helpers for finding and reading ROM files."""

import glob
import os
import sys

ROM_SIZE = 0x80000


def find_vanilla():
    paths = []
    for ext in ('sfc', 'smc', 'SFC', 'SMC'):
        paths += glob.glob(os.path.join('vanilla', '*.' + ext))
    paths = sorted(set(paths))
    if not paths:
        sys.exit('No ROM found. Copy your Puzzle Bobble (J) ROM into "vanilla".')
    if len(paths) > 1:
        sys.exit('More than one ROM in "vanilla", please keep only one:\n  '
                 + '\n  '.join(paths))
    return paths[0]


def read_rom(path):
    """Read a ROM file, skipping a 512-byte copier header if there is one."""
    with open(path, 'rb') as f:
        data = f.read()
    if len(data) % 0x8000 == 0x200:
        data = data[0x200:]
    return data


def parse_range(text):
    """'0x808000-0x80FFFF' -> (file offset, size)"""
    start, end = (int(s, 16) for s in text.split('-'))
    return snes_to_pc(start), end - start + 1


def snes_to_pc(addr):
    return ((addr >> 16) & 0x7F) * 0x8000 + (addr & 0x7FFF)
