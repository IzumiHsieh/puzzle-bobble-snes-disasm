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
        stz     $0ac6
        stz     $0ac8
        stz     wCpuChosenAngle
        stz     $0acc
        stz     $0ace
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

; per frame. one planner step (TblF78A, index $0ac0 / 2), then drive the cannon.
; static reading throughout this file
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
        jsr     (.loword(TblF78A),x)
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

; clears the pad and presses buttons for the computer (TblF6E5, index $0ad6)
CpuDriveCannon:
        lda     #$efff
        trb     wJoyPress
        trb     wJoyHeld
        lda     wStartCountdown
        ora     wClearWait
        ora     $0aec
        bne     @return
        lda     wCpuDriveState
        asl     a
        tax
        jsr     (.loword(TblF6E5),x)
@return:
        rts

; ------------------------------------------------------------------------------

; $85F6E5: pointer table (TblF6E5_0-4 and one more), decoded from the ROM by "make rip"

TblF6E5:
.include "assets/ptr/tblf6e5.inc"

; ------------------------------------------------------------------------------

; [ TblF6E5_0 ]  $85F6F1

; start: calm board, wait param 0 frames. danger: go to step 2
TblF6E5_0:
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

; [ TblF6E5_1 ]  $85F70A

; count down the delay
TblF6E5_1:
        dec     wCpuDelay
        beq     @join
        bmi     @join
        rts
@join:
        inc     wCpuDriveState

; ------------------------------------------------------------------------------

; [ TblF6E5_2 ]  $85F715

; calm: with chance param 3 / 16 wait param 1 more frames. danger: param 2
TblF6E5_2:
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

; [ TblF6E5_3 ]  $85F743

; turn toward the target $0ad2 while waiting; continue when $0ad4 says ready
TblF6E5_3:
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

; [ TblF6E5_4 ]  $85F77D

; press B (fire)
TblF6E5_4:
        stz     wCpuAimReady
        lda     #$8000
        tsb     wJoyPress
        stz     wCpuDriveState
        rts

; ------------------------------------------------------------------------------

; $85F78A: pointer table (TblF78A_0-9), decoded from the ROM by "make rip"

TblF78A:
.include "assets/ptr/tblf78a.inc"

; ------------------------------------------------------------------------------

; [ TblF78A_0 ]  $85F79E

; plan 0: danger flag $0ac4 = any ball in row 6. clear the angle table $7ffc00
TblF78A_0:
.a16
        jsr     CpuCheckDanger
        lda     #$ffff
        sta     wCpuAimReady
        stz     wCpuDriveState
        stz     $0ac6
        stz     $0ac8
        jsr     CpuClearAngles
        stz     $0ace

; ------------------------------------------------------------------------------

; [ TblF78A_1 ]  $85F7B6

; plan 1: one angle per frame, 64,63,65,62... (4-123). keep the most central angle
; for each landing cell; list the cells at $7fff00
TblF78A_1:
        lda     #$0001
        sta     $0acc
@countLoop:
        lda     $0ac6
        lsr     a
        ora     #$0040
        bcc     @skipIfVar0ac6CarryClear
        eor     #$007f
@skipIfVar0ac6CarryClear:
        sta     $b0
        jsr     CpuSimulateShot
        lda     $b2
        and     #$00fe
        tax
        lda     wCpuAngleByCell,x
        bne     @skipIfCpuAngleByCellNonZero
        lda     $b0
        sta     wCpuAngleByCell,x
        sta     wCpuChosenAngle
        inc     $0ac8
        txa
        ldx     $0ace
        sta     wCpuCellList,x
        inx
        inx
        stx     $0ace
@skipIfCpuAngleByCellNonZero:
        lda     $0ac6
        inc     a
        cmp     #$0078
        bcs     @ifCountAtLeast120
        sta     $0ac6
        dec     $0acc
        bne     @countLoop
        lda     #$0002
        sta     wCpuPlanState
        rts
@ifCountAtLeast120:
        lda     #$0004
        sta     wCpuPlanState
        rts

; ------------------------------------------------------------------------------

; [ TblF78A_2 ]  $85F811

; plan 2: reset best score, default angle 64
TblF78A_2:
        lda     #$0040
        stz     $0ac6
        stz     $0ac8
        sta     wCpuChosenAngle
        stz     $0acc
        lda     #$0006
        sta     wCpuPlanState
        rts

; ------------------------------------------------------------------------------

; [ TblF78A_3 ]  $85F827

; plan 3: one reachable cell per frame: score the current ball there ($7ffe00).
; falling balls and the next ball are ignored. $0acc = times the best improved
TblF78A_3:
.i16
        ldx     $0ac6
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
        stx     $0ac6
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
        cmp     $0ac8
        bcc     @join
        beq     @join
        sta     $0ac8
        lda     wCpuAngleByCell,x
        sta     wCpuChosenAngle
        inc     $0acc
@join:
        inx
        inx
        stx     $0ac6
        lda     #$0006
        sta     wCpuPlanState
        rts

; ------------------------------------------------------------------------------

; [ TblF78A_4 ]  $85F87B

; plan 4: choose. no match: highest cell. one improvement: keep it. several:
; calm: chance param 5 / 16 first popping cell in priority order, else best score
; danger: best score
TblF78A_4:
        lda     wCpuDanger
        bne     @ifCpuDangerNonZero
        lda     $0acc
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
        lda     $0acc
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

; [ TblF78A_8 ]  $85F8BF

; plan 8: with chance param 7 / 16 add -3 or +1 to the angle. clamp 4-124
TblF78A_8:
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

; [ TblF78A_9 ]  $85F8FB

TblF78A_9:
        rts

; ------------------------------------------------------------------------------

; [ TblF78A_6 ]  $85F8FC

; plans 6 and 7: score pairs (current ball, then next ball).
; apparently UNUSED: nothing found that sets $0ac0 = $0c
TblF78A_6:
        stz     $0ac6
        stz     $0ac8
        stz     $0acc

; ------------------------------------------------------------------------------

; [ TblF78A_7 ]  $85F905

TblF78A_7:
        ldy     wPlayer
        ldx     $0ac6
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
        ldx     $0ac8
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
        cmp     $0acc
        beq     @join
        bcc     @join
        sta     $0acc
        lda     wCpuAngleByCell,x
        sta     wCpuChosenAngle
@join:
        ldx     $0ac6
        inx
        inx
        stx     $0ac6
        cpx     $0ace
        bne     @skipIfXIsNotVar0ace
        stz     $0ac6
        ldx     $0ac8
        inx
        inx
        stx     $0ac8
        cpx     $0ace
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

; $85FA02-$85FA33 (50 bytes)

D_85FA02:
        .incbin "assets/data/bank_85/85fa02.bin"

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

; $85FA63-$85FAC3 (97 bytes)

D_85FA63:
        .incbin "assets/data/bank_85/85fa63.bin"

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

; $85FBCB-$85FE92 (712 bytes)

D_85FBCB:
        .incbin "assets/data/bank_85/85fbcb.bin", $0000, $0041
; cells to prefer, rows 9-10 first; $ff ends the list
CpuPriorityRow8:
        .incbin "assets/data/bank_85/85fbcb.bin", $0041, $0054
CpuPriorityRow7:
        .incbin "assets/data/bank_85/85fbcb.bin", $0095, $0053
; 3 options x 10 levels. words: 0 delay, 1 extra delay, 2 danger delay,
; 3 extra delay chance, 5 first-pop chance, 7 aim error chance (4 and 6 are 0 in every record)
CpuParamTbl:
        .incbin "assets/data/bank_85/85fbcb.bin", $00e8
