; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: gfx_util.asm                                                         |
; |                                                                            |
; | description: DMA, palette, tilemap, fade, sprite and math helpers          |
; +----------------------------------------------------------------------------+

.segment "menu_code"

; ------------------------------------------------------------------------------

; [ ClearBg2Map ]  $8F810E
; clears the BG2 tilemap buffer ($7f:b000, sent to VRAM $5800)

ClearBg2Map:
.a16
.i16
        ldy     #$0400
        lda     #$0000
        tax
@countLoop:
        sta     $7fb000,x
        inx
        inx
        dey
        bne     @countLoop
        rtl

; ------------------------------------------------------------------------------

; [ ClearBg3Map ]  $8F811F
; clears the BG3 tilemap buffer ($7e:2000, sent to VRAM $5c00)

ClearBg3Map:
        ldy     #$0400
        lda     #$0000
        tax
@countLoop:
        sta     $7e2000,x
        inx
        inx
        dey
        bne     @countLoop
        rtl

; ------------------------------------------------------------------------------

; [ LoadAsciiFont ]  $8F8130
; loads the font of DrawAsciiString to VRAM $4d00 and its 4 colors to BG3 palette 7.
; needs the screen off

LoadAsciiFont:
        lda     #.loword(Gfx_8DED7D)
        sta     $c0
        stz     $c4
        lda     #$0060
        sta     $b0
        shorta
        lda     #^Gfx_8DED7D
        sta     $c2
        lda     #$7f
        sta     $c6
        longa
        jsl     DecompressGfx
        lda     #$0600
        sta     hDASL0
        lda     #$4d00
        sta     hVMADDL
        stz     hA1TL0
        shorta
        lda     #$7f
        sta     hA1B0
        lda     #$01
        sta     hDMAP0
        lda     #$18
        sta     hBBAD0
        lda     #$01
        sta     hMDMAEN
        longa
        lda     #$0004
        sta     $b0
        ldx     #$0000
@countLoop:
        lda     f:AsciiFontPal,x
        sta     wPalBuf+$38,x
        inx
        inx
        dec     $b0
        bne     @countLoop
        lda     #$3c00
        sta     wAsciiAttr
        rtl

; ------------------------------------------------------------------------------

; [ CopyToVram ]  $8F818F
; copies $b0 bytes from [$c0] to VRAM address $c4. needs the screen off

CopyToVram:
        lda     $b0
        sta     hDASL0
        lda     $c4
        sta     hVMADDL
        lda     $c0
        sta     hA1TL0
        shorta
        lda     $c2
        sta     hA1B0
        lda     #$01
        sta     hDMAP0
        lda     #$18
        sta     hBBAD0
        lda     #$01
        sta     hMDMAEN
        longa
        rtl

; ------------------------------------------------------------------------------

; [ CopyToVramHigh ]  $8F81B7
; copies $b0 bytes from [$c0] to the high bytes at VRAM address $c4 (mode 7 tiles).
; needs the screen off

CopyToVramHigh:
        lda     $b0
        sta     hDASL0
        lda     $c4
        sta     hVMADDL
        lda     $c0
        sta     hA1TL0
        shorta
        lda     #$80
        sta     hVMAIN
        lda     $c2
        sta     hA1B0
        lda     #$00
        sta     hDMAP0
        lda     #$19
        sta     hBBAD0
        lda     #$01
        sta     hMDMAEN
        longa
        rtl

; ------------------------------------------------------------------------------

; [ LoadPalette ]  $8F81E4
; copies $b0 colors from [$c0] to wPalBuf + $b2 ($b2 in bytes)

LoadPalette:
        ldx     $b2
        ldy     #$0000
@countLoop:
        lda     [$c0],y
        sta     wPalBuf,x
        inx
        inx
        iny
        iny
        dec     $b0
        bne     @countLoop
        rtl

; ------------------------------------------------------------------------------

; [ FillPalette ]  $8F81F7
; sets $b0 colors from wPalBuf + $b2 on to color $b4

FillPalette:
        lda     $b4
        ldx     $b0
        ldy     $b2
@countLoop:
        sta     wPalBuf,y
        iny
        iny
        dex
        bne     @countLoop
        rtl

; ------------------------------------------------------------------------------

