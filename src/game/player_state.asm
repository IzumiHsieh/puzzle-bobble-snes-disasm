; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: player_state.asm                                                     |
; |                                                                            |
; | description: player state machine (states 0-16)                            |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; [ PlayerStateDispatch ]  $809FCB
; state $0852,Y

PlayerStateDispatch:
        php
        phb
        longai
        ldy     wPlayer
        lda     wPlayerState,y
        asl     a
        tax
        jsr     (.loword(PlayerStateTbl),x)
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; $809FDD: pointer table (State00-State16, in order), decoded from the ROM by "make rip"

PlayerStateTbl:
.include "assets/ptr/playerstatetbl.inc"

; ------------------------------------------------------------------------------

; [ CancelShot ]  $809FFF
; the shot is not possible now: back to state 0

CancelShot:
.a16
        lda     #$0000
        sta     wHoldLossCheck,y
        lda     #$0000
        sta     wPlayerState,y
        rts

; ------------------------------------------------------------------------------

; [ State01_Aim ]  $80A00C

; state 1 = shot requested. while the launch is blocked (round start, clear in
; progress...) it goes back to 0. state 2 is written only when the ball leaves
State01_Aim:
        lda     #$ffff
        sta     wHoldLossCheck,y
        lda     wDemoMode
        bne     @shoot
        lda     wTwoBoards
        beq     @checkRoundBusy
        lda     wPlayer
        lsr     a
        inc     a
        and     wRoundResult
        bne     CancelShot
@checkRoundBusy:
        lda     wStartCountdown
        bne     CancelShot
        lda     wClearWait
        bne     CancelShot
        lda     wSignTimer
        bne     CancelShot
@shoot:
        lda     wCpuLevel,y
        beq     @launch
        lda     #$ffff
        sta     wCpuPlanState
@launch:
        lda     #$0003
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        inc     wBossShots              ; shots since last boss drop
        lda     #$0002
        jsl     StartCharacterAnim
        jsl     StartTubeAnim
        jsl     ResetHurry
        lda     wShotTime,y
        lsr     a
        sta     wFlightFrames,y
        lda     wLandingCell,y
        sta     wShotCell,y
        lda     wAimAngle,y
        and     #$007f
        asl     a
        tax
        lda     f:AimTbl2,x
        asl     a
        asl     a
        sta     wShotVelX,y
        lda     f:AimTbl1,x
        asl     a
        asl     a
        sta     wShotVelY,y
        lda     #$0002
        sta     wPlayerState,y

; ------------------------------------------------------------------------------

; [ State02_Flight ]  $80A08F

; only reached from $80A08C, where the shot really happens
State02_Flight:
        lda     wShotY,y
        sec
        sbc     wShotVelY,y
        sta     wShotY,y
        lda     wShotX,y
        sec
        sbc     wShotVelX,y
        cmp     #$5500
        bcs     @checkRightWall
        sbc     #$54ff
        eor     #$ffff
        sec
        adc     #$5500
        pha
        lda     wShotVelX,y
        eor     #$ffff
        inc     a
        sta     wShotVelX,y
        pea     $0000
        pea     $0050
        jsl     AddScore
        lda     #$0005
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        pla
        pla
        pla
@checkRightWall:
        cmp     #$a900
        bcc     @storeX
        sbc     #$a900
        eor     #$ffff
        sec
        adc     #$a900
        pha
        lda     wShotVelX,y
        eor     #$ffff
        inc     a
        sta     wShotVelX,y
        pea     $0000
        pea     $0050
        jsl     AddScore
        lda     #$0005
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        pla
        pla
        pla
@storeX:
        sta     wShotX,y
        lda     wFlightFrames,y
        dec     a
        sta     wFlightFrames,y
        bmi     @arrived
        jmp     @done
@arrived:
        lda     wShotCell,y
        sta     $b4
        jsr     GetCellPosition
        jsl     SetLandingSpot
        lda     wCurBall,y
        cmp     #$0009                  ; normal colors vs special shot ball
        bcc     @normalBall
        jmp     LandWildBall
