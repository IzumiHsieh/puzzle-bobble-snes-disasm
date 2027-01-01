; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: sprite_alt.asm                                                       |
; |                                                                            |
; | description: sprite routines used when $0A02 is set                        |
; +----------------------------------------------------------------------------+

.segment "system_code"

; ------------------------------------------------------------------------------

; [ DrawAimGuideAlt ]  $85DF95

DrawAimGuideAlt:
        php
        phb
        phk
        plb
        longai
        ldy     wPlayer
        lda     wAimAngle,y
        sta     $b0
        lda     wShotTime,y
        sta     $c0
        lda     wAimGuideStep
        sta     $b2
        inc     a
        sta     wAimGuideStep
        lda     $b0
        and     #$007f
        asl     a
        tax
        lda     f:AimTbl2,x
        asl     a
        sta     $b4
        asl     a
        asl     a
        asl     a
        sta     $b8
        lda     f:AimTbl1,x
        asl     a
        sta     $b6
        asl     a
        asl     a
        asl     a
        sta     $ba
        lda     $b2
        lsr     a
        lsr     a
        and     #$0007
        tax
        lda     #$7f00
@loop:
        dex
        bmi     @ifCountNegative
        sec
        sbc     $b4
        bra     @loop
@ifCountNegative:
        sta     $bc
        lda     $b2
        lsr     a
        lsr     a
        and     #$0007
        tax
        lda     #$b400
@loop2:
        dex
        bmi     @ifCountNegative2
        sec
        sbc     $b6
        bra     @loop2
@ifCountNegative2:
        sta     $be
        lda     $b2
        lsr     a
        lsr     a
        and     #$0007
        eor     #$ffff
        inc     a
        clc
        adc     $c0
        sta     $c0
        lda     $b2
        and     #$0001
        asl     a
        asl     a
        asl     a
        asl     a
        sta     $b2
        stz     $b6
@loop3:
        lda     $b6
        inc     a
        and     #$001f
        sta     $b6
        and     #$0010
        cmp     $b2
        bne     @skipIfCountIsNotTmpB2
        lda     $bc
        and     #$ff00
        xba
        sta     $b4
        lda     $be
        and     #$ff00
        ora     $b4
        sec
        sbc     #$0101
        ldy     wSprOffset
        sta     wOamBuf,y
        lda     #$3624
        sta     wOamBuf+2,y
        jsr     SpriteSlotSmall
@skipIfCountIsNotTmpB2:
        sec
        lda     $bc
        sbc     $b8
        cmp     #$5500
        bcs     @skipIfTmpBCAtLeastx5500
        sbc     #$54ff
        eor     #$ffff
        sec
        adc     #$5500
        pha
        lda     $b8
        eor     #$ffff
        inc     a
        sta     $b8
        pla
@skipIfTmpBCAtLeastx5500:
        cmp     #$a900
        bcc     @skipIfCountBelowxA900
        sbc     #$a900
        eor     #$ffff
        sec
        adc     #$a900
        pha
        lda     $b8
        eor     #$ffff
        inc     a
        sta     $b8
        pla
@skipIfCountBelowxA900:
        sta     $bc
        sec
        lda     $be
        sbc     $ba
        sta     $be
        cmp     #$2500
        bcc     @return
        lda     $c0
        sec
        sbc     #$0008
        sta     $c0
        bmi     @return
        jmp     @loop3
@return:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ DrawFallingBallsAlt ]  $85E09D

DrawFallingBallsAlt:
        php
        phb
        phk
        plb
        longai
        ldx     wFallLast
@countLoop:
        lda     wFallSpeed,x
        beq     @skipIfVar7ff100Zero
        ldy     wSprOffset
        lda     wFallTile,x
        sta     wOamBuf+2,y
        lda     wFallY,x
        and     #$ff00
        ora     wFallX,x
        sta     wOamBuf,y
        jsr     SpriteSlotLarge
@skipIfVar7ff100Zero:
        dex
        dex
        bpl     @countLoop
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ DrawPopsAlt ]  $85E0CE

DrawPopsAlt:
        php
        phb
        phk
        plb
        longai
        ldx     wPopLast
@loop:
        phx
        lda     wPopTimer,x
        bne     @ifVar7fd800NonZero
        jmp     @skipIfVar7fd800Zero
@ifVar7fd800NonZero:
        dec     a
        dec     a
        lsr     a
        and     #$0006
        sta     $b4
        asl     a
        asl     a
        sta     $b6
        lda     wPopY,x
        and     #$ff00
        ora     wPopX,x
        sta     $b0
        lda     wPopTile,x
        and     #$fffe
        sta     $b2
        lda     wPopTile,x
        and     #$0001
        xba
        lsr     a
        lsr     a
        lsr     a
        ora     $b6
        tax
        lda     $b4
        lsr     a
        bne     @ifTmpB4NonZero
        jmp     @ifTmpB4Zero
@ifTmpB4NonZero:
        dec     a
        bne     @ifCountNonZero
        jmp     @ifCountZero
@ifCountNonZero:
        dec     a
        bne     @ifCountNonZero2
        jmp     @ifCountZero
@ifCountNonZero2:
        jmp     @join
