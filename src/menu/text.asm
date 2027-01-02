; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: text.asm                                                             |
; |                                                                            |
; | description: text and digit drawing, menu backgrounds                      |
; +----------------------------------------------------------------------------+

.segment "menu_code"

; ------------------------------------------------------------------------------

; [ DrawMessage ]  $8F969E
; draws menu text $b2 of group $b0, in variant $b6, on BG3 with tile attributes $b4.
; see MessageGroupTbl

DrawMessage:
.a16
.i16
        lda     $b0
        asl     a
        tax
        lda     f:MessageGroupTbl,x
        sta     $c0
        lda     #$008f
        sta     $c2
        lda     $b2
        asl     a
        tay
        lda     [$c0],y
        sta     $c0
        ldy     #$0000
        lda     [$c0],y
        sta     $c4
        lda     $b6
        asl     a
        tay
        iny
        iny
        lda     [$c0],y
        sta     $c0
        ldy     #$0000
        lda     [$c0],y
        sta     $b0
        iny
        iny
        lda     [$c0],y
        sta     $b2
        iny
        iny
        lda     [$c0],y
        clc
        adc     #.loword(TextMaps)
        sta     $c0
        lda     #^TextMaps
        sta     $c2
        jsl     CopyTileRectBg3
        rts

; ------------------------------------------------------------------------------

; [ DrawGlyph ]  $8F96E7
; draws the password character $b0 at byte offset $c0 of BG3

DrawGlyph:
        lda     $c0
        sta     $c4
        lda     $b0
        asl     a
        tax
        lda     f:GlyphTbl,x
        clc
        adc     #.loword(TextMaps)
        sta     $c0
        lda     #^TextMaps
        sta     $c2
        lda     #$0002
        sta     $b0
        sta     $b2
        jsl     CopyTileRectBg3
        rts

; ------------------------------------------------------------------------------

; [ DrawNumber ]  $8F970A
; draws the last $b2 + 1 digits of the 4-digit BCD number $b0 at byte offset $c0 of BG3.
; leading zeros are left out, except in the last digit, or all drawn if $b6 is nonzero

DrawNumber:
        lda     $b0
        sta     $be
        lda     $b4
        sta     $ba
        lda     $b6
        sta     $b8
        lda     $c0
        sta     $dc
        lda     $b2
        sta     $bc
@loop:
        inc     a
        cmp     #$0004
        bcs     @countLoop
        asl     $be
        asl     $be
        asl     $be
        asl     $be
        bra     @loop
@countLoop:
        lda     $dc
        sta     $c4
        lda     $bc
        beq     @join
        lda     $b8
        bne     @join
        lda     $be
        and     #$f000
        beq     @skipIfTmpBENoBitsF000
        inc     $b8
@join:
        lda     $be
        and     #$f000
        lsr     a
        lsr     a
        lsr     a
        xba
        tax
        lda     f:DigitGlyphTbl,x
        clc
        adc     #.loword(TextMaps)
        sta     $c0
        lda     #^TextMaps
        sta     $c2
        lda     #$0002
        sta     $b0
        sta     $b2
        lda     $ba
        sta     $b4
        jsl     CopyTileRectBg3
@skipIfTmpBENoBitsF000:
        asl     $be
        asl     $be
        asl     $be
        asl     $be
        inc     $dc
        inc     $dc
        inc     $dc
        inc     $dc
        dec     $bc
        bpl     @countLoop
        rts

; ------------------------------------------------------------------------------

; [ DrawMenuBox ]  $8F9780
; draws the speech bubble around a menu line on BG2: shape $b0, byte offset $c0

DrawMenuBox:
        lda     $c0
        sta     $c4
        lda     $b0
        asl     a
        tax
        lda     f:MenuBoxTbl,x
        sta     $c0
        lda     #$008f
        sta     $c2
        ldy     #$0000
        lda     [$c0],y
        sta     $b0
        iny
        iny
        lda     [$c0],y
        sta     $b2
        iny
        iny
        lda     [$c0],y
        sta     $c0
        lda     #$008e
        sta     $c2
        stz     $b6
        jsl     CopyTileRectBg2
        rts

; ------------------------------------------------------------------------------

; [ DrawMenuBackground ]  $8F97B2
; fills BG1 with the blue pattern, 8x8 blocks of 4x4 tiles. turns the screen off

DrawMenuBackground:
        lda     #$5000
        sta     $05ea
        lda     #$0008
        sta     $05e6
        lda     #$0008
        sta     $05e8
@countLoop:
        lda     #$0004
        sta     $b0
        lda     #$0004
        sta     $b2
        lda     #$0810
        sta     $b4
        lda     #$0000
        sta     $b6
        lda     #.loword(MenuPatternMap)
        sta     $c0
        shorta
        lda     #^MenuPatternMap
        sta     $c2
        longa
        lda     $05ea
        sta     $c4
        jsl     CopyTileRectVram
        lda     $05ea
        clc
        adc     #$0004
        sta     $05ea
        dec     $05e6
        bne     @countLoop
        lda     $05ea
        clc
        adc     #$0060
        sta     $05ea
        lda     #$0008
        sta     $05e6
        dec     $05e8
        bne     @countLoop
        rts

; ------------------------------------------------------------------------------

; $8F9813-$8F9892 (128 bytes)

; per expression, offset in PortraitMaps. the lists of PortraitMapTbl start in here
PortraitExpressions:
        .incbin "assets/data/bank_8f/8f9813.bin", $0000, $0040
PortraitPos:
        .incbin "assets/data/bank_8f/8f9813.bin", $0040, $0010
