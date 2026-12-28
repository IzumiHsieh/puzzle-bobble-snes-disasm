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

; [ L_809FFF ]  $809FFF

L_809FFF:
.a16
        lda     #$0000
        sta     $084e,y
        lda     #$0000
        sta     wPlayerState,y
        rts

; ------------------------------------------------------------------------------

; [ State01_Aim ]  $80A00C

; state 1 = shot requested. it stays here while the launch is blocked (round
; start, clear in progress...). state 2 is written only when the ball leaves
State01_Aim:
        lda     #$ffff
        sta     $084e,y
        lda     wDemoMode
        bne     @a035
        lda     wTwoBoards
        beq     @a026
        lda     wPlayer
        lsr     a
        inc     a
        and     wRoundResult
        bne     L_809FFF
@a026:
        lda     $098c
        bne     L_809FFF
        lda     wClearWait
        bne     L_809FFF
        lda     $0aec
        bne     L_809FFF
@a035:
        lda     wCpuLevel,y
        beq     @a040
        lda     #$ffff
        sta     $0ac0
@a040:
        lda     #$0003
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        inc     wBossShots              ; shots since last boss drop
        lda     #$0002
        jsl     L_80EA3D
        jsl     L_80EDBE
        jsl     L_80EDD8
        lda     wShotTime,y
        lsr     a
        sta     $0886,y
        lda     wLandingCell,y
        sta     $087e,y
        lda     wAimAngle,y
        and     #$007f
        asl     a
        tax
        lda     f:AimTbl2,x
        asl     a
        asl     a
        sta     $0872,y
        lda     f:AimTbl1,x
        asl     a
        asl     a
        sta     $0876,y
        lda     #$0002
        sta     wPlayerState,y

; ------------------------------------------------------------------------------

; [ State02_Flight ]  $80A08F

; only reached from $80A08C, where the shot really happens
State02_Flight:
        lda     $085e,y
        sec
        sbc     $0876,y
        sta     $085e,y
        lda     $085a,y
        sec
        sbc     $0872,y
        cmp     #$5500
        bcs     @a0d7
        sbc     #$54ff
        eor     #$ffff
        sec
        adc     #$5500
        pha
        lda     $0872,y
        eor     #$ffff
        inc     a
        sta     $0872,y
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
@a0d7:
        cmp     #$a900
        bcc     @a10e
        sbc     #$a900
        eor     #$ffff
        sec
        adc     #$a900
        pha
        lda     $0872,y
        eor     #$ffff
        inc     a
        sta     $0872,y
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
@a10e:
        sta     $085a,y
        lda     $0886,y
        dec     a
        sta     $0886,y
        bmi     @a11d
        jmp     @a19f
@a11d:
        lda     $087e,y
        sta     $b4
        jsr     L_80A85A
        jsl     L_80FC17
        lda     wCurBall,y
        cmp     #$0009                  ; normal colors vs special shot ball
        bcc     @a134
        jmp     LandWildBall
@a134:
        sta     $b4
        phy
        tyx
        inc     wBallCount,x
        jsl     RedrawCell
        ply
        lda     #$e600
        sta     $085e,y
        ldx     $087e,y
        lda     wCurBall,y
        sta     f:wBoard,x
        jsl     L_80FC30
        jsr     CountColors             ; count colors before any special fires
        lda     #$0001
        sta     $b6
        jsr     FindAdjacentSpecial
        bcc     @a199
        lda     $0896,y
        cmp     #$0009
        bcc     @a199
        cmp     #$000c
        beq     @a1a0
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
        jsr     L_80A85A
        pla
        phy
        jsl     StartSpecialEffect
        ply
        lda     #$0003
        sta     $089e,y
        lda     #$000e
        sta     wPlayerState,y
        rts
@a199:
        lda     #$0003
        sta     wPlayerState,y
@a19f:
        rts
@a1a0:
        lda     wBossHits               ; boss hit: count in $0AB0, third one forces drop
        inc     a
        cmp     #$0003
        bcc     @a1b2
        lda     #$8000
        sta     wBossShots
        lda     #$0000
