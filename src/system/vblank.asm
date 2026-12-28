; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: vblank.asm                                                           |
; |                                                                            |
; | description: per-frame register update, joypad read, vblank hook           |
; +----------------------------------------------------------------------------+

.segment "system_code"

; ------------------------------------------------------------------------------

; [ VBlank_Update ]  $8583D0
; per-frame display update in vertical blank (runs while paused too); entry point not confirmed

VBlank_Update:
        lda     $09ae
        beq     @skipIfVar09aeZero
        lda     $09a2
        sta     hM7A
        lda     $09a3
        sta     hM7A
        lda     $09a4
        sta     hM7B
        lda     $09a5
        sta     hM7B
        lda     $09a6
        sta     hM7C
        lda     $09a7
        sta     hM7C
        lda     $09a8
        sta     hM7D
        lda     $09a9
        sta     hM7D
        lda     $09aa
        sta     hM7X
        lda     $09ab
        sta     hM7X
        lda     $09ac
        sta     hM7Y
        lda     $09ad
        sta     hM7Y
@skipIfVar09aeZero:
        lda     wMOSAIC
        sta     hMOSAIC
        lda     wCGADSUB
        sta     hCGADSUB
        lda     wCOLDATA
        sta     hCOLDATA
        lda     wINIDISP
        sta     hINIDISP
        lda     $03b4
@wait:
        bne     @wait
        jsl     L_858924
        jsl     RngNext                 ; RNG: once per video frame, paused or not
        jsr     ReadPads
        longai
        jsl     UpdateSound
        jsr     L_858487
        jmp     L_8581F9

; ------------------------------------------------------------------------------

; [ ReadPads ]  $858451

ReadPads:
        longa
        lda     wJoy1
        sta     wJoy1Prev
        lda     hJOY1L
        sta     wJoy1
        eor     wJoy1Prev
        and     wJoy1
        sta     wJoy1Press
        lda     wJoy2
        sta     wJoy2Prev
        lda     hJOY2L
        sta     wJoy2
        eor     wJoy2Prev
        and     wJoy2
        sta     wJoy2Press
        rts

; ------------------------------------------------------------------------------

; [ CallHook038C ]  $85847E
; indirect call through [$038C]

CallHook038C:
        lda     wVBlankHook
        beq     @return
        jml     [wVBlankHook]
@return:
        rtl
