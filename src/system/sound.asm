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

; [ ReadDspRegs ]  $85B947
; reads DSP registers. [$c4] holds pairs of bytes (register, value), $b0 is their length
; in bytes, and the values are filled in.
; this and the next three are only for debugging: nothing in the game calls them, and
; sound_test.asm calls only ReadSoundRam

ReadDspRegs:
        php
        shorta
        longi
        lda     #$f8
        sta     hAPUIO0
        ldy     #$0000
@loop:
        lda     [$c4],y
        sta     hAPUIO2
        iny
        lda     hAPUIO1
        eor     #$01
        sta     hAPUIO1
@wait1:
        cmp     hAPUIO1
        bne     @wait1
        lda     hAPUIO3
        sta     [$c4],y
        iny
        cpy     $b0
        bne     @loop
        lda     #$00
        sta     hAPUIO0
        lda     hAPUIO1
        eor     #$01
        sta     hAPUIO1
@wait2:
        cmp     hAPUIO1
        bne     @wait2
        plp
        rtl

; ------------------------------------------------------------------------------

; [ WriteDspRegs ]  $85B985
; writes DSP registers, from the same kind of list

WriteDspRegs:
        php
        shorta
        longi
        lda     #$f9
        sta     hAPUIO0
        ldy     #$0000
@loop:
        lda     [$c4],y
        sta     hAPUIO2
        iny
        lda     [$c4],y
        sta     hAPUIO3
        iny
        lda     hAPUIO1
        eor     #$01
        sta     hAPUIO1
@wait1:
        cmp     hAPUIO1
        bne     @wait1
        cpy     $b0
        bne     @loop
        lda     #$00
        sta     hAPUIO0
        lda     hAPUIO1
        eor     #$01
        sta     hAPUIO1
@wait2:
        cmp     hAPUIO1
        bne     @wait2
        plp
        rtl

; ------------------------------------------------------------------------------

; [ ReadSoundRam ]  $85B9C3
; copies $b0 bytes from audio RAM address $c0 to [$c4]

ReadSoundRam:
        php
        shorta
        longi
        lda     #$fa
        sta     hAPUIO0
        ldy     $c0
        sty     hAPUIO2
        ldy     #$0000
@loop:
        lda     hAPUIO1
        eor     #$01
        sta     hAPUIO1
@wait1:
        cmp     hAPUIO1
        bne     @wait1
        lda     hAPUIO2
        sta     [$c4],y
        iny
        cpy     $b0
        bne     @loop
        lda     #$00
        sta     hAPUIO0
        lda     hAPUIO1
        eor     #$01
        sta     hAPUIO1
@wait2:
        cmp     hAPUIO1
        bne     @wait2
        plp
        rtl

; ------------------------------------------------------------------------------

; [ WriteSoundRam ]  $85BA00
; copies $b0 bytes from [$c4] to audio RAM address $c0

WriteSoundRam:
        php
        shorta
        longi
        lda     #$fb
        sta     hAPUIO0
        ldy     $c0
        sty     hAPUIO2
        ldy     #$0000
@loop:
        lda     hAPUIO1
        eor     #$01
        sta     hAPUIO1
@wait1:
        cmp     hAPUIO1
        bne     @wait1
        lda     [$c4],y
        sta     hAPUIO2
        iny
        cpy     $b0
        bne     @loop
        lda     hAPUIO1
        eor     #$01
        sta     hAPUIO1
@wait3:
        cmp     hAPUIO1
        bne     @wait3
        lda     #$00
        sta     hAPUIO0
        lda     hAPUIO1
        eor     #$01
        sta     hAPUIO1
@wait2:
        cmp     hAPUIO1
        bne     @wait2
        plp
        rtl
