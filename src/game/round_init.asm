; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: round_init.asm                                                       |
; |                                                                            |
; | description: per-player round setup, first two balls                       |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; [ InitRoundBothPlayers ]  $809DF6

; runs InitRound for P1, then P2, also in one player: two extra color rolls
InitRoundBothPlayers:
        php
        longai
        stz     wDelaySoundId
        stz     wDelaySoundTimer
        ldy     wPlayer
        phy
        ldy     #$0000
        jsr     InitRound
        iny
        iny
        jsr     InitRound
        lda     wTwoBoards
        beq     @join
        lda     wDemoMode
        bne     @join
        lda     wCurBall
        sta     wCurBall+2
        lda     wNextBall
        sta     wNextBall+2
@join:
        ply
        sty     wPlayer
        plp
        rtl

; ------------------------------------------------------------------------------

; [ InitRound ]  $809E2A
; clears player vars, scans mask, rolls current and next ball

InitRound:
        sty     wPlayer
        lda     #$0000
        sta     wHoldLossCheck,y
        sta     wPlayerState,y
        sta     wRowParity,y
        sta     wAttackSnapshot,y
        sta     wRemovingBalls,y
        sta     wAttackNew,y
        sta     wAttackPending,y
        sta     wForcedShot,y
        jsr     ColorMaskScanSync       ; per-player, not CPU-specific
        jsl     RngNext                 ; RNG advance for FIRST ball
        jsl     RollColor               ; ROLL first ball
        jsl     DemoBallOverride
        sta     wCurBall,y              ; -> $0862 current ball
        jsl     RngNext                 ; RNG advance for SECOND ball
        jsl     RollColor               ; ROLL second ball
        jsl     DemoBallOverride
        sta     wNextBall,y             ; -> $086E next ball
        lda     #$7f00
        sta     wShotX,y
        lda     #$b400
        sta     wShotY,y
        lda     #$6100
        sta     wNextBallX,y
        lda     #$c800
        sta     wNextBallY,y
        rts
