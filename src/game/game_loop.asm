; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: game_loop.asm                                                        |
; |                                                                            |
; | description: round loop: init, frame update, pause, player input           |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; [ PlayGame ]  $80B85A
; plays from wStage on until the game is over: rounds, matches, the results after them, and
; the ending after round 100. demos return after one round

PlayGame:
        php
        phb
        longai
@newGame:
        jsl     InitDemoBalls
        stz     wStartHeld
        stz     wUseM7
        lda     #$0001
        sta     wAimGuide
        lda     wDemoMode
        beq     @notDemo
        dec     a
        beq     @initScores
        bra     @noAimGuide
@notDemo:
        lda     wStage
        cmp     #$0033
        bcc     @initScores
@noAimGuide:
        stz     wAimGuide
@initScores:
        ldy     wPlayer
        lda     #$0000
        sta     wScoreLo,y
        sta     wScoreHi,y
        stz     wSurvivalScore
        stz     wWins
        stz     wWins+2
@startRound:
        stz     wRoundExit
        stz     wPaused
        stz     wPauseState
        stz     wSignTimer
        lda     #$ffff
        sta     wMessageActive
        sta     wAltSprites
        lda     wSurvival
        beq     @loadRound
        stz     wCpuLevel
        stz     wCpuLevel+2
        stz     wCpuChar
        stz     wCpuChar+2
@loadRound:
        jsl     CpuInit
        jsl     ReloadSoundBank
        jsr     PlayRound
        shorta
        lda     #$80
        sta     wINIDISP
        stz     wHDMAEN
        longai
        lda     #$0001
        sta     wSendPalette
        jsl     WaitFrame
        lda     wDemoMode
        bne     @checkExit
        jsl     UpdateRecords
@checkExit:
        lda     wRoundExit
        bit     #$a000
        beq     @normalEnd
        lda     wDemoMode
        beq     @nextStage
        jmp     @return
@nextStage:
        lda     wStage
        inc     a
        cmp     #$0065
        bcc     @storeStage
        jmp     @ending
@storeStage:
        sta     wRound
        sta     wRound+2
        sta     wStage
        stz     wAimGuide
        bra     @startRound
@normalEnd:
        lda     wDemoMode
        beq     @notDemoEnd
        jmp     @return
@notDemoEnd:
        lda     wTwoBoards
        beq     @afterMatch
        lda     wStage
        inc     a
        sta     wRound
        sta     wRound+2
        sta     wStage
        lda     wCpuLevel
        ora     wCpuLevel+2
        beq     @versusCpu
        lda     #$0002
        bra     @checkWins
@versusCpu:
        lda     wMatchLength
        lsr     a
        inc     a
@checkWins:
        cmp     wWins
        beq     @restartSeries
        cmp     wWins+2
        beq     @restartSeries
        lda     wCpuLevel
        ora     wCpuLevel+2
        beq     @twoHumans
        lda     #$0003
        bra     @checkStage
@twoHumans:
        lda     wMatchLength
        inc     a
@checkStage:
        cmp     wStage
        bcc     @restartSeries
        jmp     @startRound
@restartSeries:
        lda     #$0001
        sta     wRound
        sta     wRound+2
        sta     wStage
@afterMatch:
        lda     wRoundResult
        sta     $b0
        lda     wTwoBoards
        sta     $b2
        lda     wTwoBoards
        beq     @onePlayerResult
        lda     wCpuLevel
        beq     @haveCpuFlag
        lda     #$ffff
@haveCpuFlag:
        sta     $b2
        lda     wRoundResult
        and     #$0001
        sta     $b4
        lda     wRoundResult
        lsr     a
        sta     $b6
        jsl     VersusScreen
        lda     $b0
        bne     @return
        jmp     @newGame
@onePlayerResult:
        inc     wPasswordValue
        lda     wPasswordValue
        cmp     #$0064
        bne     @setMode
        dec     wPasswordValue
@setMode:
        stz     $b0
        lda     wSurvival
        beq     @notSurvival
        lda     #$0002
        sta     $b0
