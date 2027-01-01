; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: score.asm                                                            |
; |                                                                            |
; | description: high score check, score addition, bonus tables                |
; +----------------------------------------------------------------------------+

.segment "system_code"

; ------------------------------------------------------------------------------

; [ ResetSound ]  $85BA4A
; brings slots 0-3 to full volume at once (commands $f0-$f3) and stops slot 0. what command $f4
; does is not known

ResetSound:
        php
        phb
        phk
        plb
        shortai
        lda     #$f4
        sta     $b0
        lda     #$7f
        sta     $b4
        sta     $b6
        jsl     QueueSound
        lda     #$f0
        sta     $b0
        lda     #$01
        sta     $b4
        lda     #$ff
        sta     $b6
        jsl     QueueSound
        lda     #$f1
        sta     $b0
        lda     #$01
        sta     $b4
        lda     #$ff
        sta     $b6
        jsl     QueueSound
        lda     #$f2
        sta     $b0
        lda     #$01
        sta     $b4
        lda     #$ff
        sta     $b6
        jsl     QueueSound
        lda     #$f3
        sta     $b0
        lda     #$01
        sta     $b4
        lda     #$ff
        sta     $b6
        jsl     QueueSound
        stz     $b0
        stz     $b4
        stz     $b6
        jsl     QueueSound
        jsl     QueueSound
        jsl     QueueSound
        jsl     QueueSound
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ UpdateRecords ]  $85BAB7
; at the end of a game: keeps the best result of the mode in the records, and sets its bit
; in wNewRecord. against the computer only the player counts, otherwise both are tried

UpdateRecords:
        php
        phb
        phk
        plb
        longai
        lda     wSurvival
        bne     @ifSurvivalNonZero
        lda     wTwoBoards
        beq     @ifTwoBoardsZero
        lda     wCpuLevel
        ora     wCpuLevel+2
        beq     @ifCpuLevelZero
        jmp     @ifCpuLevelNonZero
@ifCpuLevelZero:
        jmp     @join3
@ifSurvivalNonZero:
        ldy     wPlayer
        lda     wSurvivalScore
        cmp     wBestSurvival
        beq     @ifSurvivalScoreIsVar0b52
        bcs     @join
        jmp     @return
@ifSurvivalScoreIsVar0b52:
        ldy     wPlayer
        lda     wScoreHi,y
        cmp     wBestSurvivalHi
        beq     @ifScoreHiIsVar0b56
        bcs     @join
        jmp     @return
@ifScoreHiIsVar0b56:
        lda     wScoreLo,y
        cmp     wBestSurvivalLo
        beq     @skipIfScoreLoIsVar0b54
        bcs     @join
@skipIfScoreLoIsVar0b54:
        jmp     @return
@join:
        lda     wScoreLo,y
        sta     wBestSurvivalLo
        lda     wScoreHi,y
        sta     wBestSurvivalHi
        lda     wSurvivalScore
        sta     wBestSurvival
        lda     #$0008
        tsb     wNewRecord
        jmp     @return
@ifTwoBoardsZero:
        ldy     wPlayer
        lda     wScoreHi,y
        cmp     wBestScoreHi
        beq     @ifScoreHiIsVar0b44
        bcs     @join2
        jmp     @return
@ifScoreHiIsVar0b44:
        lda     wScoreLo,y
        cmp     wBestScoreLo
        beq     @skipIfScoreLoIsVar0b42
        bcs     @join2
@skipIfScoreLoIsVar0b42:
        jmp     @return
@join2:
        lda     wScoreLo,y
        sta     wBestScoreLo
        lda     wScoreHi,y
        sta     wBestScoreHi
        lda     wStage
        sta     wBestStage
        lda     #$0001
        tsb     wNewRecord
        jmp     @return
@join3:
        lda     wBestVsWins
        sta     $b6
        lda     wBestVsLosses
        sta     $b8
        lda     wBestVsDraws
        sta     $ba
        lda     wTotalWins
        sta     $b0
        lda     wTotalWins+2
        sta     $b2
        lda     wTotalDraws
        sta     $b4
        lda     #$0004
        jsr     UpdateVersusRecord
        lda     $b0
        ldy     $b2
        sta     $b2
        sty     $b0
        lda     #$0004
        jsr     UpdateVersusRecord
        lda     $b6
        sta     wBestVsWins
        lda     $b8
        sta     wBestVsLosses
        lda     $ba
        sta     wBestVsDraws
        jmp     @return
