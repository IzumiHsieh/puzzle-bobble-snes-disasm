; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: ending_scenes.asm                                                    |
; |                                                                            |
; | description: ending scenes                                                 |
; +----------------------------------------------------------------------------+

.segment "menu_code"

; ------------------------------------------------------------------------------

; $8FC4BA-$8FC4F9 (64 bytes)

EndingPanels:
        .incbin "assets/data/bank_8f/8fc4ba.bin"

; ------------------------------------------------------------------------------

; [ DrawEndingPanel ]  $8FC4FA

DrawEndingPanel:
.a16
.i16
        lda     $b0
        asl     a
        asl     a
        asl     a
        asl     a
        sta     $04dc
        clc
        adc     #.loword(EndingPanels)
        sta     $d0
        lda     #^EndingPanels
        sta     $d2
        jsl     L_8F810E
        lda     #$0800
        sta     $b4
        ldy     #$0000
        lda     [$d0],y
        sta     $c4
        iny
        iny
        lda     [$d0],y
        sta     $b0
        iny
        iny
        lda     [$d0],y
        sta     $b2
        iny
        iny
        lda     [$d0],y
        sta     $c0
        iny
        iny
        lda     [$d0],y
        sta     $c2
        stz     $b6
        jsl     L_8F82A7
        lda     #$5000
        sta     $037e
        lda     #$ffff
        sta     $0374
        lda     #$0800
        sta     $0376
        lda     #$0001
        sta     $0378
        lda     #$0080
        sta     $037a
        lda     #$2118
        sta     $037c
        lda     #$b000
        sta     $0380
        lda     #$007f
        sta     $0382
        lda     #$0020
        sta     $b0
        lda     #$0040
        sta     $b2
        lda     #$0000
        sta     $b4
        jsl     L_8F81F7
        rts

; ------------------------------------------------------------------------------

; [ L_8FC580 ]  $8FC580

L_8FC580:
        rts

; ------------------------------------------------------------------------------

; [ L_8FC581 ]  $8FC581

L_8FC581:
        lda     $04d2
        bne     @c58c
        jsr     DrawEndingPanel
        jmp     @c5d8
@c58c:
        lda     $04d2
        cmp     #$0348
        bne     @c5a0
        jsr     L_8FC580
        stz     $04d2
        inc     $04d4
        jmp     @c5db
@c5a0:
        lda     $04d2
        cmp     #$0020
        bcs     @c5c5
        lda     #$0040
        sta     $b0
        lda     #$0010
        sta     $b2
        lda     #.loword(D_8ADF6D)
        sta     $c0
        shorta
        lda     #^D_8ADF6D
        sta     $c2
        longa
        jsl     L_8F83B5
        bra     @c5d8
@c5c5:
        cmp     #$0328
        bcc     @c5d8
        lda     #$0040
        sta     $b0
        lda     #$0010
        sta     $b2
        jsl     L_8F8410
@c5d8:
        inc     $04d2
@c5db:
        rts

; ------------------------------------------------------------------------------

; $8FC5DC-$8FC63B (96 bytes)

D_8FC5DC:
        .incbin "assets/data/bank_8f/8fc5dc.bin", $0000, $0010
D_8FC5EC:
        .incbin "assets/data/bank_8f/8fc5dc.bin", $0010, $0010
D_8FC5FC:
        .incbin "assets/data/bank_8f/8fc5dc.bin", $0020

; ------------------------------------------------------------------------------

; [ L_8FC63C ]  $8FC63C

L_8FC63C:
.a16
.i16
        jsl     L_8F810E
        stz     $b6
        lda     #$0004
        sta     $b0
        lda     #$0007
        sta     $b2
        lda     #$0800
        sta     $b4
        lda     #.loword(D_8AD66B)
        sta     $c0
        shorta
        lda     #^D_8AD66B
        sta     $c2
        longa
        lda     #$01f4
        sta     $c4
        jsl     L_8F82A7
        stz     $b6
        lda     #$0004
        sta     $b0
        lda     #$0007
        sta     $b2
        lda     #$0800
        sta     $b4
        lda     #.loword(D_8AD66B)
        sta     $c0
        shorta
        lda     #^D_8AD66B
        sta     $c2
        longa
        lda     #$020c
        sta     $c4
        jsl     L_8F82A7
        stz     $b6
        lda     #$0004
        sta     $b0
        lda     #$0007
        sta     $b2
        lda     #$0800
        sta     $b4
        lda     #.loword(D_8AD66B)
        sta     $c0
        shorta
        lda     #^D_8AD66B
        sta     $c2
        longa
        lda     #$0214
        sta     $c4
        jsl     L_8F82A7
        stz     $b6
        lda     #$0004
        sta     $b0
        lda     #$0007
        sta     $b2
        lda     #$0800
        sta     $b4
        lda     #.loword(D_8AD6A3)
        sta     $c0
        shorta
        lda     #^D_8AD6A3
        sta     $c2
        longa
        lda     #$021c
        sta     $c4
        jsl     L_8F82A7
        stz     $b6
        lda     #$0004
        sta     $b0
        lda     #$0007
        sta     $b2
        lda     #$0800
        sta     $b4
        lda     #.loword(D_8AD66B)
        sta     $c0
        shorta
        lda     #^D_8AD66B
        sta     $c2
        longa
        lda     #$0224
        sta     $c4
        jsl     L_8F82A7
        stz     $b6
        lda     #$0004
        sta     $b0
        lda     #$0007
        sta     $b2
        lda     #$0800
        sta     $b4
        lda     #.loword(D_8AD66B)
        sta     $c0
        shorta
        lda     #^D_8AD66B
        sta     $c2
        longa
        lda     #$022c
        sta     $c4
        jsl     L_8F82A7
        stz     $b6
        lda     #$0004
        sta     $b0
        lda     #$0007
        sta     $b2
        lda     #$0800
        sta     $b4
        lda     #.loword(D_8AD66B)
        sta     $c0
        shorta
        lda     #^D_8AD66B
        sta     $c2
        longa
        lda     #$0234
        sta     $c4
        jsl     L_8F82A7
        stz     $b6
        lda     #$0014
        sta     $b0
        lda     #$0001
        sta     $b2
        lda     #$0800
        sta     $b4
        lda     #.loword(D_8AD58B)
        sta     $c0
        shorta
        lda     #^D_8AD58B
        sta     $c2
        longa
        lda     #$03cc
        sta     $c4
        jsl     L_8F82A7
        lda     #$5000
        sta     $037e
        lda     #$ffff
        sta     $0374
        lda     #$0800
        sta     $0376
        lda     #$0001
        sta     $0378
        lda     #$0080
        sta     $037a
        lda     #$2118
        sta     $037c
        lda     #$b000
        sta     $0380
        lda     #$007f
        sta     $0382
        lda     #$0020
        sta     $b0
        lda     #$0040
        sta     $b2
        lda     #.loword(D_8ADE6D)
        sta     $c0
        shorta
        lda     #^D_8ADE6D
        sta     $c2
        longa
        jsl     L_8F81E4
        lda     #$0010
        sta     $b0
        lda     #$0100
        sta     $b2
        lda     #.loword(D_8DECB9)
        sta     $c0
        shorta
        lda     #^D_8DECB9
        sta     $c2
        longa
        jsl     L_8F81E4
        lda     #$0040
        sta     $b0
        lda     #$0120
        sta     $b2
        lda     #.loword(D_82D2FF)
        sta     $c0
        shorta
        lda     #^D_82D2FF
        sta     $c2
        longa
        jsl     L_8F81E4
        lda     #$0010
        sta     $b0
        lda     #$01c0
        sta     $b2
        lda     #.loword(ObjPalBob)
        sta     $c0
        shorta
        lda     #^ObjPalBob
        sta     $c2
        longa
        jsl     L_8F81E4
        lda     #$0010
        sta     $b0
        lda     #$01e0
        sta     $b2
        lda     #.loword(D_83EAC2)
        sta     $c0
        shorta
        lda     #^D_83EAC2
        sta     $c2
        longa
        jsl     L_8F81E4
        shorta
        lda     #$33
        sta     hW12SEL
        stz     hW34SEL
        sta     hWOBJSEL
        stz     hWBGLOG
        stz     hWOBJLOG
        lda     #$13
        sta     hTMW
        lda     #$01
        sta     hDMAP7
        lda     #$26
        sta     hBBAD7
        lda     #$8f
        sta     hA1B7
        longa
        lda     #.loword(D_8FC5DC)
        sta     hA1TL7
        lda     #$0080
        sta     $03b8
        lda     #$007e
        sta     $04dc
        lda     #$0002
        sta     $04de
        lda     #$056a
        sta     $04e0
        lda     #$0016
        sta     $04e2
        stz     $04e4
        lda     #$001c
        sta     $04e6
        stz     $04e8
        lda     #$0002
        sta     $04ea
        lda     #$0002
        sta     $04ec
        ldx     #$0010
        lda     #$0000
@c89a:
        sta     $051a,x
        dey
        dey
        bcs     @c89a
        stz     $051a
        stz     $051c
        stz     $051e
        stz     $0520
        stz     $0522
        lda     #$005a
        sta     $0524
        lda     #$006a
        sta     $0526
        stz     $0528
        stz     $0538
        ldx     #$0000
