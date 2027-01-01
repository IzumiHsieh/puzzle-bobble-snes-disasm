; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: ending_scenes.asm                                                    |
; |                                                                            |
; | description: ending scenes                                                 |
; +----------------------------------------------------------------------------+

.segment "menu_code"

; ------------------------------------------------------------------------------

; $8FC4BA-$8FC4F9 (64 bytes)

EndingPanels:
        .incbin "assets/data/bank_8f/8fc4ba.bin"

; ------------------------------------------------------------------------------

; [ DrawEndingPanel ]  $8FC4FA

DrawEndingPanel:
.a16
.i16
        lda     $b0
        asl     a
        asl     a
        asl     a
        asl     a
        sta     $04dc
        clc
        adc     #.loword(EndingPanels)
        sta     $d0
        lda     #^EndingPanels
        sta     $d2
        jsl     ClearBg2Map
        lda     #$0800
        sta     $b4
        ldy     #$0000
        lda     [$d0],y
        sta     $c4
        iny
        iny
        lda     [$d0],y
        sta     $b0
        iny
        iny
        lda     [$d0],y
        sta     $b2
        iny
        iny
        lda     [$d0],y
        sta     $c0
        iny
        iny
        lda     [$d0],y
        sta     $c2
        stz     $b6
        jsl     CopyTileRectBg2
        lda     #$5000
        sta     $037e
        lda     #$ffff
        sta     $0374
        lda     #$0800
        sta     $0376
        lda     #$0001
        sta     $0378
        lda     #$0080
        sta     $037a
        lda     #$2118
        sta     $037c
        lda     #$b000
        sta     $0380
        lda     #$007f
        sta     $0382
        lda     #$0020
        sta     $b0
        lda     #$0040
        sta     $b2
        lda     #$0000
        sta     $b4
        jsl     FillPalette
        rts

; ------------------------------------------------------------------------------

; [ L_8FC580 ]  $8FC580

L_8FC580:
        rts

; ------------------------------------------------------------------------------

; [ L_8FC581 ]  $8FC581

L_8FC581:
        lda     $04d2
        bne     @ifVar04d2NonZero
        jsr     DrawEndingPanel
        jmp     @skipIfABelowx328
@ifVar04d2NonZero:
        lda     $04d2
        cmp     #$0348
        bne     @ifVar04d2IsNotx348
        jsr     L_8FC580
        stz     $04d2
        inc     $04d4
        jmp     @return
@ifVar04d2IsNotx348:
        lda     $04d2
        cmp     #$0020
        bcs     @ifVar04d2AtLeast32
        lda     #$0040
        sta     $b0
        lda     #$0010
        sta     $b2
        lda     #.loword(D_8ADF6D)
        sta     $c0
        shorta
        lda     #^D_8ADF6D
        sta     $c2
        longa
        jsl     FadePaletteUp
        bra     @skipIfABelowx328
@ifVar04d2AtLeast32:
        cmp     #$0328
        bcc     @skipIfABelowx328
        lda     #$0040
        sta     $b0
        lda     #$0010
        sta     $b2
        jsl     FadePaletteToBlack
@skipIfABelowx328:
        inc     $04d2
@return:
        rts

; ------------------------------------------------------------------------------

; $8FC5DC-$8FC63B (96 bytes)

D_8FC5DC:
        .incbin "assets/data/bank_8f/8fc5dc.bin", $0000, $0010
D_8FC5EC:
        .incbin "assets/data/bank_8f/8fc5dc.bin", $0010, $0010
D_8FC5FC:
        .incbin "assets/data/bank_8f/8fc5dc.bin", $0020

; ------------------------------------------------------------------------------

; [ L_8FC63C ]  $8FC63C

L_8FC63C:
.a16
.i16
        jsl     ClearBg2Map
        stz     $b6
        lda     #$0004
        sta     $b0
        lda     #$0007
        sta     $b2
        lda     #$0800
        sta     $b4
        lda     #.loword(D_8AD66B)
        sta     $c0
        shorta
        lda     #^D_8AD66B
        sta     $c2
        longa
        lda     #$01f4
        sta     $c4
        jsl     CopyTileRectBg2
        stz     $b6
        lda     #$0004
        sta     $b0
        lda     #$0007
        sta     $b2
        lda     #$0800
        sta     $b4
        lda     #.loword(D_8AD66B)
        sta     $c0
        shorta
        lda     #^D_8AD66B
        sta     $c2
        longa
        lda     #$020c
        sta     $c4
        jsl     CopyTileRectBg2
        stz     $b6
        lda     #$0004
        sta     $b0
        lda     #$0007
        sta     $b2
        lda     #$0800
        sta     $b4
        lda     #.loword(D_8AD66B)
        sta     $c0
        shorta
        lda     #^D_8AD66B
        sta     $c2
        longa
        lda     #$0214
        sta     $c4
        jsl     CopyTileRectBg2
        stz     $b6
        lda     #$0004
        sta     $b0
        lda     #$0007
        sta     $b2
        lda     #$0800
        sta     $b4
        lda     #.loword(D_8AD6A3)
        sta     $c0
        shorta
        lda     #^D_8AD6A3
        sta     $c2
        longa
        lda     #$021c
        sta     $c4
        jsl     CopyTileRectBg2
        stz     $b6
        lda     #$0004
        sta     $b0
        lda     #$0007
        sta     $b2
        lda     #$0800
        sta     $b4
        lda     #.loword(D_8AD66B)
        sta     $c0
        shorta
        lda     #^D_8AD66B
        sta     $c2
        longa
        lda     #$0224
        sta     $c4
        jsl     CopyTileRectBg2
        stz     $b6
        lda     #$0004
        sta     $b0
        lda     #$0007
        sta     $b2
        lda     #$0800
        sta     $b4
        lda     #.loword(D_8AD66B)
        sta     $c0
        shorta
        lda     #^D_8AD66B
        sta     $c2
        longa
        lda     #$022c
        sta     $c4
        jsl     CopyTileRectBg2
        stz     $b6
        lda     #$0004
        sta     $b0
        lda     #$0007
        sta     $b2
        lda     #$0800
        sta     $b4
        lda     #.loword(D_8AD66B)
        sta     $c0
        shorta
        lda     #^D_8AD66B
        sta     $c2
        longa
        lda     #$0234
        sta     $c4
        jsl     CopyTileRectBg2
        stz     $b6
        lda     #$0014
        sta     $b0
        lda     #$0001
        sta     $b2
        lda     #$0800
        sta     $b4
        lda     #.loword(D_8AD58B)
        sta     $c0
        shorta
        lda     #^D_8AD58B
        sta     $c2
        longa
        lda     #$03cc
        sta     $c4
        jsl     CopyTileRectBg2
        lda     #$5000
        sta     $037e
        lda     #$ffff
        sta     $0374
        lda     #$0800
        sta     $0376
        lda     #$0001
        sta     $0378
        lda     #$0080
        sta     $037a
        lda     #$2118
        sta     $037c
        lda     #$b000
        sta     $0380
        lda     #$007f
        sta     $0382
        lda     #$0020
        sta     $b0
        lda     #$0040
        sta     $b2
        lda     #.loword(D_8ADE6D)
        sta     $c0
        shorta
        lda     #^D_8ADE6D
        sta     $c2
        longa
        jsl     LoadPalette
        lda     #$0010
        sta     $b0
        lda     #$0100
        sta     $b2
        lda     #.loword(D_8DECB9)
        sta     $c0
        shorta
        lda     #^D_8DECB9
        sta     $c2
        longa
        jsl     LoadPalette
        lda     #$0040
        sta     $b0
        lda     #$0120
        sta     $b2
        lda     #.loword(D_82D2FF)
        sta     $c0
        shorta
        lda     #^D_82D2FF
        sta     $c2
        longa
        jsl     LoadPalette
        lda     #$0010
        sta     $b0
        lda     #$01c0
        sta     $b2
        lda     #.loword(ObjPalBob)
        sta     $c0
        shorta
        lda     #^ObjPalBob
        sta     $c2
        longa
        jsl     LoadPalette
        lda     #$0010
        sta     $b0
        lda     #$01e0
        sta     $b2
        lda     #.loword(D_83EAC2)
        sta     $c0
        shorta
        lda     #^D_83EAC2
        sta     $c2
        longa
        jsl     LoadPalette
        shorta
        lda     #$33
        sta     hW12SEL
        stz     hW34SEL
        sta     hWOBJSEL
        stz     hWBGLOG
        stz     hWOBJLOG
        lda     #$13
        sta     hTMW
        lda     #$01
        sta     hDMAP7
        lda     #$26
        sta     hBBAD7
        lda     #$8f
        sta     hA1B7
        longa
        lda     #.loword(D_8FC5DC)
        sta     hA1TL7
        lda     #$0080
        sta     $03b8
        lda     #$007e
        sta     $04dc
        lda     #$0002
        sta     $04de
        lda     #$056a
        sta     $04e0
        lda     #$0016
        sta     $04e2
        stz     $04e4
        lda     #$001c
        sta     $04e6
        stz     $04e8
        lda     #$0002
        sta     $04ea
        lda     #$0002
        sta     $04ec
        ldx     #$0010
        lda     #$0000
@countLoop:
        sta     $051a,x
        dey
        dey
        bcs     @countLoop
        stz     $051a
        stz     $051c
        stz     $051e
        stz     $0520
        stz     $0522
        lda     #$005a
        sta     $0524
        lda     #$006a
        sta     $0526
        stz     $0528
        stz     $0538
        ldx     #$0000
@loop:
        lda     f:D_8FC5FC,x
        sta     $053a,x
        inx
        inx
        cpx     #$0040
        bcc     @loop
        lda     #$0202
        sta     wOamHiBuf+8
        stz     wOamHiBuf+$10
        stz     wOamHiBuf+$12
        rts