PortraitMapTbl:
        .include "assets/ptr/PortraitMapTbl.inc"
PortraitPalTbl:
        .incbin "assets/data/bank_8f/8f9813.bin", $0068

; ------------------------------------------------------------------------------

; [ DrawPortrait ]  $8F9893
; draws the 8x8 tile picture of character $b0 with expression $b2, in place $b4.
; odd places use the picture as stored, even places mirror it

DrawPortrait:
.a16
        lda     #^PortraitMaps
        sta     $c2
        lda     #$008f
        sta     $ca
        lda     $b0
        asl     a
        tax
        lda     f:PortraitPalTbl,x
        clc
        adc     #.loword(PortraitPals)
        sta     $c0
        lda     f:PortraitMapTbl,x
        sta     $c8
        lda     $b2
        asl     a
        tay
        lda     [$c8],y
        clc
        adc     #.loword(PortraitMaps)
        sta     $c8
        lda     $b4
        asl     a
        tax
        asl     a
        asl     a
        asl     a
        asl     a
        and     #$0020
        clc
        adc     #$00c0
        sta     $b2
        lda     f:PortraitPos,x
        sta     $c4
        lda     #$0010
        sta     $b0
        jsl     LoadPalette
        lda     $c8
        sta     $c0
        lda     #^PortraitMaps
        sta     $c2
        lda     #$0008
        sta     $b0
        sta     $b2
        lda     $b4
        and     #$0001
        dec     a
        sta     $b6
        inc     a
        xba
        asl     a
        asl     a
        clc
        adc     #$3810
        sta     $b4
        jsl     CopyTileRectBg2
        rts

; ------------------------------------------------------------------------------

; [ LoadMenuScreen ]  $8F9904
; sets up the screen and loads the graphics that the menus share

LoadMenuScreen:
        jsl     SetupScreen
        shorta
        lda     #$11
        sta     hBG12NBA
        lda     #$00
        sta     hBG34NBA
        longa
        lda     #$aaaa
        sta     $b0
        jsl     ClearScreen
        lda     #$001f
        sta     hTM
        lda     #$0001
        stz     wSendSign
        sta     wSendBg2Map
        sta     wSendBg3Map
        lda     #.loword(Gfx_89CA5D)
        sta     $c0
        stz     $c4
        lda     #$0002
        sta     $b0
        shorta
        lda     #^Gfx_89CA5D
        sta     $c2
        lda     #$7f
        sta     $c6
        longa
        jsl     DecompressGfx
        lda     #$0040
        sta     $b0
        lda     #$0000
        sta     $c0
        lda     #$1110
        sta     $c4
        shorta
        lda     #$7f
        sta     $c2
        longa
        jsl     CopyToVram
        lda     #$0004
        sta     $b0
        lda     #$0040
        sta     $b2
        lda     #.loword(MenuPatternPal)
        sta     $c0
        shorta
        lda     #^MenuPatternPal
        sta     $c2
        longa
        jsl     LoadPalette
        lda     #.loword(Gfx_8E8000)
        sta     $c0
        stz     $c4
        lda     #$0006
        sta     $b0
        shorta
        lda     #^Gfx_8E8000
        sta     $c2
        lda     #$7f
        sta     $c6
        longa
        jsl     DecompressGfx
        lda     #$00c0
        sta     $b0
        lda     #$0000
        sta     $c0
        lda     #$1130
        sta     $c4
        shorta
        lda     #$7f
        sta     $c2
        longa
        jsl     CopyToVram
        lda     #.loword(Gfx_8D8000)
        sta     $c0
        stz     $c4
        lda     #$02c6
        sta     $b0
        shorta
        lda     #^Gfx_8D8000
        sta     $c2
        lda     #$7f
        sta     $c6
        longa
        jsl     DecompressGfx
        lda     #$58c0
        sta     $b0
        lda     #$0000
        sta     $c0
        lda     #$1190
        sta     $c4
        shorta
        lda     #$7f
        sta     $c2
        longa
        jsl     CopyToVram
        lda     #.loword(Gfx_8DF323)
        sta     $c0
        stz     $c4
        lda     #$0020
        sta     $b0
        shorta
        lda     #^Gfx_8DF323
        sta     $c2
        lda     #$7f
        sta     $c6
        longa
        jsl     DecompressGfx
        lda     #$0400
        sta     $b0
        lda     #$0000
        sta     $c0
        lda     #$6000
        sta     $c4
        shorta
        lda     #$7f
        sta     $c2
        longa
        jsl     CopyToVram
        lda     #$0010
        sta     $b0
        lda     #$0140
        sta     $b2
        lda     #.loword(VersusLetteringPal)
        sta     $c0
        shorta
        lda     #^VersusLetteringPal
        sta     $c2
        longa
        jsl     LoadPalette
        lda     #.loword(Gfx_89D886)
        sta     $c0
        stz     $c4
        lda     #$020e
        sta     $b0
        shorta
        lda     #^Gfx_89D886
        sta     $c2
        lda     #$7f
        sta     $c6
        longa
        jsl     DecompressGfx
        lda     #$20e0
        sta     $b0
        lda     #$0000
        sta     $c0
        lda     #$0008
        sta     $c4
        shorta
        lda     #$7f
        sta     $c2
        longa
        jsl     CopyToVram
        lda     #$000c
        sta     $b0
        lda     #$0000
        sta     $b2
        lda     #.loword(MenuTextPal)
        sta     $c0
        shorta
        lda     #^MenuTextPal
        sta     $c2
        longa
        jsl     LoadPalette
        lda     #$0202
        sta     wOamHiBuf
        rts
