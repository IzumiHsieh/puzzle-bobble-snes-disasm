; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: ram.inc                                                              |
; |                                                                            |
; | description: RAM symbols                                                   |
; +----------------------------------------------------------------------------+

; direct page is used as scratch ($b0-$df) and is left as plain addresses

wJoy1                  = $0100                  ; joypad 1: held
wJoy1Prev              = $0102                  ; joypad 1: held last frame
wJoy1Press             = $0104                  ; joypad 1: newly pressed
wJoy2                  = $0106                  ; joypad 2: held
wJoy2Prev              = $0108                  ; joypad 2: held last frame
wJoy2Press             = $010a                  ; joypad 2: newly pressed
wOamBuf                = $0112                  ; OAM shadow, 128 sprites
wOamHiBuf              = $0312                  ; OAM shadow, high table
wRngSeed               = $0332                  ; seed = 5*seed+1
wFrameCounter          = $0334
wBG1VOFS               = $0362                  ; scroll registers, written every frame
wBG2VOFS               = $0364
wBG3VOFS               = $0366
wBG1HOFS               = $0368
wBG2HOFS               = $036a
wBG3HOFS               = $036c
wSendSign              = $036e                  ; 1: send $7f:b100 to VRAM $5c80 every frame, 2: send a sign once, then back to 1
wSendBg2Map            = $0370                  ; nonzero: send $7f:b000 to VRAM $5800 every frame
wSendBg3Map            = $0372                  ; nonzero: send $7e:2000 to VRAM $5c00 every frame
wVramDma               = $0374                  ; nonzero: do one VRAM transfer in the next vblank
wVramDmaSize           = $0376
wVramDmaDMAP           = $0378                  ; low byte to $4300
wVramDmaVMAIN          = $037a                  ; low byte to $2115
wVramDmaBBAD           = $037c                  ; low byte to $4301
wVramDmaDest           = $037e                  ; VRAM address
wVramDmaSrc            = $0380                  ; far pointer
wINIDISP               = $0384                  ; copied to $2100
wMOSAIC                = $0386                  ; copied to $2106
wCGADSUB               = $0388                  ; copied to $2131
wCOLDATA               = $038a                  ; copied to $2132
wVBlankHook            = $038c                  ; far pointer, 0 = none
wCurTask               = $0390                  ; current task index
wTaskSP                = $0392                  ; saved stack pointers
wTaskActive            = $03a2
wMainSP                = $03b2
wHDMAEN                = $03b8                  ; copied to $420c
wSendPalette           = $03ba                  ; nonzero: send wPalBuf in every vblank
wPaletteSrc            = $03bc
wPaletteStart          = $03be                  ; first color
wPaletteSize           = $03c0
wSndQueueIn            = $04f6
wSndQueueOut           = $04f8
wSndQueueUsed          = $04fa
wSndQueueB0            = $0502                  ; sent to $2140
wSndQueueB4            = $050a                  ; sent to $2142
wSndQueueB6            = $0512                  ; sent to $2143
wPalBuf                = $061a                  ; CGRAM shadow
wPlayer                = $0822                  ; player * 2
wTwoBoards             = $0824                  ; 0 = one board, 2 = two boards
wJoyHeld               = $0828                  ; current player: held
wJoyPress              = $082a                  ; current player: newly pressed
wPlayerState           = $0852
wRowParity             = $0856
wCurBall               = $0862
wNextBall              = $086e
wLandingCell           = $087a
wShotTime              = $0882                  ; frames until the shot lands
wBallsToDrop           = $0892
wBallCount             = $08a2
wColorMask             = $08ae
wAimAngle              = $08ba
wAim                   = $08be                  ; never 64
wRound                 = $08ce
wDropCountdown         = $08d2
wCeilingRow            = $08e2
wScoreLo               = $0954                  ; BCD
wScoreHi               = $0958                  ; BCD
wColorCounts           = $097a                  ; balls per color, 8 words
wRoundResult           = $0994                  ; bit per losing board
wGlintStep             = $09d4
wGlintTimer            = $09d8
wGlintCell             = $09e0
wPasswordValue         = $09f8
wSurvivalDropShots     = $0a46                  ; shots between drops = this + wColorCountBonus
wSurvival              = $0a48                  ; 0 = off
wColorRemoved          = $0a4a                  ; 48 of one color gives a wild ball
wRemovedForDrop        = $0a5a                  ; every 256 removed balls lower wSurvivalDropShots
wWildBallPending       = $0a5e
wDemoMode              = $0a6e                  ; 0 = normal play, 1 = tutorial, 2 = two players,
                                                ; 3-5 = rounds 19, 17 and 12
