; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: random_rows.asm                                                      |
; |                                                                            |
; | description: random starting rows for 2P                                   |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; [ L_80D86E ]  $80D86E

L_80D86E:
        php

; ------------------------------------------------------------------------------

; [ FillRandomRows ]  $80D86F
; uses fixed-mask roll; $0824 selects one or two boards

FillRandomRows:
        phb

L_80D870:
        phk
        plb
        longai
        ldy     #$0025
        jsl     InitDemoBoards
@cellLoop:
        jsr     L_80D88A
        dey
        bmi     @done
        jsr     L_80D88A
        dey
        bpl     @cellLoop
@done:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_80D88A ]  $80D88A

L_80D88A:
        lda     wTwoBoards
        bne     @twoBoards
        jmp     @oneBoard
@twoBoards:
        jsl     RollColorFixedMask
        sta     $b4
        sta     $b6
        jsl     NextDemoCell
        inc     wBallCount
        inc     wBallCount+2
        tya
        asl     a
        tax
        phx
        phx
        phx
        lda     .loword(D_80DA83),x
        tax
        lda     $b4
        sta     f:wBoard,x
        plx
        lda     .loword(D_80DB29),x
        tax
        lda     $b6
        sta     f:wBoard,x
        plx
        stz     wPlayer
        lda     .loword(D_80D937),x
        sta     $b0
        lda     .loword(D_80D9DD),x
        sta     $b2
        phy
        pei     ($b6)
        jsl     RedrawCell
        pla
        sta     $b4
        phb
        jsl     L_808622
        plb
        ply
        plx
        lda     #$0002
        sta     wPlayer
        lda     #$0054
        sec
        sbc     .loword(D_80D937),x
        sta     $b0
        lda     .loword(D_80D9DD),x
        sta     $b2
        phy
        jsl     RedrawCell
        phb
        jsl     L_808622
        plb
        ply
        rts
@oneBoard:
        jsl     RollColorFixedMask
        sta     $b4
        ldx     wPlayer
        inc     wBallCount,x
        tya
        asl     a
        tax
        phx
        lda     wPlayer
        lsr     a
        xba
        ora     .loword(D_80DA83),x
        tax
        lda     $b4
        sta     f:wBoard,x
        plx
        lda     .loword(D_80D937),x
        sta     $b0
        lda     .loword(D_80D9DD),x
        sta     $b2
        phy
        jsl     RedrawCell
        phb
        jsl     L_808622
        plb
        ply
        rts

; ------------------------------------------------------------------------------

; $80D937-$80DBCE (664 bytes)

D_80D937:
        .incbin "assets/data/bank_80/80d937.bin", $0000, $00a6
D_80D9DD:
        .incbin "assets/data/bank_80/80d937.bin", $00a6, $00a6
D_80DA83:
        .incbin "assets/data/bank_80/80d937.bin", $014c, $00a6
D_80DB29:
        .incbin "assets/data/bank_80/80d937.bin", $01f2
