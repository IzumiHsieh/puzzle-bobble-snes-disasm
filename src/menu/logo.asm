; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: logo.asm                                                             |
; |                                                                            |
; | description: boot logo                                                     |
; +----------------------------------------------------------------------------+

.segment "menu_code"

; ------------------------------------------------------------------------------

; [ LogoScreen ]  $8F9A9C
; the TAITO logo at power-on. $051a counts the steps down:
; 5: a plain blue screen for 40 frames
; 4: the logo shrinks from very large to normal size (mode 7)
; 3: TAITO fades in below it, one step every 2 frames
; 2: wait 96 frames
; 1: fade to black
; start, A or B on either joypad skips it after 50 frames

LogoScreen:
        shorta
        lda     #$80
        sta     hINIDISP
        longa
        jsl     SetupScreenMode7
        lda     #$aaaa
        sta     $b0
        jsl     ClearScreen
        stz     hM7A
        stz     hM7A
        stz     hM7C
        stz     hM7C
        stz     wM7A
        stz     wM7B
        stz     wM7C
        stz     wM7D
        lda     #$0080
        sta     wM7X
        lda     #$0070
        sta     wM7Y
        inc     wUseM7
        shorta
        lda     #$8a
        sta     $c2
        lda     #$7f
        sta     $c6
        longa
        lda     #.loword(Gfx_8AF0DF)
        sta     $c0
        stz     $c4
        lda     #$0049
        sta     $b0
        jsl     DecompressGfx
        lda     #$1240
        sta     $b0
        shorta
        lda     #$7f
        sta     $c2
        longa
        lda     #$0000
        sta     $c0
        sta     $c4
        jsl     CopyToVramHigh
        lda     #$0010
        sta     $b0
        lda     #$0000
        sta     $b2
        lda     #$7c00
        sta     $b4
        jsl     FillPalette
        lda     #$0020
        sta     $b0
        lda     #$001c
        sta     $b2
        shorta
        lda     #$8a
        sta     $c2
        longa
        lda     #.loword(TaitoLogoMap)
        sta     $c0
        lda     #$0000
        sta     $c4
        jsl     CopyMode7Map
        lda     #$0005
        sta     $051a
        lda     #$0028
        sta     $051c
        stz     $04d2
        jsl     WaitFrame
        lda     #$000f
        sta     wINIDISP
        bra     @join
@loop:
        jsl     WaitFrame
        inc     $04d2
        lda     $04d2
        cmp     #$0032
        bmi     @join
        stz     $b0
        lda     wJoy1
        and     #$9080
        bne     @skipIfJoy1HasBits9080
        lda     wJoy2
        and     #$9080
        beq     @join
@skipIfJoy1HasBits9080:
        dec     $b0
@skipIfVar051aZero:
        lda     #$0080
        sta     wINIDISP
        jsl     WaitFrame
        rtl
@join:
        lda     $051a
        beq     @skipIfVar051aZero
        dec     a
        bne     @ifCountNonZero
        jmp     @ifCountZero4
@ifCountNonZero:
        dec     a
        bne     @ifCountNonZero2
        jmp     @ifCountZero3
@ifCountNonZero2:
        dec     a
        beq     @ifCountZero2
        dec     a
        beq     @ifCountZero
        dec     $051c
        bpl     @skipIfVar051cPositive
        dec     $051a
        lda     #$0009
        sta     $b0
        lda     #$0000
        sta     $b2
        shorta
        lda     #$8a
        sta     $c2
        longa
        lda     #.loword(TaitoLogoPal)
        sta     $c0
        jsl     LoadPalette
        lda     #$0007
        sta     $b0
        lda     #$0012
        sta     $b2
        lda     #$7fff
        sta     $b4
        jsl     FillPalette
@skipIfVar051cPositive:
        jmp     @ifVar053cNonZero
@ifCountZero:
        lda     wM7A
        clc
        adc     #$0004
        sta     wM7A
        sta     wM7D
        cmp     #$0100
        bcc     @skipIfVar09a2Belowx100
        dec     $051a
        lda     #$0020
        sta     $051c
@skipIfVar09a2Belowx100:
        jmp     @ifVar053cNonZero
@ifCountZero2:
        dec     $051c
        lda     $051c
        and     #$0001
        bne     @join2
        lda     #$0012
        sta     $b0
        lda     #$0007
        sta     $b2
        lda     #.loword(TaitoTextPal)
        sta     $c0
        shorta
        lda     #^TaitoTextPal
        sta     $c2
        longa
        jsl     FadePaletteDown
        lda     $051c
        bne     @join2
        dec     $051a
        lda     #$0060
        sta     $051c
@join2:
        jmp     @ifVar053cNonZero
@ifCountZero3:
        dec     $051c
        bne     @skipIfVar051cNonZero
        dec     $051a
        lda     #$0020
        sta     $053c
@skipIfVar051cNonZero:
        jmp     @ifVar053cNonZero
@ifCountZero4:
.i16
        ldx     #$0000
        lda     #$0000
        sta     $b0
        lda     #$0010
        sta     $b2
        jsl     FadePaletteToBlack
        dec     $053c
        bne     @ifVar053cNonZero
        dec     $051a
        jmp     @ifVar053cNonZero
@ifVar053cNonZero:
        jmp     @loop

; ------------------------------------------------------------------------------

; $8F9C5E-$8F9DF8 (411 bytes)

; frames of the intro: offset in IntroMaps (upper 12 bits) + frames to show it. $ffff ends it
IntroAnim:
        .incbin "assets/data/bank_8f/8f9c5e.bin", $0000, $004e
; frames until the name under the picture goes on or off. $ffff ends it
IntroNameTimes:
        .incbin "assets/data/bank_8f/8f9c5e.bin", $004e, $0010
; animations: frames, sprite list, x, y. frames = 0 starts again
TitleBobAnim:
        .incbin "assets/data/bank_8f/8f9c5e.bin", $005e, $0002
        .incbin "assets/data/bank_8f/8f9c5e.bin", $0060, $0002
        .incbin "assets/data/bank_8f/8f9c5e.bin", $0062, $0002
        .incbin "assets/data/bank_8f/8f9c5e.bin", $0064, $0014
TitleBubAnim:
        .incbin "assets/data/bank_8f/8f9c5e.bin", $0078, $0002
        .incbin "assets/data/bank_8f/8f9c5e.bin", $007a, $0002
        .incbin "assets/data/bank_8f/8f9c5e.bin", $007c, $0002
        .incbin "assets/data/bank_8f/8f9c5e.bin", $007e, $004c
TitleShadowList:
        .incbin "assets/data/bank_8f/8f9c5e.bin", $00ca, $008e
TitlePromptText:
        .incbin "assets/data/bank_8f/8f9c5e.bin", $0158, $000b
TitleBlankText:
        .incbin "assets/data/bank_8f/8f9c5e.bin", $0163, $000b
TitleCopyright1Text:
        .incbin "assets/data/bank_8f/8f9c5e.bin", $016e, $0019
TitleCopyright2Text:
        .incbin "assets/data/bank_8f/8f9c5e.bin", $0187
