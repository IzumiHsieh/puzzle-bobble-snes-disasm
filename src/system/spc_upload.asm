; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: spc_upload.asm                                                       |
; |                                                                            |
; | description: SPC700 upload and sound data                                  |
; +----------------------------------------------------------------------------+

.segment "system_code"

; ------------------------------------------------------------------------------

; [ CheckTaskStacks ]  $8589C5
; leftover debug check, not called by anything: tests the marks at the ends of the task
; stacks. if one was overwritten it writes "TASK_ERR" and the task number on the screen, and sets
; $03b4, which stops the game in VBlank_Update

CheckTaskStacks:
.a16
.i16
        php
        longai
        pha
        phx
        phy
        lda     #$694d
        cmp     $1c00
        bne     @task0
        cmp     $1c40
        bne     @task1
        cmp     $1c80
        bne     @task2
        cmp     $1cc0
        bne     @task3
        cmp     $1d00
        bne     @task4
        cmp     $1d40
        bne     @task5
        cmp     $1d80
        bne     @task6
        cmp     $1dc0
        bne     @task7
        stz     $03b4
        longai
        ply
        plx
        pla
        plp
        rts
@task0:
        ldy     #.loword(TaskErrText0)
        bra     @error
@task1:
        ldy     #.loword(TaskErrText1)
        bra     @error
@task2:
        ldy     #.loword(TaskErrText2)
        bra     @error
@task3:
        ldy     #.loword(TaskErrText3)
        bra     @error
@task4:
        ldy     #.loword(TaskErrText4)
        bra     @error
@task5:
        ldy     #.loword(TaskErrText5)
        bra     @error
@task6:
        ldy     #.loword(TaskErrText6)
        bra     @error
@task7:
        ldy     #.loword(TaskErrText7)
@error:
        ldx     #$0060
        jsl     DrawErrorText
        lda     #$0001
        sta     $03b4
        longai
        ply
        plx
        pla
        plp
        rts

; ------------------------------------------------------------------------------

; $858A3A-$858A91 (88 bytes)
; "TASK_ERR 0" to "TASK_ERR 7", each ended by 0

TaskErrText0:
        .incbin "assets/data/bank_85/8589c5.bin", $0075, $000b
TaskErrText1:
        .incbin "assets/data/bank_85/8589c5.bin", $0080, $000b
TaskErrText2:
        .incbin "assets/data/bank_85/8589c5.bin", $008b, $000b
TaskErrText3:
        .incbin "assets/data/bank_85/8589c5.bin", $0096, $000b
TaskErrText4:
        .incbin "assets/data/bank_85/8589c5.bin", $00a1, $000b
TaskErrText5:
        .incbin "assets/data/bank_85/8589c5.bin", $00ac, $000b
TaskErrText6:
        .incbin "assets/data/bank_85/8589c5.bin", $00b7, $000b
TaskErrText7:
        .incbin "assets/data/bank_85/8589c5.bin", $00c2, $000b

; ------------------------------------------------------------------------------

; [ UploadSpriteTiles ]  $858A92
; not called by anything. if $04cc is set, copies seven 16x16 sprite pictures to the VRAM
; address in $04d0 and clears $04cc. $04ce points to their tile numbers, the 7 top halves
; first. the source bank is whatever DMA channel 3 had

UploadSpriteTiles:
.a16
.i16
        longai
        lda     $04cc
        beq     @return
        phb
        shorta
        shorta
        lda     #$18
        sta     hBBAD3
        lda     #$01
        sta     hDMAP3
        longa
        ldx     $04ce
        ldy     #$0007
        lda     $04d0
        sta     hVMADDL
@topLoop:
        lda     a:$0000,x
        asl     a
        asl     a
        asl     a
        asl     a
        asl     a
        clc
        adc     #$8000
        sta     hA1TL3
        lda     #$0040
        sta     hDASL3
        shorta
        lda     #$08
        sta     hMDMAEN
        longa
        inx
        inx
        dey
        bne     @topLoop
        longa
        ldy     #$0007
        lda     $04d0
        clc
        adc     #$0100
        sta     hVMADDL
@bottomLoop:
        lda     a:$0000,x
        asl     a
        asl     a
        asl     a
        asl     a
        asl     a
        clc
        adc     #$8000
        sta     hA1TL3
        lda     #$0040
        sta     hDASL3
        shorta
        lda     #$08
        sta     hMDMAEN
        longa
        inx
        inx
        dey
        bne     @bottomLoop
        plb
@return:
        stz     $04cc
        rts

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
; older version: nothing uses it, and sound_test.asm reads the address of its sequences.
; edited graphics that outgrow their place replace it from the start

GfxSlot_end_85:
UnusedSoundData:
        .incbin "build/graphics/end_85.bin"