wBossFlag              = $0aaa                  ; also excludes the black ball
wBossHP                = $0aac
wBossShots             = $0aae
wBossHits              = $0ab0
wBossAttack            = $0ab2                  ; 1 = waving his staff, negative = send the balls now
wBossFlash             = $0ab4                  ; see UpdateBossBubbleColors
wBossY                 = $0ab6                  ; 1/256 pixels
wBossSpeedY            = $0ab8                  ; nonzero: he is falling
wBossTurnBlue          = $0aba
wCpuLevel              = $0abc                  ; 0 = human
wBestStage             = $0b40                  ; records, kept on reset. one player
wBestScoreLo           = $0b42                  ; BCD
wBestScoreHi           = $0b44
wBestComWins           = $0b46                  ; best result against the computer, BCD
wBestComLosses         = $0b48                  ; BCD
wBestComDraws          = $0b4a
wBestVsWins            = $0b4c                  ; the same for two players
wBestVsLosses          = $0b4e
wBestVsDraws           = $0b50
wBestSurvival          = $0b52                  ; survival: bubbles, BCD
wBestSurvivalLo        = $0b54
wBestSurvivalHi        = $0b56
wNewRecord             = $0b58                  ; bits: 1 one player, 2 computer, 4 two players, 8 survival
wWarmBootSig           = $0b5a                  ; matches WarmBootSig after a warm boot

wClearTimer            = $098e                  ; frames since clear; $8000 = stage cleared
wClearWait             = $0990                  ; 1 = waiting for background, $8000 = done
wBackgroundStyle       = $08d6                  ; see BackgroundAnim

wSprListPtr            = $0a04                  ; sprite slot allocator: next list entry
wSprOffset             = $0a06                  ; offset into wOamBuf
wSprHiOffset           = $0a08                  ; offset into wOamHiBuf
wSprHiBits             = $0a0a                  ; high table bits being collected
wSprLeft               = $0a0c                  ; slots left in this group
wSprWrapped            = $0a0e                  ; nonzero once the list wrapped

wTurnSpeed             = $0846                  ; added to wTurnAccum each frame
wTurnAccum             = $084a                  ; overflow = a frame where a held direction turns
wBtnRight              = $0ade                  ; button mask: turn right while held
wBtnLeft               = $0ae0                  ; button mask: turn left while held
wBtnCenter             = $0ae2                  ; button mask: turn toward 64 while held
wBtnOutward            = $0ae4                  ; button mask: turn away from 64 while held
wBtnStepRight          = $0ae6                  ; button mask: one step per press
wBtnStepLeft           = $0ae8                  ; button mask: one step per press
wBtnFire               = $0aea                  ; button mask

; bank $7f
wCellTilePicture       = $7fd000                ; addresses of the 9 tiles of a cell: in the picture
wCellTileVram          = $7fd040                ; in VRAM
wCellTileCopy          = $7fd080                ; in the copy buffer
wBoardOffsets          = $7fd0c0                ; scroll offset of each tile column
wHdmaBg2Scroll         = $7fd100
wHdmaBg3Scroll         = $7fd140
wBgAnimStep            = $7fd184                ; background animation position
wBgAnimAccum           = $7fd186                ; style 1 only
wBgAnimCount           = $7fd188                ; style 2: frame within step (low byte)
wBoardOffsetsOut       = $7fd1c0                ; the same with the shaking, sent to VRAM
wBoard                 = $7fd200                ; P1 board, P2 at +$100; 16 bytes per row
wBoardVisited          = $7fd400                ; flood fill marks

