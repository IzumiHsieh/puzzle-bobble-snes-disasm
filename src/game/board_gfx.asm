; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: board_gfx.asm                                                        |
; |                                                                            |
; | description: board tilemap setup, shadow tile upload, cell redraw          |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; [ L_80840B ]  $80840B

L_80840B:
        php
        longai
        lda     wTwoBoards
        bne     @ifTwoBoardsNonZero
        jsr     L_808425
        bra     @return
@ifTwoBoardsNonZero:
        jsr     L_808446
@return:
        plp
        rtl

; ------------------------------------------------------------------------------

; $80841D-$808424 (8 bytes)

D_80841D:
        .incbin "assets/data/bank_80/80841d.bin"

; ------------------------------------------------------------------------------

; [ L_808425 ]  $808425

L_808425:
        php
        phb
        phk
        plb
        shorta
        lda     #$81
        sta     hVMAIN
        longai
        ldx     #$008a
        lda     wTwoBoards
        asl     a
        ora     wPlayer
        tay
        lda     .loword(D_80841D),y
        jsr     L_808465
        plb
        plp
        rts

; ------------------------------------------------------------------------------

; [ L_808446 ]  $808446

L_808446:
        php
        phb
        phk
        plb
        shorta
        lda     #$81
        sta     hVMAIN
        longai
        lda     #$0080
        ldx     #$0082
        jsr     L_808465
        ldx     #$0092
        jsr     L_808465
        plb
        plp
        rts

; ------------------------------------------------------------------------------

; [ L_808465 ]  $808465

L_808465:
        phx
        sta     $b0
        txa
        ora     #$5c00
        tax
        lda     $b0
        ldy     #$000c
@countLoop:
        stx     hVMADDL
        sta     hVMDATAL
        inc     a
        sta     hVMDATAL
        inc     a
        sta     hVMDATAL
        inc     a
        sta     hVMDATAL
        inc     a
        sta     hVMDATAL
        inc     a
        sta     hVMDATAL
        inc     a
        sta     hVMDATAL
        inc     a
        sta     hVMDATAL
        inc     a
        sta     hVMDATAL
        inc     a
        sta     hVMDATAL
        inc     a
        sta     hVMDATAL
        inc     a
        sta     hVMDATAL
        inc     a
        sta     hVMDATAL
        inc     a
        sta     hVMDATAL
        inc     a
        sta     hVMDATAL
        inc     a
        sta     hVMDATAL
        inc     a
        sta     hVMDATAL
        inc     a
        sta     hVMDATAL
        inc     a
        sta     hVMDATAL
        inc     a
        sta     hVMDATAL
        inc     a
        sta     hVMDATAL
        inc     a
        sta     hVMDATAL
        inc     a
        sta     hVMDATAL
        inc     a
        sta     hVMDATAL
        inc     a
        inx
        dey
        bne     @countLoop
        pla
        asl     a
        tax
        lda     $b0
        ldy     #$000c
@countLoop2:
        sta     $7fb000,x
        inc     a
        sta     $7fb040,x
        inc     a
        sta     $7fb080,x
        inc     a
        sta     $7fb0c0,x
        inc     a
        sta     $7fb100,x
        inc     a
        sta     $7fb140,x
        inc     a
        sta     $7fb180,x
        inc     a
        sta     $7fb1c0,x
        inc     a
        sta     $7fb200,x
        inc     a
        sta     $7fb240,x
        inc     a
        sta     $7fb280,x
        inc     a
        sta     $7fb2c0,x
        inc     a
        sta     $7fb300,x
        inc     a
        sta     $7fb340,x
        inc     a
        sta     $7fb380,x
        inc     a
        sta     $7fb3c0,x
        inc     a
        sta     $7fb400,x
        inc     a
        sta     $7fb440,x
        inc     a
        sta     $7fb480,x
        inc     a
        sta     $7fb4c0,x
        inc     a
        sta     $7fb500,x
        inc     a
        sta     $7fb540,x
        inc     a
        sta     $7fb580,x
        inc     a
        sta     $7fb5c0,x
        inc     a
        inx
        inx
        dey
        bne     @countLoop2
        rts

; ------------------------------------------------------------------------------

; [ L_80855F ]  $80855F

L_80855F:
        jsr     L_808563
        rtl

; ------------------------------------------------------------------------------

; [ L_808563 ]  $808563

