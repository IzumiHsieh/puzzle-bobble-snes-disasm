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
wINIDISP               = $0384                  ; copied to $2100
wMOSAIC                = $0386                  ; copied to $2106
wCGADSUB               = $0388                  ; copied to $2131
wCOLDATA               = $038a                  ; copied to $2132
wVBlankHook            = $038c                  ; far pointer, 0 = none
wCurTask               = $0390                  ; current task index
wTaskSP                = $0392                  ; saved stack pointers
wTaskActive            = $03a2
wMainSP                = $03b2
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
wEffectScript          = $0a3c
wSurvivalDropShots     = $0a46                  ; shots between drops
wSurvival              = $0a48                  ; 0 = off
wColorRemoved          = $0a4a                  ; 48 of one color gives a wild ball
wWildBallPending       = $0a5e
wDemoMode              = $0a6e                  ; 0 = normal play
wBossFlag              = $0aaa                  ; also excludes the black ball
wBossHP                = $0aac
wBossShots             = $0aae
wBossHits              = $0ab0
wCpuLevel              = $0abc                  ; 0 = human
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
wBgAnimStep            = $7fd184                ; background animation position
wBgAnimAccum           = $7fd186                ; style 1 only
wBgAnimCount           = $7fd188                ; style 2: frame within step (low byte)
wBoard                 = $7fd200                ; P1 board, P2 at +$100; 16 bytes per row
wBoardVisited          = $7fd400                ; flood fill marks
