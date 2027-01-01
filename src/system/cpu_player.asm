; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: cpu_player.asm                                                       |
; |                                                                            |
; | description: VS CPU player logic                                           |
; +----------------------------------------------------------------------------+

.segment "system_code"

; ------------------------------------------------------------------------------

; $85F64A-$85F654 (11 bytes)

CpuCharacterTbl:
        .incbin "assets/data/bank_85/85f64a.bin"

; ------------------------------------------------------------------------------

; $0ac6/$0ac8/$0acc/$0ace are generic planner scratch (like $b0/$b2
; elsewhere in this file): the same four addresses are reused with a
; different meaning in each plan state. Rather than one name that would be
; wrong everywhere but one state, each state gets its own aliases below,
; defined once and used at every point that state (or whatever sets up for
; it) touches them.

; aliases for CpuEnumerateAngles (plan 1) and whatever resets for it
; (CpuInit, CpuPlanStart)
wCpuAngleCounter   = $0ac6             ; raw angle-enum counter, 0-119
wCpuCellsFound     = $0ac8             ; distinct landing cells found so far
wCpuAnglesThisPass = $0acc             ; always 1 on entry: one angle/frame
wCpuCellListPos    = $0ace             ; write index into wCpuCellList

; aliases for CpuScoreCells (plan 3) and whatever resets for it (CpuScoreReset),
; and for CpuPlanChoose, which reads the result afterward
wCpuScoreCursor    = $0ac6             ; index into wCpuAngleByCell/wCpuScoreByCell
wCpuBestScore      = $0ac8
wCpuImprovedCount  = $0acc             ; times the best score improved this pass

; aliases for CpuScorePairsSetup/CpuScorePairs (plans 6/7, apparently unused)
wCpuPairIndexA     = $0ac6             ; index into wCpuCellList: current ball's cell
wCpuPairIndexB     = $0ac8             ; index into wCpuCellList: next ball's cell
wCpuBestPairScore  = $0acc
wCpuCellListEnd    = $0ace             ; read-only here: set by CpuEnumerateAngles

; ------------------------------------------------------------------------------

; [ CpuInit ]  $85F655

CpuInit:
        php
        phb
        phk
        plb
        longai
        ldy     wCpuLevel
        lda     .loword(CpuCharacterTbl),y
        and     #$00ff
        sta     wCpuChar
        ldy     wCpuLevel+2
        lda     .loword(CpuCharacterTbl),y
        and     #$00ff
        sta     wCpuChar+2
        stz     wCpuPlanState
        stz     $0ac2
        stz     wCpuDanger
        stz     wCpuAngleCounter
        stz     wCpuCellsFound
        stz     wCpuChosenAngle
        stz     wCpuAnglesThisPass
        stz     wCpuCellListPos
        stz     $0ad0
        stz     wCpuAimAngle
        stz     wCpuAimReady
        stz     wCpuDriveState
        stz     $0ad8
        stz     $0ada
        stz     wCpuDelay
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ CpuUpdate ]  $85F6A3

; per frame. one planner step (CpuPlanStateTbl, index $0ac0 / 2), then drive the cannon.
; checked in Snes9x, see docs/gameplay/computer-player.md
CpuUpdate:
        phx
        phy
        php
        phb
        phk
        plb
        longai
        ldy     wPlayer
        lda     wDemoMode
        bne     @return
        lda     wCpuLevel,y
        beq     @return
        ldx     wCpuPlanState
        bmi     @skipIfCpuPlanStateNegative
        jsr     (.loword(CpuPlanStateTbl),x)
@skipIfCpuPlanStateNegative:
        jsr     CpuDriveCannon
@return:
        plb
        plp
        ply
        plx
        rtl

; ------------------------------------------------------------------------------

; [ CpuDriveCannon ]  $85F6C8

