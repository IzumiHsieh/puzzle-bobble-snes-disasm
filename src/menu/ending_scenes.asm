; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: ending_scenes.asm                                                    |
; |                                                                            |
; | description: ending scenes                                                 |
; +----------------------------------------------------------------------------+

.segment "menu_code"

; the story ending is a list of 9 scenes. $04d4 is the scene and $04d2 the frame in it.
; StoryEnding calls the routine of the scene once per frame. a scene sets itself up in
; its first frames, and its last frame clears $04d2 and adds 1 to $04d4

; ------------------------------------------------------------------------------

; $8FC4BA-$8FC4F9 (64 bytes)

; 4 pictures of 8 words: tilemap offset, width, height, tilemap and palette address (each with
; its bank), and 0. PanelScene does not use the palette address
EndingPanels:
        .incbin "assets/data/bank_8f/8fc4ba.bin"

; ------------------------------------------------------------------------------

; [ DrawEndingPanel ]  $8FC4FA
; draws picture $b0 in the BG2 buffer, sends it to BG1 and blanks the palettes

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
        sta     wVramDmaDest
        lda     #$ffff
        sta     wVramDma
        lda     #$0800
        sta     wVramDmaSize
        lda     #$0001
        sta     wVramDmaDMAP
        lda     #$0080
        sta     wVramDmaVMAIN
        lda     #$2118
        sta     wVramDmaBBAD
        lda     #$b000
        sta     wVramDmaSrc
        lda     #$007f
        sta     wVramDmaSrc+2
        lda     #$0020
        sta     $b0
        lda     #$0040
        sta     $b2
        lda     #$0000
        sta     $b4
        jsl     FillPalette
        rts

; ------------------------------------------------------------------------------

; [ EndPanelScene ]  $8FC580
; empty

EndPanelScene:
        rts

; ------------------------------------------------------------------------------

; [ PanelScene ]  $8FC581
; scenes 2, 4, 5 and 7: picture $b0 of EndingPanels beside the credits. $0348 frames, with a
; fade at each end

PanelScene:
        lda     $04d2
        bne     @ifVar04d2NonZero
        jsr     DrawEndingPanel
        jmp     @skipIfABelowx328
@ifVar04d2NonZero:
        lda     $04d2
        cmp     #$0348
        bne     @ifVar04d2IsNotx348
        jsr     EndPanelScene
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
        lda     #.loword(PanelPal)
        sta     $c0
        shorta
        lda     #^PanelPal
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

; hdma table for the left and right edge of window 1: 64 lines off, 64 lines x = 48-207, off
LauncherWindowHdma:
        .incbin "assets/data/bank_8f/8fc5dc.bin", $0000, $0010
; tile attributes of the balls and monsters, one word per color
EndingBallPals:
        .incbin "assets/data/bank_8f/8fc5dc.bin", $0010, $0010
; x, y, list offset and color offset of the 8 monsters
FallingMonsterInit:
        .incbin "assets/data/bank_8f/8fc5dc.bin", $0020

; ------------------------------------------------------------------------------

; [ InitLauncherScene ]  $8FC63C
; builds the background and palettes, and sets up the window that frames the picture

InitLauncherScene:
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
        lda     #.loword(EndingNightMap)
        sta     $c0
        shorta
        lda     #^EndingNightMap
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
        lda     #.loword(EndingNightMap)
        sta     $c0
        shorta
        lda     #^EndingNightMap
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
        lda     #.loword(EndingNightMap)
        sta     $c0
        shorta
        lda     #^EndingNightMap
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
        lda     #.loword(EndingLauncherMap)
        sta     $c0
        shorta
        lda     #^EndingLauncherMap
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
        lda     #.loword(EndingNightMap)
        sta     $c0
        shorta
        lda     #^EndingNightMap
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
        lda     #.loword(EndingNightMap)
        sta     $c0
        shorta
        lda     #^EndingNightMap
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
        lda     #.loword(EndingNightMap)
        sta     $c0
        shorta
        lda     #^EndingNightMap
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
        lda     #.loword(EndingGrassMap)
        sta     $c0
        shorta
        lda     #^EndingGrassMap
        sta     $c2
        longa
        lda     #$03cc
        sta     $c4
        jsl     CopyTileRectBg2
        lda     #$5000
        sta     wVramDmaDest
        lda     #$ffff
        sta     wVramDma
        lda     #$0800
        sta     wVramDmaSize
        lda     #$0001
        sta     wVramDmaDMAP
        lda     #$0080
        sta     wVramDmaVMAIN
        lda     #$2118
        sta     wVramDmaBBAD
        lda     #$b000
        sta     wVramDmaSrc
        lda     #$007f
        sta     wVramDmaSrc+2
        lda     #$0020
        sta     $b0
        lda     #$0040
        sta     $b2
        lda     #.loword(EndingNightPal)
        sta     $c0
        shorta
        lda     #^EndingNightPal
        sta     $c2
        longa
        jsl     LoadPalette
        lda     #$0010
        sta     $b0
        lda     #$0100
        sta     $b2
        lda     #.loword(EndingBubPal)
        sta     $c0
        shorta
        lda     #^EndingBubPal
        sta     $c2
        longa
        jsl     LoadPalette
        lda     #$0040
        sta     $b0
        lda     #$0120
        sta     $b2
        lda     #.loword(FallingMonsterPals)
        sta     $c0
        shorta
        lda     #^FallingMonsterPals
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
        lda     #.loword(EndingLauncherPal)
        sta     $c0
        shorta
        lda     #^EndingLauncherPal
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
        lda     #.loword(LauncherWindowHdma)
        sta     hA1TL7
        lda     #$0080
        sta     wHDMAEN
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
        lda     f:FallingMonsterInit,x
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

