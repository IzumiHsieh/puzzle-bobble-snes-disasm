; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: aim_guide.asm                                                        |
; |                                                                            |
; | description: dotted shot guide                                             |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; [ DrawAimGuide ]  $809BC5

; dots go to sprites 0-47 with no bounds check, then the rest are hidden until
; y == $c0 exactly. more than 48 dots would make that loop run through memory.
; worst case for angles 4-124 is 47 dots (angle 4), computed from the path times
DrawAimGuide:
        php
        longai
        lda     $0a02
        beq     @9bd2
        plp
        jml     L_85DF95
@9bd2:
        ldy     wPlayer
        lda     wAimAngle,y
        sta     $b0
        lda     wShotTime,y
        sta     $c0
        lda     $081c
        sta     $b2
        inc     a
        sta     $081c
        lda     $b0
        and     #$007f
        asl     a
        tax
        lda     f:AimTbl2,x
        asl     a
        sta     $b4
        asl     a
        asl     a
        asl     a
        sta     $b8
        lda     f:AimTbl1,x
        asl     a
        sta     $b6
        asl     a
        asl     a
        asl     a
        sta     $ba
        lda     $b2
        lsr     a
        lsr     a
        and     #$0007
        tax
        lda     #$7f00
@9c12:
        dex
        bmi     @9c1a
        sec
        sbc     $b4
        bra     @9c12
@9c1a:
        sta     $bc
        lda     $b2
        lsr     a
        lsr     a
        and     #$0007
        tax
        lda     #$b400
@9c27:
        dex
        bmi     @9c2f
        sec
        sbc     $b6
        bra     @9c27
@9c2f:
        sta     $be
        lda     $b2
        lsr     a
        lsr     a
        and     #$0007
        eor     #$ffff
        inc     a
        clc
        adc     $c0
        sta     $c0
        ldy     #$0000
        lda     $b2
        and     #$0001
        asl     a
        asl     a
        asl     a
        asl     a
        sta     $b2
        stz     $b6
@9c51:
        lda     $b6
        inc     a
        and     #$001f
        sta     $b6
        and     #$0010
        cmp     $b2
        bne     @9c80
        lda     $bc
        and     #$ff00
        xba
        sta     $b4
        lda     $be
        and     #$ff00
        ora     $b4
        sec
        sbc     #$0101
        sta     wOamBuf,y
        lda     #$3624
        sta     wOamBuf+2,y
        iny
        iny
        iny
        iny
@9c80:
        sec
        lda     $bc
        sbc     $b8
        cmp     #$5500
        bcs     @9c9e
        sbc     #$54ff
        eor     #$ffff
        sec
        adc     #$5500
        pha
        lda     $b8
        eor     #$ffff
        inc     a
        sta     $b8
        pla
@9c9e:
        cmp     #$a900
        bcc     @9cb7
        sbc     #$a900
        eor     #$ffff
        sec
        adc     #$a900
        pha
        lda     $b8
        eor     #$ffff
        inc     a
        sta     $b8
        pla
@9cb7:
        sta     $bc
        sec
        lda     $be
        sbc     $ba
        sta     $be
        cmp     #$2500
        bcc     @9cd2
        lda     $c0
        sec
        sbc     #$0008
        sta     $c0
        bmi     @9cd2
        jmp     @9c51
@9cd2:
        cpy     #$00c0
        bne     @9cd9
        plp
        rtl
@9cd9:
        lda     #$e000
        bra     @9ce5
@9cde:
        sta     wOamBuf,y
        iny
        iny
        iny
        iny
@9ce5:
        cpy     #$00c0
        bne     @9cde
        plp
        rtl