@notSurvival:
        lda     wTwoBoards
        beq     @setPlayer
        lda     #$0001
        sta     $b0
@setPlayer:
        lda     wPlayer
        beq     @showResult
        lda     #$ffff
@showResult:
        sta     $b2
        jsl     ContinueScreen
        lda     $b0
        bne     @return
        jmp     @newGame
@ending:
        jsl     StoryEnding
        jsl     RankingScreen
@return:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ PlayRound ]  $80B9E3
; sets up a round and runs its main loop, one pass per frame, until wRoundExit tells why it
; ended: $8000 cleared, $4000 lost, $2000 a demo is over

PlayRound:
        shorta
        lda     #$80
        sta     wINIDISP
        stz     wHDMAEN
        longai
        lda     #$0001
        sta     wSendPalette
        jsl     WaitFrame
        longai
        jsl     SetupScreen
        lda     #$0000
        sta     $b0
        jsl     ClearScreen
        longai
        phk
        plb
        jsl     ClearBoardPicturesFar
        jsl     ClearHudRow
        jsl     ResetBoardScrollFar
        jsl     LoadRoundBackground
        jsl     InitBoardMap
        jsl     InitFallingBalls
        jsl     InitPops
        jsl     InitBoardEffects
        jsl     InitCharacters
        jsl     InitLauncherAnim
        jsl     InitSpecialEffect
        jsl     InitSurvival
        jsr     LoadRoundSprites
        longai
        stz     wCellsToSend
        lda     #$00c0
        sta     wTurnSpeed
        sta     wTurnSpeed+2
        stz     wTurnAccum
        stz     wTurnAccum+2
        lda     #$0040
        sta     wAimAngle
        sta     wAimAngle+2
        sta     wWheelFrame
        sta     wWheelFrame+2
        sta     wAim
        sta     wAim+2
        stz     wBallCount
        stz     wBallCount+2
        stz     wAimGuideStep
        stz     wWildBallPending
        stz     wBossFlag
        jsl     ClearBoards
        ldy     wTwoBoards
        bne     @randomBoard
        ldy     wPlayer
        lda     wRound,y
        sta     $b0
        cmp     #$0064
        bne     @loadLevel
        lda     #$ffff
        sta     wBossFlag
@loadLevel:
        jsl     LoadLevel
        bra     @initRound
@randomBoard:
        jsl     FillRandomRowsFar
        jsl     DrawTotalWins
        jsl     SendTotalPlate
@initRound:
        jsl     InitRoundBothPlayers
        jsl     InitDemoRound
        jsl     InitBoss
        lda     wDemoMode
        ora     wSurvival
        beq     @fadeIn
        inc     wBallCount              ; demo and survival: count = balls + 1,
        inc     wBallCount+2            ; so an empty board reads 1 (not in the
                                        ; two-player demo, see NextDemoCell)
@fadeIn:
        shorta
        jsl     SetupPlayfieldHdmaFar
        lda     #$01
        sta     wSendSign
        jsl     WaitFrame
        stz     wSendPalette
        lda     #$0f
        sta     wINIDISP
        longai
        lda     wBossFlag
        beq     @notBoss
        ldy     #$0004
        bra     @playMusic
@notBoss:
        lda     wSurvival
        beq     @notSurvival
        ldy     #$0006
        bra     @playMusic
@notSurvival:
        ldy     wTwoBoards
        beq     @playMusic
        lda     wCpuLevel
        ora     wCpuLevel+2
        bne     @enterRound
@playMusic:
.if MusicByRound
        jsl     PickRoundMusic
        nop
.else
        lda     .loword(RoundMusic),y
        sta     $b6
.endif
        stz     $b4
        stz     $b0
        jsl     QueueSound
@enterRound:
        stz     wSurvivalAutoPlay
        stz     wClockFrames
        stz     wClockSeconds
        lda     #$00a0
        sta     wStartCountdown
        stz     wClearTimer
        stz     wClearWait
        stz     wRoundResult
        jmp     @frameLoop
