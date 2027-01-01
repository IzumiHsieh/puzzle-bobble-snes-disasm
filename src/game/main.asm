; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: main.asm                                                             |
; |                                                                            |
; | description: boot loop, attract demos, mode select and dispatch            |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; [ GameTask ]  $808000
; the one task that Init starts. it goes on with AttractStart

GameTask:
        jsl     CheckCopier

; ------------------------------------------------------------------------------

; [ AttractStart ]  $808004
; shows the logo and starts the attract loop. the game comes back here after a game over

AttractStart:
        longai
        lda     #$0001
        stz     wSendSign
        stz     wSendBg2Map
        sta     wSendBg3Map
        sta     wSendPalette
        jsl     LogoScreen

; attract loop: title, tutorial, one of four demos in turn, ranking, and again.
; Start returns to the title. $b0 = 0 after the title if nobody pressed Start
AttractLoop:
        jsl     TitleScreen
        lda     $b0
        beq     @startTutorial
        jmp     @playerStart
@startTutorial:
        lda     #$0001
        sta     wDemoMode
        stz     wSurvival
        stz     wSendBg3Map
        stz     wP2UsesPad1
        stz     wPlayer
        stz     wTwoBoards
        stz     wCpuLevel
        stz     wCpuLevel+2
        stz     wCpuChar
        stz     wCpuChar+2
        lda     #$0001
        sta     wRound
        sta     wRound+2
        sta     wStage
        lda     #$ffff                  ; no time limit: it ends by losing
        sta     wDemoTimer
        jsl     PlayGame
        lda     wStartHeld
        beq     @pickDemo
        jmp     @backToTitle
@pickDemo:
        lda     wAttractStep
        inc     a
        sta     wAttractStep
        dec     a
        and     #$0003
        beq     @toVersus
        dec     a
        beq     @toRound19
        dec     a
        beq     @toRound17
        jmp     @toRound12
@toVersus:
        jmp     @demoVersus
@toRound19:
        jmp     @demoRound19
@toRound17:
        jmp     @demoRound17
@toRound12:
        jmp     @demoRound12
@demoVersus:
        lda     #$0002
        sta     wDemoMode
        stz     wSurvival
        stz     wSendBg3Map
        stz     wP2UsesPad1
        stz     wPlayer
        lda     #$0002
        sta     wTwoBoards
        stz     wCpuLevel
        stz     wCpuLevel+2
        stz     wCpuChar
        stz     wCpuChar+2
        lda     #$0001
        sta     wRound
        sta     wRound+2
        sta     wStage
        lda     #$04b0                  ; 1200 frames
        sta     wDemoTimer
        jsl     PlayGame
        lda     wStartHeld
        lda     wStartHeld
        beq     @versusDone
        jmp     @backToTitle
@versusDone:
        jmp     @showRanking
@demoRound19:
        lda     #$0003
        sta     wDemoMode
        stz     wSurvival
        stz     wSendBg3Map
        stz     wP2UsesPad1
        stz     wPlayer
        stz     wTwoBoards
        stz     wCpuLevel
        stz     wCpuLevel+2
        stz     wCpuChar
        stz     wCpuChar+2
        lda     #$0013
        sta     wRound
        sta     wRound+2
        sta     wStage
        lda     #$0384
        sta     wDemoTimer
        jsl     PlayGame
        lda     wStartHeld
        beq     @round19Done
        jmp     @backToTitle
@round19Done:
        jmp     @showRanking
@demoRound17:
        lda     #$0004
        sta     wDemoMode
        stz     wSurvival
        stz     wSendBg3Map
        stz     wP2UsesPad1
        stz     wPlayer
        stz     wTwoBoards
        stz     wCpuLevel
        stz     wCpuLevel+2
        stz     wCpuChar
        stz     wCpuChar+2
        lda     #$0011
        sta     wRound
        sta     wRound+2
        sta     wStage
        lda     #$0384
        sta     wDemoTimer
        jsl     PlayGame
        lda     wStartHeld
        lda     wStartHeld
        beq     @round17Done
        jmp     @backToTitle