@normalBall:
        sta     $b4
        phy
        tyx
        inc     wBallCount,x
        jsl     RedrawCell
        ply
        lda     #$e600
        sta     wShotY,y
        ldx     wShotCell,y
        lda     wCurBall,y
        sta     f:wBoard,x
        jsl     StartLandingFlash
        jsr     CountColors             ; count colors before any special fires
        lda     #$0001
        sta     $b6
        jsr     FindAdjacentSpecial
        bcc     @toResolve
        lda     $0896,y
        cmp     #$0009
        bcc     @toResolve
        cmp     #$000c
        beq     @hitBoss
        pha
        pea     $0000
        pea     $1000
        jsl     AddScore
        pla
        pla
        pla
        ldx     $089a,y
        stx     $b4
        pha
        jsr     GetCellPosition
        pla
        phy
        jsl     StartSpecialEffect
        ply
        lda     #$0003
        sta     $089e,y
        lda     #$000e
        sta     wPlayerState,y
        rts
@toResolve:
        lda     #$0003
        sta     wPlayerState,y
@done:
        rts
@hitBoss:
        lda     wBossHits               ; boss hit: count in $0AB0, third one forces drop
        inc     a
        cmp     #$0003
        bcc     @storeBossHits
        lda     #$8000
        sta     wBossShots
        lda     #$0000
@storeBossHits:
        sta     wBossHits
        pea     $0010
        pea     $0000
        jsl     AddScore
        pla
        pla
        lda     #$fffb
        sta     wBossFlash
        dec     wBossHP                 ; boss health -1
        bne     @bossStillAlive
        jsl     StartBossDefeat
        bra     @toResolve
@bossStillAlive:
        jsl     StartBossHit
        bra     @toResolve

; ------------------------------------------------------------------------------

; [ LandWildBall ]  $80A1D8
; ball value >= 9: not placed; removes every ball equal to the first neighbor, or fires that special
; bug: after a special, state 14 is overwritten with 7, so nothing falls. the original game never
; has wild shots and specials together, but a hack might. fix: see "Wild shots and special balls"
; in docs/hacking/levels.md

LandWildBall:
        sta     $b4
        jsl     SpawnPop
        lda     #$e600
        sta     wShotY,y
        jsr     CountColors
        stz     $b6
        jsr     FindAdjacentSpecial
        bcc     @toAfterShot
        lda     $0896,y
        cmp     #$0009
        bcc     @ordinaryNeighbor
        ldx     $089a,y
        stx     $b4
        pha
        jsr     GetCellPosition
        pla
        phy
        jsl     StartSpecialEffect
        ply
        lda     #$0005
        sta     $089e,y
        lda     #$000e
        sta     wPlayerState,y
        bra     @toAfterShot            ; bug: should be rts
@ordinaryNeighbor:
        phy
        phb
        jsl     ClearVisitedOfPlayer
        plb
        ply
        lda     #$00de
        sta     wBallsToDrop,y
        lda     #$000d
        sta     wPlayerState,y
        rts
@toAfterShot:
        lda     #$0007
        sta     wPlayerState,y
        rts

; ------------------------------------------------------------------------------

; [ FindAdjacentSpecial ]  $80A230
; first neighbor holding 9 fire, A thunder, B water, C boss

FindAdjacentSpecial:
        tya
        lsr     a
        xba
        sta     $b4
        lda     wShotCell,y
        and     #$000e
        sta     $b0
        lda     wShotCell,y
        and     #$00f0
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     $b2
        eor     wRowParity,y
        and     #$0001
        ora     $b0
        sta     $b0
        dec     a
        dec     a
        pha
        pei     ($b2)
        jsr     CheckNeighbor
        pla
        pla
        bcs     @done
        lda     $b0
        inc     a
        inc     a
        pha
        pei     ($b2)
        jsr     CheckNeighbor
        pla
        pla
        bcs     @done
        lda     $b0
        dec     a
        pha
        lda     $b2
        dec     a
        pha
        jsr     CheckNeighbor
        pla
        pla
        bcs     @done
        lda     $b0
        inc     a
        pha
        lda     $b2
        dec     a
        pha
        jsr     CheckNeighbor
        pla
        pla
        bcs     @done
        lda     $b0
        dec     a
        pha
        lda     $b2
        inc     a
        pha
        jsr     CheckNeighbor
        pla
        pla
        bcs     @done
        lda     $b0
        inc     a
        pha
        lda     $b2
        inc     a
        pha
        jsr     CheckNeighbor
        pla
        pla
