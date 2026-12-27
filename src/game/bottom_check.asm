; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: bottom_check.asm                                                     |
; |                                                                            |
; | description: detects balls below the limit line, sets the round result     |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; [ CheckBoardLost ]  $80C054

; $0994 (wRoundResult) marks a LOSS (ball below the limit), not a clear
CheckBoardLost:
        php
        longai
        ldy     wPlayer
        lda     $084e,y
        bne     @c08a
        lda     wTwoBoards
        beq     @c075
        lda     wBallCount,y
        bne     @c075
        tya
        lsr     a
        inc     a
        eor     #$0003
        ora     wRoundResult
        sta     wRoundResult
@c075:
        ldx     #$000e
        lda     #$0000
        cpy     #$0000
        bne     @c097
@c080:
        ora     f:wBoard+$b0,x
        bne     @c08c
        dex
        dex
        bpl     @c080
@c08a:
        plp
        rts
@c08c:
        tya
        lsr     a
        inc     a
        ora     wRoundResult
        sta     wRoundResult
        plp
        rts
@c097:
        ora     f:wBoard+$1b0,x
        bne     @c08c
        dex
        dex
        bpl     @c097
        plp
        rts
