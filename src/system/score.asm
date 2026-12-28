; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: score.asm                                                            |
; |                                                                            |
; | description: high score check, score addition, bonus tables                |
; +----------------------------------------------------------------------------+

.segment "system_code"

; ------------------------------------------------------------------------------

; [ L_85BA4A ]  $85BA4A

L_85BA4A:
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

; [ L_85BAB7 ]  $85BAB7

L_85BAB7:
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
        cmp     $0b52
        beq     @ifSurvivalScoreIsVar0b52
        bcs     @join
        jmp     @return
@ifSurvivalScoreIsVar0b52:
        ldy     wPlayer
        lda     wScoreHi,y
        cmp     $0b56
        beq     @ifScoreHiIsVar0b56
        bcs     @join
        jmp     @return
@ifScoreHiIsVar0b56:
        lda     wScoreLo,y
        cmp     $0b54
        beq     @skipIfScoreLoIsVar0b54
        bcs     @join
@skipIfScoreLoIsVar0b54:
        jmp     @return
@join:
        lda     wScoreLo,y
        sta     $0b54
        lda     wScoreHi,y
        sta     $0b56
        lda     wSurvivalScore
        sta     $0b52
        lda     #$0008
        tsb     $0b58
        jmp     @return
@ifTwoBoardsZero:
        ldy     wPlayer
        lda     wScoreHi,y
        cmp     $0b44
        beq     @ifScoreHiIsVar0b44
        bcs     @join2
        jmp     @return
@ifScoreHiIsVar0b44:
        lda     wScoreLo,y
        cmp     $0b42
        beq     @skipIfScoreLoIsVar0b42
        bcs     @join2
@skipIfScoreLoIsVar0b42:
        jmp     @return
@join2:
        lda     wScoreLo,y
        sta     $0b42
        lda     wScoreHi,y
        sta     $0b44
        lda     wStage
        sta     $0b40
        lda     #$0001
        tsb     $0b58
        jmp     @return
@join3:
        lda     $0b4c
        sta     $b6
        lda     $0b4e
        sta     $b8
        lda     $0b50
        sta     $ba
        lda     wTotalWins
        sta     $b0
        lda     wTotalWins+2
        sta     $b2
        lda     $096c
        sta     $b4
        lda     #$0004
        jsr     L_85BBDD
        lda     $b0
        ldy     $b2
        sta     $b2
        sty     $b0
        lda     #$0004
        jsr     L_85BBDD
        lda     $b6
        sta     $0b4c
        lda     $b8
        sta     $0b4e
        lda     $ba
        sta     $0b50
        jmp     @return
@ifCpuLevelNonZero:
        lda     $0b46
        sta     $b6
        lda     $0b48
        sta     $b8
        lda     $0b4a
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
        lda     $096c
        sta     $b4
        lda     #$0002
        jsr     L_85BBDD
        lda     $b6
        sta     $0b46
        lda     $b8
        sta     $0b48
        lda     $ba
        sta     $0b4a
@return:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_85BBDD ]  $85BBDD

L_85BBDD:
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
        tsb     $0b58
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

; [ L_85BC3E ]  $85BC3E

L_85BC3E:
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
        sbc     .loword(D_85BC9C),y
        sta     $0c,s
        lda     $0e,s
        sbc     .loword(D_85BC9E),y
        sta     $0e,s
        bcc     @ifTmp0ECarryClear
        clc
        lda     $01,s
        adc     .loword(D_85BC98),y
        sta     $01,s
        lda     $03,s
        adc     .loword(D_85BC9A),y
        sta     $03,s
        bra     @loop
@ifTmp0ECarryClear:
        lda     $0c,s
        adc     .loword(D_85BC9C),y
        sta     $0c,s
        lda     $0e,s
        adc     .loword(D_85BC9E),y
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

D_85BC98:
        .incbin "assets/data/bank_85/85bc98.bin", $0000, $0002
D_85BC9A:
        .incbin "assets/data/bank_85/85bc98.bin", $0002, $0002
D_85BC9C:
        .incbin "assets/data/bank_85/85bc98.bin", $0004, $0002
D_85BC9E:
        .incbin "assets/data/bank_85/85bc98.bin", $0006

; ------------------------------------------------------------------------------

; [ L_85BD10 ]  $85BD10

L_85BD10:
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

; [ L_85BDBC ]  $85BDBC

L_85BDBC:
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
        lda     .loword(D_85BE00),x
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
D_85BE00:
        .incbin "assets/data/bank_85/85bdfe.bin", $0002

; ------------------------------------------------------------------------------

; [ L_85BE46 ]  $85BE46

L_85BE46:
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
        lda     .loword(D_85BE73),y
        sta     $b2
        lda     .loword(D_85BE75),y
        sta     $b0
        plb
        plp
        ply
        rtl

; ------------------------------------------------------------------------------

; $85BE73-$85BEE8 (118 bytes)

D_85BE73:
        .incbin "assets/data/bank_85/85be73.bin", $0000, $0002
D_85BE75:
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
