#!/usr/bin/env python3
"""Build the sunset hack in build/sunset (make sunset).

The hack gets its own copy of the project there, with freshly extracted assets. So your own
`assets` folder stays as it is, and `make verify` goes on working.
"""
import json
import os
import shutil
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
OUT = os.path.join(ROOT, 'build', 'sunset')
COPY = 'Makefile', 'cfg', 'include', 'src', 'tools', 'vanilla'
LEVELS = os.path.join(HERE, 'levels.json')          # only the ones that are not the original
ORIGINAL = os.path.join(OUT, 'original_levels.json')


def make(*targets):
    env = {k: v for k, v in os.environ.items() if k not in ('MAKEFLAGS', 'MFLAGS', 'MAKELEVEL')}
    if subprocess.run(['make', *targets], cwd=OUT, env=env).returncode:
        sys.exit('the hack was not built. The reason is above')


def add_levels(text):
    """All levels: the original ones with those of the hack in their place."""
    with open(ORIGINAL) as f:
        return {**json.load(f), **json.loads(text)}


def prepare():
    """Copy the project, extract the assets and put those of the hack in."""
    from demos import change_demos
    from recolor import recolor
    shutil.rmtree(os.path.join(OUT, 'assets'), ignore_errors=True)
    for name in COPY:
        source, target = os.path.join(ROOT, name), os.path.join(OUT, name)
        if os.path.isdir(source):
            shutil.rmtree(target, ignore_errors=True)
            shutil.copytree(source, target, ignore=shutil.ignore_patterns('__pycache__'))
        else:
            os.makedirs(OUT, exist_ok=True)
            shutil.copy2(source, target)
    make('assets/.ripped')
    here = os.getcwd()
    os.chdir(OUT)
    recolor()
    change_demos()
    os.chdir(here)
    shutil.copytree(os.path.join(HERE, 'assets'), os.path.join(OUT, 'assets'), dirs_exist_ok=True)
    levels = os.path.join(OUT, 'assets', 'levels', 'levels.json')
    shutil.copy2(levels, ORIGINAL)
    with open(LEVELS, encoding='utf-8-sig') as f:
        try:
            merged = add_levels(f.read())
        except (ValueError, TypeError) as e:
            sys.exit('hack/levels.json: %s' % e)
    with open(levels, 'w') as f:
        json.dump(merged, f, indent=1)


def main():
    prepare()
    make('-j%d' % (os.cpu_count() or 1))
    rom = os.path.join(ROOT, 'build', 'rom', 'sunset.sfc')
    os.makedirs(os.path.dirname(rom), exist_ok=True)
    shutil.copy2(os.path.join(OUT, 'build', 'rom', 'puzzle-bobble.sfc'), rom)
    print('The hack is in build/rom/sunset.sfc')


if __name__ == '__main__':
    main()
