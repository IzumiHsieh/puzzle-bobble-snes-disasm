; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: vs_menu.asm                                                          |
; |                                                                            |
; | description: VS character select and match result (tentative)              |
; +----------------------------------------------------------------------------+

.segment "menu_code"

; ------------------------------------------------------------------------------

; [ L_8FE38E ]  $8FE38E

L_8FE38E:
.a16
        lda     $04d2
        eor     #$ffff
        and     wCpuLevel
        sta     $be
        beq     @e39d
        inc     $be
@e39d:
        lda     $04d4
        eor     #$ffff
        and     wCpuLevel+2
        inc     a
        sta     $bc
        lda     $be
        sta     $b0
        asl     a
        clc
        adc     $04e0
        asl     a
        tax
        lda     f:D_8FE35A,x
        sta     $b2
        lda     $051a
        asl     a
        sta     $b4
        jsr     L_8F9893
        lda     $bc
        sta     $b0
        asl     a
        clc
        adc     $04e4
        asl     a
        tax
        lda     f:D_8FE35A,x
        sta     $b2
        lda     $051a
        asl     a
        inc     a
        sta     $b4
        jsr     L_8F9893
        rts

; ------------------------------------------------------------------------------

; [ L_8FE3DF ]  $8FE3DF

L_8FE3DF:
        lda     wCpuLevel
        ora     wCpuLevel+2
        cmp     #$000b
        beq     @e455
        lda     $04de
        and     $04d2
        sta     $b0
        lda     $04e2
        and     $04d4
        ora     $b0
        beq     @e404
        lda     $04e6
        cmp     #$0002
        bcs     @e455
@e404:
        lda     $051a
        bne     @e455
        clc
        adc     #$0006
        sta     $b0
        stz     $b2
        lda     $be
        sta     $b6
        lda     $04e6
        beq     @e424
        cmp     #$0004
        beq     @e424
        lda     #$0000
        bra     @e427
@e424:
        lda     #$2000
@e427:
        sta     $b4
        jsr     L_8F969E
        lda     $051a
        clc
        adc     #$0006
        sta     $b0
        lda     #$0001
        sta     $b2
        lda     $bc
        sta     $b6
        lda     $04e6
        beq     @e44d
        cmp     #$0004
        beq     @e44d
        lda     #$0000
        bra     @e450
@e44d:
        lda     #$2000
@e450:
        sta     $b4
        jsr     L_8F969E
@e455:
        rts

; ------------------------------------------------------------------------------

; [ L_8FE456 ]  $8FE456

L_8FE456:
        stz     $04ea
        stz     $04ec
        lda     $0960
        sta     $b0
        jsl     L_8F85C4
        lda     $b2
        sta     $051c
        lda     $0962
        sta     $b0
        jsl     L_8F85C4
        lda     $b2
        sta     $051e
        lda     $051c
        sta     $b0
        lda     $051e
        sta     $b2
        lda     $096c
        sta     $b4
        jsl     L_8F8626
        lda     $b2
        cmp     #$0032
        bcc     @e494
        inc     $b0
@e494:
        jsl     L_8F856F
        lda     $b2
        sta     $04ea
        lda     $051e
        sta     $b0
        lda     $051c
        sta     $b2
        lda     $096c
        sta     $b4
        jsl     L_8F8626
        lda     $b2
        cmp     #$0032
        bcc     @e4b9
        inc     $b0
@e4b9:
        jsl     L_8F856F
        lda     $b2
        sta     $04ec
        lda     $096c
        sta     $b0
        jsl     L_8F856F
        lda     $b2
        sta     $04ee
        lda     $04ea
        sta     $b0
        lda     #$0002
        sta     $b2
        lda     #$2000
        sta     $b4
        lda     #$ffff
        sta     $b6
        lda     #$048c
        sta     $c0
        jsr     L_8F970A
        lda     $04ec
        sta     $b0
        lda     #$0002
        sta     $b2
        lda     #$2000
        sta     $b4
        lda     #$ffff
        sta     $b6
        lda     #$04ac
        sta     $c0
        jsr     L_8F970A
        lda     $0960
        sta     $b0
        lda     #$0001
        sta     $b2
        lda     #$2000
        sta     $b4
        lda     #$0000
        sta     $b6
        lda     #$03c4
        sta     $c0
        jsr     L_8F970A
        lda     $0962
        sta     $b0
        lda     #$0001
        sta     $b2
        lda     #$2000
        sta     $b4
        lda     #$0000
        sta     $b6
        lda     #$03cc
        sta     $c0
        jsr     L_8F970A
        lda     $04ee
        sta     $b0
        lda     #$0001
        sta     $b2
        lda     #$2000
        sta     $b4
        lda     #$0000
        sta     $b6
        lda     #$03d4
        sta     $c0
        jsr     L_8F970A
        lda     $0962
        sta     $b0
        lda     #$0001
        sta     $b2
        lda     #$2000
        sta     $b4
        lda     #$0000
        sta     $b6
        lda     #$03e4
        sta     $c0
        jsr     L_8F970A
        lda     $0960
        sta     $b0
        lda     #$0001
        sta     $b2
        lda     #$2000
        sta     $b4
        lda     #$0000
        sta     $b6
        lda     #$03ec
        sta     $c0
        jsr     L_8F970A
        lda     $04ee
        sta     $b0
        lda     #$0001
        sta     $b2
        lda     #$2000
        sta     $b4
        lda     #$0000
        sta     $b6
        lda     #$03f4
        sta     $c0
        jsr     L_8F970A
        rts