; clears the pad and presses buttons for the computer (CpuDriveStateTbl, index $0ad6)
CpuDriveCannon:
        lda     #$efff
        trb     wJoyPress
        trb     wJoyHeld
        lda     wStartCountdown
        ora     wClearWait
        ora     wSignTimer
        bne     @return
        lda     wCpuDriveState
        asl     a
        tax
        jsr     (.loword(CpuDriveStateTbl),x)
@return:
        rts

; ------------------------------------------------------------------------------

; $85F6E5: cannon-driver state table (CpuDriveStart, Wait, WaitExtra, Steer,
; Fire; a 6th entry repeats Fire), indexed by wCpuDriveState. Decoded from the
; ROM by "make rip"

CpuDriveStateTbl:
.include "assets/ptr/tblf6e5.inc"

; ------------------------------------------------------------------------------

; [ CpuDriveStart ]  $85F6F1

; start: calm board, wait param 0 frames. danger: go to step 2
CpuDriveStart:
.a16
        lda     wCpuDanger
        bne     @ifCpuDangerNonZero
        lda     #$0000
        jsr     CpuGetParam
        sta     wCpuDelay
        inc     wCpuDriveState
        rts
@ifCpuDangerNonZero:
        inc     wCpuDriveState
        inc     wCpuDriveState
        rts

; ------------------------------------------------------------------------------

; [ CpuDriveWait ]  $85F70A

; count down the delay
CpuDriveWait:
        dec     wCpuDelay
        beq     @join
        bmi     @join
        rts
@join:
        inc     wCpuDriveState

; ------------------------------------------------------------------------------

; [ CpuDriveWaitExtra ]  $85F715

; calm: with chance param 3 / 16 wait param 1 more frames. danger: param 2
CpuDriveWaitExtra:
        lda     wCpuDanger
        bne     @ifCpuDangerNonZero
        lda     #$0003
        jsr     CpuRollChance
        bcc     @ifCpuRollChanceCarryClear
        stz     wCpuDelay
        inc     wCpuDriveState
        rts
@ifCpuRollChanceCarryClear:
        lda     #$0001
        jsr     CpuGetParam
        sta     wCpuDelay
        inc     wCpuDriveState
        rts
@ifCpuDangerNonZero:
        lda     #$0002
        jsr     CpuGetParam
        sta     wCpuDelay
        inc     wCpuDriveState
        rts

; ------------------------------------------------------------------------------

; [ CpuDriveSteer ]  $85F743

; turn toward the target $0ad2 while waiting; continue when $0ad4 says ready
CpuDriveSteer:
        lda     wCpuDelay
        dec     a
        bpl     @skipIfCountPositive
        lda     #$0000
@skipIfCountPositive:
        sta     wCpuDelay
        lda     wCpuAimAngle
        sec
        ldy     wPlayer
        sbc     wAimAngle,y
        bne     @ifPlayerNonZero
        lda     wCpuDelay
        beq     @ifCpuDelayZero
        bra     @return
@ifPlayerNonZero:
        bpl     @ifAPositive
        lda     #$0200
        tsb     wJoyHeld
        bra     @return
@ifAPositive:
        lda     #$0100
        tsb     wJoyHeld
@return:
        rts
@ifCpuDelayZero:
        lda     wCpuAimReady
        bmi     @return
        beq     @return
        inc     wCpuDriveState

; ------------------------------------------------------------------------------

; [ CpuDriveFire ]  $85F77D

; press B (fire)
CpuDriveFire:
        stz     wCpuAimReady
        lda     #$8000
        tsb     wJoyPress
        stz     wCpuDriveState
        rts

; ------------------------------------------------------------------------------

; $85F78A: planner state table, indexed by wCpuPlanState (a *2 byte offset).
; Order: CpuPlanStart, CpuEnumerateAngles, CpuScoreReset, CpuScoreCells,
; CpuPlanChoose, (a filler entry), CpuScorePairsSetup, CpuScorePairs,
; CpuAimJitter, CpuPlanIdle. Decoded from the ROM by "make rip"

