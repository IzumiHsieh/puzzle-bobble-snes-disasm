; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: tutorial.asm                                                         |
; |                                                                            |
; | description: how-to-play demo text and joypad display                      |
; +----------------------------------------------------------------------------+

.segment "system_code"

; ------------------------------------------------------------------------------

; [ L_85E954 ]  $85E954

L_85E954:
        php
        phb
        phk
        plb
        longai
        lda     wDemoMode
        beq     @ifDemoModeZero
        dec     a
        beq     @ifCountZero
        jmp     @skipIfCountNonZero
@ifDemoModeZero:
        jmp     @return
@ifCountZero:
        lda     #$0040
        sta     $0368
        sta     $036a
        sta     $036c
        lda     f:D_82F333
        sta     wPalBuf+$3a
        lda     f:D_82F335
        sta     wPalBuf+$3c
        lda     f:D_82F337
        sta     wPalBuf+$3e
        ldx     #$001e
@countLoop:
        lda     f:D_82DA2E,x
        sta     wPalBuf+$1c0,x
        dex
        dex
        bne     @countLoop
        lda     #$0082
        sta     $c2
        lda     #$007e
        sta     $c6
        lda     #.loword(Gfx_82D645)
        sta     $c0
        lda     #$8000
        sta     $c4
        jsl     DecompressGfx
        lda     #$7800
        sta     hVMADDL
        lda     #$0480
        sta     hDASL0
        lda     #$8000
        sta     hA1TL0
        shorta
        lda     #$80
        sta     hVMAIN
        lda     #$7e
        sta     hA1B0
        lda     #$18
        sta     hBBAD0
        lda     #$01
        sta     hDMAP0
        sta     hMDMAEN
        longai
        lda     #$0082
        sta     $c2
        lda     #$007e
        sta     $c6
        lda     #.loword(Gfx_82DA4E)
        sta     $c0
        lda     #$8000
        sta     $c4
        jsl     DecompressGfx
        lda     #$1400
        sta     hVMADDL
        lda     #$14a0
        sta     hDASL0
        lda     #$8000
        sta     hA1TL0
        shorta
        lda     #$80
        sta     hVMAIN
        lda     #$7e
        sta     hA1B0
        lda     #$18
        sta     hBBAD0
        lda     #$01
        sta     hDMAP0
        sta     hMDMAEN
        longai
        lda     #$0000
        jsr     DrawTutorialMessage
        lda     #$5800
        sta     hVMADDL
        lda     #$0800
        sta     hDASL0
        lda     #$e000
        sta     hA1TL0
        shorta
        lda     #$7f
        sta     hA1B0
        lda     #$18
        sta     hBBAD0
        lda     #$01
        sta     hDMAP0
        sta     hMDMAEN
        longai
        lda     #$003c
        sta     $0a76
        stz     $0a74
        stz     $0a78
        sta     $0a7e
        stz     $0a80
        stz     $0a82
        stz     $0a84
@skipIfCountNonZero:
        lda     $0a86
        beq     @ifVar0a86Zero
        dec     a
        beq     @ifCountZero2
        lda     #$0c00
        sta     $0a94
        lda     #$0d00
        sta     $0a96
        bra     @join
@ifCountZero2:
        lda     #$0c00
        sta     $0a94
        lda     #$0d00
        sta     $0a96
        bra     @join2
@ifVar0a86Zero:
        lda     wDemoMode
        dec     a
        dec     a
        asl     a
        asl     a
        tax
        lda     f:D_8CF390,x
        sta     $0a94
        lda     f:D_8CF392,x
        sta     $0a96
        bra     @join2
@join:
        ldx     #$00fe
        lda     #$ffff
@countLoop2:
        sta     $0c00,x
        sta     $0d00,x
        dex
        dex
        bpl     @countLoop2
@join2:
        stz     $0a88
        stz     $0a8c
        stz     $0a90
        stz     $0a8a
        stz     $0a8e
        stz     $0a92
@return:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_85EAC8 ]  $85EAC8

L_85EAC8:
        phx
        php
        phb
        phk
        plb
        longai
        stz     $be
        bra     L_85EADF

; ------------------------------------------------------------------------------

; [ L_85EAD3 ]  $85EAD3

L_85EAD3:
        phx
        php
        phb
        phk
        plb
        longai
        lda     #$ffff
        sta     $be