; ------------------------------------------------------------------------------

; [ L_8FE5B1 ]  $8FE5B1

L_8FE5B1:
.i16
        lda     $051a
        beq     @e5e2
        ldx     #$0000
        lda     #$0010
@e5bc:
        sta     $7fb000,x
        inx
        inx
        cpx     #$0800
        bne     @e5bc
        lda     $04da
        asl     a
        tax
        lda     f:D_8FE38A,x
        sta     $c0
        lda     #$0004
        sta     $b0
        lda     #$2010
        sta     $b4
        jsr     L_8F9780
        jsr     L_8FE38E
@e5e2:
        rts

; ------------------------------------------------------------------------------

; [ L_8FE5E3 ]  $8FE5E3

L_8FE5E3:
        lda     $04e6
        beq     @e61b
        cmp     #$0002
        beq     @e61c
        cmp     #$0004
        beq     @e61b
        cmp     #$0001
        beq     @e5ff
        inc     $0362
        inc     $0362
        bra     @e605
@e5ff:
        dec     $0362
        dec     $0362
@e605:
        lda     $0362
        and     #$01ff
        beq     @e612
        cmp     #$0121
        bcs     @e61b
@e612:
        inc     $04e6
        lda     #$001e
        sta     $04d8
@e61b:
        rts
@e61c:
        dec     $04d8
        bne     @e65d
        stz     $04e0
        stz     $04e4
        lda     $04de
        and     $04d2
        sta     $b0
        lda     $04e2
        and     $04d4
        ora     $b0
        bne     @e65e
        lda     $04d2
        inc     a
        clc
        adc     wCpuLevel
        sta     wCpuLevel
        lda     $04d4
        inc     a
        clc
        adc     wCpuLevel+2
        sta     wCpuLevel+2
        ora     wCpuLevel
        cmp     #$000b
        beq     @e65e
        jsr     L_8FE38E
        inc     $04e6
@e65d:
        rts
@e65e:
        lda     #$0004
        sta     $04e6
        lda     #$0020
        sta     $04d6
        rts

L_8FE66B:
        lda     wCpuLevel
        ora     wCpuLevel+2
        ora     $04de
        ora     $04e2
        bne     @e67c
        jmp     @e70c
@e67c:
        ldx     #$0020
@e67f:
        phx
        lda     #$0000
        sta     $b0
        lda     #$0100
        sta     $b2
        jsl     L_8F8410
        plx
        jsl     L_8584A5
        dex
        bne     @e67f
        lda     wCpuLevel
        ora     wCpuLevel+2
        bne     @e6ab
        lda     #$0000
        sta     $b6
        stz     $b4
        stz     $b0
        jsl     QueueSound
@e6ab:
        stz     $0370
        stz     $0372
        lda     $04de
        and     $04d2
        sta     $b0
        lda     $04e2
        and     $04d4
        ora     $b0
        bne     @e6e6
        lda     $051a
        bne     @e6e6
        lda     $04e6
        cmp     #$0003
        bcs     @e6e6
        lda     $04d2
        inc     a
        clc
        adc     wCpuLevel
        sta     wCpuLevel
        lda     $04d4
        inc     a
        clc
        adc     wCpuLevel+2
        sta     wCpuLevel+2
@e6e6:
        lda     wCpuLevel
        ora     wCpuLevel+2
        sta     $b0
        cmp     #$000b
        beq     @e71d
        lda     $051a
        bne     @e70c
        lda     $04d2
        and     $04de
        sta     $b0
        lda     $04d4
        and     $04e2
        ora     $b0
        sta     $b0
        bra     @e71d
