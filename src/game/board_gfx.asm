; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: board_gfx.asm                                                        |
; |                                                                            |
; | description: board tilemap setup, shadow tile upload, cell redraw          |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; [ InitBoardMap ]  $80840B
; builds the tilemap that shows the pictures of the boards, in VRAM and in its buffer.
; a picture has 12x24 tiles, numbered from top to bottom

InitBoardMap:
        php
        longai
        lda     wTwoBoards
        bne     @ifTwoBoardsNonZero
        jsr     InitBoardMap1
        bra     @return
@ifTwoBoardsNonZero:
        jsr     InitBoardMap2
@return:
        plp
        rtl

; ------------------------------------------------------------------------------

; $80841D-$808424 (8 bytes)

; first tile of the picture: one board (player 1, 2), two boards
BoardFirstTile:
        .incbin "assets/data/bank_80/80841d.bin"

; ------------------------------------------------------------------------------

; [ InitBoardMap1 ]  $808425

InitBoardMap1:
        php
        phb
        phk
        plb
        shorta
        lda     #$81
        sta     hVMAIN
        longai
        ldx     #$008a
        lda     wTwoBoards
        asl     a
        ora     wPlayer
        tay
        lda     .loword(BoardFirstTile),y
        jsr     WriteBoardMap
        plb
        plp
        rts

; ------------------------------------------------------------------------------

; [ InitBoardMap2 ]  $808446

InitBoardMap2:
        php
        phb
        phk
        plb
        shorta
        lda     #$81
        sta     hVMAIN
        longai
        lda     #$0080
        ldx     #$0082
        jsr     WriteBoardMap
        ldx     #$0092
        jsr     WriteBoardMap
        plb
        plp
        rts

; ------------------------------------------------------------------------------

; [ WriteBoardMap ]  $808465
; one picture: first tile A, column X

WriteBoardMap:
        phx
        sta     $b0
        txa
        ora     #$5c00
        tax
        lda     $b0
        ldy     #$000c
@countLoop:
        stx     hVMADDL
        sta     hVMDATAL
        inc     a
        sta     hVMDATAL
        inc     a
        sta     hVMDATAL
        inc     a
        sta     hVMDATAL
        inc     a
        sta     hVMDATAL
        inc     a
        sta     hVMDATAL
        inc     a
        sta     hVMDATAL
        inc     a
        sta     hVMDATAL
        inc     a
        sta     hVMDATAL
        inc     a
        sta     hVMDATAL
        inc     a
        sta     hVMDATAL
        inc     a
        sta     hVMDATAL
        inc     a
        sta     hVMDATAL
        inc     a
        sta     hVMDATAL
        inc     a
        sta     hVMDATAL
        inc     a
        sta     hVMDATAL
        inc     a
        sta     hVMDATAL
        inc     a
        sta     hVMDATAL
        inc     a
        sta     hVMDATAL
        inc     a
        sta     hVMDATAL
        inc     a
        sta     hVMDATAL
        inc     a
        sta     hVMDATAL
        inc     a
        sta     hVMDATAL
        inc     a
        sta     hVMDATAL
        inc     a
        inx
        dey
        bne     @countLoop
        pla
        asl     a
        tax
        lda     $b0
        ldy     #$000c
@countLoop2:
        sta     $7fb000,x
        inc     a
        sta     $7fb040,x
        inc     a
        sta     $7fb080,x
        inc     a
        sta     $7fb0c0,x
        inc     a
        sta     $7fb100,x
        inc     a
        sta     $7fb140,x
        inc     a
        sta     $7fb180,x
        inc     a
        sta     $7fb1c0,x
        inc     a
        sta     $7fb200,x
        inc     a
        sta     $7fb240,x
        inc     a
        sta     $7fb280,x
        inc     a
        sta     $7fb2c0,x
        inc     a
        sta     $7fb300,x
        inc     a
        sta     $7fb340,x
        inc     a
        sta     $7fb380,x
        inc     a
        sta     $7fb3c0,x
        inc     a
        sta     $7fb400,x
        inc     a
        sta     $7fb440,x
        inc     a
        sta     $7fb480,x
        inc     a
        sta     $7fb4c0,x
        inc     a
        sta     $7fb500,x
        inc     a
        sta     $7fb540,x
        inc     a
        sta     $7fb580,x
        inc     a
        sta     $7fb5c0,x
        inc     a
        inx
        inx
        dey
        bne     @countLoop2
        rts

; ------------------------------------------------------------------------------

; [ ResetBoardScrollFar ]  $80855F

ResetBoardScrollFar:
        jsr     ResetBoardScroll
        rtl

; ------------------------------------------------------------------------------

; [ ResetBoardScroll ]  $808563
; board pictures at the top, no shaking

ResetBoardScroll:
        php
        longai
        stz     wBoardScroll
        stz     wBoardScroll+2
        stz     wShakeOffset
        stz     wShakeOffset+2
        stz     wShakeCounter
        stz     wShakeCounter+2
        lda     #$a0ff
        ldx     #$003e
