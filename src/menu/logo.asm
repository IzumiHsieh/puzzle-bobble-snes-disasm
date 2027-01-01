; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: logo.asm                                                             |
; |                                                                            |
; | description: boot logo                                                     |
; +----------------------------------------------------------------------------+

.segment "menu_code"

; ------------------------------------------------------------------------------

; [ L_8F9A9C ]  $8F9A9C

L_8F9A9C:
        shorta
        lda     #$80
        sta     hINIDISP
        longa
        jsl     L_8F8068
        lda     #$aaaa
        sta     $b0
        jsl     L_8F80A6
        stz     hM7A
        stz     hM7A
        stz     hM7C
        stz     hM7C
        stz     $09a2
        stz     $09a4
        stz     $09a6
        stz     $09a8
        lda     #$0080
        sta     $09aa
        lda     #$0070
        sta     $09ac
        inc     $09ae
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
        lda     #.loword(D_8AF84C)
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
        lda     #.loword(D_8AFBCC)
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
        lda     $09a2
        clc
        adc     #$0004
        sta     $09a2
        sta     $09a8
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
        lda     #.loword(D_8AFBDE)
        sta     $c0
        shorta
        lda     #^D_8AFBDE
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

D_8F9C5E:
        .incbin "assets/data/bank_8f/8f9c5e.bin", $0000, $004e
D_8F9CAC:
        .incbin "assets/data/bank_8f/8f9c5e.bin", $004e, $0010
D_8F9CBC:
        .incbin "assets/data/bank_8f/8f9c5e.bin", $005e, $0002
D_8F9CBE:
        .incbin "assets/data/bank_8f/8f9c5e.bin", $0060, $0002
D_8F9CC0:
        .incbin "assets/data/bank_8f/8f9c5e.bin", $0062, $0002
D_8F9CC2:
        .incbin "assets/data/bank_8f/8f9c5e.bin", $0064, $0014
D_8F9CD6:
        .incbin "assets/data/bank_8f/8f9c5e.bin", $0078, $0002
D_8F9CD8:
        .incbin "assets/data/bank_8f/8f9c5e.bin", $007a, $0002
D_8F9CDA:
        .incbin "assets/data/bank_8f/8f9c5e.bin", $007c, $0002
D_8F9CDC:
        .incbin "assets/data/bank_8f/8f9c5e.bin", $007e, $004c
D_8F9D28:
        .incbin "assets/data/bank_8f/8f9c5e.bin", $00ca, $008e
D_8F9DB6:
        .incbin "assets/data/bank_8f/8f9c5e.bin", $0158, $000b
D_8F9DC1:
        .incbin "assets/data/bank_8f/8f9c5e.bin", $0163, $000b
D_8F9DCC:
        .incbin "assets/data/bank_8f/8f9c5e.bin", $016e, $0019
D_8F9DE5:
        .incbin "assets/data/bank_8f/8f9c5e.bin", $0187