@a1b2:
        sta     wBossHits
        pea     $0010
        pea     $0000
        jsl     AddScore
        pla
        pla
        lda     #$fffb
        sta     $0ab4
        dec     wBossHP                 ; boss health -1
        bne     @a1d2
        jsl     L_85EFA9
        bra     @a199
@a1d2:
        jsl     L_85EFC4
        bra     @a199

; ------------------------------------------------------------------------------

; [ LandWildBall ]  $80A1D8
; ball value >= 9: not placed; removes every ball equal to the first neighbor, or fires that special

LandWildBall:
        sta     $b4
        jsl     L_80E099
        lda     #$e600
        sta     $085e,y
        jsr     CountColors
        stz     $b6
        jsr     FindAdjacentSpecial
        bcc     @a229
        lda     $0896,y
        cmp     #$0009
        bcc     @a214
        ldx     $089a,y
        stx     $b4
        pha
        jsr     L_80A85A
        pla
        phy
        jsl     StartSpecialEffect
        ply
        lda     #$0005
        sta     $089e,y
        lda     #$000e
        sta     wPlayerState,y
        bra     @a229
@a214:
        phy
        phb
        jsl     L_80D44A
        plb
        ply
        lda     #$00de
        sta     wBallsToDrop,y
        lda     #$000d
        sta     wPlayerState,y
        rts
@a229:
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
        lda     $087e,y
        and     #$000e
        sta     $b0
        lda     $087e,y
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
        bcs     @a2a7
        lda     $b0
        inc     a
        inc     a
        pha
        pei     ($b2)
        jsr     CheckNeighbor
        pla
        pla
        bcs     @a2a7
        lda     $b0
        dec     a
        pha
        lda     $b2
        dec     a
        pha
        jsr     CheckNeighbor
        pla
        pla
        bcs     @a2a7
        lda     $b0
        inc     a
        pha
        lda     $b2
        dec     a
        pha
        jsr     CheckNeighbor
        pla
        pla
        bcs     @a2a7
        lda     $b0
        dec     a
        pha
        lda     $b2
        inc     a
        pha
        jsr     CheckNeighbor
        pla
        pla
        bcs     @a2a7
        lda     $b0
        inc     a
        pha
        lda     $b2
        inc     a
        pha
        jsr     CheckNeighbor
        pla
        pla
@a2a7:
        rts

; ------------------------------------------------------------------------------

; [ CheckNeighbor ]  $80A2A8

CheckNeighbor:
        lda     $05,s
        bmi     @a2e2
        cmp     #$000f
        bcs     @a2e2
        lda     $03,s
        bmi     @a2e2
        cmp     #$000e
        bcs     @a2e2
        asl     a
        asl     a
        asl     a
        asl     a
        ora     $05,s
        ora     $b4
        and     #$01fe
        tax
        lda     f:wBoard,x
        bmi     @a2e2
        beq     @a2e2
        inc     $b6
        dec     $b6
        beq     @a2d9
        cmp     #$0009
        bcc     @a2e2
@a2d9:
        sta     $0896,y
        txa
        sta     $089a,y
        sec
        rts
@a2e2:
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
@a306:
        lda     f:wBoard,x
        dec     a
        cmp     #$0008
        bcs     @a319
        asl     a
        tay
        lda     wColorCounts,y
        inc     a
        sta     wColorCounts,y
@a319:
        inx
        inx
        dec     $b0
        bne     @a306
        ply
        rts

; ------------------------------------------------------------------------------

; [ State13_RemoveChain ]  $80A321

State13_RemoveChain:
        lda     #$0001
        sta     $08e6,y
        lda     wPlayer
        lsr     a
        xba
        ora     wBallsToDrop,y
        tax
@a330:
        lda     f:wBoard,x
        cmp     $0896,y
        bne     @a373
        phx
        pha
        lda     #$0000
        sta     f:wBoard,x
        stx     $b4
        jsr     L_80A85A
        pla
        sta     $b4
        jsl     L_80E099
        jsl     SpawnBallSprite
        stz     $b4
        phy
        tyx
        dec     wBallCount,x
        jsl     RedrawCell
        ply
        lda     $08ea,y
        inc     a
        inc     a
        sta     $08ea,y
        plx
        txa
        and     #$00fe
        beq     @a37d
        dec     a
        dec     a
        sta     wBallsToDrop,y
        rts
