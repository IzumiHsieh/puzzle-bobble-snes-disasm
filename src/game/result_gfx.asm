; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: result_gfx.asm                                                       |
; |                                                                            |
; | description: win / lose graphics and palettes                              |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; [ LoadResultTextArt ]  $80F911
; loads the letters of WIN and LOSE, or of DRAW

LoadResultTextArt:
        php
        phb
        phk
        plb
        longai
        lda     wRoundResult
        cmp     #$0003
        beq     @ifRoundResultIs3
        ldx     #$001e
@countLoop:
        lda     f:ResultTextPal,x
        sta     wPalBuf+$160,x
        dex
        dex
        bpl     @countLoop
        lda     #^Gfx_829B6B
        sta     $c2
        lda     #.loword(Gfx_829B6B)
        sta     $c0
        bra     @join
@ifRoundResultIs3:
        ldx     #$001e
@countLoop2:
        lda     f:DrawTextPal,x
        sta     wPalBuf+$160,x
        dex
        dex
        bpl     @countLoop2
        lda     #^Gfx_82A1BF
        sta     $c2
        lda     #.loword(Gfx_82A1BF)
        sta     $c0
@join:
        lda     #$007e
        sta     $c6
        lda     #$8000
        sta     $c4
        jsl     DecompressGfx
        longai
        lda     #$0a00
        sta     wVramDmaSize
        lda     #$6a00
        sta     wVramDmaDest
        lda     #$007e
        sta     wVramDmaSrc+2
        lda     #$8000
        sta     wVramDmaSrc
        lda     #$0001
        sta     wVramDmaDMAP
        lda     #$0080
        sta     wVramDmaVMAIN
        lda     #$2118
        sta     wVramDmaBBAD
        lda     #$0001
        sta     wVramDma
        plb
        plp
        rts

; ------------------------------------------------------------------------------

; [ LoadResultArtFar ]  $80F994

LoadResultArtFar:
        jsr     LoadResultArt
        rtl

; ------------------------------------------------------------------------------

; [ LoadResultArt ]  $80F998
; starts the win or lose animation of the characters and loads the art for it

LoadResultArt:
        php
        phb
        phk
        plb
        longai
        ldy     wTwoBoards
        bne     @ifTwoBoardsNonZero
        ldy     wPlayer
        jsr     StartResultAnimFor
        bra     @join
@ifTwoBoardsNonZero:
        ldy     #$0000
        jsr     StartResultAnimFor
        ldy     #$0002
        jsr     StartResultAnimFor
        bra     @join
@join:
        lda     #^OppArt00
        sta     $c2
        lda     #.loword(OppArt00)
        sta     $c0
        lda     #$007e
        sta     $c6
        lda     #$8000
        sta     $c4
        jsl     DecompressGfx
        longai
        lda     #$0800
        sta     wVramDmaSize
        lda     #$6500
        sta     wVramDmaDest
        lda     #$007e
        sta     wVramDmaSrc+2
        lda     #$8000
        sta     wVramDmaSrc
        lda     #$0001
        sta     wVramDmaDMAP
        lda     #$0080
        sta     wVramDmaVMAIN
        lda     #$2118
        sta     wVramDmaBBAD
        lda     #$0001
        sta     wVramDma
        plb
        plp
        rts

; ------------------------------------------------------------------------------

; [ StartResultAnimFor ]  $80FA06
; player Y: bit 0 or 1 of wRoundResult says that he lost

StartResultAnimFor:
        tya
        lsr     a
        inc     a
        and     wRoundResult
        beq     @skipIfCountNoMaskRoundResult
        lda     #$0001
@skipIfCountNoMaskRoundResult:
        jsl     StartResultAnim
        rts

; ------------------------------------------------------------------------------

; [ MakeGrayBalls ]  $80FA16
; makes gray bubbles at $7e:8000 from the normal ones, for a lost board