@c8c5:
        lda     f:D_8FC5FC,x
        sta     $053a,x
        inx
        inx
        cpx     #$0040
        bcc     @c8c5
        lda     #$0202
        sta     wOamHiBuf+8
        stz     wOamHiBuf+$10
        stz     wOamHiBuf+$12
        rts

; ------------------------------------------------------------------------------

; [ L_8FC8E0 ]  $8FC8E0

L_8FC8E0:
        jsl     L_8F810E
        lda     #$00e0
        sta     $b0
        lda     #$0040
        sta     $b2
        lda     #$0000
        sta     $b4
        jsl     L_8F81F7
        lda     #$e000
        ldx     #$0000
@c8fd:
        sta     wOamBuf,x
        stz     wOamBuf+2,x
        inx
        inx
        inx
        inx
        cpx     #$0200
        bcc     @c8fd
        lda     #$aaaa
@c90f:
        sta     wOamBuf,x
        inx
        inx
        cpx     #$0208
        bcc     @c90f
        rts

; ------------------------------------------------------------------------------

; [ L_8FC91A ]  $8FC91A

L_8FC91A:
        shorta
        stz     hW12SEL
        stz     hW34SEL
        stz     hWOBJSEL
        stz     hWBGLOG
        stz     hWOBJLOG
        stz     hTMW
        longa
        stz     $03b8
        stz     $0370
        rts

; ------------------------------------------------------------------------------

; [ L_8FC937 ]  $8FC937

L_8FC937:
        php
        phb
        shorta
        lda     #$80
        pha
        plb
        longa
        ldx     $04dc
        lda     f:D_80AC5A,x
        clc
        adc     #.loword(D_8392C2)
        sta     $0380
        lda     #^D_8392C2
        sta     $0382
        lda     #$6e00
        sta     $037e
        lda     #$ffff
        sta     $0374
        lda     #$0160
        sta     $0376
        lda     #$0001
        sta     $0378
        lda     #$0080
        sta     $037a
        lda     #$2118
        sta     $037c
        ldx     $04e0
        ldy     #$0000
@c97f:
        lda     f:D_80AD5A,x
        clc
        adc     #$3858
        sta     wOamBuf+$100,y
        inx
        inx
        iny
        iny
        tya
        lsr     a
        lsr     a
        clc
        adc     #$3ee0
        cpx     #$0580
        bcc     @c99d
        ora     #$4000
@c99d:
        sta     wOamBuf+$100,y
        iny
        iny
        cpy     #$002c
        bcc     @c97f
        shorta
        lda     #$83
        pha
        plb
        longa
        ldy     $04e4
        ldx     #$0318
        clc
        lda     .loword(D_839002),y
        adc     #$2f17
        sta     $7fb004,x
        lda     .loword(D_839004),y
        adc     #$2f17
        sta     $7fb042,x
        lda     .loword(D_839006),y
        adc     #$2f17
        sta     $7fb044,x
        lda     .loword(D_839008),y
        adc     #$2f17
        sta     $7fb080,x
        lda     .loword(D_83900A),y
        adc     #$2f17
        sta     $7fb082,x
        lda     .loword(D_83900C),y
        adc     #$2f17
        sta     $7fb084,x
        lda     .loword(D_83900E),y
        adc     #$2f17
        sta     $7fb00a,x
        lda     .loword(D_839010),y
        adc     #$2f17
        sta     $7fb00c,x
        lda     .loword(D_839012),y
        adc     #$2f17
        sta     $7fb04a,x
        lda     .loword(D_839014),y
        adc     #$2f17
        sta     $7fb04c,x
        lda     .loword(D_839016),y
        adc     #$2f17
        sta     $7fb04e,x
        lda     .loword(D_839018),y
        adc     #$2f17
        sta     $7fb08a,x
        lda     .loword(D_83901A),y
        adc     #$2f17
        sta     $7fb08c,x
        lda     .loword(D_83901C),y
        adc     #$2f17
        sta     $7fb08e,x
        plb
        plp
        ldx     $04e8
        lda     f:D_8F86D5,x
        sta     $c0
        lda     #$008f
        sta     $c2
        lda     #$0085
        sta     $b0
        lda     #$0050
        sta     $b2
        lda     #$3120
        sta     $b4
        lda     #$0020
        sta     $b6
        jsl     L_8F84B8
        lda     $04e0
        clc
        adc     $04e2
        sta     $04e0
        lda     wFrameCounter
        and     #$0001
        bne     @ca7f
        jmp     @cab1
@ca7f:
        lda     $04e8
        clc
        adc     $04ea
        bmi     @ca92
        cmp     #$0010
        bcc     @ca95
        lda     #$0000
        bra     @ca95
@ca92:
        lda     #$000e
@ca95:
        sta     $04e8
        lda     $04e6
        clc
        adc     $04e4
        bmi     @caab
        cmp     #$02a0
        bcc     @caae
        lda     #$0000
        bra     @caae
@caab:
        lda     #$0284
@caae:
        sta     $04e4
@cab1:
        lda     $04dc
        clc
        adc     $04de
        sta     $04dc
        cmp     #$0008
        beq     @cac5
        cmp     #$00f8
        bne     @caed
@cac5:
        lda     $04ea
        eor     #$ffff
        inc     a
        sta     $04ea
        lda     $04de
        eor     #$ffff
        inc     a
        sta     $04de
        lda     $04e2
        eor     #$ffff
        inc     a
        sta     $04e2
        lda     $04e6
        eor     #$ffff
        inc     a
        sta     $04e6
@caed:
        rts

; ------------------------------------------------------------------------------

; [ L_8FCAEE ]  $8FCAEE

L_8FCAEE:
        lda     wFrameCounter
        and     #$0007
        beq     @caf9
        jmp     @cbdd
@caf9:
        ldx     $04ec
        lda     f:D_8F86E5,x
        sta     $c0
        lda     #$008f
        sta     $c2
        lda     #$0058
        sta     $b0
        lda     #$0050
        sta     $b2
        lda     #$3d20
        sta     $b4
        lda     #$0024
        sta     $b6
        jsl     L_8F84B8
        ldx     $04ec
        lda     f:D_8F86F1,x
        sta     $c0
        lda     #$008f
        sta     $c2
        lda     #$0078
        sta     $b0
        lda     #$0055
        sta     $b2
        lda     #$3e00
        sta     $b4
        lda     #$001e
        sta     $b6
        jsl     L_8F84B8
        lda     $04ec
        inc     a
        inc     a
        cmp     #$000c
        bcc     @cb52
        lda     #$0000
@cb52:
        sta     $04ec
        cmp     #$0004
        beq     @cb5d
        jmp     @cb91
@cb5d:
        lda     #$6400
        sta     $051a
        lda     #$6400
        sta     $051c
        lda     $0528
        sta     $0522
        stz     $051e
        stz     $0520
        lda     #$004a
        sta     $0524
        lda     #$006a
        sta     $0526
        lda     $0528
        clc
        adc     #$0006
        and     #$000e
        sta     $0528
        jmp     @cbdd
@cb91:
        lda     $04ec
        cmp     #$0006
        bne     @cba8
        lda     #$6e00
        sta     $051a
        lda     #$5e00
        sta     $051c
        jmp     @cbdd
@cba8:
        lda     $04ec
        cmp     #$0008
        bne     @cbbc
        lda     #$7a00
        sta     $051a
        lda     #$5600
        sta     $051c
@cbbc:
        lda     $04ec
        cmp     #$000a
        bne     @cbdd
        lda     $04dc
        and     #$00fe
        tax
        lda     f:AimTbl2,x
        asl     a
        asl     a
        sta     $051e
        lda     f:AimTbl1,x
        asl     a
        asl     a
        sta     $0520
@cbdd:
        ldx     $0522
        lda     f:D_8F86FD,x
        sta     $c0
        lda     #$008f
        sta     $c2
        lda     $051a
        xba
        and     #$00ff
        sta     $b0
        lda     $051c
        xba
        and     #$00ff
        sta     $b2
        lda     f:D_8FC5EC,x
        ora     #$3000
        sta     $b4
        lda     #$0010
        sta     $b6
        jsl     L_8F84B8
        ldx     $0528
        lda     f:D_8F86FD,x
        sta     $c0
        lda     #$008f
        sta     $c2
        lda     $0524
        sta     $b0
        lda     $0526
        sta     $b2
        lda     f:D_8FC5EC,x
        ora     #$2000
        sta     $b4
        lda     #$0011
        sta     $b6
        jsl     L_8F84B8
        lda     $051a
        clc
        adc     $051e
        sta     $051a
        lda     $051c
        sec
        sbc     $0520
        sta     $051c
        lda     $0524
        cmp     #$005a
        bcs     @cc58
        inc     $0524
@cc58:
        rts

; ------------------------------------------------------------------------------

; [ L_8FCC59 ]  $8FCC59

L_8FCC59:
        ldy     #$0000
@cc5c:
        lda     $053a,y
        sta     $b0
        iny
        iny
        lda     $053a,y
        sta     $b2
        lda     $053a,y
        inc     a
        inc     a
        cmp     #$00d0
        bcc     @cc75
        lda     #$0010
