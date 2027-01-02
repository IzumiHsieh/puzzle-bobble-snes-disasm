; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: arrow_colors.asm                                                     |
; |                                                                            |
; | description: colors of the arrow and the lever for each background. not in |
; | the original game, and only here if arrow_colors.txt asks for it           |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

.if ArrowByBackground

; [ LoadArrowColors ]
; puts the colors for background $b0 in sprite palette 4. two boards use the normal ones, which
; come after those of the 16 backgrounds: $b0 is 1 or 2 there, for other backgrounds

LoadArrowColors:
.a16
.i16
        lda     wTwoBoards
        beq     @oneBoard
        lda     #16
        bra     @join
@oneBoard:
        lda     $b0
@join:
        asl     a
        asl     a
        asl     a
        asl     a
        asl     a
        tax
        ldy     #$0000
@countLoop:
        lda     f:ArrowColors,x
        sta     wPalBuf+$180,y
        inx
        inx
        iny
        iny
        cpy     #$0020
        bne     @countLoop
        rts

.endif
