; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: boss.asm                                                             |
; |                                                                            |
; | description: boss graphics, animation and health palette                   |
; +----------------------------------------------------------------------------+

.segment "system_code"

; ------------------------------------------------------------------------------

; [ L_85EECF ]  $85EECF

L_85EECF:
        php
        phb
        phk
        plb
        longai
        lda     wBossFlag
        bne     @ifBossFlagNonZero
        jmp     @return
@ifBossFlagNonZero:
        stz     $0a98
        stz     $0a9a
        stz     $0a9c
        stz     $0a9e
        stz     $0aa0
        lda     #$0001
        sta     $0aa2
        stz     $0aa4
        stz     $0aa6
        stz     $0ab2
        stz     $0ab4
        stz     $0aba
        lda     #$000c
        sta     wBossHP
        stz     wBossShots
        stz     wBossHits
        lda     #$1800
        sta     $0ab6
        stz     $0ab8
        lda     wPlayer
        eor     #$0002
        asl     a
        asl     a
        asl     a
        asl     a
        adc     #$001e
        tay
        ldx     #$001e
@countLoop:
        lda     f:D_82FE1C,x
        sta     wPalBuf+$1a0,y
        dey
        dey
        dex
        dex
        bne     @countLoop
        lda     #$0082
        sta     $c2
        lda     #$007e
        sta     $c6
        lda     #.loword(Gfx_82F339)
        sta     $c0
        lda     #$8000
        sta     $c4
        jsl     DecompressGfx
        lda     #$7800
        sta     hVMADDL
        lda     #$1000
        sta     hDASL0
        lda     #$8000
        sta     hA1TL0
        shorta
        lda     #$80
        sta     hVMAIN
        lda     #$7e
        sta     hA1B0
        lda     #$18
        sta     hBBAD0
        lda     #$01
        sta     hDMAP0
        sta     hMDMAEN
@return:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_85EF7A ]  $85EF7A

L_85EF7A:
        php
        phb
        phk
        plb
        longai
        lda     wBossFlag
        beq     @return
        jsr     L_85EFDF
        jsr     L_85F004
        jsr     L_85F075
        jsr     L_85F0F0
@return:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_85EF94 ]  $85EF94

L_85EF94:
        php
        phb
        phk
        plb
        longai
        lda     #$000a
        sta     $0aa6
        lda     #$0001
        sta     $0ab2
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_85EFA9 ]  $85EFA9

L_85EFA9:
        php
        phb
        phk
        plb
        longai
        lda     #$003c
        sta     $0aa4
        stz     $0aa6
        stz     $0ab2
        lda     #$0001
        sta     $0aa2
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_85EFC4 ]  $85EFC4

L_85EFC4:
        php
        phb
        phk
        plb
        longai
        lda     #$002a
        sta     $0aa4
        stz     $0aa6
        stz     $0ab2
        lda     #$0001
        sta     $0aa2
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_85EFDF ]  $85EFDF

L_85EFDF:
        lda     $0ab8
        beq     @return
        clc
        adc     #$0040
        sta     $0ab8
        clc
        adc     $0ab6
        cmp     #$e000
        bcc     @skipIfABelowxE000
        stz     wBallCount
        stz     wBallCount+2
        stz     $0ab8
        lda     #$e000
@skipIfABelowxE000:
        sta     $0ab6
@return:
        rts

; ------------------------------------------------------------------------------

; [ L_85F004 ]  $85F004

L_85F004:
        lda     $0aa2
        beq     @return
        dec     a
        sta     $0aa2
        bne     @return
@loop:
        ldy     $0aa4
@loop2:
        lda     .loword(D_85F3A8),y
        bpl     @ifTbl85F3A8Positive
        tay
        iny
        bne     @ifCountNonZero
        ldy     $0aa6
        stz     $0aa6
        bra     @loop2
@ifCountNonZero:
        iny
        bne     @ifCountNonZero2
        lda     #$ffff
        sta     $0ab2
        inc     $0aa4
        inc     $0aa4
        bra     @loop
@ifCountNonZero2:
        iny
        bne     @ifCountNonZero3
        lda     #$001a
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        lda     #$fdff
        sta     $0ab8
        inc     $0aa4
        inc     $0aa4
        bra     @loop