@cc75:
        sta     $053a,y
        iny
        iny
        lda     $053a,y
        tax
        lda     f:D_8F870D,x
        sta     $c0
        lda     wFrameCounter
        and     #$0003
        bne     @cca1
        lda     $053a,y
        inc     a
        inc     a
        and     #$0006
        sta     $be
        lda     $053a,y
        and     #$00f8
        ora     $be
        sta     $053a,y
@cca1:
        iny
        iny
        lda     #$008f
        sta     $c2
        ldx     $053a,y
        iny
        iny
        lda     f:D_8FC5EC,x
        ora     #$3000
        sta     $b4
        lda     $0538
        sta     $b6
        phy
        jsl     L_8F84B8
        ply
        inc     $0538
        lda     $0538
        cmp     #$0008
        bcc     @cc5c
        stz     $0538
        rts

; ------------------------------------------------------------------------------

; [ L_8FCCD0 ]  $8FCCD0

L_8FCCD0:
        lda     $04d2
        bne     @ccdb
        jsr     L_8FC63C
        jmp     @cd61
@ccdb:
        lda     $04d2
        cmp     #$0384
        bne     @ccef
        jsr     L_8FC91A
        stz     $04d2
        inc     $04d4
        jmp     @cd64
@ccef:
        lda     $04d2
        cmp     #$0383
        bne     @ccfd
        jsr     L_8FC8E0
        jmp     @cd61
@ccfd:
        dec     $0370
        jsl     L_8F810E
        stz     $b6
        lda     #$0005
        sta     $b0
        lda     #$0003
        sta     $b2
        lda     #$2c00
        sta     $b4
        lda     #.loword(D_8ADE2F)
        sta     $c0
        shorta
        lda     #^D_8ADE2F
        sta     $c2
        longa
        lda     #$030e
        sta     $c4
        jsl     L_8F82A7
        jsr     L_8FC937
        jsr     L_8FCAEE
        jsr     L_8FCC59
        lda     wFrameCounter
        and     #$0001
        bne     @cd61
        lda     #$0008
        sta     $b0
        lda     #$0040
        sta     $b2
        lda     #.loword(D_8ADE6D)
        sta     $c0
        lda     #^D_8ADE6D
        sta     $c2
        lda     wFrameCounter
        and     #$0002
        bne     @cd5d
        lda     #.loword(D_8ADEAD)
        sta     $c0
@cd5d:
        jsl     L_8F81E4
@cd61:
        inc     $04d2
@cd64:
        rts

; ------------------------------------------------------------------------------

; $8FCD65-$8FCE90 (300 bytes)

D_8FCD65:
        .incbin "assets/data/bank_8f/8fcd65.bin", $0000, $008c
D_8FCDF1:
        .incbin "assets/data/bank_8f/8fcd65.bin", $008c

; ------------------------------------------------------------------------------

; [ L_8FCE91 ]  $8FCE91

L_8FCE91:
.a16
.i16
        jsl     L_8F810E
        stz     $b6
        lda     #$0018
        sta     $b0
        lda     #$000d
        sta     $b2
        lda     #$0c00
        sta     $b4
        lda     #.loword(D_8AD31B)
        sta     $c0
        shorta
        lda     #^D_8AD31B
        sta     $c2
        longa
        lda     #$0348
        sta     $c4
        jsl     L_8F82A7
        lda     #$51a0
        sta     $037e
        lda     #$ffff
        sta     $0374
        lda     #$0340
        sta     $0376
        lda     #$0001
        sta     $0378
        lda     #$0080
        sta     $037a
        lda     #$2118
        sta     $037c
        lda     #$b340
        sta     $0380
        lda     #$007f
        sta     $0382
        lda     #$0010
        sta     $b0
        lda     #$0080
        sta     $b2
        lda     #.loword(D_8ADECD)
        sta     $c0
        shorta
        lda     #^D_8ADECD
        sta     $c2
        longa
        jsl     L_8F81E4
        lda     #$0010
        sta     $b0
        lda     #$00a0
        sta     $b2
        lda     #.loword(D_8ADECD)
        sta     $c0
        shorta
        lda     #^D_8ADECD
        sta     $c2
        longa
        jsl     L_8F81E4
        lda     #$0010
        sta     $b0
        lda     #$0140
        sta     $b2
        lda     #.loword(D_8DECF1)
        sta     $c0
        shorta
        lda     #^D_8DECF1
        sta     $c2
        longa
        jsl     L_8F81E4
        lda     #$0010
        sta     $b0
        lda     #$0180
        sta     $b2
        lda     #.loword(D_8DECD9)
        sta     $c0
        shorta
        lda     #^D_8DECD9
        sta     $c2
        longa
        jsl     L_8F81E4
        ldx     #$001e
        lda     #$ffe0
@cf5e:
        dex
        dex
        sta     $051a,x
        bne     @cf5e
        ldx     #$0000
@cf68:
        lda     f:D_8FCDF1,x
        sta     $055a,x
        inx
        inx
        cpx     #$00a0
        bcc     @cf68
        lda     #$aa00
        sta     wOamHiBuf+$10
        stz     $04dc
        stz     $04de
        stz     $04e0
        stz     $04e2
        stz     $04e4
        stz     $04e6
        stz     $04e8
        stz     $04ea
        stz     $04ec
        stz     $04ee
        lda     #$0120
        sta     $04f0
        lda     #$00c8
        sta     $0364
        rts

; ------------------------------------------------------------------------------

; [ L_8FCFA7 ]  $8FCFA7

L_8FCFA7:
        lda     #$0020
        sta     $b0
        lda     #$0020
        sta     $b2
        lda     #$0000
        sta     $b4
        lda     #.loword(D_86A294)
        sta     $c0
        shorta
        lda     #^D_86A294
        sta     $c2
        longa
        lda     #$0000
        sta     $c4
        jsl     L_8F830B
        lda     #.loword(Gfx_869F3F)
        sta     $c0
        stz     $c4
        lda     #$0049
        sta     $b0
        shorta
        lda     #^Gfx_869F3F
        sta     $c2
        lda     #$7f
        sta     $c6
        longa
        jsl     DecompressGfx
        lda     #$4008
        sta     $037e
        lda     #$ffff
        sta     $0374
        lda     #$0490
        sta     $0376
        lda     #$0001
        sta     $0378
        lda     #$0080
        sta     $037a
        lda     #$2118
        sta     $037c
        lda     #$0000
        sta     $0380
        lda     #$007f
        sta     $0382
        rts

; ------------------------------------------------------------------------------

; [ L_8FD019 ]  $8FD019

L_8FD019:
        lda     #$00e0
        sta     $b0
        lda     #$0040
        sta     $b2
        lda     #$0000
        sta     $b4
        jsl     L_8F81F7
        lda     #$e000
        ldx     #$0000
@d032:
        sta     wOamBuf,x
        stz     wOamBuf+2,x
        inx
        inx
        inx
        inx
        cpx     #$0200
        bcc     @d032
        lda     #$aaaa
@d044:
        sta     wOamBuf,x
        inx
        inx
        cpx     #$0208
        bcc     @d044
        jsl     L_8F810E
        lda     #$5800
        sta     $037e
        lda     #$ffff
        sta     $0374
        lda     #$0800
        sta     $0376
        lda     #$0001
        sta     $0378
        lda     #$0080
        sta     $037a
        lda     #$2118
        sta     $037c
        lda     #$b000
        sta     $0380
        lda     #$007f
        sta     $0382
        stz     $0364
        rts

; ------------------------------------------------------------------------------

; [ L_8FD086 ]  $8FD086

L_8FD086:
        lda     $04e8
        bne     @d0c4
        ldx     $04ea
        lda     f:D_8F875D,x
        sta     $c0
        lda     f:D_8F875F,x
        sta     $04e8
        inc     $04ea
        inc     $04ea
        inc     $04ea
        inc     $04ea
        lda     #$008f
        sta     $c2
        lda     #$0058
        sta     $b0
        lda     #$01a8
        sta     $b2
        lda     #$3120
        sta     $b4
        lda     #$0020
        sta     $b6
        jsl     L_8F84B8
@d0c4:
        lda     $04ec
        bne     @d102
        ldx     $04ee
        lda     f:D_8F87C9,x
        sta     $c0
        lda     f:D_8F87CB,x
        sta     $04ec
        inc     $04ee
        inc     $04ee
        inc     $04ee
        inc     $04ee
        lda     #$008f
        sta     $c2
        lda     #$0078
        sta     $b0
        lda     #$01a8
        sta     $b2
        lda     #$3320
        sta     $b4
        lda     #$0024
        sta     $b6
        jsl     L_8F84B8
@d102:
        dec     $04e8
        dec     $04ec
        lda     wFrameCounter
        and     #$0003
        bne     @d11b
        lda     $04e6
        inc     a
        inc     a
        and     #$0006
        sta     $04e6
@d11b:
        rts

; ------------------------------------------------------------------------------

; [ L_8FD11C ]  $8FD11C

L_8FD11C:
        ldx     $04e6
        lda     $04d2
        cmp     #$0440
        bcc     @d132
        lda     #$01a8
        sta     $b2
        lda     f:D_8F8841,x
        bra     @d146