@a373:
        txa
        and     #$00fe
        beq     @a37d
        dex
        dex
        bra     @a330
@a37d:
        lda     #$0005
        sta     wPlayerState,y
        rts

; ------------------------------------------------------------------------------

; [ State14_S14 ]  $80A384

State14_S14:
        lda     $0a18
        bne     @a3ae
        lda     $089e,y
        cmp     #$0003
        bne     @a3ab
        ldx     $087e,y
        lda     wCurBall,y
        phy
        stx     $b0
        sta     $b2
        jsl     CountMatchGroup         ; match check after a special, from the landing cell
        ply
        lda     $b4
        cmp     #$0003
        bcs     L_80A3C6
        lda     #$0005
@a3ab:
        sta     wPlayerState,y
@a3ae:
        rts

; ------------------------------------------------------------------------------

; [ State03_Resolve ]  $80A3AF

State03_Resolve:
        ldx     $087e,y
        lda     wCurBall,y
        phy
        stx     $b0
        sta     $b2
        jsl     CountMatchGroup
        ply
        lda     $b4
        cmp     #$0003
        bcc     L_80A3F3

L_80A3C6:
        jsl     L_85BD10
        lda     #$0006
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        lda     #$000b
        sta     $0832
        lda     #$000a
        sta     $0830
        lda     #$00de
        sta     wBallsToDrop,y
        lda     #$0004
        sta     wPlayerState,y
        rts

L_80A3F3:
        lda     #$0007
        sta     wPlayerState,y
        rts

; ------------------------------------------------------------------------------

; [ State07_AfterShot ]  $80A3FA

State07_AfterShot:
        lda     #$0000
        sta     $084e,y
        lda     #$0000
        sta     $08e6,y
        lda     wDemoMode
        dec     a
        bne     @a40f
        jmp     L_80A49D
@a40f:
        lda     wBossFlag
        beq     @a417
        jmp     L_80A49D
@a417:
        lda     wDropCountdown,y
        dec     a
        sta     wDropCountdown,y
        beq     @a423
        jmp     L_80A49D
@a423:
        lda     #$000a
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        jsr     L_80AAE0
        phy
        jsl     CeilingDrop
        jsl     L_80829A
        ply
        lda     wSurvival               ; survival and 2P: add a new top row
        bne     @a44a
        lda     wTwoBoards
        beq     L_80A49D
@a44a:
        lda     wRowParity,y
        beq     @a452
        lda     #$0002
@a452:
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
        jsr     L_80A85A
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
        bpl     L_80A4A9

L_80A49D:
        lda     #$0000
        sta     wBallsToDrop,y
        lda     #$0009
        sta     wPlayerState,y

L_80A4A9:
        rts

; ------------------------------------------------------------------------------

; [ L_80A4AA ]  $80A4AA

L_80A4AA:
        phy
        jsl     MaskScanStart
        bcc     @a4b7
@a4b1:
        jsl     MaskScanResume
        bcs     @a4b1
@a4b7:
        ply
        lda     $b4
        sta     wColorMask,y
        jsr     L_80A88D
        sta     $08b2,y
        jsr     L_80AAE0
        rts

; ------------------------------------------------------------------------------

; [ State09_BoardScan ]  $80A4C7

State09_BoardScan:
        phy
        lda     wBallsToDrop,y
        bne     @a4d7
        inc     a
        sta     wBallsToDrop,y
        jsl     MaskScanStart
        bra     @a4e5
@a4d7:
        lda     $089a,y
        sta     $b4
        lda     $089e,y
        sta     $ba
        jsl     MaskScanResume
@a4e5:
        ply
        bcc     @a4f3
        lda     $b4
        sta     $089a,y
        lda     $ba
        sta     $089e,y
        rts
@a4f3:
        lda     $b4
        beq     @a500
        sta     wColorMask,y
        jsr     L_80A88D
        sta     $08b2,y
@a500:
        lda     wDropCountdown,y
        bne     @a508
        jsr     L_80AAE0
