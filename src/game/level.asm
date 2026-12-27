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
        beq     @d789
        jmp     L_80D870
@d789:
        lda     wSurvival
        beq     @d791
        jmp     L_80D870
@d791:
        lda     #$81
        pha
        plb
        lda     f:wDemoMode
        dec     a
        beq     @d7a9
        lda     f:wBossFlag
        beq     @d7a6
        lda     #$01
        bra     @d7a9
@d7a6:
        lda     $b0
        inc     a
@d7a9:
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
        beq     @d7e4
        jsr     LevelCellValue
        sta     $b4
        jsr     L_80D816
@d7e4:
        lda     $01,s
        inc     a
        inc     a
        sta     $01,s
        lda     $03,s
        dec     a
        beq     @d811
        sta     $03,s
        lda     a:$0001,y
        and     #$000f
        beq     @d801
        jsr     LevelCellValue
        sta     $b4
        jsr     L_80D816
@d801:
        lda     $01,s
        inc     a
        inc     a
        sta     $01,s
        lda     $03,s
        dec     a
        beq     @d811
        sta     $03,s
        iny
        bra     LoadLevel_Cells
@d811:
        pla
        pla
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_80D816 ]  $80D816

L_80D816:
        ldx     wPlayer
        inc     wBallCount,x
        lda     $03,s
        tax
        phx
        lda     wPlayer
        lsr     a
        xba
        ora     f:D_80DA83,x
        tax
        lda     $b4
        sta     f:wBoard,x              ; write level cell to board
        plx
        lda     f:D_80D937,x
        sta     $b0
        lda     f:D_80D9DD,x
        sta     $b2
        phy
        jsl     RedrawCell
        phb
        jsl     L_808622
        plb
        ply
        rts

; ------------------------------------------------------------------------------

; [ LevelCellValue ]  $80D84A
; nibble 9: advance RNG and roll from the level mask

LevelCellValue:
        cmp     #$0009
        bcc     @d859
        bne     @d85a
        jsl     RngNext
        jsl     RollColor
@d859:
        rts
@d85a:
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
