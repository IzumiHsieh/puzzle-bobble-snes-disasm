; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: options.asm                                                          |
; |                                                                            |
; | description: option screens                                                |
; +----------------------------------------------------------------------------+

.segment "menu_code"

; ------------------------------------------------------------------------------

; [ L_8FA781 ]  $8FA781

L_8FA781:
.a16
        lda     #$0005
        sec
        sbc     $0538
        cmp     #$0004
        bcs     @a78e
        dec     a
@a78e:
        sta     $0b38
        lda     $053a
        sta     $0b3a
        lda     $053c
        asl     a
        inc     a
        sta     $0b3c
        lda     $0540
        sta     $0b3e
        lda     #$00fd
        sec
        sbc     $0b3e
        sta     $b0
        jsl     QueueSound
        rts

; ------------------------------------------------------------------------------

; [ L_8FA7B3 ]  $8FA7B3

L_8FA7B3:
        dec     $04e4
        bne     @a7dc
        inc     $04e6
        inc     $04e6
        inc     $04e6
        inc     $04e6
@a7c4:
        ldx     $04e6
        lda     f:D_8F8671,x
        bne     @a7d2
        stz     $04e6
        bra     @a7c4
@a7d2:
.i16
        sta     $04e2
        lda     f:D_8F8673,x
        sta     $04e4
@a7dc:
        lda     $052a
        bne     @a827
        ldx     #$0000
@a7e4:
        lda     #$e000
        sta     wOamBuf+$10,x
        lda     #$0000
        sta     wOamBuf+$12,x
        inx
        inx
        inx
        inx
        cpx     #$0010
        bne     @a7e4
        lda     #$0000
        sta     $b0
        lda     $04d8
        asl     a
        tay
        lda     $0534
        sta     $c0
        lda     #$008f
        sta     $c2
        lda     [$c0],y
        sta     $b2
        lda     $04e8
        sta     $b4
        stz     $b6
        lda     $04e2
        sta     $c0
        lda     #$008f
        sta     $c2
        jsl     L_8F84B8
        rts
@a827:
        dec     $04ec
        bne     @a850
        inc     $04ee
        inc     $04ee
        inc     $04ee
        inc     $04ee
@a838:
        ldx     $04ee
        lda     f:D_8F86AB,x
        bne     @a846
        stz     $04ee
        bra     @a838
@a846:
        sta     $04de
        lda     f:D_8F86AD,x
        sta     $04ec
@a850:
        lda     #$0020
        sta     $b0
        lda     #$0010
        sta     $b2
        lda     #$3030
        sta     $b4
        stz     $b6
        lda     $04e2
        sta     $c0
        lda     #$008f
        sta     $c2
        jsl     L_8F84B8
        lda     #$00b0
        sta     $b0
        lda     #$0010
        sta     $b2
        lda     #$3230
        sta     $b4
        lda     #$0004
        sta     $b6
        lda     $04de
        sta     $c0
        lda     #$008f
        sta     $c2
        jsl     L_8F84B8
        rts

; ------------------------------------------------------------------------------

; [ L_8FA892 ]  $8FA892

L_8FA892:
        jsl     L_8F810E
        lda     $04d8
        asl     a
        tay
        lda     $0536
        beq     @a8bc
        sta     $c4
        lda     #$008f
        sta     $c6
        lda     [$c4],y
        sta     $c0
        lda     $052e
        sta     $c4
        lda     [$c4],y
        sta     $b0
        lda     #$2010
        sta     $b4
        jsr     L_8F9780
@a8bc:
        rts

; ------------------------------------------------------------------------------

; [ L_8FA8BD ]  $8FA8BD

L_8FA8BD:
        lda     $052a
        bne     @a8f7
        lda     #$0006
        ldx     #$0000
        pha
@a8c9:
        lda     $052a
        inc     a
        inc     a
        inc     a
        sta     $b0
        lda     #$2000
        sta     $b4
        pla
        pha
        sta     $b2
        phx
        cpx     #$0006
        bne     @a8e2
        inx
        inx
@a8e2:
        lda     $0538,x
        sta     $b6
        jsr     L_8F969E
        plx
        pla
        inc     a
        pha
        inx
        inx
        cpx     #$0006
        bne     @a8c9
        pla
        rts
@a8f7:
        lda     #$0003
        ldx     #$0000
        pha
@a8fe:
        lda     $052a
        inc     a
        inc     a
        inc     a
        sta     $b0
        txa
        lsr     a
        lsr     a
        cmp     $04d8
        bne     @a913
        lda     #$2400
        bra     @a916
@a913:
        lda     #$2000
@a916:
        sta     $b4
        pla
        pha
        sta     $b2
        phx
        txa
        and     #$0002
        beq     @a92c
        txa
        lsr     a
        and     #$fffe
        tax
        lda     $0b20,x
@a92c:
        sta     $b6
        plx
        phx
        jsr     L_8F969E
        plx
        pla
        inc     a
        pha
        inx
        inx
        lda     $0530
        clc
        adc     #$0006
        asl     a
        sta     $b0
        cpx     $b0
        bne     @a8fe
        pla
        lda     #$0010
        ldx     #$0000
        pha
@a94f:
        lda     $052a
        inc     a
        inc     a
        inc     a
        sta     $b0
        txa
        lsr     a
        lsr     a
        cmp     $04f0
        bne     @a964
        lda     #$2400
        bra     @a967
@a964:
        lda     #$2000
@a967:
        sta     $b4
        pla
        pha
        sta     $b2
        phx
        txa
        and     #$0002
        beq     @a97d
        txa
        lsr     a
        and     #$fffe
        tax
        lda     $0b2c,x