L_85EADF:
        lda     wDemoMode
        dec     a
        bne     @return
        jsr     L_85EB6D
        jsr     L_85ED31
        lda     $0a76
        beq     @return
        dec     a
        sta     $0a76
        bne     @return
        ldx     $0a74
        lda     f:TutorialScript,x
        bmi     @return
        pha
        inx
        inx
        lda     f:TutorialScript,x
        inx
        inx
        stx     $0a74
        sta     $0a76
        pla
        jsr     DrawTutorialMessage
        lda     #$5900
        sta     f:$0009b0
        lda     #$007f
        sta     f:$0009b6
        lda     #$e200
        sta     f:$0009b4
        lda     #$0180
        sta     f:$0009b2
        inc     $036e
@return:
        plb
        plp
        plx
        rtl

; ------------------------------------------------------------------------------

; $85EB35-$85EB6C (56 bytes)

D_85EB35:
        .incbin "assets/data/bank_85/85eb35.bin", $0000, $0034
D_85EB69:
        .incbin "assets/data/bank_85/85eb35.bin", $0034

; ------------------------------------------------------------------------------

; [ L_85EB6D ]  $85EB6D

L_85EB6D:
        lda     $be
        beq     @ifTmpBEZero
        ldy     wTwoBoards
        lda     .loword(D_85EB69),y
        sta     $c0
@loop:
        lda     ($c0)
        bmi     @return
        inc     $c0
        inc     $c0
        tay
        lda     ($c0)
        inc     $c0
        inc     $c0
        tax
        jsr     L_85EB95
        bra     @loop
@return:
        rts
@ifTmpBEZero:
.a16
.i16
        ldx     #$0000
        ldy     #$0080

; ------------------------------------------------------------------------------

; [ L_85EB95 ]  $85EB95

L_85EB95:
        lda     wOamBuf,x
        cmp     #$e000
        bcs     @skipIfOamBufAtLeastxE000
        sbc     #$003f
        sta     wOamBuf,x
@skipIfOamBufAtLeastxE000:
        inx
        inx
        inx
        inx
        dey
        bne     L_85EB95
        rts

; ------------------------------------------------------------------------------

; [ DrawTutorialMessage ]  $85EBAB

DrawTutorialMessage:
        pha
        lda     #$0017
        sta     $b0
        lda     #$0004
        sta     $b2
        lda     #$0010
        sta     $be
        lda     #$0014
        sta     $bc
        jsr     L_85ECA0
        lda     #$001b
        sta     $b0
        lda     #$0005
        sta     $b2
        lda     #$000d
        jsr     L_85EBE6
        lda     #$0018
        sta     $b0
        lda     $01,s
        dec     a
        asl     a
        tay
        lda     .loword(TutorialRows),y
        sta     $b2
        pla
        bne     L_85EBE6
        rts

; ------------------------------------------------------------------------------

; [ L_85EBE6 ]  $85EBE6

L_85EBE6:
        dec     a
        asl     a
        tay
        lda     .loword(TutorialDims),y
        and     #$00ff
        sta     $be
        lda     .loword(TutorialDimsH),y
        and     #$00ff
        sta     $bc
        lda     #$0000
@loop:
        dey
        dey
        bmi     @ifCountNegative
        clc
        adc     .loword(TutorialSizes),y
        bra     @loop
@ifCountNegative:
        clc
        adc     #.loword(TutorialMaps)
        sta     $c0
        lda     #^TutorialMaps
        sta     $c2
        ldy     #$0000
        lda     $b2
        xba
        lsr     a
        lsr     a
        sta     $b2
        asl     $b0
@countLoop:
        lda     $b0
        sta     $b4
        lda     $be
        sta     $ba
@countLoop2:
        lda     $b2
        ora     $b4
        tax
        lda     [$c0],y
        iny
        iny
        clc
        adc     #$3e7f
        sta     $7fe000,x
        lda     $b4
        inc     a
        inc     a
        and     #$003e
        sta     $b4
        dec     $ba
        bne     @countLoop2
        lda     $b2
        clc
        adc     #$0040
        sta     $b2
        dec     $bc
        bne     @countLoop
        rts

; ------------------------------------------------------------------------------

; $85EC50-$85EC9F (80 bytes)

TutorialSizes:
        .incbin "assets/data/bank_85/85ec50.bin", $0000, $001c
TutorialDims:
        .incbin "assets/data/bank_85/85ec50.bin", $001c, $0001
TutorialDimsH:
        .incbin "assets/data/bank_85/85ec50.bin", $001d, $001b