@d132:
        txa
        cmp     #$0002
        bne     @d13d
        lda     #$01a0
        bra     @d140
@d13d:
        lda     #$01a8
@d140:
        sta     $b2
        lda     f:D_8F8831,x
@d146:
        sta     $c0
        lda     #$008f
        sta     $c2
        lda     #$0058
        sta     $b0
        lda     #$3000
        sta     $b4
        lda     #$0020
        sta     $b6
        jsl     L_8F84B8
        lda     $04e6
        clc
        adc     #$0002
        and     #$0006
        tax
        lda     $04d2
        cmp     #$0440
        bcc     @d17e
        lda     #$01a8
        sta     $b2
        lda     f:D_8F8841,x
        bra     @d192
@d17e:
        txa
        cmp     #$0002
        bne     @d189
        lda     #$01a0
        bra     @d18c
@d189:
        lda     #$01a8
@d18c:
        sta     $b2
        lda     f:D_8F8839,x
@d192:
        sta     $c0
        lda     #$008f
        sta     $c2
        lda     #$0078
        sta     $b0
        lda     #$3200
        sta     $b4
        lda     #$0024
        sta     $b6
        jsl     L_8F84B8
        lda     wFrameCounter
        and     #$0007
        bne     @d1bf
        lda     $04e6
        inc     a
        inc     a
        and     #$0006
        sta     $04e6
@d1bf:
        rts

; ------------------------------------------------------------------------------

; [ L_8FD1C0 ]  $8FD1C0

L_8FD1C0:
        lda     $04e4
        beq     @d1c8
        jmp     @d274
@d1c8:
        lda     #$0002
        sta     $04e4
        lda     #$001c
        tax
        dec     a
        dec     a
        tay
@d1d5:
        lda     $051a,y
        sta     $051a,x
        dey
        dey
        dex
        dex
        bne     @d1d5
        lda     $04dc
        clc
        adc     $051a
        sta     $b0
        lda     $04de
        bne     @d207
        lda     $b0
        cmp     #$0060
        bmi     @d22b
        inc     $04de
        lda     $04dc
        eor     #$ffff
        inc     a
        inc     a
        inc     a
        sta     $04dc
        bra     @d22b
@d207:
        lda     $04de
        dec     a
        bne     @d224
        lda     $b0
        cmp     #$0010
        bpl     @d22b
        inc     $04de
        lda     $04dc
        eor     #$0fff
        dec     a
        dec     a
        sta     $04dc
        bra     @d22b
@d224:
        lda     $b0
        cmp     #$0018
        bpl     @d233
@d22b:
        lda     $b0
        sta     $051a
        inc     $04dc
@d233:
        lda     #$001e
        sta     $04e0
        lda     #$00da
        sta     $04e2
@d23f:
        dec     $04e0
        dec     $04e0
        ldx     $04e0
        lda     $04e2
        sta     $b0
        sec
        sbc     #$000e
        sta     $04e2
        lda     $051a,x
        sta     $b2
        lda     #$3400
        sta     $b4
        stx     $b6
        lda     f:D_8FCD65,x
        sta     $c0
        lda     #$008f
        sta     $c2
        jsl     L_8F84B8
        lda     $04e0
        bne     @d23f
@d274:
        dec     $04e4
        rts

; ------------------------------------------------------------------------------

; [ L_8FD278 ]  $8FD278

L_8FD278:
        lda     $0364
        cmp     #$fffa
        beq     @d289
        lda     wFrameCounter
        and     #$0003
        dec     a
        beq     @d28c
@d289:
        jmp     @d377
@d28c:
        lda     $0364
        and     #$0007
        beq     @d297
        jmp     @d30e
@d297:
        lda     $04f0
        bpl     @d29f
        jmp     @d30e
@d29f:
        sec
        sbc     #$0020
        sta     $04f0
        jsl     L_8F810E
        stz     $b6
        dec     $b6
        lda     #$0006
        sta     $b0
        lda     #$0008
        sta     $b2
        lda     #$3000
        sta     $b4
        lda     #.loword(D_8AD60B)
        sta     $c0
        shorta
        lda     #^D_8AD60B
        sta     $c2
        longa
        lda     #$001a
        sta     $c4
        jsl     L_8F82A7
        lda     #$5a00
        clc
        adc     $04f0
        sta     $037e
        lda     #$ffff
        sta     $0374
        lda     #$0040
        sta     $0376
        lda     #$0001
        sta     $0378
        lda     #$0080
        sta     $037a
        lda     #$2118
        sta     $037c
        lda     #$b000
        clc
        adc     $04f0
        adc     $04f0
        sta     $0380
        lda     #$007f
        sta     $0382
@d30e:
        dec     $0364
        lda     $0364
        cmp     #$0060
        bcs     @d33a
        and     #$000f
        bne     @d33a
        lda     #$0060
        sta     $b0
        lda     #$0010
        sta     $b2
        jsl     L_8F8410
        lda     #$01a0
        sta     $b0
        lda     #$0010
        sta     $b2
        jsl     L_8F8410
@d33a:
        ldx     #$0000
@d33d:
        inc     $055c,x
        txa
        clc
        adc     #$0008
        tax
        cmp     #$0050
        bne     @d33d
        lda     $0364
        cmp     #$fffb
        bne     @d377
        ldx     #$0000
@d356:
        inx
        inx
        lda     $056a,x
        clc
        adc     #$0010
        sta     $056a,x
        inx
        inx
        inx
        inx
        lda     $056a,x
        clc
        adc     #$000c
        sta     $056a,x
        inx
        inx
        cpx     #$0020
        bcc     @d356
@d377:
        lda     wFrameCounter
        and     #$0003
        bne     @d3d6
        lda     #$0040
        sta     $be
        ldx     #$0000
@d387:
        lda     $055a,x
        sta     $b0
        lda     $055c,x
        cmp     #$ffe0
        bmi     @d3c7
        sta     $b2
        lda     $055e,x
        inc     a
        inc     a
        cmp     #$000c
        bne     @d3a3
        lda     #$0000
@d3a3:
        sta     $055e,x
        clc
        adc     $0560,x
        phx
        tax
        lda     f:D_8F8849,x
        sta     $c0
        plx
        lda     #$008f
        sta     $c2
        lda     #$3800
        sta     $b4
        lda     $be
        sta     $b6
        phx
        jsl     L_8F84B8
        plx
@d3c7:
        inc     $be
        inc     $be
        txa
        clc
        adc     #$0008
        tax
        cmp     #$0050
        bne     @d387
@d3d6:
        rts

; ------------------------------------------------------------------------------

; [ L_8FD3D7 ]  $8FD3D7

L_8FD3D7:
        lda     $04d2
        bne     @d3e5
        jsr     L_8FCE91
        jsr     L_8FD086
        jmp     @d50e
@d3e5:
        lda     $04d2
        cmp     #$0001
        bne     @d3f6
        jsr     L_8FCFA7
        jsr     L_8FD086
        jmp     @d50e
@d3f6:
        lda     $04d2
        cmp     #$0780
        bne     @d40a
        jsr     L_8FD019
        stz     $04d2
        inc     $04d4
        jmp     @d514
@d40a:
        lda     $04d2
        cmp     #$0180
        bcc     @d41a
        jsr     L_8FD278
        jsr     L_8FD11C
        bra     @d41d
@d41a:
        jsr     L_8FD086
@d41d:
        lda     $0364
        cmp     #$fffa
        bne     @d428
        jsr     L_8FD1C0
@d428:
        lda     wFrameCounter
        inc     a
        and     #$0007
        bne     @d481
        lda     #$0028
        sta     $be
        ldx     #$0050
@d439:
        lda     $055a,x
        sta     $b0
        lda     $055c,x
        sta     $b2
        lda     $055e,x
        inc     a
        inc     a
        cmp     #$000c
        bcc     @d450
        lda     #$0000
@d450:
        sta     $055e,x
        clc
        adc     $0560,x
        phx
        tax
        lda     f:D_8F8849,x
        sta     $c0
        plx
        lda     #$008f
        sta     $c2
        lda     #$2a00
        sta     $b4
        lda     $be
        sta     $b6
        phx
        jsl     L_8F84B8
        plx
        inc     $be
        txa
        clc
        adc     #$0008
        tax
        cmp     #$00a0
        bcc     @d439
@d481:
        lda     $04d2
        and     #$0003
        beq     @d48c
        jmp     @d50e
@d48c:
        lda     $04d2
        cmp     #$0080
        bcc     @d4ea
        cmp     #$0100
        bcs     @d4ea
        lda     #$0060
        sta     $b0
        lda     #$0010
        sta     $b2
        lda     #.loword(D_8ADE4D)
        sta     $c0
        shorta
        lda     #^D_8ADE4D
        sta     $c2
        longa
        jsl     L_8F83B5
        lda     #$0000
        sta     $b0
        lda     #$0014
        sta     $b2
        lda     #.loword(D_86AA94)
        sta     $c0
        shorta
        lda     #^D_86AA94
        sta     $c2
        longa
        jsl     L_8F83B5
        lda     #$01a0
        sta     $b0
        lda     #$0010
        sta     $b2
        lda     #.loword(D_8DECE5)
        sta     $c0
        shorta
        lda     #^D_8DECE5
        sta     $c2
        longa
        jsl     L_8F83B5