; [ ClearLauncherScene ]  $8FC8E0
; blanks the palettes, hides the sprites and makes the first 32 large, on the last frame

ClearLauncherScene:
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

; [ EndLauncherScene ]  $8FC91A
; turns the window off

EndLauncherScene:
        shorta
        stz     hW12SEL
        stz     hW34SEL
        stz     hWOBJSEL
        stz     hWBGLOG
        stz     hWOBJLOG
        stz     hTMW
        longa
        stz     wHDMAEN
        stz     wSendBg2Map
        rts

; ------------------------------------------------------------------------------

; [ DrawEndingLauncher ]  $8FC937
; draws the arrow, the wheel and Bub at the crank, and turns them. the arrow swings from
; angle 8 to $f8 (in $04dc, angle x 2) and back

DrawEndingLauncher:
        php
        phb
        shorta
        lda     #$80
        pha
        plb
        longa
        ldx     $04dc
        lda     f:ArrowOffsetTbl,x
        clc
        adc     #.loword(ArrowTiles)
        sta     wVramDmaSrc
        lda     #^ArrowTiles
        sta     wVramDmaSrc+2
        lda     #$6e00
        sta     wVramDmaDest
        lda     #$ffff
        sta     wVramDma
        lda     #$0160
        sta     wVramDmaSize
        lda     #$0001
        sta     wVramDmaDMAP
        lda     #$0080
        sta     wVramDmaVMAIN
        lda     #$2118
        sta     wVramDmaBBAD
        ldx     $04e0
        ldy     #$0000
@loop:
        lda     f:ArrowPosTbl,x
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
        lda     .loword(WheelMaps),y
        adc     #$2f17
        sta     $7fb004,x
        lda     .loword(WheelMaps+2),y
        adc     #$2f17
        sta     $7fb042,x
        lda     .loword(WheelMaps+4),y
        adc     #$2f17
        sta     $7fb044,x
        lda     .loword(WheelMaps+6),y
        adc     #$2f17
        sta     $7fb080,x
        lda     .loword(WheelMaps+8),y
        adc     #$2f17
        sta     $7fb082,x
        lda     .loword(WheelMaps+10),y
        adc     #$2f17
        sta     $7fb084,x
        lda     .loword(WheelMaps+12),y
        adc     #$2f17
        sta     $7fb00a,x
        lda     .loword(WheelMaps+14),y
        adc     #$2f17
        sta     $7fb00c,x
        lda     .loword(WheelMaps+16),y
        adc     #$2f17
        sta     $7fb04a,x
        lda     .loword(WheelMaps+18),y
        adc     #$2f17
        sta     $7fb04c,x
        lda     .loword(WheelMaps+20),y
        adc     #$2f17
        sta     $7fb04e,x
        lda     .loword(WheelMaps+22),y
        adc     #$2f17
        sta     $7fb08a,x
        lda     .loword(WheelMaps+24),y
        adc     #$2f17
        sta     $7fb08c,x
        lda     .loword(WheelMaps+26),y
        adc     #$2f17
        sta     $7fb08e,x
        plb
        plp
        ldx     $04e8
        lda     f:EndingCrankLists,x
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

; [ DrawEndingBob ]  $8FCAEE
; draws Bob loading the launcher, the tube that blows the ball out, the flying ball
; ($051a, $051c) and the next one. the ball flies along the arrow, by AimTbl1 and AimTbl2

DrawEndingBob:
        lda     wFrameCounter
        and     #$0007
        beq     @ifFrameCounterNoBits0007
        jmp     @join
@ifFrameCounterNoBits0007:
        ldx     $04ec
        lda     f:EndingLoaderLists,x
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
        lda     f:EndingTubeLists,x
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
        lda     f:EndingBallLists,x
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
        lda     f:EndingBallPals,x
        ora     #$3000
        sta     $b4
        lda     #$0010
        sta     $b6
        jsl     DrawSpriteList
        ldx     $0528
        lda     f:EndingBallLists,x
        sta     $c0
        lda     #$008f
        sta     $c2
        lda     $0524
        sta     $b0
        lda     $0526
        sta     $b2
        lda     f:EndingBallPals,x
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

; [ DrawFallingMonsters ]  $8FCC59
; draws the 8 monsters that float down. $053a holds x, y, list and colors of each

DrawFallingMonsters:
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
        lda     f:FallingMonsterLists,x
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
        lda     f:EndingBallPals,x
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

; [ LauncherScene ]  $8FCCD0
; scene 3: Bub and Bob at the launcher in a small picture, under the credits. $0384 frames

LauncherScene:
        lda     $04d2
        bne     @ifVar04d2NonZero
        jsr     InitLauncherScene
        jmp     @skipIfFrameCounterHasBits0001
@ifVar04d2NonZero:
        lda     $04d2
        cmp     #$0384
        bne     @ifVar04d2IsNotx384
        jsr     EndLauncherScene
        stz     $04d2
        inc     $04d4
        jmp     @return