@a508:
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
        lda     $08f2,y
        lsr     a
        beq     @a54f
        lda     $08ee,y
        cmp     #$000e
        bcc     @a539
        sbc     #$000e
        sta     $08ee,y
        tya
        eor     #$0002
        tay
        lda     #$ffff
        sta     $0896,y
        lda     #$000e
        bra     @a54f
@a539:
        pha
        and     #$0001
        sta     $08ee,y
        tya
        eor     #$0002
        tay
        lda     #$0000
        sta     $0896,y
        pla
        and     #$fffe
@a54f:
        ply
        lsr     a
        beq     L_80A5A3
        bra     L_80A561

L_80A555:
        lda     #$0000                  ; boss drop: 4 balls
        sta     $0896,y
        lda     #$0004
        sta     wBossFlag

L_80A561:
        sta     wBallsToDrop,y
        lda     #$0000
        sta     $089a,y
        jsr     L_80A9C9
        lda     #$0010
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        lda     #$0008
        sta     $0832
        lda     #$000a
        sta     $0830

; ------------------------------------------------------------------------------

; [ State11_AttackDrop ]  $80A589

State11_AttackDrop:
        lda     wBallsToDrop,y
        beq     @a595
        dec     a
        sta     wBallsToDrop,y
        jsr     DropBallFromBelow
@a595:
        jsr     L_80AA3C
        lda     $b8
        beq     L_80A5A3
        lda     #$000b
        sta     wPlayerState,y
        rts

L_80A5A3:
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
        sta     $085a,y
        lda     #$b400
        sta     $085e,y
        lda     #$5500
        sta     $0866,y
        lda     #$c800
        sta     $086a,y
        lda     wClearTimer
        bne     @a5db
        lda     #$0000
        jsl     L_80EA3D
@a5db:
        lda     wNextBall,y
        sta     wCurBall,y              ; next ball becomes current ($086E -> $0862)
        lda     wWildBallPending
        beq     @a5ee
        stz     wWildBallPending
        lda     #$000c                  ; $0A5E set: next ball is $0C (wild)
        bra     @a5f6
@a5ee:
        jsl     RollColor               ; ROLL the new next ball (no RngNext call here)
        jsl     L_85EE5B
@a5f6:
        sta     wNextBall,y             ; -> $086E next ball
        lda     #$0010
        sta     wPlayerState,y
        lda     wSurvival
        bne     SurvivalRefillCheck

L_80A604:
        rts

; ------------------------------------------------------------------------------

; [ SurvivalRefillCheck ]  $80A605
; survival: if ball count $08A2 == 1, lower $0A46 by 2 and add 4 random rows (state 15)
; in survival wBallCount is balls + 1 (see game_loop), so 1 = empty board
SurvivalRefillCheck:
        lda     wBallCount,y
        dec     a
        bne     L_80A604
        phx
        phy
        jsl     L_8CF0D4
        ply
        plx
        lda     wSurvivalDropShots
        dec     a
        beq     @a61f
        dec     a
        cmp     #$0002
        bcs     @a622
@a61f:
        lda     #$0002
@a622:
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
;   $f0      call L_80EEB6 (does not clear the board)
;   $f2-$130 one cell per frame, board offsets $00-$3e (rows 0-3, 30 balls,
;            the unused word of 7-ball rows is skipped)
;   $132     go to state 16
; runs only on an empty board; each ball written is counted, so the +1 offset stays
State15_SurvivalRefill:
        lda     #$0000                  ; refill: overwrites offsets $00-$3F with (rng & 7)+1
        sta     $084e,y
        lda     $0896,y
        cmp     #$00f0
        bcc     @a69c
        bne     @a64f
        phx
        phy
        jsl     L_80EEB6
        ply
        plx
        bra     @a69c
@a64f:
        sec
        sbc     #$00f2
        sta     wBallsToDrop,y
        lda     wRowParity,y
        beq     @a65e
        lda     #$0010
@a65e:
        eor     wBallsToDrop,y
        and     #$0010
        beq     @a671
        lda     wBallsToDrop,y
        and     #$000f
        cmp     #$000e
        beq     @a69c
