; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: level.asm                                                            |
; |                                                                            |
; | description: level data loader                                             |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; [ LoadLevel ]  $80D77D
; level data: $81:8200 + $23*level; byte 0 = color mask, then one nibble per cell

LoadLevel:
        php
        phb
        shorta
        lda     wTwoBoards
        beq     @notTwoBoards
        jmp     FillRandomRowsEntry2
@notTwoBoards:
        lda     wSurvival
        beq     @fixedLevel
        jmp     FillRandomRowsEntry2
@fixedLevel:
        lda     #$81
        pha
        plb
        lda     f:wDemoMode
        dec     a
        beq     @haveLevelIndex
        lda     f:wBossFlag
        beq     @normalRound
        lda     #$01
        bra     @haveLevelIndex
@normalRound:
        lda     $b0
        inc     a
@haveLevelIndex:
        sta     hWRMPYA
        lda     #$23
        sta     hWRMPYB
        longai
        lda     wPlayer
        tax
        clc
        lda     #.loword(LevelData)
        adc     hRDMPYL
        tay
        lda     a:$0000,y
        and     #$00ff
        sta     wColorMask,x            ; level mask -> $08AE (used for the random cells)
        lda     #$0044
        pha
        lda     #$0000
        pha

; ------------------------------------------------------------------------------

; [ LoadLevel_Cells ]  $80D7D0
; nibble: 0 empty, 1-8 color, 9 random, A+ special (table $D866)

LoadLevel_Cells:
        lda     a:$0001,y
        and     #$00f0
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        beq     @skipFirstNibble
        jsr     LevelCellValue
        sta     $b4
        jsr     PlaceLevelCell
@skipFirstNibble:
        lda     $01,s
        inc     a
        inc     a
        sta     $01,s
        lda     $03,s
        dec     a
        beq     @done
        sta     $03,s
        lda     a:$0001,y
        and     #$000f
        beq     @skipSecondNibble
        jsr     LevelCellValue
        sta     $b4
        jsr     PlaceLevelCell
@skipSecondNibble:
        lda     $01,s
        inc     a
        inc     a
        sta     $01,s
        lda     $03,s
        dec     a
        beq     @done
        sta     $03,s
        iny
        bra     LoadLevel_Cells
@done:
        pla
        pla
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ PlaceLevelCell ]  $80D816
; puts ball $b4 in the next cell of the level and draws it

PlaceLevelCell:
        ldx     wPlayer
        inc     wBallCount,x
        lda     $03,s
        tax
        phx
        lda     wPlayer
        lsr     a
        xba
        ora     f:LevelCellOffset,x
        tax
        lda     $b4
        sta     f:wBoard,x              ; write level cell to board
        plx
        lda     f:LevelCellX,x
        sta     $b0
        lda     f:LevelCellY,x
        sta     $b2
        phy
        jsl     RedrawCell
        phb
        jsl     SendCell
        plb
        ply
        rts

; ------------------------------------------------------------------------------

; [ LevelCellValue ]  $80D84A
; nibble 9: advance RNG and roll from the level mask

LevelCellValue:
        cmp     #$0009
        bcc     @done
        bne     @special
        jsl     RngNext
        jsl     RollColor
@done:
        rts
@special:
        sbc     #$000a
        phx
        asl     a
        tax
        lda     f:SpecialCellTbl,x
        plx
        rts

; ------------------------------------------------------------------------------

; $80D866-$80D86D (8 bytes)

SpecialCellTbl:
        .incbin "assets/data/bank_80/80d866.bin"