@done:
        rts

; ------------------------------------------------------------------------------

; [ CheckNeighbor ]  $80A2A8

CheckNeighbor:
        lda     $05,s
        bmi     @notFound
        cmp     #$000f
        bcs     @notFound
        lda     $03,s
        bmi     @notFound
        cmp     #$000e
        bcs     @notFound
        asl     a
        asl     a
        asl     a
        asl     a
        ora     $05,s
        ora     $b4
        and     #$01fe
        tax
        lda     f:wBoard,x
        bmi     @notFound
        beq     @notFound
        inc     $b6
        dec     $b6
        beq     @found
        cmp     #$0009
        bcc     @notFound
@found:
        sta     $0896,y
        txa
        sta     $089a,y
        sec
        rts
@notFound:
        clc
        rts

; ------------------------------------------------------------------------------

; [ CountColors ]  $80A2E4
; balls per color on the board -> $097A (8 words)

CountColors:
        phy
        stz     wColorCounts
        stz     wColorCounts+2
        stz     wColorCounts+4
        stz     wColorCounts+6
        stz     wColorCounts+8
        stz     wColorCounts+$0a
        stz     wColorCounts+$0c
        stz     wColorCounts+$0e
        tya
        lsr     a
        xba
        tax
        lda     #$0070
        sta     $b0
@cellLoop:
        lda     f:wBoard,x
        dec     a
        cmp     #$0008
        bcs     @nextCell
        asl     a
        tay
        lda     wColorCounts,y
        inc     a
        sta     wColorCounts,y
@nextCell:
        inx
        inx
        dec     $b0
        bne     @cellLoop
        ply
        rts

; ------------------------------------------------------------------------------

; [ State13_RemoveChain ]  $80A321

State13_RemoveChain:
        lda     #$0001
        sta     wRemovingBalls,y
        lda     wPlayer
        lsr     a
        xba
        ora     wBallsToDrop,y
        tax
@scanLoop:
        lda     f:wBoard,x
        cmp     $0896,y
        bne     @nextCell
        phx
        pha
        lda     #$0000
        sta     f:wBoard,x
        stx     $b4
        jsr     GetCellPosition
        pla
        sta     $b4
        jsl     SpawnPop
        jsl     SpawnBallSprite
        stz     $b4
        phy
        tyx
        dec     wBallCount,x
        jsl     RedrawCell
        ply
        lda     wAttackNew,y
        inc     a
        inc     a
        sta     wAttackNew,y
        plx
        txa
        and     #$00fe
        beq     @scanDone
        dec     a
        dec     a
        sta     wBallsToDrop,y
        rts
@nextCell:
        txa
        and     #$00fe
        beq     @scanDone
        dex
        dex
        bra     @scanLoop
@scanDone:
        lda     #$0005
        sta     wPlayerState,y
        rts

; ------------------------------------------------------------------------------

; [ State14_S14 ]  $80A384

State14_S14:
        lda     wEffectBusy
        bne     @done
        lda     $089e,y
        cmp     #$0003
        bne     @setState
        ldx     wShotCell,y
        lda     wCurBall,y
        phy
        stx     $b0
        sta     $b2
        jsl     CountMatchGroup         ; match check after a special, from the landing cell
        ply
        lda     $b4
        cmp     #$0003
        bcs     PopGroup
        lda     #$0005
