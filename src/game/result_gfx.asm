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
        beq     @f939
        ldx     #$001e
@f922:
        lda     f:D_82A19F,x
        sta     wPalBuf+$160,x
        dex
        dex
        bpl     @f922
        lda     #$0082
        sta     $c2
        lda     #.loword(Gfx_829B6B)
        sta     $c0
        bra     @f951
@f939:
        ldx     #$001e
@f93c:
        lda     f:D_82A614,x
        sta     wPalBuf+$160,x
        dex
        dex
        bpl     @f93c
        lda     #$0082
        sta     $c2
        lda     #.loword(Gfx_82A1BF)
        sta     $c0
@f951:
        lda     #$007e
        sta     $c6
        lda     #$8000
        sta     $c4
        jsl     DecompressGfx
        longai
        lda     #$0a00
        sta     $0376
        lda     #$6a00
        sta     $037e
        lda     #$007e
        sta     $0382
        lda     #$8000
        sta     $0380
        lda     #$0001
        sta     $0378
        lda     #$0080
        sta     $037a
        lda     #$2118
        sta     $037c
        lda     #$0001
        sta     $0374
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
        bne     @f9ab
        ldy     wPlayer
        jsr     L_80FA06
        bra     @f9b9
@f9ab:
        ldy     #$0000
        jsr     L_80FA06
        ldy     #$0002
        jsr     L_80FA06
        bra     @f9b9
@f9b9:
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
        sta     $0376
        lda     #$6500
        sta     $037e
        lda     #$007e
        sta     $0382
        lda     #$8000
        sta     $0380
        lda     #$0001
        sta     $0378
        lda     #$0080
        sta     $037a
        lda     #$2118
        sta     $037c
        lda     #$0001
        sta     $0374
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
        beq     @fa11
        lda     #$0001
@fa11:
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
@fa26:
        pha
        ldy     #$0000
        lda     #$0018
@fa2d:
        pha
        phx
        lda     f:D_88A8B9,x
        sta     $7e8000,x
        lda     f:D_88A8C9,x
        sta     $7e8010,x
        lda     .loword(D_8383A2),y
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
        lda     .loword(D_8383A2),y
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
        lda     .loword(D_8383A2),y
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
        lda     .loword(D_8383A2),y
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
        lda     .loword(D_8383A2),y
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
        lda     .loword(D_8383A2),y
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
        lda     .loword(D_8383A2),y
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
        lda     .loword(D_8383A2),y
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
        beq     @fb52
        jmp     @fa2d
@fb52:
        pla
        dec     a
        beq     @fb59
        jmp     @fa26
@fb59:
        plb
        plp
        rts

; ------------------------------------------------------------------------------

; [ L_80FB5C ]  $80FB5C

L_80FB5C:
        lda     wRoundResult
        beq     @fb97
        eor     #$0003
        beq     @fb97
        and     #$0002
        tay
        sed
        lda     $095c,y
        cmp     #$0004
        bcs     @fb79
        adc     #$0001
        sta     $095c,y
@fb79:
        lda     $0960,y
        cmp     #$0099
        bcs     @fb87
        adc     #$0001
        sta     $0960,y
@fb87:
        cld
        jsl     L_85F4CC
        jsl     L_85F5BD
        ldx     #$0001
        jsr     L_80F521
        rts
@fb97:
        lda     $096c
        cmp     #$0063
        bcs     @fba3
        inc     a
        sta     $096c
@fba3:
        rts
