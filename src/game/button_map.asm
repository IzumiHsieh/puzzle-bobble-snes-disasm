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
        bne     @c4b8
        ldy     wPlayer
        lda     wCpuLevel,y
        bne     @c4b8
        tya
        beq     @c4e3
        bra     @c50e
@c4b8:
.a16
        lda     #$0100
        sta     $0ade
        lda     #$0200
        sta     $0ae0
        lda     #$0800
        sta     $0ae2
        lda     #$0400
        sta     $0ae4
        lda     #$0010
        sta     $0ae6
        lda     #$0020
        sta     $0ae8
        lda     #$8080
        sta     $0aea
        rts
@c4e3:
        lda     $0b04
        sta     $0ade
        lda     $0b06
        sta     $0ae0
        lda     $0b08
        sta     $0ae2
        lda     $0b0a
        sta     $0ae4
        lda     $0b0c
        sta     $0ae6
        lda     $0b0e
        sta     $0ae8
        lda     $0b10
        sta     $0aea
        rts
@c50e:
        lda     $0b12
        sta     $0ade
        lda     $0b14
        sta     $0ae0
        lda     $0b16
        sta     $0ae2
        lda     $0b18
        sta     $0ae4
        lda     $0b1a
        sta     $0ae6
        lda     $0b1c
        sta     $0ae8
        lda     $0b1e
        sta     $0aea
        rts