@setState:
        sta     wPlayerState,y
@done:
        rts

; ------------------------------------------------------------------------------

; [ State03_Resolve ]  $80A3AF

State03_Resolve:
        ldx     wShotCell,y
        lda     wCurBall,y
        phy
        stx     $b0
        sta     $b2
        jsl     CountMatchGroup
        ply
        lda     $b4
        cmp     #$0003
        bcc     NothingToPop

PopGroup:
        jsl     AddPopScore
        lda     #$0006
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        lda     #$000b
        sta     wDelaySoundId
        lda     #$000a
        sta     wDelaySoundTimer
        lda     #$00de
        sta     wBallsToDrop,y
        lda     #$0004
        sta     wPlayerState,y
        rts

NothingToPop:
        lda     #$0007
        sta     wPlayerState,y
        rts

; ------------------------------------------------------------------------------

; [ State07_AfterShot ]  $80A3FA

State07_AfterShot:
        lda     #$0000
        sta     wHoldLossCheck,y
        lda     #$0000
        sta     wRemovingBalls,y
        lda     wDemoMode
        dec     a
        bne     @notDemo
        jmp     EndCeilingDrop
@notDemo:
        lda     wBossFlag
        beq     @notBoss
        jmp     EndCeilingDrop
@notBoss:
        lda     wDropCountdown,y
        dec     a
        sta     wDropCountdown,y
        beq     @dropCeiling
        jmp     EndCeilingDrop
@dropCeiling:
        lda     #$000a
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        jsr     SetDropCountdown
        phy
        jsl     CeilingDrop
        jsl     ScrollBoardDown
        ply
        lda     wSurvival               ; survival and 2P: add a new top row
        bne     @addTopRow
        lda     wTwoBoards
        beq     EndCeilingDrop
@addTopRow:
        lda     wRowParity,y
        beq     @haveParity
        lda     #$0002
@haveParity:
        eor     #$0002
        clc
        adc     #$000c
        sta     wBallsToDrop,y          ; 14 = 8 balls, 12 = 7 balls (by parity)
        lsr     a
        inc     a
        adc     wBallCount,y
        sta     wBallCount,y
        lda     #$0008
        sta     wPlayerState,y
        rts

; ------------------------------------------------------------------------------

; [ State08_NewTopRow ]  $80A46B

State08_NewTopRow:
        jsl     RollColorFixedMask      ; one ball per frame, right to left
        pha
        lda     wBallsToDrop,y
        pha
        sta     $b4
        jsr     GetCellPosition
        lda     $03,s
        sta     $b4
        phy
        jsl     RedrawCell
        ply
        lda     wPlayer
        lsr     a
        xba
        ora     $01,s
        tax
        lda     $03,s
        sta     f:wBoard,x
        pla
        pla
        lda     wBallsToDrop,y
        dec     a
        dec     a
        sta     wBallsToDrop,y
        bpl     CeilingDropReturn

EndCeilingDrop:
        lda     #$0000
        sta     wBallsToDrop,y
        lda     #$0009
        sta     wPlayerState,y

CeilingDropReturn:
        rts

; ------------------------------------------------------------------------------

; [ ColorMaskScanSync ]  $80A4AA
; Runs the color mask scan (color_mask.asm) to completion in one call, with no
; frame pacing or yield. Called once per player from InitRound (round_init.asm)
; at round start -- for every player, human or CPU-driven alike. This is not
; CPU-specific code, and it has nothing to do with the CPU planner
; (cpu_player.asm).
; State09_BoardScan below is the frame-paced version used mid-round.

ColorMaskScanSync:
        phy
        jsl     MaskScanStart
        bcc     @scanFinished
@resumeLoop:
        jsl     MaskScanResume
        bcs     @resumeLoop
@scanFinished:
        ply
        lda     $b4
        sta     wColorMask,y
        jsr     CountBits
        sta     wColorCountBonus,y
        jsr     SetDropCountdown
        rts

; ------------------------------------------------------------------------------

