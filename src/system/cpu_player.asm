; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: cpu_player.asm                                                       |
; |                                                                            |
; | description: VS CPU player logic                                           |
; +----------------------------------------------------------------------------+

.segment "system_code"

; ------------------------------------------------------------------------------

; $85F64A-$85F654 (11 bytes)

D_85F64A:
        .incbin "assets/data/bank_85/85f64a.bin"

; ------------------------------------------------------------------------------

; [ L_85F655 ]  $85F655

L_85F655:
        php
        phb
        phk
        plb
        longai
        ldy     wCpuLevel
        lda     .loword(D_85F64A),y
        and     #$00ff
        sta     $08fe
        ldy     wCpuLevel+2
        lda     .loword(D_85F64A),y
        and     #$00ff
        sta     $0900
        stz     $0ac0
        stz     $0ac2
        stz     $0ac4
        stz     $0ac6
        stz     $0ac8
        stz     $0aca
        stz     $0acc
        stz     $0ace
        stz     $0ad0
        stz     $0ad2
        stz     $0ad4
        stz     $0ad6
        stz     $0ad8
        stz     $0ada
        stz     $0adc
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_85F6A3 ]  $85F6A3

L_85F6A3:
        phx
        phy
        php
        phb
        phk
        plb
        longai
        ldy     wPlayer
        lda     wDemoMode
        bne     @f6c3
        lda     wCpuLevel,y
        beq     @f6c3
        ldx     $0ac0
        bmi     @f6c0
        jsr     (.loword(TblF78A),x)
@f6c0:
        jsr     L_85F6C8
@f6c3:
        plb
        plp
        ply
        plx
        rtl

; ------------------------------------------------------------------------------

; [ L_85F6C8 ]  $85F6C8

L_85F6C8:
        lda     #$efff
        trb     wJoyPress
        trb     wJoyHeld
        lda     $098c
        ora     wClearWait
        ora     $0aec
        bne     @f6e4
        lda     $0ad6
        asl     a
        tax
        jsr     (.loword(TblF6E5),x)
@f6e4:
        rts

; ------------------------------------------------------------------------------

; $85F6E5: pointer table (TblF6E5_0-4 and one more), decoded from the ROM by "make rip"

TblF6E5:
.include "assets/ptr/tblf6e5.inc"

; ------------------------------------------------------------------------------

; [ TblF6E5_0 ]  $85F6F1

TblF6E5_0:
.a16
        lda     $0ac4
        bne     @f703
        lda     #$0000
        jsr     L_85FB4E
        sta     $0adc
        inc     $0ad6
        rts
@f703:
        inc     $0ad6
        inc     $0ad6
        rts

; ------------------------------------------------------------------------------

; [ TblF6E5_1 ]  $85F70A

TblF6E5_1:
        dec     $0adc
        beq     @f712
        bmi     @f712
        rts
@f712:
        inc     $0ad6

; ------------------------------------------------------------------------------

; [ TblF6E5_2 ]  $85F715

TblF6E5_2:
        lda     $0ac4
        bne     @f736
        lda     #$0003
        jsr     L_85FB6E
        bcc     @f729
        stz     $0adc
        inc     $0ad6
        rts
@f729:
        lda     #$0001
        jsr     L_85FB4E
        sta     $0adc
        inc     $0ad6
        rts
@f736:
        lda     #$0002
        jsr     L_85FB4E
        sta     $0adc
        inc     $0ad6
        rts

; ------------------------------------------------------------------------------

; [ TblF6E5_3 ]  $85F743

TblF6E5_3:
        lda     $0adc
        dec     a
        bpl     @f74c
        lda     #$0000
@f74c:
        sta     $0adc
        lda     $0ad2
        sec
        ldy     wPlayer
        sbc     wAimAngle,y
        bne     @f762
        lda     $0adc
        beq     @f773
        bra     @f772
@f762:
        bpl     @f76c
        lda     #$0200
        tsb     wJoyHeld
        bra     @f772
@f76c:
        lda     #$0100
        tsb     wJoyHeld
@f772:
        rts
@f773:
        lda     $0ad4
        bmi     @f772
        beq     @f772
        inc     $0ad6

; ------------------------------------------------------------------------------

; [ TblF6E5_4 ]  $85F77D

