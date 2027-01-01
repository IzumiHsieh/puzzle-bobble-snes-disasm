; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: vs_menu.asm                                                          |
; |                                                                            |
; | description: VS. screen before a match, and the result after it            |
; +----------------------------------------------------------------------------+

.segment "menu_code"

; ------------------------------------------------------------------------------

; [ DrawVersusPortraits ]  $8FE38E
; draws both characters, normal or beaten

DrawVersusPortraits:
.a16
        lda     $04d2
        eor     #$ffff
        and     wCpuLevel
        sta     $be
        beq     @skipIfVar04d2NoMaskCpuLevel
        inc     $be
@skipIfVar04d2NoMaskCpuLevel:
        lda     $04d4
        eor     #$ffff
        and     wCpuLevel+2
        inc     a
        sta     $bc
        lda     $be
        sta     $b0
        asl     a
        clc
        adc     $04e0
        asl     a
        tax
        lda     f:VersusExpressions,x
        sta     $b2
        lda     $051a
        asl     a
        sta     $b4
        jsr     DrawPortrait
        lda     $bc
        sta     $b0
        asl     a
        clc
        adc     $04e4
        asl     a
        tax
        lda     f:VersusExpressions,x
        sta     $b2
        lda     $051a
        asl     a
        inc     a
        sta     $b4
        jsr     DrawPortrait
        rts

; ------------------------------------------------------------------------------

; [ DrawVersusNames ]  $8FE3DF
; draws the names below them, in the match against the computer

DrawVersusNames:
        lda     wCpuLevel
        ora     wCpuLevel+2
        cmp     #$000b
        beq     @return
        lda     $04de
        and     $04d2
        sta     $b0
        lda     $04e2
        and     $04d4
        ora     $b0
        beq     @skipIfVar04e2Zero
        lda     $04e6
        cmp     #$0002
        bcs     @return
@skipIfVar04e2Zero:
        lda     $051a
        bne     @return
        clc
        adc     #$0006
        sta     $b0
        stz     $b2
        lda     $be
        sta     $b6
        lda     $04e6
        beq     @join
        cmp     #$0004
        beq     @join
        lda     #$0000
        bra     @join2
@join:
        lda     #$2000
@join2:
        sta     $b4
        jsr     DrawMessage
        lda     $051a
        clc
        adc     #$0006
        sta     $b0
        lda     #$0001
        sta     $b2
        lda     $bc
        sta     $b6
        lda     $04e6
        beq     @join3
        cmp     #$0004
        beq     @join3
        lda     #$0000
        bra     @join4
@join3:
        lda     #$2000
@join4:
        sta     $b4
        jsr     DrawMessage
@return:
        rts

; ------------------------------------------------------------------------------

; [ DrawVersusResult ]  $8FE456
; draws wins, losses, draws and win rate (rounded) of two human players

DrawVersusResult:
        stz     $04ea
        stz     $04ec
        lda     wTotalWins
        sta     $b0
        jsl     BcdToBin
        lda     $b2
        sta     $051c
        lda     wTotalWins+2
        sta     $b0
        jsl     BcdToBin
        lda     $b2
        sta     $051e
        lda     $051c
        sta     $b0
        lda     $051e
        sta     $b2
        lda     wTotalDraws
        sta     $b4
        jsl     CalcPercent
        lda     $b2
        cmp     #$0032
        bcc     @skipIfTmpB2Below50
        inc     $b0
@skipIfTmpB2Below50:
        jsl     BinToBcd
        lda     $b2
        sta     $04ea
        lda     $051e
        sta     $b0
        lda     $051c
        sta     $b2
        lda     wTotalDraws
        sta     $b4
        jsl     CalcPercent
        lda     $b2
        cmp     #$0032
        bcc     @skipIfTmpB2Below502
        inc     $b0
