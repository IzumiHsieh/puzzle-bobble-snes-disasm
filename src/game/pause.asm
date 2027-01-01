; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: pause.asm                                                            |
; |                                                                            |
; | description: pause window                                                  |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; [ L_80C177 ]  $80C177

L_80C177:
        lda     wTwoBoards
        bne     @ifTwoBoardsNonZero
        jmp     L_80C403
@ifTwoBoardsNonZero:
        jmp     L_80C419

; ------------------------------------------------------------------------------

; [ L_80C182 ]  $80C182

L_80C182:
.a16
.i16
        beq     @ifZero
        lda     #$0094
        sta     $b6
        lda     #$0002
        sta     $b4
        stz     $b0
        jsl     QueueSound
        lda     wTwoBoards
        bne     @ifTwoBoardsNonZero
        jsr     L_80C403
        ldx     #$0014
        jmp     L_80C1D8
@ifTwoBoardsNonZero:
        jsr     L_80C419
        ldx     #$0004
        jsr     L_80C1D8
        ldx     #$0024
        jmp     L_80C1D8
@ifZero:
        lda     #$0014
        sta     $b6
        lda     #$0002
        sta     $b4
        stz     $b0
        jsl     QueueSound
        lda     wTwoBoards
        bne     @ifTwoBoardsNonZero2
        ldx     #$0014
        jmp     L_80C313
@ifTwoBoardsNonZero2:
        ldx     #$0004
        jsr     L_80C313
        ldx     #$0024
        jmp     L_80C313

; ------------------------------------------------------------------------------

; [ L_80C1D8 ]  $80C1D8

L_80C1D8:
        ldy     #$000c
        phy
        phx
@loop:
        lda     $7fb100,x
        sta     $7e3100,x
        lda     $7fb140,x
        sta     $7e3140,x
        lda     $7fb180,x
        sta     $7e3180,x
        lda     $7fb1c0,x
        sta     $7e31c0,x
        lda     $7fb200,x
        sta     $7e3200,x
        lda     $7fb240,x
        sta     $7e3240,x
        lda     $7fb280,x
        sta     $7e3280,x
        lda     $7fb2c0,x
        sta     $7e32c0,x
        lda     $7fb300,x
        sta     $7e3300,x
        lda     $7fb340,x
        sta     $7e3340,x
        lda     $7fb380,x
        sta     $7e3380,x
        lda     $7fb3c0,x
        sta     $7e33c0,x
        lda     $7fb400,x
        sta     $7e3400,x
        lda     $7fb440,x
        sta     $7e3440,x
        lda     $7fb480,x
        sta     $7e3480,x
        lda     $7fb4c0,x
        sta     $7e34c0,x
        lda     $7fb500,x
        sta     $7e3500,x
        lda     $7fb540,x
        sta     $7e3540,x
        lda     $7fb580,x
        sta     $7e3580,x
        lda     $7fb5c0,x
        sta     $7e35c0,x
        lda     $7fb600,x
        sta     $7e3600,x
        lda     $7fb640,x
        sta     $7e3640,x
        lda     $7fb680,x
        sta     $7e3680,x
        lda     $7fb6c0,x
        sta     $7e36c0,x
        inx
        inx
        dey
        beq     @ifCountZero
        jmp     @loop
@ifCountZero:
        plx
        ply
        lda     #$0000
@loop2:
        sta     $7fb100,x
        sta     $7fb140,x
        sta     $7fb180,x
        sta     $7fb1c0,x
        sta     $7fb200,x
        sta     $7fb240,x
        sta     $7fb280,x
        sta     $7fb2c0,x
        sta     $7fb300,x
        sta     $7fb340,x
        sta     $7fb380,x
        sta     $7fb3c0,x
        sta     $7fb400,x
        sta     $7fb440,x
        sta     $7fb480,x
        sta     $7fb4c0,x
        sta     $7fb500,x
        sta     $7fb540,x
        sta     $7fb580,x
        sta     $7fb5c0,x
        sta     $7fb600,x
        sta     $7fb640,x
        sta     $7fb680,x
        sta     $7fb6c0,x
        inx
        inx
        dey
        beq     @return
        jmp     @loop2
@return:
        rts

