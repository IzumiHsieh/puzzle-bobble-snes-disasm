; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: result_gfx.asm                                                       |
; |                                                                            |
; | description: win / lose graphics and palettes                              |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; [ L_80F911 ]  $80F911

L_80F911:
        php
        phb
        phk
        plb
        longai
        lda     wRoundResult
        cmp     #$0003
        beq     @ifRoundResultIs3
        ldx     #$001e
@countLoop:
        lda     f:D_82A19F,x
        sta     wPalBuf+$160,x
        dex
        dex
        bpl     @countLoop
        lda     #$0082
        sta     $c2
        lda     #.loword(Gfx_829B6B)
        sta     $c0
        bra     @join
@ifRoundResultIs3:
        ldx     #$001e
@countLoop2:
        lda     f:D_82A614,x
        sta     wPalBuf+$160,x
        dex
        dex
        bpl     @countLoop2
        lda     #$0082
        sta     $c2
        lda     #.loword(Gfx_82A1BF)
        sta     $c0
@join:
        lda     #$007e
        sta     $c6
        lda     #$8000
        sta     $c4
        jsl     DecompressGfx
        longai
        lda     #$0a00
        sta     wVramDmaSize
        lda     #$6a00
        sta     wVramDmaDest
        lda     #$007e
        sta     wVramDmaSrc+2
        lda     #$8000
        sta     wVramDmaSrc
        lda     #$0001
        sta     wVramDmaDMAP
        lda     #$0080
        sta     wVramDmaVMAIN
        lda     #$2118
        sta     wVramDmaBBAD
        lda     #$0001
        sta     wVramDma
        plb
        plp
        rts

; ------------------------------------------------------------------------------

; [ L_80F994 ]  $80F994

L_80F994:
        jsr     L_80F998
        rtl

; ------------------------------------------------------------------------------

; [ L_80F998 ]  $80F998

L_80F998:
        php
        phb
        phk
        plb
        longai
        ldy     wTwoBoards
        bne     @ifTwoBoardsNonZero
        ldy     wPlayer
        jsr     L_80FA06
        bra     @join
@ifTwoBoardsNonZero:
        ldy     #$0000
        jsr     L_80FA06
        ldy     #$0002
        jsr     L_80FA06
        bra     @join
@join:
        lda     #$0084
        sta     $c2
        lda     #.loword(OppArt00)
        sta     $c0
        lda     #$007e
        sta     $c6
        lda     #$8000
        sta     $c4
        jsl     DecompressGfx
        longai
        lda     #$0800
        sta     wVramDmaSize
        lda     #$6500
        sta     wVramDmaDest
        lda     #$007e
        sta     wVramDmaSrc+2
        lda     #$8000
        sta     wVramDmaSrc
        lda     #$0001
        sta     wVramDmaDMAP
        lda     #$0080
        sta     wVramDmaVMAIN
        lda     #$2118
        sta     wVramDmaBBAD
        lda     #$0001
        sta     wVramDma
        plb
        plp
        rts

; ------------------------------------------------------------------------------

; [ L_80FA06 ]  $80FA06

L_80FA06:
        tya
        lsr     a
        inc     a
        and     wRoundResult
        beq     @skipIfCountNoMaskRoundResult
        lda     #$0001
@skipIfCountNoMaskRoundResult:
        jsl     StartResultAnim
        rts

; ------------------------------------------------------------------------------

; [ L_80FA16 ]  $80FA16

L_80FA16:
        php
        phb
        shorta
        lda     #$83
        pha
        plb
        longai
        ldx     #$0000
        lda     #$000d
@loop:
        pha
        ldy     #$0000
        lda     #$0018
@loop2:
        pha
        phx
        lda     f:D_88A8B9,x
        sta     $7e8000,x
        lda     f:D_88A8C9,x
        sta     $7e8010,x
        lda     .loword(BallMask),y
        eor     #$ffff
        sta     $7e8020,x
        sta     $7e8030,x
        inx
        inx
        iny
        iny
        lda     f:D_88A8B9,x
        sta     $7e8000,x
        lda     f:D_88A8C9,x
        sta     $7e8010,x
        lda     .loword(BallMask),y
        eor     #$ffff
        sta     $7e8020,x
        sta     $7e8030,x
        inx
        inx
        iny
        iny
        lda     f:D_88A8B9,x
        sta     $7e8000,x
        lda     f:D_88A8C9,x
        sta     $7e8010,x
        lda     .loword(BallMask),y
        eor     #$ffff
        sta     $7e8020,x
        sta     $7e8030,x
        inx
        inx
        iny
        iny
        lda     f:D_88A8B9,x
        sta     $7e8000,x
        lda     f:D_88A8C9,x
        sta     $7e8010,x
        lda     .loword(BallMask),y
        eor     #$ffff
        sta     $7e8020,x
        sta     $7e8030,x
        inx
        inx
        iny
        iny
        lda     f:D_88A8B9,x
        sta     $7e8000,x
        lda     f:D_88A8C9,x
        sta     $7e8010,x
        lda     .loword(BallMask),y
        eor     #$ffff
        sta     $7e8020,x
        sta     $7e8030,x
        inx
        inx
        iny
        iny
        lda     f:D_88A8B9,x
        sta     $7e8000,x
        lda     f:D_88A8C9,x
        sta     $7e8010,x
        lda     .loword(BallMask),y
        eor     #$ffff
        sta     $7e8020,x
        sta     $7e8030,x
        inx
        inx
        iny
        iny
        lda     f:D_88A8B9,x
        sta     $7e8000,x
        lda     f:D_88A8C9,x
        sta     $7e8010,x
        lda     .loword(BallMask),y
        eor     #$ffff
        sta     $7e8020,x
        sta     $7e8030,x
        inx
        inx
        iny
        iny
        lda     f:D_88A8B9,x
        sta     $7e8000,x
        lda     f:D_88A8C9,x
        sta     $7e8010,x
        lda     .loword(BallMask),y
        eor     #$ffff
        sta     $7e8020,x
        sta     $7e8030,x
        inx
        inx
        iny
        iny
        pla
        clc
        adc     #$0040
        tax
        tya
        clc
        adc     #$0030
        tay
        pla
        dec     a
        beq     @ifCountZero
        jmp     @loop2
@ifCountZero:
        pla
        dec     a
        beq     @return
        jmp     @loop
@return:
        plb
        plp
        rts

; ------------------------------------------------------------------------------

; [ L_80FB5C ]  $80FB5C

L_80FB5C:
        lda     wRoundResult
        beq     @join
        eor     #$0003
        beq     @join
        and     #$0002
        tay
        sed
        lda     wWins,y
        cmp     #$0004
        bcs     @skipIfWinsAtLeast4
        adc     #$0001
        sta     wWins,y
@skipIfWinsAtLeast4:
        lda     wTotalWins,y
        cmp     #$0099
        bcs     @skipIfTotalWinsAtLeast153
        adc     #$0001
        sta     wTotalWins,y
@skipIfTotalWinsAtLeast153:
        cld
        jsl     L_85F4CC
        jsl     L_85F5BD
        ldx     #$0001
        jsr     L_80F521
        rts
@join:
        lda     wTotalDraws
        cmp     #$0063
        bcs     @return
        inc     a
        sta     wTotalDraws
@return:
        rts