; [ CopyTileRectVram ]  $8F8206
; draws a tilemap of $b0 x $b2 tiles from [$c0] at VRAM address $c4, and turns the screen off.
; $b4 is added to each word. $b6 nonzero mirrors the picture left to right

CopyTileRectVram:
        shorta
        lda     #$80
        sta     hINIDISP
        sta     hVMAIN
        longa
        lda     $c4
        sta     hVMADDL
        lda     $b6
        beq     @ifTmpB6Zero
        ldx     $b0
        lda     $b0
        dec     a
        asl     a
        tay
@countLoop:
        lda     [$c0],y
        clc
        adc     $b4
        eor     #$4000
        sta     hVMDATAL
        dey
        dey
        dex
        bne     @countLoop
        lda     $c4
        clc
        adc     #$0020
        sta     hVMADDL
        sta     $c4
        lda     $b0
        asl     a
        clc
        adc     $c0
        sta     $c0
        lda     $b0
        dec     a
        asl     a
        tay
        ldx     $b0
        dec     $b2
        bne     @countLoop
        rtl
@ifTmpB6Zero:
        ldx     $b0
        ldy     #$0000
@countLoop2:
        lda     [$c0],y
        clc
        adc     $b4
        sta     hVMDATAL
        iny
        iny
        dex
        bne     @countLoop2
        lda     $c4
        clc
        adc     #$0020
        sta     hVMADDL
        sta     $c4
        ldx     $b0
        dec     $b2
        bne     @countLoop2
        rtl

; ------------------------------------------------------------------------------

; [ CopyMode7Map ]  $8F8275
; draws a mode 7 tilemap of $b0 x $b2 tiles (bytes) from [$c0] at VRAM address $c4.
; needs the screen off

CopyMode7Map:
        lda     $c4
        sta     hVMADDL
        ldx     $b0
        ldy     #$0000
        shorta
        lda     #$00
        sta     hVMAIN
@countLoop:
        lda     [$c0],y
        sta     hVMDATAL
        iny
        dex
        bne     @countLoop
        longa
        lda     $c4
        clc
        adc     #$0080
        sta     hVMADDL
        sta     $c4
        shorta
        ldx     $b0
        dec     $b2
        bne     @countLoop
        longa
        rtl

; ------------------------------------------------------------------------------

; [ CopyTileRectBg2 ]  $8F82A7
; draws a tilemap of $b0 x $b2 tiles from [$c0] in the BG2 buffer, at byte offset $c4.
; $b4 is added to each word. $b6 nonzero mirrors the picture left to right

CopyTileRectBg2:
        lda     $b6
        bne     @ifTmpB6NonZero
        ldx     $c4
        ldy     #$0000
        lda     $b0
        sta     $b6
@countLoop:
        lda     [$c0],y
        clc
        adc     $b4
        sta     $7fb000,x
        inx
        inx
        iny
        iny
        dec     $b6
        bne     @countLoop
        lda     $b0
        sta     $b6
        lda     $c4
        clc
        adc     #$0040
        sta     $c4
        tax
        dec     $b2
        bne     @countLoop
        rtl
@ifTmpB6NonZero:
        ldy     #$0000
        lda     $b0
        sta     $b6
        asl     a
        clc
        adc     $c4
        sta     $c4
        tax
@countLoop2:
        dex
        dex
        lda     [$c0],y
        clc
        adc     $b4
        eor     #$4000
        sta     $7fb000,x
        iny
        iny
        dec     $b6
        bne     @countLoop2
        lda     $b0
        sta     $b6
        lda     $c4
        clc
        adc     #$0040
        sta     $c4
        tax
        dec     $b2
        bne     @countLoop2
        rtl

; ------------------------------------------------------------------------------

; [ CopyTileRectBg3 ]  $8F830B
; the same in the BG3 buffer, without mirroring

CopyTileRectBg3:
        ldx     $c4
        ldy     #$0000
        lda     $b0
        sta     $b6
@countLoop:
        lda     [$c0],y
        clc
        adc     $b4
        sta     $7e2000,x
        inx
        inx
        iny
        iny
        dec     $b6
        bne     @countLoop
        lda     $b0
        sta     $b6
        lda     $c4
        clc
        adc     #$0040
        sta     $c4
        tax
        dec     $b2
        bne     @countLoop
        rtl