@ifVar04d2IsNotx384:
        lda     $04d2
        cmp     #$0383
        bne     @ifVar04d2IsNotx383
        jsr     ClearLauncherScene
        jmp     @skipIfFrameCounterHasBits0001
@ifVar04d2IsNotx383:
        dec     wSendBg2Map
        jsl     ClearBg2Map
        stz     $b6
        lda     #$0005
        sta     $b0
        lda     #$0003
        sta     $b2
        lda     #$2c00
        sta     $b4
        lda     #.loword(EndingBagMap)
        sta     $c0
        shorta
        lda     #^EndingBagMap
        sta     $c2
        longa
        lda     #$030e
        sta     $c4
        jsl     CopyTileRectBg2
        jsr     DrawEndingLauncher
        jsr     DrawEndingBob
        jsr     DrawFallingMonsters
        lda     wFrameCounter
        and     #$0001
        bne     @skipIfFrameCounterHasBits0001
        lda     #$0008
        sta     $b0
        lda     #$0040
        sta     $b2
        lda     #.loword(EndingNightPal)
        sta     $c0
        lda     #^EndingNightPal
        sta     $c2
        lda     wFrameCounter
        and     #$0002
        bne     @skipIfFrameCounterHasBits0002
        lda     #.loword(EndingNightPal2)
        sta     $c0
@skipIfFrameCounterHasBits0002:
        jsl     LoadPalette
@skipIfFrameCounterHasBits0001:
        inc     $04d2
@return:
        rts

; ------------------------------------------------------------------------------

; $8FCD65-$8FCE90 (300 bytes)

; sprite lists of the 15 letters: addresses, then the lists
CongratulationsLists:
        .include "assets/ptr/CongratulationsLists.inc"
; sprite lists, see DrawSpriteList
CongratulationsSprites:
        .incbin "assets/data/bank_8f/8fcd65.bin", $001e, $006e
; x, y, picture and first list of the 20 sparkles, 10 on the book and 10 on the treasure
SparkleInit:
        .incbin "assets/data/bank_8f/8fcd65.bin", $008c

; ------------------------------------------------------------------------------

; [ InitTreasureScene ]  $8FCE91
; builds the treasure and sets up the book, its sparkles and the letters

InitTreasureScene:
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
        lda     #.loword(TreasureMap)
        sta     $c0
        shorta
        lda     #^TreasureMap
        sta     $c2
        longa
        lda     #$0348
        sta     $c4
        jsl     CopyTileRectBg2
        lda     #$51a0
        sta     wVramDmaDest
        lda     #$ffff
        sta     wVramDma
        lda     #$0340
        sta     wVramDmaSize
        lda     #$0001
        sta     wVramDmaDMAP
        lda     #$0080
        sta     wVramDmaVMAIN
        lda     #$2118
        sta     wVramDmaBBAD
        lda     #$b340
        sta     wVramDmaSrc
        lda     #$007f
        sta     wVramDmaSrc+2
        lda     #$0010
        sta     $b0
        lda     #$0080
        sta     $b2
        lda     #.loword(FallingBookPal)
        sta     $c0
        shorta
        lda     #^FallingBookPal
        sta     $c2
        longa
        jsl     LoadPalette
        lda     #$0010
        sta     $b0
        lda     #$00a0
        sta     $b2
        lda     #.loword(FallingBookPal)
        sta     $c0
        shorta
        lda     #^FallingBookPal
        sta     $c2
        longa
        jsl     LoadPalette
        lda     #$0010
        sta     $b0
        lda     #$0140
        sta     $b2
        lda     #.loword(CongratulationsPal)
        sta     $c0
        shorta
        lda     #^CongratulationsPal
        sta     $c2
        longa
        jsl     LoadPalette
        lda     #$0010
        sta     $b0
        lda     #$0180
        sta     $b2
        lda     #.loword(BookSparklePal)
        sta     $c0
        shorta
        lda     #^BookSparklePal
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
        lda     f:SparkleInit,x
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
        sta     wBG2VOFS
        rts

; ------------------------------------------------------------------------------

; [ LoadStarSky ]  $8FCFA7
; loads the sky with the constellations, in the second frame

LoadStarSky:
        lda     #$0020
        sta     $b0
        lda     #$0020
        sta     $b2
        lda     #$0000
        sta     $b4
        lda     #.loword(StarSkyMap)
        sta     $c0
        shorta
        lda     #^StarSkyMap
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
        sta     wVramDmaDest
        lda     #$ffff
        sta     wVramDma
        lda     #$0490
        sta     wVramDmaSize
        lda     #$0001
        sta     wVramDmaDMAP
        lda     #$0080
        sta     wVramDmaVMAIN
        lda     #$2118
        sta     wVramDmaBBAD
        lda     #$0000
        sta     wVramDmaSrc
        lda     #$007f
        sta     wVramDmaSrc+2
        rts

; ------------------------------------------------------------------------------

; [ ClearTreasureScene ]  $8FD019
; blanks the palettes, the sprites and BG2

ClearTreasureScene:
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
        sta     wVramDmaDest
        lda     #$ffff
        sta     wVramDma
        lda     #$0800
        sta     wVramDmaSize
        lda     #$0001
        sta     wVramDmaDMAP
        lda     #$0080
        sta     wVramDmaVMAIN
        lda     #$2118
        sta     wVramDmaBBAD
        lda     #$b000
        sta     wVramDmaSrc
        lda     #$007f
        sta     wVramDmaSrc+2
        stz     wBG2VOFS
        rts