@skipIfTmpB2Below502:
        jsl     BinToBcd
        lda     $b2
        sta     $04ec
        lda     wTotalDraws
        sta     $b0
        jsl     BinToBcd
        lda     $b2
        sta     $04ee
        lda     $04ea
        sta     $b0
        lda     #$0002
        sta     $b2
        lda     #$2000
        sta     $b4
        lda     #$ffff
        sta     $b6
        lda     #$048c
        sta     $c0
        jsr     DrawNumber
        lda     $04ec
        sta     $b0
        lda     #$0002
        sta     $b2
        lda     #$2000
        sta     $b4
        lda     #$ffff
        sta     $b6
        lda     #$04ac
        sta     $c0
        jsr     DrawNumber
        lda     wTotalWins
        sta     $b0
        lda     #$0001
        sta     $b2
        lda     #$2000
        sta     $b4
        lda     #$0000
        sta     $b6
        lda     #$03c4
        sta     $c0
        jsr     DrawNumber
        lda     wTotalWins+2
        sta     $b0
        lda     #$0001
        sta     $b2
        lda     #$2000
        sta     $b4
        lda     #$0000
        sta     $b6
        lda     #$03cc
        sta     $c0
        jsr     DrawNumber
        lda     $04ee
        sta     $b0
        lda     #$0001
        sta     $b2
        lda     #$2000
        sta     $b4
        lda     #$0000
        sta     $b6
        lda     #$03d4
        sta     $c0
        jsr     DrawNumber
        lda     wTotalWins+2
        sta     $b0
        lda     #$0001
        sta     $b2
        lda     #$2000
        sta     $b4
        lda     #$0000
        sta     $b6
        lda     #$03e4
        sta     $c0
        jsr     DrawNumber
        lda     wTotalWins
        sta     $b0
        lda     #$0001
        sta     $b2
        lda     #$2000
        sta     $b4
        lda     #$0000
        sta     $b6
        lda     #$03ec
        sta     $c0
        jsr     DrawNumber
        lda     $04ee
        sta     $b0
        lda     #$0001
        sta     $b2
        lda     #$2000
        sta     $b4
        lda     #$0000
        sta     $b6
        lda     #$03f4
        sta     $c0
        jsr     DrawNumber
        rts

; ------------------------------------------------------------------------------

; [ DrawVersusChoice ]  $8FE5B1
; draws the portraits and the box at the choice: start or quit. only for two human players

DrawVersusChoice:
.i16
        lda     $051a
        beq     @return
        ldx     #$0000
        lda     #$0010
@loop:
        sta     $7fb000,x
        inx
        inx
        cpx     #$0800
        bne     @loop
        lda     $04da
        asl     a
        tax
        lda     f:VersusChoiceBoxPos,x
        sta     $c0
        lda     #$0004
        sta     $b0
        lda     #$2010
        sta     $b4
        jsr     DrawMenuBox
        jsr     DrawVersusPortraits
@return:
        rts

; ------------------------------------------------------------------------------

; [ MoveCurtain ]  $8FE5E3
; moves the curtain that hides the change to the next opponent. $04e6 is the step:
; 0 show the result, 1 the curtain falls, 2 it is closed: next opponent, 3 it rises,
; 4 show the next match, 5 leave

MoveCurtain:
        lda     $04e6
        beq     @return
        cmp     #$0002
        beq     @ifAIs2
        cmp     #$0004
        beq     @return
        cmp     #$0001
        beq     @ifAIs1
        inc     wBG1VOFS
        inc     wBG1VOFS
        bra     @join
@ifAIs1:
        dec     wBG1VOFS
        dec     wBG1VOFS
@join:
        lda     wBG1VOFS
        and     #$01ff
        beq     @skipIfVar0362NoBits01FF
        cmp     #$0121
        bcs     @return
@skipIfVar0362NoBits01FF:
        inc     $04e6
        lda     #$001e
        sta     $04d8
@return:
        rts
@ifAIs2:
        dec     $04d8
        bne     @return2
        stz     $04e0
        stz     $04e4
        lda     $04de
        and     $04d2
        sta     $b0
        lda     $04e2
        and     $04d4
        ora     $b0
        bne     @join2
        lda     $04d2
        inc     a
        clc
        adc     wCpuLevel
        sta     wCpuLevel
        lda     $04d4
        inc     a
        clc
        adc     wCpuLevel+2
        sta     wCpuLevel+2
        ora     wCpuLevel
        cmp     #$000b
        beq     @join2
        jsr     DrawVersusPortraits
        inc     $04e6