TblF6E5_4:
        stz     $0ad4
        lda     #$8000
        tsb     wJoyPress
        stz     $0ad6
        rts

; ------------------------------------------------------------------------------

; $85F78A: pointer table (TblF78A_0-9), decoded from the ROM by "make rip"

TblF78A:
.include "assets/ptr/tblf78a.inc"

; ------------------------------------------------------------------------------

; [ TblF78A_0 ]  $85F79E

TblF78A_0:
.a16
        jsr     L_85FAC4
        lda     #$ffff
        sta     $0ad4
        stz     $0ad6
        stz     $0ac6
        stz     $0ac8
        jsr     L_85FA50
        stz     $0ace

; ------------------------------------------------------------------------------

; [ TblF78A_1 ]  $85F7B6

TblF78A_1:
        lda     #$0001
        sta     $0acc
@f7bc:
        lda     $0ac6
        lsr     a
        ora     #$0040
        bcc     @f7c8
        eor     #$007f
@f7c8:
        sta     $b0
        jsr     L_85FAF8
        lda     $b2
        and     #$00fe
        tax
        lda     $7ffc00,x
        bne     @f7f2
        lda     $b0
        sta     $7ffc00,x
        sta     $0aca
        inc     $0ac8
        txa
        ldx     $0ace
        sta     $7fff00,x
        inx
        inx
        stx     $0ace
@f7f2:
        lda     $0ac6
        inc     a
        cmp     #$0078
        bcs     @f80a
        sta     $0ac6
        dec     $0acc
        bne     @f7bc
        lda     #$0002
        sta     $0ac0
        rts
@f80a:
        lda     #$0004
        sta     $0ac0
        rts

; ------------------------------------------------------------------------------

; [ TblF78A_2 ]  $85F811

TblF78A_2:
        lda     #$0040
        stz     $0ac6
        stz     $0ac8
        sta     $0aca
        stz     $0acc
        lda     #$0006
        sta     $0ac0
        rts

; ------------------------------------------------------------------------------

; [ TblF78A_3 ]  $85F827

TblF78A_3:
.i16
        ldx     $0ac6
@f82a:
        cpx     #$0100
        beq     @f839
        lda     $7ffc00,x
        bne     @f840
        inx
        inx
        bra     @f82a
@f839:
        lda     #$0008
        sta     $0ac0
        rts
@f840:
        stx     $0ac6
        stx     $b0
        ldy     wPlayer
        lda     wCurBall,y
        sta     $b2
        phx
        jsr     L_85FBA0
        plx
        sta     $7ffe00,x
        cmp     #$0002
        bcc     @f86f
        cmp     $0ac8
        bcc     @f86f
        beq     @f86f
        sta     $0ac8
        lda     $7ffc00,x
        sta     $0aca
        inc     $0acc
@f86f:
        inx
        inx
        stx     $0ac6
        lda     #$0006
        sta     $0ac0
        rts

; ------------------------------------------------------------------------------

; [ TblF78A_4 ]  $85F87B

TblF78A_4:
        lda     $0ac4
        bne     @f8a6
        lda     $0acc
        beq     @f89c
        dec     a
        bne     @f88a
        bra     @f89f
@f88a:
        lda     #$0005
        jsr     L_85FB6E
        bcs     @f897
        jsr     L_85F9D2
        bra     @f89f
@f897:
        jsr     L_85F99E
        bra     @f89f
@f89c:
        jsr     L_85F983
@f89f:
        lda     #$0010
        sta     $0ac0
        rts
@f8a6:
        lda     $0acc
        beq     @f8b5
        dec     a
        bne     @f8b0
        bra     @f8b8
@f8b0:
        jsr     L_85F99E
        bra     @f8b8
@f8b5:
        jsr     L_85F983
@f8b8:
        lda     #$0010
        sta     $0ac0
        rts

; ------------------------------------------------------------------------------

; [ TblF78A_8 ]  $85F8BF

TblF78A_8:
        lda     #$0007
        jsr     L_85FB6E
        lda     #$0000
        bcs     @f8d8
        jsl     RngNext
        lda     wRngSeed
        and     #$0004
        clc
        sbc     #$0002
@f8d8:
        clc
        adc     $0aca
        cmp     #$0004
        bcs     @f8e4
        lda     #$0004