@d4ea:
        lda     $04d2
        cmp     #$0700
        bcc     @d50e
        lda     #$0000
        sta     $b0
        lda     #$0014
        sta     $b2
        jsl     L_8F8410
        lda     #$0040
        sta     $b0
        lda     #$00e0
        sta     $b2
        jsl     L_8F8410
@d50e:
        inc     $0366
        inc     $04d2
@d514:
        rts

; ------------------------------------------------------------------------------

; [ L_8FD515 ]  $8FD515

L_8FD515:
        shorta
        lda     #$80
        sta     hINIDISP
        longa
        lda     #.loword(Gfx_82A634)
        sta     $c0
        stz     $c4
        lda     #$0200
        sta     $b0
        shorta
        lda     #^Gfx_82A634
        sta     $c2
        lda     #$7f
        sta     $c6
        longa
        jsl     DecompressGfx
        lda     #$0020
        sta     $b0
        lda     #$0020
        sta     $b2
        lda     #$0000
        sta     $b4
        lda     #.loword(D_86B4CA)
        sta     $c0
        shorta
        lda     #^D_86B4CA
        sta     $c2
        longa
        lda     #$0000
        sta     $c4
        jsl     L_8F830B
        lda     #$0020
        sta     $b0
        lda     #$0002
        sta     $b2
        lda     #$0800
        sta     $b4
        lda     #$0000
        sta     $b6
        lda     #.loword(D_8AD58B)
        sta     $c0
        shorta
        lda     #^D_8AD58B
        sta     $c2
        longa
        lda     #$5340
        sta     $c4
        jsl     L_8F8206
        lda     #$0018
        sta     $b0
        lda     #$0000
        sta     $b2
        lda     #$0000
        sta     $b4
        jsl     L_8F81F7
        lda     #$0010
        sta     $b0
        lda     #$0040
        sta     $b2
        lda     #.loword(D_8ADE6D)
        sta     $c0
        shorta
        lda     #^D_8ADE6D
        sta     $c2
        longa
        jsl     L_8F81E4
        lda     #$0010
        sta     $b0
        lda     #$0100
        sta     $b2
        lda     #.loword(D_83FBBE)
        sta     $c0
        shorta
        lda     #^D_83FBBE
        sta     $c2
        longa
        jsl     L_8F81E4
        lda     #$0010
        sta     $b0
        lda     #$0120
        sta     $b2
        lda     #.loword(ObjPalBob)
        sta     $c0
        shorta
        lda     #^ObjPalBob
        sta     $c2
        longa
        jsl     L_8F81E4
        lda     #$0010
        sta     $b0
        lda     #$0140
        sta     $b2
        lda     #.loword(D_8DECAF)
        sta     $c0
        shorta
        lda     #^D_8DECAF
        sta     $c2
        longa
        jsl     L_8F81E4
        lda     #$ffe0
        sta     $04dc
        stz     $04de
        sta     $04e0
        stz     $04e2
        lda     #$fff0
        sta     $0362
        lda     #$0202
        sta     wOamHiBuf+8
        rts

; ------------------------------------------------------------------------------

; [ L_8FD624 ]  $8FD624

L_8FD624:
        jsl     L_8F810E
        stz     $0366
        lda     #$000c
        sta     $b0
        lda     #$0028
        sta     $b2
        lda     #.loword(D_8DF30B)
        sta     $c0
        shorta
        lda     #^D_8DF30B
        sta     $c2
        longa
        jsl     L_8F81E4
        dec     $0372
        rts

; ------------------------------------------------------------------------------

; [ L_8FD64A ]  $8FD64A

L_8FD64A:
        jsl     L_8F811F
        lda     #$0020
        sta     $b0
        lda     #$0000
        sta     $b2
        lda     #$0000
        sta     $b4
        jsl     L_8F81F7
        lda     #$e000
        ldx     #$0000
@d667:
        sta     wOamBuf,x
        stz     wOamBuf+2,x
        inx
        inx
        inx
        inx
        cpx     #$0200
        bne     @d667
        lda     #$aaaa
@d679:
        sta     wOamBuf,x
        inx
        inx
        cpx     #$0208
        bne     @d679
        lda     #$7000
        sta     $037e
        lda     #$ffff
        sta     $0374
        lda     #$1200
        sta     $0376
        lda     #$0001
        sta     $0378
        lda     #$0080
        sta     $037a
        lda     #$2118
        sta     $037c
        lda     #$0200
        sta     $0380
        lda     #$007f
        sta     $0382
        stz     $0372
        rts

; ------------------------------------------------------------------------------

; [ L_8FD6B7 ]  $8FD6B7

L_8FD6B7:
        ldx     $04de
        lda     f:D_8F874D,x
        sta     $c0
        lda     #$008f
        sta     $c2
        lda     #$0054
        sta     $b0
        lda     $04dc
        sta     $b2
        lda     #$3120
        sta     $b4
        lda     #$0020
        sta     $b6
        jsl     L_8F84B8
        ldx     $04de
        lda     f:D_8F874D,x
        sta     $c0
        lda     #$008f
        sta     $c2
        lda     #$007c
        sta     $b0
        lda     $04dc
        sta     $b2
        lda     #$3320
        sta     $b4
        lda     #$0024
        sta     $b6
        jsl     L_8F84B8
        lda     $04dc
        cmp     #$01a8
        bpl     @d723
        inc     $04dc
        lda     wFrameCounter
        and     #$0003
        bne     @d729
        lda     $04de
        inc     a
        inc     a
        and     #$0006
        sta     $04de
        bra     @d729
@d723:
        lda     #$0002
        sta     $04de
@d729:
        rts

; ------------------------------------------------------------------------------

; [ L_8FD72A ]  $8FD72A

L_8FD72A:
        lda     $04dc
        cmp     #$01a8
        beq     @d735
        jmp     @d7e2
@d735:
        ldx     $04e2
        lda     f:D_8F8755,x
        sta     $c0
        lda     #$008f
        sta     $c2
        lda     #$005c
        sta     $b0
        lda     #$00c8
        sta     $b2
        lda     #$7400
        sta     $b4
        lda     #$0000
        sta     $b6
        jsl     L_8F84B8
        ldx     $04e2
        lda     f:D_8F8755,x
        sta     $c0
        lda     #$008f
        sta     $c2
        lda     #$0074
        sta     $b0
        lda     #$00c8
        sta     $b2
        lda     #$3400
        sta     $b4
        lda     #$0001
        sta     $b6
        jsl     L_8F84B8
        ldx     $04e2
        lda     f:D_8F8755,x
        sta     $c0
        lda     #$008f
        sta     $c2
        lda     #$007c
        sta     $b0
        lda     #$00c8
        sta     $b2
        lda     #$7400
        sta     $b4
        lda     #$0002
        sta     $b6
        jsl     L_8F84B8
        ldx     $04e2
        lda     f:D_8F8755,x
        sta     $c0
        lda     #$008f
        sta     $c2
        lda     #$0094
        sta     $b0
        lda     #$00c8
        sta     $b2
        lda     #$3400
        sta     $b4
        lda     #$0003
        sta     $b6
        jsl     L_8F84B8
        lda     wFrameCounter
        and     #$0003
        bne     @d7e2
        lda     $04e2
        inc     a
        inc     a
        cmp     #$0008
        beq     @d7e2
        sta     $04e2
@d7e2:
        rts

; ------------------------------------------------------------------------------

; [ L_8FD7E3 ]  $8FD7E3

L_8FD7E3:
        lda     $04d2
        bne     @d7ee
        jsr     L_8FD515
        jmp     @d879
@d7ee:
        lda     $04d2
        cmp     #$0257
        bne     @d7fc
        jsr     L_8FD64A
        jmp     @d879
@d7fc:
        lda     $04d2
        cmp     #$0258
        bne     @d810
        jsr     L_8FD624
        stz     $04d2
        inc     $04d4
        jmp     @d888
@d810:
        jsr     L_8FD6B7
        jsr     L_8FD72A
        lda     $04d2
        cmp     #$0080
        bcs     @d843
        lda     wFrameCounter
        and     #$0003
        bne     @d879
        lda     #$0000
        sta     $b0
        lda     #$0018
        sta     $b2
        lda     #.loword(D_86BCCA)
        sta     $c0
        shorta
        lda     #^D_86BCCA
        sta     $c2
        longa
        jsl     L_8F83B5
        bra     @d879
@d843:
        lda     $04dc
        cmp     #$0128
        bcc     @d866
        cmp     #$01a8
        bpl     @d879
        lda     wFrameCounter
        and     #$0003
        bne     @d866
        lda     #$0000
        sta     $b0
        lda     #$0018
        sta     $b2
        jsl     L_8F8410
@d866:
        lda     $04dc
        cmp     #$0188
        bcc     @d879
        lda     wFrameCounter
        and     #$0001
        beq     @d879
        inc     $0362
@d879:
        inc     $04d2
        inc     $0366
        inc     $0366
        inc     $0366
        inc     $0366
@d888:
        rts

; ------------------------------------------------------------------------------