; named later; per-player words have P2 at +2
wP2UsesPad1            = $0826
wDelaySoundTimer       = $0830                  ; frames until the delayed sound effect
wDelaySoundId          = $0832                  ; delayed sound effect
wShakeSoundPlayed      = $0834
wRoundExit             = $0838                  ; why the round loop ended (bit flags)
wPaused                = $083a
wStartPressed          = $083c
wSelectPressed         = $083e
wPauseState            = $0840                  ; toggled by Start
wClockFrames           = $0842
wClockSeconds          = $0844                  ; stops at 999
wHoldLossCheck         = $084e                  ; nonzero: do not check the bottom row yet
wShotX                 = $085a                  ; 8.8 fixed point, per player
wShotY                 = $085e
wNextBallX             = $0866
wNextBallY             = $086a
wShotVelX              = $0872
wShotVelY              = $0876
wShotCell              = $087e                  ; landing cell of the ball in flight
wFlightFrames          = $0886                  ; frames left in flight
wShakeOffset           = $08a6
wShakeCounter          = $08aa
wColorCountBonus       = $08b2                  ; colors in the mask, added to the drop countdown
wArrowTiles            = $08c2                  ; address and bank of the arrow tiles to send
wArrowTilesBank        = $08c6
wBoardScroll           = $08ca                  ; line of the board picture that is at the top
wPillarFlip            = $08d8                  ; bits to flip for the right pillar
wCeilingMap            = $08da                  ; far pointer to the picture of the ceiling
wCeilingMapRow         = $08de                  ; how often DrawCeiling has drawn
wWheelStep             = $08fa                  ; 0-7, for the character at the wheel
wCellsToSend           = $081a                  ; bits: 1 first or only board, 2 second board
wAimGuideStep          = $081c                  ; moves the dots of the aim guide
wWheelFrame            = $08b6                  ; launcher wheel animation
wRemovingBalls         = $08e6
wAttackNew             = $08ea                  ; attack earned by the current shot
wAttackPending         = $08ee                  ; attack not yet dropped on the opponent (P2 at +2)
wAttackSnapshot        = $08f2                  ; the opponent's wAttackPending, copied when idle
wForcedShot            = $08f6                  ; set by a launcher animation to make the shot fire
wCpuChar               = $08fe                  ; computer opponent's character, 0-10 (P2 at +2)
wCharPalette           = $0902                  ; tile attributes with the palette of the character
wResultAnim            = $0906                  ; nonzero: the win or lose animations run
wResultCharLoop        = $0908                  ; where they go back to
wResultWheelLoop       = $090c
wCharFrameShown        = $0910                  ; frame of the one who loads, also for opponents
wCharWalkPhase         = $0914
wCharWalkStep          = $0918
wCharScript            = $091c                  ; the one who loads the launcher: script, flag, frames left, frame
wCharImpatient         = $0920
wCharTimer             = $0924
wCharFrame             = $0928
wWheelScript           = $092c                  ; the one at the wheel
wWheelTurning          = $0930
wWheelTimer            = $0934
wWheelCharFrame        = $0938
wTubeScript            = $093c                  ; the blowing tube
wTubeTimer             = $0940
wTubeFrame             = $0944
wHurryScript           = $0948                  ; the warning to hurry up
wHurryTimer            = $094c
wHurryFrame            = $0950
wWins                  = $095c                  ; rounds won in this match (P2 at +2)
wTotalWins             = $0960                  ; BCD (P2 at +2)
wGemTimer              = $0964
wGemFrame              = $0968                  ; color of the gems that count the wins, 0-5
wTotalDraws            = $096c
wSurvivalScore         = $0972                  ; bubbles busted, BCD
wStartCountdown        = $098c                  ; frames before the round starts
wStage                 = $0992                  ; current round number
wHideBoardEffects      = $098a                  ; nonzero: no flash and no glint
wFallOam               = $0996                  ; falling balls: offset in wOamBuf, address in wOamHiBuf, last entry
wFallOamHi             = $0998
wFallLast              = $099a
wPopOam                = $099c                  ; the same for popping bubbles
wPopOamHi              = $099e
wPopLast               = $09a0
wM7A                   = $09a2                  ; mode 7 registers, written every frame if wUseM7 is set
wM7B                   = $09a4
wM7C                   = $09a6
wM7D                   = $09a8
wM7X                   = $09aa
wM7Y                   = $09ac
wUseM7                 = $09ae
wSignDest              = $09b0                  ; transfer of a sign: VRAM address, size, source
wSignSize              = $09b2
wSignSrc               = $09b4
wFlashStep             = $09b8                  ; flash where the shot lands
wFlashTimer            = $09bc
wFlashPos              = $09c0
wLandingPos            = $09c4                  ; where the next one will be
wFlashCell             = $09c8
wLandingSpotCell       = $09cc
wBallRising            = $09d0                  ; nonzero: a ball rises from below
wGlintPos              = $09dc
wEndBoardCell          = $09e4                  ; end of a round: next cell, cells left, and if the player lost
wEndBoardLeft          = $09e8
wEndBoardLost          = $09ec                  ; later: how the text comes in
wResultX               = $09f0                  ; WIN, LOSE or DRAW
wResultY               = $09f4
wAsciiAttr             = $09fa                  ; added to the tiles of DrawAsciiString
wAimGuide              = $09fc                  ; nonzero: draw the aim guide
wMessageActive         = $09fe
wAltSprites            = $0a02                  ; nonzero: use sprite_alt.asm. always set in a game
wEffectBusy            = $0a18
wEffectX               = $0a1a                  ; where the effect starts on the screen
wEffectY               = $0a1c
wEffectAnimPos         = $0a1e                  ; offset in the animation. water: number of parts shown
wEffectAnimTimer       = $0a20
wEffectFrame           = $0a22                  ; sprite list. water: counts 3 frames between flips
wEffectPos             = $0a24                  ; y, x
wEffectAttr            = $0a26
wThunderLeft           = $0a28                  ; nonzero: thunder goes left
wEffectCellTimer       = $0a2a                  ; frames until the next cell
wEffectCellX           = $0a2c                  ; position of that cell on the screen
wEffectCellY           = $0a2e
wEffectCol             = $0a30                  ; where the special ball was
wEffectRow             = $0a32
wEffectCell            = $0a36                  ; offset in wBoard of the next cell
wEffectValue           = $0a38                  ; what goes there: 0, a color, or negative for nothing
wEffectColor           = $0a3a                  ; 0, or the color that water gives
wEffectScript          = $0a3c
wEffectOwnCell         = $0a3e                  ; cell of the special ball. gives no points
wDemoSkipped           = $0a40
wHandicap              = $0a42                  ; per player
wSurvivalClears        = $0a60                  ; number of empty boards so far, up to 2
wDemoTimer             = $0a70                  ; frames until the demo ends
wStartHeld             = $0a72                  ; Start newly pressed on either pad
wCpuPlanState          = $0ac0                  ; index into the planner's state table
wCpuDanger             = $0ac4                  ; nonzero: a ball in row 6
wCpuChosenAngle        = $0aca
wCpuAimAngle           = $0ad2                  ; angle being steered to
wCpuAimReady           = $0ad4
wCpuDriveState         = $0ad6
wCpuDelay              = $0adc
wSignTimer             = $0aec                  ; counts to 60 after the start sign. no shots until then, and GO goes away
wPauseCodeBuf          = $0aee                  ; last 8 buttons pressed while paused
wPauseCodeIndex        = $0afe
wSurvivalAutoPlay      = $0b00                  ; set by the pause code
wButtonMap             = $0b04                  ; button settings
wButtonSettings        = $0b20                  ; choices for pad, L and R, A, B, Y, X (P2 at +12)
wDropSetting           = $0b38
wDifficulty            = $0b3a                  ; computer difficulty, 0-2
wMatchLength           = $0b3c
wSoundMode             = $0b3e
wFallSpeed             = $7ff100                ; lists of InitFallingBalls
wFallKind              = $7fdc00
wFallX                 = $7fd600
wFallY                 = $7fd700
wFallTile              = $7ff200
wFallTimer             = $7fdd00                ; freed monsters
wFallFrame             = $7fde00
wFallMonster           = $7fdf00
wPopTimer              = $7fd800                ; lists of InitPops
wPopTile               = $7fd900
wPopX                  = $7fda00
wPopY                  = $7fdb00
wDropAnimTimer         = $7ff000                ; balls falling in from below (P2 at +$20)
wCpuAngleByCell        = $7ffc00
wCpuScoreByCell        = $7ffe00
wCpuCellList           = $7fff00