@round17Done:
        jmp     @showRanking
@demoRound12:
        lda     #$0005
        sta     wDemoMode
        stz     wSurvival
        stz     wSendBg3Map
        stz     wP2UsesPad1
        stz     wPlayer
        stz     wTwoBoards
        stz     wCpuLevel
        stz     wCpuLevel+2
        stz     wCpuChar
        stz     wCpuChar+2
        lda     #$000c
        sta     wRound
        sta     wRound+2
        sta     wStage
        lda     #$0384
        sta     wDemoTimer
        jsl     PlayGame
        lda     wStartHeld
        lda     wStartHeld
        beq     @showRanking
        jmp     @backToTitle
@showRanking:
        jsl     RankingScreen
        lda     $b0
        bne     @backToTitle
        jmp     AttractStart
@backToTitle:
        lda     #$0000
        sta     $b6
        stz     $b4
        stz     $b0
        jsl     QueueSound
        lda     #$ffff
        sta     $b0
        jmp     AttractLoop
@playerStart:
        stz     wDemoMode
        stz     $b4
        jsl     ModeMenu
        lda     #$0004
        sta     wSurvivalDropShots
        stz     wSurvival
        lda     $b4
        bne     @skipIfTmpB4NonZero
        inc     a
@skipIfTmpB4NonZero:
        sta     wRound
        sta     wRound+2
        sta     wStage
        lda     $b0
        pha
        lda     $b2
        pha
        lda     #$0080
        sta     wINIDISP
        jsl     WaitFrame
        jsl     SetupScreen
        lda     #$0000
        sta     $b0
        jsl     ClearScreen
        pla
        sta     $b2
        pla
        sta     $b0

; ------------------------------------------------------------------------------

; [ ModeDispatch ]  $8081F9
; $B0: 0 one player, 1 two-sided match, 2 survival
; $B2: nonzero if controller 2 confirmed the mode (ModeMenu). In 1-player and
; survival modes (wTwoBoards stays 0) this makes the whole game run as
; wPlayer=2 instead of 0: the 'P2' character, CPU slot, board and private
; stack are used throughout, not just 'P1' -- the usual way to play as Bob

ModeDispatch:
        lda     $b0
        bne     @ifTmpB0NonZero
        lda     $b2
        bne     @ifTmpB2NonZero
        stz     wSendBg3Map
        stz     wP2UsesPad1
        stz     wPlayer
        stz     wTwoBoards
        jsl     PlayGame
        jmp     AttractStart
@ifTmpB2NonZero:
        lda     #$0002
        stz     wSendBg3Map
        stz     wP2UsesPad1
        sta     wPlayer
        stz     wTwoBoards
        jsl     PlayGame
        jmp     AttractStart
@ifTmpB0NonZero:
        dec     $b0
        bne     @ifTmpB0NonZero2
        stz     $b4
        stz     $b6
        jsl     VersusScreen
        lda     #$0002
        stz     wSendBg3Map
        stz     wP2UsesPad1
        stz     wPlayer
        sta     wTwoBoards
        stz     wTotalDraws
        stz     wTotalWins
        stz     wTotalWins+2
        jsl     PlayGame
        jmp     AttractStart
@ifTmpB0NonZero2:
        dec     $b0
        bne     @ifTmpB0NonZero3
        lda     #$0005                  ; menu choice 2: SURVIVAL mode ($0A46=$0A48=5;
                                        ; round init then sets $0A46 to 4, see InitSurvival)
        sta     wSurvivalDropShots
        sta     wSurvival
        lda     $b2
        bne     @ifTmpB2NonZero2
        stz     wSendBg3Map
        stz     wP2UsesPad1
        stz     wPlayer
        stz     wTwoBoards
        jsl     PlayGame
        jmp     AttractStart
@ifTmpB2NonZero2:
        lda     #$0002
        stz     wSendBg3Map
        stz     wP2UsesPad1
        sta     wPlayer
        stz     wTwoBoards
        jsl     PlayGame
        jmp     AttractStart
@ifTmpB0NonZero3:
        jmp     AttractLoop