@updateGame:
        longai
        lda     wSignTimer
        beq     @startCountdown
        inc     a
        cmp     #$003c
        bne     @storeTimer
        lda     wSurvival
        beq     @clearTimer
        jsl     HideSign
@clearTimer:
        lda     #$0000
@storeTimer:
        sta     wSignTimer
@startCountdown:
        lda     wStartCountdown
        beq     @afterStart
        dec     a
        sta     wStartCountdown
        beq     @go
        cmp     #$0078
        bne     @afterStart
        ldy     wTwoBoards
        beq     @oneBoard
        lda     wStage
        bra     @showRoundSign
@oneBoard:
        ldy     wPlayer
        lda     wRound,y
@showRoundSign:
        sta     $b0
        jsl     ShowRoundSign
        lda     wDemoMode
        bne     @afterStart
        lda     #$000f
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        bra     @afterStart
@go:
        lda     wDemoMode
        bne     @goSign
        lda     #$0010
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
@goSign:
        lda     wSurvival
        beq     @notSurvival2
        jsl     ShowGoSign
        lda     #$0001
        sta     wSignTimer
        bra     @afterStart
@notSurvival2:
        jsl     HideSign
        lda     #$0028
        sta     wSignTimer
@afterStart:
        ldy     wTwoBoards
        beq     @checkClear
        jmp     @clock
@checkClear:
        lda     wClearTimer
        bpl     @checkClearStarted
        jmp     @clock
@checkClearStarted:
        bne     @countClear
        ldy     wPlayer
        lda     wBallCount,y            ; 0 starts the clear sequence. survival
        beq     @checkEmpty                   ; never gets here: its count is balls + 1
        jmp     @clock
@checkEmpty:
        lda     wClearWait
        bmi     @startClear
        lda     #$0001
        sta     wClearWait
        jmp     @clock
@startClear:
        lda     #$0000
@countClear:
        inc     a
        sta     wClearTimer
        cmp     #$0003
        bne     @checkFrame4
        stz     wSendSign
        pha
        phx
        phy
        jsl     LoadResultArtFar
        ply
        plx
        pla
        bra     @checkJingle
@checkFrame4:
        cmp     #$0004
        bne     @checkJingle
        pha
        lda     #$0001
        sta     wSendSign
        pla
@checkJingle:
        cmp     #$003c
        bne     @checkFrame180
        jsl     ShowClearSign
        lda     #$0021
        sta     $b6
        stz     $b4
        stz     $b0
        jsl     QueueSound
        bra     @clock
@checkFrame180:
        cmp     #$00b4
        bne     @checkEndTime
        lda     wClockSeconds
        sta     $b0
        jsl     ShowTimeBonus
        bra     @clock
@checkEndTime:
        pha
        lda     wBossFlag
        beq     @notBoss2
        pla
        cmp     #$012c
        bne     @checkFrame420
        jsl     ShowSpecialBonus
        bra     @clock
@checkFrame420:
        cmp     #$01a4
        bne     @checkFrame490
        inc     wWhiteFade
        bra     @clock
@checkFrame490:
        cmp     #$01ea
        bne     @clock
        lda     #$8000
        sta     wClearTimer
        bra     @clock
@notBoss2:
        pla
        cmp     #$012c
        bne     @clock
        lda     #$8000
        sta     wClearTimer
@clock:
        lda     wStartCountdown
        bne     @addAttack1
        lda     wClearWait
        bne     @addAttack1
        lda     wClockFrames
        inc     a
        cmp     #$003c
        bne     @storeFrames
        lda     wClockSeconds
        inc     a
        cmp     #$03e7
        bcc     @storeSeconds
        lda     #$03e7
@storeSeconds:
        sta     wClockSeconds
        lda     #$0000
@storeFrames:
        sta     wClockFrames
@addAttack1:
        clc
        lda     wRemovingBalls
        bne     @addAttack2
        lda     wAttackNew
        stz     wAttackNew
        adc     wAttackPending
        sta     wAttackPending
