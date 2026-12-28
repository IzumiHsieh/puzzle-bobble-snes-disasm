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
        beq     @feaa
        jmp     @ff08
@feaa:
        shortai
        lda     hAPUIO3
        beq     @feb7
        jsl     L_8584A5
        bra     @feaa
@feb7:
        longai
        lda     #$00ff
        sta     $b0
        jsl     QueueSound
@fec2:
        jsl     L_8584A5
        lda     hAPUIO0
        cmp     #$bbaa
        bne     @fec2
        lda     $0992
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
        and     .loword(D_85FF0B),x
        and     #$00ff
        bne     @fef3
        lda     #.loword(SoundData3)
        sta     $c0
        lda     #^SoundData3
        sta     $c2
        bra     @fefd
@fef3:
        lda     #.loword(SoundData4)
        sta     $c0
        lda     #^SoundData4
        sta     $c2
@fefd:
        jsl     UploadSoundData
        stz     $04f4
        jsl     L_85BA4A
@ff08:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; $85FF0B-$85FFFF (245 bytes, trailing $ff padding is trimmed)

D_85FF0B:
        .incbin "assets/data/bank_85/85ff0b.bin", $0000, $0008
SoundBankBRounds:
        .incbin "assets/data/bank_85/85ff0b.bin", $0008