@ifCountNonZero3:
        lda     #$ffff
        sta     $0aba
        inc     $0aa4
        inc     $0aa4
        bra     @loop
@ifTbl85F3A8Positive:
        dec     a
        sta     $0aa8
        iny
        iny
        lda     .loword(D_85F3A8),y
        iny
        iny
        sta     $0aa2
        sty     $0aa4
@return:
        rts

; ------------------------------------------------------------------------------

; [ L_85F075 ]  $85F075

L_85F075:
        lda     wPlayer
        eor     #$0002
        xba
        clc
        adc     #$0a00
        sta     $b2
        lda     wBossHP
        bne     @skipIfBossHPNonZero
        lda     #$3000
        tsb     $b2
@skipIfBossHPNonZero:
        lda     $0ab6
        and     #$ff00
        ora     #$0060
        sta     $b0
        lda     $0aa8
        asl     a
        tay
        ldx     .loword(D_85F398),y
@loop:
        lda     a:$0000,x
        bmi     @return
        clc
        adc     $b0
        bcs     @skipIfACarrySet
        cmp     #$e000
        bcc     @skipIfABelowxE000
@skipIfACarrySet:
        lda     #$e000
@skipIfABelowxE000:
        ldy     wSprOffset
        sta     wOamBuf,y
        lda     a:$0002,x
        clc
        adc     $b2
        sta     wOamBuf+2,y
        lda     a:$0004,x
        phx
        jsl     SpriteSlotCustomFar
        pla
        clc
        adc     #$0006
        tax
        bra     @loop
@return:
        rts

; ------------------------------------------------------------------------------

; [ L_85F0D1 ]  $85F0D1

; returns the ObjPalBoss offset (last word of a block) for wBossHP
BossBubbleColorOfs:
L_85F0D1:
        lda     wBossHP
        ldx     #$019e
        cmp     #$0009
        bcs     @return
        ldx     #$01be
        cmp     #$0005
        bcs     @return
        ldx     #$01de
        cmp     #$0001
        bcs     @return
        ldx     #$01fe
@return:
        rts

; ------------------------------------------------------------------------------

; [ L_85F0F0 ]  $85F0F0

; $0ab4 negative: show the flash for that many frames, then the health colors
UpdateBossBubbleColors:
L_85F0F0:
        lda     $0ab4
        beq     @join2
        bpl     @ifVar0ab4Positive
        eor     #$ffff
        inc     a
        sta     $0ab4
        bmi     @return
        ldx     #$011e
        bra     @join
@ifVar0ab4Positive:
        dec     a
        sta     $0ab4
        bne     @join2
        jsr     L_85F0D1
@join:
        lda     #$0001
        sta     $03ba
        ldy     #$001e
@countLoop:
        lda     f:ObjPalBoss,x
        sta     wPalBuf+$80,y
        dex
        dex
        dey
        dey
        bpl     @countLoop
        jsr     L_85F13F
        rts
@join2:
        lda     $0a98
        beq     @ifVar0a98Zero
        lda     #$0001
        sta     $03ba
        jsl     L_8CFA53
        rts
@ifVar0a98Zero:
        stz     $03ba
        jsr     L_85F13F
@return:
        rts

; ------------------------------------------------------------------------------

; [ L_85F13F ]  $85F13F

L_85F13F:
        lda     $0aba
        beq     @return
        stz     $0aba
        lda     #$0001
        sta     $03ba
        lda     wPlayer
        eor     #$0002
        asl     a
        asl     a
        asl     a
        asl     a
        adc     #$001e
        tay
        ldx     #$001e
@countLoop:
        lda     f:D_82FE5C,x
        sta     wPalBuf+$1a0,y
        dey
        dey
        dex
        dex
        bne     @countLoop
@return:
        rts

; ------------------------------------------------------------------------------

; $85F16C-$85F439 (718 bytes)

D_85F16C:
        .incbin "assets/data/bank_85/85f16c.bin", $0000, $022c
D_85F398:
        .incbin "assets/data/bank_85/85f16c.bin", $022c, $0010
D_85F3A8:
        .incbin "assets/data/bank_85/85f16c.bin", $023c, $007a
D_85F422:
        .incbin "assets/data/bank_85/85f16c.bin", $02b6, $0002
D_85F424:
        .incbin "assets/data/bank_85/85f16c.bin", $02b8