@addAttack2:
        clc
        lda     wRemovingBalls+2
        bne     @updateEffects
        lda     wAttackNew+2
        stz     wAttackNew+2
        adc     wAttackPending+2
        sta     wAttackPending+2
@updateEffects:
        jsl     BackgroundAnim
        jsl     MoveFallingBalls
        jsl     UpdatePops
        jsl     UpdateBoardEffects
        jsl     RunSpecialEffect
        jsl     DrawFallingBalls
        jsl     DrawPops
        jsl     DrawBoardEffects
        jsl     DrawBoardSprites
        jsl     DrawAttackGauges
        jsl     DrawSpecialEffect
        jsl     UpdateTutorial
        jsl     UpdateBoss
        ldy     wTwoBoards
        bne     @checkLost
        ldy     wPlayer
        lda     wSurvival               ; survival: a clear only ends the stage
        beq     @checkCleared                   ; once the player state is also 0
        lda     wPlayerState,y
        bne     @readDemoInput
@checkCleared:
        lda     wClearTimer
        bpl     @checkLost
        lda     #$8000
        sta     wRoundExit
        rts
@roundLost:
        jsl     LoseSequence
        lda     wDemoSkipped
        beq     @exitLost
        lda     #$2000
        sta     wRoundExit
        sta     wStartHeld
        rts
@exitLost:
        lda     #$4000
        sta     wRoundExit
        rts
@checkLost:
        lda     wRoundResult
        bne     @roundLost
@readDemoInput:
        lda     wTwoBoards
        bne     @haveJoy
        lda     wPlayer
        bne     @useJoy1
        lda     wJoy2
        bra     @haveJoy
@useJoy1:
        lda     wJoy1
@haveJoy:
        lda     wDemoMode
        beq     @endFrame
        lda     wStartHeld
        bne     @endDemo
        dec     wDemoTimer
        bne     @endFrame
@endDemo:
        lda     #$2000
        sta     wRoundExit
        rts
@endFrame:
        jsl     SpriteSlotFinish
@nextFrame:
        jsl     DrawWins
        jsl     WaitFrame
@frameLoop:
        jsl     SpriteSlotReset
        stz     wStartPressed
        stz     wSelectPressed
        lda     wTwoBoards
        beq     @singleBoard
        stz     wPlayer
        jsr     UpdatePlayer
        lda     #$0002
        sta     wPlayer
        jsr     UpdatePlayer
        bra     @checkStarting
@singleBoard:
        jsr     UpdatePlayer
        lda     wAimGuide
        beq     @checkStarting
        jsl     DrawAimGuide
@checkStarting:
        stz     wPaused
        lda     wMessageActive
        beq     @running
        jmp     @updateGame
@running:
        lda     wStartPressed
        beq     @checkPaused
        eor     wPauseState
        sta     wPauseState
        jsr     SetPause
        lda     wPauseState
        bne     @pauseChoice
        jsl     CheckPauseCode
        dec     a
        beq     @toggleGuide
        dec     a
        bne     @checkPaused
        lda     wSurvival
        beq     @checkPaused
        lda     wSurvivalAutoPlay
        eor     #$0001
        sta     wSurvivalAutoPlay
        ldx     wPlayer                ; same slot as the human playing: this
        sta     wCpuLevel,x            ; is not a separate CPU opponent, it's
        bra     @checkPaused            ; CpuUpdate driving this player's own
                                        ; shots (see docs/glitches/dance.md)
@toggleGuide:
        lda     wAimGuide
        eor     #$0001
        sta     wAimGuide
        bra     @checkPaused
@pauseChoice:
        jsl     ResetPauseCode
@checkPaused:
        lda     wPauseState
        bne     @paused
        jmp     @updateGame
@paused:
        lda     #$ffff
        sta     wPaused
        jsl     SpriteSlotFinish
        jsr     DrawPause
        lda     wStartPressed
        bne     @skipIfStartPressedNonZero
        jsl     RecordPauseCode
