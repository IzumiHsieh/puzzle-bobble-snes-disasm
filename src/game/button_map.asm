; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: button_map.asm                                                       |
; |                                                                            |
; | description: joypad button assignments                                     |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; [ L_80C4A6 ]  $80C4A6

L_80C4A6:
        lda     wDemoMode
        bne     @join
        ldy     wPlayer
        lda     wCpuLevel,y
        bne     @join
        tya
        beq     @ifAZero
        bra     @ifANonZero
@join:
.a16
        lda     #$0100
        sta     wBtnRight
        lda     #$0200
        sta     wBtnLeft
        lda     #$0800
        sta     wBtnCenter
        lda     #$0400
        sta     wBtnOutward
        lda     #$0010
        sta     wBtnStepRight
        lda     #$0020
        sta     wBtnStepLeft
        lda     #$8080
        sta     wBtnFire
        rts
@ifAZero:
        lda     $0b04
        sta     wBtnRight
        lda     $0b06
        sta     wBtnLeft
        lda     $0b08
        sta     wBtnCenter
        lda     $0b0a
        sta     wBtnOutward
        lda     $0b0c
        sta     wBtnStepRight
        lda     $0b0e
        sta     wBtnStepLeft
        lda     $0b10
        sta     wBtnFire
        rts
@ifANonZero:
        lda     $0b12
        sta     wBtnRight
        lda     $0b14
        sta     wBtnLeft
        lda     $0b16
        sta     wBtnCenter
        lda     $0b18
        sta     wBtnOutward
        lda     $0b1a
        sta     wBtnStepRight
        lda     $0b1c
        sta     wBtnStepLeft
        lda     $0b1e
        sta     wBtnFire
        rts