; ------------------------------------------------------------------------------

; [ DrawAsciiString ]  $8F8337
; draws the zero-terminated ASCII text at [$c0] in the BG3 buffer, at byte offset $c4.
; tile = $180 + character, with the palette and priority in wAsciiAttr

DrawAsciiString:
        ldx     $c4
        ldy     #$0000
@loop:
        shorta
        lda     [$c0],y
        beq     @ifValueZero
        longa
        and     #$00ff
        clc
        adc     #$0180
        ora     wAsciiAttr
        sta     $7e2000,x
        inx
        inx
        iny
        bra     @loop
@ifValueZero:
        longa
        rtl

; ------------------------------------------------------------------------------

; [ FadePaletteDown ]  $8F835A
; one step of a fade: lowers red, green and blue of $b2 colors from wPalBuf + $b0 on by 1,
; but not below the palette at [$c0]. a part that is already 0 wraps around

FadePaletteDown:
        ldx     $b0
        ldy     #$0000
@countLoop:
        lda     [$c0],y
        and     #$7c00
        sta     $bc
        lda     wPalBuf,x
        and     #$7c00
        sec
        sbc     #$0400
        cmp     $bc
        bcs     @skipIfPalBufAtLeastTmpBC
        lda     $bc
@skipIfPalBufAtLeastTmpBC:
        sta     $be
        lda     [$c0],y
        and     #$03e0
        sta     $bc
        lda     wPalBuf,x
        and     #$03e0
        sec
        sbc     #$0020
        cmp     $bc
        bcs     @skipIfPalBufAtLeastTmpBC2
        lda     $bc
@skipIfPalBufAtLeastTmpBC2:
        ora     $be
        sta     $be
        lda     [$c0],y
        and     #$001f
        sta     $bc
        lda     wPalBuf,x
        and     #$001f
        dec     a
        cmp     $bc
        bcs     @skipIfCountAtLeastTmpBC
        lda     $bc
@skipIfCountAtLeastTmpBC:
        ora     $be
        sta     wPalBuf,x
        inx
        inx
        iny
        iny
        dec     $b2
        bne     @countLoop
        rtl

; ------------------------------------------------------------------------------

; [ FadePaletteUp ]  $8F83B5
; one step of a fade: raises red, green and blue of $b2 colors from wPalBuf + $b0 on by 1,
; but not above the palette at [$c0]

FadePaletteUp:
        ldx     $b0
        ldy     #$0000
@countLoop:
        lda     [$c0],y
        and     #$7c00
        sta     $bc
        lda     wPalBuf,x
        and     #$7c00
        clc
        adc     #$0400
        cmp     $bc
        bmi     @skipIfPalBufUnderTmpBC
        lda     $bc
@skipIfPalBufUnderTmpBC:
        sta     $be
        lda     [$c0],y
        and     #$03e0
        sta     $bc
        lda     wPalBuf,x
        and     #$03e0
        clc
        adc     #$0020
        cmp     $bc
        bmi     @skipIfPalBufUnderTmpBC2
        lda     $bc
@skipIfPalBufUnderTmpBC2:
        ora     $be
        sta     $be
        lda     [$c0],y
        and     #$001f
        sta     $bc
        lda     wPalBuf,x
        and     #$001f
        inc     a
        cmp     $bc
        bmi     @skipIfCountUnderTmpBC
        lda     $bc
@skipIfCountUnderTmpBC:
        ora     $be
        sta     wPalBuf,x
        inx
        inx
        iny
        iny
        dec     $b2
        bne     @countLoop
        rtl

; ------------------------------------------------------------------------------

; [ FadePaletteToBlack ]  $8F8410
; one step of a fade: lowers red, green and blue of $b2 colors from wPalBuf + $b0 on by 1

FadePaletteToBlack:
        ldy     $b0
@countLoop:
        lda     wPalBuf,y
        and     #$7c00
        sec
        sbc     #$0400
        bpl     @skipIfPalBufPositive
        lda     #$0000
@skipIfPalBufPositive:
        sta     $be
        lda     wPalBuf,y
        and     #$03e0
        sec
        sbc     #$0020
        bpl     @skipIfPalBufPositive2
        lda     #$0000