CpuPlanStateTbl:
.include "assets/ptr/tblf78a.inc"

; ------------------------------------------------------------------------------

; [ CpuPlanStart ]  $85F79E

; plan 0: danger flag $0ac4 = any ball in row 6. clear the angle table $7ffc00
CpuPlanStart:
.a16
        jsr     CpuCheckDanger
        lda     #$ffff
        sta     wCpuAimReady
        stz     wCpuDriveState
        stz     wCpuAngleCounter
        stz     wCpuCellsFound
        jsr     CpuClearAngles
        stz     wCpuCellListPos

; ------------------------------------------------------------------------------

; [ CpuEnumerateAngles ]  $85F7B6

; plan 1: one angle per frame, 64,63,65,62... (4-123). keep the most central angle
; for each landing cell; list the cells at $7fff00. re-dispatches itself (see
; wCpuPlanState below) until wCpuAngleCounter reaches 120.
CpuEnumerateAngles:
        lda     #$0001
        sta     wCpuAnglesThisPass
@evalAngle:
        lda     wCpuAngleCounter        ; raw 0-119 counter -> angle
        lsr     a
        ora     #$0040
        bcc     @evenCounter            ; even: angle is already correct
        eor     #$007f                  ; odd: mirror to the other side
@evenCounter:
        sta     $b0                     ; $b0 = this frame's angle, arg to CpuSimulateShot
        jsr     CpuSimulateShot
        lda     $b2                     ; $b2 = landing cell CpuSimulateShot found
        and     #$00fe
        tax
        lda     wCpuAngleByCell,x
        bne     @alreadyKnownCell       ; this cell already has a (more central) angle
        lda     $b0
        sta     wCpuAngleByCell,x       ; first angle to reach this cell: record it
        sta     wCpuChosenAngle
        inc     wCpuCellsFound
        txa
        ldx     wCpuCellListPos
        sta     wCpuCellList,x          ; append the cell to the reachable-cell list
        inx
        inx
        stx     wCpuCellListPos
@alreadyKnownCell:
        lda     wCpuAngleCounter
        inc     a
        cmp     #$0078                  ; 120: every angle tried?
        bcs     @doneEnumerating
        sta     wCpuAngleCounter
        dec     wCpuAnglesThisPass
        bne     @evalAngle              ; never taken: wCpuAnglesThisPass went 1 -> 0
        lda     #$0002
        sta     wCpuPlanState           ; more angles left: run this state again next frame
        rts
@doneEnumerating:
        lda     #$0004
        sta     wCpuPlanState           ; enumeration complete: advance to CpuScoreReset
        rts

; ------------------------------------------------------------------------------

; [ CpuScoreReset ]  $85F811

; plan 2: reset best score, default angle 64
CpuScoreReset:
        lda     #$0040
        stz     wCpuScoreCursor
        stz     wCpuBestScore
        sta     wCpuChosenAngle
        stz     wCpuImprovedCount
        lda     #$0006
        sta     wCpuPlanState
        rts

; ------------------------------------------------------------------------------

; [ CpuScoreCells ]  $85F827

; plan 3: one reachable cell per frame: score the current ball there ($7ffe00).
; falling balls and the next ball are ignored.
CpuScoreCells:
.i16
        ldx     wCpuScoreCursor
@loop:
        cpx     #$0100
        beq     @ifXIsx100
        lda     wCpuAngleByCell,x
        bne     @ifCpuAngleByCellNonZero
        inx
        inx
        bra     @loop
@ifXIsx100:
        lda     #$0008
        sta     wCpuPlanState
        rts