; ------------------------------------------------------------------------------

; [ L_8FC8E0 ]  $8FC8E0

L_8FC8E0:
        jsl     ClearBg2Map
        lda     #$00e0
        sta     $b0
        lda     #$0040
        sta     $b2
        lda     #$0000
        sta     $b4
        jsl     FillPalette
        lda     #$e000
        ldx     #$0000
@loop:
        sta     wOamBuf,x
        stz     wOamBuf+2,x
        inx
        inx
        inx
        inx
        cpx     #$0200
        bcc     @loop
        lda     #$aaaa
@loop2:
        sta     wOamBuf,x
        inx
        inx
        cpx     #$0208
        bcc     @loop2
        rts

; ------------------------------------------------------------------------------

; [ L_8FC91A ]  $8FC91A

L_8FC91A:
        shorta
        stz     hW12SEL
        stz     hW34SEL
        stz     hWOBJSEL
        stz     hWBGLOG
        stz     hWOBJLOG
        stz     hTMW
        longa
        stz     $03b8
        stz     $0370
        rts

; ------------------------------------------------------------------------------

; [ L_8FC937 ]  $8FC937

L_8FC937:
        php
        phb
        shorta
        lda     #$80
        pha
        plb
        longa
        ldx     $04dc
        lda     f:D_80AC5A,x
        clc
        adc     #.loword(ArrowTiles)
        sta     $0380
        lda     #^ArrowTiles
        sta     $0382
        lda     #$6e00
        sta     $037e
        lda     #$ffff
        sta     $0374
        lda     #$0160
        sta     $0376
        lda     #$0001
        sta     $0378
        lda     #$0080
        sta     $037a
        lda     #$2118
        sta     $037c
        ldx     $04e0
        ldy     #$0000
@loop:
        lda     f:D_80AD5A,x
        clc
        adc     #$3858
        sta     wOamBuf+$100,y
        inx
        inx
        iny
        iny
        tya
        lsr     a
        lsr     a
        clc
        adc     #$3ee0
        cpx     #$0580
        bcc     @skipIfXBelowx580
        ora     #$4000
@skipIfXBelowx580:
        sta     wOamBuf+$100,y
        iny
        iny
        cpy     #$002c
        bcc     @loop
        shorta
        lda     #$83
        pha
        plb
        longa
        ldy     $04e4
        ldx     #$0318
        clc
        lda     .loword(D_839002),y
        adc     #$2f17
        sta     $7fb004,x
        lda     .loword(D_839004),y
        adc     #$2f17
        sta     $7fb042,x
        lda     .loword(D_839006),y
        adc     #$2f17
        sta     $7fb044,x
        lda     .loword(D_839008),y
        adc     #$2f17
        sta     $7fb080,x
        lda     .loword(D_83900A),y
        adc     #$2f17
        sta     $7fb082,x
        lda     .loword(D_83900C),y
        adc     #$2f17
        sta     $7fb084,x
        lda     .loword(D_83900E),y
        adc     #$2f17
        sta     $7fb00a,x
        lda     .loword(D_839010),y
        adc     #$2f17
        sta     $7fb00c,x
        lda     .loword(D_839012),y
        adc     #$2f17
        sta     $7fb04a,x
        lda     .loword(D_839014),y
        adc     #$2f17
        sta     $7fb04c,x
        lda     .loword(D_839016),y
        adc     #$2f17
        sta     $7fb04e,x
        lda     .loword(D_839018),y
        adc     #$2f17
        sta     $7fb08a,x
        lda     .loword(D_83901A),y
        adc     #$2f17
        sta     $7fb08c,x
        lda     .loword(D_83901C),y
        adc     #$2f17
        sta     $7fb08e,x
        plb
        plp
        ldx     $04e8
        lda     f:D_8F86D5,x
        sta     $c0
        lda     #$008f
        sta     $c2
        lda     #$0085
        sta     $b0
        lda     #$0050
        sta     $b2
        lda     #$3120
        sta     $b4
        lda     #$0020
        sta     $b6
        jsl     DrawSpriteList
        lda     $04e0
        clc
        adc     $04e2
        sta     $04e0
        lda     wFrameCounter
        and     #$0001
        bne     @ifFrameCounterHasBits0001
        jmp     @skipIfFrameCounterNoBits0001
@ifFrameCounterHasBits0001:
        lda     $04e8
        clc
        adc     $04ea
        bmi     @ifVar04e8Negative
        cmp     #$0010
        bcc     @skipIfABelow16
        lda     #$0000
        bra     @skipIfABelow16
@ifVar04e8Negative:
        lda     #$000e
@skipIfABelow16:
        sta     $04e8
        lda     $04e6
        clc
        adc     $04e4
        bmi     @ifVar04e6Negative
        cmp     #$02a0
        bcc     @skipIfABelowx2A0
        lda     #$0000
        bra     @skipIfABelowx2A0
@ifVar04e6Negative:
        lda     #$0284
@skipIfABelowx2A0:
        sta     $04e4
@skipIfFrameCounterNoBits0001:
        lda     $04dc
        clc
        adc     $04de
        sta     $04dc
        cmp     #$0008
        beq     @skipIfVar04dcIs8
        cmp     #$00f8
        bne     @return
@skipIfVar04dcIs8:
        lda     $04ea
        eor     #$ffff
        inc     a
        sta     $04ea
        lda     $04de
        eor     #$ffff
        inc     a
        sta     $04de
        lda     $04e2
        eor     #$ffff
        inc     a
        sta     $04e2
        lda     $04e6
        eor     #$ffff
        inc     a
        sta     $04e6
@return:
        rts

; ------------------------------------------------------------------------------

; [ L_8FCAEE ]  $8FCAEE

L_8FCAEE:
        lda     wFrameCounter
        and     #$0007
        beq     @ifFrameCounterNoBits0007
        jmp     @join
@ifFrameCounterNoBits0007:
        ldx     $04ec
        lda     f:D_8F86E5,x
        sta     $c0
        lda     #$008f
        sta     $c2
        lda     #$0058
        sta     $b0
        lda     #$0050
        sta     $b2
        lda     #$3d20
        sta     $b4
        lda     #$0024
        sta     $b6
        jsl     DrawSpriteList
        ldx     $04ec
        lda     f:D_8F86F1,x
        sta     $c0
        lda     #$008f
        sta     $c2
        lda     #$0078
        sta     $b0
        lda     #$0055
        sta     $b2
        lda     #$3e00
        sta     $b4
        lda     #$001e
        sta     $b6
        jsl     DrawSpriteList
        lda     $04ec
        inc     a
        inc     a
        cmp     #$000c
        bcc     @skipIfCountBelow12
        lda     #$0000
@skipIfCountBelow12:
        sta     $04ec
        cmp     #$0004
        beq     @ifAIs4
        jmp     @ifAIsNot4
@ifAIs4:
        lda     #$6400
        sta     $051a
        lda     #$6400
        sta     $051c
        lda     $0528
        sta     $0522
        stz     $051e
        stz     $0520
        lda     #$004a
        sta     $0524
        lda     #$006a
        sta     $0526
        lda     $0528
        clc
        adc     #$0006
        and     #$000e
        sta     $0528
        jmp     @join
@ifAIsNot4:
        lda     $04ec
        cmp     #$0006
        bne     @ifVar04ecIsNot6
        lda     #$6e00
        sta     $051a
        lda     #$5e00
        sta     $051c
        jmp     @join
@ifVar04ecIsNot6:
        lda     $04ec
        cmp     #$0008
        bne     @skipIfVar04ecIsNot8
        lda     #$7a00
        sta     $051a
        lda     #$5600
        sta     $051c
@skipIfVar04ecIsNot8:
        lda     $04ec
        cmp     #$000a
        bne     @join
        lda     $04dc
        and     #$00fe
        tax
        lda     f:AimTbl2,x
        asl     a
        asl     a
        sta     $051e
        lda     f:AimTbl1,x
        asl     a
        asl     a
        sta     $0520
@join:
        ldx     $0522
        lda     f:D_8F86FD,x
        sta     $c0
        lda     #$008f
        sta     $c2
        lda     $051a
        xba
        and     #$00ff
        sta     $b0
        lda     $051c
        xba
        and     #$00ff
        sta     $b2
        lda     f:D_8FC5EC,x
        ora     #$3000
        sta     $b4
        lda     #$0010
        sta     $b6
        jsl     DrawSpriteList
        ldx     $0528
        lda     f:D_8F86FD,x
        sta     $c0
        lda     #$008f
        sta     $c2
        lda     $0524
        sta     $b0
        lda     $0526
        sta     $b2
        lda     f:D_8FC5EC,x
        ora     #$2000
        sta     $b4
        lda     #$0011
        sta     $b6
        jsl     DrawSpriteList
        lda     $051a
        clc
        adc     $051e
        sta     $051a
        lda     $051c
        sec
        sbc     $0520
        sta     $051c
        lda     $0524
        cmp     #$005a
        bcs     @return
        inc     $0524
@return:
        rts

; ------------------------------------------------------------------------------

; [ L_8FCC59 ]  $8FCC59

L_8FCC59:
        ldy     #$0000
@loop:
        lda     $053a,y
        sta     $b0
        iny
        iny
        lda     $053a,y
        sta     $b2
        lda     $053a,y
        inc     a
        inc     a
        cmp     #$00d0
        bcc     @skipIfCountBelow208
        lda     #$0010