@skipIfPalBufPositive2:
        ora     $be
        sta     $be
        lda     wPalBuf,y
        and     #$001f
        dec     a
        bpl     @skipIfCountPositive
        lda     #$0000
@skipIfCountPositive:
        ora     $be
        sta     wPalBuf,y
        iny
        iny
        dec     $b2
        bne     @countLoop
        rtl

; ------------------------------------------------------------------------------

; [ FadePaletteToColor ]  $8F844E
; one step of a fade: moves $b2 colors from wPalBuf + $b0 on toward color $b4.
; bug: red can rise but never falls (the dec is followed by the inc)

FadePaletteToColor:
        ldx     $b0
        ldy     #$0000
@countLoop:
        lda     $b4
        and     #$7c00
        sta     $bc
        lda     wPalBuf,x
        and     #$7c00
        cmp     $bc
        beq     @skipIfPalBufIsTmpBC
        bcc     @ifPalBufBelowTmpBC
        sec
        sbc     #$0400
        jmp     @skipIfPalBufIsTmpBC
@ifPalBufBelowTmpBC:
        clc
        adc     #$0400
@skipIfPalBufIsTmpBC:
        sta     $be
        lda     $b4
        and     #$03e0
        sta     $bc
        lda     wPalBuf,x
        and     #$03e0
        cmp     $bc
        beq     @skipIfPalBufIsTmpBC2
        bcc     @ifPalBufBelowTmpBC2
        sec
        sbc     #$0020
        jmp     @skipIfPalBufIsTmpBC2
@ifPalBufBelowTmpBC2:
        clc
        adc     #$0020
@skipIfPalBufIsTmpBC2:
        ora     $be
        sta     $be
        lda     $b4
        and     #$001f
        sta     $bc
        lda     wPalBuf,x
        and     #$001f
        cmp     $bc
        beq     @skipIfPalBufIsTmpBC3
        bcc     @skipIfPalBufBelowTmpBC
        dec     a
@skipIfPalBufBelowTmpBC:
        inc     a
@skipIfPalBufIsTmpBC3:
        ora     $be
        sta     wPalBuf,x
        inx
        inx
        iny
        iny
        dec     $b2
        bne     @countLoop
        rtl

; ------------------------------------------------------------------------------

; [ DrawSpriteList ]  $8F84B8
; draws the sprites listed at [$c0] at x = $b0, y = $b2, from OAM slot $b6 on.
; each entry is x, y (bytes) and a tile word, to which $b4 is added. $ffff ends the list,
; and a tile word of $ffff hides that sprite.
; bugs, harmless with the lists of the game: bit 8 of x goes to the high table entry of
; slot $b6 for every sprite, and is only right if $b6 is a multiple of 4. a hidden sprite
; in slot n clears bit 6 of wOamHiBuf + 8n, which is past the table from slot 4 on
; (slot 4 would hit wRngSeed)

DrawSpriteList:
        lda     $c0
        inc     a
        inc     a
        sta     $c4
        lda     $c2
        sta     $c6
        lda     $b6
        asl     a
        asl     a
        tax
        ldy     #$0000
@loop:
        lda     [$c0],y
        inc     a
        bne     @ifCountNonZero
        jmp     @ifCountZero3
@ifCountNonZero:
        lda     [$c4],y
        inc     a
        bne     @ifCountNonZero2
        sta     wOamBuf+2,x
        lda     #$e000
        sta     wOamBuf,x
        phx
        phy
        txy
        txa
        and     #$0003
        tax
        tya
        and     #$00fc
        asl     a
        tay
        inx
        shorta
        lda     #$bf
@loop2:
        dex
        beq     @ifCountZero
        sec
        ror     a
        ror     a
        bra     @loop2
@ifCountZero:
        and     wOamHiBuf,y
        sta     wOamHiBuf,y
        ply
        plx
        longa
        inx
        inx
        inx
        inx
        iny
        iny
        iny
        iny
        bra     @loop
@ifCountNonZero2:
        dec     a
        clc
        adc     $b4
        sta     wOamBuf+2,x
        lda     [$c0],y
        and     #$00ff
        clc
        adc     $b0
        sta     $b8
        phx
        phy
        lda     $b6
        lsr     a
        lsr     a
        tay
        lda     $b6
        and     #$0003
        tax
        inx
        shorta
        lda     #$40
        xba
        lda     $b9
