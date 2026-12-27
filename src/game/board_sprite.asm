; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: board_sprite.asm                                                     |
; |                                                                            |
; | description: sprite copies of board balls                                  |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; [ L_80F5E9 ]  $80F5E9

L_80F5E9:
        php
        phb
        phk
        plb
        longai
        lda     $0a02
        beq     @f5fa
        plb
        plp
        jml     L_85E223
@f5fa:
        ldy     wTwoBoards
        lda     .loword(D_80F5DD),y
        asl     a
        asl     a
        sta     $be
        lda     .loword(D_80F5D9),y
        asl     a
        asl     a
        sta     $c0
        tya
        beq     @f61a
        stz     wPlayer
        jsr     L_80F620
        lda     #$0002
        sta     wPlayer
@f61a:
        jsr     L_80F620
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_80F620 ]  $80F620

L_80F620:
        lda     wTwoBoards
        asl     a
        ora     wPlayer
        tay
        lda     .loword(D_80F5E1),y
        sta     $b0
        ldy     wPlayer
        lda     $08a6,y
        eor     #$00ff
        inc     a
        and     #$00ff
        xba
        clc
        adc     $b0
        sta     $b0
        tya
        lsr     a
        xba
        ora     #$00b0
        sta     $c4
        lda     $b0
        pha
        pha
        pha
        lda     wRowParity,y
        bne     @f669
        lda     #$0006
        adc     $01,s
        sta     $01,s
        lda     #$0c00
        adc     $03,s
        sta     $03,s
        lda     #$1806
        adc     $05,s
        sta     $05,s
        bra     @f677
@f669:
        lda     #$0c06
        adc     $03,s
        sta     $03,s
        lda     #$1800
        adc     $05,s
        sta     $05,s
@f677:
        pla
        sta     $b0
        jsr     L_80F686
        pla
        sta     $b0
        jsr     L_80F686
        pla
        sta     $b0

; ------------------------------------------------------------------------------

; [ L_80F686 ]  $80F686

L_80F686:
        lda     #$0008
        sta     $b2
        ldy     $c0
        cpy     $be
        beq     @f6d6
@f691:
        ldx     $c4
        lda     f:wBoard,x
        beq     @f6c0
        bmi     @f6a7
        dec     a
        asl     a
        tax
        lda     f:D_809E82,x
        ora     #$3000
        bra     @f6b4
@f6a7:
        and     #$00ff
        dec     a
        asl     a
        tax
        lda     f:D_809E82,x
        ora     #$3e00
@f6b4:
        sta     wOamBuf+2,y
        lda     $b0
        sta     wOamBuf,y
        iny
        iny
        iny
        iny
@f6c0:
        cpy     $be
        beq     @f6d6
        lda     $c4
        inc     a
        inc     a
        sta     $c4
        lda     $b0
        clc
        adc     #$000c
        sta     $b0
        dec     $b2
        bne     @f691
@f6d6:
        sty     $c0
        rts
