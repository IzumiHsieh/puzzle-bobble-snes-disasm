; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: result_sprite.asm                                                    |
; |                                                                            |
; | description: win / lose sprites                                            |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; [ DrawResultTexts ]  $80F6D9
; draws WIN, LOSE or DRAW on both boards, at wResultX, wResultY

DrawResultTexts:
        php
        phb
        phk
        plb
        longai
        lda     wRoundResult
        cmp     #$0003
        beq     @ifRoundResultIs3
        cmp     #$0001
        beq     @ifAIs1
        lda     #.loword(WinTextSprites)
        sta     $c0
        lda     #.loword(LoseTextSprites)
        sta     $c4
        bra     @join
@ifAIs1:
        lda     #.loword(LoseTextSprites)
        sta     $c0
        lda     #.loword(WinTextSprites)
        sta     $c4
        bra     @join
@ifRoundResultIs3:
        lda     #.loword(DrawTextSprites)
        sta     $c0
        sta     $c4
@join:
        lda     wResultX
        sta     $d0
        and     #$00ff
        sta     $b0
        lda     wResultY
        and     #$00ff
        xba
        ora     $b0
        sta     $b0
        lda     wResultX+2
        sta     $d4
        and     #$00ff
        sta     $b4
        lda     wResultY+2
        and     #$00ff
        xba
        ora     $b4
        sta     $b4
        lda     #$36a0
        sta     $b2
        sta     $b6
        jsr     DrawResultText
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ DrawResultText ]  $80F742
; draws the letters in groups of 4 sprites that share a byte of the high table

DrawResultText:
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
@loop:
        sta     $b8
        dec     a
        asl     a
        tax
        lda     .loword(ResultTextSlots),x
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
@loop2:
        sta     $ba
        lda     $b4
        bpl     @loop3
@countLoop:
        ldy     wSprOffset
        lda     #$e000
        sta     wOamBuf,y
        jsl     SpriteSlotSmallFar
        bra     @join
@loop3:
        lda     ($c0)
        bpl     @ifTmpC0Positive
        inc     $c0
        inc     $c0
        lda     $bc
        eor     #$0080
        sta     $bc
        bne     @loop3
        dec     $b4
        bmi     @countLoop
        pla
        sta     $d0
        pla
        sta     $b2
        pla
        sta     $b0
        pla
        sta     $c0
        bra     @loop3
@ifTmpC0Positive:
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
        bcc     @skipIfSprOffsetCarryClear
        lda     $bc
        ora     #$40
        sta     $bc
@skipIfSprOffsetCarryClear:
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
@join:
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
        beq     @ifTmpBAIs1
        jmp     @loop2
@ifTmpBAIs1:
        lda     $b8
        dec     a
        beq     @return
        jmp     @loop
@return:
        rts

; ------------------------------------------------------------------------------

; $80F819-$80F910 (248 bytes)

; sprites of the letters: position, tile. $ffff changes the sprite size, or ends it
LoseTextSprites:
        .incbin "assets/data/bank_80/80f819.bin", $0000, $004c
WinTextSprites:
        .incbin "assets/data/bank_80/80f819.bin", $004c, $005c
DrawTextSprites:
        .incbin "assets/data/bank_80/80f819.bin", $00a8, $003c
ResultTextSlots:
        .incbin "assets/data/bank_80/80f819.bin", $00e4
