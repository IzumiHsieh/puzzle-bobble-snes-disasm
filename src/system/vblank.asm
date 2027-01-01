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
        lda     wUseM7
        beq     @skipIfVar09aeZero
        lda     wM7A
        sta     hM7A
        lda     wM7A+1
        sta     hM7A
        lda     wM7B
        sta     hM7B
        lda     wM7B+1
        sta     hM7B
        lda     wM7C
        sta     hM7C
        lda     wM7C+1
        sta     hM7C
        lda     wM7D
        sta     hM7D
        lda     wM7D+1
        sta     hM7D
        lda     wM7X
        sta     hM7X
        lda     wM7X+1
        sta     hM7X
        lda     wM7Y
        sta     hM7Y
        lda     wM7Y+1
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
        jsl     CountFrame
        jsl     RngNext                 ; RNG: once per video frame, paused or not
        jsr     ReadPads
        longai
        jsl     UpdateSound
        jsr     RunTasks
        jmp     FrameEnd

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
