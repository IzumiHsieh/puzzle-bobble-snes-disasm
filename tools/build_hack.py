#!/usr/bin/env python3
"""Build a hack that has its own folder in hacks (standard library only).

usage: python3 tools/build_hack.py NAME [--prepare]    or: make hack HACK=NAME

The hack gets its own copy of the project in build/hacks/NAME, with freshly extracted assets. So
the `assets` folder is not touched, and the original game and any number of hacks can be built
side by side. These parts of hacks/NAME are used, and all of them are optional:

- cfg, include, src, tools: files that replace those of the project, or new ones
- hack.py: runs in the copy and can change the extracted assets there
- assets: files that replace the extracted ones
- levels.json: the levels that are not the original ones

--prepare stops before the ROM is built. The level editor uses that for the pictures.
"""
import json
import os
import re
import shutil
import subprocess
import sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
HACKS = 'hacks'
SOURCES = 'cfg', 'include', 'src', 'tools'
NAME = re.compile(r'[A-Za-z0-9][A-Za-z0-9_-]*')
ROM = 'puzzle-bobble'


class HackError(Exception):
    pass


def names():
    """The hacks in this project."""
    found = sorted(os.listdir(HACKS)) if os.path.isdir(HACKS) else []
    return [n for n in found if NAME.fullmatch(n) and os.path.isdir(os.path.join(HACKS, n))]


def check(name):
    if name == ROM:
        raise HackError('"%s" is the name of the original ROM, use another one' % name)
    if name not in names():
        raise HackError('there is no folder hacks/%s with that name. Hacks in this project: %s'
                        % (name, ', '.join(names()) or 'none'))


def levels_path(name):
    return '%s/%s/levels.json' % (HACKS, name)


def work_dir(name):
    """The copy of the project for the hack."""
    return 'build/hacks/' + name


def rom_path(name):
    return 'build/rom/%s.sfc' % name


def original_levels(name):
    with open(work_dir(name) + '/original_levels.json') as f:
        return json.load(f)


def all_levels(name, text):
    """The original levels with those of the hack in their place. text: contents of levels.json"""
    levels = json.loads(text) if text.strip() else {}
    if not isinstance(levels, dict):
        raise ValueError('the file must be a list of levels in { }')
    return {**original_levels(name), **levels}


def changed_levels(name, levels):
    """Only the levels that are not the original ones, so that the file has no original data."""
    original = original_levels(name)
    return {n: level for n, level in levels.items() if level != original.get(n)}


def run(command, folder, **more):
    # started by make, another make would take these as orders from there
    env = {k: v for k, v in os.environ.items()
           if k not in ('MAKEFLAGS', 'MFLAGS', 'MAKELEVEL', 'HACK')}
    sys.stdout.flush()
    if subprocess.run(command, cwd=folder, env={**env, **more}).returncode:
        raise HackError('the hack was not built. The reason is above')


def overlay(source, target):
    if os.path.isdir(source):
        shutil.copytree(source, target, dirs_exist_ok=True,
                        ignore=shutil.ignore_patterns('__pycache__'))


def prepare(name):
    """Make the copy of the project, with the extracted assets and the changes of the hack."""
    source, out = os.path.join(HACKS, name), work_dir(name)
    shutil.rmtree(out, ignore_errors=True)
    os.makedirs(out)
    shutil.copy2('Makefile', out)
    for folder in SOURCES + ('vanilla',):
        overlay(folder, os.path.join(out, folder))
    for folder in SOURCES:
        overlay(os.path.join(source, folder), os.path.join(out, folder))
    run(['make', 'assets/.ripped'], out)
    levels = out + '/assets/levels/levels.json'
    shutil.copy2(levels, out + '/original_levels.json')

    script = os.path.abspath(os.path.join(source, 'hack.py'))
    if os.path.exists(script):
        run([sys.executable, script], out, PYTHONPATH=os.path.abspath(out + '/tools'),
            PYTHONDONTWRITEBYTECODE='1')
    overlay(source + '/assets', out + '/assets')
    if os.path.exists(levels_path(name)):
        try:
            with open(levels_path(name), encoding='utf-8-sig') as f:
                merged = all_levels(name, f.read())
        except ValueError as e:
            raise HackError('%s: %s' % (levels_path(name), e))
        with open(levels, 'w') as f:
            json.dump(merged, f, indent=1)


def build(name):
    prepare(name)
    run(['make', '-j%d' % (os.cpu_count() or 1)], work_dir(name))
    os.makedirs('build/rom', exist_ok=True)
    shutil.copy2('%s/build/rom/%s.sfc' % (work_dir(name), ROM), rom_path(name))
    print('The hack is in ' + rom_path(name))


def main():
    args = [a for a in sys.argv[1:] if a != '--prepare']
    os.chdir(ROOT)
    if len(args) != 1:
        sys.exit('which hack? For example: make hack HACK=%s\nHacks in this project: %s'
                 % ((names() or ['name'])[0], ', '.join(names()) or 'none'))
    try:
        check(args[0])
        (prepare if '--prepare' in sys.argv else build)(args[0])
    except HackError as e:
        sys.exit(str(e))


if __name__ == '__main__':
    main()