; $8FD889-$8FD8CA (66 bytes)

D_8FD889:
        .incbin "assets/data/bank_8f/8fd889.bin", $0000, $000a
D_8FD893:
        .incbin "assets/data/bank_8f/8fd889.bin", $000a, $0020
D_8FD8B3:
        .incbin "assets/data/bank_8f/8fd889.bin", $002a

; ------------------------------------------------------------------------------

; [ L_8FD8CB ]  $8FD8CB

L_8FD8CB:
.a16
.i16
        jsl     L_8F810E
        stz     $b6
        lda     #$0004
        sta     $b0
        lda     #$0007
        sta     $b2
        lda     #$0800
        sta     $b4
        lda     #.loword(D_8AD66B)
        sta     $c0
        shorta
        lda     #^D_8AD66B
        sta     $c2
        longa
        lda     #$0200
        sta     $c4
        jsl     L_8F82A7
        stz     $b6
        lda     #$0004
        sta     $b0
        lda     #$0007
        sta     $b2
        lda     #$0800
        sta     $b4
        lda     #.loword(D_8AD66B)
        sta     $c0
        shorta
        lda     #^D_8AD66B
        sta     $c2
        longa
        lda     #$0208
        sta     $c4
        jsl     L_8F82A7
        stz     $b6
        lda     #$0004
        sta     $b0
        lda     #$0007
        sta     $b2
        lda     #$0800
        sta     $b4
        lda     #.loword(D_8AD66B)
        sta     $c0
        shorta
        lda     #^D_8AD66B
        sta     $c2
        longa
        lda     #$0210
        sta     $c4
        jsl     L_8F82A7
        stz     $b6
        lda     #$0004
        sta     $b0
        lda     #$0007
        sta     $b2
        lda     #$0800
        sta     $b4
        lda     #.loword(D_8AD66B)
        sta     $c0
        shorta
        lda     #^D_8AD66B
        sta     $c2
        longa
        lda     #$0218
        sta     $c4
        jsl     L_8F82A7
        stz     $b6
        lda     #$0004
        sta     $b0
        lda     #$0007
        sta     $b2
        lda     #$0800
        sta     $b4
        lda     #.loword(D_8AD66B)
        sta     $c0
        shorta
        lda     #^D_8AD66B
        sta     $c2
        longa
        lda     #$0220
        sta     $c4
        jsl     L_8F82A7
        stz     $b6
        lda     #$0004
        sta     $b0
        lda     #$0007
        sta     $b2
        lda     #$0800
        sta     $b4
        lda     #.loword(D_8AD66B)
        sta     $c0
        shorta
        lda     #^D_8AD66B
        sta     $c2
        longa
        lda     #$0228
        sta     $c4
        jsl     L_8F82A7
        stz     $b6
        lda     #$0004
        sta     $b0
        lda     #$0007
        sta     $b2
        lda     #$0800
        sta     $b4
        lda     #.loword(D_8AD66B)
        sta     $c0
        shorta
        lda     #^D_8AD66B
        sta     $c2
        longa
        lda     #$0230
        sta     $c4
        jsl     L_8F82A7
        stz     $b6
        lda     #$0004
        sta     $b0
        lda     #$0007
        sta     $b2
        lda     #$0800
        sta     $b4
        lda     #.loword(D_8AD66B)
        sta     $c0
        shorta
        lda     #^D_8AD66B
        sta     $c2
        longa
        lda     #$0238
        sta     $c4
        jsl     L_8F82A7
        stz     $b6
        lda     #$0020
        sta     $b0
        lda     #$0001
        sta     $b2
        lda     #$0800
        sta     $b4
        lda     #.loword(D_8AD58B)
        sta     $c0
        shorta
        lda     #^D_8AD58B
        sta     $c2
        longa
        lda     #$03c0
        sta     $c4
        jsl     L_8F82A7
        lda     #$5800
        sta     $037e
        lda     #$ffff
        sta     $0374
        lda     #$0800
        sta     $0376
        lda     #$0001
        sta     $0378
        lda     #$0080
        sta     $037a
        lda     #$2118
        sta     $037c
        lda     #$b000
        sta     $0380
        lda     #$007f
        sta     $0382
        shorta
        lda     #$33
        sta     hW12SEL
        stz     hW34SEL
        sta     hWOBJSEL
        stz     hWBGLOG
        stz     hWOBJLOG
        lda     #$13
        sta     hTMW
        lda     #$01
        sta     hDMAP7
        lda     #$26
        sta     hBBAD7
        lda     #$8f
        sta     hA1B7
        longa
        lda     #.loword(D_8FD889)
        sta     hA1TL7
        lda     #$0080
        sta     $03b8
        ldx     #$0000
@da96:
        lda     f:D_8FD8B3,x
        sta     $051a,x
        inx
        inx
        cpx     #$0018
        bcc     @da96
        lda     #$ff20
        sta     $04dc
        lda     #$00e0
        sta     $04de
        lda     #$0050
        sta     $04e0
        stz     $04e2
        stz     $04e4
        stz     $04e6
        stz     $04e8
        lda     #$00e0
        sta     $04ea
        stz     $04ec
        stz     $04ee
        lda     #$0202
        sta     wOamHiBuf
        lda     #$aaaa
        sta     wOamHiBuf+8
        lda     #$ff20
        sta     $0368
        rts

; ------------------------------------------------------------------------------

; [ L_8FDAE1 ]  $8FDAE1

L_8FDAE1:
        lda     #.loword(OppArt00)
        sta     $c0
        stz     $c4
        lda     #$0040
        sta     $b0
        shorta
        lda     #^OppArt00
        sta     $c2
        lda     #$7f
        sta     $c6
        longa
        jsl     DecompressGfx
        lda     #$7400
        sta     $037e
        lda     #$ffff
        sta     $0374
        lda     #$0800
        sta     $0376
        lda     #$0001
        sta     $0378
        lda     #$0080
        sta     $037a
        lda     #$2118
        sta     $037c
        lda     #$0000
        sta     $0380
        lda     #$007f
        sta     $0382
        rts

; ------------------------------------------------------------------------------

; [ L_8FDB2E ]  $8FDB2E

L_8FDB2E:
        jsl     L_8F810E
        lda     #$5000
        sta     $037e
        lda     #$ffff
        sta     $0374
        lda     #$0800
        sta     $0376
        lda     #$0001
        sta     $0378
        lda     #$0080
        sta     $037a
        lda     #$2118
        sta     $037c
        lda     #$b000
        sta     $0380
        lda     #$007f
        sta     $0382
        lda     #$0020
        sta     $b0
        lda     #$0040
        sta     $b2
        lda     #.loword(D_8ADE6D)
        sta     $c0
        shorta
        lda     #^D_8ADE6D
        sta     $c2
        longa
        jsl     L_8F81E4
        lda     #$0040
        sta     $b0
        lda     #$0080
        sta     $b2
        lda     #.loword(D_8ADEED)
        sta     $c0
        shorta
        lda     #^D_8ADEED
        sta     $c2
        longa
        jsl     L_8F81E4
        lda     #$0010
        sta     $b0
        lda     #$0100
        sta     $b2
        lda     #.loword(D_8DECB9)
        sta     $c0
        shorta
        lda     #^D_8DECB9
        sta     $c2
        longa
        jsl     L_8F81E4
        lda     #$0010
        sta     $b0
        lda     #$0120
        sta     $b2
        lda     #.loword(ObjPalBob)
        sta     $c0
        shorta
        lda     #^ObjPalBob
        sta     $c2
        longa
        jsl     L_8F81E4
        lda     #$0040
        sta     $b0
        lda     #$0140
        sta     $b2
        lda     #.loword(D_8DECFD)
        sta     $c0
        shorta
        lda     #^D_8DECFD
        sta     $c2
        longa
        jsl     L_8F81E4
        rts

; ------------------------------------------------------------------------------

; [ L_8FDBEA ]  $8FDBEA

L_8FDBEA:
        jsl     L_8F810E
        lda     #$00e0
        sta     $b0
        lda     #$0040
        sta     $b2
        lda     #$0000
        sta     $b4
        jsl     L_8F81F7
        lda     #$5800
        sta     $037e
        lda     #$ffff
        sta     $0374
        lda     #$0800
        sta     $0376
        lda     #$0001
        sta     $0378
        lda     #$0080
        sta     $037a
        lda     #$2118
        sta     $037c
        lda     #$b000
        sta     $0380
        lda     #$007f
        sta     $0382
        lda     #$e000
        ldx     #$0000
@dc37:
        sta     wOamBuf,x
        stz     wOamBuf+2,x
        inx
        inx
        inx
        inx
        cpx     #$0200
        bcc     @dc37
        lda     #$aaaa
@dc49:
        sta     wOamBuf,x
        inx
        inx
        cpx     #$0208
        bcc     @dc49
        rts

; ------------------------------------------------------------------------------

; [ L_8FDC54 ]  $8FDC54

L_8FDC54:
        shorta
        stz     hW12SEL
        stz     hW34SEL
        stz     hWOBJSEL
        stz     hWBGLOG
        stz     hWOBJLOG
        stz     hTMW
        longa
        stz     $03b8
        stz     $0368
        rts

