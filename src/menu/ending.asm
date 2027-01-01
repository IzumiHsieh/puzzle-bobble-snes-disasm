; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: ending.asm                                                           |
; |                                                                            |
; | description: ending control                                                |
; +----------------------------------------------------------------------------+

.include "build/graphics/defines.inc"

.segment "menu_code"

; ------------------------------------------------------------------------------

; [ FadeOutVersusEnding ]  $8FBB6D
; fades the palettes and the sky gradient to black in 64 frames, and turns the window off

FadeOutVersusEnding:
.a16
.i16
        ldx     #$0020
@countLoop:
        phx
        lda     #$0000
        sta     $b0
        lda     #$0100
        sta     $b2
        jsl     FadePaletteToBlack
        ldx     #$0000
@loop:
        lda     $0449,x
        sec
        sbc     #$0400
        bpl     @skipIfVar0449Positive
        lda     #$0000
@skipIfVar0449Positive:
        sta     $0449,x
        inx
        inx
        inx
        inx
        inx
        cpx     #$005f
        bne     @loop
        plx
        jsl     WaitFrame
        jsl     WaitFrame
        dex
        bne     @countLoop
        shorta
        stz     hW12SEL
        stz     hW34SEL
        stz     hWOBJSEL
        stz     hWBGLOG
        stz     hWOBJLOG
        lda     #$00
        sta     hTMW
        longa
        stz     wHDMAEN
        rtl

; ------------------------------------------------------------------------------

; [ VersusEnding ]  $8FBBC3
; credits over a night sky, $1842 frames. $04d2 is the frame:
; $0348-$1715  the credits scroll
; $133c        the house on the hill starts to rise into view
; $16f8        the lights in the house go out
; $1716        THE END

VersusEnding:
        jsl     SetupScreen
        lda     #$aaaa
        sta     $b0
        jsl     ClearScreen
        jsl     LoadAsciiFont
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
        lda     #$001f
        sta     hTM
        stz     wSendSign
        stz     wSendBg2Map
        stz     wSendBg3Map
        lda     #.loword(Gfx_8EB7AC)
        sta     $c0
        stz     $c4
        lda     #$0033
        sta     $b0
        shorta
        lda     #^Gfx_8EB7AC
        sta     $c2
        lda     #$7f
        sta     $c6
        longa
        jsl     DecompressGfx
        lda     #$0660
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
        lda     #$0010
        sta     $b0
        lda     #$0040
        sta     $b2
        lda     #.loword(NightHousePal)
        sta     $c0
        shorta
        lda     #^NightHousePal
        sta     $c2
        longa
        jsl     LoadPalette
        lda     #$0018
        sta     $b0
        lda     #$0007
        sta     $b2
        lda     #$0800
        sta     $b4
        lda     #$0000
        sta     $b6
        lda     #.loword(NightHouseMap)
        sta     $c0
        shorta
        lda     #^NightHouseMap
        sta     $c2
        longa
        lda     #$5224
        sta     $c4
        jsl     CopyTileRectVram
        lda     #$0020
        sta     $b0
        lda     #$0020
        sta     $b2
        lda     #$0800
        sta     $b4
        lda     #$0000
        sta     $b6
        lda     #.loword(NightStarsMap)
        sta     $c0
        shorta
        lda     #^NightStarsMap
        sta     $c2
        longa
        lda     #$5800
        sta     $c4
        jsl     CopyTileRectVram
        lda     #$ffc8
        sta     wBG1VOFS
        stz     $04d2
        lda     #$0001
        sta     $04d6
        stz     $04d8
        lda     #$00dc
        sta     $04da
        ldx     #$0000
@loop:
        lda     f:NightSkyGradient,x
        sta     $0446,x
        inx
        inx
        cpx     #$0060
        bcc     @loop
        shorta
        lda     #$33
        sta     hW12SEL
        stz     hW34SEL
        stz     hWOBJSEL
        stz     hWBGLOG
        stz     hWOBJLOG
        lda     #$03
        sta     hTMW
        lda     #$01
        sta     hDMAP6
        lda     #$26
        sta     hBBAD6
        lda     #$8f
        sta     hA1B6
        longa
        lda     #.loword(NightSkyWindowHdma)
        sta     hA1TL6
        shorta
        lda     #$03
        sta     hDMAP7
        lda     #$21
        sta     hBBAD7
        lda     #$00
        sta     hA1B7
        longa
        lda     #$0446
        sta     hA1TL7
        lda     #$00c0
        sta     wHDMAEN
        jsl     WaitFrame
        lda     #$0025
        sta     $b6
        stz     $b4
        stz     $b0
        jsl     QueueSound
        lda     #$000f
        sta     wINIDISP
        lda     #$0001
        sta     wSendBg3Map
@loop2:
        lda     $04d2
        cmp     #$0348
        bcc     @join
        cmp     #$1716
        bcs     @join
        jsr     ScrollCredits
@join:
        lda     $04d2
        and     #$0003
        bne     @skipIfVar04d2HasBits0003
        dec     wBG2VOFS