@loop3:
        dex
        beq     @ifCountZero2
        lsr     a
        lsr     a
        xba
        lsr     a
        lsr     a
        xba
        bra     @loop3
@ifCountZero2:
        xba
        eor     #$ff
        and     wOamHiBuf,y
        sta     wOamHiBuf,y
        xba
        ora     wOamHiBuf,y
        sta     wOamHiBuf,y
        ply
        plx
        lda     $b8
        sta     wOamBuf,x
        inx
        iny
        lda     [$c0],y
        clc
        adc     $b2
        sta     wOamBuf,x
        longa
        inx
        inx
        inx
        iny
        iny
        iny
        jmp     @loop
@ifCountZero3:
        longa
        rtl

; ------------------------------------------------------------------------------

; [ BinToBcd ]  $8F856F
; $b0 to 4 decimal digits in $b2. leaves $b0 / 10000 in $b0

BinToBcd:
        lda     $b0
        sta     hWRDIVL
        jsr     DivideBy10
        sta     $b2
        lda     hRDDIVL
        sta     hWRDIVL
        jsr     DivideBy10
        asl     a
        asl     a
        asl     a
        asl     a
        ora     $b2
        sta     $b2
        lda     hRDDIVL
        sta     hWRDIVL
        jsr     DivideBy10
        xba
        ora     $b2
        sta     $b2
        lda     hRDDIVL
        sta     hWRDIVL
        jsr     DivideBy10
        xba
        asl     a
        asl     a
        asl     a
        asl     a
        ora     $b2
        sta     $b2
        lda     hRDDIVL
        sta     $b0
        rtl

; ------------------------------------------------------------------------------

; [ DivideBy10 ]  $8F85B0
; divides the number in hWRDIVL by 10: remainder in A, quotient in hRDDIVL

DivideBy10:
        shorta
        lda     #$0a
        sta     hWRDIVB
        longa
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        lda     hRDMPYL
        rts

; ------------------------------------------------------------------------------

; [ BcdToBin ]  $8F85C4
; 4 decimal digits in $b0 to a number in $b2

BcdToBin:
        lda     $b0
        and     #$f000
        xba
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     $b4
        lda     #$03e8
        jsr     Multiply
        sta     $b6
        lda     $b0
        and     #$0f00
        xba
        sta     $b4
        lda     #$0064
        jsr     Multiply
        clc
        adc     $b6
        sta     $b6
        lda     $b0
        and     #$00f0
        lsr     a
        sta     $b2
        lsr     a
        lsr     a
        lsr     a
        sta     $b4
        clc
        adc     $b2
        clc
        adc     $b4
        clc
        adc     $b6
        sta     $b6
        lda     $b0
        and     #$000f
        clc
        adc     $b6
        sta     $b2
        rtl

; ------------------------------------------------------------------------------

; [ Multiply ]  $8F860E
; A * $b4 (8-bit), low 16 bits in A. uses the mode 7 multiplier

Multiply:
        shorta
        sta     hM7A
        xba
        sta     hM7A
        longa
        lda     $b4
        shorta
        sta     hM7B
        longa
        lda     hMPYL
        rts

; ------------------------------------------------------------------------------

; [ CalcPercent ]  $8F8626
; percentage of $b0 in $b0 + $b2 + $b4: whole part in $b0, two decimals in $b2.
; used by the ranking and versus screens

CalcPercent:
        lda     $b0
        clc
        adc     $b2
        adc     $b4
        sta     $be
        beq     @ifTmpB0Zero
        lda     #$0064
        sta     $b4
        lda     $b0
        jsr     Multiply
        sta     $b0
        lda     $be
        sta     $b2
        jsl     Divide
        lda     $b4
        sta     $bc
        lda     #$0064
        sta     $b4
        lda     $b0
        jsr     Multiply
        sta     $b0
        lda     $be
        sta     $b2
        jsl     Divide
        lda     $b4
        sta     $b2
        lda     $bc
        sta     $b0
        rtl
@ifTmpB0Zero:
        stz     $b0
        stz     $b2
        rtl

