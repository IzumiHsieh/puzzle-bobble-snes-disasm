; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: round_bonus.asm                                                      |
; |                                                                            |
; | description: boss / survival bonus messages                                |
; +----------------------------------------------------------------------------+

.segment "demo_code"

; ------------------------------------------------------------------------------

; [ ShowSpecialBonus ]  $8CF06A
; the bonus after round 100. it depends on the game level: 1000000 points for wDropSetting 5,
; 10000000 for 4, 50000000 for 2. only 500000 if any round was lost

ShowSpecialBonus:
        php
        phb
        shorta
        lda     #$80
        pha
        plb
        longai
        lda     #$ffff
        sta     wMessageActive
        sta     wHideBoardEffects
        lda     wDropSetting
        cmp     #$0005
        bne     @ifDropSettingIsNot5
        lda     #$0002
        bra     @join
@ifDropSettingIsNot5:
        cmp     #$0004
        bne     @ifAIsNot4
        lda     #$0001
        bra     @join
@ifAIsNot4:
        cmp     #$0002
        bne     @ifAIsNot2
        lda     #$0000
        bra     @join
@ifAIsNot2:
        lda     #$0003
@join:
        ldx     wPasswordValue
        beq     ShowBonusSign
        lda     #$0003

ShowBonusSign:
        pha
        clc
        adc     #$000d
        stz     $be
        ldy     #$0244
        jsl     DrawSignFar
        pla
        phk
        plb
        asl     a
        tay
        lda     .loword(SpecialBonusPoints),y
        pha
        pea     $0000
        jsl     AddScore
        pla
        pla
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; $8CF0CC-$8CF0D3 (8 bytes)

; high words (BCD) for signs 13 to 16
SpecialBonusPoints:
        .incbin "assets/data/bank_8c/8cf0cc.bin"

; ------------------------------------------------------------------------------

; [ ShowSurvivalBonus ]  $8CF0D4
; for an empty board in survival: 500000 points the first time, 1000000 the second time and
; 10000000 from then on

ShowSurvivalBonus:
        php
        phb
        shorta
        lda     #$80
        pha
        plb
        longai
        lda     #$ffff
        sta     wMessageActive
        sta     wHideBoardEffects
        lda     wSurvivalClears
        pha
        inc     a
        cmp     #$0002
        bcc     @skipIfCountBelow2
        lda     #$0002
@skipIfCountBelow2:
        sta     wSurvivalClears
        pla
        eor     #$0003
        jmp     ShowBonusSign
