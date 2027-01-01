#!/usr/bin/env python3
"""Level editor: a page in the web browser (standard library only).

usage: python3 tools/level_editor.py [port]    or: make editor

It runs a small web server that only this computer can reach. The page is
tools/editor/levels.html. Saving writes assets/levels/levels.json.
"""
import hashlib
import json
import os
import re
import subprocess
import sys
import threading
import webbrowser
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

from layout_codec import WHEEL
from level_codec import COLORS, LevelError, decode, encode, warnings

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
# hack/editor.py changes these for the hack
LEVELS = 'assets/levels/levels.json'
ASSETS = 'assets'
BUILD, ROM = ['make'], 'build/rom/puzzle-bobble.sfc'
PICTURE_NAMES = re.compile(r'(bubbles|backgrounds/bg\d\d|boxes/frame\d\d|boxes/launcher'
                           r'|sprites/arrow|hud/signs)\.png')
DEFAULT_PORT = 8642
LARGEST = 1 << 20               # bytes of a request

# (first round, last round, background, box, is the right pillar mirrored)
BLOCKS = ((1, 8, 0, 0, 1), (9, 15, 4, 4, 0), (16, 22, 2, 2, 0), (23, 29, 3, 3, 0),
          (30, 36, 8, 8, 0), (37, 43, 5, 5, 0), (44, 50, 7, 7, 1), (51, 57, 12, 12, 1),
          (58, 64, 9, 9, 0), (65, 71, 11, 11, 0), (72, 78, 10, 10, 1), (79, 85, 14, 11, 0),
          (86, 92, 6, 6, 1), (93, 99, 1, 1, 1), (100, 100, 13, 13, 0))
lock = threading.Lock()


def version(data):
    return hashlib.sha1(data).hexdigest()


def normal(levels):
    """The levels in the form that the extraction writes, so that files stay comparable."""
    return decode(encode(levels))


def parse(data):
    """All levels from the contents of the file."""
    return json.loads(data.decode('utf-8-sig'))


def dump(levels):
    """The contents of the file for all levels."""
    return (json.dumps(levels, indent=1) + '\n').encode()


def read_levels():
    with open(LEVELS, 'rb') as f:
        data = f.read()
    return normal(parse(data)), version(data)


def wheel():
    """Tiles of the launcher's wheel when it points straight up: (tile, flips, x, y)"""
    with open(ASSETS + '/data/bank_83/838000.bin', 'rb') as f:
        f.seek(0x1002 + 28 * 8)
        data = f.read(28)
    result = []
    for n, offset in enumerate(WHEEL):
        word = data[2 * n] | data[2 * n + 1] << 8
        place = (0xd8 + offset) // 2
        if word & 0x3ff:
            result.append([(word & 0x3ff) - 1, word >> 14, place % 32 * 8, 160 + place // 32 * 8])
    return result


def save(request):
    """Write the levels, unless the file is not the one that the page has loaded."""
    levels = normal(request['levels'])
    with lock:
        with open(LEVELS, 'rb') as f:
            current = version(f.read())
        if current != request['version'] and not request.get('overwrite'):
            return 409, {'error': 'The file was changed by another program.'}
        data = dump(levels)
        # never leave half a file behind
        with open(LEVELS + '.new', 'wb') as f:
            f.write(data)
        os.replace(LEVELS + '.new', LEVELS)
    return 200, {'version': version(data), 'warnings': warnings(levels)}


def build():
    # started by "make editor", make would take these as orders from there
    env = {k: v for k, v in os.environ.items() if k not in ('MAKEFLAGS', 'MFLAGS', 'MAKELEVEL')}
    with lock:
        try:
            run = subprocess.run(BUILD, env=env, stdout=subprocess.PIPE,
                                 stderr=subprocess.STDOUT, timeout=600)
        except (OSError, subprocess.TimeoutExpired) as e:
            return 200, {'ok': False, 'output': str(e)}
    return 200, {'ok': run.returncode == 0, 'rom': ROM,
                 'output': run.stdout.decode('utf-8', 'replace')[-6000:]}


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
        try:
            if self.path == '/':
                with open(os.path.join('tools', 'editor', 'levels.html'), 'rb') as f:
                    return self.answer(200, f.read(), 'text/html; charset=utf-8')
            if self.path == '/levels':
                levels, name = read_levels()
                return self.answer(200, {'levels': levels, 'version': name, 'blocks': BLOCKS,
                                         'wheel': wheel(), 'colors': COLORS})
            picture = self.path[len('/pictures/'):] if self.path.startswith('/pictures/') else ''
            if PICTURE_NAMES.fullmatch(picture):
                with open('%s/graphics/%s' % (ASSETS, picture), 'rb') as f:
                    return self.answer(200, f.read(), 'image/png')
        except (OSError, ValueError, TypeError, LevelError) as e:
            return self.answer(500, {'error': '%s: %s' % (LEVELS, e)
                                     if self.path == '/levels' else str(e)})
        self.answer(404, {'error': 'not found'})

    def do_POST(self):
        if not self.is_own_page():
            return self.answer(403, {'error': 'not allowed'})
        try:
            length = int(self.headers.get('Content-Length', 0))
            if not 0 <= length <= LARGEST:
                raise ValueError('the request is too big')
            request = json.loads(self.rfile.read(length) or b'{}')
            if self.path == '/save':
                return self.answer(*save(request))
            if self.path == '/build':
                return self.answer(*build())
        except (OSError, ValueError, TypeError, KeyError, AttributeError, LevelError) as e:
            return self.answer(400, {'error': str(e) or type(e).__name__})
        self.answer(404, {'error': 'not found'})


def main():
    os.chdir(ROOT)
    if not os.path.exists(LEVELS):
        sys.exit('%s is missing. Run make rip first' % LEVELS)
    ports = [int(sys.argv[1])] if len(sys.argv) > 1 else [DEFAULT_PORT, 0]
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
    print('Level editor: %s\nOpen this address if no browser appears. Ctrl+C ends it.' % address,
          flush=True)
    if not os.environ.get('NO_BROWSER'):
        threading.Thread(target=webbrowser.open, args=(address,), daemon=True).start()
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        print()


if __name__ == '__main__':
    main()
