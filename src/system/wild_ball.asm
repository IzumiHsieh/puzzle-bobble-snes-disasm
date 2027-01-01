; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: wild_ball.asm                                                        |
; |                                                                            |
; | description: removed ball counters and wild ball                           |
; +----------------------------------------------------------------------------+

.segment "system_code"

; ------------------------------------------------------------------------------

; [ L_85E8B5 ]  $85E8B5

L_85E8B5:
        pha
        php
        longai
        sed
        lda     wSurvivalScore
        cmp     #$9999
        bcs     @done
        adc     #$0001
        sta     wSurvivalScore
@done:
        cld
        plp
        pla
        rtl

; ------------------------------------------------------------------------------

; [ L_85E8CC ]  $85E8CC

L_85E8CC:
        php
        longai
        lda     wSurvival
        beq     L_85E900
        lda     #$0004
        sta     wSurvivalDropShots
        stz     wSurvivalClears
        stz     $0a5a
        stz     $0a5c
        stz     wAimGuide
        plp

; ------------------------------------------------------------------------------

; [ L_85E8E7 ]  $85E8E7

L_85E8E7:
        php
        stz     wColorRemoved
        stz     wColorRemoved+2
        stz     wColorRemoved+4
        stz     wColorRemoved+6
        stz     wColorRemoved+8
        stz     wColorRemoved+$0a
        stz     wColorRemoved+$0c
        stz     wColorRemoved+$0e

L_85E900:
        plp
        rtl

; ------------------------------------------------------------------------------

; [ CountForWildBall ]  $85E902
; mode with $0A48 != 0: 48 of one color ($0A4A+) sets $0A5E

CountForWildBall:
        phx
        phy
        pha
        php
        phb
        phk
        plb
        longai
        ldx     wSurvival
        beq     @done
        dec     a
        cmp     #$0008
        bcs     @done
        asl     a
        tax
        inc     wColorRemoved,x
        inc     $0a5a
        inc     $0a5c
        lda     $0a5a
        eor     #$0100
        bne     @checkColor
        sta     $0a5a
        lda     wSurvivalDropShots
        dec     a                       ; every 256 removed balls: one less. only a result of 0
                                        ; is reset to 2, so it goes 4, 3, 2, 1, 2, 1, ...
        cmp     #$0001
        bcs     @storeDropShots
        lda     #$0002
@storeDropShots:
        sta     wSurvivalDropShots
@checkColor:
        lda     wColorRemoved,x
        eor     #$0030
        bne     @done
        sta     wColorRemoved,x
        dec     a
        sta     wWildBallPending        ; grant the wild ball
        jsl     L_85E8E7
@done:
        plb
        plp
        pla
        ply
        plx
        rtl
