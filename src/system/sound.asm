; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: sound.asm                                                            |
; |                                                                            |
; | description: sound command queue                                           |
; +----------------------------------------------------------------------------+

.segment "system_code"

; ------------------------------------------------------------------------------

; [ QueueSound ]  $85B8BB

QueueSound:
        phy
        phx
        php
        phb
        phk
        plb
        shorta
        longi
        ldx     wSndQueueIn
        lda     wSndQueueUsed,x
        bne     @return
        lda     $b0
        sta     wSndQueueB0,x
        lda     $b4
        sta     wSndQueueB4,x
        lda     $b6
        sta     wSndQueueB6,x
        lda     #$01
        sta     wSndQueueUsed,x
        inx
        txa
        and     #$07
        sta     wSndQueueIn
@return:
        plb
        plp
        plx
        ply
        rtl

; ------------------------------------------------------------------------------

; [ UpdateSound ]  $85B8ED

UpdateSound:
        php
        longai
        lda     wDelaySoundTimer
        beq     @send
        dec     a
        sta     wDelaySoundTimer
        bne     @send
        lda     wDelaySoundId
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
@send:
        shorta
        longi
        ldx     wSndQueueOut
        lda     wSndQueueUsed,x
        beq     @done
        lda     $04f4
        cmp     hAPUIO1
        bne     @done
        eor     #$01
        pha
        lda     wSndQueueB0,x
        sta     hAPUIO0
        lda     wSndQueueB4,x
        sta     hAPUIO2
        lda     wSndQueueB6,x
        sta     hAPUIO3
        stz     wSndQueueUsed,x
        inx
        txa
        and     #$07
        sta     wSndQueueOut
        pla
        sta     $04f4
        sta     hAPUIO1
@done:
        plp
        rtl

; ------------------------------------------------------------------------------

; $85B947-$85BA49 (259 bytes)

D_85B947:
        .incbin "assets/data/bank_85/85b947.bin"