; [ State09_BoardScan ]  $80A4C7
; The frame-paced color mask scan, run as part of every player's normal
; state machine (human or CPU-driven) -- see ColorMaskScanSync above.

State09_BoardScan:
        phy
        lda     wBallsToDrop,y
        bne     @resumeScan
        inc     a
        sta     wBallsToDrop,y
        jsl     MaskScanStart
        bra     @checkScan
@resumeScan:
        lda     $089a,y
        sta     $b4
        lda     $089e,y
        sta     $ba
        jsl     MaskScanResume
@checkScan:
        ply
        bcc     @scanFinished
        lda     $b4
        sta     $089a,y
        lda     $ba
        sta     $089e,y
        rts
@scanFinished:
        lda     $b4
        beq     @maskStored
        sta     wColorMask,y
        jsr     CountBits
        sta     wColorCountBonus,y
@maskStored:
        lda     wDropCountdown,y
        bne     @toAttack
        jsr     SetDropCountdown
@toAttack:
        lda     #$000a
        sta     wPlayerState,y
        rts

; ------------------------------------------------------------------------------

; [ State10_Attack ]  $80A50F

State10_Attack:
        phy
        tya
        eor     #$0002
        tay
        lda     wAttackSnapshot,y
        lsr     a
        beq     @haveCount
        lda     wAttackPending,y
        cmp     #$000e
        bcc     @fewerThan14
        sbc     #$000e
        sta     wAttackPending,y
        tya
        eor     #$0002
        tay
        lda     #$ffff
        sta     $0896,y
        lda     #$000e
        bra     @haveCount
@fewerThan14:
        pha
        and     #$0001
        sta     wAttackPending,y
        tya
        eor     #$0002
        tay
        lda     #$0000
        sta     $0896,y
        pla
        and     #$fffe
@haveCount:
        ply
        lsr     a
        beq     EndAttackDrop
        bra     StartAttackDrop

StartBossDrop:
        lda     #$0000                  ; boss drop: 4 balls
        sta     $0896,y
        lda     #$0004
        sta     wBossFlag

StartAttackDrop:
        sta     wBallsToDrop,y
        lda     #$0000
        sta     $089a,y
        jsr     ClearRisingBalls
        lda     #$0010
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        lda     #$0008
        sta     wDelaySoundId
        lda     #$000a
        sta     wDelaySoundTimer

; ------------------------------------------------------------------------------

; [ State11_AttackDrop ]  $80A589

State11_AttackDrop:
        lda     wBallsToDrop,y
        beq     @checkFalling
        dec     a
        sta     wBallsToDrop,y
        jsr     DropBallFromBelow
@checkFalling:
        jsr     UpdateRisingBalls
        lda     $b8
        beq     EndAttackDrop
        lda     #$000b
        sta     wPlayerState,y
        rts

EndAttackDrop:
        lda     wBossFlag
        beq     State12_NextBall
        bmi     State12_NextBall
        lda     #$ffff
        sta     wBossFlag
        lda     #$0010
        sta     wPlayerState,y
        rts

; ------------------------------------------------------------------------------

; [ State12_NextBall ]  $80A5B7

State12_NextBall:
        lda     #$7f00
        sta     wShotX,y
        lda     #$b400
        sta     wShotY,y
        lda     #$5500
        sta     wNextBallX,y
        lda     #$c800
        sta     wNextBallY,y
        lda     wClearTimer
        bne     @advanceQueue
        lda     #$0000
        jsl     StartCharacterAnim
@advanceQueue:
        lda     wNextBall,y
        sta     wCurBall,y              ; next ball becomes current ($086E -> $0862)
        lda     wWildBallPending
        beq     @rollNext
        stz     wWildBallPending
        lda     #$000c                  ; $0A5E set: next ball is $0C (wild)
        bra     @storeNext
@rollNext:
        jsl     RollColor               ; ROLL the new next ball (no RngNext call here)
        jsl     DemoBallOverride
