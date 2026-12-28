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
        beq     @e965
        dec     a
        beq     @e968
        jmp     @ea67
@e965:
        jmp     @eac5
@e968:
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
@e98c:
        lda     f:D_82DA2E,x
        sta     wPalBuf+$1c0,x
        dex
        dex
        bne     @e98c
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
@ea67:
        lda     $0a86
        beq     @ea8b
        dec     a
        beq     @ea7d
        lda     #$0c00
        sta     $0a94
        lda     #$0d00
        sta     $0a96
        bra     @eaa3
@ea7d:
        lda     #$0c00
        sta     $0a94
        lda     #$0d00
        sta     $0a96
        bra     @eab3
@ea8b:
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
        bra     @eab3
@eaa3:
        ldx     #$00fe
        lda     #$ffff
@eaa9:
        sta     $0c00,x
        sta     $0d00,x
        dex
        dex
        bpl     @eaa9
@eab3:
        stz     $0a88
        stz     $0a8c
        stz     $0a90
        stz     $0a8a
        stz     $0a8e
        stz     $0a92
@eac5:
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
        bne     @eb31
        jsr     L_85EB6D
        jsr     L_85ED31
        lda     $0a76
        beq     @eb31
        dec     a
        sta     $0a76
        bne     @eb31
        ldx     $0a74
        lda     f:TutorialScript,x
        bmi     @eb31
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
@eb31:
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
        beq     @eb8f
        ldy     wTwoBoards
        lda     .loword(D_85EB69),y
        sta     $c0
@eb79:
        lda     ($c0)
        bmi     @eb8e
        inc     $c0
        inc     $c0
        tay
        lda     ($c0)
        inc     $c0
        inc     $c0
        tax
        jsr     L_85EB95
        bra     @eb79
@eb8e:
        rts
@eb8f:
.a16
.i16
        ldx     #$0000
        ldy     #$0080

; ------------------------------------------------------------------------------

; [ L_85EB95 ]  $85EB95

L_85EB95:
        lda     wOamBuf,x
        cmp     #$e000
        bcs     @eba3
        sbc     #$003f
        sta     wOamBuf,x
@eba3:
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
@ebfc:
        dey
        dey
        bmi     @ec06
        clc
        adc     .loword(TutorialSizes),y
        bra     @ebfc
@ec06:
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
@ec1d:
        lda     $b0
        sta     $b4
        lda     $be
        sta     $ba
@ec25:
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
        bne     @ec25
        lda     $b2
        clc
        adc     #$0040
        sta     $b2
        dec     $bc
        bne     @ec1d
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
@eca8:
        dey
        dey
        bmi     @ecb2
        clc
        adc     .loword(TutorialSizes),y
        bra     @eca8
@ecb2:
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
@ecc6:
        lda     $b0
        sta     $b4
        lda     $be
        sta     $ba
@ecce:
        lda     $b2
        ora     $b4
        tax
        stz     $b8
        ldy     #$0006
        sec
        lda     $b4
        sbc     $b0
        bne     @ece3
        dey
        dey
        bra     @ecef
@ece3:
        lda     $ba
        dec     a
        bne     @ecef
        dey
        dey
        lda     #$4000
        sta     $b8
@ecef:
        lda     $b6
        bne     @ecf9
        dey
        dey
        dey
        dey
        bra     @ed09
@ecf9:
        lda     $bc
        dec     a
        bne     @ed09
        dey
        dey
        dey
        dey
        lda     #$8000
        ora     $b8
        sta     $b8
@ed09:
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
        bne     @ecce
        lda     $b2
        clc
        adc     #$0040
        sta     $b2
        inc     $b6
        dec     $bc
        bne     @ecc6
        rts

; ------------------------------------------------------------------------------

; [ L_85ED31 ]  $85ED31

L_85ED31:
        lda     $0a78
        beq     @ed3a
        dec     a
        sta     $0a78
@ed3a:
        lda     wJoyPress
        bit     #$8080
        beq     @ed48
        lda     #$0006
        sta     $0a78
@ed48:
        ldx     #.loword(D_85EDA3)
        lda     $0a78
        beq     @ed53
        ldx     #.loword(D_85EDB7)
@ed53:
        lda     #$8dc0
        sta     $b0
        jsr     L_85ED7A
        lda     #$8088
        sta     $b0
        lda     wJoyHeld
        bit     #$0200
        bne     @ed72
        bit     #$0100
        bne     @ed77
        ldx     #.loword(D_85EDD7)
        bra     L_85ED7A
@ed72:
        ldx     #.loword(D_85EE03)
        bra     L_85ED7A
@ed77:
        ldx     #.loword(D_85EE2F)

; ------------------------------------------------------------------------------

; [ L_85ED7A ]  $85ED7A

L_85ED7A:
        lda     a:$0000,x
        bmi     @eda2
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
@eda2:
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
