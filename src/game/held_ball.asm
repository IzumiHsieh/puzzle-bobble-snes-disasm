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

; sprite tile and palette of a ball, by value (the color number, not its bit in
; wColorMask). this is the second word of a sprite in wOamBuf, without the priority
; bits. ball_sprite, board_sprite, glint and sprite_alt use it too
; a ball is 16x16, so it takes two tile columns and two rows of the 16-tile grid: that
; is why the tiles go up by 2 and skip from $10e to $120. colors share a palette in
; pairs. value 12 also adds $082c, which steps 0, 2, 4 every 8 frames (SpriteSlotFinish)
BallSpriteTiles:
        .incbin "assets/data/bank_80/809e82.bin", $0000, 2   ;  1 black: tile $126, palette 3
        .incbin "assets/data/bank_80/809e82.bin", $0002, 2   ;  2 red: tile $108, palette 0
        .incbin "assets/data/bank_80/809e82.bin", $0004, 2   ;  3 yellow: tile $10c, palette 1
        .incbin "assets/data/bank_80/809e82.bin", $0006, 2   ;  4 green: tile $10e, palette 1
        .incbin "assets/data/bank_80/809e82.bin", $0008, 2   ;  5 purple: tile $122, palette 2
        .incbin "assets/data/bank_80/809e82.bin", $000a, 2   ;  6 orange: tile $10a, palette 0
        .incbin "assets/data/bank_80/809e82.bin", $000c, 2   ;  7 blue: tile $120, palette 2
        .incbin "assets/data/bank_80/809e82.bin", $000e, 2   ;  8 white: tile $124, palette 3
        .incbin "assets/data/bank_80/809e82.bin", $0010, 2   ;  9 fire: tile $1c2, palette 0
        .incbin "assets/data/bank_80/809e82.bin", $0012, 2   ; 10 thunder: tile $1c4, palette 1
        .incbin "assets/data/bank_80/809e82.bin", $0014, 2   ; 11 water: tile $1c6, palette 2
        .incbin "assets/data/bank_80/809e82.bin", $0016, 2   ; 12 wild shot: tile $166, palette 2

; offset into wOamBuf of the loaded ball, by wTwoBoards | (wPlayer / 2), as words. the
; next ball is the sprite after it. the low byte of the tile is at +2, so with one board
; player 1's loaded ball has it at $0214 and the next ball at $0218
HeldBallOamOffsets:
        .incbin "assets/data/bank_80/809e82.bin", $0018, 2   ; one board, player 1: sprites 64, 65 ($0212, $0216)
        .incbin "assets/data/bank_80/809e82.bin", $001a, 2   ; one board, player 2: sprites 66, 67 ($021a, $021e)
        .incbin "assets/data/bank_80/809e82.bin", $001c, 2   ; two boards, player 1: sprites 32, 33 ($0192, $0196)
        .incbin "assets/data/bank_80/809e82.bin", $001e, 2   ; two boards, player 2: sprites 34, 35 ($019a, $019e)

; ------------------------------------------------------------------------------

; [ DrawHeldBalls ]  $809EA2

; write the sprites of the current player's loaded and next ball, every frame
DrawHeldBalls:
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
        lda     wCharFrameShown,y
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
        lda     wCharTimer,y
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
        lda     .loword(HeldBallOamOffsets),y
        tax
        ldy     wPlayer
        lda     wShotX,y
        sta     $b2
        lda     wShotY,y
        sta     $b4
        lda     wCurBall,y
        sta     $b6
        jsr     DrawLoadedBall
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
        jsr     DrawNextBall
        lda     wTwoBoards
        asl     a
        ora     wPlayer
        tay
        lda     .loword(HeldBallOamOffsets),y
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

; [ DrawNextBall ]  $809F62

; +x: offset into wOamBuf, $b2: x, $b4: y (8.8 fixed point), $b6: ball value,
; $be: priority bits. with two boards, player 2's next ball is mirrored
DrawNextBall:
        lda     wTwoBoards
        beq     HeldBallOneBoardX
        lda     wPlayer
        beq     HeldBallBoard1X
        lda     #$3e00
        sec
        sbc     $b2
        bra     WriteHeldBallSprite

; ------------------------------------------------------------------------------

; [ DrawLoadedBall ]  $809F74

; same parameters as DrawNextBall
DrawLoadedBall:
        lda     wTwoBoards
        beq     HeldBallOneBoardX
        lda     wPlayer
        bne     HeldBallBoard2X

HeldBallBoard1X:
        lda     $b2
        sec
        sbc     #$4000
        bra     WriteHeldBallSprite

HeldBallBoard2X:
        lda     $b2
        clc
        adc     #$4000
        bra     WriteHeldBallSprite

HeldBallOneBoardX:
        lda     $b2

WriteHeldBallSprite:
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
        lda     .loword(BallSpriteTiles),x
        ora     $be
        plx
        sta     wOamBuf+2,x
        rts
@ifTmpB6Is12:
        dec     a
        asl     a
        phx
        tax
        lda     .loword(BallSpriteTiles),x
        ora     $be
        plx
        clc
        adc     $082c
        sta     wOamBuf+2,x
        rts