@a97d:
        sta     $b6
        plx
        phx
        jsr     L_8F969E
        plx
        pla
        inc     a
        pha
        inx
        inx
        lda     $0532
        clc
        adc     #$0006
        asl     a
        sta     $b0
        cpx     $b0
        bne     @a94f
        pla
        rts

; ------------------------------------------------------------------------------

; [ L_8FA99A ]  $8FA99A

L_8FA99A:
        lda     #$0002
        sta     $b4
        lda     wJoy1Press
        and     #$9f80
        sta     $04e0
        beq     @a9b9
        lda     #$0078
        sta     $04e4
        stz     $04e6
        lda     #.loword(D_8F8A47)
        sta     $04e2
@a9b9:
        lda     wJoy2Press
        and     #$9f80
        sta     $04dc
        beq     @a9d3
        lda     #$0078
        sta     $04ec
        stz     $04ee
        lda     #.loword(D_8F8915)
        sta     $04de
@a9d3:
        lda     $052a
        beq     @a9db
        jmp     @aac1
@a9db:
        lda     $04e0
        and     $04d2
        sta     $04e0
        lda     $04dc
        and     $04d4
        sta     $04dc
        ora     $04e0
        sta     $04e0
        bne     @a9f8
        jmp     @aac0
@a9f8:
        lda     $04e0
        and     #$0800
        beq     @aa1c
        lda     #$000b
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        dec     $04d8
        bpl     @aa1c
        lda     $0530
        dec     a
        sta     $04d8
@aa1c:
        lda     $04e0
        and     #$0400
        beq     @aa42
        lda     #$000b
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        inc     $04d8
        lda     $04d8
        cmp     $0530
        bne     @aa42
        stz     $04d8
@aa42:
        lda     $04d8
        cmp     #$0003
        bcs     @aaa2
        lda     $04e0
        and     #$0200
        beq     @aa75
        lda     $04d8
        asl     a
        tax
        lda     $0538,x
        dec     a
        bpl     @aa62
        lda     f:D_8FA72B,x
        dec     a
@aa62:
        sta     $0538,x
        lda     #$000b
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
@aa75:
        lda     $04e0
        and     #$8180
        beq     @aaa2
        lda     $04d8
        asl     a
        tax
        lda     $0538,x
        inc     a
        cmp     f:D_8FA72B,x
        bcc     @aa8f
        lda     #$0000
@aa8f:
        sta     $0538,x
        lda     #$000b
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
@aaa2:
        lda     $04e0
        and     #$9080
        beq     @aac0
        stz     $b4
        lda     $04d8
        cmp     #$0004
        beq     @aac0
        inc     $b4
        cmp     #$0003
        beq     @aac0
        inc     $b4
        jsr     L_8FA781
@aac0:
        rts
@aac1:
        lda     $04e0
        bne     @aac9
        jmp     @ab89
@aac9:
        lda     $04e0
        and     #$0800
        beq     @aaed
        lda     #$000b
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        dec     $04d8
        bpl     @aaed
        lda     $0530
        dec     a
        sta     $04d8
@aaed:
        lda     $04e0
        and     #$0400
        beq     @ab13
        lda     #$000b
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        inc     $04d8
        lda     $04d8
        cmp     $0530
        bne     @ab13
        stz     $04d8
@ab13:
        lda     $04d8
        cmp     #$0006
        beq     @ab73
        lda     $04e0
        and     #$0200
        beq     @ab46
        lda     #$000b
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        lda     $04d8
        asl     a
        tax
        lda     $0b20,x
        dec     a
        bpl     @ab43
        lda     f:D_8FA735,x
        dec     a
@ab43:
        sta     $0b20,x
@ab46:
        lda     $04e0
        and     #$8180
        beq     @ab73
        lda     #$000b
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        lda     $04d8
        asl     a
        tax
        lda     $0b20,x
        inc     a
        cmp     f:D_8FA735,x
        bcc     @ab70
        lda     #$0000
@ab70:
        sta     $0b20,x
@ab73:
        lda     $04e0
        and     #$9080
        beq     @ab89
        stz     $b4
        lda     $04d8
        cmp     #$0006
        beq     @ab89
        inc     $b4
        inc     $b4
@ab89:
        lda     $04dc
        bne     @ab91
        jmp     @ac51
@ab91:
        lda     $04dc
        and     #$0800
        beq     @abb5
        lda     #$000b
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        dec     $04f0
        bpl     @abb5
        lda     $0532
        dec     a
        sta     $04f0
@abb5:
        lda     $04dc
        and     #$0400
        beq     @abdb
        lda     #$000b
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        inc     $04f0
        lda     $04f0
        cmp     $0532
        bne     @abdb
        stz     $04f0
@abdb:
        lda     $04f0
        cmp     #$0006
        beq     @ac3b
        lda     $04dc
        and     #$0200
        beq     @ac0e
        lda     #$000b
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        lda     $04f0
        asl     a
        tax
        lda     $0b2c,x
        dec     a
        bpl     @ac0b
        lda     f:D_8FA735,x
        dec     a
@ac0b:
        sta     $0b2c,x
@ac0e:
        lda     $04dc
        and     #$8180
        beq     @ac3b
        lda     #$000b
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        lda     $04f0
        asl     a
        tax
        lda     $0b2c,x
        inc     a
        cmp     f:D_8FA735,x
        bcc     @ac38
        lda     #$0000
@ac38:
        sta     $0b2c,x
@ac3b:
        lda     $04dc
        and     #$9080
        beq     @ac51
        stz     $b4
        lda     $04f0
        cmp     #$0006
        beq     @ac51
        inc     $b4
        inc     $b4
@ac51:
        rts
