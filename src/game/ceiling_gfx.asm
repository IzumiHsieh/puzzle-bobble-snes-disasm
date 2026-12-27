; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: ceiling_gfx.asm                                                      |
; |                                                                            |
; | description: ceiling tilemap                                               |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; [ L_80D035 ]  $80D035

L_80D035:
        php
        phb
        phk
        plb
        shorta
        lda     $08dc
        pha
        plb
        longai
        lda     wSurvival
        bne     L_80D032
        lda     wTwoBoards
        bne     L_80D032
        ldy     wPlayer
        lda     $08de,y
        clc
        bne     @d05d
        lda     #$0030
        adc     $08da
        bra     @d060
@d05d:
        lda     $08da
@d060:
        pha
        lda     $08de,y
        inc     a
        sta     $08de,y
        pla
        tay
        lda     a:$0000,y
        beq     @d072
        adc     #$0089
@d072:
        sta     $7fafe8,x
        lda     a:$0002,y
        beq     @d07e
        adc     #$0089
@d07e:
        sta     $7fafea,x
        lda     a:$0004,y
        beq     @d08a
        adc     #$0089
@d08a:
        sta     $7fafec,x
        lda     a:$0006,y
        beq     @d096
        adc     #$0089
@d096:
        sta     $7fafee,x
        lda     a:$0008,y
        beq     @d0a2
        adc     #$0089
@d0a2:
        sta     $7faff0,x
        lda     a:$000a,y
        beq     @d0ae
        adc     #$0089
@d0ae:
        sta     $7faff2,x
        lda     a:$000c,y
        beq     @d0ba
        adc     #$0089
@d0ba:
        sta     $7faff4,x
        lda     a:$000e,y
        beq     @d0c6
        adc     #$0089
@d0c6:
        sta     $7faff6,x
        lda     a:$0010,y
        beq     @d0d2
        adc     #$0089
@d0d2:
        sta     $7faff8,x
        lda     a:$0012,y
        beq     @d0de
        adc     #$0089
@d0de:
        sta     $7faffa,x
        lda     a:$0014,y
        beq     @d0ea
        adc     #$0089
@d0ea:
        sta     $7faffc,x
        lda     a:$0016,y
        beq     @d0f6
        adc     #$0089
@d0f6:
        sta     $7faffe,x
        lda     a:$0018,y
        beq     @d102
        adc     #$0089
@d102:
        sta     $7fb028,x
        lda     a:$001a,y
        beq     @d10e
        adc     #$0089
@d10e:
        sta     $7fb02a,x
        lda     a:$001c,y
        beq     @d11a
        adc     #$0089
@d11a:
        sta     $7fb02c,x
        lda     a:$001e,y
        beq     @d126
        adc     #$0089
@d126:
        sta     $7fb02e,x
        lda     a:$0020,y
        beq     @d132
        adc     #$0089
@d132:
        sta     $7fb030,x
        lda     a:$0022,y
        beq     @d13e
        adc     #$0089
@d13e:
        sta     $7fb032,x
        lda     a:$0024,y
        beq     @d14a
        adc     #$0089
@d14a:
        sta     $7fb034,x
        lda     a:$0026,y
        beq     @d156
        adc     #$0089
@d156:
        sta     $7fb036,x
        lda     a:$0028,y
        beq     @d162
        adc     #$0089
@d162:
        sta     $7fb038,x
        lda     a:$002a,y
        beq     @d16e
        adc     #$0089
@d16e:
        sta     $7fb03a,x
        lda     a:$002c,y
        beq     @d17a
        adc     #$0089
@d17a:
        sta     $7fb03c,x
        lda     a:$002e,y
        beq     @d186
        adc     #$0089
@d186:
        sta     $7fb03e,x
        plb
        plp
        rtl
