; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: ranking.asm                                                          |
; |                                                                            |
; | description: high score screen (tentative)                                 |
; +----------------------------------------------------------------------------+

.segment "menu_code"

; ------------------------------------------------------------------------------

; [ DrawRankingLine ]  $8FEE91
; clears the row that scrolls in from below, and draws the next text there

DrawRankingLine:
.a16
.i16
        lda     $04d6
        bne     @return
        lda     wBG3VOFS
        clc
        adc     #$00f0
        asl     a
        asl     a
        asl     a
        and     #$07c0
        tax
        lda     #$0000
        tay
@loop:
        sta     $7e2000,x
        inx
        inx
        iny
        cpy     #$0020
        bne     @loop
        lda     $04de
        cmp     #$0010
        beq     @return
        asl     a
        asl     a
        tax
        lda     f:RankingTexts,x
        cmp     wBG3VOFS
        bne     @return
        lda     #$000a
        sta     $b0
        lda     $04de
        sta     $b2
        lda     f:RankingTexts+2,x
        tax
        lda     $053a,x
        sta     $b4
        stz     $b6
        jsr     DrawMessage
        inc     $04de
@return:
        rts

; ------------------------------------------------------------------------------

; [ DrawRankingCount ]  $8FEEE5
; draws a number of up to 3 digits, centered. offset in $051a in $b0, position $c0

DrawRankingCount:
        ldx     $b0
        lda     $051a,x
        sta     $b0
        lda     #$0002
        sta     $b2
        stz     $b6
        lda     $b0
        and     #$0f00
        bne     @join
        dec     $c0
        dec     $c0
        lda     $b0
        and     #$00f0
        bne     @join
        dec     $c0
        dec     $c0
@join:
        jsr     DrawNumber
        rts

; ------------------------------------------------------------------------------

; [ DrawRankingScore ]  $8FEF0D
; draws a score of up to 8 digits, centered

DrawRankingScore:
        lda     $b0
        sta     $04e2
        lda     $b4
        sta     $04e4
        lda     $c0
        sta     $04e6
        ldx     $04e2
        lda     $051a,x
        sta     $b0
        lda     #$0003
        sta     $b2
        lda     $04e4
        sta     $b4
        stz     $b6
        lda     $b0
        beq     @ifTmpB0Zero
        and     #$f000
        bne     @join
        dec     $04e6
        dec     $04e6
        lda     $b0
        and     #$0f00
        bne     @join
        dec     $04e6
        dec     $04e6
        lda     $b0
        and     #$00f0
        bne     @join
        dec     $04e6
        dec     $04e6
@join:
        lda     $04e6
        sta     $c0
        jsr     DrawNumber
        inc     $04e2
        inc     $04e2
        lda     $04e6
        clc
        adc     #$0010
        sta     $04e6
        ldx     $04e2
        lda     $051a,x
        sta     $b0
        lda     #$0003
        sta     $b2
        lda     $04e4
        sta     $b4
        stz     $b6
        dec     $b6
        lda     $04e6
        sta     $c0
        jsr     DrawNumber
        rts
@ifTmpB0Zero:
        inc     $04e2
        inc     $04e2
        lda     $04e6
        clc
        adc     #$0008
        sta     $04e6
        ldx     $04e2
        lda     $051a,x
        sta     $b0
        and     #$f000
        bne     @join2
        dec     $04e6
        dec     $04e6
        lda     $b0
        and     #$0f00
        bne     @join2
        dec     $04e6
        dec     $04e6
        lda     $b0
        and     #$00f0
        bne     @join2
        dec     $04e6
        dec     $04e6
@join2:
        lda     #$0003
        sta     $b2
        lda     $04e4
        sta     $b4
        stz     $b6
        lda     $04e6
        sta     $c0
        jsr     DrawNumber
        rts

; ------------------------------------------------------------------------------

; [ DrawRankingResult ]  $8FEFE2
; draws wins, losses and draws

DrawRankingResult:
        lda     $b0
        sta     $04e2
        lda     $b4
        sta     $04e4
        lda     $c0
        sta     $04e6
        lda     #$0000
@loop:
        pha
        ldx     $04e2
        lda     $051a,x
        sta     $b0
        lda     #$0001
        sta     $b2
        lda     $04e4
        sta     $b4
        stz     $b6
        lda     $04e6
        sta     $c0
        jsr     DrawNumber
        inc     $04e2
        inc     $04e2
        lda     $04e6
        clc
        adc     #$000c
        sta     $04e6
        pla
        inc     a
        cmp     #$0003
        bne     @loop
        rts

; ------------------------------------------------------------------------------

