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
@countLoop:
        sta     $7fb800,x
        dex
        dex
        bpl     @countLoop
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_80D2AD ]  $80D2AD

L_80D2AD:
        php
        longai
        lda     wTwoBoards
        beq     @ifTwoBoardsZero
        jmp     @ifTwoBoardsNonZero
@ifTwoBoardsZero:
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
@ifTwoBoardsNonZero:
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
        beq     @ifTwoBoardsZero
        jmp     @ifTwoBoardsNonZero
@ifTwoBoardsZero:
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
@ifTwoBoardsNonZero:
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
        bne     @join
        ldy     $b4
        bne     @join
        ldy     $b6
        cpy     #$0006
        bcc     @skipIfYBelow6
@join:
        inc     $b4
        clc
        adc     #$00e6
        adc     $b2
@skipIfYBelow6:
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
        bne     @join
        ldy     $b4
        bne     @join
        ldy     $b6
        cpy     #$0006
        bcc     @skipIfYBelow6
@join:
        inc     $b4
        clc
        adc     #$00c0
        adc     $b2
@skipIfYBelow6:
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
        beq     @return
        lda     wAttackPending+2
        ldx     #$04de
        jsr     L_80D405
        lda     wAttackPending
        ldx     #$04e0
        jsr     L_80D405
@return:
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
@loop:
        txa
        sec
        sbc     #$0040
        tax
        dey
        bmi     @ifCountNegative
        lda     $b0
        cmp     #$000e
        bcs     @ifTmpB0AtLeast14
        cmp     #$0002
        bcs     @ifAAtLeast2
        lda     #$0073
        bra     @join
@ifAAtLeast2:
        dec     a
        dec     a
        sta     $b0
        lda     #$0074
        bra     @join
@ifTmpB0AtLeast14:
        sbc     #$000e
        sta     $b0
        lda     #$0075
@join:
        sta     $7fb000,x
        bra     @loop
@ifCountNegative:
        lda     #$0072
        sta     $7fb000,x
        rts