; ------------------------------------------------------------------------------

; [ L_8FDC71 ]  $8FDC71

L_8FDC71:
        jsl     L_8F810E
        lda     #$0012
        sta     $b0
        lda     #$0003
        sta     $b2
        lda     #$1000
        sta     $b4
        lda     $04d2
        and     #$0004
        bne     @dc91
        lda     #$d6db
        bra     @dc94
@dc91:
        lda     #.loword(D_8AD747)
@dc94:
        sta     $c0
        shorta
        lda     #^D_8AD747
        sta     $c2
        longa
        lda     #$0000
        sta     $c4
        stz     $b6
        jsl     L_8F82A7
        stz     $b0
@dcab:
        lda     $0368
        eor     #$ffff
        inc     a
        clc
        adc     $b0
        bmi     @dcbc
        cmp     #$00f0
        bcc     @dcbf
@dcbc:
        jsr     L_8FDD6B
@dcbf:
        lda     $b0
        clc
        adc     #$0008
        sta     $b0
        cmp     #$00f0
        bcc     @dcab
        lda     #$5180
        sta     $037e
        lda     #$ffff
        sta     $0374
        lda     #$00c0
        sta     $0376
        lda     #$0001
        sta     $0378
        lda     #$0080
        sta     $037a
        lda     #$2118
        sta     $037c
        lda     #$b000
        sta     $0380
        lda     #$007f
        sta     $0382
        lda     #$0020
        sta     $be
        ldx     #$0000
@dd04:
        lda     $051a,x
        sec
        sbc     $04dc
        cmp     #$0100
        bcs     @dd57
        sta     $b0
        lda     $051e,x
        inc     a
        inc     a
        and     #$001e
        sta     $051e,x
        phx
        tax
        lda     f:D_8FD893,x
        plx
        clc
        adc     $051c,x
        sta     $b2
        lda     #$3400
        sta     $b4
        lda     $be
        sta     $b6
        lda     $04d2
        and     #$0004
        bne     @dd40
        lda     $0520,x
        bra     @dd45
@dd40:
        lda     $0520,x
        inc     a
        inc     a
@dd45:
        phx
        tax
        lda     f:D_8F886D,x
        sta     $c0
        lda     #$008f
        sta     $c2
        jsl     L_8F84B8
        plx
@dd57:
        inc     $be
        txa
        clc
        adc     #$0008
        tax
        cmp     #$0018
        bcc     @dd04
        inc     $0368
        inc     $04dc
        rts

; ------------------------------------------------------------------------------

; [ L_8FDD6B ]  $8FDD6B

L_8FDD6B:
        lda     $b0
        lsr     a
        lsr     a
        tax
        lda     #$0000
        sta     $7fb000,x
        sta     $7fb040,x
        sta     $7fb080,x
        rts

; ------------------------------------------------------------------------------

; [ L_8FDD80 ]  $8FDD80

L_8FDD80:
        lda     $04e4
        bne     @dda9
        lda     $04d2
        and     #$0006
        tax
        lda     f:D_8F8879,x
        sta     $c0
        dec     $04de
        dec     $04de
        bmi     @dd9d
        jmp     @de70
@dd9d:
        inc     $04e4
        lda     #$00b4
        sta     $04e6
        jmp     @de70
@dda9:
        dec     a
        bne     @ddba
        dec     $04e6
        beq     @ddb4
        jmp     @de8d
@ddb4:
        inc     $04e4
        jmp     @de8d
@ddba:
        dec     a
        bne     @dde7
        lda     $04d2
        and     #$0006
        tax
        lda     f:D_8F8881,x
        sta     $c0
        inc     $04de
        inc     $04de
        lda     $04de
        cmp     #$0058
        bpl     @dddb
        jmp     @de70
@dddb:
        inc     $04e4
        lda     #$001e
        sta     $04e6
        jmp     @de70
@dde7:
        dec     a
        bne     @de0e
        lda     $04d2
        and     #$0006
        tax
        lda     f:D_8F8881,x
        sta     $c0
        dec     $04e6
        beq     @ddff
        jmp     @de70
@ddff:
        inc     $04e4
        dec     $04e2
        dec     $04e2
        stz     $04e6
        jmp     @de70
@de0e:
        dec     a
        bne     @de56
        lda     $04d2
        and     #$0006
        tax
        lda     f:D_8F8881,x
        sta     $c0
        lda     $04e6
        clc
        adc     $04e2
        sta     $04e6
        clc
        adc     #$0050
        sta     $04e0
        lda     $04e6
        beq     @de39
        cmp     #$fff0
        bcs     @de46
@de39:
        inc     $04e8
        lda     $04e2
        eor     #$ffff
        inc     a
        sta     $04e2
@de46:
        lda     $04e8
        cmp     #$0006
        bne     @de70
        inc     $04e4
        dec     $04ea
        bra     @de70
@de56:
        dec     a
        bne     @de8d
        lda     $04d2
        and     #$0006
        tax
        lda     f:D_8F8879,x
        sta     $c0
        dec     $04de
        bpl     @de70
        inc     $04e4
        bra     @de70
@de70:
        lda     $04de
        sta     $b0
        lda     $04e0
        sta     $b2
        lda     #$3000
        sta     $b4
        lda     #$0000
        sta     $b6
        lda     #$008f
        sta     $c2
        jsl     L_8F84B8
@de8d:
        rts

; ------------------------------------------------------------------------------

; [ L_8FDE8E ]  $8FDE8E

L_8FDE8E:
        lda     $04ea
        cmp     #$0078
        beq     @deca
        sta     $b0
        lda     #$0050
        sta     $b2
        lda     #$3200
        sta     $b4
        lda     #$0004
        sta     $b6
        lda     $04d2
        and     #$0006
        tax
        lda     f:D_8F8889,x
        sta     $c0
        lda     #$008f
        sta     $c2
        jsl     L_8F84B8
        lda     $04ea
        cmp     #$0000
        bcc     @df0b
        dec     $04ea
        bra     @df0b
@deca:
        lda     $04ec
        bne     @df08
        ldx     $04ee
        lda     f:D_8F8891,x
        sta     $c0
        lda     f:D_8F8893,x
        sta     $04ec
        inc     $04ee
        inc     $04ee
        inc     $04ee
        inc     $04ee
        lda     #$008f
        sta     $c2
        lda     $04ea
        sta     $b0
        lda     #$0050
        sta     $b2
        lda     #$3320
        sta     $b4
        lda     #$0004
        sta     $b6
        jsl     L_8F84B8
@df08:
        dec     $04ec
@df0b:
        rts

; ------------------------------------------------------------------------------

; [ L_8FDF0C ]  $8FDF0C

L_8FDF0C:
        lda     $04d2
        bne     @df17
        jsr     L_8FD8CB
        jmp     @df92
@df17:
        lda     $04d2
        dec     a
        bne     @df23
        jsr     L_8FDAE1
        jmp     @df92
@df23:
        lda     $04d2
        dec     a
        dec     a
        bne     @df30
        jsr     L_8FDB2E
        jmp     @df92
@df30:
        lda     $04d2
        cmp     #$03c0
        bne     @df44
        jsr     L_8FDC54
        stz     $04d2
        inc     $04d4
        jmp     @df95
@df44:
        lda     $04d2
        cmp     #$03bf
        bne     @df52
        jsr     L_8FDBEA
        jmp     @df92
@df52:
        lda     $0368
        cmp     #$0080
        beq     @df5f
        jsr     L_8FDC71
        bra     @df65
@df5f:
        jsr     L_8FDD80
        jsr     L_8FDE8E
@df65:
        lda     wFrameCounter
        and     #$0001
        bne     @df92
        lda     #$0008
        sta     $b0
        lda     #$0040
        sta     $b2
        lda     #.loword(D_8ADE6D)
        sta     $c0
        lda     #^D_8ADE6D
        sta     $c2
        lda     wFrameCounter
        and     #$0002
        bne     @df8e
        lda     #.loword(D_8ADEAD)
        sta     $c0
@df8e:
        jsl     L_8F81E4
@df92:
        inc     $04d2
@df95:
        rts

; ------------------------------------------------------------------------------

; $8FDF96-$8FDFD5 (64 bytes)

D_8FDF96:
        .incbin "assets/data/bank_8f/8fdf96.bin", $0000, $0002
D_8FDF98:
        .incbin "assets/data/bank_8f/8fdf96.bin", $0002, $001e
D_8FDFB6:
        .incbin "assets/data/bank_8f/8fdf96.bin", $0020, $0002
D_8FDFB8:
        .incbin "assets/data/bank_8f/8fdf96.bin", $0022, $0002
D_8FDFBA:
        .incbin "assets/data/bank_8f/8fdf96.bin", $0024, $0002
D_8FDFBC:
        .incbin "assets/data/bank_8f/8fdf96.bin", $0026

; ------------------------------------------------------------------------------

; [ L_8FDFD6 ]  $8FDFD6

