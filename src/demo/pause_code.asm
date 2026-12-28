; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: pause_code.asm                                                       |
; |                                                                            |
; | description: button codes entered while paused                             |
; +----------------------------------------------------------------------------+

.segment "demo_code"

; ------------------------------------------------------------------------------

; [ ResetPauseCode ]  $8CFB95

ResetPauseCode:
        php
        phb
        phk
        plb
        longai
        stz     wPauseCodeBuf
        stz     wPauseCodeBuf+2
        stz     wPauseCodeBuf+4
        stz     wPauseCodeBuf+6
        stz     wPauseCodeBuf+8
        stz     wPauseCodeBuf+10
        stz     wPauseCodeBuf+12
        stz     wPauseCodeBuf+14
        stz     wPauseCodeIndex
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ RecordPauseCode ]  $8CFBB9

RecordPauseCode:
        pha
        phx
        php
        phb
        phk
        plb
        longai
        lda     wJoy1Press
        beq     @return
        ldx     wPauseCodeIndex
        sta     wPauseCodeBuf,x
        txa
        inc     a
        inc     a
        and     #$000e
        sta     wPauseCodeIndex
@return:
        plb
        plp
        plx
        pla
        rtl

; ------------------------------------------------------------------------------

; [ CheckPauseCode ]  $8CFBDA

CheckPauseCode:
        phx
        phy
        php
        phb
        phk
        plb
        longai
        lda     #.loword(PauseCodeAimGuide)
        jsr     MatchPauseCode
        bne     @ifTbl8CFC04NonZero
        lda     #$0001
        bra     @return
@ifTbl8CFC04NonZero:
        lda     #.loword(PauseCodeAutoPlay)
        jsr     MatchPauseCode
        bne     @ifTbl8CFC04NonZero2
        lda     #$0002
        bra     @return
@ifTbl8CFC04NonZero2:
        lda     #$0000
@return:
        plb
        plp
        ply
        plx
        rtl

; ------------------------------------------------------------------------------

; [ MatchPauseCode ]  $8CFC04

MatchPauseCode:
        ldy     #$000e
        clc
        adc     #$000e
        tax
@countLoop:
        lda     a:$0000,x
        cmp     wPauseCodeBuf,y
        bne     @return
        dex
        dex
        dey
        dey
        bpl     @countLoop
        iny
        iny
@return:
        rts

; ------------------------------------------------------------------------------

; $8CFC1D-$8CFFFF (995 bytes, trailing $ff padding is trimmed)

PauseCodeAimGuide:
        .incbin "assets/data/bank_8c/8cfc1d.bin", $0000, $0010
PauseCodeAutoPlay:
        .incbin "assets/data/bank_8c/8cfc1d.bin", $0010