TutorialRows:
        .incbin "assets/data/bank_85/85ec50.bin", $0038

; ------------------------------------------------------------------------------

; [ L_85ECA0 ]  $85ECA0

L_85ECA0:
.a16
.i16
        stz     $b6
        ldy     #$001a
        lda     #$0000
@loop:
        dey
        dey
        bmi     @ifCountNegative
        clc
        adc     .loword(TutorialSizes),y
        bra     @loop
@ifCountNegative:
        clc
        adc     #.loword(TutorialMaps)
        sta     $c0
        lda     #^TutorialMaps
        sta     $c2
        lda     $b2
        xba
        lsr     a
        lsr     a
        sta     $b2
        asl     $b0
@countLoop:
        lda     $b0
        sta     $b4
        lda     $be
        sta     $ba
@countLoop2:
        lda     $b2
        ora     $b4
        tax
        stz     $b8
        ldy     #$0006
        sec
        lda     $b4
        sbc     $b0
        bne     @ifTmpB4NonZero
        dey
        dey
        bra     @skipIfTmpBAIsNot1
@ifTmpB4NonZero:
        lda     $ba
        dec     a
        bne     @skipIfTmpBAIsNot1
        dey
        dey
        lda     #$4000
        sta     $b8
@skipIfTmpBAIsNot1:
        lda     $b6
        bne     @ifTmpB6NonZero
        dey
        dey
        dey
        dey
        bra     @skipIfTmpBCIsNot1
@ifTmpB6NonZero:
        lda     $bc
        dec     a
        bne     @skipIfTmpBCIsNot1
        dey
        dey
        dey
        dey
        lda     #$8000
        ora     $b8
        sta     $b8
@skipIfTmpBCIsNot1:
        lda     [$c0],y
        ora     $b8
        clc
        adc     #$3e7f
        sta     $7fe000,x
        lda     $b4
        inc     a
        inc     a
        and     #$003e
        sta     $b4
        dec     $ba
        bne     @countLoop2
        lda     $b2
        clc
        adc     #$0040
        sta     $b2
        inc     $b6
        dec     $bc
        bne     @countLoop
        rts

; ------------------------------------------------------------------------------

; [ L_85ED31 ]  $85ED31

L_85ED31:
        lda     $0a78
        beq     @skipIfVar0a78Zero
        dec     a
        sta     $0a78
@skipIfVar0a78Zero:
        lda     wJoyPress
        bit     #$8080
        beq     @skipIfVar8080NoBits8080
        lda     #$0006
        sta     $0a78
@skipIfVar8080NoBits8080:
        ldx     #.loword(D_85EDA3)
        lda     $0a78
        beq     @skipIfVar0a78Zero2
        ldx     #.loword(D_85EDB7)
@skipIfVar0a78Zero2:
        lda     #$8dc0
        sta     $b0
        jsr     L_85ED7A
        lda     #$8088
        sta     $b0
        lda     wJoyHeld
        bit     #$0200
        bne     @ifVar0200HasBits0200
        bit     #$0100
        bne     @ifVar0100HasBits0100
        ldx     #.loword(D_85EDD7)
        bra     L_85ED7A
@ifVar0200HasBits0200:
        ldx     #.loword(D_85EE03)
        bra     L_85ED7A
@ifVar0100HasBits0100:
        ldx     #.loword(D_85EE2F)

; ------------------------------------------------------------------------------

; [ L_85ED7A ]  $85ED7A

L_85ED7A:
        lda     a:$0000,x
        bmi     @return
        clc
        adc     $b0
        ldy     wSprOffset
        sta     wOamBuf,y
        lda     a:$0002,x
        clc
        adc     #$3d80
        sta     wOamBuf+2,y
        lda     a:$0004,x
        phx
        jsl     SpriteSlotCustomFar
        pla
        clc
        adc     #$0006
        tax
        bra     L_85ED7A
@return:
        rts

; ------------------------------------------------------------------------------

; $85EDA3-$85EE5A (184 bytes)

D_85EDA3:
        .incbin "assets/data/bank_85/85eda3.bin", $0000, $0014
D_85EDB7:
        .incbin "assets/data/bank_85/85eda3.bin", $0014, $0020
D_85EDD7:
        .incbin "assets/data/bank_85/85eda3.bin", $0034, $002c
D_85EE03:
        .incbin "assets/data/bank_85/85eda3.bin", $0060, $002c
D_85EE2F:
        .incbin "assets/data/bank_85/85eda3.bin", $008c
