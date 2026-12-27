; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: header.asm                                                           |
; |                                                                            |
; | description: SNES header and vectors                                       |
; +----------------------------------------------------------------------------+

.segment "snes_header"

; ------------------------------------------------------------------------------

; $80FFB0-$80FFDF (48 bytes)

SnesHeader:
        .incbin "assets/data/bank_80/snes_header.bin"

; ------------------------------------------------------------------------------

; $80FFE0: pointer table (native and emulation mode vectors), decoded from the ROM by "make rip"

.segment "vectors"

SnesVectors:
.include "assets/ptr/snesvectors.inc"
