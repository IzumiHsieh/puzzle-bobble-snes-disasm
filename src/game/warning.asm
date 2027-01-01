; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: warning.asm                                                          |
; |                                                                            |
; | description: warning blink and ceiling shake timing, background wait       |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; [ BackgroundAnim ]  $80D18D

; style in wBackgroundStyle (from the round background table). after a clear,
; sets wClearWait = $8000 when the animation is done:
;  0: at once. 1: counter wBgAnimStep += 2 until it wraps (up to 128 frames).
;  2+: wBgAnimStep = $00,$40,$80,$c0, 10 frames each (40-frame cycle). any frame
;      of step 0 ends the wait, so it is 0-30 frames: (4-step/$40)*10 - wBgAnimCount
;      when the step is not 0. only rounds 51-57 (gears) use this style.
; the step is the scroll position of the scenery. style 1 scrolls it, with changing speed.
; style 2 (gears): the map holds four steps of the animation, 64 lines each.
; see "Moving backgrounds" in docs/assets/graphics.md, also for the bug
; no RNG calls here (the glint still calls it during the wait).
; timed in Snes9x: see "Stage end" in docs/gameplay/rounds.md
BackgroundAnim:
        php
        longai
        lda     f:wBackgroundStyle
        lsr     a
        beq     @scrollStyle
        jmp     @cycleStyle
@scrollStyle:
        lda     wStartCountdown
        bne     @return
        lda     wClearWait
        bmi     @return
        bne     @clearing
        lda     f:wBackgroundStyle
        beq     @return
        lda     wBgAnimCount
        clc
        adc     #$0010
        sta     wBgAnimCount
        bpl     @addAccum
        eor     #$ffff
@addAccum:
        and     $7f00                   ; bug: #$7f00 was surely meant. reads open bus
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sec
        adc     wBgAnimAccum
        sta     wBgAnimAccum
        xba
        and     #$00ff
        sta     wBgAnimStep
@return:
        plp
        rtl
@clearing:
        lda     f:wBackgroundStyle
        beq     @animDone
        lda     wClearWait
        bmi     @leave
        lda     wBgAnimStep
        inc     a
        inc     a
        and     #$00fe
        sta     wBgAnimStep
        bne     @leave
@animDone:
        lda     #$8000
        sta     wClearWait
@leave:
        plp
        rtl
@cycleStyle:
        lda     wStartCountdown
        bne     @return
        lda     wClearWait
        bmi     @return
        beq     @count
        lda     wBgAnimStep
        beq     @animDone
@count:
        lda     wBgAnimCount
        and     #$00ff
        inc     a
        sta     wBgAnimCount
        cmp     #$000a
        bcc     @pack
        lda     #$0000
        sta     wBgAnimCount
        lda     wBgAnimStep
        clc
        adc     #$0040
        and     #$00c0
        sta     wBgAnimStep
@pack:
        lda     wBgAnimStep
        xba
        ora     wBgAnimCount
        sta     wBgAnimCount
        plp
        rtl

; ------------------------------------------------------------------------------

; [ UpdateCeilingShake ]  $80D243
; see CeilingShakeWarning

UpdateCeilingShake:
        php
        longai
        ldy     wPlayer
        jsr     CeilingShakeWarning
        plp
        rtl

; ------------------------------------------------------------------------------

; [ CeilingShakeWarning ]  $80D24E

CeilingShakeWarning:
        lda     wBossFlag
        beq     @checkCountdown
        lda     #$0008
        sta     wDropCountdown,y
@checkCountdown:
        lda     wDropCountdown,y
        cmp     #$0003
        bcc     @shaking
        lda     #$0000
        sta     wShakeOffset,y
        sta     wShakeCounter,y
        sta     wShakeSoundPlayed,y
        rts
@shaking:
        asl     a
        asl     a
        asl     a
        dec     a
        pha
        lda     wShakeSoundPlayed,y
        bne     @soundQueued
        lda     #$0009
        sta     wShakeSoundPlayed,y
        sta     wDelaySoundId
        lda     #$000a
        sta     wDelaySoundTimer
@soundQueued:
        lda     wShakeCounter,y
        inc     a
        sta     wShakeCounter,y
        and     $01,s
        beq     @storeShake
        lda     #$0002
@storeShake:
        sta     wShakeOffset,y
        pla
        rts