@skipIfCountBelow208:
        sta     $053a,y
        iny
        iny
        lda     $053a,y
        tax
        lda     f:D_8F870D,x
        sta     $c0
        lda     wFrameCounter
        and     #$0003
        bne     @skipIfFrameCounterHasBits0003
        lda     $053a,y
        inc     a
        inc     a
        and     #$0006
        sta     $be
        lda     $053a,y
        and     #$00f8
        ora     $be
        sta     $053a,y
@skipIfFrameCounterHasBits0003:
        iny
        iny
        lda     #$008f
        sta     $c2
        ldx     $053a,y
        iny
        iny
        lda     f:D_8FC5EC,x
        ora     #$3000
        sta     $b4
        lda     $0538
        sta     $b6
        phy
        jsl     DrawSpriteList
        ply
        inc     $0538
        lda     $0538
        cmp     #$0008
        bcc     @loop
        stz     $0538
        rts

; ------------------------------------------------------------------------------

; [ L_8FCCD0 ]  $8FCCD0

L_8FCCD0:
        lda     $04d2
        bne     @ifVar04d2NonZero
        jsr     L_8FC63C
        jmp     @skipIfFrameCounterHasBits0001
@ifVar04d2NonZero:
        lda     $04d2
        cmp     #$0384
        bne     @ifVar04d2IsNotx384
        jsr     L_8FC91A
        stz     $04d2
        inc     $04d4
        jmp     @return
@ifVar04d2IsNotx384:
        lda     $04d2
        cmp     #$0383
        bne     @ifVar04d2IsNotx383
        jsr     L_8FC8E0
        jmp     @skipIfFrameCounterHasBits0001
@ifVar04d2IsNotx383:
        dec     $0370
        jsl     ClearBg2Map
        stz     $b6
        lda     #$0005
        sta     $b0
        lda     #$0003
        sta     $b2
        lda     #$2c00
        sta     $b4
        lda     #.loword(D_8ADE2F)
        sta     $c0
        shorta
        lda     #^D_8ADE2F
        sta     $c2
        longa
        lda     #$030e
        sta     $c4
        jsl     CopyTileRectBg2
        jsr     L_8FC937
        jsr     L_8FCAEE
        jsr     L_8FCC59
        lda     wFrameCounter
        and     #$0001
        bne     @skipIfFrameCounterHasBits0001
        lda     #$0008
        sta     $b0
        lda     #$0040
        sta     $b2
        lda     #.loword(D_8ADE6D)
        sta     $c0
        lda     #^D_8ADE6D
        sta     $c2
        lda     wFrameCounter
        and     #$0002
        bne     @skipIfFrameCounterHasBits0002
        lda     #.loword(D_8ADEAD)
        sta     $c0
@skipIfFrameCounterHasBits0002:
        jsl     LoadPalette
@skipIfFrameCounterHasBits0001:
        inc     $04d2
@return:
        rts

; ------------------------------------------------------------------------------

; $8FCD65-$8FCE90 (300 bytes)

D_8FCD65:
        .incbin "assets/data/bank_8f/8fcd65.bin", $0000, $008c
D_8FCDF1:
        .incbin "assets/data/bank_8f/8fcd65.bin", $008c

; ------------------------------------------------------------------------------

; [ L_8FCE91 ]  $8FCE91

L_8FCE91:
.a16
.i16
        jsl     ClearBg2Map
        stz     $b6
        lda     #$0018
        sta     $b0
        lda     #$000d
        sta     $b2
        lda     #$0c00
        sta     $b4
        lda     #.loword(D_8AD31B)
        sta     $c0
        shorta
        lda     #^D_8AD31B
        sta     $c2
        longa
        lda     #$0348
        sta     $c4
        jsl     CopyTileRectBg2
        lda     #$51a0
        sta     $037e
        lda     #$ffff
        sta     $0374
        lda     #$0340
        sta     $0376
        lda     #$0001
        sta     $0378
        lda     #$0080
        sta     $037a
        lda     #$2118
        sta     $037c
        lda     #$b340
        sta     $0380
        lda     #$007f
        sta     $0382
        lda     #$0010
        sta     $b0
        lda     #$0080
        sta     $b2
        lda     #.loword(D_8ADECD)
        sta     $c0
        shorta
        lda     #^D_8ADECD
        sta     $c2
        longa
        jsl     LoadPalette
        lda     #$0010
        sta     $b0
        lda     #$00a0
        sta     $b2
        lda     #.loword(D_8ADECD)
        sta     $c0
        shorta
        lda     #^D_8ADECD
        sta     $c2
        longa
        jsl     LoadPalette
        lda     #$0010
        sta     $b0
        lda     #$0140
        sta     $b2
        lda     #.loword(D_8DECF1)
        sta     $c0
        shorta
        lda     #^D_8DECF1
        sta     $c2
        longa
        jsl     LoadPalette
        lda     #$0010
        sta     $b0
        lda     #$0180
        sta     $b2
        lda     #.loword(D_8DECD9)
        sta     $c0
        shorta
        lda     #^D_8DECD9
        sta     $c2
        longa
        jsl     LoadPalette
        ldx     #$001e
        lda     #$ffe0
@loop:
        dex
        dex
        sta     $051a,x
        bne     @loop
        ldx     #$0000
@loop2:
        lda     f:D_8FCDF1,x
        sta     $055a,x
        inx
        inx
        cpx     #$00a0
        bcc     @loop2
        lda     #$aa00
        sta     wOamHiBuf+$10
        stz     $04dc
        stz     $04de
        stz     $04e0
        stz     $04e2
        stz     $04e4
        stz     $04e6
        stz     $04e8
        stz     $04ea
        stz     $04ec
        stz     $04ee
        lda     #$0120
        sta     $04f0
        lda     #$00c8
        sta     $0364
        rts

; ------------------------------------------------------------------------------

; [ L_8FCFA7 ]  $8FCFA7

L_8FCFA7:
        lda     #$0020
        sta     $b0
        lda     #$0020
        sta     $b2
        lda     #$0000
        sta     $b4
        lda     #.loword(D_86A294)
        sta     $c0
        shorta
        lda     #^D_86A294
        sta     $c2
        longa
        lda     #$0000
        sta     $c4
        jsl     CopyTileRectBg3
        lda     #.loword(Gfx_869F3F)
        sta     $c0
        stz     $c4
        lda     #$0049
        sta     $b0
        shorta
        lda     #^Gfx_869F3F
        sta     $c2
        lda     #$7f
        sta     $c6
        longa
        jsl     DecompressGfx
        lda     #$4008
        sta     $037e
        lda     #$ffff
        sta     $0374
        lda     #$0490
        sta     $0376
        lda     #$0001
        sta     $0378
        lda     #$0080
        sta     $037a
        lda     #$2118
        sta     $037c
        lda     #$0000
        sta     $0380
        lda     #$007f
        sta     $0382
        rts

; ------------------------------------------------------------------------------

; [ L_8FD019 ]  $8FD019

L_8FD019:
        lda     #$00e0
        sta     $b0
        lda     #$0040
        sta     $b2
        lda     #$0000
        sta     $b4
        jsl     FillPalette
        lda     #$e000
        ldx     #$0000
@loop:
        sta     wOamBuf,x
        stz     wOamBuf+2,x
        inx
        inx
        inx
        inx
        cpx     #$0200
        bcc     @loop
        lda     #$aaaa
@loop2:
        sta     wOamBuf,x
        inx
        inx
        cpx     #$0208
        bcc     @loop2
        jsl     ClearBg2Map
        lda     #$5800
        sta     $037e
        lda     #$ffff
        sta     $0374
        lda     #$0800
        sta     $0376
        lda     #$0001
        sta     $0378
        lda     #$0080
        sta     $037a
        lda     #$2118
        sta     $037c
        lda     #$b000
        sta     $0380
        lda     #$007f
        sta     $0382
        stz     $0364
        rts

; ------------------------------------------------------------------------------

; [ L_8FD086 ]  $8FD086

L_8FD086:
        lda     $04e8
        bne     @skipIfVar04e8NonZero
        ldx     $04ea
        lda     f:D_8F875D,x
        sta     $c0
        lda     f:D_8F875F,x
        sta     $04e8
        inc     $04ea
        inc     $04ea
        inc     $04ea
        inc     $04ea
        lda     #$008f
        sta     $c2
        lda     #$0058
        sta     $b0
        lda     #$01a8
        sta     $b2
        lda     #$3120
        sta     $b4
        lda     #$0020
        sta     $b6
        jsl     DrawSpriteList
@skipIfVar04e8NonZero:
        lda     $04ec
        bne     @skipIfVar04ecNonZero
        ldx     $04ee
        lda     f:D_8F87C9,x
        sta     $c0
        lda     f:D_8F87CB,x
        sta     $04ec
        inc     $04ee
        inc     $04ee
        inc     $04ee
        inc     $04ee
        lda     #$008f
        sta     $c2
        lda     #$0078
        sta     $b0
        lda     #$01a8
        sta     $b2
        lda     #$3320
        sta     $b4
        lda     #$0024
        sta     $b6
        jsl     DrawSpriteList
@skipIfVar04ecNonZero:
        dec     $04e8
        dec     $04ec
        lda     wFrameCounter
        and     #$0003
        bne     @return
        lda     $04e6
        inc     a
        inc     a
        and     #$0006
        sta     $04e6
@return:
        rts

; ------------------------------------------------------------------------------

; [ L_8FD11C ]  $8FD11C

L_8FD11C:
        ldx     $04e6
        lda     $04d2
        cmp     #$0440
        bcc     @ifVar04d2Belowx440
        lda     #$01a8
        sta     $b2
        lda     f:D_8F8841,x
        bra     @join2
@ifVar04d2Belowx440:
        txa
        cmp     #$0002
        bne     @ifXIsNot2
        lda     #$01a0
        bra     @join
@ifXIsNot2:
        lda     #$01a8
