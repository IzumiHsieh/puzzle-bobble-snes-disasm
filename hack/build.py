#!/usr/bin/env python3
"""Build the sunset hack in build/sunset (make sunset).

The hack gets its own copy of the project there, with freshly extracted assets. So your own
`assets` folder stays as it is, and `make verify` goes on working.
"""
import os
import shutil
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
OUT = os.path.join(ROOT, 'build', 'sunset')
COPY = 'Makefile', 'cfg', 'include', 'src', 'tools', 'vanilla'


def main():
    shutil.rmtree(os.path.join(OUT, 'assets'), ignore_errors=True)
    for name in COPY:
        source, target = os.path.join(ROOT, name), os.path.join(OUT, name)
        if os.path.isdir(source):
            shutil.rmtree(target, ignore_errors=True)
            shutil.copytree(source, target, ignore=shutil.ignore_patterns('__pycache__'))
        else:
            os.makedirs(OUT, exist_ok=True)
            shutil.copy2(source, target)
    env = {k: v for k, v in os.environ.items() if k not in ('MAKEFLAGS', 'MFLAGS', 'MAKELEVEL')}

    def make(*targets):
        if subprocess.run(['make', *targets], cwd=OUT, env=env).returncode:
            sys.exit('the hack was not built. The reason is above')

    make('assets/.ripped')
    from recolor import recolor
    os.chdir(OUT)
    recolor()
    shutil.copytree(os.path.join(HERE, 'assets'), os.path.join(OUT, 'assets'), dirs_exist_ok=True)
    make('-j%d' % (os.cpu_count() or 1))
    rom = os.path.join(ROOT, 'build', 'rom', 'sunset.sfc')
    os.makedirs(os.path.dirname(rom), exist_ok=True)
    shutil.copy2(os.path.join(OUT, 'build', 'rom', 'puzzle-bobble.sfc'), rom)
    print('The hack is in build/rom/sunset.sfc')


if __name__ == '__main__':
    main()
