; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: random_rows.asm                                                      |
; |                                                                            |
; | description: random starting rows for 2P                                   |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; [ FillRandomRowsFar ]  $80D86E

FillRandomRowsFar:
        php

; ------------------------------------------------------------------------------

; [ FillRandomRows ]  $80D86F
; uses fixed-mask roll; $0824 selects one or two boards

FillRandomRows:
        phb

FillRandomRowsEntry2:
        phk
        plb
        longai
        ldy     #$0025
        jsl     InitDemoBoards
@cellLoop:
        jsr     PlaceRandomCell
        dey
        bmi     @done
        jsr     PlaceRandomCell
        dey
        bpl     @cellLoop
@done:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ PlaceRandomCell ]  $80D88A
; puts a random ball in cell number Y, for both players if there are two boards (the board
; of player 2 is drawn mirrored)

PlaceRandomCell:
        lda     wTwoBoards
        bne     @twoBoards
        jmp     @oneBoard
@twoBoards:
        jsl     RollColorFixedMask
        sta     $b4
        sta     $b6
        jsl     NextDemoCell
        inc     wBallCount
        inc     wBallCount+2
        tya
        asl     a
        tax
        phx
        phx
        phx
        lda     .loword(LevelCellOffset),x
        tax
        lda     $b4
        sta     f:wBoard,x
        plx
        lda     .loword(LevelCellOffset2),x
        tax
        lda     $b6
        sta     f:wBoard,x
        plx
        stz     wPlayer
        lda     .loword(LevelCellX),x
        sta     $b0
        lda     .loword(LevelCellY),x
        sta     $b2
        phy
        pei     ($b6)
        jsl     RedrawCell
        pla
        sta     $b4
        phb
        jsl     SendCell
        plb
        ply
        plx
        lda     #$0002
        sta     wPlayer
        lda     #$0054
        sec
        sbc     .loword(LevelCellX),x
        sta     $b0
        lda     .loword(LevelCellY),x
        sta     $b2
        phy
        jsl     RedrawCell
        phb
        jsl     SendCell
        plb
        ply
        rts
@oneBoard:
        jsl     RollColorFixedMask
        sta     $b4
        ldx     wPlayer
        inc     wBallCount,x
        tya
        asl     a
        tax
        phx
        lda     wPlayer
        lsr     a
        xba
        ora     .loword(LevelCellOffset),x
        tax
        lda     $b4
        sta     f:wBoard,x
        plx
        lda     .loword(LevelCellX),x
        sta     $b0
        lda     .loword(LevelCellY),x
        sta     $b2
        phy
        jsl     RedrawCell
        phb
        jsl     SendCell
        plb
        ply
        rts

; ------------------------------------------------------------------------------

; $80D937-$80DBCE (664 bytes)

; position of each of the 83 cells of a level in the picture (x, y), and its offset in the
; board of player 1 and, mirrored, in that of player 2
LevelCellX:
        .incbin "assets/data/bank_80/80d937.bin", $0000, $00a6
LevelCellY:
        .incbin "assets/data/bank_80/80d937.bin", $00a6, $00a6
LevelCellOffset:
        .incbin "assets/data/bank_80/80d937.bin", $014c, $00a6
LevelCellOffset2:
        .incbin "assets/data/bank_80/80d937.bin", $01f2