; ------------------------------------------------------------------------------

; [ DrawBubBobWaiting ]  $8FD086
; draws Bub and Bob looking around, before the book comes

DrawBubBobWaiting:
        lda     $04e8
        bne     @skipIfVar04e8NonZero
        ldx     $04ea
        lda     f:BubWaitAnim,x
        sta     $c0
        lda     f:BubWaitAnim+2,x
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
        lda     f:BobWaitAnim,x
        sta     $c0
        lda     f:BobWaitAnim+2,x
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

; [ DrawBubBobJumping ]  $8FD11C
; draws them jumping in turn, and side by side from frame $0440 on

DrawBubBobJumping:
        ldx     $04e6
        lda     $04d2
        cmp     #$0440
        bcc     @ifVar04d2Belowx440
        lda     #$01a8
        sta     $b2
        lda     f:BubBobCheerLists,x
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
        lda     f:BubJumpLists,x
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
        lda     f:BubBobCheerLists,x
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
        lda     f:BobJumpLists,x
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

; [ DrawCongratulations ]  $8FD1C0
; draws the 15 letters. the first one moves, and each of the others follows the one before
; it: down to $60, up to $10, and to rest at $18. $04de counts these three steps

DrawCongratulations:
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
        lda     f:CongratulationsLists,x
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

; [ LowerBook ]  $8FD278
; moves the book down with its 10 sparkles, one pixel every 4 frames, and draws its tiles
; 8 pixels at a time. darkens the treasure behind it at the end

LowerBook:
        lda     wBG2VOFS
        cmp     #$fffa
        beq     @skipIfVar0364IsxFFFA
        lda     wFrameCounter
        and     #$0003
        dec     a
        beq     @ifCountZero
@skipIfVar0364IsxFFFA:
        jmp     @join3
@ifCountZero:
        lda     wBG2VOFS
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
        lda     #.loword(FallingBookMap)
        sta     $c0
        shorta
        lda     #^FallingBookMap
        sta     $c2
        longa
        lda     #$001a
        sta     $c4
        jsl     CopyTileRectBg2
        lda     #$5a00
        clc
        adc     $04f0
        sta     wVramDmaDest
        lda     #$ffff
        sta     wVramDma
        lda     #$0040
        sta     wVramDmaSize
        lda     #$0001
        sta     wVramDmaDMAP
        lda     #$0080
        sta     wVramDmaVMAIN
        lda     #$2118
        sta     wVramDmaBBAD
        lda     #$b000
        clc
        adc     $04f0
        adc     $04f0
        sta     wVramDmaSrc
        lda     #$007f
        sta     wVramDmaSrc+2
@join:
        dec     wBG2VOFS
        lda     wBG2VOFS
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
        lda     wBG2VOFS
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
        lda     f:SparkleLists,x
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

; [ TreasureScene ]  $8FD3D7
; scene 1: the treasure, the book that comes down and CONGRATULATIONS. $0780 frames

TreasureScene:
        lda     $04d2
        bne     @ifVar04d2NonZero
        jsr     InitTreasureScene
        jsr     DrawBubBobWaiting
        jmp     @join3
@ifVar04d2NonZero:
        lda     $04d2
        cmp     #$0001
        bne     @ifVar04d2IsNot1
        jsr     LoadStarSky
        jsr     DrawBubBobWaiting
        jmp     @join3
@ifVar04d2IsNot1:
        lda     $04d2
        cmp     #$0780
        bne     @ifVar04d2IsNotx780
        jsr     ClearTreasureScene
        stz     $04d2
        inc     $04d4
        jmp     @return
@ifVar04d2IsNotx780:
        lda     $04d2
        cmp     #$0180
        bcc     @ifVar04d2Belowx180
        jsr     LowerBook
        jsr     DrawBubBobJumping
        bra     @join
@ifVar04d2Belowx180:
        jsr     DrawBubBobWaiting
@join:
        lda     wBG2VOFS
        cmp     #$fffa
        bne     @skipIfVar0364IsNotxFFFA
        jsr     DrawCongratulations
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
        lda     f:SparkleLists,x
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
        lda     #.loword(TreasurePal)
        sta     $c0
        shorta
        lda     #^TreasurePal
        sta     $c2
        longa
        jsl     FadePaletteUp
        lda     #$0000
        sta     $b0
        lda     #$0014
        sta     $b2
        lda     #.loword(StarSkyPal)
        sta     $c0
        shorta
        lda     #^StarSkyPal
        sta     $c2
        longa
        jsl     FadePaletteUp
        lda     #$01a0
        sta     $b0
        lda     #$0010
        sta     $b2
        lda     #.loword(TreasureSparklePal)
        sta     $c0
        shorta
        lda     #^TreasureSparklePal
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
        inc     wBG3VOFS
        inc     $04d2
@return:
        rts

; ------------------------------------------------------------------------------

; [ InitFallScene ]  $8FD515
; loads the bubbles and the grass