; demos. per-player words have P2 at +2
wDemoBoardPtr          = $0a62                  ; two-player demo: board data, read backwards
wDemoBoardNibble       = $0a66                  ; 0 = low nibble next, 1 = high
wDemoDropPtr           = $0a68                  ; two-player demo: balls sent from below
wAttractStep           = $0a6c                  ; demos shown; low 2 bits pick the next one
wTutorialMsgPos        = $0a74                  ; offset in TutorialScript
wTutorialMsgTimer      = $0a76                  ; frames until the next message, 0 = done
wTutorialPressTimer    = $0a78                  ; frames the button is still drawn pressed
wDemoBallPtr           = $0a7a                  ; next color in the ball list
wTutorialInputTimer    = $0a7e                  ; frames until the next input, 0 = done
wTutorialInput         = $0a80                  ; buttons held
wTutorialInputPrev     = $0a82
wTutorialInputPos      = $0a84                  ; offset in TutorialInput
wDemoRecord            = $0a86                  ; 1 = play a recording, 2 = record. never set
wDemoInputTimer        = $0a88                  ; frames left (recording: frames so far)
wDemoInput             = $0a8c                  ; buttons held
wDemoInputPrev         = $0a90
wDemoInputPtr          = $0a94                  ; next entry of the input stream
wWhiteFade             = $0a98                  ; step of UpdateWhiteFade, 0 = off
wBossClearPos          = $0a9a                  ; number in BossClearCells, then offset in the board
wBossClearPhase        = $0aa0                  ; 0 popping, 1 falling, 2 done
wBossAnimTimer         = $0aa2
wBossAnimPos           = $0aa4                  ; offset in BossAnims
wBossNextAnim          = $0aa6                  ; where to go at the end of the animation
wBossFrame             = $0aa8
wDemoRecordBuf         = $0c00                  ; recorded input, $100 bytes per player