@e70c:
        lda     $04da
        sta     $b0
        bne     @e75a
        jsr     L_8FEC89
        stz     wINIDISP
        stz     $b0
        bra     @e76f
@e71d:
        lda     $b0
        beq     @e76f
        lda     $04de
        and     $04d2
        sta     $b0
        lda     $04e2
        and     $04d4
        ora     $b0
        beq     @e756
        lda     #$0001
        sta     $b0
        lda     $04d4
        sta     $b2
        jsl     L_8FB164
        lda     $b0
        bne     @e76f
        lda     $04d4
        sta     $b2
        stz     $b4
        stz     $b6
        jsl     L_8FE770
        stz     $b0
        bra     @e76f
@e756:
        jsl     VersusEnding
@e75a:
        lda     #$0024
        sta     $b6
        stz     $b4
        stz     $b0
        jsl     QueueSound
        jsl     L_8FF281
        stz     $b0
        dec     $b0
@e76f:
        rtl

; ------------------------------------------------------------------------------

; [ L_8FE770 ]  $8FE770

L_8FE770:
        lda     #$ffff
        sta     $04d2
        sta     $04d4
        lda     wCpuLevel
        ora     wCpuLevel+2
        beq     @e784
        lda     #$ffff
@e784:
        inc     a
        sta     $051a
        bne     @e795
        lda     $b2
        sta     $04d4
        eor     #$ffff
        sta     $04d2
@e795:
        lda     $b4
        sta     $04de
        sta     $04e0
        lda     $b6
        sta     $04e2
        sta     $04e4
        lda     $051a
        bne     @e7bd
        lda     $b4
        eor     $b6
        bne     @e7bd
        lda     $04d4
        beq     @e7ba
        stz     $04e0
        bra     @e7bd
@e7ba:
        stz     $04e4
@e7bd:
        stz     $04e6
        lda     $b4
        ora     $b6
        bne     @e7d2
        inc     $04e6
        inc     $04e6
        inc     $04e6
        inc     $04e6
@e7d2:
        jsr     L_8F9904
        shorta
        lda     #$52
        sta     hBG1SC
        longa
        lda     #.loword(Gfx_8EA253)
        sta     $c0
        stz     $c4
        lda     #$0075
        sta     $b0
        shorta
        lda     #^Gfx_8EA253
        sta     $c2
        lda     #$7f
        sta     $c6
        longa
        jsl     DecompressGfx
        lda     #$0ea0
        sta     $b0
        lda     #$0000
        sta     $c0
        lda     #$3df0
        sta     $c4
        shorta
        lda     #$7f
        sta     $c2
        longa
        jsl     L_8F818F
        lda     #$0010
        sta     $b0
        lda     #$00a0
        sta     $b2
        lda     #.loword(D_8EB78C)
        sta     $c0
        shorta
        lda     #^D_8EB78C
        sta     $c2
        longa
        jsl     L_8F81E4
        lda     #.loword(Gfx_8DF323)
        sta     $c0
        stz     $c4
        lda     #$0020
        sta     $b0
        shorta
        lda     #^Gfx_8DF323
        sta     $c2
        lda     #$7f
        sta     $c6
        longa
        jsl     DecompressGfx
        lda     #$0400
        sta     $b0
        lda     #$0000
        sta     $c0
        lda     #$6000
        sta     $c4
        shorta
        lda     #$7f
        sta     $c2
        longa
        jsl     L_8F818F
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
        jsl     L_8F81E4
        lda     #$2400
        sta     wOamBuf+$22
        lda     #$2402
        sta     wOamBuf+$26
        lda     #$2404
        sta     wOamBuf+$2a
        lda     $051a
        bne     @e8ad
        lda     #$7070
        sta     wOamBuf+$20
        lda     #$7080
        sta     wOamBuf+$24
        lda     #$7090
        sta     wOamBuf+$28
        bra     @e8bf
@e8ad:
        lda     #$5070
        sta     wOamBuf+$20
        lda     #$5080
        sta     wOamBuf+$24
        lda     #$5090
        sta     wOamBuf+$28
@e8bf:
        stz     $04f0
        lda     #$0008
        sta     $04ec
        lda     #$0008
        sta     $04ee