InitFallScene:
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
        lda     #.loword(BubbleSkyMap)
        sta     $c0
        shorta
        lda     #^BubbleSkyMap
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
        lda     #.loword(EndingGrassMap)
        sta     $c0
        shorta
        lda     #^EndingGrassMap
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
        lda     #.loword(EndingNightPal)
        sta     $c0
        shorta
        lda     #^EndingNightPal
        sta     $c2
        longa
        jsl     LoadPalette
        lda     #$0010
        sta     $b0
        lda     #$0100
        sta     $b2
        lda     #.loword(MenuBubPal)
        sta     $c0
        shorta
        lda     #^MenuBubPal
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
        lda     #.loword(DustPal)
        sta     $c0
        shorta
        lda     #^DustPal
        sta     $c2
        longa
        jsl     LoadPalette
        lda     #$ffe0
        sta     $04dc
        stz     $04de
        sta     $04e0
        stz     $04e2
        lda     #$fff0
        sta     wBG1VOFS
        lda     #$0202
        sta     wOamHiBuf+8
        rts

; ------------------------------------------------------------------------------

; [ EndFallScene ]  $8FD624
; loads the colors of the credits text and turns on sending the BG3 buffer

EndFallScene:
        jsl     ClearBg2Map
        stz     wBG3VOFS
        lda     #$000c
        sta     $b0
        lda     #$0028
        sta     $b2
        lda     #.loword(CreditsTextPals)
        sta     $c0
        shorta
        lda     #^CreditsTextPals
        sta     $c2
        longa
        jsl     LoadPalette
        dec     wSendBg3Map
        rts

; ------------------------------------------------------------------------------

; [ ClearFallScene ]  $8FD64A
; blanks the palette, the sprites and BG3, and loads sprite tiles for the next scene

ClearFallScene:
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
        sta     wVramDmaDest
        lda     #$ffff
        sta     wVramDma
        lda     #$1200
        sta     wVramDmaSize
        lda     #$0001
        sta     wVramDmaDMAP
        lda     #$0080
        sta     wVramDmaVMAIN
        lda     #$2118
        sta     wVramDmaBBAD
        lda     #$0200
        sta     wVramDmaSrc
        lda     #$007f
        sta     wVramDmaSrc+2
        stz     wSendBg3Map
        rts

; ------------------------------------------------------------------------------

; [ DrawBubBobFalling ]  $8FD6B7
; draws Bub and Bob at height $04dc, one pixel lower each frame until they land at $01a8

DrawBubBobFalling:
        ldx     $04de
        lda     f:FallingBubBobLists,x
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
        lda     f:FallingBubBobLists,x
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

; [ DrawLandingDust ]  $8FD72A
; draws the puffs of dust when they land

DrawLandingDust:
        lda     $04dc
        cmp     #$01a8
        beq     @ifVar04dcIsx1A8
        jmp     @return
@ifVar04dcIsx1A8:
        ldx     $04e2
        lda     f:LandingDustLists,x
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
        lda     f:LandingDustLists,x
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
        lda     f:LandingDustLists,x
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
        lda     f:LandingDustLists,x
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

; [ FallScene ]  $8FD7E3
; scene 0: Bub and Bob fall through the bubbles onto the grass. $0258 frames

FallScene:
        lda     $04d2
        bne     @ifVar04d2NonZero
        jsr     InitFallScene
        jmp     @join2
@ifVar04d2NonZero:
        lda     $04d2
        cmp     #$0257
        bne     @ifVar04d2IsNotx257
        jsr     ClearFallScene
        jmp     @join2
@ifVar04d2IsNotx257:
        lda     $04d2
        cmp     #$0258
        bne     @ifVar04d2IsNotx258
        jsr     EndFallScene
        stz     $04d2
        inc     $04d4
        jmp     @return
@ifVar04d2IsNotx258:
        jsr     DrawBubBobFalling
        jsr     DrawLandingDust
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
        lda     #.loword(BubbleSkyPal)
        sta     $c0
        shorta
        lda     #^BubbleSkyPal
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
        inc     wBG1VOFS
@join2:
        inc     $04d2
        inc     wBG3VOFS
        inc     wBG3VOFS
        inc     wBG3VOFS
        inc     wBG3VOFS
@return:
        rts

; ------------------------------------------------------------------------------

; $8FD889-$8FD8CA (66 bytes)

; the same table as LauncherWindowHdma
ParadeWindowHdma:
        .incbin "assets/data/bank_8f/8fd889.bin", $0000, $000a
; how far down a flying monster is, 16 steps
FlyingMonsterBob:
        .incbin "assets/data/bank_8f/8fd889.bin", $000a, $0020
; x, y, step and list offset of the 3 flying monsters
FlyingMonsterInit:
        .incbin "assets/data/bank_8f/8fd889.bin", $002a

; ------------------------------------------------------------------------------

; [ InitParadeScene ]  $8FD8CB
; builds the background and sets up the window and the three flying monsters

