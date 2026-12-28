; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: ranking.asm                                                          |
; |                                                                            |
; | description: high score screen (tentative)                                 |
; +----------------------------------------------------------------------------+

.segment "menu_code"

; ------------------------------------------------------------------------------

; [ L_8FEE91 ]  $8FEE91

L_8FEE91:
.a16
.i16
        lda     $04d6
        bne     @eee4
        lda     $0366
        clc
        adc     #$00f0
        asl     a
        asl     a
        asl     a
        and     #$07c0
        tax
        lda     #$0000
        tay
@eea8:
        sta     $7e2000,x
        inx
        inx
        iny
        cpy     #$0020
        bne     @eea8
        lda     $04de
        cmp     #$0010
        beq     @eee4
        asl     a
        asl     a
        tax
        lda     f:D_8FEE11,x
        cmp     $0366
        bne     @eee4
        lda     #$000a
        sta     $b0
        lda     $04de
        sta     $b2
        lda     f:D_8FEE13,x
        tax
        lda     $053a,x
        sta     $b4
        stz     $b6
        jsr     L_8F969E
        inc     $04de
@eee4:
        rts

; ------------------------------------------------------------------------------

; [ L_8FEEE5 ]  $8FEEE5

L_8FEEE5:
        ldx     $b0
        lda     $051a,x
        sta     $b0
        lda     #$0002
        sta     $b2
        stz     $b6
        lda     $b0
        and     #$0f00
        bne     @ef09
        dec     $c0
        dec     $c0
        lda     $b0
        and     #$00f0
        bne     @ef09
        dec     $c0
        dec     $c0
@ef09:
        jsr     L_8F970A
        rts

; ------------------------------------------------------------------------------

; [ L_8FEF0D ]  $8FEF0D

L_8FEF0D:
        lda     $b0
        sta     $04e2
        lda     $b4
        sta     $04e4
        lda     $c0
        sta     $04e6
        ldx     $04e2
        lda     $051a,x
        sta     $b0
        lda     #$0003
        sta     $b2
        lda     $04e4
        sta     $b4
        stz     $b6
        lda     $b0
        beq     @ef90
        and     #$f000
        bne     @ef59
        dec     $04e6
        dec     $04e6
        lda     $b0
        and     #$0f00
        bne     @ef59
        dec     $04e6
        dec     $04e6
        lda     $b0
        and     #$00f0
        bne     @ef59
        dec     $04e6
        dec     $04e6
@ef59:
        lda     $04e6
        sta     $c0
        jsr     L_8F970A
        inc     $04e2
        inc     $04e2
        lda     $04e6
        clc
        adc     #$0010
        sta     $04e6
        ldx     $04e2
        lda     $051a,x
        sta     $b0
        lda     #$0003
        sta     $b2
        lda     $04e4
        sta     $b4
        stz     $b6
        dec     $b6
        lda     $04e6
        sta     $c0
        jsr     L_8F970A
        rts
@ef90:
        inc     $04e2
        inc     $04e2
        lda     $04e6
        clc
        adc     #$0008
        sta     $04e6
        ldx     $04e2
        lda     $051a,x
        sta     $b0
        and     #$f000
        bne     @efcd
        dec     $04e6
        dec     $04e6
        lda     $b0
        and     #$0f00
        bne     @efcd
        dec     $04e6
        dec     $04e6
        lda     $b0
        and     #$00f0
        bne     @efcd
        dec     $04e6
        dec     $04e6
@efcd:
        lda     #$0003
        sta     $b2
        lda     $04e4
        sta     $b4
        stz     $b6
        lda     $04e6
        sta     $c0
        jsr     L_8F970A
        rts

; ------------------------------------------------------------------------------

; [ L_8FEFE2 ]  $8FEFE2

L_8FEFE2:
        lda     $b0
        sta     $04e2
        lda     $b4
        sta     $04e4
        lda     $c0
        sta     $04e6
        lda     #$0000
@eff4:
        pha
        ldx     $04e2
        lda     $051a,x
        sta     $b0
        lda     #$0001
        sta     $b2
        lda     $04e4
        sta     $b4
        stz     $b6
        lda     $04e6
        sta     $c0
        jsr     L_8F970A
        inc     $04e2
        inc     $04e2
        lda     $04e6
        clc
        adc     #$000c
        sta     $04e6
        pla
        inc     a
        cmp     #$0003
        bne     @eff4
        rts