@ifCpuAngleByCellNonZero:
        stx     wCpuScoreCursor
        stx     $b0
        ldy     wPlayer
        lda     wCurBall,y
        sta     $b2
        phx
        jsr     CpuScoreCell
        plx
        sta     wCpuScoreByCell,x
        cmp     #$0002
        bcc     @join
        cmp     wCpuBestScore
        bcc     @join
        beq     @join
        sta     wCpuBestScore
        lda     wCpuAngleByCell,x
        sta     wCpuChosenAngle
        inc     wCpuImprovedCount
@join:
        inx
        inx
        stx     wCpuScoreCursor
        lda     #$0006
        sta     wCpuPlanState
        rts

; ------------------------------------------------------------------------------

; [ CpuPlanChoose ]  $85F87B

; plan 4: choose. no match: highest cell. one improvement: keep it. several:
; calm: chance param 5 / 16 first popping cell in priority order, else best score
; danger: best score
CpuPlanChoose:
        lda     wCpuDanger
        bne     @ifCpuDangerNonZero
        lda     wCpuImprovedCount
        beq     @ifVar0accZero
        dec     a
        bne     @ifCountNonZero
        bra     @skipIfCountZero
@ifCountNonZero:
        lda     #$0005
        jsr     CpuRollChance
        bcs     @ifCpuRollChanceCarrySet
        jsr     CpuAimFirstPop
        bra     @skipIfCountZero
@ifCpuRollChanceCarrySet:
        jsr     CpuAimBest
        bra     @skipIfCountZero
@ifVar0accZero:
        jsr     CpuAimHighest
@skipIfCountZero:
        lda     #$0010
        sta     wCpuPlanState
        rts
@ifCpuDangerNonZero:
        lda     wCpuImprovedCount
        beq     @ifVar0accZero2
        dec     a
        bne     @ifCountNonZero2
        bra     @skipIfCountZero2
@ifCountNonZero2:
        jsr     CpuAimBest
        bra     @skipIfCountZero2
@ifVar0accZero2:
        jsr     CpuAimHighest
@skipIfCountZero2:
        lda     #$0010
        sta     wCpuPlanState
        rts

; ------------------------------------------------------------------------------

; [ CpuAimJitter ]  $85F8BF

; plan 8: with chance param 7 / 16 add -3 or +1 to the angle. clamp 4-124
CpuAimJitter:
        lda     #$0007
        jsr     CpuRollChance
        lda     #$0000
        bcs     @skipIfValueCarrySet
        jsl     RngNext
        lda     wRngSeed
        and     #$0004
        clc
        sbc     #$0002
@skipIfValueCarrySet:
        clc
        adc     wCpuChosenAngle
        cmp     #$0004
        bcs     @skipIfRngSeedAtLeast4
        lda     #$0004
@skipIfRngSeedAtLeast4:
        cmp     #$007c
        bcc     @skipIfABelow124
        lda     #$007c
@skipIfABelow124:
        sta     wCpuAimAngle
        lda     #$0001
        sta     wCpuAimReady
        lda     #$0012
        sta     wCpuPlanState

; ------------------------------------------------------------------------------

; [ CpuPlanIdle ]  $85F8FB

CpuPlanIdle:
        rts

; ------------------------------------------------------------------------------

; [ CpuScorePairsSetup ]  $85F8FC

; plans 6 and 7: score pairs (current ball, then next ball).
; apparently UNUSED: nothing found that sets $0ac0 = $0c
CpuScorePairsSetup:
        stz     wCpuPairIndexA
        stz     wCpuPairIndexB
        stz     wCpuBestPairScore

; ------------------------------------------------------------------------------

; [ CpuScorePairs ]  $85F905

CpuScorePairs:
        ldy     wPlayer
        ldx     wCpuPairIndexA
        lda     wCpuCellList,x
        tax
        lda     wCpuScoreByCell,x
        cmp     #$0003
        bcs     @join
        lda     wCpuAngleByCell,x
        beq     @join
        stx     $b4
        lda     wCurBall,y
        sta     $b6
        stx     $b8
        ldx     wCpuPairIndexB
        lda     wCpuCellList,x
        tax
        lda     wCpuAngleByCell,x
        beq     @join
        stx     $b0
        lda     wNextBall,y
        sta     $b2
        cpx     $b8
        beq     @join
        pei     ($b8)
        jsr     CpuScorePair
        plx
        cmp     wCpuBestPairScore
        beq     @join
        bcc     @join
        sta     wCpuBestPairScore
        lda     wCpuAngleByCell,x
        sta     wCpuChosenAngle