@a671:
        jsl     RngNext
        and     #$0007
        inc     a
        pha
        phy
        pha
        lda     wBallsToDrop,y
        sta     $b4
        jsr     L_80A85A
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
@a69c:
        lda     $0896,y
        inc     a
        inc     a
        sta     $0896,y
        cmp     #$0132
        beq     @a6aa
        rts
@a6aa:
        lda     #$0010
        sta     wPlayerState,y

; ------------------------------------------------------------------------------

; [ State16_BossCheck ]  $80A6B0

State16_BossCheck:
        lda     #$0000
        sta     $084e,y
        lda     wBossFlag
        bne     @a6c5
        lda     wCpuLevel,y
        beq     @a6f3
        stz     $0ac0
        bra     @a6f3
@a6c5:
        lda     wBossHP
        bne     @a6d0
        jsl     L_8CF98A
        bra     @a6e3
@a6d0:
        lda     wBossShots              ; drop after $0AAE >= 8
        cmp     #$0008
        bcc     @a6f3
        lda     $0ab2
        bmi     @a6ea
        bne     @a6e3
        jsl     L_85EF94
@a6e3:
        lda     #$0010
        sta     wPlayerState,y
        rts
@a6ea:
        stz     $0ab2
        stz     wBossShots
        jmp     L_80A555
@a6f3:
        lda     #$0000
        sta     wPlayerState,y

; ------------------------------------------------------------------------------

; [ State00_Idle ]  $80A6F9

State00_Idle:
        lda     #$0000
        sta     $084e,y
        tya
        eor     #$0002
        tay
        lda     $08ee,y
        sta     $08f2,y
        tya
        eor     #$0002
        tay
        lda     $08f6,y
        beq     @a723
        lda     #$0000
        sta     $08f6,y
        lda     #$0001
        sta     wPlayerState,y
        jmp     State01_Aim
@a723:
        rts

; ------------------------------------------------------------------------------

; [ State04_S04 ]  $80A724

State04_S04:
        lda     #$0001
        sta     $08e6,y
        lda     wPlayer
        lsr     a
        xba
        ora     wBallsToDrop,y
        tax
@a733:
        lda     f:wBoardVisited,x
        beq     @a77f
        lda     f:wBoard,x
        phx
        pha
        lda     #$0000
        sta     f:wBoard,x
        stx     $b4
        jsr     L_80A85A
        pla
        sta     $b4
        jsl     CountForWildBall
        jsl     L_80E099
        jsl     SpawnBallSprite
        stz     $b4
        phy
        tyx
        dec     wBallCount,x
        jsl     L_85E8B5
        jsl     RedrawCell
        ply
        lda     $08ea,y
        inc     a
        inc     a
        sta     $08ea,y
        plx
        txa
        and     #$00fe
        beq     @a789
        dec     a
        dec     a
        sta     wBallsToDrop,y
        rts
@a77f:
        txa
        and     #$00fe
        beq     @a789
        dex
        dex
        bra     @a733
@a789:
        jsr     L_80AB2B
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
@a7b8:
        lda     f:wBoardVisited,x       ; still marked = floating
        beq     @a81e
        phx
        pha
        lda     $089a,y
        bne     @a7e4
        lda     #$0007
        sta     $089a,y
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        lda     #$000c
        sta     $0832
        lda     #$000a
        sta     $0830
@a7e4:
        lda     #$0000
        sta     f:wBoard,x              ; remove from board
        stx     $b4
        jsr     L_80A85A
        pla
        sta     $b4
        jsl     CountForWildBall        ; count toward wild ball
        jsl     L_80DD2B
        stz     $b4
        phy
        tyx
        dec     wBallCount,x            ; ball count -1
        jsl     L_85E8B5
        inc     $0896,x                 ; number fallen this shot
        jsl     RedrawCell
        ply
        jsr     L_80AB62
        plx
        txa
        and     #$00fe
        beq     @a828
        dec     a
        dec     a
        sta     wBallsToDrop,y          ; one ball per frame: save offset and return
        rts
@a81e:
        txa
        and     #$00fe
        beq     @a828
        dex
        dex
        bra     @a7b8
@a828:
        lda     $0896,y
        jsl     L_85BDBC                ; all scanned: award fall bonus
        lda     #$0007
        sta     wPlayerState,y
        rts
