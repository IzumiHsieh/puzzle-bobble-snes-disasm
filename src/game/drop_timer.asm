; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: drop_timer.asm                                                       |
; |                                                                            |
; | description: shots between ceiling drops, gauge adjustments                |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; [ L_80AAE0 ]  $80AAE0

L_80AAE0:
        lda     wTwoBoards
        beq     ReloadDropCountdown
        lda     wCpuLevel
        ora     wCpuLevel+2
        beq     @twoHumans
        dec     a
        asl     a
        phx
        tax
        lda     f:D_80ABA1,x
        plx
        adc     wColorCountBonus,y
        sta     wDropCountdown,y
        rts
@twoHumans:
        lda     wHandicap,y
        dec     a
        asl     a
        phx
        tax
        lda     f:D_80AB97,x
        plx
        adc     wColorCountBonus,y
        sta     wDropCountdown,y
        rts

; ------------------------------------------------------------------------------

; [ ReloadDropCountdown ]  $80AB10
; $08D2 = $08B2 + $0B38 normally, $08B2 + $0A46 in survival
; on a ceiling drop this runs before the board scan, so $08B2 is still the color
; count from before the shot that caused the drop

ReloadDropCountdown:
        lda     wSurvival
        bne     @survival
        lda     wColorCountBonus,y
        clc
        adc     wDropSetting
        sta     wDropCountdown,y
        rts
@survival:
        lda     wColorCountBonus,y
        clc
        adc     wSurvivalDropShots      ; survival: added to the color count
        sta     wDropCountdown,y
        rts

; ------------------------------------------------------------------------------

; [ L_80AB2B ]  $80AB2B

L_80AB2B:
.a16
        lda     wTwoBoards
        eor     #$0002
        ora     wCpuLevel
        ora     wCpuLevel+2
        beq     @twoHumans
        lda     wAttackNew,y
        sec
        sbc     #$0006
        sta     wAttackNew,y
        rts
@twoHumans:
        lda     wDemoMode
        beq     @notDemo
        lda     #$0003
        bra     @haveIndex
@notDemo:
        lda     wHandicap,y
@haveIndex:
        dec     a
        asl     a
        phx
        tax
        sec
        lda     wAttackNew,y
        sbc     f:D_80ABB5,x
        sta     wAttackNew,y
        plx
        rts

; ------------------------------------------------------------------------------

; [ L_80AB62 ]  $80AB62

L_80AB62:
        lda     wTwoBoards
        beq     @versus
        lda     wCpuLevel
        ora     wCpuLevel+2
        bne     @versus
        lda     wDemoMode
        beq     @notDemo
        lda     #$0003
        bra     @haveIndex
@notDemo:
        lda     wHandicap,y
@haveIndex:
        dec     a
        asl     a
        phx
        tax
        clc
        lda     wAttackNew,y
        adc     f:D_80ABBF,x
        sta     wAttackNew,y
        plx
        rts
@versus:
        lda     wAttackNew,y
        inc     a
        inc     a
        inc     a
        sta     wAttackNew,y
        rts

; ------------------------------------------------------------------------------

; $80AB97-$80ABC8 (50 bytes)

D_80AB97:
        .incbin "assets/data/bank_80/80ab97.bin", $0000, $000a
D_80ABA1:
        .incbin "assets/data/bank_80/80ab97.bin", $000a, $0014
D_80ABB5:
        .incbin "assets/data/bank_80/80ab97.bin", $001e, $000a
D_80ABBF:
        .incbin "assets/data/bank_80/80ab97.bin", $0028