L_808563:
        php
        longai
        stz     $08ca
        stz     $08cc
        stz     wShakeOffset
        stz     $08a8
        stz     wShakeCounter
        stz     $08ac
        lda     #$a0ff
        ldx     #$003e
@countLoop:
        sta     $7fd0c0,x
        sta     $7fd1c0,x
        dex
        dex
        bpl     @countLoop
        plp
        rts

; ------------------------------------------------------------------------------

; [ L_80858C ]  $80858C

L_80858C:
        jsr     L_808590
        rtl

; ------------------------------------------------------------------------------

; [ L_808590 ]  $808590

L_808590:
        php
        phb
        phk
        plb
        shorta
        lda     #$80
        sta     hVMAIN
        longai
        ldx     #$0000
        stx     hVMADDL
        ldx     #$0800
@countLoop:
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        stz     hVMDATAL
        dex
        bne     @countLoop
        lda     #$0000
        sta     $7f0000
        ldx     #$0000
        ldy     #$0002
        lda     #$a7fd
        mvn     #$7f,#$7f
        stz     $081a
        plb
        plp
        rts

; ------------------------------------------------------------------------------

; [ L_808622 ]  $808622

L_808622:
        php
        shorta
        longi
        lda     #$80
        sta     hVMAIN
        jmp     L_8086E6

; ------------------------------------------------------------------------------

; [ L_80862F ]  $80862F

L_80862F:
        php
        longai
        lda     wBgAnimStep
        sta     $7fd104
        sta     $7fd107
        sta     $7fd141
        sta     $7fd14a
        lda     #$b800
        sta     hA1TL0
        lda     #$5ee0
        sta     hVMADDL
        lda     #$0180
        sta     hDASL0
        shorta
        lda     #$7f
        sta     hA1B0
        lda     #$18
        sta     hBBAD0
        lda     #$01
        sta     hDMAP0
        sta     hMDMAEN
        longa
        lda     #$0160
        sta     hDASL0
        lda     $08c2
        sta     hA1TL0
        lda     #$6000
        sta     hVMADDL
        shorta
        lda     $08c6
        sta     hA1B0
        lda     #$18
        sta     hBBAD0
        lda     #$01
        sta     hDMAP0
        sta     hMDMAEN
        longa
        lda     #$0160
        sta     hDASL0
        lda     $08c4
        sta     hA1TL0
        lda     #$60b0
        sta     hVMADDL
        shorta
        lda     $08c8
        sta     hA1B0
        lda     #$18
        sta     hBBAD0
        lda     #$01
        sta     hDMAP0
        sta     hMDMAEN
        longa
        lda     #$0040
        sta     hDASL0
        lda     #$d1c0
        sta     hA1TL0
        lda     #$0020
        sta     hVMADDL
        shorta
        lda     #$7f
        sta     hA1B0
        lda     #$18
        sta     hBBAD0
        lda     #$01
        sta     hDMAP0
        sta     hMDMAEN

L_8086E6:
        lda     $081a
        bne     @ifVar081aNonZero
        plp
        rtl
@ifVar081aNonZero:
        lda     $081a
        and     #$01
        beq     @skipIfVar081aNoBits01
        ldx     #$0000
        jsr     L_80870C
@skipIfVar081aNoBits01:
        lda     $081a
        and     #$02
        beq     @skipIfVar081aNoBits02
        ldx     #$0012
        jsr     L_80870C
@skipIfVar081aNoBits02:
        stz     $081a
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_80870C ]  $80870C

L_80870C:
        ldy     #$8716
        phy
        phy
        phy
        phy
        phy
        phy
        phy
        phy
        longa
        lda     #$0040
        sta     hDASL0
        lda     $7fd080,x
        sta     hA1TL0
        lda     $7fd040,x
        sta     hVMADDL
        shorta
        lda     #$7f
        sta     hA1B0
        lda     #$18
        sta     hBBAD0
        lda     #$01
        sta     hDMAP0
        sta     hMDMAEN
        inx
        inx
        rts

; ------------------------------------------------------------------------------

; [ RedrawCell ]  $808744
; updates shadow tiles, sets dirty bits in $081A

RedrawCell:
        php
        longai
        lda     wTwoBoards
        eor     #$0002
        ora     wPlayer
        sta     $b6
        ldy     wPlayer
        lda     $b2
        sec
        sbc     $08ca,y
        sta     $b2
        ldy     #$0001
        lda     $b6
        beq     @skipIfTmpB6Zero
        lda     $b0
        clc
        adc     #$0060
        sta     $b0
        iny
