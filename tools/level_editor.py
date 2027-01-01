#!/usr/bin/env python3
"""Level editor: a page in the web browser (standard library only).

usage: python3 tools/level_editor.py [port] [--hack NAME]    or: make editor [HACK=NAME]

It runs a small web server that only this computer can reach. The page is
tools/editor/levels.html. It edits the levels of the original game in the assets folder, or those
of a hack in the hacks folder, and a menu on the page switches between them.
"""
import argparse
import hashlib
import json
import os
import re
import subprocess
import sys
import threading
import webbrowser
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import parse_qs, urlsplit

import build_hack
from layout_codec import WHEEL
from level_codec import COLORS, LevelError, decode, encode, warnings

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
PICTURE_NAMES = re.compile(r'(bubbles|backgrounds/bg\d\d|boxes/frame\d\d|boxes/launcher'
                           r'|sprites/arrow|hud/signs)\.png')
DEFAULT_PORT = 8642
LARGEST = 1 << 20               # bytes of a request

# (first round, last round, background, box, is the right pillar mirrored)
BLOCKS = ((1, 8, 0, 0, 1), (9, 15, 4, 4, 0), (16, 22, 2, 2, 0), (23, 29, 3, 3, 0),
          (30, 36, 8, 8, 0), (37, 43, 5, 5, 0), (44, 50, 7, 7, 1), (51, 57, 12, 12, 1),
          (58, 64, 9, 9, 0), (65, 71, 11, 11, 0), (72, 78, 10, 10, 1), (79, 85, 14, 11, 0),
          (86, 92, 6, 6, 1), (93, 99, 1, 1, 1), (100, 100, 13, 13, 0))


class Project:
    """The original game, with files in the assets folder."""
    levels, build, rom = 'assets/levels/levels.json', ['make'], 'build/rom/puzzle-bobble.sfc'
    data, pictures = 'assets/data', ['assets/graphics']

    def __init__(self):
        self.lock = threading.RLock()

    def get_ready(self):
        pass

    def read(self):
        with open(self.levels, 'rb') as f:
            return f.read()

    def parse(self, data):
        """All levels from the contents of the file."""
        return json.loads(data.decode('utf-8-sig'))

    def dump(self, levels):
        """The contents of the file for all levels."""
        return (json.dumps(levels, indent=1) + '\n').encode()


class Hack(Project):
    """A hack, with its own files in hacks/NAME. The other levels are the original ones, and
    what its scripts make is in its copy of the project."""
    def __init__(self, name):
        super().__init__()
        self.name, self.work = name, build_hack.work_dir(name)
        self.levels, self.rom = build_hack.levels_path(name), build_hack.rom_path(name)
        self.build = ['make', 'hack', 'HACK=' + name]
        self.data = self.work + '/assets/data'
        self.pictures = ['hacks/%s/assets/graphics' % name, self.work + '/assets/graphics']

    def get_ready(self):
        # this is quick if nothing has changed
        with preparing:
            ok, output = run([sys.executable, 'tools/build_hack.py', self.name, '--prepare'])
        if not ok:
            raise build_hack.HackError(output[-1500:])

    def read(self):
        return super().read() if os.path.exists(self.levels) else b''

    def parse(self, data):
        return build_hack.all_levels(self.name, data.decode('utf-8-sig'))

    def dump(self, levels):
        return super().dump(build_hack.changed_levels(self.name, levels))


preparing = threading.Lock()    # the hacks share the extracted data, so one at a time
projects = {'': Project()}


def project(name):
    if name not in projects:
        build_hack.check(name)
        projects.setdefault(name, Hack(name))
    return projects[name]


def prepare_hacks():
    """Runs in the background from the start, so that the first switch to a hack is quick."""
    for name in build_hack.names():
        try:
            project(name).get_ready()
        except (OSError, ValueError, build_hack.HackError):
            pass                # the page shows the reason when that hack is opened


def version(data):
    return hashlib.sha1(data).hexdigest()


def normal(levels):
    """The levels in the form that the extraction writes, so that files stay comparable."""
    return decode(encode(levels))