@join:
        sta     $b2
        lda     f:D_8F8831,x
@join2:
        sta     $c0
        lda     #$008f
        sta     $c2
        lda     #$0058
        sta     $b0
        lda     #$3000
        sta     $b4
        lda     #$0020
        sta     $b6
        jsl     DrawSpriteList
        lda     $04e6
        clc
        adc     #$0002
        and     #$0006
        tax
        lda     $04d2
        cmp     #$0440
        bcc     @ifVar04d2Belowx4402
        lda     #$01a8
        sta     $b2
        lda     f:D_8F8841,x
        bra     @join4
@ifVar04d2Belowx4402:
        txa
        cmp     #$0002
        bne     @ifXIsNot22
        lda     #$01a0
        bra     @join3
@ifXIsNot22:
        lda     #$01a8
@join3:
        sta     $b2
        lda     f:D_8F8839,x
@join4:
        sta     $c0
        lda     #$008f
        sta     $c2
        lda     #$0078
        sta     $b0
        lda     #$3200
        sta     $b4
        lda     #$0024
        sta     $b6
        jsl     DrawSpriteList
        lda     wFrameCounter
        and     #$0007
        bne     @return
        lda     $04e6
        inc     a
        inc     a
        and     #$0006
        sta     $04e6
@return:
        rts

; ------------------------------------------------------------------------------

; [ L_8FD1C0 ]  $8FD1C0

L_8FD1C0:
        lda     $04e4
        beq     @ifVar04e4Zero
        jmp     @skipIfVar04e4NonZero
@ifVar04e4Zero:
        lda     #$0002
        sta     $04e4
        lda     #$001c
        tax
        dec     a
        dec     a
        tay
@countLoop:
        lda     $051a,y
        sta     $051a,x
        dey
        dey
        dex
        dex
        bne     @countLoop
        lda     $04dc
        clc
        adc     $051a
        sta     $b0
        lda     $04de
        bne     @ifVar04deNonZero
        lda     $b0
        cmp     #$0060
        bmi     @join
        inc     $04de
        lda     $04dc
        eor     #$ffff
        inc     a
        inc     a
        inc     a
        sta     $04dc
        bra     @join
@ifVar04deNonZero:
        lda     $04de
        dec     a
        bne     @ifVar04deIsNot1
        lda     $b0
        cmp     #$0010
        bpl     @join
        inc     $04de
        lda     $04dc
        eor     #$0fff
        dec     a
        dec     a
        sta     $04dc
        bra     @join
@ifVar04deIsNot1:
        lda     $b0
        cmp     #$0018
        bpl     @skipIfTmpB0NotUnder24
@join:
        lda     $b0
        sta     $051a
        inc     $04dc
@skipIfTmpB0NotUnder24:
        lda     #$001e
        sta     $04e0
        lda     #$00da
        sta     $04e2
@loop:
        dec     $04e0
        dec     $04e0
        ldx     $04e0
        lda     $04e2
        sta     $b0
        sec
        sbc     #$000e
        sta     $04e2
        lda     $051a,x
        sta     $b2
        lda     #$3400
        sta     $b4
        stx     $b6
        lda     f:D_8FCD65,x
        sta     $c0
        lda     #$008f
        sta     $c2
        jsl     DrawSpriteList
        lda     $04e0
        bne     @loop
@skipIfVar04e4NonZero:
        dec     $04e4
        rts

; ------------------------------------------------------------------------------

; [ L_8FD278 ]  $8FD278

L_8FD278:
        lda     $0364
        cmp     #$fffa
        beq     @skipIfVar0364IsxFFFA
        lda     wFrameCounter
        and     #$0003
        dec     a
        beq     @ifCountZero
@skipIfVar0364IsxFFFA:
        jmp     @join3
@ifCountZero:
        lda     $0364
        and     #$0007
        beq     @ifVar0364NoBits0007
        jmp     @join
@ifVar0364NoBits0007:
        lda     $04f0
        bpl     @ifVar04f0Positive
        jmp     @join
@ifVar04f0Positive:
        sec
        sbc     #$0020
        sta     $04f0
        jsl     ClearBg2Map
        stz     $b6
        dec     $b6
        lda     #$0006
        sta     $b0
        lda     #$0008
        sta     $b2
        lda     #$3000
        sta     $b4
        lda     #.loword(D_8AD60B)
        sta     $c0
        shorta
        lda     #^D_8AD60B
        sta     $c2
        longa
        lda     #$001a
        sta     $c4
        jsl     CopyTileRectBg2
        lda     #$5a00
        clc
        adc     $04f0
        sta     $037e
        lda     #$ffff
        sta     $0374
        lda     #$0040
        sta     $0376
        lda     #$0001
        sta     $0378
        lda     #$0080
        sta     $037a
        lda     #$2118
        sta     $037c
        lda     #$b000
        clc
        adc     $04f0
        adc     $04f0
        sta     $0380
        lda     #$007f
        sta     $0382
@join:
        dec     $0364
        lda     $0364
        cmp     #$0060
        bcs     @join2
        and     #$000f
        bne     @join2
        lda     #$0060
        sta     $b0
        lda     #$0010
        sta     $b2
        jsl     FadePaletteToBlack
        lda     #$01a0
        sta     $b0
        lda     #$0010
        sta     $b2
        jsl     FadePaletteToBlack
@join2:
        ldx     #$0000
@loop:
        inc     $055c,x
        txa
        clc
        adc     #$0008
        tax
        cmp     #$0050
        bne     @loop
        lda     $0364
        cmp     #$fffb
        bne     @join3
        ldx     #$0000
@loop2:
        inx
        inx
        lda     $056a,x
        clc
        adc     #$0010
        sta     $056a,x
        inx
        inx
        inx
        inx
        lda     $056a,x
        clc
        adc     #$000c
        sta     $056a,x
        inx
        inx
        cpx     #$0020
        bcc     @loop2
@join3:
        lda     wFrameCounter
        and     #$0003
        bne     @return
        lda     #$0040
        sta     $be
        ldx     #$0000
@loop3:
        lda     $055a,x
        sta     $b0
        lda     $055c,x
        cmp     #$ffe0
        bmi     @skipIfVar055cUnderxFFE0
        sta     $b2
        lda     $055e,x
        inc     a
        inc     a
        cmp     #$000c
        bne     @skipIfCountIsNot12
        lda     #$0000
@skipIfCountIsNot12:
        sta     $055e,x
        clc
        adc     $0560,x
        phx
        tax
        lda     f:D_8F8849,x
        sta     $c0
        plx
        lda     #$008f
        sta     $c2
        lda     #$3800
        sta     $b4
        lda     $be
        sta     $b6
        phx
        jsl     DrawSpriteList
        plx
@skipIfVar055cUnderxFFE0:
        inc     $be
        inc     $be
        txa
        clc
        adc     #$0008
        tax
        cmp     #$0050
        bne     @loop3
@return:
        rts

; ------------------------------------------------------------------------------

; [ L_8FD3D7 ]  $8FD3D7

L_8FD3D7:
        lda     $04d2
        bne     @ifVar04d2NonZero
        jsr     L_8FCE91
        jsr     L_8FD086
        jmp     @join3
@ifVar04d2NonZero:
        lda     $04d2
        cmp     #$0001
        bne     @ifVar04d2IsNot1
        jsr     L_8FCFA7
        jsr     L_8FD086
        jmp     @join3
@ifVar04d2IsNot1:
        lda     $04d2
        cmp     #$0780
        bne     @ifVar04d2IsNotx780
        jsr     L_8FD019
        stz     $04d2
        inc     $04d4
        jmp     @return
@ifVar04d2IsNotx780:
        lda     $04d2
        cmp     #$0180
        bcc     @ifVar04d2Belowx180
        jsr     L_8FD278
        jsr     L_8FD11C
        bra     @join
@ifVar04d2Belowx180:
        jsr     L_8FD086
@join:
        lda     $0364
        cmp     #$fffa
        bne     @skipIfVar0364IsNotxFFFA
        jsr     L_8FD1C0
@skipIfVar0364IsNotxFFFA:
        lda     wFrameCounter
        inc     a
        and     #$0007
        bne     @skipIfCountHasBits0007
        lda     #$0028
        sta     $be
        ldx     #$0050
@loop:
        lda     $055a,x
        sta     $b0
        lda     $055c,x
        sta     $b2
        lda     $055e,x
        inc     a
        inc     a
        cmp     #$000c
        bcc     @skipIfCountBelow12
        lda     #$0000
@skipIfCountBelow12:
        sta     $055e,x
        clc
        adc     $0560,x
        phx
        tax
        lda     f:D_8F8849,x
        sta     $c0
        plx
        lda     #$008f
        sta     $c2
        lda     #$2a00
        sta     $b4
        lda     $be
        sta     $b6
        phx
        jsl     DrawSpriteList
        plx
        inc     $be
        txa
        clc
        adc     #$0008
        tax
        cmp     #$00a0
        bcc     @loop
@skipIfCountHasBits0007:
        lda     $04d2
        and     #$0003
        beq     @ifVar04d2NoBits0003
        jmp     @join3
@ifVar04d2NoBits0003:
        lda     $04d2
        cmp     #$0080
        bcc     @join2
        cmp     #$0100
        bcs     @join2
        lda     #$0060
        sta     $b0
        lda     #$0010
        sta     $b2
        lda     #.loword(D_8ADE4D)
        sta     $c0
        shorta
        lda     #^D_8ADE4D
        sta     $c2
        longa
        jsl     FadePaletteUp
        lda     #$0000
        sta     $b0
        lda     #$0014
        sta     $b2
        lda     #.loword(D_86AA94)
        sta     $c0
        shorta
        lda     #^D_86AA94
        sta     $c2
        longa
        jsl     FadePaletteUp
        lda     #$01a0
        sta     $b0
        lda     #$0010
        sta     $b2
        lda     #.loword(D_8DECE5)
        sta     $c0
        shorta
        lda     #^D_8DECE5
        sta     $c2
        longa
        jsl     FadePaletteUp
