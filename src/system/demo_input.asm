; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: demo_input.asm                                                       |
; |                                                                            |
; | description: demo hooks for the ball color roll and the joypad             |
; +----------------------------------------------------------------------------+

.segment "system_code"

; ------------------------------------------------------------------------------

; [ DemoBallOverride ]  $85EE5B
; called after every roll of a held ball. A = rolled color, Y = player * 2. in a
; demo, returns the next color of its ball list instead. the roll still happens,
; so the random numbers advance as usual

DemoBallOverride:
        php
        phb
        phk
        plb
        longai
        pha
        lda     wDemoMode
        dec     a
        bpl     @demo
        pla
        plb
        plp
        rtl
@demo:
        jml     NextDemoBall

; ------------------------------------------------------------------------------

; [ DemoInputOverride ]  $85EE70
; called once per player per frame, after wJoyHeld and wJoyPress are set. in a
; demo, replaces them. the tutorial's playback is here, the other demos continue
; in PlayDemoInput

DemoInputOverride:
        php
        phb
        phk
        plb
        longai
        lda     wDemoMode
        beq     @return
        dec     a
        bne     @notTutorial
        phy
        phx
        lda     wTutorialInputTimer
        beq     @apply
        dec     a
        sta     wTutorialInputTimer
        bne     @apply
        ldx     wTutorialInputPos
        lda     f:TutorialInput,x       ; frames
        bmi     @apply                  ; end: keep the last buttons
        sta     wTutorialInputTimer
        inx
        inx
        lda     f:TutorialInput,x       ; buttons
        inx
        inx
        stx     wTutorialInputPos
        sta     wTutorialInput
@apply:
        plx
        lda     wJoyPress
        and     #$1000                  ; keep a real Start press
        sta     wJoyPress
        ldy     wTutorialInput
        lda     wTutorialInputPrev
        sty     wTutorialInputPrev
        sty     wJoyHeld
        eor     #$ffff                  ; newly pressed = held now, not before
        and     wTutorialInput
        ora     wJoyPress
        sta     wJoyPress
        ply
@return:
        plb
        plp
        rtl
@notTutorial:
        jml     PlayDemoInput
