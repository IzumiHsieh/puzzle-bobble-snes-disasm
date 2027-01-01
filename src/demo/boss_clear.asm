; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: boss_clear.asm                                                       |
; |                                                                            |
; | description: boss defeat: board clear and palette fade                     |
; +----------------------------------------------------------------------------+

.segment "demo_code"

; ------------------------------------------------------------------------------

; [ BossClearUpdate ]  $8CF98A
; one frame of clearing the board after Super Drunk is beaten
; (State16_BossCheck in player_state.asm).

BossClearUpdate:
        php
        phb
        phk
        plb
        longai
        lda     wBossClearPhase
        beq     @ifVar0aa0Zero
        dec     a
        beq     @ifCountZero
        bra     @return
@ifCountZero:
        jsr     BossClearFinish
        bra     @return
@ifVar0aa0Zero:
        jsr     BossClearStep
@return:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ BossClearStep ]  $8CF9A5
; pops one of the 16 bubbles around him per frame (BossClearCells). after the last one it
; calls FindFloating, because whatever hung from them must fall. the only other caller is
; State05_MarkFloating (player_state.asm)

BossClearStep:
        lda     wBossClearPos
        bpl     @ifVar0a9aPositive
        inc     wBossClearPhase
        lda     #$00de
        sta     wBossClearPos
        jsl     FindFloating
        bra     @return
@ifVar0a9aPositive:
        asl     a
        tax
        lda     wPlayer
        tay
        lsr     a
        xba
        ora     .loword(BossClearCells),x
        bmi     @skipIfPlayerNegative
        tax
        lda     #$0000
        sta     f:wBoard,x
        stx     $b4
        jsl     GetCellPositionFar
        lda     #$0001
        sta     $b4
        jsl     SpawnPop
        stz     $b4
        jsl     RedrawCell
        lda     wBossClearPos
        inc     a
@skipIfPlayerNegative:
        sta     wBossClearPos
@return:
        rts

; ------------------------------------------------------------------------------

; $8CF9EB-$8CFA0C (34 bytes)

; offsets in the board of the 16 bubbles around him: the row below from the middle outwards, then
; both sides from the bottom up
BossClearCells:
        .incbin "assets/data/bank_8c/8cf9eb.bin"

; ------------------------------------------------------------------------------

; [ BossClearFinish ]  $8CFA0D
; drops one marked ball per frame, from the bottom up

BossClearFinish:
.a16
        lda     wPlayer
        lsr     a
        xba
        ora     wBossClearPos
        tax
@join:
        lda     f:wBoardVisited,x
        beq     @ifBoardVisitedZero
        phx
        pha
        lda     #$0000
        sta     f:wBoard,x
        stx     $b4
        jsl     GetCellPositionFar
        pla
        sta     $b4
        jsl     SpawnFallingBall
        stz     $b4
        jsl     RedrawCell
        plx
        txa
        and     #$00fe
        beq     @ifXNoBits00FE
        dec     a
        dec     a
        sta     wBossClearPos
        rts
@ifBoardVisitedZero:
        txa
        and     #$00fe
        beq     @ifXNoBits00FE
        dex
        dex
        bra     @join
@ifXNoBits00FE:
        inc     wBossClearPhase
        rts

; ------------------------------------------------------------------------------

; [ UpdateWhiteFade ]  $8CFA53
; fades all colors to white in 32 steps, then from white to black in 32 more

UpdateWhiteFade:
        phb
        phk
        plb
        lda     wWhiteFade
        cmp     #$0021
        bcc     @ifVar0a98Below33
        cmp     #$0041
        bcc     @ifABelow65
        plb
        rtl
@ifVar0a98Below33:
.i16
        ldx     #$01fe
@countLoop:
        lda     wPalBuf,x
        jsr     LightenColor
        sta     wPalBuf,x
        dex
        dex
        bpl     @countLoop
        bra     @skipIfCountNegative
@ifABelow65:
        ldx     #$01fe
        lda     wPalBuf,x
        jsr     DarkenColor
@countLoop2:
        sta     wPalBuf,x
        dex
        dex
        bpl     @countLoop2
@skipIfCountNegative:
        inc     wWhiteFade
        plb
        rtl

; ------------------------------------------------------------------------------

; [ LightenColor ]  $8CFA8C
; color A one step closer to white

LightenColor:
        pha
        pha
        and     #$7c00
        clc
        adc     #$0400
        cmp     #$7c00
        bcc     @skipIfABelowx7C00
        lda     #$7c00
@skipIfABelowx7C00:
        sta     $b0
        pla
        and     #$03e0
        clc
        adc     #$0020
        cmp     #$03e0
        bcc     @skipIfABelowx3E0
        lda     #$03e0
@skipIfABelowx3E0:
        tsb     $b0
        pla
        and     #$001f
        clc
        adc     #$0001
        cmp     #$001f
        bcc     @skipIfABelow31
        lda     #$001f
@skipIfABelow31:
        tsb     $b0
        lda     $b0
        rts

; ------------------------------------------------------------------------------

; [ DarkenColor ]  $8CFAC6
; color A one step closer to black

DarkenColor:
        pha
        pha
        and     #$7c00
        sec
        sbc     #$0400
        bcs     @skipIfACarrySet
        lda     #$0000
@skipIfACarrySet:
        sta     $b0
        pla
        and     #$03e0
        sec
        sbc     #$0020
        bcs     @skipIfACarrySet2
        lda     #$0000
@skipIfACarrySet2:
        tsb     $b0
        pla
        and     #$001f
        dec     a
        bpl     @skipIfCountPositive
        inc     a
@skipIfCountPositive:
        ora     $b0
        rts

; ------------------------------------------------------------------------------

; [ LoadStageSpritePal ]  $8CFAF0
; loads a color set for the round into sprite palettes 6 and 7, in normal one-board
; play. not called by anything

LoadStageSpritePal:
.a16
.i16
        php
        phb
        phk
        plb
        lda     wTwoBoards
        ora     wSurvival
        bne     @return
        lda     wStage
        dec     a
        tay
        lda     StageSpritePalTbl,y
        and     #$00ff
        asl     a
        asl     a
        asl     a
        asl     a
        asl     a
        beq     @return
        dec     a
        dec     a
        tax
        ldy     #$001e
@countLoop:
        lda     f:UnusedStagePals,x
        sta     wPalBuf+$1c0,y
        sta     wPalBuf+$1e0,y
        dex
        dex
        dey
        dey
        bpl     @countLoop
@return:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; $8CFB27-$8CFB94 (110 bytes)
; color set of each round: 0 = none, 1 or 3

StageSpritePalTbl:
        .incbin "assets/data/bank_8c/8cfaf0.bin", $0037
