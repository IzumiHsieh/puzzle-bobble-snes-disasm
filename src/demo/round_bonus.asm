; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: round_bonus.asm                                                      |
; |                                                                            |
; | description: boss / survival bonus messages                                |
; +----------------------------------------------------------------------------+

.segment "demo_code"

; ------------------------------------------------------------------------------

; [ L_8CF06A ]  $8CF06A

L_8CF06A:
        php
        phb
        shorta
        lda     #$80
        pha
        plb
        longai
        lda     #$ffff
        sta     $09fe
        sta     $098a
        lda     $0b38
        cmp     #$0005
        bne     @f08a
        lda     #$0002
        bra     @f0a1
@f08a:
        cmp     #$0004
        bne     @f094
        lda     #$0001
        bra     @f0a1
@f094:
        cmp     #$0002
        bne     @f09e
        lda     #$0000
        bra     @f0a1
@f09e:
        lda     #$0003
@f0a1:
        ldx     wPasswordValue
        beq     L_8CF0A9
        lda     #$0003

L_8CF0A9:
        pha
        clc
        adc     #$000d
        stz     $be
        ldy     #$0244
        jsl     L_80F0A8
        pla
        phk
        plb
        asl     a
        tay
        lda     .loword(D_8CF0CC),y
        pha
        pea     $0000
        jsl     AddScore
        pla
        pla
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; $8CF0CC-$8CF0D3 (8 bytes)

D_8CF0CC:
        .incbin "assets/data/bank_8c/8cf0cc.bin"

; ------------------------------------------------------------------------------

; [ L_8CF0D4 ]  $8CF0D4

L_8CF0D4:
        php
        phb
        shorta
        lda     #$80
        pha
        plb
        longai
        lda     #$ffff
        sta     $09fe
        sta     $098a
        lda     $0a60
        pha
        inc     a
        cmp     #$0002
        bcc     @f0f4
        lda     #$0002
@f0f4:
        sta     $0a60
        pla
        eor     #$0003
        jmp     L_8CF0A9