@storeNext:
        sta     wNextBall,y             ; -> $086E next ball
        lda     #$0010
        sta     wPlayerState,y
        lda     wSurvival
        bne     SurvivalRefillCheck

SurvivalRefillReturn:
        rts

; ------------------------------------------------------------------------------

; [ SurvivalRefillCheck ]  $80A605
; survival: if ball count $08A2 == 1, lower $0A46 by 2 and add 4 random rows (state 15)
; in survival wBallCount is balls + 1 (see game_loop), so 1 = empty board
SurvivalRefillCheck:
        lda     wBallCount,y
        dec     a
        bne     SurvivalRefillReturn
        phx
        phy
        jsl     ShowSurvivalBonus
        ply
        plx
        lda     wSurvivalDropShots
        dec     a
        beq     @clampDropShots
        dec     a
        cmp     #$0002
        bcs     @storeDropShots
@clampDropShots:
        lda     #$0002
@storeDropShots:
        sta     wSurvivalDropShots
        lda     #$0000
        sta     wBallsToDrop,y
        sta     $0896,y
        lda     #$000f
        sta     wPlayerState,y
        rts

; ------------------------------------------------------------------------------

; [ State15_SurvivalRefill ]  $80A635
;
; wPlayerState = 15. $0896 is a counter, +2 per frame:
;   $00-$ee  wait (120 frames)
;   $f0      call HideSign (does not clear the board)
;   $f2-$130 one cell per frame, board offsets $00-$3e (rows 0-3, 30 balls,
;            the unused word of 7-ball rows is skipped)
;   $132     go to state 16
; runs only on an empty board; each ball written is counted, so the +1 offset stays
State15_SurvivalRefill:
        lda     #$0000                  ; refill: overwrites offsets $00-$3F with (rng & 7)+1
        sta     wHoldLossCheck,y
        lda     $0896,y
        cmp     #$00f0
        bcc     @nextCell
        bne     @placeBall
        phx
        phy
        jsl     HideSign
        ply
        plx
        bra     @nextCell
@placeBall:
        sec
        sbc     #$00f2
        sta     wBallsToDrop,y
        lda     wRowParity,y
        beq     @haveParity
        lda     #$0010
@haveParity:
        eor     wBallsToDrop,y
        and     #$0010
        beq     @rollBall
        lda     wBallsToDrop,y
        and     #$000f
        cmp     #$000e
        beq     @nextCell
@rollBall:
        jsl     RngNext
        and     #$0007
        inc     a
        pha
        phy
        pha
        lda     wBallsToDrop,y
        sta     $b4
        jsr     GetCellPosition
        pla
        sta     $b4
        jsl     RedrawCell
        ply
        tya
        lsr     a
        xba
        ora     wBallsToDrop,y
        tax
        pla
        sta     f:wBoard,x
        tyx
        inc     wBallCount,x
@nextCell:
        lda     $0896,y
        inc     a
        inc     a
        sta     $0896,y
        cmp     #$0132
        beq     @refillDone
        rts
@refillDone:
        lda     #$0010
        sta     wPlayerState,y

; ------------------------------------------------------------------------------

; [ State16_BossCheck ]  $80A6B0

State16_BossCheck:
        lda     #$0000
        sta     wHoldLossCheck,y
        lda     wBossFlag
        bne     @bossStage
        lda     wCpuLevel,y
        beq     @toIdle
        stz     wCpuPlanState
        bra     @toIdle
@bossStage:
        lda     wBossHP
        bne     @bossAlive
        jsl     BossClearUpdate         ; board-clear cinematic; ends with FindFloating.
                                        ; bug: it changes y, see docs/glitches/small-bugs.md
        bra     @stayInState
@bossAlive:
        lda     wBossShots              ; drop after $0AAE >= 8
        cmp     #$0008
        bcc     @toIdle
        lda     wBossAttack
        bmi     @bossAttack
        bne     @stayInState
        jsl     StartBossAttack
@stayInState:
        lda     #$0010
        sta     wPlayerState,y
        rts