@skipIfStartPressedNonZero:
        jmp     @nextFrame

; ------------------------------------------------------------------------------

; [ UpdatePlayer ]  $80BDE5
; one frame of one player: input, aiming, the state machine, and drawing what belongs to him.
; while paused it only reads the input

UpdatePlayer:
        jsr     SelectButtons
        ldy     wPlayer
        bne     @player2
@useJoy1:
        lda     wJoy1
        sta     wJoyHeld
        lda     wJoy1Press
        sta     wJoyPress
        bra     @haveInput
@player2:
        lda     wP2UsesPad1
        bne     @useJoy1
        lda     wJoy2
        sta     wJoyHeld
        lda     wJoy2Press
        sta     wJoyPress
@haveInput:
        jsl     DemoInputOverride
        jsl     CpuUpdate
        lda     wSurvival
        bne     @readPauseButtons
        lda     wCpuLevel,y
        bne     @checkDemoStart
@readPauseButtons:
        lda     wJoyPress
        pha
        and     #$1000
        ora     wStartPressed
        sta     wStartPressed
        pla
        and     #$2000
        ora     wSelectPressed
        sta     wSelectPressed
@checkDemoStart:
        lda     wJoy1Press
        ora     wJoy2Press
        and     #$1000
        sta     wStartHeld
        lda     wPaused
        beq     @notPaused
        rts
@notPaused:
        stz     $b0
        stz     $b4
        ; --- steering. $b0 / $b4 collect -1 or +1 per input; only the sign of
        ; the total is used, so wAimAngle moves at most one step per frame
        lda     wAimAngle,y
        sta     $b2
        lda     wJoyPress
        bit     wBtnStepLeft
        beq     @stepRight
        dec     $b0
@stepRight:
        bit     wBtnStepRight
        beq     @heldLeft
        inc     $b0
@heldLeft:
        lda     wJoyHeld
        bit     wBtnLeft
        beq     @heldRight
        dec     $b4
@heldRight:
        bit     wBtnRight
        beq     @heldCenter
        inc     $b4
@heldCenter:
        bit     wBtnCenter
        beq     @heldOutward
        ldx     $b2
        cpx     #$0040
        beq     @heldOutward
        bcc     @centerUp
        dec     $b4
        bra     @heldOutward
@centerUp:
        inc     $b4
@heldOutward:
        bit     wBtnOutward
        beq     @applyTurnSpeed
        ldx     $b2
        cpx     #$0040
        beq     @applyTurnSpeed
        bcc     @outwardDown
        inc     $b4
        bra     @applyTurnSpeed
@outwardDown:
        dec     $b4
@applyTurnSpeed:
        lda     $b0
        sta     $b6
        clc
        lda     wTurnSpeed,y
        adc     wTurnAccum,y
        sta     wTurnAccum,y
        cmp     #$0100
        bcc     @checkFire
        sbc     #$0100
        sta     wTurnAccum,y
        clc
        lda     $b4
        adc     $b0
        sta     $b0
@checkFire:
        lda     wJoyPress
        bit     wBtnFire                ; fire: request a shot (state 0 -> 1)
        beq     @checkCleared
        pha
        lda     wPlayerState,y
        bne     @fireDone
        inc     a
        sta     wPlayerState,y
@fireDone:
        pla
@checkCleared:
        lda     wClearTimer
        beq     @moveAngle
        stz     $b0
        stz     $b4
        stz     $b6
@moveAngle:
        lda     wAimAngle,y
        pha
        ldx     $b0
        beq     @clampAngle
        bmi     @stepDown
        inc     a
        bra     @clampAngle
@stepDown:
        dec     a
@clampAngle:
        cmp     #$0004                  ; clamp to 4..124, whatever it held
        beq     @atLimit
        bcs     @checkMax
        lda     #$0004
        bra     @atLimit
@checkMax:
        cmp     #$007c
        bcc     @storeAngle
        lda     #$007c
