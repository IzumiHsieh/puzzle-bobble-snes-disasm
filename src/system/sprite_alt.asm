; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: sprite_alt.asm                                                       |
; |                                                                            |
; | description: sprite routines used when $0A02 is set                        |
; +----------------------------------------------------------------------------+

.segment "system_code"

; ------------------------------------------------------------------------------

; [ L_85DF95 ]  $85DF95

L_85DF95:
        php
        phb
        phk
        plb
        longai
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
@dfdb:
        dex
        bmi     @dfe3
        sec
        sbc     $b4
        bra     @dfdb
@dfe3:
        sta     $bc
        lda     $b2
        lsr     a
        lsr     a
        and     #$0007
        tax
        lda     #$b400
@dff0:
        dex
        bmi     @dff8
        sec
        sbc     $b6
        bra     @dff0
@dff8:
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
        lda     $b2
        and     #$0001
        asl     a
        asl     a
        asl     a
        asl     a
        sta     $b2
        stz     $b6
@e017:
        lda     $b6
        inc     a
        and     #$001f
        sta     $b6
        and     #$0010
        cmp     $b2
        bne     @e048
        lda     $bc
        and     #$ff00
        xba
        sta     $b4
        lda     $be
        and     #$ff00
        ora     $b4
        sec
        sbc     #$0101
        ldy     wSprOffset
        sta     wOamBuf,y
        lda     #$3624
        sta     wOamBuf+2,y
        jsr     SpriteSlotSmall
@e048:
        sec
        lda     $bc
        sbc     $b8
        cmp     #$5500
        bcs     @e066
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
@e066:
        cmp     #$a900
        bcc     @e07f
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
@e07f:
        sta     $bc
        sec
        lda     $be
        sbc     $ba
        sta     $be
        cmp     #$2500
        bcc     @e09a
        lda     $c0
        sec
        sbc     #$0008
        sta     $c0
        bmi     @e09a
        jmp     @e017
@e09a:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_85E09D ]  $85E09D

L_85E09D:
        php
        phb
        phk
        plb
        longai
        ldx     $099a
@e0a6:
        lda     $7ff100,x
        beq     @e0c7
        ldy     wSprOffset
        lda     $7ff200,x
        sta     wOamBuf+2,y
        lda     $7fd700,x
        and     #$ff00
        ora     $7fd600,x
        sta     wOamBuf,y
        jsr     SpriteSlotLarge
@e0c7:
        dex
        dex
        bpl     @e0a6
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_85E0CE ]  $85E0CE

L_85E0CE:
        php
        phb
        phk
        plb
        longai
        ldx     $09a0
@e0d7:
        phx
        lda     $7fd800,x
        bne     @e0e1
        jmp     @e218
@e0e1:
        dec     a
        dec     a
        lsr     a
        and     #$0006
        sta     $b4
        asl     a
        asl     a
        sta     $b6
        lda     $7fdb00,x
        and     #$ff00
        ora     $7fda00,x
        sta     $b0
        lda     $7fd900,x
        and     #$fffe
        sta     $b2
        lda     $7fd900,x
        and     #$0001
        xba
        lsr     a
        lsr     a
        lsr     a
        ora     $b6
        tax
        lda     $b4
        lsr     a
        bne     @e119
        jmp     @e128
@e119:
        dec     a
        bne     @e11f
        jmp     @e145
@e11f:
        dec     a
        bne     @e125
        jmp     @e145
@e125:
        jmp     @e1b0
@e128:
        ldy     wSprOffset
        clc
        lda     f:D_80DFD8,x
        adc     $b0
        sta     wOamBuf,y
        clc
        lda     f:D_80E018,x
        adc     $b2
        sta     wOamBuf+2,y
        jsr     SpriteSlotLarge
        jmp     @e218
