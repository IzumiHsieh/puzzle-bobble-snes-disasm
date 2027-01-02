; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: title.asm                                                            |
; |                                                                            |
; | description: title screen                                                  |
; +----------------------------------------------------------------------------+

.segment "menu_code"

; positions and labels of the English lines, from assets/title/title.txt
        .include "build/title/defines.inc"

; ------------------------------------------------------------------------------

; [ TitleScreen ]  $8F9DF9
; the intro with Bub and Bob, then the title. $b0 nonzero on entry skips the intro. the title
; returns after 600 frames, or when start, A or B is pressed: then $b0 = $ffff, and $b2 is
; $ffff if it was joypad 2

TitleScreen:
.a16
        lda     $b0
        sta     $04d2
        inc     wSendBg3Map
        lda     #$0000
        sta     $b6
        stz     $b4
        stz     $b0
        jsl     QueueSound
        jsl     SetupScreen
        lda     #$aaaa
        sta     $b0
        jsl     ClearScreen
        jsl     LoadAsciiFont
        stz     wSendSign
        stz     wSendBg2Map
        stz     wSendBg3Map
        inc     wSendBg3Map
        lda     #$0114
        sta     hTM
        sta     $04da
        lda     #$0022
        sta     hBG34NBA
        shorta
        lda     #$02
        sta     hCGWSEL
        lda     #$05
        sta     wCGADSUB
        longa
        lda     #.loword(Gfx_898000)
        sta     $c0
        stz     $c4
        lda     #$0305
        sta     $b0
        shorta
        lda     #^Gfx_898000
        sta     $c2
        lda     #$7f
        sta     $c6
        longa
        jsl     DecompressGfx
        lda     #$3050
        sta     $b0
        lda     #$0000
        sta     $c0
        lda     #$2008
        sta     $c4
        shorta
        lda     #$7f
        sta     $c2
        longa
        jsl     CopyToVram
        lda     #.loword(Gfx_8E83B6)
        sta     $c0
        stz     $c4
        lda     #$00f5
        sta     $b0
        shorta
        lda     #^Gfx_8E83B6
        sta     $c2
        lda     #$7f
        sta     $c6
        longa
        jsl     DecompressGfx
        lda     #$1ea0
        sta     $b0
        lda     #$0000
        sta     $c0
        lda     #$0010
        sta     $c4
        shorta
        lda     #$7f
        sta     $c2
        longa
        jsl     CopyToVram
        lda     #.loword(TitleBackArt)
        sta     $c0
        stz     $c4
        lda     #TitleBackTiles
        sta     $b0
        shorta
        lda     #^TitleBackArt
        sta     $c2
        lda     #$7f
        sta     $c6
        longa
        jsl     DecompressGfx
        lda     #TitleBackSize
        sta     $b0
        lda     #$0000
        sta     $c0
        lda     #$0f60
        sta     $c4
        shorta
        lda     #$7f
        sta     $c2
        longa
        jsl     CopyToVram
        lda     #.loword(Gfx_89CAB1)
        sta     $c0
        stz     $c4
        lda     #$00a0
        sta     $b0
        shorta
        lda     #^Gfx_89CAB1
        sta     $c2
        lda     #$7f
        sta     $c6
        longa
        jsl     DecompressGfx
        lda     #$1400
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
        lda     #$0014
        sta     $b0
        lda     #$0000
        sta     $b2
        lda     #.loword(IntroBubPal)
        sta     $c0
        shorta
        lda     #^IntroBubPal
        sta     $c2
        longa
        jsl     LoadPalette
        lda     #$0020
        sta     $b0
        lda     #$0040
        sta     $b2
        lda     #$0000
        sta     $b4
        jsl     FillPalette
        lda     #$0020
        sta     $b0
        lda     #$0080
        sta     $b2
        lda     #.loword(TitleBackPals)
        sta     $c0
        shorta
        lda     #^TitleBackPals
        sta     $c2
        longa
        jsl     LoadPalette
        lda     #$0030
        sta     $b0
        lda     #$0100
        sta     $b2
        lda     #.loword(TitleSpritePals)
        sta     $c0
        shorta
        lda     #^TitleSpritePals
        sta     $c2
        longa
        jsl     LoadPalette
        lda     #$0014
        sta     $b0
        lda     #$0010
        sta     $b2
        lda     #$0800
        sta     $b4
        lda     #$0000
        sta     $b6
        lda     #.loword(TitleLogoMap)
        sta     $c0
        shorta
        lda     #^TitleLogoMap
        sta     $c2
        longa
        lda     #$5066
        sta     $c4
        jsl     CopyTileRectVram
        lda     $04d2
        beq     @ifVar04d2Zero
        jmp     @join4