@return2:
        rts
@join2:
        lda     #$0004
        sta     $04e6
        lda     #$0020
        sta     $04d6
        rts

; ------------------------------------------------------------------------------

; [ LeaveVersusScreen ]  $8FE66B
; fades out, and goes on to the handicap screen, the continue screen, the versus ending
; (after the last opponent, wCpuLevel = 11) or the ranking

LeaveVersusScreen:
        lda     wCpuLevel
        ora     wCpuLevel+2
        ora     $04de
        ora     $04e2
        bne     @ifCpuLevelNonZero
        jmp     @join2
@ifCpuLevelNonZero:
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
        lda     wCpuLevel
        ora     wCpuLevel+2
        bne     @skipIfCpuLevelNonZero
        lda     #$0000
        sta     $b6
        stz     $b4
        stz     $b0
        jsl     QueueSound
@skipIfCpuLevelNonZero:
        stz     wSendBg2Map
        stz     wSendBg3Map
        lda     $04de
        and     $04d2
        sta     $b0
        lda     $04e2
        and     $04d4
        ora     $b0
        bne     @join
        lda     $051a
        bne     @join
        lda     $04e6
        cmp     #$0003
        bcs     @join
        lda     $04d2
        inc     a
        clc
        adc     wCpuLevel
        sta     wCpuLevel
        lda     $04d4
        inc     a
        clc
        adc     wCpuLevel+2
        sta     wCpuLevel+2
@join:
        lda     wCpuLevel
        ora     wCpuLevel+2
        sta     $b0
        cmp     #$000b
        beq     @ifCpuLevelIs11
        lda     $051a
        bne     @join2
        lda     $04d2
        and     $04de
        sta     $b0
        lda     $04d4
        and     $04e2
        ora     $b0
        sta     $b0
        bra     @ifCpuLevelIs11
@join2:
        lda     $04da
        sta     $b0
        bne     @skipIfVar04daNonZero
        jsr     HandicapScreen
        stz     wINIDISP
        stz     $b0
        bra     @return
@ifCpuLevelIs11:
        lda     $b0
        beq     @return
        lda     $04de
        and     $04d2
        sta     $b0
        lda     $04e2
        and     $04d4
        ora     $b0
        beq     @ifVar04e2Zero
        lda     #$0001
        sta     $b0
        lda     $04d4
        sta     $b2
        jsl     ContinueScreen
        lda     $b0
        bne     @return
        lda     $04d4
        sta     $b2
        stz     $b4
        stz     $b6
        jsl     VersusScreen
        stz     $b0
        bra     @return
@ifVar04e2Zero:
        jsl     VersusEnding
@skipIfVar04daNonZero:
        lda     #$0024
        sta     $b6
        stz     $b4
        stz     $b0
        jsl     QueueSound
        jsl     RankingScreen
        stz     $b0
        dec     $b0
@return:
        rtl

; ------------------------------------------------------------------------------

; [ VersusScreen ]  $8FE770
; the VS. screen before a match, and the result after it. $b4 = 1 if player 1 lost, $b6 = 1
; if player 2 lost, both 0 before the first match. $b2 is not 0 if joypad 2 plays against
; the computer. returns $b0 = 0 for another match, $ffff for the end

VersusScreen:
        lda     #$ffff
        sta     $04d2
        sta     $04d4
        lda     wCpuLevel
        ora     wCpuLevel+2
        beq     @skipIfCpuLevelZero
        lda     #$ffff
@skipIfCpuLevelZero:
        inc     a
        sta     $051a
        bne     @skipIfCountNonZero
        lda     $b2
        sta     $04d4
        eor     #$ffff
        sta     $04d2
@skipIfCountNonZero:
        lda     $b4
        sta     $04de
        sta     $04e0
        lda     $b6
        sta     $04e2
        sta     $04e4
        lda     $051a
        bne     @join
        lda     $b4
        eor     $b6
        bne     @join
        lda     $04d4
        beq     @ifVar04d4Zero
        stz     $04e0
        bra     @join
