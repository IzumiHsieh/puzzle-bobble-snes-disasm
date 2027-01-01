; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: settings.asm                                                         |
; |                                                                            |
; | description: settings and high score defaults and validation               |
; +----------------------------------------------------------------------------+

.segment "menu_code"

; ------------------------------------------------------------------------------

; [ L_8FAC52 ]  $8FAC52

L_8FAC52:
.a16
.i16
        lda     #$0000
        tax
@loop:
        sta     wButtonMap,x
        sta     wButtonMap+14,x
        inx
        inx
        cpx     #$000e
        bne     @loop
        stz     $b0
        stz     $b2
@loop2:
        ldx     $b0
        lda     $0b20,x
        beq     @skipIfVar0b20Zero
        ldx     $b2
        dec     a
        bne     @ifCountNonZero
        lda     f:D_8FA76D
        sta     wButtonMap,x
        lda     f:D_8FA76F
        sta     wButtonMap+2,x
        lda     f:D_8FA771
        sta     wButtonMap+4,x
        lda     f:D_8FA773
        sta     wButtonMap+6,x
        bra     @skipIfVar0b20Zero
@ifCountNonZero:
        lda     f:D_8FA76D
        sta     wButtonMap+8,x
        lda     f:D_8FA76F
        sta     wButtonMap+10,x
@skipIfVar0b20Zero:
        ldx     $b0
        lda     $0b22,x
        beq     @skipIfVar0b22Zero
        ldx     $b2
        dec     a
        bne     @ifCountNonZero2
        lda     f:D_8FA775
        ora     wButtonMap,x
        sta     wButtonMap,x
        lda     f:D_8FA777
        ora     wButtonMap+2,x
        sta     wButtonMap+2,x
        bra     @skipIfVar0b22Zero
@ifCountNonZero2:
        dec     a
        bne     @ifCountNonZero3
        lda     f:D_8FA775
        ora     wButtonMap+8,x
        sta     wButtonMap+8,x
        lda     f:D_8FA777
        ora     wButtonMap+10,x
        sta     wButtonMap+10,x
        bra     @skipIfVar0b22Zero
@ifCountNonZero3:
        lda     f:D_8FA775
        ora     f:D_8FA777
        ora     wButtonMap+12,x
        sta     wButtonMap+12,x
@skipIfVar0b22Zero:
        inc     $b0
        inc     $b0
        inc     $b0
        inc     $b0
        ldy     #$0000
@loop3:
        ldx     $b0
        lda     $0b20,x
        beq     @skipIfVar0b20Zero2
        dec     a
        asl     a
        tax
        lda     f:D_8FA763,x
        clc
        adc     $b2
        pha
        phy
        plx
        lda     f:D_8FA779,x
        plx
        ora     wButtonMap,x
        sta     wButtonMap,x
@skipIfVar0b20Zero2:
        inc     $b0
        inc     $b0
        iny
        iny
        cpy     #$0008
        bne     @loop3
        lda     $b0
        cmp     #$0018
        bcs     @return
        lda     #$000c
        sta     $b0
        lda     #$000e
        sta     $b2
        jmp     @loop2
@return:
        rts

L_8FAD32:
        lda     #$000c
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        ldx     #$001e
@countLoop:
        jsl     WaitFrame
        dex
        bne     @countLoop
        lda     #$0000
        sta     $b6
        stz     $b4
        stz     $b0
        jsl     QueueSound
        jsr     L_8FAC52
        jsr     L_8FA781
        rts

; ------------------------------------------------------------------------------

; [ L_8FAD60 ]  $8FAD60

L_8FAD60:
        jsl     WaitFrame
        jsl     WaitFrame
        lda     #$0005
        sec
        sbc     wDropSetting
        cmp     #$0002
        bcc     @skipIfTbl8584A5ResultBelow2
        dec     a
@skipIfTbl8584A5ResultBelow2:
        sta     $0538
        lda     wDifficulty
        sta     $053a
        lda     wMatchLength
        lsr     a
        sta     $053c
        lda     wSoundMode
        sta     $0540
        lda     $b4
        and     #$0001
        sta     $052a
        asl     a
        tax
        lda     f:D_8FA6F9,x
        sta     $052c
        lda     f:D_8FA6FD,x
        sta     $052e
        lda     f:D_8FA701,x
        sta     $0530
        sta     $0532
        lda     f:D_8FA705,x
        sta     $0536
        lda     f:D_8FA709,x
        sta     $0534
        lda     $052a
        beq     @skipIfVar052aZero
        lda     $0530
        sec
        sbc     $04d2
        sta     $0530
        lda     $0532
        sec
        sbc     $04d4
        sta     $0532
@skipIfVar052aZero:
        stz     $04d6
        stz     $04d8
        stz     $04f0
        lda     #.loword(D_8F8A47)
        sta     $04e2
        lda     #.loword(D_8F8915)
        sta     $04de
        lda     #$0078
        sta     $04e4
        sta     $04ec
        stz     $04e6
        stz     $04ee
        stz     $04ea
        jsl     ClearBg3Map
        lda     #$ffff
@loop:
        inc     a
        pha
        lda     $052a
        inc     a
        inc     a
        inc     a
        sta     $b0
        pla
        pha
        sta     $b2
        lda     #$2000
        sta     $b4
        stz     $b6
        jsr     L_8F969E
        pla
        cmp     $052c
        bne     @loop
        jsr     L_8FA892
        lda     #$000f
        sta     wINIDISP
        bra     @join