@ifVar04d2Zero:
        lda     #$ba60
        sta     wOamBuf
        lda     #$3000
        sta     wOamBuf+2
        lda     #$ba71
        sta     wOamBuf+4
        lda     #$3002
        sta     wOamBuf+6
        lda     #$ba82
        sta     wOamBuf+8
        lda     #$3004
        sta     wOamBuf+$0a
        lda     #$ba93
        sta     wOamBuf+$0c
        lda     #$3006
        sta     wOamBuf+$0e
        stz     $04d2
        stz     $04d4
        stz     $04d6
        stz     $04d8
        stz     $04dc
        stz     $04f0
        jsl     WaitFrame
        lda     #$000f
        sta     wINIDISP
        lda     #$0023
        sta     $b6
        stz     $b4
        stz     $b0
        jsl     QueueSound
        bra     @ifJoy2PressNoBits9080
@loop:
        jsl     WaitFrame
        lda     wJoy1Press
        and     #$9080
        bne     @skipIfJoy1PressHasBits9080
        lda     wJoy2Press
        and     #$9080
        beq     @ifJoy2PressNoBits9080
@skipIfJoy1PressHasBits9080:
        jmp     @join4
@ifJoy2PressNoBits9080:
        inc     $04dc
        lda     $04dc
        cmp     #$0174
        bmi     @ifVar04dcUnderx174
        jmp     @join4
@ifVar04dcUnderx174:
        lda     $04d2
        beq     @ifVar04d2Zero2
        jmp     @join
@ifVar04d2Zero2:
        ldx     $04d4
        lda     f:IntroAnim,x
        eor     #$ffff
        beq     @ifTbl8F9C5EZero
        jmp     @ifTbl8F9C5ENonZero
@ifTbl8F9C5EZero:
        lda     $04f0
        and     #$0001
        bne     @skipIfVar04f0HasBits0001
        lda     #$5870
        sta     wOamBuf
        lda     #$300a
        sta     wOamBuf+2
        lda     #$5880
        sta     wOamBuf+4
        lda     #$300c
        sta     wOamBuf+6
        lda     #$e000
        sta     wOamBuf+8
        lda     #$e000
        sta     wOamBuf+$0c
        lda     $04f0
        ora     #$0001
        sta     $04f0
@skipIfVar04f0HasBits0001:
        lda     #$0014
        sta     $b0
        lda     #$0014
        sta     $b2
        lda     #$0000
        sta     $b4
        shorta
        lda     #$89
        sta     $c2
        longa
        lda     #.loword(IntroInMaps)
        sta     $c0
        lda     #$00cc
        sta     $c4
        lda     #$0008
        sta     $04d2
        lda     $04f0
        and     #$8000
        beq     @skipIfVar04f0NoBits8000
        lda     $c0
        clc
        adc     #$0320
        sta     $c0
@skipIfVar04f0NoBits8000:
        jsl     CopyTileRectBg3
        lda     $04f0
        eor     #$8000
        sta     $04f0
        jmp     @join
@ifTbl8F9C5ENonZero:
        lda     f:IntroAnim,x
        and     #$000f
        sta     $04d2
        lda     #$0014
        sta     $b0
        lda     #$0014
        sta     $b2
        lda     #$0000
        sta     $b4
        lda     f:IntroAnim,x
        and     #$fff0
        clc
        adc     #.loword(IntroMaps)
        sta     $c0
        shorta
        lda     #^IntroMaps
        sta     $c2
        longa
        lda     #$00cc
        sta     $c4
        jsl     CopyTileRectBg3
        inc     $04d4
        inc     $04d4
        lda     $04d4
        cmp     #$0026
        bne     @join
        lda     #$0014
        sta     $b0
        lda     #$0000
        sta     $b2
        lda     #.loword(IntroBobPal)
        sta     $c0
        shorta
        lda     #^IntroBobPal
        sta     $c2
        longa
        jsl     LoadPalette
        lda     #$3008
        sta     wOamBuf+2
@join:
        dec     $04d2
        lda     $04d6
        bne     @join2
        ldx     $04d8
        lda     f:IntroNameTimes,x
        eor     #$ffff
        beq     @join2
        lda     f:IntroNameTimes,x
        sta     $04d6
        shorta
        lda     $04da
        eor     #$10
        sta     $04da
        sta     hTM
        longa
        inc     $04d8
        inc     $04d8