@f8e4:
        cmp     #$007c
        bcc     @f8ec
        lda     #$007c
@f8ec:
        sta     $0ad2
        lda     #$0001
        sta     $0ad4
        lda     #$0012
        sta     $0ac0

; ------------------------------------------------------------------------------

; [ TblF78A_9 ]  $85F8FB

TblF78A_9:
        rts

; ------------------------------------------------------------------------------

; [ TblF78A_6 ]  $85F8FC

TblF78A_6:
        stz     $0ac6
        stz     $0ac8
        stz     $0acc

; ------------------------------------------------------------------------------

; [ TblF78A_7 ]  $85F905

TblF78A_7:
        ldy     wPlayer
        ldx     $0ac6
        lda     $7fff00,x
        tax
        lda     $7ffe00,x
        cmp     #$0003
        bcs     @f958
        lda     $7ffc00,x
        beq     @f958
        stx     $b4
        lda     wCurBall,y
        sta     $b6
        stx     $b8
        ldx     $0ac8
        lda     $7fff00,x
        tax
        lda     $7ffc00,x
        beq     @f958
        stx     $b0
        lda     wNextBall,y
        sta     $b2
        cpx     $b8
        beq     @f958
        pei     ($b8)
        jsr     L_85FB82
        plx
        cmp     $0acc
        beq     @f958
        bcc     @f958
        sta     $0acc
        lda     $7ffc00,x
        sta     $0aca
@f958:
        ldx     $0ac6
        inx
        inx
        stx     $0ac6
        cpx     $0ace
        bne     @f975
        stz     $0ac6
        ldx     $0ac8
        inx
        inx
        stx     $0ac8
        cpx     $0ace
        beq     @f97c
@f975:
        lda     #$000e
        sta     $0ac0
        rts
@f97c:
        lda     #$0010
        sta     $0ac0
        rts

; ------------------------------------------------------------------------------

; [ L_85F983 ]  $85F983

L_85F983:
        ldx     #$0000
        lda     #$0040
        sta     $0aca
@f98c:
        lda     $7ffc00,x
        beq     @f996
        sta     $0aca
        rts
@f996:
        inx
        inx
        cpx     #$00b0
        bcc     @f98c
        rts

; ------------------------------------------------------------------------------

; [ L_85F99E ]  $85F99E

L_85F99E:
        jsr     L_85FA34
        lda     #$0040
        sta     $0aca
        stz     $b0
@f9a9:
        lda     [$c0]
        and     #$00ff
        cmp     #$00ff
        beq     @f9d1
        tax
        lda     $7ffc00,x
        beq     @f9cd
        lda     $7ffe00,x
        cmp     $b0
        beq     @f9cd
        bcc     @f9cd
        sta     $b0
        lda     $7ffc00,x
        sta     $0aca
@f9cd:
        inc     $c0
        bra     @f9a9
@f9d1:
        rts

; ------------------------------------------------------------------------------

; [ L_85F9D2 ]  $85F9D2

L_85F9D2:
        jsr     L_85FA34
        lda     #$0040
        sta     $0aca
@f9db:
        lda     [$c0]
        and     #$00ff
        cmp     #$00ff
        beq     @fa01
        tax
        lda     $7ffc00,x
        beq     @f9fd
        lda     $7ffe00,x
        cmp     #$0003
        bcc     @f9fd
        lda     $7ffc00,x
        sta     $0aca
        rts
@f9fd:
        inc     $c0
        bra     @f9db
@fa01:
        rts

; ------------------------------------------------------------------------------

; $85FA02-$85FA33 (50 bytes)

D_85FA02:
        .incbin "assets/data/bank_85/85fa02.bin"

; ------------------------------------------------------------------------------

; [ L_85FA34 ]  $85FA34

L_85FA34:
.a16
        lda     #.loword(D_85FC0C)
        sta     $c0
        lda     #.loword(D_85FC60)
        sta     $c4
        phk
        phk
        pla
        sta     $c2
        ldy     wPlayer
        lda     wRowParity,y
        beq     @fa4f
        lda     $c4
        sta     $c0
@fa4f:
        rts

; ------------------------------------------------------------------------------

; [ L_85FA50 ]  $85FA50

L_85FA50:
        php
        longai
        lda     #$0000
        ldx     #$00fe