L_8FDFD6:
.a16
        jsl     L_8F810E
        stz     $b6
        lda     #$0013
        sta     $b0
        lda     #$0002
        sta     $b2
        lda     #$0c00
        sta     $b4
        lda     #.loword(D_8DFA49)
        sta     $c0
        shorta
        lda     #^D_8DFA49
        sta     $c2
        longa
        lda     #$028e
        sta     $c4
        jsl     L_8F82A7
        lda     #$5000
        sta     $037e
        lda     #$ffff
        sta     $0374
        lda     #$0800
        sta     $0376
        lda     #$0001
        sta     $0378
        lda     #$0080
        sta     $037a
        lda     #$2118
        sta     $037c
        lda     #$b000
        sta     $0380
        lda     #$007f
        sta     $0382
        stz     $036e
        stz     $0370
        stz     $0372
        rts

; ------------------------------------------------------------------------------

; [ L_8FE03B ]  $8FE03B

L_8FE03B:
.i16
        stz     $04dc
        stz     $04de
        stz     $04e0
        stz     $04e2
        stz     $04e4
        stz     $04e6
        lda     #$0010
        sta     $04e8
        lda     #$e000
        ldx     #$0000
@e059:
        sta     wOamBuf,x
        stz     wOamBuf+2,x
        inx
        inx
        inx
        inx
        cpx     #$0200
        bcc     @e059
        lda     #$0202
        sta     wOamHiBuf
        lda     #$aa8a
        sta     wOamHiBuf+2
        lda     #$0010
        sta     $b0
        lda     #$0100
        sta     $b2
        lda     #.loword(D_8DECB9)
        sta     $c0
        shorta
        lda     #^D_8DECB9
        sta     $c2
        longa
        jsl     L_8F81E4
        lda     #$0010
        sta     $b0
        lda     #$0120
        sta     $b2
        lda     #.loword(ObjPalBob)
        sta     $c0
        shorta
        lda     #^ObjPalBob
        sta     $c2
        longa
        jsl     L_8F81E4
        lda     #$0010
        sta     $b0
        lda     #$0140
        sta     $b2
        lda     #.loword(D_8DECAF)
        sta     $c0
        shorta
        lda     #^D_8DECAF
        sta     $c2
        longa
        jsl     L_8F81E4
        lda     #$0010
        sta     $b0
        lda     #$0160
        sta     $b2
        lda     #.loword(D_8DED5D)
        sta     $c0
        shorta
        lda     #^D_8DED5D
        sta     $c2
        longa
        jsl     L_8F81E4
        dec     $0370
        rts

; ------------------------------------------------------------------------------

; [ L_8FE0E4 ]  $8FE0E4

L_8FE0E4:
        jsl     L_8F810E
        stz     $0370
        rts

; ------------------------------------------------------------------------------

; [ L_8FE0EC ]  $8FE0EC

L_8FE0EC:
        lda     $04e0
        bne     @e12a
        ldx     $04e2
        lda     f:D_8F88AD,x
        sta     $c0
        lda     f:D_8F88AF,x
        sta     $04e0
        inc     $04e2
        inc     $04e2
        inc     $04e2
        inc     $04e2
        lda     #$008f
        sta     $c2
        lda     #$0060
        sta     $b0
        lda     #$0068
        sta     $b2
        lda     #$3000
        sta     $b4
        lda     #$0000
        sta     $b6
        jsl     L_8F84B8
@e12a:
        dec     $04e0
        rts

; ------------------------------------------------------------------------------

; [ L_8FE12E ]  $8FE12E

L_8FE12E:
        lda     $04e4
        bne     @e16c
        ldx     $04e6
        lda     f:D_8F88D9,x
        sta     $c0
        lda     f:D_8F88DB,x
        sta     $04e4
        inc     $04e6
        inc     $04e6
        inc     $04e6
        inc     $04e6
        lda     #$008f
        sta     $c2
        lda     #$005c
        sta     $b0
        lda     #$0084
        sta     $b2
        lda     #$7400
        sta     $b4
        lda     #$0008
        sta     $b6
        jsl     L_8F84B8
@e16c:
        dec     $04e4
        rts

; ------------------------------------------------------------------------------

; [ L_8FE170 ]  $8FE170

L_8FE170:
        lda     $04d2
        cmp     #$020c
        bcc     @e1ba
        cmp     #$0254
        bcs     @e1ba
        lda     wFrameCounter
        and     #$0002
        tax
        lda     f:D_8F890D,x
        sta     $c0
        lda     #$008f
        sta     $c2
        lda     #$0062
        clc
        adc     $04e8
        sta     $b0
        lda     #$0071
        clc
        adc     $04e8
        sta     $b2
        lda     #$0600
        sta     $b4
        lda     #$000b
        sta     $b6
        jsl     L_8F84B8
        lda     $04e8
        beq     @e1ba
        dec     $04e8
        dec     $04e8
@e1ba:
        rts

; ------------------------------------------------------------------------------

; [ L_8FE1BB ]  $8FE1BB

L_8FE1BB:
        lda     $04d2
        cmp     #$0254
        bcc     @e233
        cmp     #$0258
        bcs     @e233
        lda     wFrameCounter
        and     #$0002
        tax
        lda     f:D_8F890D,x
        sta     $c0
        lda     #$008f
        sta     $c2
        lda     #$0062
        clc
        adc     $04e8
        sta     $b0
        lda     #$0071
        clc
        adc     $04e8
        sta     $b2
        lda     #$0600
        sta     $b4
        lda     #$000b
        sta     $b6
        jsl     L_8F84B8
        lda     f:D_8F8911
        sta     $c0
        lda     #$008f
        sta     $c2
        lda     #$006c
        clc
        adc     $04e8
        sta     $b0
        lda     #$007b
        clc
        adc     $04e8
        sta     $b2
        lda     #$0600
        sta     $b4
        lda     #$000a
        sta     $b6
        jsl     L_8F84B8
        lda     $04e8
        cmp     #$0010
        bcs     @e233
        inc     $04e8
        inc     $04e8
@e233:
        rts

; ------------------------------------------------------------------------------

; [ L_8FE234 ]  $8FE234

L_8FE234:
        lda     $04d2
        cmp     #$0258
        bcc     @e259
        lda     f:D_8F8913
        sta     $c0
        lda     #$008f
        sta     $c2
        stz     $b0
        stz     $b2
        lda     #$0600
        sta     $b4
        lda     #$000a
        sta     $b6
        jsl     L_8F84B8
@e259:
        rts

; ------------------------------------------------------------------------------

; [ L_8FE25A ]  $8FE25A

L_8FE25A:
        lda     $04dc
        bne     @e2a6
        jsl     L_8F810E
        ldx     $04de
        inc     $04de
        inc     $04de
        inc     $04de
        inc     $04de
        lda     f:D_8FDF98,x
        sta     $04dc
        lda     f:D_8FDF96,x
        tax
        lda     f:D_8FDFB6,x
        sta     $c4
        lda     f:D_8FDFB8,x
        sta     $b0
        lda     f:D_8FDFBA,x
        sta     $b2
        lda     f:D_8FDFBC,x
        sta     $c0
        lda     #$008a
        sta     $c2
        lda     #$2800
        sta     $b4
        stz     $b6
        jsl     L_8F82A7
@e2a6:
        dec     $04dc
        rts

; ------------------------------------------------------------------------------

; [ L_8FE2AA ]  $8FE2AA

L_8FE2AA:
        lda     $04d2
        bne     @e2b5
        jsr     L_8FDFD6
        jmp     @e356
@e2b5:
        lda     $04d2
        cmp     #$0001
        bne     @e2c3
        jsr     L_8FE03B
        jmp     @e356
@e2c3:
        lda     $04d2
        cmp     #$04b0
        bne     @e2d7
        jsr     L_8FE0E4
        stz     $04d2
        inc     $04d4
        jmp     @e359
@e2d7:
        jsr     L_8FE0EC
        jsr     L_8FE12E
        jsr     L_8FE170
        jsr     L_8FE1BB
        jsr     L_8FE234
        jsr     L_8FE25A
        lda     wFrameCounter
        and     #$0003
        bne     @e356
        lda     $04d2
        cmp     #$0080
        bcs     @e316
        lda     #$0040
        sta     $b0
        lda     #$0010
        sta     $b2
        lda     #.loword(D_8ADF8D)
        sta     $c0
        shorta
        lda     #^D_8ADF8D
        sta     $c2
        longa
        jsl     L_8F83B5
        bra     @e356
@e316:
        lda     $04d2
        cmp     #$0258
        bcc     @e340
        cmp     #$02d8
        bcs     @e340
        lda     #$0060
        sta     $b0
        lda     #$0010
        sta     $b2
        lda     #.loword(D_8DFB25)
        sta     $c0
        shorta
        lda     #^D_8DFB25
        sta     $c2
        longa
        jsl     L_8F83B5
        bra     @e356
@e340:
        lda     $04d2
        cmp     #$0430
        bcc     @e356
        lda     #$0040
        sta     $b0
        lda     #$0020
        sta     $b2
        jsl     L_8F8410
@e356:
        inc     $04d2
@e359:
        rts

; ------------------------------------------------------------------------------

; $8FE35A-$8FE38D (52 bytes)

D_8FE35A:
        .incbin "assets/data/bank_8f/8fe35a.bin", $0000, $0030
D_8FE38A:
        .incbin "assets/data/bank_8f/8fe35a.bin", $0030