@join2:
        dec     $04d6
        lda     $04dc
        cmp     #$014c
        bmi     @join3
        lda     #$0040
        sta     $b0
        lda     #$0010
        sta     $b2
        lda     #.loword(TitleLogoPalette)
        sta     $c0
        shorta
        lda     #^TitleLogoPalette
        sta     $c2
        longa
        jsl     FadePaletteUp
        lda     #$0002
        sta     $b0
        lda     #$0012
        sta     $b2
        lda     #TitleIntroColor
        sta     $b4
        jsl     FadePaletteToColor
        shorta
        lda     #$45
        sta     wCGADSUB
        longa
        lda     $04dc
        cmp     #$015c
        bne     @join3
        lda     #$0405
        sta     hTM
        sta     $04da
@join3:
        jmp     @loop
@join4:
        lda     #$e000
        sta     wOamBuf
        lda     #$e000
        sta     wOamBuf+4
        lda     #$0010
        sta     $b0
        lda     #$0040
        sta     $b2
        lda     #.loword(TitleLogoPalette)
        sta     $c0
        shorta
        lda     #^TitleLogoPalette
        sta     $c2
        longa
        jsl     LoadPalette
        lda     #$0020
        sta     $b0
        lda     #$00a8
        sta     $b2
        stz     $b4
        lda     #$0020
        sta     $b6
        lda     #$008f
        sta     $c2
        lda     #.loword(TitleShadowList)
        sta     $c0
        jsl     DrawSpriteList
        lda     #$00c0
        sta     $b0
        lda     #$00a8
        sta     $b2
        stz     $b4
        lda     #$0022
        sta     $b6
        lda     #$008f
        sta     $c2
        lda     #.loword(TitleShadowList)
        sta     $c0
        jsl     DrawSpriteList
        stz     $04d2
        stz     $04d4
        stz     $04d6
        stz     $04d8
        stz     $04da
        stz     $04dc
        lda     #$0258
        sta     $04de
        jsl     WaitFrame
        inc     wSendBg2Map
        lda     #.loword(TitleCopyright1)
        sta     $c0
        lda     #TitleCopyright1Pos
        sta     $c4
        shorta
        lda     #^TitleCopyright1
        sta     $c2
        longa
        jsl     DrawAsciiString
        lda     #.loword(TitleCopyright2)
        sta     $c0
        lda     #TitleCopyright2Pos
        sta     $c4
        shorta
        lda     #^TitleCopyright2
        sta     $c2
        longa
        jsl     DrawAsciiString
        lda     #$0044
        sta     hBG34NBA
        lda     #$0017
        sta     hTM
        lda     #$000f
        sta     wINIDISP
        bra     @ifJoy2PressNoBits90802
@loop2:
        jsl     WaitFrame
        lda     $04de
        cmp     #TitleMusicEnd          ; $023a, or never
        bne     @skipIfVar04deIsNotx23A
        lda     #$0000
        sta     $b6
        stz     $b4
        stz     $b0
        jsl     QueueSound
@skipIfVar04deIsNotx23A:
        stz     $051a
        stz     $051c
        lda     wJoy1Press
        and     #$9080
        bne     @skipIfJoy1PressHasBits90802
        lda     wJoy2Press
        and     #$9080
        beq     @ifJoy2PressNoBits90802
        dec     $051c
@skipIfJoy1PressHasBits90802:
        lda     #$000c
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        dec     $051a
        lda     #$0020
        sta     $04d2
@countLoop:
        jsl     WaitFrame
        dec     $04d2
        bne     @countLoop
@skipIfVar04deZero:
        stz     wSendBg2Map
        lda     $051a
        sta     $b0
        lda     $051c
        sta     $b2
        rtl
@ifJoy2PressNoBits90802:
.i16
        dec     $04de
        beq     @skipIfVar04deZero
        lda     $04d6
        bne     @skipIfVar04d6NonZero
        ldy     #$0000
@loop3:
        ldx     $04d8
        lda     f:TitleBobAnim,x
        bne     @ifTbl8F9CBCNonZero
        stz     $04d8
        bra     @loop3
@ifTbl8F9CBCNonZero:
        sta     $04d6
        lda     f:TitleBobAnim+2,x
        sta     $c0
        shorta
        lda     #$8f
        sta     $c2
        longa
        lda     f:TitleBobAnim+4,x
        sta     $b0
        lda     f:TitleBobAnim+6,x
        sta     $b2
        stz     $b4
        stz     $b6
        jsl     DrawSpriteList
        lda     $04d8
        clc
        adc     #$0008
        sta     $04d8