; [ DrawRankingRate ]  $8FF029
; draws a win rate with two decimals

DrawRankingRate:
        lda     $b0
        sta     $04e2
        lda     $b4
        sta     $04e4
        lda     $c0
        sta     $04e6
        ldx     $04e2
        lda     $051a,x
        sta     $b0
        lda     #$0002
        sta     $b2
        lda     $04e4
        sta     $b4
        stz     $b6
        dec     $b6
        lda     $04e6
        sta     $c0
        jsr     DrawNumber
        inc     $04e2
        inc     $04e2
        lda     $04e6
        clc
        adc     #$000e
        sta     $04e6
        ldx     $04e2
        lda     $051a,x
        sta     $b0
        lda     #$0001
        sta     $b2
        lda     $04e4
        sta     $b4
        stz     $b6
        dec     $b6
        lda     $04e6
        sta     $c0
        jsr     DrawNumber
        rts

; ------------------------------------------------------------------------------

; [ DrawRankingBubbles ]  $8FF085
; draws the bubbles of the survival record

DrawRankingBubbles:
        ldx     $b0
        lda     $051a,x
        sta     $b0
        lda     #$0003
        sta     $b2
        stz     $b6
        jsr     DrawNumber
        rts

; ------------------------------------------------------------------------------

; [ DrawRankingNumber ]  $8FF097
; draws the next number of RankingNumbers when its row has scrolled in. the kinds are
; 0 count, 1 score, 2 wins, losses and draws, 3 win rate, 4 bubbles

DrawRankingNumber:
        lda     $04d6
        bne     @return
        lda     $04e0
        cmp     #$0008
        beq     @return
        asl     a
        asl     a
        asl     a
        tax
        lda     f:RankingNumbers,x
        cmp     wBG3VOFS
        bne     @return
        lda     f:RankingNumbers+2,x
        sta     $c0
        lda     f:RankingNumbers+4,x
        sta     $b2
        lda     f:RankingNumbers+6,x
        sta     $b0
        lda     $04e0
        asl     a
        tax
        lda     $053a,x
        sta     $b4
        lda     $b2
        bne     @ifTmpB2NonZero
        jsr     DrawRankingCount
        bra     @join
@ifTmpB2NonZero:
        dec     a
        bne     @ifCountNonZero
        jsr     DrawRankingScore
        bra     @join
@ifCountNonZero:
        dec     a
        bne     @ifCountNonZero2
        jsr     DrawRankingResult
        bra     @join
@ifCountNonZero2:
        dec     a
        bne     @ifCountNonZero3
        jsr     DrawRankingRate
        bra     @join
@ifCountNonZero3:
        dec     a
        bne     @return
        jsr     DrawRankingBubbles
@join:
        inc     $04e0
@return:
        rts

; ------------------------------------------------------------------------------

; [ PrepareRanking ]  $8FF0F8
; copies the records to $051a and works out the win rates. $053a holds the colors of the
; 9 numbers: new records blink

PrepareRanking:
        lda     wBestStage
        sta     $b0
        jsl     BinToBcd
        lda     $b2
        sta     $051a
        lda     wBestScoreLo
        sta     $051e
        lda     wBestScoreHi
        sta     $051c
        lda     wBestComWins
        sta     $0520
        sta     $b0
        jsl     BcdToBin
        lda     $b2
        sta     $04e2
        lda     wBestComLosses
        sta     $0522
        sta     $b0
        jsl     BcdToBin
        lda     $b2
        sta     $04e4
        lda     wBestComDraws
        sta     $b0
        sta     $04e6
        jsl     BinToBcd
        lda     $b2
        sta     $0524
        lda     $04e2
        sta     $b0
        lda     $04e4
        sta     $b2
        lda     $04e6
        sta     $b4
        jsl     CalcPercent
        lda     $b2
        sta     $04e2
        jsl     BinToBcd
        lda     $b2
        sta     $0526
        lda     $04e2
        sta     $b0
        jsl     BinToBcd
        lda     $b2
        sta     $0528
        lda     wBestVsWins
        sta     $052a
        sta     $b0
        jsl     BcdToBin
        lda     $b2
        sta     $04e2
        lda     wBestVsLosses
        sta     $052c
        sta     $b0
        jsl     BcdToBin
        lda     $b2
        sta     $04e4
        lda     wBestVsDraws
        sta     $b0
        sta     $04e6
        jsl     BinToBcd
        lda     $b2
        sta     $052e
        lda     $04e2
        sta     $b0
        lda     $04e4
        sta     $b2
        lda     $04e6
        sta     $b4
        jsl     CalcPercent
        lda     $b2
        sta     $04e2
        jsl     BinToBcd
        lda     $b2
        sta     $0530
        lda     $04e2
        sta     $b0
        jsl     BinToBcd
        lda     $b2
        sta     $0532
        lda     wBestSurvival
        sta     $0534
        lda     wBestSurvivalLo
        sta     $0538
        lda     wBestSurvivalHi
        sta     $0536
        lda     #$2000
        sta     $053a
        sta     $053c
        sta     $053e
        sta     $0540
        sta     $0542
        sta     $0544
        sta     $0546
        sta     $0548
        sta     $054a
        lda     wNewRecord
        and     #$0001
        beq     @skipIfVar0b58NoBits0001
        lda     #$2800
        sta     $053a
        sta     $053c
