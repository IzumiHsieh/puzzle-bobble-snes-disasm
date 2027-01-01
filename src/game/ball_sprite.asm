; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: ball_sprite.asm                                                      |
; |                                                                            |
; | description: falling and flying ball sprites                               |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; [ L_80DCEA ]  $80DCEA

L_80DCEA:
        php
        phb
        longai
        lda     wTwoBoards
        bne     @ifTwoBoardsNonZero
        ldx     #$0262
        stx     $0996
        ldx     #$0327
        stx     $0998
        ldx     #$003e
        stx     $099a
        bra     @join
@ifTwoBoardsNonZero:
        ldx     #$0222
        stx     $0996
        ldx     #$0323
        stx     $0998
        ldx     #$003e
        stx     $099a
@join:
        shorta
        lda     #$7f
        pha
        plb
        longa
@countLoop:
        stz     $f100,x
        dex
        dex
        bpl     @countLoop
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_80DD2B ]  $80DD2B

L_80DD2B:
        phx
        phy
        php
        phb
        longi
        ldy     $099a
        shorta
        lda     #$7f
        pha
        plb
        longa
@countLoop:
        lda     $f100,y
        beq     @ifVarf100Zero
        dey
        dey
        bpl     @countLoop
@return:
        plb
        plp
        ply
        plx
        rtl
@ifVarf100Zero:
        sta     $dc00,y
        inc     a
        sta     $f100,y
        lda     f:wTwoBoards
        asl     a
        ora     f:wPlayer
        tax
        lda     f:D_80DCE2,x
        clc
        adc     $b0
        sta     $d600,y
        lda     #$0020
        clc
        adc     $b2
        xba
        sta     $d700,y
        lda     $b4
        dec     a
        asl     a
        tax
        lda     f:BallSpriteTiles,x
        sta     $f200,y
        bra     @return

; ------------------------------------------------------------------------------

; [ L_80DD7D ]  $80DD7D

L_80DD7D:
        phx
        phy
        php
        phb
        longi
        ldy     $099a
        shorta
        lda     #$7f
        pha
        plb
        longa
@countLoop:
        lda     $f100,y
        beq     @ifVarf100Zero
        dey
        dey
        bpl     @countLoop
@skipIfACarryClear:
        stz     $b6
@return:
        plb
        plp
        ply
        plx
        rtl
@ifVarf100Zero:
        lda     #$00b0
        sec
        sbc     $b2
        bcc     @skipIfACarryClear
        pha
        lsr     a
        lsr     a
        lsr     a
        sta     $b6
        pla
        pha
        ora     #$8000
        sta     $f100,y
        lda     #$0001
        sta     $dc00,y
        lda     f:wTwoBoards
        asl     a
        ora     f:wPlayer
        tax
        lda     f:D_80DCE2,x
        clc
        adc     $b0
        sta     $d600,y
        pla
        clc
        adc     $b2
        adc     #$0020
        xba
        sta     $d700,y
        lda     $b4
        dec     a
        asl     a
        tax
        lda     f:BallSpriteTiles,x
        sta     $f200,y
        bra     @return

; ------------------------------------------------------------------------------

; [ L_80DDE7 ]  $80DDE7

L_80DDE7:
        php
        phb
        longi
        ldy     $099a
        shorta
        lda     #$7f
        pha
        plb
        longa
        lda     #$0000
        sta     f:$0009d0
@countLoop:
        lda     $f100,y
        beq     @join
        lda     $dc00,y
        beq     @skipIfVardc00Zero
        dec     a
        beq     @ifCountZero
        jsr     L_80DED4
@skipIfVardc00Zero:
        lda     $f100,y
        clc
        adc     #$0030
        sta     $f100,y
        adc     $d700,y
        sta     $d700,y
        cmp     #$e000
        bcc     @join
@skipIfVarf100Positive:
        lda     #$0000
        sta     $f100,y
@join:
        dey
        dey
        bpl     @countLoop
        plb
        plp
        rtl
@ifCountZero:
        lda     #$ffff
        sta     f:$0009d0
        lda     $f100,y
        sec
        sbc     #$0008
        bpl     @skipIfVarf100Positive
        sta     $f100,y
        and     #$001f
        cmp     #$0018
        bcc     @ifABelow24
        lda     $d600,y
        dec     a
        sta     $d600,y
        bra     @join2
@ifABelow24:
        cmp     #$0008
        bcc     @ifABelow8
        lda     $d600,y
        inc     a
        sta     $d600,y
        bra     @join2
@ifABelow8:
        lda     $d600,y
        dec     a
        sta     $d600,y