@skipIfVar04d6NonZero:
        dec     $04d6
        lda     $04da
        bne     @skipIfVar04daNonZero
        ldy     #$0000
@loop4:
        ldx     $04dc
        lda     f:TitleBubAnim,x
        bne     @ifTbl8F9CD6NonZero
        stz     $04dc
        bra     @loop4
@ifTbl8F9CD6NonZero:
        sta     $04da
        lda     f:TitleBubAnim+2,x
        sta     $c0
        shorta
        lda     #$8f
        sta     $c2
        longa
        lda     f:TitleBubAnim+4,x
        sta     $b0
        lda     f:TitleBubAnim+6,x
        sta     $b2
        stz     $b4
        lda     #$0008
        sta     $b6
        jsl     DrawSpriteList
        lda     $04dc
        clc
        adc     #$0008
        sta     $04dc
@skipIfVar04daNonZero:
        dec     $04da
        lda     $04d4
        and     #$00ff
        bne     @skipIfVar04d4HasBits00FF
        lda     $04d4
        and     #$8000
        bne     @ifVar04d4HasBits8000
        lda     #.loword(TitlePrompt)
        sta     $c0
        lda     #TitlePromptPos
        sta     $c4
        shorta
        lda     #^TitlePrompt
        sta     $c2
        longa
        jsl     DrawAsciiString
        lda     #$801e
        sta     $04d4
        bra     @skipIfVar04d4HasBits00FF
@ifVar04d4HasBits8000:
        lda     #.loword(TitleBlank)
        sta     $c0
        lda     #TitlePromptPos
        sta     $c4
        shorta
        lda     #^TitleBlank
        sta     $c2
        longa
        jsl     DrawAsciiString
        lda     #$001e
        sta     $04d4
@skipIfVar04d4HasBits00FF:
        dec     $04d4
        lda     $04d2
        and     #$000f
        bne     @skipIfVar04d2HasBits000F
        lda     #$0020
        sta     $b0
        lda     #$0020
        sta     $b2
        lda     #$1000
        sta     $b4
        shorta
        lda     #^TitleBackMaps
        sta     $c2
        longa
        lda     #.loword(TitleBackMaps)
        sta     $c0
        lda     #$0000
        sta     $c4
        lda     $04d2
        and     #$0010
        bne     @skipIfVar04d2HasBits0010
        lda     #$0020
        sta     $04d2
        lda     $c0
        clc
        adc     #$0800
        sta     $c0
@skipIfVar04d2HasBits0010:
        stz     $b6
        jsl     CopyTileRectBg2
@skipIfVar04d2HasBits000F:
        dec     $04d2
.if TitleScroll
        inc     wBG2HOFS
        dec     wBG2VOFS
.else
        .res    6, $ea                  ; nop, so that nothing moves
.endif
        jmp     @loop2

; ------------------------------------------------------------------------------

; $8FA415-$8FA458 (68 bytes)

; tables of ModeMenu, one word for each of its pages: mode select, one player, two players.
; number of the last text line
ModeLastMessage:
        .incbin "assets/data/bank_8f/8fa415.bin", $0000, $0006
; shape of the speech bubble
ModeBoxShape:
        .incbin "assets/data/bank_8f/8fa415.bin", $0006, $0006
; number of choices
ModeItems:
        .incbin "assets/data/bank_8f/8fa415.bin", $000c, $0006
; x of Bub
ModeCursorX:
        .incbin "assets/data/bank_8f/8fa415.bin", $0012, $0006
; lists of the speech bubble positions
ModeBoxPosTbl:
        .addr   ModeBoxPos1, ModeBoxPos2, ModeBoxPos3
; lists of the y of Bub
ModeCursorYTbl:
        .addr   ModeCursorY1, ModeCursorY2, ModeCursorY3
ModeBoxPos1:
        .incbin "assets/data/bank_8f/8fa415.bin", $0024, $0008
ModeBoxPos2:
        .incbin "assets/data/bank_8f/8fa415.bin", $002c, $0004
ModeBoxPos3:
        .incbin "assets/data/bank_8f/8fa415.bin", $0030, $0004
ModeCursorY1:
        .incbin "assets/data/bank_8f/8fa415.bin", $0034, $0008
ModeCursorY2:
        .incbin "assets/data/bank_8f/8fa415.bin", $003c, $0004
ModeCursorY3:
        .incbin "assets/data/bank_8f/8fa415.bin", $0040
