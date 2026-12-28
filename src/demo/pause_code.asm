; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: pause_code.asm                                                       |
; |                                                                            |
; | description: button codes entered while paused                             |
; +----------------------------------------------------------------------------+

.segment "demo_code"

; ------------------------------------------------------------------------------

; [ L_8CFB95 ]  $8CFB95

L_8CFB95:
        php
        phb
        phk
        plb
        longai
        stz     $0aee
        stz     $0af0
        stz     $0af2
        stz     $0af4
        stz     $0af6
        stz     $0af8
        stz     $0afa
        stz     $0afc
        stz     $0afe
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_8CFBB9 ]  $8CFBB9

L_8CFBB9:
        pha
        phx
        php
        phb
        phk
        plb
        longai
        lda     wJoy1Press
        beq     @return
        ldx     $0afe
        sta     $0aee,x
        txa
        inc     a
        inc     a
        and     #$000e
        sta     $0afe
@return:
        plb
        plp
        plx
        pla
        rtl

; ------------------------------------------------------------------------------

; [ L_8CFBDA ]  $8CFBDA

L_8CFBDA:
        phx
        phy
        php
        phb
        phk
        plb
        longai
        lda     #.loword(D_8CFC1D)
        jsr     L_8CFC04
        bne     @ifTbl8CFC04NonZero
        lda     #$0001
        bra     @return
@ifTbl8CFC04NonZero:
        lda     #.loword(D_8CFC2D)
        jsr     L_8CFC04
        bne     @ifTbl8CFC04NonZero2
        lda     #$0002
        bra     @return
@ifTbl8CFC04NonZero2:
        lda     #$0000
@return:
        plb
        plp
        ply
        plx
        rtl

; ------------------------------------------------------------------------------

; [ L_8CFC04 ]  $8CFC04

L_8CFC04:
        ldy     #$000e
        clc
        adc     #$000e
        tax
@countLoop:
        lda     a:$0000,x
        cmp     $0aee,y
        bne     @return
        dex
        dex
        dey
        dey
        bpl     @countLoop
        iny
        iny
@return:
        rts

; ------------------------------------------------------------------------------

; $8CFC1D-$8CFFFF (995 bytes, trailing $ff padding is trimmed)

D_8CFC1D:
        .incbin "assets/data/bank_8c/8cfc1d.bin", $0000, $0010
D_8CFC2D:
        .incbin "assets/data/bank_8c/8cfc1d.bin", $0010