InitParadeScene:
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
        lda     #.loword(EndingNightMap)
        sta     $c0
        shorta
        lda     #^EndingNightMap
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
        lda     #.loword(EndingNightMap)
        sta     $c0
        shorta
        lda     #^EndingNightMap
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
        lda     #.loword(EndingNightMap)
        sta     $c0
        shorta
        lda     #^EndingNightMap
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
        lda     #.loword(EndingNightMap)
        sta     $c0
        shorta
        lda     #^EndingNightMap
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
        lda     #.loword(EndingNightMap)
        sta     $c0
        shorta
        lda     #^EndingNightMap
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
        lda     #.loword(EndingNightMap)
        sta     $c0
        shorta
        lda     #^EndingNightMap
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
        lda     #.loword(EndingNightMap)
        sta     $c0
        shorta
        lda     #^EndingNightMap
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
        lda     #.loword(EndingNightMap)
        sta     $c0
        shorta
        lda     #^EndingNightMap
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
        lda     #.loword(EndingGrassMap)
        sta     $c0
        shorta
        lda     #^EndingGrassMap
        sta     $c2
        longa
        lda     #$03c0
        sta     $c4
        jsl     CopyTileRectBg2
        lda     #$5800
        sta     wVramDmaDest
        lda     #$ffff
        sta     wVramDma
        lda     #$0800
        sta     wVramDmaSize
        lda     #$0001
        sta     wVramDmaDMAP
        lda     #$0080
        sta     wVramDmaVMAIN
        lda     #$2118
        sta     wVramDmaBBAD
        lda     #$b000
        sta     wVramDmaSrc
        lda     #$007f
        sta     wVramDmaSrc+2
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
        lda     #.loword(ParadeWindowHdma)
        sta     hA1TL7
        lda     #$0080
        sta     wHDMAEN
        ldx     #$0000
@loop:
        lda     f:FlyingMonsterInit,x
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
        sta     wBG1HOFS
        rts

; ------------------------------------------------------------------------------

; [ LoadParadeArt ]  $8FDAE1
; loads OppArt00 as sprite tiles again, in the second frame: ClearFallScene has replaced them

LoadParadeArt:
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
        sta     wVramDmaDest
        lda     #$ffff
        sta     wVramDma
        lda     #$0800
        sta     wVramDmaSize
        lda     #$0001
        sta     wVramDmaDMAP
        lda     #$0080
        sta     wVramDmaVMAIN
        lda     #$2118
        sta     wVramDmaBBAD
        lda     #$0000
        sta     wVramDmaSrc
        lda     #$007f
        sta     wVramDmaSrc+2
        rts

; ------------------------------------------------------------------------------

; [ LoadParadePals ]  $8FDB2E
; loads the palettes, in the third frame

LoadParadePals:
        jsl     ClearBg2Map
        lda     #$5000
        sta     wVramDmaDest
        lda     #$ffff
        sta     wVramDma
        lda     #$0800
        sta     wVramDmaSize
        lda     #$0001
        sta     wVramDmaDMAP
        lda     #$0080
        sta     wVramDmaVMAIN
        lda     #$2118
        sta     wVramDmaBBAD
        lda     #$b000
        sta     wVramDmaSrc
        lda     #$007f
        sta     wVramDmaSrc+2
        lda     #$0020
        sta     $b0
        lda     #$0040
        sta     $b2
        lda     #.loword(EndingNightPal)
        sta     $c0
        shorta
        lda     #^EndingNightPal
        sta     $c2
        longa
        jsl     LoadPalette
        lda     #$0040
        sta     $b0
        lda     #$0080
        sta     $b2
        lda     #.loword(ParadePal)
        sta     $c0
        shorta
        lda     #^ParadePal
        sta     $c2
        longa
        jsl     LoadPalette
        lda     #$0010
        sta     $b0
        lda     #$0100
        sta     $b2
        lda     #.loword(EndingBubPal)
        sta     $c0
        shorta
        lda     #^EndingBubPal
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
        lda     #.loword(FlyingMonsterPals)
        sta     $c0
        shorta
        lda     #^FlyingMonsterPals
        sta     $c2
        longa
        jsl     LoadPalette
        rts

; ------------------------------------------------------------------------------

; [ ClearParadeScene ]  $8FDBEA
; like ClearTreasureScene

ClearParadeScene:
        jsl     ClearBg2Map
        lda     #$00e0
        sta     $b0
        lda     #$0040
        sta     $b2
        lda     #$0000
        sta     $b4
        jsl     FillPalette
        lda     #$5800
        sta     wVramDmaDest
        lda     #$ffff
        sta     wVramDma
        lda     #$0800
        sta     wVramDmaSize
        lda     #$0001
        sta     wVramDmaDMAP
        lda     #$0080
        sta     wVramDmaVMAIN
        lda     #$2118
        sta     wVramDmaBBAD
        lda     #$b000
        sta     wVramDmaSrc
        lda     #$007f
        sta     wVramDmaSrc+2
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

; [ EndParadeScene ]  $8FDC54
; turns the window off

EndParadeScene:
        shorta
        stz     hW12SEL
        stz     hW34SEL
        stz     hWOBJSEL
        stz     hWBGLOG
        stz     hWOBJLOG
        stz     hTMW
        longa
        stz     wHDMAEN
        stz     wBG1HOFS
        rts

; ------------------------------------------------------------------------------

; [ ScrollParade ]  $8FDC71
; scrolls the row of monsters by one pixel, in two alternating pictures, and draws the
; three that fly. $0368 goes from $ff20 to $80

ScrollParade:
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
        lda     #.loword(ParadeMap1)
        bra     @join
@ifVar04d2HasBits0004:
        lda     #.loword(ParadeMap2)
@join:
        sta     $c0
        shorta
        lda     #^ParadeMap2
        sta     $c2
        longa
        lda     #$0000
        sta     $c4
        stz     $b6
        jsl     CopyTileRectBg2
        stz     $b0
@loop:
        lda     wBG1HOFS
        eor     #$ffff
        inc     a
        clc
        adc     $b0
        bmi     @skipIfCountNegative
        cmp     #$00f0
        bcc     @skipIfABelow240