@join:
        ldx     wCpuPairIndexA
        inx
        inx
        stx     wCpuPairIndexA
        cpx     wCpuCellListEnd
        bne     @skipIfXIsNotVar0ace
        stz     wCpuPairIndexA
        ldx     wCpuPairIndexB
        inx
        inx
        stx     wCpuPairIndexB
        cpx     wCpuCellListEnd
        beq     @ifXIsVar0ace
@skipIfXIsNotVar0ace:
        lda     #$000e
        sta     wCpuPlanState
        rts
@ifXIsVar0ace:
        lda     #$0010
        sta     wCpuPlanState
        rts

; ------------------------------------------------------------------------------

; [ CpuAimHighest ]  $85F983

CpuAimHighest:
        ldx     #$0000
        lda     #$0040
        sta     wCpuChosenAngle
@skipIfXBelow176:
        lda     wCpuAngleByCell,x
        beq     @ifCpuAngleByCellZero
        sta     wCpuChosenAngle
        rts
@ifCpuAngleByCellZero:
        inx
        inx
        cpx     #$00b0
        bcc     @skipIfXBelow176
        rts

; ------------------------------------------------------------------------------

; [ CpuAimBest ]  $85F99E

CpuAimBest:
        jsr     CpuGetPriorityList
        lda     #$0040
        sta     wCpuChosenAngle
        stz     $b0
@loop:
        lda     [$c0]
        and     #$00ff
        cmp     #$00ff
        beq     @return
        tax
        lda     wCpuAngleByCell,x
        beq     @join
        lda     wCpuScoreByCell,x
        cmp     $b0
        beq     @join
        bcc     @join
        sta     $b0
        lda     wCpuAngleByCell,x
        sta     wCpuChosenAngle
@join:
        inc     $c0
        bra     @loop
@return:
        rts

; ------------------------------------------------------------------------------

; [ CpuAimFirstPop ]  $85F9D2

CpuAimFirstPop:
        jsr     CpuGetPriorityList
        lda     #$0040
        sta     wCpuChosenAngle
@join:
        lda     [$c0]
        and     #$00ff
        cmp     #$00ff
        beq     @return
        tax
        lda     wCpuAngleByCell,x
        beq     @join2
        lda     wCpuScoreByCell,x
        cmp     #$0003
        bcc     @join2
        lda     wCpuAngleByCell,x
        sta     wCpuChosenAngle
        rts
@join2:
        inc     $c0
        bra     @join
@return:
        rts

; ------------------------------------------------------------------------------

; [ CpuChooseBestScore ]  $85FA02
; another way to choose the shot, not called by anything: takes the angle of the
; cell with the highest score, and of equal cells the one latest in the list

CpuChooseBestScore:
.a16
.i16
        jsr     CpuGetPriorityList
        lda     #$0040
        sta     wCpuChosenAngle
        stz     $b0
@loop:
        lda     [$c0]
        and     #$00ff
        cmp     #$00ff
        beq     @return
        tax
        lda     f:wCpuAngleByCell,x
        beq     @next
        lda     f:wCpuScoreByCell,x
        cmp     $b0
        bcc     @next
        sta     $b0
        lda     f:wCpuAngleByCell,x
        sta     wCpuChosenAngle
@next:
        inc     $c0
        bra     @loop
@return:
        rts

; ------------------------------------------------------------------------------

; [ CpuGetPriorityList ]  $85FA34

