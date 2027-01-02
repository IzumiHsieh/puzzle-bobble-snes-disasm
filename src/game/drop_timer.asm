; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: drop_timer.asm                                                       |
; |                                                                            |
; | description: shots between ceiling drops, gauge adjustments                |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; [ SetDropCountdown ]  $80AAE0
; shots until the ceiling drops: the number of colors plus the level of the game, or in a match
; plus a number for the handicap or the computer opponent

SetDropCountdown:
        lda     wTwoBoards
        beq     ReloadDropCountdown
        lda     wCpuLevel
        ora     wCpuLevel+2
        beq     @twoHumans
        dec     a
        asl     a
        phx
        tax
        lda     f:DropCountByLevel,x
        plx
        adc     wColorCountBonus,y
        sta     wDropCountdown,y
        rts
@twoHumans:
        lda     wHandicap,y             ; bug: 0 in the demo with two players, see
                                        ; docs/glitches/small-bugs.md
        dec     a
        asl     a
        phx
        tax
        lda     f:DropCountByHandicap,x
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

; [ TakePopAttackCost ]  $80AB2B
; takes the cost off the attack from popping bubbles (2 for each), so that a group of 3 sends
; nothing. the cost is lower for handicap 1 and 2. wAttackNew counts half balls

TakePopAttackCost:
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
        sbc     f:PopAttackCost,x
        sta     wAttackNew,y
        plx
        rts

; ------------------------------------------------------------------------------

; [ AddFallAttack ]  $80AB62
; adds the attack for one bubble that falls. the most for handicap 1

AddFallAttack:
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
        adc     f:FallAttackGain,x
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

; for handicap 1 to 5
DropCountByHandicap:
        .incbin "assets/data/bank_80/80ab97.bin", $0000, $000a
; for computer opponent 1 to 10
DropCountByLevel:
        .incbin "assets/data/bank_80/80ab97.bin", $000a, $0014
; for handicap 1 to 5, in half balls. 6 against the computer
PopAttackCost:
        .incbin "assets/data/bank_80/80ab97.bin", $001e, $000a
; for handicap 1 to 5, in half balls. 3 against the computer
FallAttackGain:
        .incbin "assets/data/bank_80/80ab97.bin", $0028