; ------------------------------------------------------------------------------

; [ L_8FF029 ]  $8FF029

L_8FF029:
        lda     $b0
        sta     $04e2
        lda     $b4
        sta     $04e4
        lda     $c0
        sta     $04e6
        ldx     $04e2
        lda     $051a,x
        sta     $b0
        lda     #$0002
        sta     $b2
        lda     $04e4
        sta     $b4
        stz     $b6
        dec     $b6
        lda     $04e6
        sta     $c0
        jsr     L_8F970A
        inc     $04e2
        inc     $04e2
        lda     $04e6
        clc
        adc     #$000e
        sta     $04e6
        ldx     $04e2
        lda     $051a,x
        sta     $b0
        lda     #$0001
        sta     $b2
        lda     $04e4
        sta     $b4
        stz     $b6
        dec     $b6
        lda     $04e6
        sta     $c0
        jsr     L_8F970A
        rts

; ------------------------------------------------------------------------------

; [ L_8FF085 ]  $8FF085

L_8FF085:
        ldx     $b0
        lda     $051a,x
        sta     $b0
        lda     #$0003
        sta     $b2
        stz     $b6
        jsr     L_8F970A
        rts

; ------------------------------------------------------------------------------

; [ L_8FF097 ]  $8FF097

L_8FF097:
        lda     $04d6
        bne     @f0f7
        lda     $04e0
        cmp     #$0008
        beq     @f0f7
        asl     a
        asl     a
        asl     a
        tax
        lda     f:D_8FEE51,x
        cmp     $0366
        bne     @f0f7
        lda     f:D_8FEE53,x
        sta     $c0
        lda     f:D_8FEE55,x
        sta     $b2
        lda     f:D_8FEE57,x
        sta     $b0
        lda     $04e0
        asl     a
        tax
        lda     $053a,x
        sta     $b4
        lda     $b2
        bne     @f0d6
        jsr     L_8FEEE5
        bra     @f0f4
@f0d6:
        dec     a
        bne     @f0de
        jsr     L_8FEF0D
        bra     @f0f4
@f0de:
        dec     a
        bne     @f0e6
        jsr     L_8FEFE2
        bra     @f0f4
@f0e6:
        dec     a
        bne     @f0ee
        jsr     L_8FF029
        bra     @f0f4
@f0ee:
        dec     a
        bne     @f0f7
        jsr     L_8FF085
@f0f4:
        inc     $04e0
@f0f7:
        rts

; ------------------------------------------------------------------------------

; [ L_8FF0F8 ]  $8FF0F8

L_8FF0F8:
        lda     $0b40
        sta     $b0
        jsl     L_8F856F
        lda     $b2
        sta     $051a
        lda     $0b42
        sta     $051e
        lda     $0b44
        sta     $051c
        lda     $0b46
        sta     $0520
        sta     $b0
        jsl     L_8F85C4
        lda     $b2
        sta     $04e2
        lda     $0b48
        sta     $0522
        sta     $b0
        jsl     L_8F85C4
        lda     $b2
        sta     $04e4
        lda     $0b4a
        sta     $b0
        sta     $04e6
        jsl     L_8F856F
        lda     $b2
        sta     $0524
        lda     $04e2
        sta     $b0
        lda     $04e4
        sta     $b2
        lda     $04e6
        sta     $b4
        jsl     L_8F8626
        lda     $b2
        sta     $04e2
        jsl     L_8F856F
        lda     $b2
        sta     $0526
        lda     $04e2
        sta     $b0
        jsl     L_8F856F
        lda     $b2
        sta     $0528
        lda     $0b4c
        sta     $052a
        sta     $b0
        jsl     L_8F85C4
        lda     $b2
        sta     $04e2
        lda     $0b4e
        sta     $052c
        sta     $b0
        jsl     L_8F85C4
        lda     $b2
        sta     $04e4
        lda     $0b50
        sta     $b0
        sta     $04e6
        jsl     L_8F856F
        lda     $b2
        sta     $052e
        lda     $04e2
        sta     $b0
        lda     $04e4
        sta     $b2
        lda     $04e6
        sta     $b4
        jsl     L_8F8626
        lda     $b2
        sta     $04e2
        jsl     L_8F856F
        lda     $b2
        sta     $0530
        lda     $04e2
        sta     $b0
        jsl     L_8F856F
        lda     $b2
        sta     $0532
        lda     $0b52
        sta     $0534
        lda     $0b54
        sta     $0538
        lda     $0b56
        sta     $0536
        lda     #$2000
        sta     $053a
        sta     $053c
        sta     $053e
        sta     $0540
        sta     $0542
        sta     $0544
        sta     $0546
        sta     $0548
        sta     $054a
        lda     $0b58
        and     #$0001
        beq     @f217
        lda     #$2800
        sta     $053a
        sta     $053c
