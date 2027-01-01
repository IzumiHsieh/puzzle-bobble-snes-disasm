; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: decompress.asm                                                       |
; |                                                                            |
; | description: graphics decompression, 32/16 divide                          |
; +----------------------------------------------------------------------------+

.segment "menu_code"

; ------------------------------------------------------------------------------

; [ DecompressGfx ]  $8F8EBF

; unpack graphics from [$c0] to [$c4] (24-bit pointers), then advance $c0
; past the stream. format: a word with the block count, then for each block
; 4 mask bytes, 1 fill byte and literals. mask bits, msb first: 1 = fill byte,
; 0 = next literal. one block = 32 bytes = one 4bpp tile
DecompressGfx:
.i16
        ldy     #$0000
        lda     [$c0],y
        sta     $be
        iny
        iny
@countLoop:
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
        jsr     DecompressByte
        lda     $b3
        jsr     DecompressByte
        lda     $b4
        jsr     DecompressByte
        lda     $b5
        jsr     DecompressByte
        longa
        dec     $be
        bne     @countLoop
        tya
        clc
        adc     $c0
        sta     $c0
        rtl

; ------------------------------------------------------------------------------

; [ DecompressByte ]  $8F8EFC

DecompressByte:
.a8
        sta     $b8
        lda     #$80
@loop:
        pha
        bit     $b8
        beq     @ifTmpB8NoMaskTmpB8
        lda     $b6
        bra     @join
@ifTmpB8NoMaskTmpB8:
        lda     [$c0],y
        iny
@join:
        sta     [$c4]
        ldx     $c4
        inx
        stx     $c4
        pla
        lsr     a
        bne     @loop
        rts

; ------------------------------------------------------------------------------

; [ Divide ]  $8F8F18
; $b0 / $b2 (up to $8000): quotient in $b4, remainder in $b0

Divide:
.a16
        lda     #$0010
        sta     $b6
        stz     $b4
        lda     #$0000
@countLoop:
        asl     $b4
        asl     $b0
        rol     a
        sec
        sbc     $b2
        bcs     @ifACarrySet
        adc     $b2
        bra     @join
@ifACarrySet:
        inc     $b4
@join:
        dec     $b6
        bne     @countLoop
        sta     $b0
        rtl