CpuGetPriorityList:
.a16
        lda     #.loword(CpuPriorityRow8)
        sta     $c0
        lda     #.loword(CpuPriorityRow7)
        sta     $c4
        phk
        phk
        pla
        sta     $c2
        ldy     wPlayer
        lda     wRowParity,y
        beq     @return
        lda     $c4
        sta     $c0
@return:
        rts

; ------------------------------------------------------------------------------

; [ CpuClearAngles ]  $85FA50

CpuClearAngles:
        php
        longai
        lda     #$0000
        ldx     #$00fe
@countLoop:
        sta     wCpuAngleByCell,x
        dex
        dex
        bpl     @countLoop
        plp
        rts

; ------------------------------------------------------------------------------

; [ CpuClearBoardCopy ]  $85FA63
; clears the board copy at $7f:fd00. not called by anything, like the next two

CpuClearBoardCopy:
.a16
.i16
        php
        longai
        lda     #$0000
        ldx     #$00fe
@countLoop:
        sta     $7ffd00,x
        dex
        dex
        bpl     @countLoop
        plp
        rts

; ------------------------------------------------------------------------------

; [ CpuSaveBoard ]  $85FA76
; copies the board of the player to $7f:fd00

CpuSaveBoard:
        php
        phb
        shorta
        lda     #$7f
        pha
        plb
        longai
        lda     f:wPlayer
        lsr     a
        inc     a
        xba
        dec     a
        dec     a
        tay
        ldx     #$00fe
@countLoop:
        lda     .loword(wBoard),y
        sta     $7ffd00,x
        dey
        dey
        dex
        dex
        bpl     @countLoop
        plb
        plp
        rts

; ------------------------------------------------------------------------------

; [ CpuRestoreBoard ]  $85FA9D
; copies it back

CpuRestoreBoard:
        php
        phb
        shorta
        lda     #$7f
        pha
        plb
        longai
        lda     f:wPlayer
        lsr     a
        inc     a
        xba
        dec     a
        dec     a
        tay
        ldx     #$00fe
@countLoop:
        lda     $7ffd00,x
        sta     .loword(wBoard),y
        dey
        dey
        dex
        dex
        bpl     @countLoop
        plb
        plp
        rts

; ------------------------------------------------------------------------------

; [ CpuCheckDanger ]  $85FAC4

CpuCheckDanger:
        php
        phb
        shorta
        lda     #$7f
        pha
        plb
        longai
        lda     f:wPlayer
        lsr     a
        xba
        tay
        lda     .loword(wBoard+$60),y
        ora     .loword(wBoard+$62),y
        ora     .loword(wBoard+$64),y
        ora     .loword(wBoard+$66),y
        ora     .loword(wBoard+$68),y
        ora     .loword(wBoard+$6a),y
        ora     .loword(wBoard+$6c),y
        ora     .loword(wBoard+$6e),y
        sta     f:wCpuDanger
        sta     f:$000ac2
        plb
        plp
        rts

; ------------------------------------------------------------------------------

; [ CpuSimulateShot ]  $85FAF8

CpuSimulateShot:
        php
        phb
        shorta
        lda     #$81
        pha
        plb
        longai
        ldy     wPlayer
        tya
        lsr     a
        xba
        sta     $b2
        lda     $b0
        and     #$007f
        asl     a
        tax
        lda     wRowParity,y
        bne     @ifRowParityNonZero
        ldy     .loword(ShotPathTblRow8),x
        bra     @loop
@ifRowParityNonZero:
        ldy     .loword(ShotPathTblRow7),x
@loop:
        lda     a:$0000,y
        and     #$00ff
        cmp     #$00ff
        beq     @join
        ora     $b2
        tax
        lda     f:wBoard,x
        bne     @join
        iny
        iny
        iny
        bra     @loop
@join:
        lda     a:$0001,y
        and     #$00ff
        asl     a
        asl     a
        sta     $b4
        lda     a:$0002,y
        and     #$00ff
        ora     $b2
        sta     $b2
        plb
        plp
        rts

