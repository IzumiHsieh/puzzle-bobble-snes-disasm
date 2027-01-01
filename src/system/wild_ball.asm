; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: wild_ball.asm                                                        |
; |                                                                            |
; | description: removed ball counters and wild ball                           |
; +----------------------------------------------------------------------------+

.segment "system_code"

; ------------------------------------------------------------------------------

; [ CountRemovedBall ]  $85E8B5
; the score of survival, in BCD. it stops at 9999

CountRemovedBall:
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

; [ InitSurvival ]  $85E8CC
; does nothing outside survival

InitSurvival:
        php
        longai
        lda     wSurvival
        beq     InitSurvivalReturn
        lda     #$0004
        sta     wSurvivalDropShots
        stz     wSurvivalClears
        stz     wRemovedForDrop
        stz     $0a5c
        stz     wAimGuide
        plp

; ------------------------------------------------------------------------------

; [ ClearColorRemoved ]  $85E8E7
; the counts for the wild ball

ClearColorRemoved:
        php
        stz     wColorRemoved
        stz     wColorRemoved+2
        stz     wColorRemoved+4
        stz     wColorRemoved+6
        stz     wColorRemoved+8
        stz     wColorRemoved+$0a
        stz     wColorRemoved+$0c
        stz     wColorRemoved+$0e

InitSurvivalReturn:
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
        inc     wRemovedForDrop
        inc     $0a5c
        lda     wRemovedForDrop
        eor     #$0100
        bne     @checkColor
        sta     wRemovedForDrop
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
        jsl     ClearColorRemoved
@done:
        plb
        plp
        pla
        ply
        plx
        rtl
