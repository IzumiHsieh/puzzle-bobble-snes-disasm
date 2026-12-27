; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: decompress.asm                                                       |
; |                                                                            |
; | description: graphics decompression, 32/16 divide                          |
; +----------------------------------------------------------------------------+

.segment "menu_code"

; ------------------------------------------------------------------------------

; [ L_8F8EBF ]  $8F8EBF

L_8F8EBF:
.i16
        ldy     #$0000
        lda     [$c0],y
        sta     $be
        iny
        iny
@8ec8:
        lda     [$c0],y
        sta     $b2
        iny
        iny
        lda     [$c0],y
        sta     $b4
        iny
        iny
        shorta
        lda     [$c0],y
        sta     $b6
        iny
        lda     $b2
        jsr     L_8F8EFC
        lda     $b3
        jsr     L_8F8EFC
        lda     $b4
        jsr     L_8F8EFC
        lda     $b5
        jsr     L_8F8EFC
        longa
        dec     $be
        bne     @8ec8
        tya
        clc
        adc     $c0
        sta     $c0
        rtl

; ------------------------------------------------------------------------------

; [ L_8F8EFC ]  $8F8EFC

L_8F8EFC:
.a8
        sta     $b8
        lda     #$80
@8f00:
        pha
        bit     $b8
        beq     @8f09
        lda     $b6
        bra     @8f0c
@8f09:
        lda     [$c0],y
        iny
@8f0c:
        sta     [$c4]
        ldx     $c4
        inx
        stx     $c4
        pla
        lsr     a
        bne     @8f00
        rts

; ------------------------------------------------------------------------------

; [ L_8F8F18 ]  $8F8F18

L_8F8F18:
.a16
        lda     #$0010
        sta     $b6
        stz     $b4
        lda     #$0000
@8f22:
        asl     $b4
        asl     $b0
        rol     a
        sec
        sbc     $b2
        bcs     @8f30
        adc     $b2
        bra     @8f32
@8f30:
        inc     $b4
@8f32:
        dec     $b6
        bne     @8f22
        sta     $b0
        rtl