@e145:
        ldy     wSprOffset
        clc
        lda     f:D_80DFD8,x
        adc     $b0
        sta     wOamBuf,y
        clc
        lda     f:D_80E018,x
        adc     $b2
        sta     wOamBuf+2,y
        jsr     SpriteSlotLarge
        ldy     wSprOffset
        clc
        lda     f:D_80DFDA,x
        adc     $b0
        sta     wOamBuf,y
        clc
        lda     f:D_80E01A,x
        adc     $b2
        sta     wOamBuf+2,y
        jsr     SpriteSlotLarge
        ldy     wSprOffset
        clc
        lda     f:D_80DFDC,x
        adc     $b0
        sta     wOamBuf,y
        clc
        lda     f:D_80E01C,x
        adc     $b2
        sta     wOamBuf+2,y
        jsr     SpriteSlotLarge
        ldy     wSprOffset
        clc
        lda     f:D_80DFDE,x
        adc     $b0
        sta     wOamBuf,y
        clc
        lda     f:D_80E01E,x
        adc     $b2
        sta     wOamBuf+2,y
        jsr     SpriteSlotLarge
        jmp     @e218
@e1b0:
        ldy     wSprOffset
        clc
        lda     f:D_80DFD8,x
        adc     $b0
        sta     wOamBuf,y
        clc
        lda     f:D_80E018,x
        adc     $b2
        sta     wOamBuf+2,y
        jsr     SpriteSlotLarge
        ldy     wSprOffset
        clc
        lda     f:D_80DFDA,x
        adc     $b0
        sta     wOamBuf,y
        clc
        lda     f:D_80E01A,x
        adc     $b2
        sta     wOamBuf+2,y
        jsr     SpriteSlotSmall
        ldy     wSprOffset
        clc
        lda     f:D_80DFDC,x
        adc     $b0
        sta     wOamBuf,y
        clc
        lda     f:D_80E01C,x
        adc     $b2
        sta     wOamBuf+2,y
        jsr     SpriteSlotSmall
        ldy     wSprOffset
        clc
        lda     f:D_80DFDE,x
        adc     $b0
        sta     wOamBuf,y
        clc
        lda     f:D_80E01E,x
        adc     $b2
        sta     wOamBuf+2,y
        jsr     SpriteSlotLarge
@e218:
        plx
        dex
        dex
        bmi     @e220
        jmp     @e0d7
@e220:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_85E223 ]  $85E223

L_85E223:
        php
        phb
        phk
        plb
        longai
        lda     wTwoBoards
        beq     @e23a
        stz     wPlayer
        jsr     L_85E240
        lda     #$0002
        sta     wPlayer
@e23a:
        jsr     L_85E240
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_85E240 ]  $85E240

L_85E240:
        lda     wTwoBoards
        asl     a
        ora     wPlayer
        tay
        lda     .loword(D_85E2EF),y
        sta     $b0
        ldy     wPlayer
        lda     $08a6,y
        eor     #$00ff
        inc     a
        and     #$00ff
        xba
        clc
        adc     $b0
        sta     $b0
        tya
        lsr     a
        xba
        ora     #$00b0
        sta     $c4
        lda     $b0
        pha
        pha
        pha
        lda     wRowParity,y
        bne     @e289
        lda     #$0006
        adc     $01,s
        sta     $01,s
        lda     #$0c00
        adc     $03,s
        sta     $03,s
        lda     #$1806
        adc     $05,s
        sta     $05,s
        bra     @e297
@e289:
        lda     #$0c06
        adc     $03,s
        sta     $03,s
        lda     #$1800
        adc     $05,s
        sta     $05,s
@e297:
        pla
        sta     $b0
        jsr     L_85E2A6
        pla
        sta     $b0
        jsr     L_85E2A6
        pla
        sta     $b0

; ------------------------------------------------------------------------------

; [ L_85E2A6 ]  $85E2A6

L_85E2A6:
        lda     #$0008
        sta     $b2
@e2ab:
        ldx     $c4
        lda     f:wBoard,x
        beq     @e2dc
        bmi     @e2c1
        dec     a
        asl     a
        tax
        lda     f:D_809E82,x
        ora     #$3000
        bra     @e2ce
@e2c1:
        and     #$00ff
        dec     a
        asl     a
        tax
        lda     f:D_809E82,x
        ora     #$3e00
@e2ce:
        ldy     wSprOffset
        sta     wOamBuf+2,y
        lda     $b0
        sta     wOamBuf,y
        jsr     SpriteSlotLarge
@e2dc:
        lda     $c4
        inc     a
        inc     a
        sta     $c4
        lda     $b0
        clc
        adc     #$000c
        sta     $b0
        dec     $b2
        bne     @e2ab
        rts