@fa59:
        sta     $7ffc00,x
        dex
        dex
        bpl     @fa59
        plp
        rts

; ------------------------------------------------------------------------------

; $85FA63-$85FAC3 (97 bytes)

D_85FA63:
        .incbin "assets/data/bank_85/85fa63.bin"

; ------------------------------------------------------------------------------

; [ L_85FAC4 ]  $85FAC4

L_85FAC4:
        php
        phb
        shorta
        lda     #$7f
        pha
        plb
        longai
        lda     f:wPlayer
        lsr     a
        xba
        tay
        lda     .loword(wBoard+$60),y
        ora     .loword(wBoard+$62),y
        ora     .loword(wBoard+$64),y
        ora     .loword(wBoard+$66),y
        ora     .loword(wBoard+$68),y
        ora     .loword(wBoard+$6a),y
        ora     .loword(wBoard+$6c),y
        ora     .loword(wBoard+$6e),y
        sta     f:$000ac4
        sta     f:$000ac2
        plb
        plp
        rts

; ------------------------------------------------------------------------------

; [ L_85FAF8 ]  $85FAF8

L_85FAF8:
        php
        phb
        shorta
        lda     #$81
        pha
        plb
        longai
        ldy     wPlayer
        tya
        lsr     a
        xba
        sta     $b2
        lda     $b0
        and     #$007f
        asl     a
        tax
        lda     wRowParity,y
        bne     @fb1b
        ldy     .loword(ShotPathTblRow8),x
        bra     @fb1e
@fb1b:
        ldy     .loword(ShotPathTblRow7),x
@fb1e:
        lda     a:$0000,y
        and     #$00ff
        cmp     #$00ff
        beq     @fb37
        ora     $b2
        tax
        lda     f:wBoard,x
        bne     @fb37
        iny
        iny
        iny
        bra     @fb1e
@fb37:
        lda     a:$0001,y
        and     #$00ff
        asl     a
        asl     a
        sta     $b4
        lda     a:$0002,y
        and     #$00ff
        ora     $b2
        sta     $b2
        plb
        plp
        rts

; ------------------------------------------------------------------------------

; [ L_85FB4E ]  $85FB4E

L_85FB4E:
        phx
        asl     a
        pha
        lda     $0b3a
        asl     a
        asl     a
        adc     $0b3a
        asl     a
        ldx     wPlayer
        adc     wCpuLevel,x
        dec     a
        asl     a
        asl     a
        asl     a
        asl     a
        adc     $01,s
        tax
        pla
        lda     .loword(D_85FCB3),x
        plx
        rts

; ------------------------------------------------------------------------------

; [ L_85FB6E ]  $85FB6E

L_85FB6E:
        jsr     L_85FB4E
        pha
        jsl     RngNext
        lda     wRngSeed
        lsr     a
        lsr     a
        and     #$000f
        cmp     $01,s
        pla
        rts

; ------------------------------------------------------------------------------

; [ L_85FB82 ]  $85FB82

L_85FB82:
        ldy     wPlayer
        tya
        lsr     a
        xba
        ora     $b4
        tax
        lda     $b6
        sta     f:wBoard,x
        phx
        jsr     L_85FBA0
        plx
        pha
        lda     #$0000
        sta     f:wBoard,x
        pla
        rts

; ------------------------------------------------------------------------------

; [ L_85FBA0 ]  $85FBA0

L_85FBA0:
        ldy     wPlayer
        tya
        lsr     a
        xba
        ora     $b0
        tax
        stx     $b0
        lda     $b2
        sta     f:wBoard,x
        phx
        jsl     CountMatchGroup
        plx
        lda     #$0000
        sta     f:wBoard,x
        lda     $b4
        cmp     #$0003
        bcs     @fbc6
        rts
@fbc6:
        clc
        adc     #$0008
        rts

; ------------------------------------------------------------------------------

; $85FBCB-$85FE92 (712 bytes)

D_85FBCB:
        .incbin "assets/data/bank_85/85fbcb.bin", $0000, $0041
D_85FC0C:
        .incbin "assets/data/bank_85/85fbcb.bin", $0041, $0054
D_85FC60:
        .incbin "assets/data/bank_85/85fbcb.bin", $0095, $0053
D_85FCB3:
        .incbin "assets/data/bank_85/85fbcb.bin", $00e8
