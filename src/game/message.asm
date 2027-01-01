; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: message.asm                                                          |
; |                                                                            |
; | description: round start / clear message tilemaps                          |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; $80EE22-$80EE6F (78 bytes)

; frames to add to the 300 for handicap 1 to 5: 0, -30, -90, -160, -240
HandicapHurryTimes:
        .incbin "assets/data/bank_80/80ee22.bin", $0000, $000a
D_80EE2C:
        .incbin "assets/data/bank_80/80ee22.bin", $000a, $0001
D_80EE2D:
        .incbin "assets/data/bank_80/80ee22.bin", $000b, $0001
D_80EE2E:
        .incbin "assets/data/bank_80/80ee22.bin", $000c, $001c
D_80EE4A:
        .incbin "assets/data/bank_80/80ee22.bin", $0028

; ------------------------------------------------------------------------------

; [ L_80EE70 ]  $80EE70

L_80EE70:
        phy
        phx
        php
        phb
        phk
        plb
        longai
        lda     #$7f54
        sta     $7fe800
        lda     $ca
        and     #$00ff
        ora     #$6b00
        sta     $7fe802
        ldx     $c8
        ldy     #$e000
        lda     #$07ff
        jsl     $7fe800
        shorta
        lda     #$7f
        pha
        plb
        longa
        ldy     #$07fe
@countLoop:
        lda     $e000,y
        beq     @skipIfVare000Zero
        adc     #$00bb
@skipIfVare000Zero:
        sta     $e000,y
        dey
        dey
        bpl     @countLoop
        plb
        plp
        plx
        ply
        rtl

; ------------------------------------------------------------------------------

; [ L_80EEB6 ]  $80EEB6

L_80EEB6:
        php
        phb
        phk
        plb
        longai
        lda     wDemoMode
        bne     @return
        stz     wMessageActive
        stz     wHideBoardEffects
        lda     #$0002
        sta     $036e
        lda     $09b4
        sec
        sbc     #$e800
        clc
        adc     #$e000
        sta     $09b4
@return:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_80EEDE ]  $80EEDE

L_80EEDE:
        php
        phb
        phk
        plb
        longai
        lda     wDemoMode
        bne     @return
        lda     #$ffff
        sta     wMessageActive
        sta     wHideBoardEffects
        lda     wSurvival
        beq     @ifSurvivalZero
        jmp     @ifSurvivalNonZero
@ifSurvivalZero:
        lda     $b0
        sta     $ba
        stz     $bc
        ldy     wTwoBoards
        beq     @join
        dec     a
        cmp     wMatchLength
        bne     @join
        inc     $bc
@join:
        lda     wCpuLevel
        ora     wCpuLevel+2
        beq     @skipIfCpuLevelZero
        stz     $bc
@skipIfCpuLevelZero:
        stz     $be
        lda     wTwoBoards
        bne     @ifTwoBoardsNonZero
        ldy     #$0254
        jsr     L_80EF47
        bra     @return
@ifTwoBoardsNonZero:
        pei     ($ba)
        ldy     #$0244
        jsr     L_80EF47
        pla
        sta     $ba
        ldy     #$0264
        jsr     L_80EF47
@return:
        plb
        plp
        rtl
@ifSurvivalNonZero:
        stz     $be
        ldy     #$0254
        lda     #$000b
        jsr     L_80F0AC
        bra     @return

; ------------------------------------------------------------------------------

; [ L_80EF47 ]  $80EF47

L_80EF47:
        lda     $bc
        phy
        jsr     L_80F0AC
        ply
        lda     $bc
        bne     @return
        pea     $0000
        lda     $ba
        pha
        jsl     L_85BC3E
        pla
        sta     $ba
        plx
        ldx     #$0004
        cmp     #$1000
        bcs     @join
        dex
        cmp     #$0100
        bcs     @join
        dex
        cmp     #$0010
        bcs     @join
        dex
@join:
        txa
        eor     #$ffff
        inc     a
        inc     a
        asl     a
        clc
        adc     #$010a
        pha
        tya
        clc
        adc     $01,s
        tay
        pla
        lda     $ba
        jsr     L_80F138
@return:
        rts

; ------------------------------------------------------------------------------

; [ L_80EF8D ]  $80EF8D

L_80EF8D:
        php
        phb
        phk
        plb
        longai
        lda     #$0001
        sta     $be
        ldy     #$0254
        lda     #$000c
        jsr     L_80F0AC
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_80EFA4 ]  $80EFA4

L_80EFA4:
        php
        phb
        phk
        plb
        longai
        lda     wDemoMode
        bne     @return
        lda     #$ffff
        sta     wMessageActive
        sta     wHideBoardEffects
        stz     $be
        ldy     #$02c8
        lda     #$0002
        jsr     L_80F0AC
@return:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_80EFC6 ]  $80EFC6
; draws message 6, which nothing else uses. not called by anything