; ------------------------------------------------------------------------------

; [ CpuGetParam ]  $85FB4E

; a = parameter number. record = ($0b3a*10 + level - 1), 16 bytes, 8 words
CpuGetParam:
        phx
        asl     a
        pha
        lda     wDifficulty
        asl     a
        asl     a
        adc     wDifficulty
        asl     a
        ldx     wPlayer
        adc     wCpuLevel,x
        dec     a
        asl     a
        asl     a
        asl     a
        asl     a
        adc     $01,s
        tax
        pla
        lda     .loword(CpuParamTbl),x
        plx
        rts

; ------------------------------------------------------------------------------

; [ CpuRollChance ]  $85FB6E

; one RngNext; carry clear with chance param / 16
CpuRollChance:
        jsr     CpuGetParam
        pha
        jsl     RngNext
        lda     wRngSeed
        lsr     a
        lsr     a
        and     #$000f
        cmp     $01,s
        pla
        rts

; ------------------------------------------------------------------------------

; [ CpuScorePair ]  $85FB82

CpuScorePair:
        ldy     wPlayer
        tya
        lsr     a
        xba
        ora     $b4
        tax
        lda     $b6
        sta     f:wBoard,x
        phx
        jsr     CpuScoreCell
        plx
        pha
        lda     #$0000
        sta     f:wBoard,x
        pla
        rts

; ------------------------------------------------------------------------------

; [ CpuScoreCell ]  $85FBA0

; connected group size with the ball placed there; 3 or more: size + 8
CpuScoreCell:
        ldy     wPlayer
        tya
        lsr     a
        xba
        ora     $b0
        tax
        stx     $b0
        lda     $b2
        sta     f:wBoard,x
        phx
        jsl     CountMatchGroup
        plx
        lda     #$0000
        sta     f:wBoard,x
        lda     $b4
        cmp     #$0003
        bcs     @ifTmpB4AtLeast3
        rts
@ifTmpB4AtLeast3:
        clc
        adc     #$0008
        rts

; ------------------------------------------------------------------------------

; [ CpuAddFalling ]  $85FBCB
; leftover, not called by anything. adds to A the number of bubbles that would fall: removes the
; group that is marked in wBoardVisited, looks for floating bubbles, and puts the board back. with
; it the computer would have known about them, but CpuScoreCells only counts the group

CpuAddFalling:
.a16
.i16
        pha
        jsr     CpuSaveBoard
        lda     wPlayer
        lsr     a
        xba
        tax
        ldy     #$0080
@removeLoop:
        lda     f:wBoardVisited,x
        beq     @nextCell
        lda     #$0000
        sta     f:wBoard,x
@nextCell:
        inx
        inx
        dey
        bne     @removeLoop
        jsl     FindFloating
        lda     wPlayer
        lsr     a
        xba
        tax
        ldy     #$0080
@countLoop:
        lda     f:wBoardVisited,x
        beq     @nextCell2
        lda     $01,s
        inc     a
        sta     $01,s
@nextCell2:
        inx
        inx
        dey
        bne     @countLoop
        jsr     CpuRestoreBoard
        pla
        rts

; ------------------------------------------------------------------------------

; $85FC0C-$85FE92 (647 bytes)

; cells to prefer, rows 9-10 first; $ff ends the list
CpuPriorityRow8:
        .incbin "assets/data/bank_85/85fbcb.bin", $0041, $0054
CpuPriorityRow7:
        .incbin "assets/data/bank_85/85fbcb.bin", $0095, $0053
; 3 options x 10 levels. words: 0 delay, 1 extra delay, 2 danger delay,
; 3 extra delay chance, 5 first-pop chance, 7 aim error chance (4 and 6 are 0 in every record)
CpuParamTbl:
        .incbin "assets/data/bank_85/85fbcb.bin", $00e8