@skipIfVar04d2HasBits0003:
        lda     $04d2
        cmp     #$133c
        bcc     @join2
        lda     wBG1VOFS
        beq     @join2
        lda     $04d2
        and     #$0007
        bne     @join2
        inc     wBG1VOFS
@join2:
        lda     $04d2
        cmp     #$16f8
        bne     @skipIfVar04d2IsNotx16F8
        lda     #$0010
        sta     $b0
        lda     #$0040
        sta     $b2
        lda     #.loword(NightHouseDarkPal)
        sta     $c0
        shorta
        lda     #^NightHouseDarkPal
        sta     $c2
        longa
        jsl     LoadPalette
@skipIfVar04d2IsNotx16F8:
        lda     $04d2
        cmp     #$1716
        bne     @skipIfVar04d2IsNotx1716
        stz     wBG3VOFS
        lda     #.loword(TheEndText)
        sta     $c0
        lda     #$05a8
        sta     $c4
        shorta
        lda     #^TheEndText
        sta     $c2
        longa
        jsl     DrawAsciiString
@skipIfVar04d2IsNotx1716:
        lda     $04d2
        cmp     #$1842
        bne     @ifVar04d2IsNotx1842
        jmp     FadeOutVersusEnding
@ifVar04d2IsNotx1842:
        jsl     WaitFrame
        inc     $04d2
        jmp     @loop2

; ------------------------------------------------------------------------------

; [ StoryEnding ]  $8FBDC4

StoryEnding:
        jsl     SetupScreen
        lda     #$aaaa
        sta     $b0
        jsl     ClearScreen
        jsl     LoadAsciiFont
        lda     #$001f
        sta     hTM
        stz     wSendSign
        stz     wSendBg2Map
        stz     wSendBg3Map
        stz     wPalBuf
        lda     #.loword(Gfx_8DD968)
        sta     $c0
        stz     $c4
        lda     #$00e0
        sta     $b0
        shorta
        lda     #^Gfx_8DD968
        sta     $c2
        lda     #$7f
        sta     $c6
        longa
        jsl     DecompressGfx
        lda     #$1c00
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
        lda     #$1200
        sta     $b0
        lda     #$0200
        sta     $c0
        lda     #$7000
        sta     $c4
        shorta
        lda     #$7f
        sta     $c2
        longa
        jsl     CopyToVram
        lda     #$0c00
        sta     $b0
        lda     #$1800
        sta     $c0
        lda     #$7900
        sta     $c4
        shorta
        lda     #$7f
        sta     $c2
        longa
        jsl     CopyToVram
        lda     #$0100
        sta     $b0
        lda     #$2400
        sta     $c0
        lda     #$7900
        sta     $c4
        shorta
        lda     #$7f
        sta     $c2
        longa
        jsl     CopyToVram
        lda     #$0100
        sta     $b0
        lda     #$2600
        sta     $c0
        lda     #$7a00
        sta     $c4
        shorta
        lda     #$7f
        sta     $c2
        longa
        jsl     CopyToVram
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
        lda     #$0800
        sta     $b0
        lda     #$0000
        sta     $c0
        lda     #$7400
        sta     $c4
        shorta
        lda     #$7f
        sta     $c2
        longa
        jsl     CopyToVram
        lda     #.loword(Gfx_8A8000)
        sta     $c0
        stz     $c4
        lda     #$0317
        sta     $b0
        shorta
        lda     #^Gfx_8A8000
        sta     $c2
        lda     #$7f
        sta     $c6
        longa
        jsl     DecompressGfx
        lda     #$62e0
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
        lda     #.loword(Gfx_86B38D)
        sta     $c0
        stz     $c4
        lda     #$0016
        sta     $b0
        shorta
        lda     #^Gfx_86B38D
        sta     $c2
        lda     #$7f
        sta     $c6
        longa
        jsl     DecompressGfx
        lda     #BubbleSkyBytes
        sta     $b0
        lda     #$0000
        sta     $c0
        lda     #$4008
        sta     $c4
        shorta
        lda     #$7f
        sta     $c2
        longa
        jsl     CopyToVram
        lda     #.loword(Gfx_8DF4A8)
        sta     $c0
        stz     $c4
        lda     #$0032
        sta     $b0
        shorta
        lda     #^Gfx_8DF4A8
        sta     $c2
        lda     #$7f
        sta     $c6
        longa
        jsl     DecompressGfx
        lda     #$0640
        sta     $b0
        lda     #$0000
        sta     $c0
        lda     #$3800
        sta     $c4
        shorta
        lda     #$7f
        sta     $c2
        longa
        jsl     CopyToVram
        lda     #$0010
        sta     $b0
        lda     #$00e0
        sta     $b2
        lda     #.loword(LetteringPal)
        sta     $c0
        shorta
        lda     #^LetteringPal
        sta     $c2
        longa
        jsl     LoadPalette
        lda     #$0660
        sta     $b0
        lda     #.loword(LauncherTiles)
        sta     $c0
        lda     #$3180
        sta     $c4
        shorta
        lda     #^LauncherTiles
        sta     $c2
        longa
        jsl     CopyToVram
        stz     $04d2
        stz     $04d4
        lda     #$0001
        sta     $04d6
        stz     $04d8
        lda     #$00dc
        sta     $04da
        lda     #$0080
        sta     wINIDISP
        jsl     WaitFrame
        lda     #$000f
        sta     wINIDISP
        lda     #$0001
        sta     wSendBg3Map
