; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: held_ball.asm                                                        |
; |                                                                            |
; | description: current and next ball sprites                                 |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; $809E82-$809EA1 (32 bytes)

; sprite tile and palette of the loaded and next ball, by value. value 12 (wild shot)
; also adds $082c, which steps 0, 2, 4 every 8 frames (SpriteSlotFinish)
HeldBallTiles:
D_809E82:
        .incbin "assets/data/bank_80/809e82.bin", $0000, $0018
D_809E9A:
        .incbin "assets/data/bank_80/809e82.bin", $0018

; ------------------------------------------------------------------------------

; [ L_809EA2 ]  $809EA2

L_809EA2:
        php
        phb
        phk
        plb
        longai
        ldy     wPlayer
        lda     #$3000
        sta     $bc
        sta     $be
        lda     wNextBallY,y
        cmp     #$c800
        bne     @join
        lda     wNextBallX,y
        cmp     #$6100
        bcs     @join
        adc     #$00c0
        sta     wNextBallX,y
        lda     #$1000
        sta     $bc
@join:
        lda     $0910,y
        cmp     #$0005
        bne     @ifVar0910IsNot5
        lda     #$6b00
        sta     wNextBallX,y
        lda     #$c100
        sta     wNextBallY,y
        bra     @skipIfAIsNot6
@ifVar0910IsNot5:
        cmp     #$0006
        bne     @skipIfAIsNot6
        lda     $0924,y
        dec     a
        beq     @ifVar0924Is1
        lda     #$7500
        sta     wNextBallX,y
        lda     #$bb00
        sta     wNextBallY,y
        bra     @skipIfAIsNot6
@ifVar0924Is1:
        lda     #$7f00
        sta     wNextBallX,y
        lda     #$b400
        sta     wNextBallY,y
@skipIfAIsNot6:
        lda     wTwoBoards
        asl     a
        ora     wPlayer
        tay
        lda     .loword(D_809E9A),y
        tax
        ldy     wPlayer
        lda     wShotX,y
        sta     $b2
        lda     wShotY,y
        sta     $b4
        lda     wCurBall,y
        sta     $b6
        jsr     L_809F74
        inx
        inx
        inx
        inx
        lda     $bc
        sta     $be
        lda     wNextBallX,y
        sta     $b2
        lda     wNextBallY,y
        sta     $b4
        lda     wNextBall,y
        sta     $b6
        jsr     L_809F62
        lda     wTwoBoards
        asl     a
        ora     wPlayer
        tay
        lda     .loword(D_809E9A),y
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        tax
        ldy     wPlayer
        shorta
        lda     #$aa
        sta     wOamHiBuf,x
        longa
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_809F62 ]  $809F62

L_809F62:
        lda     wTwoBoards
        beq     L_809F8E
        lda     wPlayer
        beq     L_809F7E
        lda     #$3e00
        sec
        sbc     $b2
        bra     L_809F90

; ------------------------------------------------------------------------------

; [ L_809F74 ]  $809F74

L_809F74:
        lda     wTwoBoards
        beq     L_809F8E
        lda     wPlayer
        bne     L_809F86

L_809F7E:
        lda     $b2
        sec
        sbc     #$4000
        bra     L_809F90

L_809F86:
        lda     $b2
        clc
        adc     #$4000
        bra     L_809F90

L_809F8E:
        lda     $b2

L_809F90:
        and     #$ff00
        xba
        sta     $b0
        lda     $b4
        and     #$ff00
        ora     $b0
        sec
        sbc     #$0605
        sta     wOamBuf,x
        lda     $b6
        cmp     #$000c
        beq     @ifTmpB6Is12
        dec     a
        asl     a
        phx
        tax
        lda     .loword(D_809E82),x
        ora     $be
        plx
        sta     wOamBuf+2,x
        rts
@ifTmpB6Is12:
        dec     a
        asl     a
        phx
        tax
        lda     .loword(D_809E82),x
        ora     $be
        plx
        clc
        adc     $082c
        sta     wOamBuf+2,x
        rts
