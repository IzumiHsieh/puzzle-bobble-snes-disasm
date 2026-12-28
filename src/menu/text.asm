; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: text.asm                                                             |
; |                                                                            |
; | description: text and digit drawing, menu backgrounds                      |
; +----------------------------------------------------------------------------+

.segment "menu_code"

; ------------------------------------------------------------------------------

; [ L_8F969E ]  $8F969E

; $b0 group, $b2 message, $b6 variant
DrawMessage:
L_8F969E:
.a16
.i16
        lda     $b0
        asl     a
        tax
        lda     f:D_8F9678,x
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
        adc     #.loword(D_89E8C1)
        sta     $c0
        lda     #^D_89E8C1
        sta     $c2
        jsl     L_8F830B
        rts

; ------------------------------------------------------------------------------

; [ L_8F96E7 ]  $8F96E7

; $b0 character code, $c0 position
DrawGlyph:
L_8F96E7:
        lda     $c0
        sta     $c4
        lda     $b0
        asl     a
        tax
        lda     f:D_8F9304,x
        clc
        adc     #.loword(D_89E8C1)
        sta     $c0
        lda     #^D_89E8C1
        sta     $c2
        lda     #$0002
        sta     $b0
        sta     $b2
        jsl     L_8F830B
        rts

; ------------------------------------------------------------------------------

; [ L_8F970A ]  $8F970A

; four bits per digit
DrawNumber:
L_8F970A:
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
        lda     f:D_8F92F0,x
        clc
        adc     #.loword(D_89E8C1)
        sta     $c0
        lda     #^D_89E8C1
        sta     $c2
        lda     #$0002
        sta     $b0
        sta     $b2
        lda     $ba
        sta     $b4
        jsl     L_8F830B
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

; [ L_8F9780 ]  $8F9780

L_8F9780:
        lda     $c0
        sta     $c4
        lda     $b0
        asl     a
        tax
        lda     f:D_8F968E,x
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
        jsl     L_8F82A7
        rts

; ------------------------------------------------------------------------------

; [ L_8F97B2 ]  $8F97B2

L_8F97B2:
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
        lda     #.loword(D_89CA89)
        sta     $c0
        shorta
        lda     #^D_89CA89
        sta     $c2
        longa
        lda     $05ea
        sta     $c4
        jsl     L_8F8206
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

D_8F9813:
        .incbin "assets/data/bank_8f/8f9813.bin", $0000, $0040
D_8F9853:
        .incbin "assets/data/bank_8f/8f9813.bin", $0040, $0010
D_8F9863:
        .incbin "assets/data/bank_8f/8f9813.bin", $0050, $0018
D_8F987B:
        .incbin "assets/data/bank_8f/8f9813.bin", $0068

; ------------------------------------------------------------------------------

; [ L_8F9893 ]  $8F9893

L_8F9893:
.a16
        lda     #$008d
        sta     $c2
        lda     #$008f
        sta     $ca
        lda     $b0
        asl     a
        tax
        lda     f:D_8F987B,x
        clc
        adc     #$d7e8
        sta     $c0
        lda     f:D_8F9863,x
        sta     $c8
        lda     $b2
        asl     a
        tay
        lda     [$c8],y
        clc
        adc     #$c7e8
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
        lda     f:D_8F9853,x
        sta     $c4
        lda     #$0010
        sta     $b0
        jsl     L_8F81E4
        lda     $c8
        sta     $c0
        lda     #$008d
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
        jsl     L_8F82A7
        rts

; ------------------------------------------------------------------------------

; [ L_8F9904 ]  $8F9904

L_8F9904:
        jsl     L_8F8000
        shorta
        lda     #$11
        sta     hBG12NBA
        lda     #$00
        sta     hBG34NBA
        longa
        lda     #$aaaa
        sta     $b0
        jsl     L_8F80A6
        lda     #$001f
        sta     hTM
        lda     #$0001
        stz     $036e
        sta     $0370
        sta     $0372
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
        jsl     L_8F818F
        lda     #$0004
        sta     $b0
        lda     #$0040
        sta     $b2
        lda     #.loword(D_89CAA9)
        sta     $c0
        shorta
        lda     #^D_89CAA9
        sta     $c2
        longa
        jsl     L_8F81E4
        lda     #.loword(D_8E8000)
        sta     $c0
        stz     $c4
        lda     #$0006
        sta     $b0
        shorta
        lda     #^D_8E8000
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
        jsl     L_8F818F
        lda     #.loword(D_8D8000)
        sta     $c0
        stz     $c4
        lda     #$02c6
        sta     $b0
        shorta
        lda     #^D_8D8000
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
        jsl     L_8F818F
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
        jsl     L_8F818F
        lda     #$0010
        sta     $b0
        lda     #$0140
        sta     $b2
        lda     #.loword(D_8DF488)
        sta     $c0
        shorta
        lda     #^D_8DF488
        sta     $c2
        longa
        jsl     L_8F81E4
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
        jsl     L_8F818F
        lda     #$000c
        sta     $b0
        lda     #$0000
        sta     $b2
        lda     #.loword(D_89FDDF)
        sta     $c0
        shorta
        lda     #^D_89FDDF
        sta     $c2
        longa
        jsl     L_8F81E4
        lda     #$0202
        sta     wOamHiBuf
        rts