@ifTmpB4Zero:
        ldy     wSprOffset
        clc
        lda     f:PopPositions,x
        adc     $b0
        sta     wOamBuf,y
        clc
        lda     f:PopFrames,x
        adc     $b2
        sta     wOamBuf+2,y
        jsr     SpriteSlotLarge
        jmp     @skipIfVar7fd800Zero
@ifCountZero:
        ldy     wSprOffset
        clc
        lda     f:PopPositions,x
        adc     $b0
        sta     wOamBuf,y
        clc
        lda     f:PopFrames,x
        adc     $b2
        sta     wOamBuf+2,y
        jsr     SpriteSlotLarge
        ldy     wSprOffset
        clc
        lda     f:PopPositions+2,x
        adc     $b0
        sta     wOamBuf,y
        clc
        lda     f:PopFrames+2,x
        adc     $b2
        sta     wOamBuf+2,y
        jsr     SpriteSlotLarge
        ldy     wSprOffset
        clc
        lda     f:PopPositions+4,x
        adc     $b0
        sta     wOamBuf,y
        clc
        lda     f:PopFrames+4,x
        adc     $b2
        sta     wOamBuf+2,y
        jsr     SpriteSlotLarge
        ldy     wSprOffset
        clc
        lda     f:PopPositions+6,x
        adc     $b0
        sta     wOamBuf,y
        clc
        lda     f:PopFrames+6,x
        adc     $b2
        sta     wOamBuf+2,y
        jsr     SpriteSlotLarge
        jmp     @skipIfVar7fd800Zero
@join:
        ldy     wSprOffset
        clc
        lda     f:PopPositions,x
        adc     $b0
        sta     wOamBuf,y
        clc
        lda     f:PopFrames,x
        adc     $b2
        sta     wOamBuf+2,y
        jsr     SpriteSlotLarge
        ldy     wSprOffset
        clc
        lda     f:PopPositions+2,x
        adc     $b0
        sta     wOamBuf,y
        clc
        lda     f:PopFrames+2,x
        adc     $b2
        sta     wOamBuf+2,y
        jsr     SpriteSlotSmall
        ldy     wSprOffset
        clc
        lda     f:PopPositions+4,x
        adc     $b0
        sta     wOamBuf,y
        clc
        lda     f:PopFrames+4,x
        adc     $b2
        sta     wOamBuf+2,y
        jsr     SpriteSlotSmall
        ldy     wSprOffset
        clc
        lda     f:PopPositions+6,x
        adc     $b0
        sta     wOamBuf,y
        clc
        lda     f:PopFrames+6,x
        adc     $b2
        sta     wOamBuf+2,y
        jsr     SpriteSlotLarge
@skipIfVar7fd800Zero:
        plx
        dex
        dex
        bmi     @return
        jmp     @loop
@return:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ DrawBoardSpritesAlt ]  $85E223

DrawBoardSpritesAlt:
        php
        phb
        phk
        plb
        longai
        lda     wTwoBoards
        beq     @skipIfTwoBoardsZero
        stz     wPlayer
        jsr     DrawBottomRowsAlt
        lda     #$0002
        sta     wPlayer
@skipIfTwoBoardsZero:
        jsr     DrawBottomRowsAlt
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ DrawBottomRowsAlt ]  $85E240
; draws rows 11 to 13 of the board as sprites

DrawBottomRowsAlt:
        lda     wTwoBoards
        asl     a
        ora     wPlayer
        tay
        lda     .loword(BottomRowPositions),y
        sta     $b0
        ldy     wPlayer
        lda     wShakeOffset,y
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
        bne     @ifRowParityNonZero
        lda     #$0006
        adc     $01,s
        sta     $01,s
        lda     #$0c00
        adc     $03,s
        sta     $03,s
        lda     #$1806
        adc     $05,s
        sta     $05,s
        bra     @join
@ifRowParityNonZero:
        lda     #$0c06
        adc     $03,s
        sta     $03,s
        lda     #$1800
        adc     $05,s
        sta     $05,s
@join:
        pla
        sta     $b0
        jsr     DrawBottomRowAlt
        pla
        sta     $b0
        jsr     DrawBottomRowAlt
        pla
        sta     $b0

; ------------------------------------------------------------------------------

; [ DrawBottomRowAlt ]  $85E2A6
; 8 cells from offset $c4 of wBoard, at $b0

DrawBottomRowAlt:
        lda     #$0008
        sta     $b2
@countLoop:
        ldx     $c4
        lda     f:wBoard,x
        beq     @skipIfBoardZero
        bmi     @ifBoardNegative
        dec     a
        asl     a
        tax
        lda     f:BallSpriteTiles,x
        ora     #$3000
        bra     @join
@ifBoardNegative:
        and     #$00ff
        dec     a
        asl     a
        tax
        lda     f:BallSpriteTiles,x
        ora     #$3e00
@join:
        ldy     wSprOffset
        sta     wOamBuf+2,y
        lda     $b0
        sta     wOamBuf,y
        jsr     SpriteSlotLarge
@skipIfBoardZero:
        lda     $c4
        inc     a
        inc     a
        sta     $c4
        lda     $b0
        clc
        adc     #$000c
        sta     $b0
        dec     $b2
        bne     @countLoop
        rts