@ifCpuLevelNonZero:
        lda     wBestComWins
        sta     $b6
        lda     wBestComLosses
        sta     $b8
        lda     wBestComDraws
        sta     $ba
        lda     wCpuLevel
        beq     @skipIfCpuLevelZero
        lda     #$0002
@skipIfCpuLevelZero:
        tay
        lda     wTotalWins,y
        sta     $b0
        tya
        eor     #$0002
        tay
        lda     wTotalWins,y
        sta     $b2
        lda     wTotalDraws
        sta     $b4
        lda     #$0002
        jsr     UpdateVersusRecord
        lda     $b6
        sta     wBestComWins
        lda     $b8
        sta     wBestComLosses
        lda     $ba
        sta     wBestComDraws
@return:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ UpdateVersusRecord ]  $85BBDD
; keeps result $b0-$b5 (wins, losses, draws) in $b6-$bb if it is better: more wins, or as
; many in fewer games. A is the bit for wNewRecord

UpdateVersusRecord:
        pha
        lda     $b0
        cmp     $b6
        bcc     @return
        bne     @join
        clc
        lda     $b8
        adc     $ba
        sta     $bc
        clc
        lda     $b2
        adc     $b4
        cmp     $bc
        bcc     @join
        bra     @return
@join:
        lda     $b0
        sta     $b6
        lda     $b2
        sta     $b8
        lda     $b4
        sta     $ba
        lda     $01,s
        tsb     wNewRecord
@return:
        pla
        rts

; ------------------------------------------------------------------------------

; [ AddScore ]  $85BC0B
; BCD, capped

AddScore:
        phy
        php
        phb
        phk
        plb
        longai
        ldy     wTwoBoards
        bne     @return
        ldy     wPlayer
        sed
        clc
        lda     $08,s
        adc     wScoreLo,y
        sta     wScoreLo,y
        lda     $0a,s
        adc     wScoreHi,y
        sta     wScoreHi,y
        bcc     @return
        lda     #$9990
        sta     wScoreLo,y
        lda     #$9999
        sta     wScoreHi,y
@return:
        plb
        plp
        ply
        rtl

; ------------------------------------------------------------------------------

; [ ToBcd ]  $85BC3E
; turns the 32-bit number on the stack (pushed high word first) into BCD, in place

ToBcd:
        phy
        php
        phb
        phk
        plb
        longai
        lda     #$0000
        pha
        pha
        ldy     #$0070
@loop:
        sec
        lda     $0c,s
        sbc     .loword(BcdTbl+4),y
        sta     $0c,s
        lda     $0e,s
        sbc     .loword(BcdTbl+6),y
        sta     $0e,s
        bcc     @ifTmp0ECarryClear
        clc
        lda     $01,s
        adc     .loword(BcdTbl),y
        sta     $01,s
        lda     $03,s
        adc     .loword(BcdTbl+2),y
        sta     $03,s
        bra     @loop
@ifTmp0ECarryClear:
        lda     $0c,s
        adc     .loword(BcdTbl+4),y
        sta     $0c,s
        lda     $0e,s
        adc     .loword(BcdTbl+6),y
        sta     $0e,s
        tya
        sec
        sbc     #$0008
        tay
        bpl     @loop
        clc
        lda     $01,s
        adc     $0c,s
        sta     $0c,s
        lda     $03,s
        adc     $0e,s
        sta     $0e,s
        pla
        pla
        plb
        plp
        ply
        rtl

; ------------------------------------------------------------------------------

; $85BC98-$85BD0F (120 bytes)

; 5, 10, 50, 100 ... 50000000: in BCD, then the number itself
BcdTbl:
        .incbin "assets/data/bank_85/85bc98.bin", $0000, $0002
        .incbin "assets/data/bank_85/85bc98.bin", $0002, $0002
        .incbin "assets/data/bank_85/85bc98.bin", $0004, $0002
        .incbin "assets/data/bank_85/85bc98.bin", $0006

; ------------------------------------------------------------------------------

; [ AddPopScore ]  $85BD10
; points for A bubbles popped at once: 30 for 3, double for each one more up to 9, and from 10
; on 380 for each bubble. one board only, like all points

AddPopScore:
        phx
        phy
        php
        phb
        phk
        plb
        longai
        ldy     wTwoBoards
        bne     @return
        ldy     wPlayer
        cmp     #$000a
        bcs     @loop
        asl     a
        tax
        sed
        clc
        lda     .loword(PopScoreTbl),x
        adc     wScoreLo,y
        sta     wScoreLo,y
        lda     #$0000
        adc     wScoreHi,y
        sta     wScoreHi,y
        bcc     @return
        lda     #$9990
        sta     wScoreLo,y
        lda     #$9999
        sta     wScoreHi,y
