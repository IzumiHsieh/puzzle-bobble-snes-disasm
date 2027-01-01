"""The demos of the title loop. Rounds 12, 17 and 19 are played there with recorded buttons, so new
levels need new demos. They are in demos.json, for each round:

- balls: the first ball, the first next ball, and one more for each shot
- input: [frames, buttons held] pairs. The last buttons stay held at the end

They were recorded with the recorder that is still in the game (docs/gameplay/rounds.md)."""
import json
import os
import struct

HERE = os.path.dirname(os.path.abspath(__file__))
DATA = 'assets/data/bank_8c/8cf390.bin'
# where DemoInputRound... and DemoBallsRound... are in DATA (src/demo/demo_script.asm)
PLACES = {'19': (0x210, 0x5d6), '17': (0x310, 0x5e2), '12': (0x410, 0x5ee)}
INPUTS, BALLS = 64, 6                   # how many fit


def change_demos():
    """Runs in the copy of the project that becomes the hack."""
    with open(os.path.join(HERE, 'demos.json')) as f:
        demos = json.load(f)
    with open(DATA, 'r+b') as f:
        for name, demo in demos.items():
            words = [w for pair in demo['input'] for w in pair]
            if len(demo['input']) > INPUTS or len(demo['balls']) != BALLS:
                raise SystemExit('demos.json, round %s: it needs %d balls and at most %d inputs'
                                 % (name, BALLS, INPUTS))
            for place, data in zip(PLACES[name], (words + [0xffff] * (2 * INPUTS - len(words)),
                                                  demo['balls'])):
                f.seek(place)
                f.write(struct.pack('<%dH' % len(data), *data))
