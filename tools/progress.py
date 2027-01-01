"""Count the routines and data blocks that still have no name, and update README.md.

usage: python3 tools/progress.py

A routine is a "; [ Name ]" header in src. It has no name yet if it is called L_ and its
address. The same goes for data labels called D_ and their address.
"""
import glob
import os
import re

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
AREAS = (('game', 'gameplay'), ('system', 'system, sound, computer player'),
         ('demo', 'demos, bonuses'), ('menu', 'title, menus, ending'))
START, END = '<!-- progress: written by "make progress" -->', '<!-- /progress -->'


def source(area):
    paths = sorted(glob.glob(os.path.join(ROOT, 'src', area, '**', '*.asm'), recursive=True))
    return ''.join(open(path, encoding='utf-8').read() for path in paths)


def percent(part, total):
    # rounded down, so that 100% means finished
    return '%d%%' % (100 * part // total)


def report():
    rows, all_total, all_unnamed = [], 0, 0
    for area, what in AREAS:
        names = re.findall(r'^; \[ (\w+) \]', source(area), re.M)
        unnamed = sum(bool(re.fullmatch(r'L_[0-9A-F]{6}', name)) for name in names)
        rows.append((('`src/%s`' % area), what, len(names), unnamed))
        all_total += len(names)
        all_unnamed += unnamed
    blocks = len(re.findall(r'^D_[0-9A-F]{6}:', source('.'), re.M))
    lines = ['**%d of %d routines have no name yet** (%s named).'
             % (all_unnamed, all_total, percent(all_total - all_unnamed, all_total)), '',
             '| Part | Contents | Routines | Unnamed | Named |', '|---|---|---|---|---|']
    for path, what, total, unnamed in rows:
        lines.append('| %s | %s | %d | %d | %s |'
                     % (path, what, total, unnamed, percent(total - unnamed, total)))
    lines += ['', '%d data labels have no name yet either.' % blocks]
    return '\n'.join(lines)


def main():
    path = os.path.join(ROOT, 'README.md')
    with open(path, encoding='utf-8') as f:
        text = f.read()
    before, rest = text.split(START)
    after = rest.split(END)[1]
    new = before + START + '\n' + report() + '\n' + END + after
    if new != text:
        with open(path, 'w', encoding='utf-8', newline='\n') as f:
            f.write(new)
    print(report())


if __name__ == '__main__':
    main()
