; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: spc_upload.asm                                                       |
; |                                                                            |
; | description: SPC700 upload and sound data                                  |
; +----------------------------------------------------------------------------+

.segment "system_code"

; ------------------------------------------------------------------------------

; $8589C5-$858B0F (331 bytes)

D_8589C5:
        .incbin "assets/data/bank_85/8589c5.bin"

; ------------------------------------------------------------------------------

; [ UploadSoundData ]  $858B10

UploadSoundData:
        php
        longai
        ldy     #$0000
        lda     #$bbaa
@8b19:
        cmp     hAPUIO0
        bne     @8b19
        shorta
        lda     #$cc
        bra     @8b4a
@8b24:
        lda     [$c0],y
        iny
        xba
        lda     #$00
        bra     @8b37
@8b2c:
        xba
        lda     [$c0],y
        iny
        xba
@8b31:
        cmp     hAPUIO0
        bne     @8b31
        inc     a
@8b37:
        longa
        sta     hAPUIO0
        shorta
        dex
        bne     @8b2c
@8b41:
        cmp     hAPUIO0
        bne     @8b41
@8b46:
        adc     #$03
        beq     @8b46
@8b4a:
        pha
        longa
        lda     [$c0],y
        iny
        iny
        tax
        lda     [$c0],y
        iny
        iny
        sta     hAPUIO2
        shorta
        cpx     #$0001
        lda     #$00
        rol     a
        sta     hAPUIO1
        adc     #$7f
        pla
        sta     hAPUIO0
@8b6a:
        cmp     hAPUIO0
        bne     @8b6a
        bvs     @8b24
        plp
        rtl

; ------------------------------------------------------------------------------

; $858B73-$85B8BA (11592 bytes)

D_858B73:
        .incbin "assets/data/bank_85/858b73.bin"