@join2:
        lda     $d700,y
        sec
        sbc     #$0800
        sta     $d700,y
        bra     @join

; ------------------------------------------------------------------------------

; [ SpawnBallSprite ]  $80DE74
; uses a free slot in $7F:F100, drops the sprite if none

SpawnBallSprite:
        phx
        phy
        php
        phb
        longi
        ldy     $099a
        shorta
        lda     #$7f
        pha
        plb
        longa
@countLoop:
        lda     $f100,y
        beq     @ifVarf100Zero
        dey
        dey
        bpl     @countLoop
@return:
        plb
        plp
        ply
        plx
        rtl
@ifVarf100Zero:
        lda     #$fc7f
        sta     $f100,y
        lda     #$0002
        sta     $dc00,y
        lda     f:wTwoBoards
        asl     a
        ora     f:wPlayer
        tax
        lda     f:D_80DCE2,x
        clc
        adc     $b0
        sta     $d600,y
        lda     #$0020
        clc
        adc     $b2
        xba
        sta     $d700,y
        lda     $b4
        dec     a
        asl     a
        asl     a
        asl     a
        sta     $df00,y
        lda     #$0000
        sta     $dd00,y
        sta     $de00,y
        jsr     L_80DED4
        bra     @return

; ------------------------------------------------------------------------------

; [ L_80DED4 ]  $80DED4

L_80DED4:
        phx
        lda     $dd00,y
        inc     a
        cmp     #$0008
        bcc     @skipIfCountBelow8
        lda     $de00,y
        inc     a
        inc     a
        and     #$0006
        sta     $de00,y
        lda     #$0000
@skipIfCountBelow8:
        sta     $dd00,y
        lda     $df00,y
        ora     $de00,y
        tax
        lda     f:D_80DEFF,x
        sta     $f200,y
        plx
        rts

; ------------------------------------------------------------------------------

; $80DEFF-$80DF3E (64 bytes)

D_80DEFF:
        .incbin "assets/data/bank_80/80deff.bin"

; ------------------------------------------------------------------------------

; [ L_80DF3F ]  $80DF3F

L_80DF3F:
        php
        phb
        phk
        plb
        longai
        lda     $0a02
        beq     @ifVar0a02Zero
        plb
        plp
        jml     L_85E09D
@ifVar0a02Zero:
        lda     $0998
        sta     $b8
        lda     $0996
        sta     $c0
        inc     a
        inc     a
        sta     $c4
        ldx     $099a
        txa
        pha
        asl     a
        tay
        pla
        lsr     a
        lsr     a
        lsr     a
        sta     $be
@countLoop:
        lda     $7ff100,x
        beq     @skipIfVar7ff100Zero
        lda     $7ff200,x
        sta     ($c4),y
        lda     $7fd700,x
        and     #$ff00
        ora     $7fd600,x
        sta     ($c0),y
        dey
        dey
        dey
        dey
        bmi     @skipIfCountNegative
@skipIfVar7ff100Zero:
        dex
        dex
        bpl     @countLoop
        lda     #$e000
@countLoop2:
        sta     ($c0),y
        dey
        dey
        dey
        dey
        bpl     @countLoop2
@skipIfCountNegative:
        lda     #$aaaa
        ldy     #$0000
        sta     ($b8),y
        iny
        iny
        sta     ($b8),y
        ldx     $099a
        cpx     #$001e
        beq     @return
        iny
        iny
        sta     ($b8),y
        iny
        iny
        sta     ($b8),y
@return:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; $80DFB8-$80E057 (160 bytes)

D_80DFB8:
        .incbin "assets/data/bank_80/80dfb8.bin", $0000, $0018
D_80DFD0:
        .incbin "assets/data/bank_80/80dfb8.bin", $0018, $0008
D_80DFD8:
        .incbin "assets/data/bank_80/80dfb8.bin", $0020, $0002
D_80DFDA:
        .incbin "assets/data/bank_80/80dfb8.bin", $0022, $0002
D_80DFDC:
        .incbin "assets/data/bank_80/80dfb8.bin", $0024, $0002
D_80DFDE:
        .incbin "assets/data/bank_80/80dfb8.bin", $0026, $003a
D_80E018:
        .incbin "assets/data/bank_80/80dfb8.bin", $0060, $0002
D_80E01A:
        .incbin "assets/data/bank_80/80dfb8.bin", $0062, $0002
D_80E01C:
        .incbin "assets/data/bank_80/80dfb8.bin", $0064, $0002
D_80E01E:
        .incbin "assets/data/bank_80/80dfb8.bin", $0066