@join2:
        lda     $04d2
        cmp     #$0700
        bcc     @join3
        lda     #$0000
        sta     $b0
        lda     #$0014
        sta     $b2
        jsl     FadePaletteToBlack
        lda     #$0040
        sta     $b0
        lda     #$00e0
        sta     $b2
        jsl     FadePaletteToBlack
@join3:
        inc     $0366
        inc     $04d2
@return:
        rts

; ------------------------------------------------------------------------------

; [ L_8FD515 ]  $8FD515

L_8FD515:
        shorta
        lda     #$80
        sta     hINIDISP
        longa
        lda     #.loword(Gfx_82A634)
        sta     $c0
        stz     $c4
        lda     #$0200
        sta     $b0
        shorta
        lda     #^Gfx_82A634
        sta     $c2
        lda     #$7f
        sta     $c6
        longa
        jsl     DecompressGfx
        lda     #$0020
        sta     $b0
        lda     #$0020
        sta     $b2
        lda     #$0000
        sta     $b4
        lda     #.loword(D_86B4CA)
        sta     $c0
        shorta
        lda     #^D_86B4CA
        sta     $c2
        longa
        lda     #$0000
        sta     $c4
        jsl     CopyTileRectBg3
        lda     #$0020
        sta     $b0
        lda     #$0002
        sta     $b2
        lda     #$0800
        sta     $b4
        lda     #$0000
        sta     $b6
        lda     #.loword(D_8AD58B)
        sta     $c0
        shorta
        lda     #^D_8AD58B
        sta     $c2
        longa
        lda     #$5340
        sta     $c4
        jsl     CopyTileRectVram
        lda     #$0018
        sta     $b0
        lda     #$0000
        sta     $b2
        lda     #$0000
        sta     $b4
        jsl     FillPalette
        lda     #$0010
        sta     $b0
        lda     #$0040
        sta     $b2
        lda     #.loword(D_8ADE6D)
        sta     $c0
        shorta
        lda     #^D_8ADE6D
        sta     $c2
        longa
        jsl     LoadPalette
        lda     #$0010
        sta     $b0
        lda     #$0100
        sta     $b2
        lda     #.loword(D_83FBBE)
        sta     $c0
        shorta
        lda     #^D_83FBBE
        sta     $c2
        longa
        jsl     LoadPalette
        lda     #$0010
        sta     $b0
        lda     #$0120
        sta     $b2
        lda     #.loword(ObjPalBob)
        sta     $c0
        shorta
        lda     #^ObjPalBob
        sta     $c2
        longa
        jsl     LoadPalette
        lda     #$0010
        sta     $b0
        lda     #$0140
        sta     $b2
        lda     #.loword(D_8DECAF)
        sta     $c0
        shorta
        lda     #^D_8DECAF
        sta     $c2
        longa
        jsl     LoadPalette
        lda     #$ffe0
        sta     $04dc
        stz     $04de
        sta     $04e0
        stz     $04e2
        lda     #$fff0
        sta     $0362
        lda     #$0202
        sta     wOamHiBuf+8
        rts

; ------------------------------------------------------------------------------

; [ L_8FD624 ]  $8FD624

L_8FD624:
        jsl     ClearBg2Map
        stz     $0366
        lda     #$000c
        sta     $b0
        lda     #$0028
        sta     $b2
        lda     #.loword(D_8DF30B)
        sta     $c0
        shorta
        lda     #^D_8DF30B
        sta     $c2
        longa
        jsl     LoadPalette
        dec     $0372
        rts

; ------------------------------------------------------------------------------

; [ L_8FD64A ]  $8FD64A

L_8FD64A:
        jsl     ClearBg3Map
        lda     #$0020
        sta     $b0
        lda     #$0000
        sta     $b2
        lda     #$0000
        sta     $b4
        jsl     FillPalette
        lda     #$e000
        ldx     #$0000
@loop:
        sta     wOamBuf,x
        stz     wOamBuf+2,x
        inx
        inx
        inx
        inx
        cpx     #$0200
        bne     @loop
        lda     #$aaaa
@loop2:
        sta     wOamBuf,x
        inx
        inx
        cpx     #$0208
        bne     @loop2
        lda     #$7000
        sta     $037e
        lda     #$ffff
        sta     $0374
        lda     #$1200
        sta     $0376
        lda     #$0001
        sta     $0378
        lda     #$0080
        sta     $037a
        lda     #$2118
        sta     $037c
        lda     #$0200
        sta     $0380
        lda     #$007f
        sta     $0382
        stz     $0372
        rts

; ------------------------------------------------------------------------------

; [ L_8FD6B7 ]  $8FD6B7

L_8FD6B7:
        ldx     $04de
        lda     f:D_8F874D,x
        sta     $c0
        lda     #$008f
        sta     $c2
        lda     #$0054
        sta     $b0
        lda     $04dc
        sta     $b2
        lda     #$3120
        sta     $b4
        lda     #$0020
        sta     $b6
        jsl     DrawSpriteList
        ldx     $04de
        lda     f:D_8F874D,x
        sta     $c0
        lda     #$008f
        sta     $c2
        lda     #$007c
        sta     $b0
        lda     $04dc
        sta     $b2
        lda     #$3320
        sta     $b4
        lda     #$0024
        sta     $b6
        jsl     DrawSpriteList
        lda     $04dc
        cmp     #$01a8
        bpl     @ifVar04dcNotUnderx1A8
        inc     $04dc
        lda     wFrameCounter
        and     #$0003
        bne     @return
        lda     $04de
        inc     a
        inc     a
        and     #$0006
        sta     $04de
        bra     @return
@ifVar04dcNotUnderx1A8:
        lda     #$0002
        sta     $04de
@return:
        rts

; ------------------------------------------------------------------------------

; [ L_8FD72A ]  $8FD72A

L_8FD72A:
        lda     $04dc
        cmp     #$01a8
        beq     @ifVar04dcIsx1A8
        jmp     @return
@ifVar04dcIsx1A8:
        ldx     $04e2
        lda     f:D_8F8755,x
        sta     $c0
        lda     #$008f
        sta     $c2
        lda     #$005c
        sta     $b0
        lda     #$00c8
        sta     $b2
        lda     #$7400
        sta     $b4
        lda     #$0000
        sta     $b6
        jsl     DrawSpriteList
        ldx     $04e2
        lda     f:D_8F8755,x
        sta     $c0
        lda     #$008f
        sta     $c2
        lda     #$0074
        sta     $b0
        lda     #$00c8
        sta     $b2
        lda     #$3400
        sta     $b4
        lda     #$0001
        sta     $b6
        jsl     DrawSpriteList
        ldx     $04e2
        lda     f:D_8F8755,x
        sta     $c0
        lda     #$008f
        sta     $c2
        lda     #$007c
        sta     $b0
        lda     #$00c8
        sta     $b2
        lda     #$7400
        sta     $b4
        lda     #$0002
        sta     $b6
        jsl     DrawSpriteList
        ldx     $04e2
        lda     f:D_8F8755,x
        sta     $c0
        lda     #$008f
        sta     $c2
        lda     #$0094
        sta     $b0
        lda     #$00c8
        sta     $b2
        lda     #$3400
        sta     $b4
        lda     #$0003
        sta     $b6
        jsl     DrawSpriteList
        lda     wFrameCounter
        and     #$0003
        bne     @return
        lda     $04e2
        inc     a
        inc     a
        cmp     #$0008
        beq     @return
        sta     $04e2
@return:
        rts

; ------------------------------------------------------------------------------

; [ L_8FD7E3 ]  $8FD7E3

L_8FD7E3:
        lda     $04d2
        bne     @ifVar04d2NonZero
        jsr     L_8FD515
        jmp     @join2
@ifVar04d2NonZero:
        lda     $04d2
        cmp     #$0257
        bne     @ifVar04d2IsNotx257
        jsr     L_8FD64A
        jmp     @join2
@ifVar04d2IsNotx257:
        lda     $04d2
        cmp     #$0258
        bne     @ifVar04d2IsNotx258
        jsr     L_8FD624
        stz     $04d2
        inc     $04d4
        jmp     @return
@ifVar04d2IsNotx258:
        jsr     L_8FD6B7
        jsr     L_8FD72A
        lda     $04d2
        cmp     #$0080
        bcs     @ifVar04d2AtLeast128
        lda     wFrameCounter
        and     #$0003
        bne     @join2
        lda     #$0000
        sta     $b0
        lda     #$0018
        sta     $b2
        lda     #.loword(D_86BCCA)
        sta     $c0
        shorta
        lda     #^D_86BCCA
        sta     $c2
        longa
        jsl     FadePaletteUp
        bra     @join2
@ifVar04d2AtLeast128:
        lda     $04dc
        cmp     #$0128
        bcc     @join
        cmp     #$01a8
        bpl     @join2
        lda     wFrameCounter
        and     #$0003
        bne     @join
        lda     #$0000
        sta     $b0
        lda     #$0018
        sta     $b2
        jsl     FadePaletteToBlack
@join:
        lda     $04dc
        cmp     #$0188
        bcc     @join2
        lda     wFrameCounter
        and     #$0001
        beq     @join2
        inc     $0362
@join2:
        inc     $04d2
        inc     $0366
        inc     $0366
        inc     $0366
        inc     $0366
@return:
        rts

; ------------------------------------------------------------------------------