@return:
        plb
        plp
        ply
        plx
        rtl
@loop:
        sec
        sbc     #$000a
        bcc     @ifACarryClear
        pha
        sed
        clc
        lda     #$3800
        adc     wScoreLo,y
        sta     wScoreLo,y
        lda     #$0000
        adc     wScoreHi,y
        sta     wScoreHi,y
        cld
        bcc     @skipIfACarryClear
        lda     #$9990
        sta     wScoreLo,y
        lda     #$9999
        sta     wScoreHi,y
@skipIfACarryClear:
        pla
        bra     @loop
@ifACarryClear:
        adc     #$000a
@loop2:
        dec     a
        bmi     @return
        pha
        sed
        clc
        lda     #$0380
        adc     wScoreLo,y
        sta     wScoreLo,y
        lda     #$0000
        adc     wScoreHi,y
        sta     wScoreHi,y
        cld
        bcc     @skipIfACarryClear2
        lda     #$9990
        sta     wScoreLo,y
        lda     #$9999
        sta     wScoreHi,y
@skipIfACarryClear2:
        pla
        bra     @loop2

; ------------------------------------------------------------------------------

; $85BDA8-$85BDBB (20 bytes)

PopScoreTbl:
        .incbin "assets/data/bank_85/85bda8.bin"

; ------------------------------------------------------------------------------

; [ AddFallScore ]  $85BDBC
; points for A bubbles that fell: 20 for 1, double for each one more up to 17 (1310720)

AddFallScore:
        phx
        phy
        php
        phb
        phk
        plb
        longai
        ldy     wTwoBoards
        bne     @return
        ldy     wPlayer
        cmp     #$0011
        bcc     @skipIfPlayerBelow17
        lda     #$0011
@skipIfPlayerBelow17:
        asl     a
        asl     a
        tax
        sed
        clc
        lda     .loword(FallScoreTbl+2),x
        adc     wScoreLo,y
        sta     wScoreLo,y
        lda     .loword(FallScoreTbl),x
        adc     wScoreHi,y
        sta     wScoreHi,y
        bcc     @return
        lda     #$9990
        sta     wScoreLo,y
        lda     #$9999
        sta     wScoreHi,y
@return:
        plb
        plp
        ply
        plx
        rtl

; ------------------------------------------------------------------------------

; $85BDFE-$85BE45 (72 bytes)

FallScoreTbl:
        .incbin "assets/data/bank_85/85bdfe.bin", $0000, $0002
        .incbin "assets/data/bank_85/85bdfe.bin", $0002

; ------------------------------------------------------------------------------

; [ GetTimeBonus ]  $85BE46
; bonus for a round of A seconds, in $b0 and $b2 (BCD)

GetTimeBonus:
        phy
        php
        phb
        phk
        plb
        longai
        ldy     #$0000
        sec
        sbc     #$0001
        bcc     @skipIfACarryClear
@loop:
        sec
        sbc     #$000a
        bcc     @skipIfACarryClear
        iny
        iny
        iny
        iny
        cpy     #$0030
        bne     @loop
@skipIfACarryClear:
        lda     .loword(TimeBonusTbl),y
        sta     $b2
        lda     .loword(TimeBonusTbl+2),y
        sta     $b0
        plb
        plp
        ply
        rtl

; ------------------------------------------------------------------------------

; $85BE73-$85BEE8 (118 bytes)

; high and low word (BCD): 30000 up to 10 seconds, 20000 up to 20, 12000, 8000, 5000, 5000,
; 3000, 3000, 2000, 2000, 1000, 1000 up to 120, and 500
TimeBonusTbl:
        .incbin "assets/data/bank_85/85be73.bin", $0000, $0002
        .incbin "assets/data/bank_85/85be73.bin", $0002, $0032
; per opponent: compressed art, palette
CharArtTbl:
        .faraddr OppArt00, OppPal00   ; 0
        .faraddr OppArt01, OppPal01   ; 1
        .faraddr OppArt02, OppPal02   ; 2
        .faraddr OppArt03, OppPal03   ; 3
        .faraddr OppArt04, OppPal04   ; 4
        .faraddr OppArt05, OppPal05   ; 5
        .faraddr OppArt06, OppPal06   ; 6
        .faraddr OppArt07, OppPal07   ; 7
        .faraddr OppArt08, OppPal08   ; 8
        .faraddr OppArt09, OppPal09   ; 9
        .faraddr OppArt10, OppPal10   ; 10