; ------------------------------------------------------------------------------

; $8F866B-$8F8EBE (2132 bytes)
; animations and sprite lists of the menus and the ending.
; an animation is pairs of words (sprite list, frames), ended by 0. other tables hold
; only the addresses of sprite lists. the lists for DrawSpriteList start at BobCursorList

; not used: Bub beside the cursor, without moving
UnusedCursorAnim:
        .incbin "assets/data/bank_8f/8f866b.bin", $0000, $0006
BubCursorAnim:
        .incbin "assets/data/bank_8f/8f866b.bin", $0006, $0002
        .incbin "assets/data/bank_8f/8f866b.bin", $0008, $0028
BubWrongAnim:
        .incbin "assets/data/bank_8f/8f866b.bin", $0030, $0002
        .incbin "assets/data/bank_8f/8f866b.bin", $0032, $000e
BobCursorAnim:
        .incbin "assets/data/bank_8f/8f866b.bin", $0040, $0002
        .incbin "assets/data/bank_8f/8f866b.bin", $0042, $0028
EndingCrankLists:
        .incbin "assets/data/bank_8f/8f866b.bin", $006a, $0010
EndingLoaderLists:
        .incbin "assets/data/bank_8f/8f866b.bin", $007a, $000c
EndingTubeLists:
        .incbin "assets/data/bank_8f/8f866b.bin", $0086, $000c
EndingBallLists:
        .incbin "assets/data/bank_8f/8f866b.bin", $0092, $0010
FallingMonsterLists:
        .incbin "assets/data/bank_8f/8f866b.bin", $00a2, $0040
FallingBubBobLists:
        .incbin "assets/data/bank_8f/8f866b.bin", $00e2, $0008
LandingDustLists:
        .incbin "assets/data/bank_8f/8f866b.bin", $00ea, $0008
BubWaitAnim:
        .incbin "assets/data/bank_8f/8f866b.bin", $00f2, $0002
        .incbin "assets/data/bank_8f/8f866b.bin", $00f4, $006a
BobWaitAnim:
        .incbin "assets/data/bank_8f/8f866b.bin", $015e, $0002
        .incbin "assets/data/bank_8f/8f866b.bin", $0160, $0066
BubJumpLists:
        .incbin "assets/data/bank_8f/8f866b.bin", $01c6, $0008
BobJumpLists:
        .incbin "assets/data/bank_8f/8f866b.bin", $01ce, $0008
BubBobCheerLists:
        .incbin "assets/data/bank_8f/8f866b.bin", $01d6, $0008
SparkleLists:
        .incbin "assets/data/bank_8f/8f866b.bin", $01de, $0024
FlyingMonsterLists:
        .incbin "assets/data/bank_8f/8f866b.bin", $0202, $000c
ParadeWalkLists:
        .incbin "assets/data/bank_8f/8f866b.bin", $020e, $0008
ParadeWalkBackLists:
        .incbin "assets/data/bank_8f/8f866b.bin", $0216, $0008
ParadeBobLists:
        .incbin "assets/data/bank_8f/8f866b.bin", $021e, $0008
ParadeBobWaitAnim:
        .incbin "assets/data/bank_8f/8f866b.bin", $0226, $0002
        .incbin "assets/data/bank_8f/8f866b.bin", $0228, $001a
BookBubBobAnim:
        .incbin "assets/data/bank_8f/8f866b.bin", $0242, $0002
        .incbin "assets/data/bank_8f/8f866b.bin", $0244, $002a
BookDustAnim:
        .incbin "assets/data/bank_8f/8f866b.bin", $026e, $0002
        .incbin "assets/data/bank_8f/8f866b.bin", $0270, $0032
BookMonsterLists:
        .incbin "assets/data/bank_8f/8f866b.bin", $02a2, $0004
BookMonsterLeaveList:
        .incbin "assets/data/bank_8f/8f866b.bin", $02a6, $0002
BookMonsterHiddenList:
        .incbin "assets/data/bank_8f/8f866b.bin", $02a8, $0002
BobCursorList:
        .incbin "assets/data/bank_8f/8f866b.bin", $02aa, $0132
BubCursorList:
        .incbin "assets/data/bank_8f/8f866b.bin", $03dc
