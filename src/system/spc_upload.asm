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
@wait:
        cmp     hAPUIO0
        bne     @wait
        shorta
        lda     #$cc
        bra     @join2
@loop:
        lda     [$c0],y
        iny
        xba
        lda     #$00
        bra     @join
@countLoop:
        xba
        lda     [$c0],y
        iny
        xba
@wait2:
        cmp     hAPUIO0
        bne     @wait2
        inc     a
@join:
        longa
        sta     hAPUIO0
        shorta
        dex
        bne     @countLoop
@wait3:
        cmp     hAPUIO0
        bne     @wait3
@wait4:
        adc     #$03
        beq     @wait4
@join2:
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
@wait5:
        cmp     hAPUIO0
        bne     @wait5
        bvs     @loop
        plp
        rtl

; ------------------------------------------------------------------------------

; $858B73-$85B6F4 (11138 bytes)
; a smaller set of sound data for UploadSoundData, with its own driver. probably an
; older version: nothing uses it, and sound_test.asm reads the address of its sequences

UnusedSoundData:
        .incbin "assets/data/bank_85/858b73.bin", $0000, $2b82
