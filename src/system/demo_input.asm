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
        bpl     @ifCountPositive
        pla
        plb
        plp
        rtl
@ifCountPositive:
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
        beq     @return
        dec     a
        bne     @ifCountNonZero
        phy
        phx
        lda     $0a7e
        beq     @join
        dec     a
        sta     $0a7e
        bne     @join
        ldx     $0a84
        lda     f:D_8CF15C,x
        bmi     @join
        sta     $0a7e
        inx
        inx
        lda     f:D_8CF15C,x
        inx
        inx
        stx     $0a84
        sta     $0a80
@join:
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
@return:
        plb
        plp
        rtl
@ifCountNonZero:
        jml     L_8CF20E