@f217:
        lda     $0b58
        and     #$0002
        beq     @f228
        lda     #$2800
        sta     $053e
        sta     $0540
@f228:
        lda     $0b58
        and     #$0004
        beq     @f239
        lda     #$2800
        sta     $0542
        sta     $0544
@f239:
        lda     $0b58
        and     #$0008
        beq     @f24a
        lda     #$2800
        sta     $0546
        sta     $0548
@f24a:
        rts

L_8FF24B:
        ldx     #$0020
@f24e:
        phx
        lda     #$0000
        sta     $b0
        lda     #$0100
        sta     $b2
        jsl     L_8F8410
        plx
        jsl     L_8584A5
        dex
        bne     @f24e
        stz     $0b58
        lda     #$0000
        sta     $b6
        stz     $b4
        stz     $b0
        jsl     QueueSound
        stz     $0370
        stz     $0372
        lda     $04e8
        sta     $b0
        rtl

; ------------------------------------------------------------------------------

; [ L_8FF281 ]  $8FF281

L_8FF281:
        jsr     L_8F9904
        jsr     L_8F97B2
        lda     #$ff18
        sta     $0366
        lda     #$0001
        sta     $04d6
        lda     #$003c
        sta     $04d8
        stz     $04da
        stz     $04dc
        stz     $04de
        stz     $04e0
        stz     $04e8
        jsr     L_8FF0F8
        jsl     L_8584A5
        lda     #$000f
        sta     wINIDISP
        bra     @f2cc
@f2b7:
        jsl     L_8584A5
        lda     wJoy1Press
        ora     wJoy2Press
        and     #$9080
        beq     @f2cc
        dec     $04e8
        jmp     L_8FF24B
@f2cc:
        ldx     $04dc
        lda     f:D_8FEE0F,x
        cmp     $0366
        bpl     @f2f4
        dec     $04d8
        bne     @f305
        lda     #$003c
        sta     $04d8
        inc     $04dc
        inc     $04dc
        lda     $04dc
        cmp     #$0002
        bne     @f2f4
        jmp     L_8FF24B
@f2f4:
        lda     $04d6
        bne     @f302
        lda     #$0001
        sta     $04d6
        inc     $0366
@f302:
        dec     $04d6
@f305:
        jsr     L_8FEE91
        jsr     L_8FF097
        inc     $04da
        lda     $04da
        and     #$0007
        bne     @f356
        lda     $04da
        and     #$0008
        beq     @f33b
        lda     #$0004
        sta     $b0
        lda     #$0010
        sta     $b2
        lda     #.loword(D_89FDDF)
        sta     $c0
        shorta
        lda     #^D_89FDDF
        sta     $c2
        longa
        jsl     L_8F81E4
        bra     @f356
@f33b:
        lda     #$0004
        sta     $b0
        lda     #$0010
        sta     $b2
        lda     #.loword(D_89FDEF)
        sta     $c0
        shorta
        lda     #^D_89FDEF
        sta     $c2
        longa
        jsl     L_8F81E4
@f356:
        jmp     @f2b7

; ------------------------------------------------------------------------------

; $8FF359-$8FFFFF (3239 bytes, trailing $ff padding is trimmed)

D_8FF359:
        .incbin "assets/data/bank_8f/8ff359.bin"
