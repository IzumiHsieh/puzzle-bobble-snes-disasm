; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: hud.asm                                                              |
; |                                                                            |
; | description: score and counter tilemaps                                    |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; [ ClearHudRow ]  $80D29A
; clears the top row of the screen

ClearHudRow:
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

; [ DrawHudNumber ]  $80D2AD
; 4 digits of $b0 in column $b2 of the top row

DrawHudNumber:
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

; [ DrawHudDigits ]  $80D340
; 4 digits of A at offset X, without leading zeros: $b4 is not 0 after the first digit drawn.
; $b6 counts the digits. a score takes two calls, and its last 2 of 8 digits are always drawn.
; adds $b2 to the tiles, which also gives letters

DrawHudDigits:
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
        jsr     DrawHudDigit1
        lda     $b0
        and     #$0f00
        xba
        jsr     DrawHudDigit1
        lda     $b0
        and     #$00f0
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        jsr     DrawHudDigit1
        lda     $b0
        and     #$000f
        jsr     DrawHudDigit1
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
        jsr     DrawHudDigit2
        lda     $b0
        and     #$0f00
        xba
        jsr     DrawHudDigit2
        lda     $b0
        and     #$00f0
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        jsr     DrawHudDigit2
        lda     $b0
        and     #$000f
        jsr     DrawHudDigit2
        plp
        rtl

; ------------------------------------------------------------------------------

; [ DrawHudDigit1 ]  $80D3A5
; one digit, with the font for one board

DrawHudDigit1:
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

; [ DrawHudDigit2 ]  $80D3C5
; and for two boards

DrawHudDigit2:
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

; [ DrawAttackGauges ]  $80D3E5
; draws the balls on their way to each player, between the boards

DrawAttackGauges:
        php
        phb
        phk
        plb
        longai
        lda     wTwoBoards
        beq     @return
        lda     wAttackPending+2
        ldx     #$04de
        jsr     DrawAttackGauge
        lda     wAttackPending
        ldx     #$04e0
        jsr     DrawAttackGauge
@return:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ DrawAttackGauge ]  $80D405
; a column of 8 symbols, one kind for 7 balls and one for 1. A counts half balls

DrawAttackGauge:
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