MakeGrayBalls:
        php
        phb
        shorta
        lda     #$83
        pha
        plb
        longai
        ldx     #$0000
        lda     #$000d
@loop:
        pha
        ldy     #$0000
        lda     #$0018
@loop2:
        pha
        phx
        lda     f:BallTiles,x
        sta     $7e8000,x
        lda     f:BallTiles+16,x
        sta     $7e8010,x
        lda     .loword(BallMask),y
        eor     #$ffff
        sta     $7e8020,x
        sta     $7e8030,x
        inx
        inx
        iny
        iny
        lda     f:BallTiles,x
        sta     $7e8000,x
        lda     f:BallTiles+16,x
        sta     $7e8010,x
        lda     .loword(BallMask),y
        eor     #$ffff
        sta     $7e8020,x
        sta     $7e8030,x
        inx
        inx
        iny
        iny
        lda     f:BallTiles,x
        sta     $7e8000,x
        lda     f:BallTiles+16,x
        sta     $7e8010,x
        lda     .loword(BallMask),y
        eor     #$ffff
        sta     $7e8020,x
        sta     $7e8030,x
        inx
        inx
        iny
        iny
        lda     f:BallTiles,x
        sta     $7e8000,x
        lda     f:BallTiles+16,x
        sta     $7e8010,x
        lda     .loword(BallMask),y
        eor     #$ffff
        sta     $7e8020,x
        sta     $7e8030,x
        inx
        inx
        iny
        iny
        lda     f:BallTiles,x
        sta     $7e8000,x
        lda     f:BallTiles+16,x
        sta     $7e8010,x
        lda     .loword(BallMask),y
        eor     #$ffff
        sta     $7e8020,x
        sta     $7e8030,x
        inx
        inx
        iny
        iny
        lda     f:BallTiles,x
        sta     $7e8000,x
        lda     f:BallTiles+16,x
        sta     $7e8010,x
        lda     .loword(BallMask),y
        eor     #$ffff
        sta     $7e8020,x
        sta     $7e8030,x
        inx
        inx
        iny
        iny
        lda     f:BallTiles,x
        sta     $7e8000,x
        lda     f:BallTiles+16,x
        sta     $7e8010,x
        lda     .loword(BallMask),y
        eor     #$ffff
        sta     $7e8020,x
        sta     $7e8030,x
        inx
        inx
        iny
        iny
        lda     f:BallTiles,x
        sta     $7e8000,x
        lda     f:BallTiles+16,x
        sta     $7e8010,x
        lda     .loword(BallMask),y
        eor     #$ffff
        sta     $7e8020,x
        sta     $7e8030,x
        inx
        inx
        iny
        iny
        pla
        clc
        adc     #$0040
        tax
        tya
        clc
        adc     #$0030
        tay
        pla
        dec     a
        beq     @ifCountZero
        jmp     @loop2
@ifCountZero:
        pla
        dec     a
        beq     @return
        jmp     @loop
@return:
        plb
        plp
        rts

; ------------------------------------------------------------------------------

; [ CountMatchResult ]  $80FB5C
; counts the win or the draw, and updates the display

CountMatchResult:
        lda     wRoundResult
        beq     @join
        eor     #$0003
        beq     @join
        and     #$0002
        tay
        sed
        lda     wWins,y
        cmp     #$0004
        bcs     @skipIfWinsAtLeast4
        adc     #$0001
        sta     wWins,y
@skipIfWinsAtLeast4:
        lda     wTotalWins,y
        cmp     #$0099
        bcs     @skipIfTotalWinsAtLeast153
        adc     #$0001
        sta     wTotalWins,y
@skipIfTotalWinsAtLeast153:
        cld
        jsl     DrawTotalWins
        jsl     QueueTotalPlate
        ldx     #$0001
        jsr     RunRoundEnd
        rts
@join:
        lda     wTotalDraws
        cmp     #$0063
        bcs     @return
        inc     a
        sta     wTotalDraws
@return:
        rts
