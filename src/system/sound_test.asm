; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: sound_test.asm                                                       |
; |                                                                            |
; | description: leftover sound test program, never called                     |
; +----------------------------------------------------------------------------+

.segment "system_code"

; ------------------------------------------------------------------------------

; [ SoundTestDump ]  $85B6F5
; shows 128 bytes of audio RAM from $ce00 on. ends with a plp that has no php

SoundTestDump:
        longai
        jsr     SoundTestClearMap
        jsl     WaitSoundReady
        lda     #$ce00
        sta     $051a
        jsr     DumpSoundRam
        jsl     SyncSoundToggle
        jsl     ResetSound
        plp
        rtl

; ------------------------------------------------------------------------------

; [ SoundTest ]  $85B711
; shows the version, authors and date, and plays sequence 1 when start is pressed

SoundTest:
        lda     #$4000
        sta     $051a
@loop:
        lda     wJoy1Press
        cmp     #$1000
        beq     @play
        bra     @draw
@play:
        lda     #$0001
        stz     $b0
        stz     $b4
        sta     $b6
        jsl     QueueSound
@draw:
        phb
        phk
        plb
        lda     #.loword(SoundTestText1)
        sta     $c0
        lda     #$04d0
        sta     $c4
        shorta
        lda     #^SoundTestText1
        sta     $c2
        longa
        jsl     DrawAsciiString
        lda     #.loword(SoundTestText2)
        sta     $c0
        lda     #$0546
        sta     $c4
        shorta
        lda     #^SoundTestText2
        sta     $c2
        longa
        jsl     DrawAsciiString
        lda     #.loword(SoundTestText3)
        sta     $c0
        lda     #$05c4
        sta     $c4
        shorta
        lda     #^SoundTestText3
        sta     $c2
        longa
        jsl     DrawAsciiString
        plb
        jsl     UpdateSound
        jsl     WaitFrame
        bra     @loop

; ------------------------------------------------------------------------------

; $85B77E-$85B7C5 (72 bytes)
; three lines of ASCII, each ended by 0: version, authors, date and company

SoundTestText1:
        .incbin "assets/data/bank_85/858b73.bin", $2c0b, $0010
SoundTestText2:
        .incbin "assets/data/bank_85/858b73.bin", $2c1b, $001b
SoundTestText3:
        .incbin "assets/data/bank_85/858b73.bin", $2c36, $001d

; ------------------------------------------------------------------------------

; [ DumpSoundRam ]  $85B7C6
; reads 128 bytes of audio RAM from $051a on to $7f:0000 and draws them in hex,
; 8 lines of 8 bytes

DumpSoundRam:
        lda     $051a
        sta     $c0
        lda     #$0000
        sta     $c4
        lda     #$007f
        sta     $c6
        lda     #$0080
        sta     $b0
        jsl     ReadSoundRam
        stz     $c0
        lda     #$007f
        sta     $c2
        lda     $051a
        sta     $c4
        lda     #$0008
        sta     $b2
        lda     #$0082
        sta     $b4
@lineLoop:
        ldy     #$04d2
        lda     $c4
        jsr     PutHexWord
        lda     #$003a
        jsr     PutChar
        lda     #$0008
        sta     $b0
        clc
        adc     $c4
        sta     $c4
@byteLoop:
        lda     #$0020
        jsr     PutChar
        lda     [$c0]
        inc     $c0
        jsr     PutHexByte
        dec     $b0
        bne     @byteLoop
        lda     $c0
        pha
        lda     $c2
        pha
        lda     $c4
        pha
        lda     $b4
        sta     $c4
        lda     #$04d2
        sta     $c0
        lda     #$0000
        sta     $c2
        jsl     DrawAsciiString
        pla
        sta     $c4
        pla
        sta     $c2
        pla
        sta     $c0
        clc
        lda     #$0080
        adc     $b4
        sta     $b4
        dec     $b2
        bne     @lineLoop
        rts

; ------------------------------------------------------------------------------

; [ SoundTestClearMap ]  $85B84E

SoundTestClearMap:
        ldx     #$06fe
        lda     #$0000
@countLoop:
        sta     $7e2000,x
        dex
        dex
        bpl     @countLoop
        rts

; ------------------------------------------------------------------------------

; [ PutHexWord ]  $85B85D
; adds A in hex to the text at Y

PutHexWord:
        pha
        xba
        jsr     PutHexByte
        pla

; ------------------------------------------------------------------------------

; [ PutHexByte ]  $85B863
; adds the low byte of A in hex to the text at Y

PutHexByte:
        pha
        and     #$00f0
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        tax
        lda     f:HexDigits,x
        tyx
        sta     $00,x
        inx
        txy
        pla
        and     #$000f
        tax
        lda     f:HexDigits,x
        tyx
        sta     $00,x
        inx
        stz     $00,x
        txy
        rts

; ------------------------------------------------------------------------------

; $85B886-$85B896 (17 bytes)
; "0123456789ABCDEF", ended by 0

HexDigits:
        .incbin "assets/data/bank_85/858b73.bin", $2d13, $0011

; ------------------------------------------------------------------------------

; [ PutChar ]  $85B897
; adds character A to the text at Y

PutChar:
        tyx
        sta     $00,x
        inx
        stz     $00,x
        txy
        rts

; ------------------------------------------------------------------------------

; [ WaitSoundReady ]  $85B89F
; waits until the sound chip has taken the last request

WaitSoundReady:
        php
        shorta
        longi
        lda     $04f4
@wait:
        cmp     hAPUIO1
        bne     @wait
        plp
        rtl

; ------------------------------------------------------------------------------

; [ SyncSoundToggle ]  $85B8AE
; takes over the current toggle bit of the sound chip for UpdateSound

SyncSoundToggle:
        php
        shorta
        longi
        lda     hAPUIO1
        sta     $04f4
        plp
        rtl
