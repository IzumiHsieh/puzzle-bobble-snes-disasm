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

; multiples of 12, for columns and rows
CellPositions:
        .incbin "assets/data/bank_80/80a836.bin"

; ------------------------------------------------------------------------------

; [ GetCellPositionFar ]  $80A856

GetCellPositionFar:
        jsr     GetCellPosition
        rtl

; ------------------------------------------------------------------------------

; [ GetCellPosition ]  $80A85A
; position of cell $b4 in the picture of the board: x in $b0, y in $b2. cells are 12 pixels
; apart, and every other row is 6 to the right. Y = player

GetCellPosition:
.a16
        lda     $b4
        and     #$00f0
        lsr     a
        lsr     a
        lsr     a
        tax
        lda     f:CellPositions,x
        sta     $b2
        lda     $b4
        and     #$000e
        tax
        lda     f:CellPositions,x
        sta     $b0
        lda     $b4
        and     #$0010
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        eor     wRowParity,y
        lsr     a
        bcc     @addColumn
        lda     #$0006
        clc
@addColumn:
        adc     $b0
        sta     $b0
        rts

; ------------------------------------------------------------------------------

; [ CountBits ]  $80A88D
; number of bits set in the low byte of A

CountBits:
.i16
        phy
        ldy     #$0000
        lsr     a
        bcc     @bit1
        iny
@bit1:
        lsr     a
        bcc     @bit2
        iny
@bit2:
        lsr     a
        bcc     @bit3
        iny
@bit3:
        lsr     a
        bcc     @bit4
        iny
@bit4:
        lsr     a
        bcc     @bit5
        iny
@bit5:
        lsr     a
        bcc     @bit6
        iny
@bit6:
        lsr     a
        bcc     @bit7
        iny
@bit7:
        lsr     a
        bcc     @counted
        iny
@counted:
        tya
        ply
        rts