@ifVar04d4Zero:
        stz     $04e4
@join:
        stz     $04e6
        lda     $b4
        ora     $b6
        bne     @skipIfTmpB4NonZero
        inc     $04e6
        inc     $04e6
        inc     $04e6
        inc     $04e6
@skipIfTmpB4NonZero:
        jsr     LoadMenuScreen
        shorta
        lda     #$52
        sta     hBG1SC
        longa
        lda     #.loword(Gfx_8EA253)
        sta     $c0
        stz     $c4
        lda     #$0075
        sta     $b0
        shorta
        lda     #^Gfx_8EA253
        sta     $c2
        lda     #$7f
        sta     $c6
        longa
        jsl     DecompressGfx
        lda     #$0ea0
        sta     $b0
        lda     #$0000
        sta     $c0
        lda     #$3df0
        sta     $c4
        shorta
        lda     #$7f
        sta     $c2
        longa
        jsl     CopyToVram
        lda     #$0010
        sta     $b0
        lda     #$00a0
        sta     $b2
        lda     #.loword(CurtainPal)
        sta     $c0
        shorta
        lda     #^CurtainPal
        sta     $c2
        longa
        jsl     LoadPalette
        lda     #.loword(Gfx_8DF323)
        sta     $c0
        stz     $c4
        lda     #$0020
        sta     $b0
        shorta
        lda     #^Gfx_8DF323
        sta     $c2
        lda     #$7f
        sta     $c6
        longa
        jsl     DecompressGfx
        lda     #$0400
        sta     $b0
        lda     #$0000
        sta     $c0
        lda     #$6000
        sta     $c4
        shorta
        lda     #$7f
        sta     $c2
        longa
        jsl     CopyToVram
        lda     #$0010
        sta     $b0
        lda     #$0140
        sta     $b2
        lda     #.loword(VersusLetteringPal)
        sta     $c0
        shorta
        lda     #^VersusLetteringPal
        sta     $c2
        longa
        jsl     LoadPalette
        lda     #$2400
        sta     wOamBuf+$22
        lda     #$2402
        sta     wOamBuf+$26
        lda     #$2404
        sta     wOamBuf+$2a
        lda     $051a
        bne     @ifVar051aNonZero
        lda     #$7070
        sta     wOamBuf+$20
        lda     #$7080
        sta     wOamBuf+$24
        lda     #$7090
        sta     wOamBuf+$28
        bra     @join2
@ifVar051aNonZero:
        lda     #$5070
        sta     wOamBuf+$20
        lda     #$5080
        sta     wOamBuf+$24
        lda     #$5090
        sta     wOamBuf+$28
@join2:
        stz     $04f0
        lda     #$0008
        sta     $04ec
        lda     #$0008
        sta     $04ee
@countLoop:
        lda     #$0004
        sta     $b0
        sta     $b2
        lda     #$0810
        sta     $b4
        stz     $b6
        lda     $04f0
        sta     $c4
        lda     #.loword(MenuPatternMap)
        sta     $c0
        lda     #^MenuPatternMap
        sta     $c2
        jsl     CopyTileRectBg2
        lda     $04f0
        clc
        adc     #$0008
        sta     $04f0
        dec     $04ec
        bne     @countLoop
        lda     $04f0
        clc
        adc     #$00c0
        sta     $04f0
        lda     #$0008
        sta     $04ec
        dec     $04ee
        bne     @countLoop
        shorta
        lda     #$80
        sta     hVMAIN
        longa
        lda     #$5000
        sta     hVMADDL
        ldx     #$0000
        ldy     #$0000
@loop:
        lda     #$0010
        sta     hVMDATAL
        inx
        iny
        iny
        cpx     #$0400
        bne     @loop
        lda     #$0020
        sta     $b0
        lda     #$001c
        sta     $b2
        lda     #$3410
        sta     $b4
        lda     #$0000
        sta     $b6
        lda     #.loword(CurtainMap)
        sta     $c0
        shorta
        lda     #^CurtainMap
        sta     $c2
        longa
        lda     #$5480
        sta     $c4
        jsl     CopyTileRectVram
        lda     $04de
        ora     $04e2
        bne     @skipIfVar04deNonZero
        lda     #$0026
        sta     $b6
        stz     $b4
        stz     $b0
        jsl     QueueSound