@skipIfCountNegative:
        jsr     EraseParadeColumn
@skipIfABelow240:
        lda     $b0
        clc
        adc     #$0008
        sta     $b0
        cmp     #$00f0
        bcc     @loop
        lda     #$5180
        sta     wVramDmaDest
        lda     #$ffff
        sta     wVramDma
        lda     #$00c0
        sta     wVramDmaSize
        lda     #$0001
        sta     wVramDmaDMAP
        lda     #$0080
        sta     wVramDmaVMAIN
        lda     #$2118
        sta     wVramDmaBBAD
        lda     #$b000
        sta     wVramDmaSrc
        lda     #$007f
        sta     wVramDmaSrc+2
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
        lda     f:FlyingMonsterBob,x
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
        lda     f:FlyingMonsterLists,x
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
        inc     wBG1HOFS
        inc     $04dc
        rts

; ------------------------------------------------------------------------------

; [ EraseParadeColumn ]  $8FDD6B
; erases tile column $b0 / 8 of the row, where it is outside the picture

EraseParadeColumn:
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

; [ DrawParadeBub ]  $8FDD80
; draws Bub: he walks through the picture, comes back, waits, jumps three times and leaves.
; $04e4 is the step

DrawParadeBub:
        lda     $04e4
        bne     @ifVar04e4NonZero
        lda     $04d2
        and     #$0006
        tax
        lda     f:ParadeWalkLists,x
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
        lda     f:ParadeWalkBackLists,x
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
        lda     f:ParadeWalkBackLists,x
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
        lda     f:ParadeWalkBackLists,x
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
        lda     f:ParadeWalkLists,x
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

; [ DrawParadeBob ]  $8FDE8E
; draws Bob, who follows, waits in the middle and leaves with Bub

DrawParadeBob:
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
        lda     f:ParadeBobLists,x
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
        lda     f:ParadeBobWaitAnim,x
        sta     $c0
        lda     f:ParadeBobWaitAnim+2,x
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

; [ ParadeScene ]  $8FDF0C
; scene 6: a parade of monsters, and then Bub and Bob. $03c0 frames

ParadeScene:
        lda     $04d2
        bne     @ifVar04d2NonZero
        jsr     InitParadeScene
        jmp     @skipIfFrameCounterHasBits0001
@ifVar04d2NonZero:
        lda     $04d2
        dec     a
        bne     @ifVar04d2IsNot1
        jsr     LoadParadeArt
        jmp     @skipIfFrameCounterHasBits0001
@ifVar04d2IsNot1:
        lda     $04d2
        dec     a
        dec     a
        bne     @ifVar04d2IsNot2
        jsr     LoadParadePals
        jmp     @skipIfFrameCounterHasBits0001
@ifVar04d2IsNot2:
        lda     $04d2
        cmp     #$03c0
        bne     @ifVar04d2IsNotx3C0
        jsr     EndParadeScene
        stz     $04d2
        inc     $04d4
        jmp     @return
@ifVar04d2IsNotx3C0:
        lda     $04d2
        cmp     #$03bf
        bne     @ifVar04d2IsNotx3BF
        jsr     ClearParadeScene
        jmp     @skipIfFrameCounterHasBits0001
@ifVar04d2IsNotx3BF:
        lda     wBG1HOFS
        cmp     #$0080
        beq     @ifVar0368Is128
        jsr     ScrollParade
        bra     @join
@ifVar0368Is128:
        jsr     DrawParadeBub
        jsr     DrawParadeBob
@join:
        lda     wFrameCounter
        and     #$0001
        bne     @skipIfFrameCounterHasBits0001
        lda     #$0008
        sta     $b0
        lda     #$0040
        sta     $b2
        lda     #.loword(EndingNightPal)
        sta     $c0
        lda     #^EndingNightPal
        sta     $c2
        lda     wFrameCounter
        and     #$0002
        bne     @skipIfFrameCounterHasBits0002
        lda     #.loword(EndingNightPal2)
        sta     $c0
@skipIfFrameCounterHasBits0002:
        jsl     LoadPalette
@skipIfFrameCounterHasBits0001:
        inc     $04d2
@return:
        rts

; ------------------------------------------------------------------------------

; $8FDF96-$8FDFD5 (64 bytes)

; pairs of picture (offset in BookPictures) and frames
BookAnim:
        .incbin "assets/data/bank_8f/8fdf96.bin", $0000, $0002
        .incbin "assets/data/bank_8f/8fdf96.bin", $0002, $001e
; tilemap offset, width, height and address of the 4 pictures of the book
BookPictures:
        .incbin "assets/data/bank_8f/8fdf96.bin", $0020, $0002
        .incbin "assets/data/bank_8f/8fdf96.bin", $0022, $0002
        .incbin "assets/data/bank_8f/8fdf96.bin", $0024, $0002
        .incbin "assets/data/bank_8f/8fdf96.bin", $0026

; ------------------------------------------------------------------------------

; [ InitBookScene ]  $8FDFD6
; draws GOOD NIGHT, still in black

