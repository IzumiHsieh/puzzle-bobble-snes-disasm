; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: system_main.asm                                                      |
; |                                                                            |
; | description: bank $85: init, interrupts, sound, score, effects, CPU player |
; +----------------------------------------------------------------------------+

.p816

.include "macros.inc"
.include "hardware.inc"
.include "ram.inc"
.include "globals.inc"
.include "build/sound/round_music.inc"

; ------------------------------------------------------------------------------

.include "init.asm"
.include "vblank.asm"
.include "task.asm"
.include "hw_regs.asm"
.include "rng.asm"
.include "spc_upload.asm"
.include "sound_test.asm"
.include "sound.asm"
.include "score.asm"
.include "cpu_char.asm"
.include "oam.asm"
.include "sprite_alt.asm"
.include "special_effect.asm"
.include "wild_ball.asm"
.include "tutorial.asm"
.include "demo_input.asm"
.include "boss.asm"
.include "vs_hud.asm"
.include "cpu_player.asm"
.include "sound_restart.asm"
.include "round_music.asm"