@countLoop:
        sta     wBoardOffsets,x
        sta     wBoardOffsetsOut,x
        dex
        dex
        bpl     @countLoop
        plp
        rts

; ------------------------------------------------------------------------------

; [ ClearBoardPicturesFar ]  $80858C

ClearBoardPicturesFar:
        jsr     ClearBoardPictures
        rtl

; ------------------------------------------------------------------------------

; [ ClearBoardPictures ]  $808590
; clears VRAM and the pictures of the boards at $7f:0000

ClearBoardPictures:
        php
        phb
        phk
        plb
        shorta
        lda     #$80
        sta     hVMAIN
        longai
        ldx     #$0000
        stx     hVMADDL
        ldx     #$0800
@countLoop:
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        dex
        bne     @countLoop
        lda     #$0000
        sta     $7f0000
        ldx     #$0000
        ldy     #$0002
        lda     #$a7fd
        mvn     #$7f,#$7f
        stz     wCellsToSend
        plb
        plp
        rts

; ------------------------------------------------------------------------------

; [ SendCell ]  $808622
; sends the cell that RedrawCell has drawn to VRAM now. only with the screen off

SendCell:
        php
        shorta
        longi
        lda     #$80
        sta     hVMAIN
        jmp     SendCellPictures

; ------------------------------------------------------------------------------

; [ PlayfieldVBlank ]  $80862F
; in vblank: sends the floor of the box with the wheel, the arrow tiles of both players, the
; scroll offsets of the columns and the cells drawn in this frame

PlayfieldVBlank:
        php
        longai
        lda     wBgAnimStep
        sta     $7fd104
        sta     $7fd107
        sta     $7fd141
        sta     $7fd14a
        lda     #$b800
        sta     hA1TL0
        lda     #$5ee0
        sta     hVMADDL
        lda     #$0180
        sta     hDASL0
        shorta
        lda     #$7f
        sta     hA1B0
        lda     #$18
        sta     hBBAD0
        lda     #$01
        sta     hDMAP0
        sta     hMDMAEN
        longa
        lda     #$0160
        sta     hDASL0
        lda     wArrowTiles             ; 0 for a player who is not there: then $00:0000 is sent
        sta     hA1TL0
        lda     #$6000
        sta     hVMADDL
        shorta
        lda     wArrowTilesBank
        sta     hA1B0
        lda     #$18
        sta     hBBAD0
        lda     #$01
        sta     hDMAP0
        sta     hMDMAEN
        longa
        lda     #$0160
        sta     hDASL0
        lda     wArrowTiles+2
        sta     hA1TL0
        lda     #$60b0
        sta     hVMADDL
        shorta
        lda     wArrowTilesBank+2
        sta     hA1B0
        lda     #$18
        sta     hBBAD0
        lda     #$01
        sta     hDMAP0
        sta     hMDMAEN
        longa
        lda     #$0040
        sta     hDASL0
        lda     #.loword(wBoardOffsetsOut)
        sta     hA1TL0
        lda     #$0020
        sta     hVMADDL
        shorta
        lda     #$7f
        sta     hA1B0
        lda     #$18
        sta     hBBAD0
        lda     #$01
        sta     hDMAP0
        sta     hMDMAEN

SendCellPictures:
        lda     wCellsToSend
        bne     @ifVar081aNonZero
        plp
        rtl
@ifVar081aNonZero:
        lda     wCellsToSend
        and     #$01
        beq     @skipIfVar081aNoBits01
        ldx     #$0000
        jsr     CopyCellTiles
@skipIfVar081aNoBits01:
        lda     wCellsToSend
        and     #$02
        beq     @skipIfVar081aNoBits02
        ldx     #$0012
        jsr     CopyCellTiles
@skipIfVar081aNoBits02:
        stz     wCellsToSend
        plp
        rtl

; ------------------------------------------------------------------------------

; [ CopyCellTiles ]  $80870C
; sends the 3x3 tiles of a cell. it pushes its own address 8 times, so that the rts runs
; the rest of it again for each tile

CopyCellTiles:
        ldy     #.loword(@again-1)
        phy
        phy
        phy
        phy
        phy
        phy
        phy
        phy
@again:
        longa
        lda     #$0040
        sta     hDASL0
        lda     wCellTileCopy,x
        sta     hA1TL0
        lda     wCellTileVram,x
        sta     hVMADDL
        shorta
        lda     #$7f
        sta     hA1B0
        lda     #$18
        sta     hBBAD0
        lda     #$01
        sta     hDMAP0
        sta     hMDMAEN
        inx
        inx
        rts

; ------------------------------------------------------------------------------

; [ RedrawCell ]  $808744
; updates shadow tiles, sets dirty bits in $081A

