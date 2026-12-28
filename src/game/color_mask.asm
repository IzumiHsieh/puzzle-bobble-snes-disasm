; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: color_mask.asm                                                       |
; |                                                                            |
; | description: color mask from the reachable balls                           |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; [ MaskScanResume ]  $80D66E

MaskScanResume:
        php
        phb
        shorta
        lda     #$7f
        pha
        plb
        longai
        lda     f:wPlayer
        lsr     a
        xba
        sta     $b0
        tsc
        sta     $b8
        lda     $ba
        tcs
        jmp     L_80D6E2

; ------------------------------------------------------------------------------

; [ MaskScanStart ]  $80D689
; build color mask from reachable balls

MaskScanStart:
        php
        phb
        longai
        lda     #$000b
        sta     $be
        lda     wPlayer
        tax
        tsc
        sta     $b8
        lda     f:D_80D66A,x
        tcs
        lda     wRowParity,x
        eor     $be
        and     #$0001
        sta     $bc
        txa
        lsr     a
        xba
        sta     $b0
        tax
        lda     #$0000
        sta     f:wBoardVisited,x
        txa
        clc
        adc     #$d401
        tax
        tay
        iny
        lda     #$00fd
        mvn     #$7f,#$7f
        stz     $b4
        lda     $bc
        pha
        lda     $be
        pha
        jsr     L_80D6E2
        pla
        pla
        lda     $b8
        tcs
        plb
        plp
        clc
        rtl

; Suspends the scan until a later frame: its stack stays in the player's private
; page. CountMatchGroup uses the same page (see notes/findings.md, "Stack overlap").
MaskScanYield:
        tsc
        sta     $ba
        lda     $b8
        tcs
        plb
        plp
        sec
        rtl

L_80D6E1:
        rts

; ------------------------------------------------------------------------------

; [ L_80D6E2 ]  $80D6E2

L_80D6E2:
        stz     $d8

; ------------------------------------------------------------------------------

; [ MaskScanVisit ]  $80D6E4

MaskScanVisit:
        lda     $d8
        inc     a
        cmp     #$0060
        bcs     MaskScanYield
        sta     $d8
        lda     $05,s
        inc     a
        beq     @visitNeighbors
        bmi     L_80D6E1
        cmp     #$0010
        beq     @visitNeighbors
        bcs     L_80D6E1
        lda     $03,s
        bmi     L_80D6E1
        cmp     #$000e
        bcs     L_80D6E1
        asl     a
        asl     a
        asl     a
        asl     a
        ora     $05,s
        ora     $b0
        and     #$01fe
        tax
        lda     .loword(wBoardVisited),x
        bne     @done
        inc     a
        sta     .loword(wBoardVisited),x
        lda     .loword(wBoard),x
        bmi     @done
        beq     @visitNeighbors
        dec     a
        asl     a
        tax
        lda     f:D_80D650,x
        ora     $b4
        sta     $b4
        bra     @done
@visitNeighbors:
        lda     $05,s
        dec     a
        dec     a
        pha
        lda     $05,s
        pha
        jsr     MaskScanVisit
        pla
        pla
        lda     $05,s
        inc     a
        inc     a
        pha
        lda     $05,s
        pha
        jsr     MaskScanVisit
        pla
        pla
        lda     $05,s
        dec     a
        pha
        lda     $05,s
        dec     a
        pha
        jsr     MaskScanVisit
        pla
        pla
        lda     $05,s
        inc     a
        pha
        lda     $05,s
        dec     a
        pha
        jsr     MaskScanVisit
        pla
        pla
        lda     $05,s
        dec     a
        pha
        lda     $05,s
        inc     a
        pha
        jsr     MaskScanVisit
        pla
        pla
        lda     $05,s
        inc     a
        pha
        lda     $05,s
        inc     a
        pha
        jsr     MaskScanVisit
        pla
        pla
@done:
        rts