@atLimit:
        stz     $b0
        stz     $b4
        stz     $b6
@storeAngle:
        sta     wAimAngle,y
        cmp     #$0040
        beq     @animateWheel
        sta     wAim,y
@animateWheel:
        lda     $b4
        clc
        adc     $b6
        beq     @checkHeld
        bmi     @turnBack
        lda     #$0001
        bra     @addFrame
@turnBack:
        lda     #$ffff
@addFrame:
        clc
        adc     wWheelFrame,y
        bpl     @wrapFrameLoop
        clc
        adc     #$0030
        bra     @storeFrame
@wrapFrameLoop:
        sec
        sbc     #$0030
        bcs     @wrapFrameLoop
        adc     #$0030
@storeFrame:
        sta     wWheelFrame,y
@checkHeld:
        pla
        lda     wBtnLeft
        ora     wBtnRight
        ora     wBtnCenter
        ora     wBtnOutward
        and     wJoyHeld
        beq     @runState
        lda     $b0
        ora     $b4
@runState:
        sta     $b0
        jsl     SetWheelTurning
        jsl     DrawArrow
        jsl     PredictShot
        jsl     DrawWheel
        jsl     PlayerStateDispatch
        jsl     DrawHeldBalls
        lda     wStartCountdown
        bne     @noWarning
        lda     wClearWait
        beq     @warning
@noWarning:
        jsl     ResetHurry
        bra     @draw
@warning:
        jsl     UpdateCeilingShake
@draw:
        jsl     UpdateBoardOffsets
        jsl     CharacterAnimScripts
        jsl     CharacterDraw
        jsl     UpdateLauncherAnim
        jsl     DrawLauncherAnim
        jsr     CheckBoardLost
        ldy     wTwoBoards
        beq     @drawHud
        rts
@drawHud:
        lda     wDemoMode
        dec     a
        bne     @hud
        jmp     @done
@hud:
        lda     wSurvival
        beq     @score
        lda     #$1c15
        sta     $b2
        stz     $b4
        stz     $b6
        ldx     #$0020
        lda     #$0012
        jsl     DrawHudDigits
        lda     #$1c15
        sta     $b2
        stz     $b4
        stz     $b6
        ldx     #$0028
        lda     #$1134
        jsl     DrawHudDigits
        ldx     #$0019
        stx     $b2
        lda     wSurvivalScore
        sta     $b0
        jsl     DrawHudNumber
@score:
        ldy     wPlayer
        lda     #$1c0b
        sta     $b2
        tya
        and     wTwoBoards
        asl     a
        asl     a
        asl     a
        adc     #$0001
        asl     a
        tax
        tya
        bne     @player2Pos
        lda     #$0567
        bra     @havePos
@player2Pos:
        lda     #$089a
@havePos:
        phy
        ldy     wSurvivalAutoPlay
        beq     @drawScore
        lda     #$0179
@drawScore:
        ply
        stz     $b4
        stz     $b6
        jsl     DrawHudDigits
        lda     #$1c00
        sta     $b2
        inx
        inx
        stz     $b4
        stz     $b6
        lda     wScoreHi,y
        jsl     DrawHudDigits
        lda     wScoreLo,y
        jsl     DrawHudDigits
@done:
        rts

; ------------------------------------------------------------------------------

; [ DrawBallCounters ]  $80C022
; leftover debug display, not called by anything: writes wBallCount and the word at
; $0a46 (each + wPlayer) in the top row of the screen, on the side of the player

DrawBallCounters:
.a16
.i16
        ldy     wPlayer
        lda     wBallCount,y
        pha
        lda     wSurvivalDropShots,y
        pha
        pla
        sta     $b0
        tya
        and     wTwoBoards
        asl     a
        asl     a
        asl     a
        adc     #$0005
        sta     $b2
        jsl     DrawHudNumber
        pla
        sta     $b0
        tya
        and     wTwoBoards
        asl     a
        asl     a
        asl     a
        adc     #$0001
        sta     $b2
        jsl     DrawHudNumber
        rts
