; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: handicap.asm                                                         |
; |                                                                            |
; | description: 2P handicap select                                            |
; +----------------------------------------------------------------------------+

.segment "menu_code"

; ------------------------------------------------------------------------------

; [ L_8FEB10 ]  $8FEB10

L_8FEB10:
.a16
        lda     #$0000
        sta     $b0
        lda     $04da
        sta     $b2
        lda     #$0004
        sta     $b4
        jsr     DrawPortrait
        lda     #$0001
        sta     $b0
        lda     $04dc
        sta     $b2
        lda     #$0005
        sta     $b4
        jsr     DrawPortrait
        rts

; ------------------------------------------------------------------------------

; [ L_8FEB35 ]  $8FEB35

L_8FEB35:
        lda     $04de
        beq     @join
        cmp     #$0006
        beq     @join
        dec     $04e0
        bne     @join
        lda     #$0003
        sta     $04e0
        inc     $04de
        lda     #$0008
        sta     $b0
        lda     #$0005
        sta     $b2
        lda     #$0000
        sta     $b4
        stz     $b6
        jsr     DrawMessage
        lda     $04da
        inc     a
        sta     $b0
        stz     $b2
        lda     #$2000
        sta     $b4
        lda     $04de
        and     #$0001
        beq     @skipIfVar04deNoBits0001
        lda     #$0000
        sta     $b4
@skipIfVar04deNoBits0001:
        stz     $b6
        lda     $04da
        asl     a
        asl     a
        clc
        adc     #$04c6
        sta     $c0
        jsr     DrawNumber
@join:
        lda     $04e2
        beq     @return
        cmp     #$0006
        beq     @return
        dec     $04e4
        bne     @return
        lda     #$0003
        sta     $04e4
        inc     $04e2
        lda     #$0008
        sta     $b0
        lda     #$0006
        sta     $b2
        lda     #$0000
        sta     $b4
        stz     $b6
        jsr     DrawMessage
        lda     $04dc
        inc     a
        sta     $b0
        stz     $b2
        lda     #$2000
        sta     $b4
        lda     $04e2
        and     #$0001
        beq     @skipIfVar04e2NoBits0001
        lda     #$0000
        sta     $b4
@skipIfVar04e2NoBits0001:
        stz     $b6
        lda     $04dc
        asl     a
        asl     a
        clc
        adc     #$04e6
        sta     $c0
        jsr     DrawNumber
@return:
        rts

; ------------------------------------------------------------------------------

; $8FEBE2-$8FEBEB (10 bytes)

D_8FEBE2:
        .incbin "assets/data/bank_8f/8febe2.bin", $0000, $0005
D_8FEBE7:
        .incbin "assets/data/bank_8f/8febe2.bin", $0005

; ------------------------------------------------------------------------------

; [ L_8FEBEC ]  $8FEBEC

L_8FEBEC:
.a16
.i16
        ldx     #$0000
@loop:
        lda     #$0008
        sta     $b0
        lda     f:D_8FEBE2,x
        and     #$00ff
        sta     $b2
        lda     #$0000
        cpx     $04da
        bne     @join
        lda     $04de
        bne     @join
        lda     #$2000
@join:
        sta     $b4
        stz     $b6
        phx
        jsr     DrawMessage
        plx
        inx
        cpx     #$0005
        bne     @loop
        ldx     #$0000
@loop2:
        lda     #$0008
        sta     $b0
        lda     f:D_8FEBE7,x
        and     #$00ff
        sta     $b2
        lda     #$0000
        cpx     $04dc
        bne     @join2
        lda     $04e2
        bne     @join2
        lda     #$2000
@join2:
        sta     $b4
        stz     $b6
        phx
        jsr     DrawMessage
        plx
        inx
        cpx     #$0005
        bne     @loop2
        rts

L_8FEC4D:
        ldx     #$0020
@countLoop:
        phx
        lda     #$0000
        sta     $b0
        lda     #$0100
        sta     $b2
        jsl     FadePaletteToBlack
        plx
        jsl     WaitFrame
        dex
        bne     @countLoop
        lda     #$0000
        sta     $b6
        stz     $b4
        stz     $b0
        jsl     QueueSound
        stz     wSendBg2Map
        stz     wSendBg3Map
        lda     $04da
        inc     a
        sta     wHandicap
        lda     $04dc
        inc     a
        sta     wHandicap+2
        rts

