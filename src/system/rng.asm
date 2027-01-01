; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: rng.asm                                                              |
; |                                                                            |
; | description: frame counter and RNG                                         |
; +----------------------------------------------------------------------------+

.segment "system_code"

; ------------------------------------------------------------------------------

; [ DrawErrorText ]  $8588E8
; draws the zero-terminated ASCII text at Y (in the current data bank) in the BG3 buffer,
; at byte offset X. tile = $1fe0 + character. used only by CheckTaskStacks

DrawErrorText:
.a16
.i16
        longai
@loop:
        lda     a:$0000,y
        and     #$00ff
        beq     @return
        clc
        adc     #$1fe0
        sta     $7e2000,x
        inx
        inx
        iny
        bra     @loop
@return:
        rtl

; ------------------------------------------------------------------------------

; [ ByteToHexAscii ]  $858900
; the low byte of A to two hex digits in ASCII, the first in the low byte.
; not called by anything

ByteToHexAscii:
        php
        shorta
        pha
        xba
        pla
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        cmp     #$0a
        bcc     @digit
        clc
        adc     #$07
@digit:
        clc
        adc     #$30
        xba
        and     #$0f
        cmp     #$0a
        bcc     @digit2
        clc
        adc     #$07
@digit2:
        clc
        adc     #$30
        xba
        plp
        rtl

; ------------------------------------------------------------------------------

; [ CountFrame ]  $858924
; counts frames. $0336-$033c get the count / 2, 4, 8 and 16, which nothing reads

CountFrame:
        longai
        inc     wFrameCounter
        lda     wFrameCounter
        lsr     a
        sta     $0336
        lsr     a
        sta     $0338
        lsr     a
        sta     $033a
        lsr     a
        sta     $033c
        rtl

; ------------------------------------------------------------------------------

; [ RngNext ]  $85893D
; seed $0332 = 5*seed+1

RngNext:
        php
        longa
        lda     wRngSeed
        asl     a
        asl     a
        sec
        adc     wRngSeed
        sta     wRngSeed
        plp
        rtl

; ------------------------------------------------------------------------------

; [ WriteVramWords ]  $85894E
; copies Y words from X to VRAM address A. not called by anything, like the next three

WriteVramWords:
.a16
.i16
        php
        longa
        sta     hVMADDL
@loop:
        lda     a:$0000,x
        sta     hVMDATAL
        inx
        inx
        dey
        bne     @loop
        plp
        rtl

; ------------------------------------------------------------------------------

; [ WriteVramBytes ]  $858961
; copies Y bytes from X to VRAM address A, each followed by a 0

WriteVramBytes:
        php
        longa
        sta     hVMADDL
        shorta
@loop:
        lda     a:$0000,x
        sta     hVMDATAL
        stz     hVMDATAH
        inx
        dey
        bne     @loop
        plp
        rtl

; ------------------------------------------------------------------------------

; [ WriteCgram ]  $858978
; copies Y + 1 bytes from X to the palette, from color A on

WriteCgram:
        php
        shorta
        sta     hCGADD
@loop:
        lda     a:$0000,x
        sta     hCGDATA
        inx
        dey
        bpl     @loop
        plp
        rtl

; ------------------------------------------------------------------------------

; [ WriteCgramBank98 ]  $85898A
; the same from bank $98

WriteCgramBank98:
        php
        shorta
        sta     hCGADD
@loop:
        lda     $980000,x
        sta     hCGDATA
        inx
        dey
        bpl     @loop
        plp
        rtl

; ------------------------------------------------------------------------------

; [ InitTaskStackMarks ]  $85899D
; puts a mark at the end of the stack of each of the 8 tasks, for CheckTaskStacks

InitTaskStackMarks:
        php
        longai
        pha
        phx
        phy
        lda     #$694d
        sta     $1c00
        sta     $1c40
        sta     $1c80
        sta     $1cc0
        sta     $1d00
        sta     $1d40
        sta     $1d80
        sta     $1dc0
        longai
        ply
        plx
        pla
        plp
        rts