; $8FD889-$8FD8CA (66 bytes)

D_8FD889:
        .incbin "assets/data/bank_8f/8fd889.bin", $0000, $000a
D_8FD893:
        .incbin "assets/data/bank_8f/8fd889.bin", $000a, $0020
D_8FD8B3:
        .incbin "assets/data/bank_8f/8fd889.bin", $002a

; ------------------------------------------------------------------------------

; [ L_8FD8CB ]  $8FD8CB

L_8FD8CB:
.a16
.i16
        jsl     ClearBg2Map
        stz     $b6
        lda     #$0004
        sta     $b0
        lda     #$0007
        sta     $b2
        lda     #$0800
        sta     $b4
        lda     #.loword(D_8AD66B)
        sta     $c0
        shorta
        lda     #^D_8AD66B
        sta     $c2
        longa
        lda     #$0200
        sta     $c4
        jsl     CopyTileRectBg2
        stz     $b6
        lda     #$0004
        sta     $b0
        lda     #$0007
        sta     $b2
        lda     #$0800
        sta     $b4
        lda     #.loword(D_8AD66B)
        sta     $c0
        shorta
        lda     #^D_8AD66B
        sta     $c2
        longa
        lda     #$0208
        sta     $c4
        jsl     CopyTileRectBg2
        stz     $b6
        lda     #$0004
        sta     $b0
        lda     #$0007
        sta     $b2
        lda     #$0800
        sta     $b4
        lda     #.loword(D_8AD66B)
        sta     $c0
        shorta
        lda     #^D_8AD66B
        sta     $c2
        longa
        lda     #$0210
        sta     $c4
        jsl     CopyTileRectBg2
        stz     $b6
        lda     #$0004
        sta     $b0
        lda     #$0007
        sta     $b2
        lda     #$0800
        sta     $b4
        lda     #.loword(D_8AD66B)
        sta     $c0
        shorta
        lda     #^D_8AD66B
        sta     $c2
        longa
        lda     #$0218
        sta     $c4
        jsl     CopyTileRectBg2
        stz     $b6
        lda     #$0004
        sta     $b0
        lda     #$0007
        sta     $b2
        lda     #$0800
        sta     $b4
        lda     #.loword(D_8AD66B)
        sta     $c0
        shorta
        lda     #^D_8AD66B
        sta     $c2
        longa
        lda     #$0220
        sta     $c4
        jsl     CopyTileRectBg2
        stz     $b6
        lda     #$0004
        sta     $b0
        lda     #$0007
        sta     $b2
        lda     #$0800
        sta     $b4
        lda     #.loword(D_8AD66B)
        sta     $c0
        shorta
        lda     #^D_8AD66B
        sta     $c2
        longa
        lda     #$0228
        sta     $c4
        jsl     CopyTileRectBg2
        stz     $b6
        lda     #$0004
        sta     $b0
        lda     #$0007
        sta     $b2
        lda     #$0800
        sta     $b4
        lda     #.loword(D_8AD66B)
        sta     $c0
        shorta
        lda     #^D_8AD66B
        sta     $c2
        longa
        lda     #$0230
        sta     $c4
        jsl     CopyTileRectBg2
        stz     $b6
        lda     #$0004
        sta     $b0
        lda     #$0007
        sta     $b2
        lda     #$0800
        sta     $b4
        lda     #.loword(D_8AD66B)
        sta     $c0
        shorta
        lda     #^D_8AD66B
        sta     $c2
        longa
        lda     #$0238
        sta     $c4
        jsl     CopyTileRectBg2
        stz     $b6
        lda     #$0020
        sta     $b0
        lda     #$0001
        sta     $b2
        lda     #$0800
        sta     $b4
        lda     #.loword(D_8AD58B)
        sta     $c0
        shorta
        lda     #^D_8AD58B
        sta     $c2
        longa
        lda     #$03c0
        sta     $c4
        jsl     CopyTileRectBg2
        lda     #$5800
        sta     $037e
        lda     #$ffff
        sta     $0374
        lda     #$0800
        sta     $0376
        lda     #$0001
        sta     $0378
        lda     #$0080
        sta     $037a
        lda     #$2118
        sta     $037c
        lda     #$b000
        sta     $0380
        lda     #$007f
        sta     $0382
        shorta
        lda     #$33
        sta     hW12SEL
        stz     hW34SEL
        sta     hWOBJSEL
        stz     hWBGLOG
        stz     hWOBJLOG
        lda     #$13
        sta     hTMW
        lda     #$01
        sta     hDMAP7
        lda     #$26
        sta     hBBAD7
        lda     #$8f
        sta     hA1B7
        longa
        lda     #.loword(D_8FD889)
        sta     hA1TL7
        lda     #$0080
        sta     $03b8
        ldx     #$0000
@loop:
        lda     f:D_8FD8B3,x
        sta     $051a,x
        inx
        inx
        cpx     #$0018
        bcc     @loop
        lda     #$ff20
        sta     $04dc
        lda     #$00e0
        sta     $04de
        lda     #$0050
        sta     $04e0
        stz     $04e2
        stz     $04e4
        stz     $04e6
        stz     $04e8
        lda     #$00e0
        sta     $04ea
        stz     $04ec
        stz     $04ee
        lda     #$0202
        sta     wOamHiBuf
        lda     #$aaaa
        sta     wOamHiBuf+8
        lda     #$ff20
        sta     $0368
        rts

; ------------------------------------------------------------------------------

; [ L_8FDAE1 ]  $8FDAE1

L_8FDAE1:
        lda     #.loword(OppArt00)
        sta     $c0
        stz     $c4
        lda     #$0040
        sta     $b0
        shorta
        lda     #^OppArt00
        sta     $c2
        lda     #$7f
        sta     $c6
        longa
        jsl     DecompressGfx
        lda     #$7400
        sta     $037e
        lda     #$ffff
        sta     $0374
        lda     #$0800
        sta     $0376
        lda     #$0001
        sta     $0378
        lda     #$0080
        sta     $037a
        lda     #$2118
        sta     $037c
        lda     #$0000
        sta     $0380
        lda     #$007f
        sta     $0382
        rts

; ------------------------------------------------------------------------------

; [ L_8FDB2E ]  $8FDB2E

L_8FDB2E:
        jsl     ClearBg2Map
        lda     #$5000
        sta     $037e
        lda     #$ffff
        sta     $0374
        lda     #$0800
        sta     $0376
        lda     #$0001
        sta     $0378
        lda     #$0080
        sta     $037a
        lda     #$2118
        sta     $037c
        lda     #$b000
        sta     $0380
        lda     #$007f
        sta     $0382
        lda     #$0020
        sta     $b0
        lda     #$0040
        sta     $b2
        lda     #.loword(D_8ADE6D)
        sta     $c0
        shorta
        lda     #^D_8ADE6D
        sta     $c2
        longa
        jsl     LoadPalette
        lda     #$0040
        sta     $b0
        lda     #$0080
        sta     $b2
        lda     #.loword(D_8ADEED)
        sta     $c0
        shorta
        lda     #^D_8ADEED
        sta     $c2
        longa
        jsl     LoadPalette
        lda     #$0010
        sta     $b0
        lda     #$0100
        sta     $b2
        lda     #.loword(D_8DECB9)
        sta     $c0
        shorta
        lda     #^D_8DECB9
        sta     $c2
        longa
        jsl     LoadPalette
        lda     #$0010
        sta     $b0
        lda     #$0120
        sta     $b2
        lda     #.loword(ObjPalBob)
        sta     $c0
        shorta
        lda     #^ObjPalBob
        sta     $c2
        longa
        jsl     LoadPalette
        lda     #$0040
        sta     $b0
        lda     #$0140
        sta     $b2
        lda     #.loword(D_8DECFD)
        sta     $c0
        shorta
        lda     #^D_8DECFD
        sta     $c2
        longa
        jsl     LoadPalette
        rts

; ------------------------------------------------------------------------------

; [ L_8FDBEA ]  $8FDBEA

L_8FDBEA:
        jsl     ClearBg2Map
        lda     #$00e0
        sta     $b0
        lda     #$0040
        sta     $b2
        lda     #$0000
        sta     $b4
        jsl     FillPalette
        lda     #$5800
        sta     $037e
        lda     #$ffff
        sta     $0374
        lda     #$0800
        sta     $0376
        lda     #$0001
        sta     $0378
        lda     #$0080
        sta     $037a
        lda     #$2118
        sta     $037c
        lda     #$b000
        sta     $0380
        lda     #$007f
        sta     $0382
        lda     #$e000
        ldx     #$0000
@loop:
        sta     wOamBuf,x
        stz     wOamBuf+2,x
        inx
        inx
        inx
        inx
        cpx     #$0200
        bcc     @loop
        lda     #$aaaa
@loop2:
        sta     wOamBuf,x
        inx
        inx
        cpx     #$0208
        bcc     @loop2
        rts

; ------------------------------------------------------------------------------

; [ L_8FDC54 ]  $8FDC54

L_8FDC54:
        shorta
        stz     hW12SEL
        stz     hW34SEL
        stz     hWOBJSEL
        stz     hWBGLOG
        stz     hWOBJLOG
        stz     hTMW
        longa
        stz     $03b8
        stz     $0368
        rts

; ------------------------------------------------------------------------------

; [ L_8FDC71 ]  $8FDC71

L_8FDC71:
        jsl     ClearBg2Map
        lda     #$0012
        sta     $b0
        lda     #$0003
        sta     $b2
        lda     #$1000
        sta     $b4
        lda     $04d2
        and     #$0004
        bne     @ifVar04d2HasBits0004
        lda     #$d6db
        bra     @join
@ifVar04d2HasBits0004:
        lda     #.loword(D_8AD747)
