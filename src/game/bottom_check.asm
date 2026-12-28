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
        lda     wHoldLossCheck,y
        bne     @notLost
        lda     wTwoBoards
        beq     @scanRows
        lda     wBallCount,y
        bne     @scanRows
        tya
        lsr     a
        inc     a
        eor     #$0003
        ora     wRoundResult
        sta     wRoundResult
@scanRows:
        ldx     #$000e
        lda     #$0000
        cpy     #$0000
        bne     @rightBoardLoop
@leftBoardLoop:
        ora     f:wBoard+$b0,x
        bne     @lost
        dex
        dex
        bpl     @leftBoardLoop
@notLost:
        plp
        rts
@lost:
        tya
        lsr     a
        inc     a
        ora     wRoundResult
        sta     wRoundResult
        plp
        rts
@rightBoardLoop:
        ora     f:wBoard+$1b0,x
        bne     @lost
        dex
        dex
        bpl     @rightBoardLoop
        plp
        rts
