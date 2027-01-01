; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: button_map.asm                                                       |
; |                                                                            |
; | description: joypad button assignments                                     |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; [ SelectButtons ]  $80C4A6
; takes the button masks from the settings. demos and the computer use the standard ones

SelectButtons:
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
        lda     wButtonMap
        sta     wBtnRight
        lda     wButtonMap+2
        sta     wBtnLeft
        lda     wButtonMap+4
        sta     wBtnCenter
        lda     wButtonMap+6
        sta     wBtnOutward
        lda     wButtonMap+8
        sta     wBtnStepRight
        lda     wButtonMap+10
        sta     wBtnStepLeft
        lda     wButtonMap+12
        sta     wBtnFire
        rts
@ifANonZero:
        lda     wButtonMap+14
        sta     wBtnRight
        lda     wButtonMap+16
        sta     wBtnLeft
        lda     wButtonMap+18
        sta     wBtnCenter
        lda     wButtonMap+20
        sta     wBtnOutward
        lda     wButtonMap+22
        sta     wBtnStepRight
        lda     wButtonMap+24
        sta     wBtnStepLeft
        lda     wButtonMap+26
        sta     wBtnFire
        rts
