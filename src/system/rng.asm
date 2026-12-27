; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: rng.asm                                                              |
; |                                                                            |
; | description: frame counter and RNG                                         |
; +----------------------------------------------------------------------------+

.segment "system_code"

; ------------------------------------------------------------------------------

; $8588E8-$858923 (60 bytes)

D_8588E8:
        .incbin "assets/data/bank_85/8588e8.bin"

; ------------------------------------------------------------------------------

; [ L_858924 ]  $858924

L_858924:
        longai
        inc     wFrameCounter
        lda     wFrameCounter
        lsr     a
        sta     $0336
        lsr     a
        sta     $0338
        lsr     a
        sta     $033a
        lsr     a
        sta     $033c
        rtl

; ------------------------------------------------------------------------------

; [ RngNext ]  $85893D
; seed $0332 = 5*seed+1

RngNext:
        php
        longa
        lda     wRngSeed
        asl     a
        asl     a
        sec
        adc     wRngSeed
        sta     wRngSeed
        plp
        rtl

; ------------------------------------------------------------------------------

; $85894E-$85899C (79 bytes)

D_85894E:
        .incbin "assets/data/bank_85/85894e.bin"

; ------------------------------------------------------------------------------

; [ L_85899D ]  $85899D

L_85899D:
        php
        longai
        pha
        phx
        phy
        lda     #$694d
        sta     $1c00
        sta     $1c40
        sta     $1c80
        sta     $1cc0
        sta     $1d00
        sta     $1d40
        sta     $1d80
        sta     $1dc0
        longai
        ply
        plx
        pla
        plp
        rts