@loop2:
        jsl     WaitFrame
@join:
        jsr     L_8FA7B3
        jsr     L_8FA892
        jsr     L_8FA8BD
        jsr     L_8FA99A
        lda     $b4
        bne     @ifTmpB4NonZero
        jmp     L_8FAD32
@ifTmpB4NonZero:
        dec     a
        bne     @ifCountNonZero
        jsr     L_8FA781
        lda     #$000c
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        ldx     #$001e
@countLoop:
        jsl     WaitFrame
        dex
        bne     @countLoop
        jsr     L_8FAD60
        jmp     L_8FAD60
@ifCountNonZero:
        jmp     @loop2

; ------------------------------------------------------------------------------

; [ L_8FAE6B ]  $8FAE6B

L_8FAE6B:
        lda     $b0
        and     #$000f
        cmp     #$0009
        bcs     @join
        lda     $b0
        and     #$00f0
        cmp     #$0090
        bcs     @join
        lda     $b0
        and     #$0f00
        cmp     #$0900
        bcs     @join
        lda     $b0
        and     #$f000
        cmp     #$9000
        bcs     @join
        stz     $b0
        rts
@join:
        stz     $b0
        dec     $b0
        rts

; ------------------------------------------------------------------------------

; [ L_8FAE9B ]  $8FAE9B

L_8FAE9B:
        stz     $b0
        lda     $0b40
        cmp     #$0065
        bcc     @ifVar0b40Below101
        jmp     @join3
@ifVar0b40Below101:
        lda     $0b42
        sta     $b0
        jsr     L_8FAE6B
        lda     $b0
        sta     $be
        lda     $0b44
        sta     $b0
        jsr     L_8FAE6B
        lda     $b0
        ora     $be
        sta     $be
        lda     $0b46
        sta     $b0
        jsr     L_8FAE6B
        lda     $b0
        ora     $be
        sta     $be
        lda     $0b4c
        sta     $b0
        jsr     L_8FAE6B
        lda     $b0
        ora     $be
        sta     $be
        lda     $0b48
        sta     $b0
        jsr     L_8FAE6B
        lda     $b0
        ora     $be
        sta     $be
        lda     $0b4e
        sta     $b0
        jsr     L_8FAE6B
        lda     $b0
        ora     $be
        sta     $be
        lda     $0b4a
        cmp     #$0064
        bcc     @ifVar0b4aBelow100
        jmp     @join3
@ifVar0b4aBelow100:
        lda     $0b50
        cmp     #$0064
        bcc     @ifVar0b50Below100
        jmp     @join3
@ifVar0b50Below100:
        lda     $0b52
        sta     $b0
        jsr     L_8FAE6B
        lda     $b0
        ora     $be
        sta     $be
        lda     $0b54
        sta     $b0
        jsr     L_8FAE6B
        lda     $b0
        ora     $be
        sta     $be
        lda     $0b56
        sta     $b0
        jsr     L_8FAE6B
        lda     $b0
        ora     $be
        bne     @join3
        ldx     #$0000
@loop:
        lda     $0b20,x
        cmp     f:D_8FA735,x
        bcs     @join3
        lda     $0b2c,x
        cmp     f:D_8FA735,x
        bcs     @join3
        inx
        inx
        cpx     #$000c
        bne     @loop
        lda     wDropSetting
        cmp     #$0005
        beq     @join
        cmp     #$0004
        beq     @join
        cmp     #$0002
        beq     @join
        bra     @join3
@join:
        lda     wDifficulty
        cmp     #$0003
        bcs     @join3
        lda     wMatchLength
        cmp     #$0001
        beq     @join2
        cmp     #$0003
        beq     @join2
        cmp     #$0005
        beq     @join2
        cmp     #$0007
        beq     @join2
        bra     @join3
@join2:
        lda     wSoundMode
        cmp     #$0002
        bcs     @join3
        rts
@join3:
        dec     $b0
        rts

; ------------------------------------------------------------------------------

; [ L_8FAF97 ]  $8FAF97

L_8FAF97:
        jsr     L_8FAE9B
        lda     $b0
        beq     @skipIfTmpB0Zero
        ldx     #$0000
@loop:
        lda     f:D_8FA743,x
        sta     wDropSetting,x
        inx
        inx
        cpx     #$0008
        bne     @loop
        ldx     #$0000
@loop2:
        lda     f:D_8FA74B,x
        sta     $0b20,x
        inx
        inx
        cpx     #$0018
        bne     @loop2
        lda     #$000a
        sta     $0b40
        lda     #$0000
        sta     $0b42
        lda     #$0030
        sta     $0b44
        lda     #$0000
        sta     $0b46
        sta     $0b4c
        lda     #$0000
        sta     $0b48
        sta     $0b4e
        lda     #$0000
        sta     $0b4a
        sta     $0b50
        lda     #$0050
        sta     $0b52
        lda     #$0000
        sta     $0b54
        lda     #$0003
        sta     $0b56
@skipIfTmpB0Zero:
        jsr     L_8FAC52
        lda     #$00fd
        sec
        sbc     wSoundMode
        sta     $b0
        jsl     QueueSound
        rtl

; ------------------------------------------------------------------------------

; $8FB010-$8FB01B (12 bytes)

D_8FB010:
        .incbin "assets/data/bank_8f/8fb010.bin", $0000, $0004
D_8FB014:
        .incbin "assets/data/bank_8f/8fb010.bin", $0004, $0004
D_8FB018:
        .incbin "assets/data/bank_8f/8fb010.bin", $0008