@join:
        sta     $c0
        shorta
        lda     #^D_8AD747
        sta     $c2
        longa
        lda     #$0000
        sta     $c4
        stz     $b6
        jsl     CopyTileRectBg2
        stz     $b0
@loop:
        lda     $0368
        eor     #$ffff
        inc     a
        clc
        adc     $b0
        bmi     @skipIfCountNegative
        cmp     #$00f0
        bcc     @skipIfABelow240
@skipIfCountNegative:
        jsr     L_8FDD6B
@skipIfABelow240:
        lda     $b0
        clc
        adc     #$0008
        sta     $b0
        cmp     #$00f0
        bcc     @loop
        lda     #$5180
        sta     $037e
        lda     #$ffff
        sta     $0374
        lda     #$00c0
        sta     $0376
        lda     #$0001
        sta     $0378
        lda     #$0080
        sta     $037a
        lda     #$2118
        sta     $037c
        lda     #$b000
        sta     $0380
        lda     #$007f
        sta     $0382
        lda     #$0020
        sta     $be
        ldx     #$0000
@loop2:
        lda     $051a,x
        sec
        sbc     $04dc
        cmp     #$0100
        bcs     @skipIfVar051aAtLeastx100
        sta     $b0
        lda     $051e,x
        inc     a
        inc     a
        and     #$001e
        sta     $051e,x
        phx
        tax
        lda     f:D_8FD893,x
        plx
        clc
        adc     $051c,x
        sta     $b2
        lda     #$3400
        sta     $b4
        lda     $be
        sta     $b6
        lda     $04d2
        and     #$0004
        bne     @ifVar04d2HasBits00042
        lda     $0520,x
        bra     @join2
@ifVar04d2HasBits00042:
        lda     $0520,x
        inc     a
        inc     a
@join2:
        phx
        tax
        lda     f:D_8F886D,x
        sta     $c0
        lda     #$008f
        sta     $c2
        jsl     DrawSpriteList
        plx
@skipIfVar051aAtLeastx100:
        inc     $be
        txa
        clc
        adc     #$0008
        tax
        cmp     #$0018
        bcc     @loop2
        inc     $0368
        inc     $04dc
        rts

; ------------------------------------------------------------------------------

; [ L_8FDD6B ]  $8FDD6B

L_8FDD6B:
        lda     $b0
        lsr     a
        lsr     a
        tax
        lda     #$0000
        sta     $7fb000,x
        sta     $7fb040,x
        sta     $7fb080,x
        rts

; ------------------------------------------------------------------------------

; [ L_8FDD80 ]  $8FDD80

L_8FDD80:
        lda     $04e4
        bne     @ifVar04e4NonZero
        lda     $04d2
        and     #$0006
        tax
        lda     f:D_8F8879,x
        sta     $c0
        dec     $04de
        dec     $04de
        bmi     @ifVar04deNegative
        jmp     @join
@ifVar04deNegative:
        inc     $04e4
        lda     #$00b4
        sta     $04e6
        jmp     @join
@ifVar04e4NonZero:
        dec     a
        bne     @ifCountNonZero
        dec     $04e6
        beq     @ifVar04e6Zero
        jmp     @return
@ifVar04e6Zero:
        inc     $04e4
        jmp     @return
@ifCountNonZero:
        dec     a
        bne     @ifCountNonZero2
        lda     $04d2
        and     #$0006
        tax
        lda     f:D_8F8881,x
        sta     $c0
        inc     $04de
        inc     $04de
        lda     $04de
        cmp     #$0058
        bpl     @ifVar04deNotUnder88
        jmp     @join
@ifVar04deNotUnder88:
        inc     $04e4
        lda     #$001e
        sta     $04e6
        jmp     @join
@ifCountNonZero2:
        dec     a
        bne     @ifCountNonZero3
        lda     $04d2
        and     #$0006
        tax
        lda     f:D_8F8881,x
        sta     $c0
        dec     $04e6
        beq     @ifVar04e6Zero2
        jmp     @join
@ifVar04e6Zero2:
        inc     $04e4
        dec     $04e2
        dec     $04e2
        stz     $04e6
        jmp     @join
@ifCountNonZero3:
        dec     a
        bne     @ifCountNonZero4
        lda     $04d2
        and     #$0006
        tax
        lda     f:D_8F8881,x
        sta     $c0
        lda     $04e6
        clc
        adc     $04e2
        sta     $04e6
        clc
        adc     #$0050
        sta     $04e0
        lda     $04e6
        beq     @skipIfVar04e6Zero
        cmp     #$fff0
        bcs     @skipIfAAtLeastxFFF0
@skipIfVar04e6Zero:
        inc     $04e8
        lda     $04e2
        eor     #$ffff
        inc     a
        sta     $04e2
@skipIfAAtLeastxFFF0:
        lda     $04e8
        cmp     #$0006
        bne     @join
        inc     $04e4
        dec     $04ea
        bra     @join
@ifCountNonZero4:
        dec     a
        bne     @return
        lda     $04d2
        and     #$0006
        tax
        lda     f:D_8F8879,x
        sta     $c0
        dec     $04de
        bpl     @join
        inc     $04e4
        bra     @join
@join:
        lda     $04de
        sta     $b0
        lda     $04e0
        sta     $b2
        lda     #$3000
        sta     $b4
        lda     #$0000
        sta     $b6
        lda     #$008f
        sta     $c2
        jsl     DrawSpriteList
@return:
        rts

; ------------------------------------------------------------------------------

; [ L_8FDE8E ]  $8FDE8E

L_8FDE8E:
        lda     $04ea
        cmp     #$0078
        beq     @ifVar04eaIs120
        sta     $b0
        lda     #$0050
        sta     $b2
        lda     #$3200
        sta     $b4
        lda     #$0004
        sta     $b6
        lda     $04d2
        and     #$0006
        tax
        lda     f:D_8F8889,x
        sta     $c0
        lda     #$008f
        sta     $c2
        jsl     DrawSpriteList
        lda     $04ea
        cmp     #$0000
        bcc     @return
        dec     $04ea
        bra     @return
@ifVar04eaIs120:
        lda     $04ec
        bne     @skipIfVar04ecNonZero
        ldx     $04ee
        lda     f:D_8F8891,x
        sta     $c0
        lda     f:D_8F8893,x
        sta     $04ec
        inc     $04ee
        inc     $04ee
        inc     $04ee
        inc     $04ee
        lda     #$008f
        sta     $c2
        lda     $04ea
        sta     $b0
        lda     #$0050
        sta     $b2
        lda     #$3320
        sta     $b4
        lda     #$0004
        sta     $b6
        jsl     DrawSpriteList
@skipIfVar04ecNonZero:
        dec     $04ec
@return:
        rts

; ------------------------------------------------------------------------------

; [ L_8FDF0C ]  $8FDF0C

L_8FDF0C:
        lda     $04d2
        bne     @ifVar04d2NonZero
        jsr     L_8FD8CB
        jmp     @skipIfFrameCounterHasBits0001
@ifVar04d2NonZero:
        lda     $04d2
        dec     a
        bne     @ifVar04d2IsNot1
        jsr     L_8FDAE1
        jmp     @skipIfFrameCounterHasBits0001
@ifVar04d2IsNot1:
        lda     $04d2
        dec     a
        dec     a
        bne     @ifVar04d2IsNot2
        jsr     L_8FDB2E
        jmp     @skipIfFrameCounterHasBits0001
@ifVar04d2IsNot2:
        lda     $04d2
        cmp     #$03c0
        bne     @ifVar04d2IsNotx3C0
        jsr     L_8FDC54
        stz     $04d2
        inc     $04d4
        jmp     @return
@ifVar04d2IsNotx3C0:
        lda     $04d2
        cmp     #$03bf
        bne     @ifVar04d2IsNotx3BF
        jsr     L_8FDBEA
        jmp     @skipIfFrameCounterHasBits0001
@ifVar04d2IsNotx3BF:
        lda     $0368
        cmp     #$0080
        beq     @ifVar0368Is128
        jsr     L_8FDC71
        bra     @join
@ifVar0368Is128:
        jsr     L_8FDD80
        jsr     L_8FDE8E
@join:
        lda     wFrameCounter
        and     #$0001
        bne     @skipIfFrameCounterHasBits0001
        lda     #$0008
        sta     $b0
        lda     #$0040
        sta     $b2
        lda     #.loword(D_8ADE6D)
        sta     $c0
        lda     #^D_8ADE6D
        sta     $c2
        lda     wFrameCounter
        and     #$0002
        bne     @skipIfFrameCounterHasBits0002
        lda     #.loword(D_8ADEAD)
        sta     $c0
@skipIfFrameCounterHasBits0002:
        jsl     LoadPalette
@skipIfFrameCounterHasBits0001:
        inc     $04d2
@return:
        rts

; ------------------------------------------------------------------------------

; $8FDF96-$8FDFD5 (64 bytes)

D_8FDF96:
        .incbin "assets/data/bank_8f/8fdf96.bin", $0000, $0002
D_8FDF98:
        .incbin "assets/data/bank_8f/8fdf96.bin", $0002, $001e
D_8FDFB6:
        .incbin "assets/data/bank_8f/8fdf96.bin", $0020, $0002
D_8FDFB8:
        .incbin "assets/data/bank_8f/8fdf96.bin", $0022, $0002
D_8FDFBA:
        .incbin "assets/data/bank_8f/8fdf96.bin", $0024, $0002
D_8FDFBC:
        .incbin "assets/data/bank_8f/8fdf96.bin", $0026

; ------------------------------------------------------------------------------

; [ L_8FDFD6 ]  $8FDFD6

