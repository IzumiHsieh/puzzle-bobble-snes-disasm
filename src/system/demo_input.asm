; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: demo_input.asm                                                       |
; |                                                                            |
; | description: demo playback input                                           |
; +----------------------------------------------------------------------------+

.segment "system_code"

; ------------------------------------------------------------------------------

; [ L_85EE5B ]  $85EE5B

L_85EE5B:
        php
        phb
        phk
        plb
        longai
        pha
        lda     wDemoMode
        dec     a
        bpl     @ee6c
        pla
        plb
        plp
        rtl
@ee6c:
        jml     L_8CF2BC

; ------------------------------------------------------------------------------

; [ L_85EE70 ]  $85EE70

L_85EE70:
        php
        phb
        phk
        plb
        longai
        lda     wDemoMode
        beq     @eec8
        dec     a
        bne     @eecb
        phy
        phx
        lda     $0a7e
        beq     @eea5
        dec     a
        sta     $0a7e
        bne     @eea5
        ldx     $0a84
        lda     f:D_8CF15C,x
        bmi     @eea5
        sta     $0a7e
        inx
        inx
        lda     f:D_8CF15C,x
        inx
        inx
        stx     $0a84
        sta     $0a80
@eea5:
        plx
        lda     wJoyPress
        and     #$1000
        sta     wJoyPress
        ldy     $0a80
        lda     $0a82
        sty     $0a82
        sty     wJoyHeld
        eor     #$ffff
        and     $0a80
        ora     wJoyPress
        sta     wJoyPress
        ply
@eec8:
        plb
        plp
        rtl
@eecb:
        jml     L_8CF20E
