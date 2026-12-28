; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: round_gfx.asm                                                        |
; |                                                                            |
; | description: loads round palettes and graphics                             |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; [ L_80C0A3 ]  $80C0A3

L_80C0A3:
        php
        phb
        shorta
        lda     #$80
        sta     hVMAIN
        lda     #$82
        pha
        plb
        longai
        stz     wBossFlag
        ldy     wTwoBoards
        bne     @join
        ldy     wPlayer
        lda     wRound,y
        cmp     #$0064
        bne     @join
        lda     #$ffff
        sta     wBossFlag
@join:
        ldx     #$001e
@countLoop:
        lda     f:BgPal7Round,x
        sta     wPalBuf+$e0,x
        lda     f:ObjPal0,x
        sta     wPalBuf+$80,x
        sta     wPalBuf+$100,x
        lda     f:ObjPal1,x
        sta     wPalBuf+$a0,x
        sta     wPalBuf+$120,x
        lda     f:ObjPal2,x
        sta     wPalBuf+$c0,x
        sta     wPalBuf+$140,x
        lda     f:ObjPal3,x
        sta     wPalBuf+$160,x
        lda     wBossFlag
        beq     @ifBossFlagZero
        lda     f:ObjPalBoss,x
        sta     wPalBuf+$80,x
        bra     @join2
@ifBossFlagZero:
        lda     .loword(ObjPal7),x
        sta     wPalBuf+$1e0,x
@join2:
        lda     .loword(ObjPal4),x
        sta     wPalBuf+$180,x
        lda     .loword(ObjPalBub),x
        sta     wPalBuf+$1a0,x
        lda     f:ObjPalBob,x
        sta     wPalBuf+$1c0,x
        dex
        dex
        bpl     @countLoop
        lda     #$6000
        ldy     #$2000
        ldx     #$a634
        jsr     L_80C138
        jsl     LoadOppArt
        plb
        plp
        rts

; ------------------------------------------------------------------------------

; [ L_80C138 ]  $80C138

L_80C138:
        sta     hVMADDL
        phy
        shorta
        phb
        pla
        sta     $c2
        lda     #$7e
        sta     $c6
        longa
        stx     $c0
        lda     #$8000
        sta     $c4
        jsl     DecompressGfx
        longai
        pla
        asl     a
        sta     hDASL0
        lda     #$8000
        sta     hA1TL0
        shorta
        lda     #$7e
        sta     hA1B0
        lda     #$18
        sta     hBBAD0
        lda     #$01
        sta     hDMAP0
        sta     hMDMAEN
        longa
        rts