def wheel(data):
    """Tiles of the launcher's wheel when it points straight up: (tile, flips, x, y)"""
    with open(data + '/bank_83/838000.bin', 'rb') as f:
        f.seek(0x1002 + 28 * 8)
        data = f.read(28)
    result = []
    for n, offset in enumerate(WHEEL):
        word = data[2 * n] | data[2 * n + 1] << 8
        place = (0xd8 + offset) // 2
        if word & 0x3ff:
            result.append([(word & 0x3ff) - 1, word >> 14, place % 32 * 8, 160 + place // 32 * 8])
    return result


def load(name):
    now = project(name)
    with now.lock:
        now.get_ready()
        data = now.read()
        try:
            levels = normal(now.parse(data))
        except (ValueError, TypeError, LevelError) as e:
            raise LevelError('%s: %s' % (now.levels, e))
        return {'levels': levels, 'version': version(data), 'blocks': BLOCKS, 'file': now.levels,
                'wheel': wheel(now.data), 'colors': COLORS, 'hacks': build_hack.names()}


def save(name, request):
    """Write the levels, unless the file is not the one that the page has loaded."""
    levels = normal(request['levels'])
    now = project(name)
    with now.lock:
        now.get_ready()
        if version(now.read()) != request['version'] and not request.get('overwrite'):
            return 409, {'error': 'The file was changed by another program.'}
        data = now.dump(levels)
        # never leave half a file behind
        with open(now.levels + '.new', 'wb') as f:
            f.write(data)
        os.replace(now.levels + '.new', now.levels)
    return 200, {'version': version(data), 'warnings': warnings(levels)}


def run(command):
    """(did it work, what it printed)"""
    # started by "make editor", make would take these as orders from there
    env = {k: v for k, v in os.environ.items()
           if k not in ('MAKEFLAGS', 'MFLAGS', 'MAKELEVEL', 'HACK')}
    try:
        done = subprocess.run(command, env=env, stdout=subprocess.PIPE,
                              stderr=subprocess.STDOUT, timeout=600)
    except (OSError, subprocess.TimeoutExpired) as e:
        return False, str(e)
    return done.returncode == 0, done.stdout.decode('utf-8', 'replace')


def build(name):
    now = project(name)
    with now.lock:
        ok, output = run(now.build)
    return 200, {'ok': ok, 'rom': now.rom, 'output': output[-6000:]}


def picture(name, path):
    """The contents of a picture, or None. What a hack has in its own folder comes first."""
    for folder in project(name).pictures:
        if os.path.exists('%s/%s' % (folder, path)):
            with open('%s/%s' % (folder, path), 'rb') as f:
                return f.read()
    return None


class Handler(BaseHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def answer(self, status, data, kind='application/json'):
        if not isinstance(data, bytes):
            data = json.dumps(data).encode()
        self.send_response(status)
        self.send_header('Content-Type', kind)
        self.send_header('Content-Length', str(len(data)))
        self.send_header('Cache-Control', 'no-store')
        self.send_header('X-Content-Type-Options', 'nosniff')
        self.end_headers()
        self.wfile.write(data)

    def is_own_page(self):
        """Web sites can send requests to this computer too. They cannot send these."""
        port = self.server.server_address[1]
        hosts = ['localhost:%d' % port, '127.0.0.1:%d' % port]
        if self.headers.get('Host') not in hosts:
            return False
        return self.command == 'GET' or self.headers.get('X-Level-Editor') == '1'

    def do_GET(self):
        if not self.is_own_page():
            return self.answer(403, {'error': 'not allowed'})
        url = urlsplit(self.path)
        name = parse_qs(url.query).get('hack', [''])[0]
        try:
            if url.path == '/':
                with open(os.path.join('tools', 'editor', 'levels.html'), 'rb') as f:
                    return self.answer(200, f.read(), 'text/html; charset=utf-8')
            if url.path == '/levels':
                return self.answer(200, load(name))
            path = url.path[len('/pictures/'):] if url.path.startswith('/pictures/') else ''
            data = picture(name, path) if PICTURE_NAMES.fullmatch(path) else None
            if data is not None:
                return self.answer(200, data, 'image/png')
        except (OSError, ValueError, TypeError, LevelError, build_hack.HackError) as e:
            return self.answer(500, {'error': str(e)})
        self.answer(404, {'error': 'not found'})

    def do_POST(self):
        if not self.is_own_page():
            return self.answer(403, {'error': 'not allowed'})
        url = urlsplit(self.path)
        name = parse_qs(url.query).get('hack', [''])[0]
        try:
            length = int(self.headers.get('Content-Length', 0))
            if not 0 <= length <= LARGEST:
                raise ValueError('the request is too big')
            request = json.loads(self.rfile.read(length) or b'{}')
            if url.path == '/save':
                return self.answer(*save(name, request))
            if url.path == '/build':
                return self.answer(*build(name))
        except (OSError, ValueError, TypeError, KeyError, AttributeError, LevelError,
                build_hack.HackError) as e:
            return self.answer(400, {'error': str(e) or type(e).__name__})
        self.answer(404, {'error': 'not found'})


def main():
    parser = argparse.ArgumentParser(description='Level editor in the web browser')
    parser.add_argument('port', type=int, nargs='?')
    parser.add_argument('--hack', default='', help='start with the levels of hacks/HACK')
    args = parser.parse_args()
    os.chdir(ROOT)
    if not os.path.exists(Project.levels):
        sys.exit('%s is missing. Run make rip first' % Project.levels)
    try:
        project(args.hack)
    except build_hack.HackError as e:
        sys.exit(str(e))
    ports = [args.port] if args.port else [DEFAULT_PORT, 0]
    server = None
    for port in ports:
        try:
            server = ThreadingHTTPServer(('127.0.0.1', port), Handler)
            break
        except OSError as e:
            error = e
    if server is None:
        sys.exit('port %d: %s' % (ports[0], error))
    address = 'http://127.0.0.1:%d/' % server.server_address[1]
    if args.hack:
        address += '?hack=' + args.hack
    print('Level editor: %s\nOpen this address if no browser appears. Ctrl+C ends it.' % address,
          flush=True)
    threading.Thread(target=prepare_hacks, daemon=True).start()
    if not os.environ.get('NO_BROWSER'):
        threading.Thread(target=webbrowser.open, args=(address,), daemon=True).start()
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        print()


if __name__ == '__main__':
    main()