@skipIfTmpB6Zero:
        tya
        tsb     $081a
        jsr     L_808779
        jsr     BlitBall
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_808779 ]  $808779

L_808779:
        ldx     $b6
        beq     @skipIfTmpB6Zero
        ldx     #$0012
@skipIfTmpB6Zero:
        lda     #$0000
        sta     $bc
        lda     $b0
        sta     $b8
        jsr     L_80879F
        lda     #$0008
        clc
        adc     $b8
        sta     $b8
        jsr     L_80879F
        lda     #$0008
        clc
        adc     $b8
        sta     $b8

; ------------------------------------------------------------------------------

; [ L_80879F ]  $80879F

L_80879F:
        lda     $b2
        sta     $ba
        jsr     L_8087B9
        lda     #$0008
        clc
        adc     $ba
        sta     $ba
        jsr     L_8087B9
        lda     #$0008
        clc
        adc     $ba
        sta     $ba

; ------------------------------------------------------------------------------

; [ L_8087B9 ]  $8087B9

L_8087B9:
        phx
        lda     $b8
        cmp     #$00c0
        bcc     @join
        sbc     #$0060
        cmp     #$00c0
        bcc     @join
        sbc     #$0060
@join:
        and     #$00f8
        lsr     a
        xba
        pha
        lsr     a
        adc     $01,s
        sta     $01,s
        lda     $ba
        bpl     @ifTmpBAPositive
        clc
        adc     #$00c0
        bra     @skipIfABelow192
@ifTmpBAPositive:
        cmp     #$00c0
        bcc     @skipIfABelow192
        sbc     #$00c0
@skipIfABelow192:
        and     #$00f8
        asl     a
        asl     a
        asl     a
        adc     $01,s
        sta     $01,s
        adc     #$0000
        sta     $c0
        pla
        lsr     a
        adc     #$1000
        sta     $c4
        lda     $b6
        beq     @skipIfTmpB6Zero
        lda     #$0240
@skipIfTmpB6Zero:
        clc
        adc     #$c800
        adc     $bc
        sta     $c8
        plx
        lda     $c0
        sta     $7fd000,x
        lda     $c4
        sta     $7fd040,x
        lda     $c8
        sta     $7fd080,x
        inx
        inx
        lda     $bc
        clc
        adc     #$0040
        sta     $bc
        rts

; ------------------------------------------------------------------------------

; [ BlitBall ]  $80882C

; Draws one bubble into the 256-color playfield buffer in bank $7f. Picks a
; sub-tile phase (0-3) from (b2 & 6) and dispatches to BallPhaseTbl; the phase
; shifts the mask ($c8) and source ($cc) pointers into the ball graphic
; (D_8383A2) by 0/-4/-8/-12 bytes. $b4 sign selects the graphic set, $b6 the
; tile-list offset ($7fd000,x). Each phase blits via its own unrolled loop
; (BallPhase0Blit..3Blit), writing AND-mask then OR-source into two buffers.
BlitBall:
        php
        phb
        shorta
        lda     #$7f
        pha
        plb
        longai
        lda     $b4
        bmi     @ifTmpB4Negative
        pha
        lda     #$0088
        sta     f:$000820
        lda     #$a8b9
        sta     f:$00081e
        pla
        bra     @join
@ifTmpB4Negative:
        pha
        lda     #$007e
        sta     f:$000820
        lda     #$8000
        sta     f:$00081e
        pla
@join:
        and     #$00ff
        xba
        asl     a
        pha
        asl     a
        adc     $01,s
        sta     $01,s
        lda     $b0
        and     #$0006
        lsr     a
        xba
        pha
        lsr     a
        adc     $01,s
        tay
        adc     $03,s
        adc     f:$00081e
        sta     $cc
        tya
        adc     #.loword(D_8383A2)
        sta     $c8
        pla
        pla
        lda     #^D_8383A2
        sta     $ca
        lda     f:$000820
        sta     $ce
        ldy     $b6
        beq     @skipIfTmpB6Zero
        ldy     #$0012
@skipIfTmpB6Zero:
        lda     $b2
        and     #$0006
        tax
        jsr     (.loword(BallPhaseTbl),x)
        plb
        plp
        rts