L_80EFC6:
.a16
.i16
        php
        phb
        phk
        plb
        longai
        lda     wDemoMode
        bne     @return
        lda     #$ffff
        sta     wMessageActive
        sta     wHideBoardEffects
        stz     $be
        ldy     #$0246
        lda     #$0006
        jsr     L_80F0AC
@return:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_80EFE8 ]  $80EFE8

L_80EFE8:
        php
        phb
        phk
        plb
        longai
        lda     wDemoMode
        beq     @ifDemoModeZero
        jmp     @return
@ifDemoModeZero:
        lda     #$ffff
        sta     wMessageActive
        sta     wHideBoardEffects
        stz     $be
        lda     $b0
        pha
        ldx     #$0001
        cmp     #$000a
        bcc     @join
        inx
        cmp     #$0064
        bcc     @join
        inx
@join:
        phx
        txa
        inc     a
        inc     a
        ldy     #$024e
        jsr     L_80F0AC
        plx
        pla
        pha
        pea     $0000
        pha
        jsl     L_85BC3E
        pla
        sta     $bc
        ply
        txa
        dec     a
        eor     #$ffff
        inc     a
        asl     a
        clc
        adc     #$0298
        tay
        lda     $bc
        jsr     L_80F138
        pla
        jsl     L_85BE46
        lda     $b2
        pha
        lda     $b0
        pha
        jsl     AddScore
        pla
        pla
        ldx     #$0008
        lda     $b2
        beq     @ifTmpB2Zero
        ldy     $b0
        phy
        pha
        lda     #$0008
        ldy     #$034e
        jsr     L_80F0AC
        pla
        and     #$000f
        ldy     #$0350
        jsr     L_80F166
        ldx     #$0004
        ldy     #$0354
        pla
        jsr     L_80F138
        bra     @return
@ifTmpB2Zero:
        lda     #$0000
        ldy     $b0
        phy
        cpy     #$1000
        bcc     @skipIfYBelowx1000
        inc     a
@skipIfYBelowx1000:
        pha
        eor     #$ffff
        clc
        adc     #$000b
        ldy     #$034e
        jsr     L_80F0AC
        plx
        txa
        inx
        inx
        inx
        eor     #$ffff
        inc     a
        asl     a
        clc
        adc     #$0354
        tay
        pla
        jsr     L_80F138
@return:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_80F0A8 ]  $80F0A8

L_80F0A8:
        jsr     L_80F0AC
        rtl

; ------------------------------------------------------------------------------

; [ L_80F0AC ]  $80F0AC

L_80F0AC:
        php
        phb
        phk
        plb
        longai
        phy
        asl     a
        asl     a
        tay
        lda     #$0002
        sta     $036e
        lda     #$007f
        sta     $09b6
        lda     .loword(D_80EE2E),y
        tax
        lda     .loword(D_80EE2D),y
        and     #$00ff
        sta     $b0
        lda     .loword(D_80EE2C),y
        and     #$00ff
        sta     $b2
        xba
        lsr     a
        lsr     a
        sta     $b4
        ply
        shorta
        lda     #$7f
        pha
        plb
        longa
        lda     $be
        bne     @countLoop2
        inc     a
        sta     $be
        tya
        lsr     a
        adc     #$5800
        sta     f:$0009b0
        tya
        adc     #$e800
        sta     f:$0009b4
        phx
        phy
        lda     $b4
        sta     f:$0009b2
        lsr     a
        tax
@countLoop:
        lda     $e000,y
        sta     $e800,y
        iny
        iny
        dex
        bne     @countLoop
        ply
        plx
@countLoop2:
        lda     $b0
        sta     $b4
        phy
@countLoop3:
        lda     f:D_828F2F,x
        inx
        inx
        adc     #$3c6f
        sta     $e800,y
        iny
        iny
        dec     $b4
        bne     @countLoop3
        ply
        tya
        clc
        adc     #$0040
        tay
        dec     $b2
        bne     @countLoop2
        plb
        plp
        rts

; ------------------------------------------------------------------------------

; [ L_80F138 ]  $80F138

L_80F138:
        php
        phb
        longai
        pha
        txa
        dec     a
        asl     a
        asl     a
        pha
        tya
        adc     $01,s
        tay
        pla
        lda     $01,s
@countLoop:
        and     #$000f
        phy
        phx
        jsr     L_80F166
        plx
        ply
        lda     $01,s
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     $01,s
        dey
        dey
        dey
        dey
        dex
        bne     @countLoop
        pla
        plb
        plp
        rts

; ------------------------------------------------------------------------------

; [ L_80F166 ]  $80F166

L_80F166:
        php
        phb
        shorta
        pha
        lda     #$7f
        pha
        plb
        pla
        longai
        asl     a
        asl     a
        adc     f:D_80EE4A
        tax
        lda     f:D_828F2F,x
        adc     #$3c6f
        sta     $e800,y
        lda     f:D_828F31,x
        adc     #$3c6f
        sta     $e802,y
        lda     f:D_828F57,x
        adc     #$3c6f
        sta     $e840,y
        lda     f:D_828F59,x
        adc     #$3c6f
        sta     $e842,y
        plb
        plp
        rts