@skipIfVar0b58NoBits0001:
        lda     wNewRecord
        and     #$0002
        beq     @skipIfVar0b58NoBits0002
        lda     #$2800
        sta     $053e
        sta     $0540
@skipIfVar0b58NoBits0002:
        lda     wNewRecord
        and     #$0004
        beq     @skipIfVar0b58NoBits0004
        lda     #$2800
        sta     $0542
        sta     $0544
@skipIfVar0b58NoBits0004:
        lda     wNewRecord
        and     #$0008
        beq     @return
        lda     #$2800
        sta     $0546
        sta     $0548
@return:
        rts

; ------------------------------------------------------------------------------

; [ LeaveRanking ]  $8FF24B
; fades out and forgets which records are new

LeaveRanking:
        ldx     #$0020
@countLoop:
        phx
        lda     #$0000
        sta     $b0
        lda     #$0100
        sta     $b2
        jsl     FadePaletteToBlack
        plx
        jsl     WaitFrame
        dex
        bne     @countLoop
        stz     wNewRecord
        lda     #$0000
        sta     $b6
        stz     $b4
        stz     $b0
        jsl     QueueSound
        stz     wSendBg2Map
        stz     wSendBg3Map
        lda     $04e8
        sta     $b0
        rtl

; ------------------------------------------------------------------------------

; [ RankingScreen ]  $8FF281
; scrolls through the records of all modes. returns $b0 = $ffff if it was skipped with
; start, A or B

RankingScreen:
        jsr     LoadMenuScreen
        jsr     DrawMenuBackground
        lda     #$ff18
        sta     wBG3VOFS
        lda     #$0001
        sta     $04d6
        lda     #$003c
        sta     $04d8
        stz     $04da
        stz     $04dc
        stz     $04de
        stz     $04e0
        stz     $04e8
        jsr     PrepareRanking
        jsl     WaitFrame
        lda     #$000f
        sta     wINIDISP
        bra     @ifJoy1PressNoBits9080
@loop:
        jsl     WaitFrame
        lda     wJoy1Press
        ora     wJoy2Press
        and     #$9080
        beq     @ifJoy1PressNoBits9080
        dec     $04e8
        jmp     LeaveRanking
@ifJoy1PressNoBits9080:
        ldx     $04dc
        lda     f:RankingEnd,x
        cmp     wBG3VOFS
        bpl     @join
        dec     $04d8
        bne     @skipIfVar04d8NonZero
        lda     #$003c
        sta     $04d8
        inc     $04dc
        inc     $04dc
        lda     $04dc
        cmp     #$0002
        bne     @join
        jmp     LeaveRanking
@join:
        lda     $04d6
        bne     @skipIfVar04d6NonZero
        lda     #$0001
        sta     $04d6
        inc     wBG3VOFS
@skipIfVar04d6NonZero:
        dec     $04d6
@skipIfVar04d8NonZero:
        jsr     DrawRankingLine
        jsr     DrawRankingNumber
        inc     $04da
        lda     $04da
        and     #$0007
        bne     @skipIfVar04daHasBits0007
        lda     $04da
        and     #$0008
        beq     @ifVar04daNoBits0008
        lda     #$0004
        sta     $b0
        lda     #$0010
        sta     $b2
        lda     #.loword(MenuTextPal)
        sta     $c0
        shorta
        lda     #^MenuTextPal
        sta     $c2
        longa
        jsl     LoadPalette
        bra     @skipIfVar04daHasBits0007
@ifVar04daNoBits0008:
        lda     #$0004
        sta     $b0
        lda     #$0010
        sta     $b2
        lda     #.loword(RankingBlinkPal)
        sta     $c0
        shorta
        lda     #^RankingBlinkPal
        sta     $c2
        longa
        jsl     LoadPalette
@skipIfVar04daHasBits0007:
        jmp     @loop
