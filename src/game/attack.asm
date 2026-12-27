; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: attack.asm                                                           |
; |                                                                            |
; | description: balls dropped from below, 2P attack queue                     |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; $80A8B4-$80A8BB (8 bytes)

D_80A8B4:
        .incbin "assets/data/bank_80/80a8b4.bin"

; ------------------------------------------------------------------------------

; [ DropBallFromBelow ]  $80A8BC
; one ball in a random zigzag lane (2P attack / boss)

DropBallFromBelow:
        phy
        phx
        php
        phb
        phk
        plb
        longai
        ldy     wPlayer
        lda     $0896,y
        beq     @a8d7
        phx
        tyx
        inc     wBallCount,x
        plx
        lda     wBallsToDrop,y
        bra     @a909
@a8d7:
        lda     wRngSeed
        lsr     a
        lsr     a
        and     #$0007
        beq     @a8e2
        dec     a
@a8e2:
        phx
        tax
@a8e4:
        lda     .loword(D_80A8B4),x
        and     $089a,y
        beq     @a8f7
        inx
        cpx     #$0007
        bcc     @a8e4
        ldx     #$0000
        bra     @a8e4
@a8f7:
        lda     .loword(D_80A8B4),x
        and     #$00ff
        ora     $089a,y
        sta     $089a,y
        txa
        tyx
        inc     wBallCount,x
        plx
@a909:
        jsl     ScriptedOverride
        asl     a
        sta     $b0
        tya
        lsr     a
        xba
        ora     $b0
        sta     $b0
        lda     wRowParity,y
        bne     @a921
        ldy     #$0022
        bra     @a924
@a921:
        ldy     #$0046
@a924:
        lda     #$0012
        sta     $b2
@a929:
        lda     .loword(D_80A981),y
        clc
        adc     $b0
        tax
        lda     f:wBoard,x
        bne     @a93e
        stx     $b4
        dey
        dey
        dec     $b2
        bne     @a929
@a93e:
        lda     $b2
        cmp     #$0012
        beq     @a97c
        ldy     wPlayer
@a948:
        jsl     RngNext
        and     #$0007
        inc     a
        ldx     wBossFlag
        beq     @a95a
        cmp     #$0001
        beq     @a948
@a95a:
        jsl     ScriptedOverride
        ldx     $b4
        sta     f:wBoard,x              ; write dropped ball: A=color, X=cell
        pha
        jsr     L_80A85A
        pla
        sta     $b4
        jsl     L_80DD7D
        lda     $b6
        bne     @a979
        jsl     RedrawCell
        bra     @a97c
@a979:
        jsr     L_80A9EA
@a97c:
        plb
        plp
        plx
        ply
        rts

; ------------------------------------------------------------------------------

; $80A981-$80A9C8 (72 bytes)

D_80A981:
        .incbin "assets/data/bank_80/80a981.bin"

; ------------------------------------------------------------------------------

; [ L_80A9C9 ]  $80A9C9

L_80A9C9:
        php
        longai
        ldx     #$0012
        lda     #$0000
        iny
        dey
        bne     @a9e0
@a9d6:
        sta     $7ff000,x
        dex
        dex
        bpl     @a9d6
        plp
        rts
@a9e0:
        sta     $7ff020,x
        dex
        dex
        bpl     @a9e0
        plp
        rts

; ------------------------------------------------------------------------------

; [ L_80A9EA ]  $80A9EA

L_80A9EA:
        php
        longai
        ldx     #$0012
        iny
        dey
        bne     @aa18
@a9f4:
        lda     $7ff000,x
        beq     @a9fe
        dex
        dex
        bne     @a9f4
@a9fe:
        lda     $b6
        sta     $7ff000,x
        lda     $b4
        sta     $7ff040,x
        lda     $b2
        sta     $7ff0c0,x
        lda     $b0
        sta     $7ff080,x
        plp
        rts
@aa18:
        lda     $7ff020,x
        beq     @aa22
        dex
        dex
        bne     @aa18
@aa22:
        lda     $b6
        sta     $7ff020,x
        lda     $b4
        sta     $7ff060,x
        lda     $b2
        sta     $7ff0e0,x
        lda     $b0
        sta     $7ff0a0,x
        plp
        rts

; ------------------------------------------------------------------------------

; [ L_80AA3C ]  $80AA3C

L_80AA3C:
        php
        longai
        stz     $b8
        stz     $ba
        ldx     #$0012
        iny
        dey
        bne     @aa95
@aa4a:
        lda     $7ff000,x
        beq     @aa8f
        pha
        ora     $b8
        sta     $b8
        pla
        bmi     @aa5b
        dec     a
        bne     @aa8b
@aa5b:
        lda     $ba
        bne     @aa8b
        dec     a
        sta     $ba
        lda     $7ff040,x
        sta     $b4
        lda     $7ff0c0,x
        sta     $b2
        lda     $7ff080,x
        sta     $b0
        lda     $b8
        pha
        lda     $ba
        pha
        phy
        phx
        jsl     RedrawCell
        plx
        ply
        pla
        sta     $ba
        pla
        sta     $b8
        lda     #$0000
@aa8b:
        sta     $7ff000,x
@aa8f:
        dex
        dex
        bpl     @aa4a
        plp
        rts
@aa95:
        lda     $7ff020,x
        beq     @aada
        pha
        ora     $b8
        sta     $b8
        pla
        bmi     @aaa6
        dec     a
        bne     @aad6
@aaa6:
        lda     $ba
        bne     @aad6
        dec     a
        sta     $ba
        lda     $7ff060,x
        sta     $b4
        lda     $7ff0e0,x
        sta     $b2
        lda     $7ff0a0,x
        sta     $b0
        lda     $b8
        pha
        lda     $ba
        pha
        phy
        phx
        jsl     RedrawCell
        plx
        ply
        pla
        sta     $ba
        pla
        sta     $b8
        lda     #$0000
@aad6:
        sta     $7ff020,x
@aada:
        dex
        dex
        bpl     @aa95
        plp
        rts
