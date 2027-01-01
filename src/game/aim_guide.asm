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
; for angles 4-124 the distance cutoff limits it to 47, whatever the shot time
DrawAimGuide:
        php
        longai
        lda     wAltSprites
        beq     @ifVar0a02Zero
        plp
        jml     DrawAimGuideAlt
@ifVar0a02Zero:
        ldy     wPlayer
        lda     wAimAngle,y
        sta     $b0
        lda     wShotTime,y
        sta     $c0
        lda     wAimGuideStep
        sta     $b2
        inc     a
        sta     wAimGuideStep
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
@loop:
        dex
        bmi     @ifCountNegative
        sec
        sbc     $b4
        bra     @loop
@ifCountNegative:
        sta     $bc
        lda     $b2
        lsr     a
        lsr     a
        and     #$0007
        tax
        lda     #$b400
@loop2:
        dex
        bmi     @ifCountNegative2
        sec
        sbc     $b6
        bra     @loop2
@ifCountNegative2:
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
@loop3:
        lda     $b6
        inc     a
        and     #$001f
        sta     $b6
        and     #$0010
        cmp     $b2
        bne     @skipIfCountIsNotTmpB2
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
@skipIfCountIsNotTmpB2:
        sec
        lda     $bc
        sbc     $b8
        cmp     #$5500
        bcs     @skipIfTmpBCAtLeastx5500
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
@skipIfTmpBCAtLeastx5500:
        cmp     #$a900
        bcc     @skipIfCountBelowxA900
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
@skipIfCountBelowxA900:
        sta     $bc
        sec
        lda     $be
        sbc     $ba
        sta     $be
        cmp     #$2500
        bcc     @join
        lda     $c0
        sec
        sbc     #$0008
        sta     $c0
        bmi     @join
        jmp     @loop3
@join:
        cpy     #$00c0
        bne     @ifYIsNot192
        plp
        rtl
@ifYIsNot192:
        lda     #$e000
        bra     @join2
@loop4:
        sta     wOamBuf,y
        iny
        iny
        iny
        iny
@join2:
        cpy     #$00c0
        bne     @loop4
        plp
        rtl