@e8ce:
        lda     #$0004
        sta     $b0
        sta     $b2
        lda     #$0810
        sta     $b4
        stz     $b6
        lda     $04f0
        sta     $c4
        lda     #.loword(D_89CA89)
        sta     $c0
        lda     #^D_89CA89
        sta     $c2
        jsl     L_8F82A7
        lda     $04f0
        clc
        adc     #$0008
        sta     $04f0
        dec     $04ec
        bne     @e8ce
        lda     $04f0
        clc
        adc     #$00c0
        sta     $04f0
        lda     #$0008
        sta     $04ec
        dec     $04ee
        bne     @e8ce
        shorta
        lda     #$80
        sta     hVMAIN
        longa
        lda     #$5000
        sta     hVMADDL
        ldx     #$0000
        ldy     #$0000
@e928:
        lda     #$0010
        sta     hVMDATAL
        inx
        iny
        iny
        cpx     #$0400
        bne     @e928
        lda     #$0020
        sta     $b0
        lda     #$001c
        sta     $b2
        lda     #$3410
        sta     $b4
        lda     #$0000
        sta     $b6
        lda     #.loword(D_8EB08C)
        sta     $c0
        shorta
        lda     #^D_8EB08C
        sta     $c2
        longa
        lda     #$5480
        sta     $c4
        jsl     L_8F8206
        lda     $04de
        ora     $04e2
        bne     @e975
        lda     #$0026
        sta     $b6
        stz     $b4
        stz     $b0
        jsl     QueueSound
@e975:
        stz     $04d6
        stz     $04da
        lda     $051a
        beq     @e9cd
        jsr     L_8F97B2
        lda     $04de
        ora     $04e2
        bne     @e98e
        jmp     L_8FE66B
@e98e:
        ldx     #$0000
@e991:
        lda     #$0007
        sta     $b0
        txa
        sta     $b2
        lda     #$2000
        sta     $b4
        stz     $b6
        phx
        jsr     L_8F969E
        plx
        inx
        cpx     #$0006
        bne     @e991
        stz     $04e0
        stz     $04e4
        lda     $04de
        sta     $04e0
        lda     $04e2
        sta     $04e4
        cmp     $04de
        beq     @e9c4
        bra     @e9ca
@e9c4:
        stz     $04e0
        stz     $04e4
@e9ca:
        jsr     L_8FE456
@e9cd:
        jsl     L_8584A5
        jsr     L_8FE38E
        lda     #$000f
        sta     wINIDISP
        jmp     @ea63
@e9dd:
        jsl     L_8584A5
        lda     wJoy1Press
        and     $04d2
        and     #$9080
        bne     @e9f7
        lda     wJoy2Press
        and     $04d4
        and     #$9080
        beq     @ea63
@e9f7:
        lda     $051a
        bne     @ea04
        lda     $04e6
        cmp     #$0003
        bcc     @ea07
@ea04:
        jmp     L_8FE66B
@ea07:
        lda     #$000c
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        ldx     #$001e
@ea1a:
        jsl     L_8584A5
        dex
        bne     @ea1a
        stz     $04e0
        stz     $04e4
        lda     $04de
        and     $04d2
        sta     $b0
        lda     $04e2
        and     $04d4
        ora     $b0
        bne     @ea04
        lda     #$0003
        sta     $04e6
        stz     $04d6
        lda     $04d2
        inc     a
        clc
        adc     wCpuLevel
        sta     wCpuLevel
        lda     $04d4
        inc     a
        clc
        adc     wCpuLevel+2
        sta     wCpuLevel+2
        ora     wCpuLevel
        cmp     #$000b
        beq     @ea04
        jsr     L_8FE38E
@ea63:
        lda     $04e6
        cmp     #$0001
        beq     @ea91
        cmp     #$0003
        beq     @ea91
        lda     $051a
        bne     @ea91
        inc     $04d6
        lda     $04d6
        cmp     #$005a
        bne     @ea91
        stz     $04d6
        inc     $04e6
        lda     $04e6
        cmp     #$0005
        bne     @ea91
        jmp     L_8FE66B
@ea91:
        lda     $051a
        bne     @ea99
        jmp     @ead0
@ea99:
        lda     wJoy1Press
        and     $04d2
        sta     $04e8
        lda     wJoy2Press
        and     $04d4
        ora     $04e8
        and     #$0300
        sta     $04e8
        bne     @eab6
        jmp     @ead0
@eab6:
        lda     #$000b
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        lda     $04da
        inc     a
        and     #$0001
        sta     $04da
@ead0:
        jsr     L_8FE5B1
        jsr     L_8FE5E3
        jsr     L_8FE3DF
        jmp     @e9dd

; ------------------------------------------------------------------------------

; $8FEADC-$8FEB0F (52 bytes)

D_8FEADC:
        .incbin "assets/data/bank_8f/8feadc.bin"
