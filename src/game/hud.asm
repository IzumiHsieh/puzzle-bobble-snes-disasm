; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: hud.asm                                                              |
; |                                                                            |
; | description: score and counter tilemaps                                    |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; [ L_80D29A ]  $80D29A

L_80D29A:
        php
        longai
        lda     #$0000
        ldx     #$003e
@d2a3:
        sta     $7fb800,x
        dex
        dex
        bpl     @d2a3
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_80D2AD ]  $80D2AD

L_80D2AD:
        php
        longai
        lda     wTwoBoards
        beq     @d2b8
        jmp     @d2fc
@d2b8:
        lda     $b2
        asl     a
        tax
        lda     $b0
        and     #$f000
        xba
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        clc
        adc     #$1ce6
        sta     $7fb800,x
        lda     $b0
        and     #$0f00
        xba
        clc
        adc     #$1ce6
        sta     $7fb802,x
        lda     $b0
        and     #$00f0
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        clc
        adc     #$1ce6
        sta     $7fb804,x
        lda     $b0
        and     #$000f
        clc
        adc     #$1ce6
        sta     $7fb806,x
        plp
        rtl
@d2fc:
        lda     $b2
        asl     a
        tax
        lda     $b0
        and     #$f000
        xba
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        clc
        adc     #$1cc0
        sta     $7fb800,x
        lda     $b0
        and     #$0f00
        xba
        clc
        adc     #$1cc0
        sta     $7fb802,x
        lda     $b0
        and     #$00f0
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        clc
        adc     #$1cc0
        sta     $7fb804,x
        lda     $b0
        and     #$000f
        clc
        adc     #$1cc0
        sta     $7fb806,x
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_80D340 ]  $80D340

L_80D340:
        php
        longai
        sta     $b0
        lda     wTwoBoards
        beq     @d34d
        jmp     @d379
@d34d:
        lda     $b0
        and     #$f000
        xba
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        jsr     L_80D3A5
        lda     $b0
        and     #$0f00
        xba
        jsr     L_80D3A5
        lda     $b0
        and     #$00f0
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        jsr     L_80D3A5
        lda     $b0
        and     #$000f
        jsr     L_80D3A5
        plp
        rtl
@d379:
        lda     $b0
        and     #$f000
        xba
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        jsr     L_80D3C5
        lda     $b0
        and     #$0f00
        xba
        jsr     L_80D3C5
        lda     $b0
        and     #$00f0
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        jsr     L_80D3C5
        lda     $b0
        and     #$000f
        jsr     L_80D3C5
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_80D3A5 ]  $80D3A5

L_80D3A5:
        phy
        bne     @d3b3
        ldy     $b4
        bne     @d3b3
        ldy     $b6
        cpy     #$0006
        bcc     @d3bb
@d3b3:
        inc     $b4
        clc
        adc     #$00e6
        adc     $b2
@d3bb:
        sta     $7fb800,x
        inx
        inx
        inc     $b6
        ply
        rts

; ------------------------------------------------------------------------------

; [ L_80D3C5 ]  $80D3C5

L_80D3C5:
        phy
        bne     @d3d3
        ldy     $b4
        bne     @d3d3
        ldy     $b6
        cpy     #$0006
        bcc     @d3db
@d3d3:
        inc     $b4
        clc
        adc     #$00c0
        adc     $b2
@d3db:
        sta     $7fb800,x
        inx
        inx
        inc     $b6
        ply
        rts

; ------------------------------------------------------------------------------

; [ L_80D3E5 ]  $80D3E5

L_80D3E5:
        php
        phb
        phk
        plb
        longai
        lda     wTwoBoards
        beq     @d402
        lda     $08f0
        ldx     #$04de
        jsr     L_80D405
        lda     $08ee
        ldx     #$04e0
        jsr     L_80D405
@d402:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_80D405 ]  $80D405

L_80D405:
        sta     $b0
        ldy     #$0008
        lda     #$8072
        sta     $7fb000,x
@d411:
        txa
        sec
        sbc     #$0040
        tax
        dey
        bmi     @d442
        lda     $b0
        cmp     #$000e
        bcs     @d434
        cmp     #$0002
        bcs     @d42b
        lda     #$0073
        bra     @d43c
@d42b:
        dec     a
        dec     a
        sta     $b0
        lda     #$0074
        bra     @d43c
@d434:
        sbc     #$000e
        sta     $b0
        lda     #$0075
@d43c:
        sta     $7fb000,x
        bra     @d411
@d442:
        lda     #$0072
        sta     $7fb000,x
        rts
