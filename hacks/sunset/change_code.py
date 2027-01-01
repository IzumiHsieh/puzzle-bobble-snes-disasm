"""Small changes to the source code. A script needs no copy of the whole file, so later changes to
that file in the project also reach the hack."""

DUSK = 0x40ec           # the color around the drawings before the title: 5f3a82


def _replace(path, old, new):
    with open(path) as f:
        text = f.read()
    if text.count(old) != 1:
        raise SystemExit('%s has changed, so the hack does not find this place any more:\n%s'
                         % (path, old))
    with open(path, 'w') as f:
        f.write(text.replace(old, new))


def change_code():
    """Runs in the copy of the project that becomes the hack."""
    # rounds 51 to 99 have their own music, see src/system/round_music.asm
    _replace('src/game/game_loop.asm',
             '        lda     .loword(RoundMusic),y\n        sta     $b6\n',
             '        jsl     PickRoundMusic\n        nop                     ; keeps the size\n')
    # the background of the title does not scroll
    _replace('src/menu/title.asm', '        inc     wBG2HOFS\n        dec     wBG2VOFS\n', '')
    _replace('src/menu/title.asm', '        lda     #$4a54\n', '        lda     #$%04x\n' % DUSK)
    _replace('include/globals.inc', '.global ReloadSoundBank\n',
             '.global ReloadSoundBank\n.global PickRoundMusic, RoundMusic\n')
    _replace('src/system/system_main.asm', '.include "sound_restart.asm"\n',
             '.include "sound_restart.asm"\n.include "round_music.asm"\n')