InitBookScene:
.a16
        jsl     ClearBg2Map
        stz     $b6
        lda     #$0013
        sta     $b0
        lda     #$0002
        sta     $b2
        lda     #$0c00
        sta     $b4
        lda     #.loword(GoodNightMap)
        sta     $c0
        shorta
        lda     #^GoodNightMap
        sta     $c2
        longa
        lda     #$028e
        sta     $c4
        jsl     CopyTileRectBg2
        lda     #$5000
        sta     wVramDmaDest
        lda     #$ffff
        sta     wVramDma
        lda     #$0800
        sta     wVramDmaSize
        lda     #$0001
        sta     wVramDmaDMAP
        lda     #$0080
        sta     wVramDmaVMAIN
        lda     #$2118
        sta     wVramDmaBBAD
        lda     #$b000
        sta     wVramDmaSrc
        lda     #$007f
        sta     wVramDmaSrc+2
        stz     wSendSign
        stz     wSendBg2Map
        stz     wSendBg3Map
        rts

; ------------------------------------------------------------------------------

; [ InitBookSprites ]  $8FE03B
; hides the sprites and loads their palettes

InitBookSprites:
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
        lda     #.loword(EndingBubPal)
        sta     $c0
        shorta
        lda     #^EndingBubPal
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
        lda     #.loword(DustPal)
        sta     $c0
        shorta
        lda     #^DustPal
        sta     $c2
        longa
        jsl     LoadPalette
        lda     #$0010
        sta     $b0
        lda     #$0160
        sta     $b2
        lda     #.loword(BookMonsterPal)
        sta     $c0
        shorta
        lda     #^BookMonsterPal
        sta     $c2
        longa
        jsl     LoadPalette
        dec     wSendBg2Map
        rts

; ------------------------------------------------------------------------------

; [ EndBookScene ]  $8FE0E4
; clears BG2

EndBookScene:
        jsl     ClearBg2Map
        stz     wSendBg2Map
        rts

; ------------------------------------------------------------------------------

; [ DrawBookBubBob ]  $8FE0EC
; draws Bub and Bob looking out of the book

DrawBookBubBob:
        lda     $04e0
        bne     @skipIfVar04e0NonZero
        ldx     $04e2
        lda     f:BookBubBobAnim,x
        sta     $c0
        lda     f:BookBubBobAnim+2,x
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

; [ DrawBookDust ]  $8FE12E
; draws a puff of dust each time the book shuts

DrawBookDust:
        lda     $04e4
        bne     @skipIfVar04e4NonZero
        ldx     $04e6
        lda     f:BookDustAnim,x
        sta     $c0
        lda     f:BookDustAnim+2,x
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

; [ DrawBookMonster ]  $8FE170
; draws the monster that looks out of the book, frames $020c-$0253

DrawBookMonster:
        lda     $04d2
        cmp     #$020c
        bcc     @return
        cmp     #$0254
        bcs     @return
        lda     wFrameCounter
        and     #$0002
        tax
        lda     f:BookMonsterLists,x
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

; [ DrawBookMonsterLeave ]  $8FE1BB
; draws it going back in, frames $0254-$0257

DrawBookMonsterLeave:
        lda     $04d2
        cmp     #$0254
        bcc     @return
        cmp     #$0258
        bcs     @return
        lda     wFrameCounter
        and     #$0002
        tax
        lda     f:BookMonsterLists,x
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
        lda     f:BookMonsterLeaveList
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

; [ HideBookMonster ]  $8FE234
; hides the monster, from frame $0258 on

HideBookMonster:
        lda     $04d2
        cmp     #$0258
        bcc     @return
        lda     f:BookMonsterHiddenList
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

; [ AnimateBook ]  $8FE25A
; draws the book opening and closing

AnimateBook:
        lda     $04dc
        bne     @skipIfVar04dcNonZero
        jsl     ClearBg2Map
        ldx     $04de
        inc     $04de
        inc     $04de
        inc     $04de
        inc     $04de
        lda     f:BookAnim+2,x
        sta     $04dc
        lda     f:BookAnim,x
        tax
        lda     f:BookPictures,x
        sta     $c4
        lda     f:BookPictures+2,x
        sta     $b0
        lda     f:BookPictures+4,x
        sta     $b2
        lda     f:BookPictures+6,x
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

; [ BookScene ]  $8FE2AA
; scene 8: the book shuts on Bub, Bob and a monster. GOOD NIGHT. $04b0 frames

BookScene:
        lda     $04d2
        bne     @ifVar04d2NonZero
        jsr     InitBookScene
        jmp     @join2
@ifVar04d2NonZero:
        lda     $04d2
        cmp     #$0001
        bne     @ifVar04d2IsNot1
        jsr     InitBookSprites
        jmp     @join2
@ifVar04d2IsNot1:
        lda     $04d2
        cmp     #$04b0
        bne     @ifVar04d2IsNotx4B0
        jsr     EndBookScene
        stz     $04d2
        inc     $04d4
        jmp     @return
@ifVar04d2IsNotx4B0:
        jsr     DrawBookBubBob
        jsr     DrawBookDust
        jsr     DrawBookMonster
        jsr     DrawBookMonsterLeave
        jsr     HideBookMonster
        jsr     AnimateBook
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
        lda     #.loword(BookPal)
        sta     $c0
        shorta
        lda     #^BookPal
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
        lda     #.loword(LetteringPal)
        sta     $c0
        shorta
        lda     #^LetteringPal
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

; portrait to draw for each character: normal, beaten
VersusExpressions:
        .incbin "assets/data/bank_8f/8fe35a.bin", $0000, $0030
; positions of the box at start and quit
VersusChoiceBoxPos:
        .incbin "assets/data/bank_8f/8fe35a.bin", $0030