; ------------------------------------------------------------------------------

; [ L_80C313 ]  $80C313

L_80C313:
        ldy     #$000c
@loop:
        lda     $7e3100,x
        sta     $7fb100,x
        lda     $7e3140,x
        sta     $7fb140,x
        lda     $7e3180,x
        sta     $7fb180,x
        lda     $7e31c0,x
        sta     $7fb1c0,x
        lda     $7e3200,x
        sta     $7fb200,x
        lda     $7e3240,x
        sta     $7fb240,x
        lda     $7e3280,x
        sta     $7fb280,x
        lda     $7e32c0,x
        sta     $7fb2c0,x
        lda     $7e3300,x
        sta     $7fb300,x
        lda     $7e3340,x
        sta     $7fb340,x
        lda     $7e3380,x
        sta     $7fb380,x
        lda     $7e33c0,x
        sta     $7fb3c0,x
        lda     $7e3400,x
        sta     $7fb400,x
        lda     $7e3440,x
        sta     $7fb440,x
        lda     $7e3480,x
        sta     $7fb480,x
        lda     $7e34c0,x
        sta     $7fb4c0,x
        lda     $7e3500,x
        sta     $7fb500,x
        lda     $7e3540,x
        sta     $7fb540,x
        lda     $7e3580,x
        sta     $7fb580,x
        lda     $7e35c0,x
        sta     $7fb5c0,x
        lda     $7e3600,x
        sta     $7fb600,x
        lda     $7e3640,x
        sta     $7fb640,x
        lda     $7e3680,x
        sta     $7fb680,x
        lda     $7e36c0,x
        sta     $7fb6c0,x
        inx
        inx
        dey
        beq     @return
        jmp     @loop
@return:
        rts

; ------------------------------------------------------------------------------

; $80C3DF-$80C402 (36 bytes)

D_80C3DF:
        .incbin "assets/data/bank_80/80c3df.bin", $0000, $0012
D_80C3F1:
        .incbin "assets/data/bank_80/80c3df.bin", $0012

; ------------------------------------------------------------------------------

; [ L_80C403 ]  $80C403

L_80C403:
.a16
.i16
        phb
        phk
        plb
        ldx     #.loword(D_80C3DF)
        lda     a:$0002,x
        pha
        jsr     L_80C435
        plx
        lda     #$6060
        jsr     L_80C455
        plb
        rts

; ------------------------------------------------------------------------------

; [ L_80C419 ]  $80C419

L_80C419:
        phb
        phk
        plb
        ldx     #.loword(D_80C3F1)
        lda     a:$0002,x
        pha
        jsr     L_80C435
        plx
        lda     #$6020
        jsr     L_80C455
        lda     #$60a0
        jsr     L_80C455
        plb
        rts

; ------------------------------------------------------------------------------

; [ L_80C435 ]  $80C435

L_80C435:
        lda     a:$0000,x
        beq     @return
        ldy     a:$0002,x
        phx
        tyx
        tay
        lda     #$e000
@countLoop:
        sta     wOamBuf,x
        inx
        inx
        inx
        inx
        dey
        bne     @countLoop
        plx
        inx
        inx
        inx
        inx
        bra     L_80C435
@return:
        rts

; ------------------------------------------------------------------------------

; [ L_80C455 ]  $80C455

L_80C455:
        clc
        sta     wOamBuf,x
        adc     #$0010
        sta     wOamBuf+4,x
        adc     #$0010
        sta     wOamBuf+8,x
        adc     #$0010
        sta     wOamBuf+$0c,x
        phy
        ldy     #$0000
        lda     wTwoBoards
        eor     #$0002
        and     wPlayer
        tay
        lda     wCpuChar,y
        beq     @skipIfCpuCharZero
        tya
        eor     #$0002
        tay
@skipIfCpuCharZero:
        lda     wCharPalette,y
        ora     #$014e
        sta     wOamBuf+2,x
        lda     wCharPalette,y
        ora     #$0160
        sta     wOamBuf+6,x
        inc     a
        inc     a
        sta     wOamBuf+$0a,x
        inc     a
        inc     a
        sta     wOamBuf+$0e,x
        txa
        adc     #$0010
        tax
        ply
        rts