; ------------------------------------------------------------------------------

; [ L_8FEC89 ]  $8FEC89

L_8FEC89:
        lda     wHandicap
        dec     a
        sta     $04da
        lda     wHandicap+2
        dec     a
        sta     $04dc
        jsl     ClearBg3Map
        ldx     #$0000
        lda     #$0010
@loop:
        sta     $7fb000,x
        inx
        inx
        cpx     #$0800
        bne     @loop
        lda     #$001f
        sta     hTM
        lda     #$0001
        sta     wSendBg2Map
        sta     wSendBg3Map
        lda     #$e000
        sta     wOamBuf+$20
        lda     #$e000
        sta     wOamBuf+$24
        lda     #$e000
        sta     wOamBuf+$28
        lda     #$005a
        sta     $04d6
        stz     $04de
        stz     $04e2
        ldx     #$0000
@loop2:
        lda     #$0008
        sta     $b0
        txa
        sta     $b2
        lda     #$2000
        sta     $b4
        stz     $b6
        phx
        jsr     DrawMessage
        plx
        inx
        cpx     #$0007
        bne     @loop2
        lda     #$0008
        sta     $b0
        lda     #$0000
        sta     $b2
        lda     #.loword(MenuTextPal)
        sta     $c0
        shorta
        lda     #^MenuTextPal
        sta     $c2
        longa
        jsl     LoadPalette
        lda     #$0004
        sta     $b0
        lda     #$0040
        sta     $b2
        lda     #.loword(MenuPatternPal)
        sta     $c0
        shorta
        lda     #^MenuPatternPal
        sta     $c2
        longa
        jsl     LoadPalette
        lda     #$0010
        sta     $b0
        lda     #$0140
        sta     $b2
        lda     #.loword(D_8DF488)
        sta     $c0
        shorta
        lda     #^D_8DF488
        sta     $c2
        longa
        jsl     LoadPalette
        lda     #$000f
        sta     wINIDISP
        bra     @join
@loop3:
        jsl     WaitFrame
        lda     $04de
        beq     @join
        lda     $04e2
        beq     @join
        dec     $04d6
        bne     @join
        jmp     L_8FEC4D
@join:
        jsr     L_8FEB10
        jsr     L_8FEBEC
        jsr     L_8FEB35
        lda     $04de
        bne     @join4
        lda     wJoy1Press
        sta     $04e8
        and     #$0100
        beq     @join2
        inc     $04da
        lda     $04da
        cmp     #$0005
        bne     @join2
        dec     $04da
@join2:
        lda     $04e8
        and     #$0200
        beq     @join3
        dec     $04da
        bpl     @join3
        inc     $04da
@join3:
        lda     $04e8
        and     #$9080
        beq     @join4
        inc     $04de
        lda     #$0003
        sta     $04e0
        lda     #$000c
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
@join4:
        lda     $04e2
        bne     @join7
        lda     wJoy2Press
        sta     $04e8
        and     #$0100
        beq     @join5
        inc     $04dc
        lda     $04dc
        cmp     #$0005
        bne     @join5
        dec     $04dc
@join5:
        lda     $04e8
        and     #$0200
        beq     @join6
        dec     $04dc
        bpl     @join6
        inc     $04dc
@join6:
        lda     $04e8
        and     #$9080
        beq     @join7
        inc     $04e2
        lda     #$0003
        sta     $04e4
        lda     #$000c
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
@join7:
        jmp     @loop3

; ------------------------------------------------------------------------------

; $8FEE0F-$8FEE90 (130 bytes)

D_8FEE0F:
        .incbin "assets/data/bank_8f/8fee0f.bin", $0000, $0002
D_8FEE11:
        .incbin "assets/data/bank_8f/8fee0f.bin", $0002, $0002
D_8FEE13:
        .incbin "assets/data/bank_8f/8fee0f.bin", $0004, $003e
D_8FEE51:
        .incbin "assets/data/bank_8f/8fee0f.bin", $0042, $0002
D_8FEE53:
        .incbin "assets/data/bank_8f/8fee0f.bin", $0044, $0002
D_8FEE55:
        .incbin "assets/data/bank_8f/8fee0f.bin", $0046, $0002
D_8FEE57:
        .incbin "assets/data/bank_8f/8fee0f.bin", $0048