L_8FDFD6:
.a16
        jsl     ClearBg2Map
        stz     $b6
        lda     #$0013
        sta     $b0
        lda     #$0002
        sta     $b2
        lda     #$0c00
        sta     $b4
        lda     #.loword(D_8DFA49)
        sta     $c0
        shorta
        lda     #^D_8DFA49
        sta     $c2
        longa
        lda     #$028e
        sta     $c4
        jsl     CopyTileRectBg2
        lda     #$5000
        sta     $037e
        lda     #$ffff
        sta     $0374
        lda     #$0800
        sta     $0376
        lda     #$0001
        sta     $0378
        lda     #$0080
        sta     $037a
        lda     #$2118
        sta     $037c
        lda     #$b000
        sta     $0380
        lda     #$007f
        sta     $0382
        stz     $036e
        stz     $0370
        stz     $0372
        rts

; ------------------------------------------------------------------------------

; [ L_8FE03B ]  $8FE03B

L_8FE03B:
.i16
        stz     $04dc
        stz     $04de
        stz     $04e0
        stz     $04e2
        stz     $04e4
        stz     $04e6
        lda     #$0010
        sta     $04e8
        lda     #$e000
        ldx     #$0000
@loop:
        sta     wOamBuf,x
        stz     wOamBuf+2,x
        inx
        inx
        inx
        inx
        cpx     #$0200
        bcc     @loop
        lda     #$0202
        sta     wOamHiBuf
        lda     #$aa8a
        sta     wOamHiBuf+2
        lda     #$0010
        sta     $b0
        lda     #$0100
        sta     $b2
        lda     #.loword(D_8DECB9)
        sta     $c0
        shorta
        lda     #^D_8DECB9
        sta     $c2
        longa
        jsl     LoadPalette
        lda     #$0010
        sta     $b0
        lda     #$0120
        sta     $b2
        lda     #.loword(ObjPalBob)
        sta     $c0
        shorta
        lda     #^ObjPalBob
        sta     $c2
        longa
        jsl     LoadPalette
        lda     #$0010
        sta     $b0
        lda     #$0140
        sta     $b2
        lda     #.loword(D_8DECAF)
        sta     $c0
        shorta
        lda     #^D_8DECAF
        sta     $c2
        longa
        jsl     LoadPalette
        lda     #$0010
        sta     $b0
        lda     #$0160
        sta     $b2
        lda     #.loword(D_8DED5D)
        sta     $c0
        shorta
        lda     #^D_8DED5D
        sta     $c2
        longa
        jsl     LoadPalette
        dec     $0370
        rts

; ------------------------------------------------------------------------------

; [ L_8FE0E4 ]  $8FE0E4

L_8FE0E4:
        jsl     ClearBg2Map
        stz     $0370
        rts

; ------------------------------------------------------------------------------

; [ L_8FE0EC ]  $8FE0EC

L_8FE0EC:
        lda     $04e0
        bne     @skipIfVar04e0NonZero
        ldx     $04e2
        lda     f:D_8F88AD,x
        sta     $c0
        lda     f:D_8F88AF,x
        sta     $04e0
        inc     $04e2
        inc     $04e2
        inc     $04e2
        inc     $04e2
        lda     #$008f
        sta     $c2
        lda     #$0060
        sta     $b0
        lda     #$0068
        sta     $b2
        lda     #$3000
        sta     $b4
        lda     #$0000
        sta     $b6
        jsl     DrawSpriteList
@skipIfVar04e0NonZero:
        dec     $04e0
        rts

; ------------------------------------------------------------------------------

; [ L_8FE12E ]  $8FE12E

L_8FE12E:
        lda     $04e4
        bne     @skipIfVar04e4NonZero
        ldx     $04e6
        lda     f:D_8F88D9,x
        sta     $c0
        lda     f:D_8F88DB,x
        sta     $04e4
        inc     $04e6
        inc     $04e6
        inc     $04e6
        inc     $04e6
        lda     #$008f
        sta     $c2
        lda     #$005c
        sta     $b0
        lda     #$0084
        sta     $b2
        lda     #$7400
        sta     $b4
        lda     #$0008
        sta     $b6
        jsl     DrawSpriteList
@skipIfVar04e4NonZero:
        dec     $04e4
        rts

; ------------------------------------------------------------------------------

; [ L_8FE170 ]  $8FE170

L_8FE170:
        lda     $04d2
        cmp     #$020c
        bcc     @return
        cmp     #$0254
        bcs     @return
        lda     wFrameCounter
        and     #$0002
        tax
        lda     f:D_8F890D,x
        sta     $c0
        lda     #$008f
        sta     $c2
        lda     #$0062
        clc
        adc     $04e8
        sta     $b0
        lda     #$0071
        clc
        adc     $04e8
        sta     $b2
        lda     #$0600
        sta     $b4
        lda     #$000b
        sta     $b6
        jsl     DrawSpriteList
        lda     $04e8
        beq     @return
        dec     $04e8
        dec     $04e8
@return:
        rts

; ------------------------------------------------------------------------------

; [ L_8FE1BB ]  $8FE1BB

L_8FE1BB:
        lda     $04d2
        cmp     #$0254
        bcc     @return
        cmp     #$0258
        bcs     @return
        lda     wFrameCounter
        and     #$0002
        tax
        lda     f:D_8F890D,x
        sta     $c0
        lda     #$008f
        sta     $c2
        lda     #$0062
        clc
        adc     $04e8
        sta     $b0
        lda     #$0071
        clc
        adc     $04e8
        sta     $b2
        lda     #$0600
        sta     $b4
        lda     #$000b
        sta     $b6
        jsl     DrawSpriteList
        lda     f:D_8F8911
        sta     $c0
        lda     #$008f
        sta     $c2
        lda     #$006c
        clc
        adc     $04e8
        sta     $b0
        lda     #$007b
        clc
        adc     $04e8
        sta     $b2
        lda     #$0600
        sta     $b4
        lda     #$000a
        sta     $b6
        jsl     DrawSpriteList
        lda     $04e8
        cmp     #$0010
        bcs     @return
        inc     $04e8
        inc     $04e8
@return:
        rts

; ------------------------------------------------------------------------------

; [ L_8FE234 ]  $8FE234

L_8FE234:
        lda     $04d2
        cmp     #$0258
        bcc     @return
        lda     f:D_8F8913
        sta     $c0
        lda     #$008f
        sta     $c2
        stz     $b0
        stz     $b2
        lda     #$0600
        sta     $b4
        lda     #$000a
        sta     $b6
        jsl     DrawSpriteList
@return:
        rts

; ------------------------------------------------------------------------------

; [ L_8FE25A ]  $8FE25A

L_8FE25A:
        lda     $04dc
        bne     @skipIfVar04dcNonZero
        jsl     ClearBg2Map
        ldx     $04de
        inc     $04de
        inc     $04de
        inc     $04de
        inc     $04de
        lda     f:D_8FDF98,x
        sta     $04dc
        lda     f:D_8FDF96,x
        tax
        lda     f:D_8FDFB6,x
        sta     $c4
        lda     f:D_8FDFB8,x
        sta     $b0
        lda     f:D_8FDFBA,x
        sta     $b2
        lda     f:D_8FDFBC,x
        sta     $c0
        lda     #$008a
        sta     $c2
        lda     #$2800
        sta     $b4
        stz     $b6
        jsl     CopyTileRectBg2
@skipIfVar04dcNonZero:
        dec     $04dc
        rts

; ------------------------------------------------------------------------------

; [ L_8FE2AA ]  $8FE2AA

L_8FE2AA:
        lda     $04d2
        bne     @ifVar04d2NonZero
        jsr     L_8FDFD6
        jmp     @join2
@ifVar04d2NonZero:
        lda     $04d2
        cmp     #$0001
        bne     @ifVar04d2IsNot1
        jsr     L_8FE03B
        jmp     @join2
@ifVar04d2IsNot1:
        lda     $04d2
        cmp     #$04b0
        bne     @ifVar04d2IsNotx4B0
        jsr     L_8FE0E4
        stz     $04d2
        inc     $04d4
        jmp     @return
@ifVar04d2IsNotx4B0:
        jsr     L_8FE0EC
        jsr     L_8FE12E
        jsr     L_8FE170
        jsr     L_8FE1BB
        jsr     L_8FE234
        jsr     L_8FE25A
        lda     wFrameCounter
        and     #$0003
        bne     @join2
        lda     $04d2
        cmp     #$0080
        bcs     @ifVar04d2AtLeast128
        lda     #$0040
        sta     $b0
        lda     #$0010
        sta     $b2
        lda     #.loword(D_8ADF8D)
        sta     $c0
        shorta
        lda     #^D_8ADF8D
        sta     $c2
        longa
        jsl     FadePaletteUp
        bra     @join2
@ifVar04d2AtLeast128:
        lda     $04d2
        cmp     #$0258
        bcc     @join
        cmp     #$02d8
        bcs     @join
        lda     #$0060
        sta     $b0
        lda     #$0010
        sta     $b2
        lda     #.loword(D_8DFB25)
        sta     $c0
        shorta
        lda     #^D_8DFB25
        sta     $c2
        longa
        jsl     FadePaletteUp
        bra     @join2
@join:
        lda     $04d2
        cmp     #$0430
        bcc     @join2
        lda     #$0040
        sta     $b0
        lda     #$0020
        sta     $b2
        jsl     FadePaletteToBlack
@join2:
        inc     $04d2
@return:
        rts

; ------------------------------------------------------------------------------

; $8FE35A-$8FE38D (52 bytes)

D_8FE35A:
        .incbin "assets/data/bank_8f/8fe35a.bin", $0000, $0030
D_8FE38A:
        .incbin "assets/data/bank_8f/8fe35a.bin", $0030
