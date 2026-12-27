; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: cell_pos.asm                                                         |
; |                                                                            |
; | description: board cell to screen position                                 |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; $80A836-$80A855 (32 bytes)

D_80A836:
        .incbin "assets/data/bank_80/80a836.bin"

; ------------------------------------------------------------------------------

; [ L_80A856 ]  $80A856

L_80A856:
        jsr     L_80A85A
        rtl

; ------------------------------------------------------------------------------

; [ L_80A85A ]  $80A85A

L_80A85A:
.a16
        lda     $b4
        and     #$00f0
        lsr     a
        lsr     a
        lsr     a
        tax
        lda     f:D_80A836,x
        sta     $b2
        lda     $b4
        and     #$000e
        tax
        lda     f:D_80A836,x
        sta     $b0
        lda     $b4
        and     #$0010
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        eor     wRowParity,y
        lsr     a
        bcc     @a888
        lda     #$0006
        clc
@a888:
        adc     $b0
        sta     $b0
        rts

; ------------------------------------------------------------------------------

; [ L_80A88D ]  $80A88D

L_80A88D:
.i16
        phy
        ldy     #$0000
        lsr     a
        bcc     @a895
        iny
@a895:
        lsr     a
        bcc     @a899
        iny
@a899:
        lsr     a
        bcc     @a89d
        iny
@a89d:
        lsr     a
        bcc     @a8a1
        iny
@a8a1:
        lsr     a
        bcc     @a8a5
        iny
@a8a5:
        lsr     a
        bcc     @a8a9
        iny
@a8a9:
        lsr     a
        bcc     @a8ad
        iny
@a8ad:
        lsr     a
        bcc     @a8b1
        iny
@a8b1:
        tya
        ply
        rts
