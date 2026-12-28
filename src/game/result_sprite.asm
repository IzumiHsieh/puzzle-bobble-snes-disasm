; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: result_sprite.asm                                                    |
; |                                                                            |
; | description: win / lose sprites                                            |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; [ L_80F6D9 ]  $80F6D9

L_80F6D9:
        php
        phb
        phk
        plb
        longai
        lda     wRoundResult
        cmp     #$0003
        beq     @f704
        cmp     #$0001
        beq     @f6f8
        lda     #.loword(D_80F865)
        sta     $c0
        lda     #.loword(D_80F819)
        sta     $c4
        bra     @f70b
@f6f8:
        lda     #.loword(D_80F819)
        sta     $c0
        lda     #.loword(D_80F865)
        sta     $c4
        bra     @f70b
@f704:
        lda     #.loword(D_80F8C1)
        sta     $c0
        sta     $c4
@f70b:
        lda     $09f0
        sta     $d0
        and     #$00ff
        sta     $b0
        lda     $09f4
        and     #$00ff
        xba
        ora     $b0
        sta     $b0
        lda     $09f2
        sta     $d4
        and     #$00ff
        sta     $b4
        lda     $09f6
        and     #$00ff
        xba
        ora     $b4
        sta     $b4
        lda     #$36a0
        sta     $b2
        sta     $b6
        jsr     L_80F742
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_80F742 ]  $80F742

L_80F742:
        pei     ($c0)
        pei     ($b0)
        pei     ($b2)
        pei     ($d0)
        lda     $c4
        sta     $c0
        lda     $b4
        sta     $b0
        lda     $b6
        sta     $b2
        lda     $d4
        sta     $d0
        lda     #$0001
        sta     $b4
        stz     $bc
        lda     #$000a
@f764:
        sta     $b8
        dec     a
        asl     a
        tax
        lda     .loword(D_80F8FD),x
        pha
        asl     a
        asl     a
        adc     #$0112
        sta     $c4
        pla
        lsr     a
        lsr     a
        adc     #$0312
        sta     $c8
        stz     $be
        lda     #$0004
@f781:
        sta     $ba
        lda     $b4
        bpl     @f796
@f787:
        ldy     wSprOffset
        lda     #$e000
        sta     wOamBuf,y
        jsl     SpriteSlotSmallFar
        bra     @f7f9
@f796:
        lda     ($c0)
        bpl     @f7b9
        inc     $c0
        inc     $c0
        lda     $bc
        eor     #$0080
        sta     $bc
        bne     @f796
        dec     $b4
        bmi     @f787
        pla
        sta     $d0
        pla
        sta     $b2
        pla
        sta     $b0
        pla
        sta     $c0
        bra     @f796
@f7b9:
        inc     $c0
        inc     $c0
        ldy     wSprOffset
        shorta
        xba
        pha
        xba
        clc
        adc     $b0
        sta     wOamBuf,y
        rol     a
        eor     $d1
        lsr     a
        bcc     @f7d7
        lda     $bc
        ora     #$40
        sta     $bc
@f7d7:
        pla
        clc
        adc     $b1
        sta     wOamBuf+1,y
        longa
        lda     ($c0)
        inc     $c0
        inc     $c0
        clc
        adc     $b2
        sta     wOamBuf+2,y
        lda     $bc
        and     #$00c0
        eor     #$0080
        xba
        jsl     SpriteSlotCustomFar
@f7f9:
        lda     $be
        lsr     a
        lsr     a
        ora     $bc
        sta     $be
        lda     $bc
        and     #$00bf
        sta     $bc
        lda     $ba
        dec     a
        beq     @f810
        jmp     @f781
@f810:
        lda     $b8
        dec     a
        beq     @f818
        jmp     @f764
@f818:
        rts

; ------------------------------------------------------------------------------

; $80F819-$80F910 (248 bytes)

D_80F819:
        .incbin "assets/data/bank_80/80f819.bin", $0000, $004c
D_80F865:
        .incbin "assets/data/bank_80/80f819.bin", $004c, $005c
D_80F8C1:
        .incbin "assets/data/bank_80/80f819.bin", $00a8, $003c
D_80F8FD:
        .incbin "assets/data/bank_80/80f819.bin", $00e4
