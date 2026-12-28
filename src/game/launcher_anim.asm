; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: launcher_anim.asm                                                    |
; |                                                                            |
; | description: launcher operator animation                                   |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; [ L_80EAA9 ]  $80EAA9

L_80EAA9:
        php
        phb
        phk
        plb
        longai
        ldy     #$0000
        jsr     L_80EABD
        iny
        iny
        jsr     L_80EABD
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_80EABD ]  $80EABD

L_80EABD:
        lda     #.loword(D_80ED66)
        sta     $093c,y
        lda     #$0001
        sta     $0940,y
        lda     #$0000
        sta     $0944,y
        lda     #.loword(D_80ED7E)
        sta     $0948,y
        lda     #$0001
        sta     $094c,y
        lda     #$0000
        sta     $0950,y
        rts

; ------------------------------------------------------------------------------

; [ L_80EAE2 ]  $80EAE2

L_80EAE2:
        php
        phb
        phk
        plb
        ldy     wPlayer
        lda     $0940,y
        dec     a
        bne     @skipIfVar0940IsNot1
        lda     $093c,y
@loop:
        tax
        lda     a:$0000,x
        bpl     @ifVar0000Positive
        lda     #.loword(D_80ED66)
        sta     $093c,y
        bra     @loop
@ifVar0000Positive:
        sta     $0944,y
        txa
        clc
        adc     #$0004
        sta     $093c,y
        lda     a:$0002,x
@skipIfVar0940IsNot1:
        sta     $0940,y
        lda     wPlayerState,y
        bne     @return
        lda     $094c,y
        dec     a
        bpl     @skipIfCountPositive
        lda     $0948,y
@loop2:
        tax
@loop3:
        lda     a:$0000,x
        cmp     #$fffe
        bne     @ifVar0000IsNotxFFFE
        lda     #$0012
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        inx
        inx
        bra     @loop3
@ifVar0000IsNotxFFFE:
        cmp     #$fffd
        bne     @ifAIsNotxFFFD
        lda     #$0001
        sta     wForcedShot,y
        inx
        inx
        bra     @loop3
@ifAIsNotxFFFD:
        cmp     #$fffc
        bne     @ifAIsNotxFFFC
        lda     #$0001
        jsl     L_80EA3D
        inx
        inx
        bra     @loop3
@ifAIsNotxFFFC:
        cmp     #$0000
        bpl     @ifANotUnder0
        lda     #.loword(D_80ED7E)
        sta     $0948,y
        bra     @loop2
@ifANotUnder0:
        sta     $0950,y
        txa
        clc
        adc     #$0004
        sta     $0948,y
        jsr     L_80EDF6
@skipIfCountPositive:
        sta     $094c,y
@return:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; $80EB7C-$80EB83 (8 bytes)

D_80EB7C:
        .incbin "assets/data/bank_80/80eb7c.bin"

; ------------------------------------------------------------------------------

; [ L_80EB84 ]  $80EB84

L_80EB84:
        php
        phb
        phk
        plb
        longai
        lda     wTwoBoards
        asl     a
        ora     wPlayer
        tay
        lda     .loword(D_80EAA1),y
        sta     $c4
        pha
        lsr     a
        lsr     a
        tax
        ldy     wPlayer
        lda     $0944,y
        dec     a
        and     #$0002
        bne     @ifCountHasBits0002
        lda     #$aaaa
        bra     @join
@ifCountHasBits0002:
        lda     #$aaa2
@join:
        sta     wOamHiBuf,x
        stz     $c8
        lda     #$a018
        sta     $b0
        lda     #$3800
        sta     $b2
        ldy     wPlayer
        lda     $0944,y
        dec     a
        asl     a
        asl     a
        asl     a
        adc     #.loword(D_80ECBA)
        sta     $ba
        stz     $bc
        lda     #$0002
        sta     $be
        jsr     L_80EC3F
        pla
        asl     a
        asl     a
        tax
        ldy     wPlayer
        tya
        and     wTwoBoards
        beq     @join2
        lda     $0944,y
        dec     a
        and     #$0002
        beq     @join2
        lda     wOamBuf+4,x
        clc
        adc     #$0008
        sta     wOamBuf+4,x