@join:
        lda     $04d4
        bne     @ifVar04d4NonZero
        jsr     FallScene
        jmp     @join2
@ifVar04d4NonZero:
        dec     a
        bne     @ifCountNonZero
        jsr     TreasureScene
        jmp     @join2
@ifCountNonZero:
        pha
        jsr     ScrollCredits
        pla
        dec     a
        bne     @ifCountNonZero2
        lda     #$0000
        sta     $b0
        jsr     PanelScene
        jmp     @join2
@ifCountNonZero2:
        dec     a
        bne     @ifCountNonZero3
        jsr     LauncherScene
        jmp     @join2
@ifCountNonZero3:
        dec     a
        bne     @ifCountNonZero4
        lda     #$0001
        sta     $b0
        jsr     PanelScene
        jmp     @join2
@ifCountNonZero4:
        dec     a
        bne     @ifCountNonZero5
        lda     #$0002
        sta     $b0
        jsr     PanelScene
        jmp     @join2
@ifCountNonZero5:
        dec     a
        bne     @ifCountNonZero6
        jsr     ParadeScene
        jmp     @join2
@ifCountNonZero6:
        dec     a
        bne     @ifCountNonZero7
        lda     #$0003
        sta     $b0
        jsr     PanelScene
        jmp     @join2
@ifCountNonZero7:
        dec     a
        bne     @return
        jsr     BookScene
        jmp     @join2
@return:
        rtl
@join2:
        lda     $04d4
        cmp     #$0001
        bne     @join3
        lda     $04d2
        cmp     #$04b0
        bne     @join3
        lda     #$0000
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        lda     #$00f3
        sta     $b0
        lda     #$0001
        sta     $b4
        lda     #$00ff
        sta     $b6
        jsl     QueueSound
        lda     #$0025
        sta     $b6
        stz     $b4
        stz     $b0
        jsl     QueueSound
@join3:
        lda     $04d4
        bne     @join4
        lda     $04d2
        cmp     #$01c7
        bne     @join4
        lda     #$000a
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
@join4:
        lda     $04d4
        cmp     #$0001
        bne     @join5
        lda     $04d2
        cmp     #$0186
        bne     @join5
        lda     #$00f3
        sta     $b0
        lda     #$0001
        sta     $b4
        lda     #$00a0
        sta     $b6
        jsl     QueueSound
        lda     #$0019
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
@join5:
        lda     $04d4
        cmp     #$0001
        bne     @join6
        lda     $04d2
        cmp     #$0438
        bne     @join6
        lda     #$00f3
        sta     $b0
        lda     #$003c
        sta     $b4
        lda     #$0000
        sta     $b6
        jsl     QueueSound
@join6:
        jsl     WaitFrame
        jmp     @join

; ------------------------------------------------------------------------------

; $8FC10A-$8FC42D (804 bytes)
; credits script, built from assets/credits/credits.txt. 8 bytes per entry:
; position, string pointer, tile attribute, 8 pixel rows to the next entry
; ($ffff ends it). The strings follow.

        .include "build/credits/slot.inc"

; ------------------------------------------------------------------------------

; [ ScrollCredits ]  $8FC42E

ScrollCredits:
        lda     $04da
        beq     @ifVar04daZero
        dec     $04da
        jmp     @return
@ifVar04daZero:
.a16
.i16
        lda     wFrameCounter
        and     #$0003
        sta     $b0
        lda     wBG3VOFS
        and     #$0007
        ora     $b0
        bne     @join
        lda     wBG3VOFS
        asl     a
        asl     a
        asl     a
        clc
        adc     #$0780
        and     #$07ff
        sta     $c4
        tax
        ldy     #$001f
        lda     #$0000
@countLoop:
        sta     $7e2000,x
        inx
        inx
        dey
        bne     @countLoop
        lda     $04d6
        inc     a
        beq     @join
        dec     $04d6
        bne     @join
@loop:
        ldx     $04d8
        lda     f:CreditsScript,x
        clc
        adc     $c4
        sta     $c4
        inx
        inx
        lda     f:CreditsScript,x
        sta     $c0
        lda     #.bankbyte(CreditsScript)
        sta     $c2
        inx
        inx
        lda     f:CreditsScript,x
        sta     wAsciiAttr
        inx
        inx
        lda     f:CreditsScript,x
        sta     $04d6
        inx
        inx
        stx     $04d8
        jsl     DrawAsciiString
        lda     $04d6
        beq     @loop
@join:
        lda     wFrameCounter
        and     #$0003
        bne     @return
        inc     wBG3VOFS
@return:
        rts
