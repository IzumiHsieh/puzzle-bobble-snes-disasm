; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: boss_clear.asm                                                       |
; |                                                                            |
; | description: boss defeat: board clear and palette fade                     |
; +----------------------------------------------------------------------------+

.segment "demo_code"

; ------------------------------------------------------------------------------

; [ L_8CF98A ]  $8CF98A

L_8CF98A:
        php
        phb
        phk
        plb
        longai
        lda     $0aa0
        beq     @f99f
        dec     a
        beq     @f99a
        bra     @f9a2
@f99a:
        jsr     L_8CFA0D
        bra     @f9a2
@f99f:
        jsr     L_8CF9A5
@f9a2:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_8CF9A5 ]  $8CF9A5

L_8CF9A5:
        lda     $0a9a
        bpl     @f9b9
        inc     $0aa0
        lda     #$00de
        sta     $0a9a
        jsl     FindFloating
        bra     @f9ea
@f9b9:
        asl     a
        tax
        lda     wPlayer
        tay
        lsr     a
        xba
        ora     .loword(D_8CF9EB),x
        bmi     @f9e7
        tax
        lda     #$0000
        sta     f:wBoard,x
        stx     $b4
        jsl     L_80A856
        lda     #$0001
        sta     $b4
        jsl     L_80E099
        stz     $b4
        jsl     RedrawCell
        lda     $0a9a
        inc     a
@f9e7:
        sta     $0a9a
@f9ea:
        rts

; ------------------------------------------------------------------------------

; $8CF9EB-$8CFA0C (34 bytes)

D_8CF9EB:
        .incbin "assets/data/bank_8c/8cf9eb.bin"

; ------------------------------------------------------------------------------

; [ L_8CFA0D ]  $8CFA0D

L_8CFA0D:
.a16
        lda     wPlayer
        lsr     a
        xba
        ora     $0a9a
        tax
@fa16:
        lda     f:wBoardVisited,x
        beq     @fa45
        phx
        pha
        lda     #$0000
        sta     f:wBoard,x
        stx     $b4
        jsl     L_80A856
        pla
        sta     $b4
        jsl     L_80DD2B
        stz     $b4
        jsl     RedrawCell
        plx
        txa
        and     #$00fe
        beq     @fa4f
        dec     a
        dec     a
        sta     $0a9a
        rts
@fa45:
        txa
        and     #$00fe
        beq     @fa4f
        dex
        dex
        bra     @fa16
@fa4f:
        inc     $0aa0
        rts

; ------------------------------------------------------------------------------

; [ L_8CFA53 ]  $8CFA53

L_8CFA53:
        phb
        phk
        plb
        lda     $0a98
        cmp     #$0021
        bcc     @fa65
        cmp     #$0041
        bcc     @fa77
        plb
        rtl
@fa65:
.i16
        ldx     #$01fe
@fa68:
        lda     wPalBuf,x
        jsr     L_8CFA8C
        sta     wPalBuf,x
        dex
        dex
        bpl     @fa68
        bra     @fa87
@fa77:
        ldx     #$01fe
        lda     wPalBuf,x
        jsr     L_8CFAC6
@fa80:
        sta     wPalBuf,x
        dex
        dex
        bpl     @fa80
@fa87:
        inc     $0a98
        plb
        rtl

; ------------------------------------------------------------------------------

; [ L_8CFA8C ]  $8CFA8C

L_8CFA8C:
        pha
        pha
        and     #$7c00
        clc
        adc     #$0400
        cmp     #$7c00
        bcc     @fa9d
        lda     #$7c00
@fa9d:
        sta     $b0
        pla
        and     #$03e0
        clc
        adc     #$0020
        cmp     #$03e0
        bcc     @faaf
        lda     #$03e0
@faaf:
        tsb     $b0
        pla
        and     #$001f
        clc
        adc     #$0001
        cmp     #$001f
        bcc     @fac1
        lda     #$001f
@fac1:
        tsb     $b0
        lda     $b0
        rts

; ------------------------------------------------------------------------------

; [ L_8CFAC6 ]  $8CFAC6

L_8CFAC6:
        pha
        pha
        and     #$7c00
        sec
        sbc     #$0400
        bcs     @fad4
        lda     #$0000
@fad4:
        sta     $b0
        pla
        and     #$03e0
        sec
        sbc     #$0020
        bcs     @fae3
        lda     #$0000
@fae3:
        tsb     $b0
        pla
        and     #$001f
        dec     a
        bpl     @faed
        inc     a
@faed:
        ora     $b0
        rts

; ------------------------------------------------------------------------------

; $8CFAF0-$8CFB94 (165 bytes)

D_8CFAF0:
        .incbin "assets/data/bank_8c/8cfaf0.bin"
