; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: demo_main.asm                                                        |
; |                                                                            |
; | description: bank $8C: demo playback, bonuses, boss clear                  |
; +----------------------------------------------------------------------------+

.p816

.include "macros.inc"
.include "hardware.inc"
.include "ram.inc"
.include "globals.inc"

; ------------------------------------------------------------------------------

.include "demo_data.asm"
.include "round_bonus.asm"
.include "demo_script.asm"
.include "boss_clear.asm"
.include "pause_code.asm"