@skipIfVar04deNonZero:
        stz     $04d6
        stz     $04da
        lda     $051a
        beq     @skipIfVar051aZero
        jsr     DrawMenuBackground
        lda     $04de
        ora     $04e2
        bne     @ifVar04deNonZero
        jmp     LeaveVersusScreen
@ifVar04deNonZero:
        ldx     #$0000
@loop2:
        lda     #$0007
        sta     $b0
        txa
        sta     $b2
        lda     #$2000
        sta     $b4
        stz     $b6
        phx
        jsr     DrawMessage
        plx
        inx
        cpx     #$0006
        bne     @loop2
        stz     $04e0
        stz     $04e4
        lda     $04de
        sta     $04e0
        lda     $04e2
        sta     $04e4
        cmp     $04de
        beq     @ifVar04e2IsVar04de
        bra     @skipIfVar04e2IsNotVar04de
@ifVar04e2IsVar04de:
        stz     $04e0
        stz     $04e4
@skipIfVar04e2IsNotVar04de:
        jsr     DrawVersusResult
@skipIfVar051aZero:
        jsl     WaitFrame
        jsr     DrawVersusPortraits
        lda     #$000f
        sta     wINIDISP
        jmp     @skipIfJoy2PressNoBits9080
@loop3:
        jsl     WaitFrame
        lda     wJoy1Press
        and     $04d2
        and     #$9080
        bne     @skipIfJoy1PressHasBits9080
        lda     wJoy2Press
        and     $04d4
        and     #$9080
        beq     @skipIfJoy2PressNoBits9080
@skipIfJoy1PressHasBits9080:
        lda     $051a
        bne     @loop4
        lda     $04e6
        cmp     #$0003
        bcc     @ifVar04e6Below3
@loop4:
        jmp     LeaveVersusScreen
@ifVar04e6Below3:
        lda     #$000c
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        ldx     #$001e
@countLoop2:
        jsl     WaitFrame
        dex
        bne     @countLoop2
        stz     $04e0
        stz     $04e4
        lda     $04de
        and     $04d2
        sta     $b0
        lda     $04e2
        and     $04d4
        ora     $b0
        bne     @loop4
        lda     #$0003
        sta     $04e6
        stz     $04d6
        lda     $04d2
        inc     a
        clc
        adc     wCpuLevel
        sta     wCpuLevel
        lda     $04d4
        inc     a
        clc
        adc     wCpuLevel+2
        sta     wCpuLevel+2
        ora     wCpuLevel
        cmp     #$000b
        beq     @loop4
        jsr     DrawVersusPortraits
@skipIfJoy2PressNoBits9080:
        lda     $04e6
        cmp     #$0001
        beq     @join3
        cmp     #$0003
        beq     @join3
        lda     $051a
        bne     @join3
        inc     $04d6
        lda     $04d6
        cmp     #$005a
        bne     @join3
        stz     $04d6
        inc     $04e6
        lda     $04e6
        cmp     #$0005
        bne     @join3
        jmp     LeaveVersusScreen
@join3:
        lda     $051a
        bne     @ifVar051aNonZero2
        jmp     @join4
@ifVar051aNonZero2:
        lda     wJoy1Press
        and     $04d2
        sta     $04e8
        lda     wJoy2Press
        and     $04d4
        ora     $04e8
        and     #$0300
        sta     $04e8
        bne     @ifJoy2PressHasBits0300
        jmp     @join4
@ifJoy2PressHasBits0300:
        lda     #$000b
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        lda     $04da
        inc     a
        and     #$0001
        sta     $04da
@join4:
        jsr     DrawVersusChoice
        jsr     MoveCurtain
        jsr     DrawVersusNames
        jmp     @loop3

; ------------------------------------------------------------------------------

; $8FEADC-$8FEB0F (52 bytes)

; not used: a copy of VersusExpressions and VersusChoiceBoxPos
UnusedVersusExpressions:
        .incbin "assets/data/bank_8f/8feadc.bin"