@join2:
        lda     #$ffff
        sta     $c8
        lda     #$9bf8
        sta     $b0
        ldy     wPlayer
        lda     $0902,y
        sta     $b2
        lda     $0950,y
        asl     a
        asl     a
        adc     #.loword(D_80ED4A)
        sta     $ba
        lda     #$0001
        sta     $be
        jsr     L_80EC3F
        lda     #$9bf8
        sta     $b0
        ldy     wPlayer
        lda     $0902,y
        sta     $b2
        lda     $0950,y
        asl     a
        asl     a
        asl     a
        asl     a
        adc     #.loword(D_80ECDA)
        sta     $ba
        lda     #$0004
        sta     $be
        jsr     L_80EC3F
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_80EC3F ]  $80EC3F

L_80EC3F:
        lda     wTwoBoards
        and     wPlayer
        bne     @ifTwoBoardsHasMaskPlayer
        stz     $b4
        lda     #$ffff
        sta     $b8
        bra     @join2
@ifTwoBoardsHasMaskPlayer:
        lda     $c8
        bne     @ifTmpC8NonZero
        lda     #$4000
        eor     $b2
        sta     $b2
        lda     #$00ff
        sta     $b4
        lda     #$00de
        sta     $b8
        bra     @join
@ifTmpC8NonZero:
        stz     $b4
        lda     #$ffff
        sta     $b8
@join:
        lda     $b0
        eor     #$00ff
        clc
        sbc     #$00ce
        sta     $b0
@join2:
        lda     wTwoBoards
        asl     a
        ora     wPlayer
        tax
        lda     .loword(D_80EB7C),x
        adc     $b0
        sta     $b0
        lda     $c4
        adc     $bc
        asl     a
        asl     a
        tax
        lda     $bc
        adc     $be
        sta     $bc
        ldy     #$0000
@countLoop:
        lda     ($ba),y
        bmi     @skipIfTmpBANegative
        eor     $b4
        sbc     $b8
        clc
        adc     $b0
@skipIfTmpBANegative:
        sta     wOamBuf,x
        iny
        iny
        lda     ($ba),y
        iny
        iny
        eor     $b2
        sta     wOamBuf+2,x
        inx
        inx
        inx
        inx
        dec     $be
        bne     @countLoop
        rts

; ------------------------------------------------------------------------------

; $80ECBA-$80EDBD (260 bytes)

D_80ECBA:
        .incbin "assets/data/bank_80/80ecba.bin", $0000, $0020
D_80ECDA:
        .incbin "assets/data/bank_80/80ecba.bin", $0020, $0070
D_80ED4A:
        .incbin "assets/data/bank_80/80ecba.bin", $0090, $001c
D_80ED66:
        .incbin "assets/data/bank_80/80ecba.bin", $00ac, $0006
D_80ED6C:
        .incbin "assets/data/bank_80/80ecba.bin", $00b2, $0012
D_80ED7E:
        .incbin "assets/data/bank_80/80ecba.bin", $00c4

; ------------------------------------------------------------------------------

; [ L_80EDBE ]  $80EDBE

L_80EDBE:
        phy
        php
        phb
        phk
        plb
        longai
        ldy     wPlayer
        lda     #.loword(D_80ED6C)
        sta     $093c,y
        lda     #$0001
        sta     $0940,y
        plb
        plp
        ply
        rtl

; ------------------------------------------------------------------------------

; [ L_80EDD8 ]  $80EDD8

L_80EDD8:
        phy
        php
        phb
        phk
        plb
        longai
        ldy     wPlayer
        lda     #.loword(D_80ED7E)
        sta     $0948,y
        lda     #$0001
        sta     $094c,y
        dec     a
        sta     $0950,y
        plb
        plp
        ply
        rtl

; ------------------------------------------------------------------------------

; [ L_80EDF6 ]  $80EDF6

L_80EDF6:
        lda     a:$0002,x
        cmp     #$012c
        bne     @return
        lda     wTwoBoards
        eor     #$0002
        ora     wCpuLevel
        ora     wCpuLevel+2
        beq     @ifTwoBoardsZero
        lda     a:$0002,x
        bra     @return
@ifTwoBoardsZero:
        lda     wHandicap,y
        dec     a
        asl     a
        phx
        tax
        lda     f:D_80EE22,x
        plx
        clc
        adc     a:$0002,x
@return:
        rts