@bossAttack:
        stz     wBossAttack
        stz     wBossShots
        jmp     StartBossDrop
@toIdle:
        lda     #$0000
        sta     wPlayerState,y

; ------------------------------------------------------------------------------

; [ State00_Idle ]  $80A6F9

State00_Idle:
        lda     #$0000
        sta     wHoldLossCheck,y
        tya
        eor     #$0002
        tay
        lda     wAttackPending,y
        sta     wAttackSnapshot,y
        tya
        eor     #$0002
        tay
        lda     wForcedShot,y
        beq     @done
        lda     #$0000
        sta     wForcedShot,y
        lda     #$0001
        sta     wPlayerState,y
        jmp     State01_Aim
@done:
        rts

; ------------------------------------------------------------------------------

; [ State04_S04 ]  $80A724

State04_S04:
        lda     #$0001
        sta     wRemovingBalls,y
        lda     wPlayer
        lsr     a
        xba
        ora     wBallsToDrop,y
        tax
@scanLoop:
        lda     f:wBoardVisited,x
        beq     @nextCell
        lda     f:wBoard,x
        phx
        pha
        lda     #$0000
        sta     f:wBoard,x
        stx     $b4
        jsr     GetCellPosition
        pla
        sta     $b4
        jsl     CountForWildBall
        jsl     SpawnPop
        jsl     SpawnBallSprite
        stz     $b4
        phy
        tyx
        dec     wBallCount,x
        jsl     CountRemovedBall
        jsl     RedrawCell
        ply
        lda     wAttackNew,y
        inc     a
        inc     a
        sta     wAttackNew,y
        plx
        txa
        and     #$00fe
        beq     @scanDone
        dec     a
        dec     a
        sta     wBallsToDrop,y
        rts
@nextCell:
        txa
        and     #$00fe
        beq     @scanDone
        dex
        dex
        bra     @scanLoop
@scanDone:
        jsr     TakePopAttackCost
        lda     #$0005
        sta     wPlayerState,y
        rts

; ------------------------------------------------------------------------------

; [ State05_MarkFloating ]  $80A793

State05_MarkFloating:
        phy
        jsl     FindFloating
        ply
        lda     #$00de                  ; start scan at offset $DE (row 13, word 7)
        sta     wBallsToDrop,y
        lda     #$0000
        sta     $0896,y
        sta     $089a,y
        lda     #$0006
        sta     wPlayerState,y
        rts

; ------------------------------------------------------------------------------

; [ State06_DropFloating ]  $80A7AF

State06_DropFloating:
        lda     wPlayer
        lsr     a
        xba
        ora     wBallsToDrop,y
        tax
@scanLoop:
        lda     f:wBoardVisited,x       ; still marked = floating
        beq     @nextCell
        phx
        pha
        lda     $089a,y
        bne     @removeBall
        lda     #$0007
        sta     $089a,y
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        lda     #$000c
        sta     wDelaySoundId
        lda     #$000a
        sta     wDelaySoundTimer
@removeBall:
        lda     #$0000
        sta     f:wBoard,x              ; remove from board
        stx     $b4
        jsr     GetCellPosition
        pla
        sta     $b4
        jsl     CountForWildBall        ; count toward wild ball
        jsl     SpawnFallingBall
        stz     $b4
        phy
        tyx
        dec     wBallCount,x            ; ball count -1
        jsl     CountRemovedBall
        inc     $0896,x                 ; number fallen this shot
        jsl     RedrawCell
        ply
        jsr     AddFallAttack
        plx
        txa
        and     #$00fe
        beq     @scanDone
        dec     a
        dec     a
        sta     wBallsToDrop,y          ; one ball per frame: save offset and return
        rts
@nextCell:
        txa
        and     #$00fe
        beq     @scanDone
        dex
        dex
        bra     @scanLoop
@scanDone:
        lda     $0896,y
        jsl     AddFallScore                ; all scanned: award fall bonus
        lda     #$0007
        sta     wPlayerState,y
        rts
