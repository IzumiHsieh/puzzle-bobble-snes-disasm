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
        beq     @aafd
        dec     a
        asl     a
        phx
        tax
        lda     f:D_80ABA1,x
        plx
        adc     $08b2,y
        sta     wDropCountdown,y
        rts
@aafd:
        lda     $0a42,y
        dec     a
        asl     a
        phx
        tax
        lda     f:D_80AB97,x
        plx
        adc     $08b2,y
        sta     wDropCountdown,y
        rts

; ------------------------------------------------------------------------------

; [ ReloadDropCountdown ]  $80AB10
; $08D2 = $08B2 + $0B38 normally, $08B2 + $0A46 in survival

ReloadDropCountdown:
        lda     wSurvival
        bne     @ab20
        lda     $08b2,y
        clc
        adc     $0b38
        sta     wDropCountdown,y
        rts
@ab20:
        lda     $08b2,y
        clc
        adc     wSurvivalDropShots      ; survival: shots between drops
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
        beq     @ab44
        lda     $08ea,y
        sec
        sbc     #$0006
        sta     $08ea,y
        rts
@ab44:
        lda     wDemoMode
        beq     @ab4e
        lda     #$0003
        bra     @ab51
@ab4e:
        lda     $0a42,y
@ab51:
        dec     a
        asl     a
        phx
        tax
        sec
        lda     $08ea,y
        sbc     f:D_80ABB5,x
        sta     $08ea,y
        plx
        rts

; ------------------------------------------------------------------------------

; [ L_80AB62 ]  $80AB62

L_80AB62:
        lda     wTwoBoards
        beq     @ab8d
        lda     wCpuLevel
        ora     wCpuLevel+2
        bne     @ab8d
        lda     wDemoMode
        beq     @ab79
        lda     #$0003
        bra     @ab7c
@ab79:
        lda     $0a42,y
@ab7c:
        dec     a
        asl     a
        phx
        tax
        clc
        lda     $08ea,y
        adc     f:D_80ABBF,x
        sta     $08ea,y
        plx
        rts
@ab8d:
        lda     $08ea,y
        inc     a
        inc     a
        inc     a
        sta     $08ea,y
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
