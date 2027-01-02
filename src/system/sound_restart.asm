; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: sound_restart.asm                                                    |
; |                                                                            |
; | description: reloads the sound data between modes                          |
; +----------------------------------------------------------------------------+

.segment "system_code"

; ------------------------------------------------------------------------------

; [ ReloadSoundBank ]  $85FE93

ReloadSoundBank:
        php
        phb
        phk
        plb
        longai
        lda     wTwoBoards
        ora     wDemoMode
        ora     wBossFlag
        ora     wSurvival
        beq     @loop
        jmp     @return
@loop:
        shortai
        lda     hAPUIO3
        beq     @ifApuio3Zero
        jsl     WaitFrame
        bra     @loop
@ifApuio3Zero:
        longai
        lda     #$00ff                  ; reset the sound program. $b4 and $b6 are not set
        sta     $b0
        jsl     QueueSound
@loop2:
        jsl     WaitFrame
        lda     hAPUIO0
        cmp     #$bbaa
        bne     @loop2
        lda     wStage
        dec     a
        pha
        lsr     a
        lsr     a
        lsr     a
        tay
        pla
        and     #$0007
        tax
        lda     .loword(SoundBankBRounds),y
        and     .loword(RoundBits),x
        and     #$00ff
        bne     @ifSoundBankBRoundsHasBits00FF
        lda     #.loword(SoundData3)
        sta     $c0
        lda     #^SoundData3
        sta     $c2
        bra     @join
@ifSoundBankBRoundsHasBits00FF:
        lda     #.loword(SoundData4)
        sta     $c0
        lda     #^SoundData4
        sta     $c2
@join:
        jsl     UploadSoundData
        stz     $04f4
        jsl     ResetSound
@return:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; $85FF0B-$85FFFF (245 bytes, trailing $ff padding is trimmed)

; bit of a round in its byte of SoundBankBRounds
RoundBits:
        .incbin "assets/data/bank_85/85ff0b.bin", $0000, $0008
SoundBankBRounds:
        .incbin "assets/data/bank_85/85ff0b.bin", $0008