RedrawCell:
        php
        longai
        lda     wTwoBoards
        eor     #$0002
        ora     wPlayer
        sta     $b6
        ldy     wPlayer
        lda     $b2
        sec
        sbc     wBoardScroll,y
        sta     $b2
        ldy     #$0001
        lda     $b6
        beq     @skipIfTmpB6Zero
        lda     $b0
        clc
        adc     #$0060
        sta     $b0
        iny
@skipIfTmpB6Zero:
        tya
        tsb     wCellsToSend
        jsr     SetCellTiles
        jsr     BlitBall
        plp
        rtl

; ------------------------------------------------------------------------------

; [ SetCellTiles ]  $808779
; works out the addresses of the 3x3 tiles that a cell touches, for BlitBall and
; CopyCellTiles. each part runs on into the next: 3 columns of 3 tiles

SetCellTiles:
        ldx     $b6
        beq     @skipIfTmpB6Zero
        ldx     #$0012
@skipIfTmpB6Zero:
        lda     #$0000
        sta     $bc
        lda     $b0
        sta     $b8
        jsr     SetCellTileColumn
        lda     #$0008
        clc
        adc     $b8
        sta     $b8
        jsr     SetCellTileColumn
        lda     #$0008
        clc
        adc     $b8
        sta     $b8

; ------------------------------------------------------------------------------

; [ SetCellTileColumn ]  $80879F

SetCellTileColumn:
        lda     $b2
        sta     $ba
        jsr     SetCellTile
        lda     #$0008
        clc
        adc     $ba
        sta     $ba
        jsr     SetCellTile
        lda     #$0008
        clc
        adc     $ba
        sta     $ba

; ------------------------------------------------------------------------------

; [ SetCellTile ]  $8087B9
; one tile: where it is in the picture, in VRAM and in the copy buffer

SetCellTile:
        phx
        lda     $b8
        cmp     #$00c0
        bcc     @join
        sbc     #$0060
        cmp     #$00c0
        bcc     @join
        sbc     #$0060
@join:
        and     #$00f8
        lsr     a
        xba
        pha
        lsr     a
        adc     $01,s
        sta     $01,s
        lda     $ba
        bpl     @ifTmpBAPositive
        clc
        adc     #$00c0
        bra     @skipIfABelow192
@ifTmpBAPositive:
        cmp     #$00c0
        bcc     @skipIfABelow192
        sbc     #$00c0
@skipIfABelow192:
        and     #$00f8
        asl     a
        asl     a
        asl     a
        adc     $01,s
        sta     $01,s
        adc     #$0000
        sta     $c0
        pla
        lsr     a
        adc     #$1000
        sta     $c4
        lda     $b6
        beq     @skipIfTmpB6Zero
        lda     #$0240
@skipIfTmpB6Zero:
        clc
        adc     #$c800
        adc     $bc
        sta     $c8
        plx
        lda     $c0
        sta     wCellTilePicture,x
        lda     $c4
        sta     wCellTileVram,x
        lda     $c8
        sta     wCellTileCopy,x
        inx
        inx
        lda     $bc
        clc
        adc     #$0040
        sta     $bc
        rts

; ------------------------------------------------------------------------------

; [ BlitBall ]  $80882C

; Draws one bubble into the 256-color playfield buffer in bank $7f. Picks a
; sub-tile phase (0-3) from (b2 & 6) and dispatches to BallPhaseTbl; the phase
; shifts the mask ($c8) and source ($cc) pointers into the ball graphic
; (BallMask) by 0/-4/-8/-12 bytes. $b4 sign selects the graphic set, $b6 the
; tile-list offset ($7fd000,x). Each phase blits via its own unrolled loop
; (BallPhase0Blit..3Blit), writing AND-mask then OR-source into two buffers.
BlitBall:
        php
        phb
        shorta
        lda     #$7f
        pha
        plb
        longai
        lda     $b4
        bmi     @ifTmpB4Negative
        pha
        lda     #^BallTiles
        sta     f:$000820
        lda     #.loword(BallTiles)
        sta     f:$00081e
        pla
        bra     @join
@ifTmpB4Negative:
        pha
        lda     #$007e
        sta     f:$000820
        lda     #$8000
        sta     f:$00081e
        pla
@join:
        and     #$00ff
        xba
        asl     a
        pha
        asl     a
        adc     $01,s
        sta     $01,s
        lda     $b0
        and     #$0006
        lsr     a
        xba
        pha
        lsr     a
        adc     $01,s
        tay
        adc     $03,s
        adc     f:$00081e
        sta     $cc
        tya
        adc     #.loword(BallMask)
        sta     $c8
        pla
        pla
        lda     #^BallMask
        sta     $ca
        lda     f:$000820
        sta     $ce
        ldy     $b6
        beq     @skipIfTmpB6Zero
        ldy     #$0012
@skipIfTmpB6Zero:
        lda     $b2
        and     #$0006
        tax
        jsr     (.loword(BallPhaseTbl),x)
        plb
        plp
        rts
