; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: main.asm                                                             |
; |                                                                            |
; | description: boot loop, attract demos, mode select and dispatch            |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; $808000-$808003 (4 bytes)

D_808000:
        .incbin "assets/data/bank_80/808000.bin"

; ------------------------------------------------------------------------------

; [ L_808004 ]  $808004

L_808004:
        longai
        lda     #$0001
        stz     $036e
        stz     $0370
        sta     $0372
        sta     $03ba
        jsl     L_8F9A9C

L_808019:
        jsl     L_8F9DF9
        lda     $b0
        beq     @ifTmpB0Zero
        jmp     @ifTmpB0NonZero
@ifTmpB0Zero:
        lda     #$0001
        sta     wDemoMode
        stz     wSurvival
        stz     $0372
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
        lda     #$ffff
        sta     wDemoTimer
        jsl     L_80B85A
        lda     wStartHeld
        beq     @ifStartHeldZero
        jmp     @join5
@ifStartHeldZero:
        lda     $0a6c
        inc     a
        sta     $0a6c
        dec     a
        and     #$0003
        beq     @ifCountNoBits0003
        dec     a
        beq     @ifCountZero
        dec     a
        beq     @ifCountZero2
        jmp     @ifCountNonZero
@ifCountNoBits0003:
        jmp     @join
@ifCountZero:
        jmp     @join2
@ifCountZero2:
        jmp     @join3
@ifCountNonZero:
        jmp     @join4
@join:
        lda     #$0002
        sta     wDemoMode
        stz     wSurvival
        stz     $0372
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
        lda     #$04b0
        sta     wDemoTimer
        jsl     L_80B85A
        lda     wStartHeld
        lda     wStartHeld
        beq     @ifStartHeldZero2
        jmp     @join5
@ifStartHeldZero2:
        jmp     @ifStartHeldZero5
@join2:
        lda     #$0003
        sta     wDemoMode
        stz     wSurvival
        stz     $0372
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
        jsl     L_80B85A
        lda     wStartHeld
        beq     @ifStartHeldZero3
        jmp     @join5
@ifStartHeldZero3:
        jmp     @ifStartHeldZero5
@join3:
        lda     #$0004
        sta     wDemoMode
        stz     wSurvival
        stz     $0372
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
        jsl     L_80B85A
        lda     wStartHeld
        lda     wStartHeld
        beq     @ifStartHeldZero4
        jmp     @join5
@ifStartHeldZero4:
        jmp     @ifStartHeldZero5
@join4:
        lda     #$0005
        sta     wDemoMode
        stz     wSurvival
        stz     $0372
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
        jsl     L_80B85A
        lda     wStartHeld
        lda     wStartHeld
        beq     @ifStartHeldZero5
        jmp     @join5
@ifStartHeldZero5:
        jsl     L_8FF281
        lda     $b0
        bne     @join5
        jmp     L_808004
@join5:
        lda     #$0000
        sta     $b6
        stz     $b4
        stz     $b0
        jsl     QueueSound
        lda     #$ffff
        sta     $b0
        jmp     L_808019
@ifTmpB0NonZero:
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
        jsl     L_8F8000
        lda     #$0000
        sta     $b0
        jsl     L_8F80A6
        pla
        sta     $b2
        pla
        sta     $b0

; ------------------------------------------------------------------------------

; [ ModeDispatch ]  $8081F9
; $B0: 0 one player, 1 two-sided match, 2 survival

ModeDispatch:
        lda     $b0
        bne     @ifTmpB0NonZero
        lda     $b2
        bne     @ifTmpB2NonZero
        stz     $0372
        stz     wP2UsesPad1
        stz     wPlayer
        stz     wTwoBoards
        jsl     L_80B85A
        jmp     L_808004
@ifTmpB2NonZero:
        lda     #$0002
        stz     $0372
        stz     wP2UsesPad1
        sta     wPlayer
        stz     wTwoBoards
        jsl     L_80B85A
        jmp     L_808004
@ifTmpB0NonZero:
        dec     $b0
        bne     @ifTmpB0NonZero2
        stz     $b4
        stz     $b6
        jsl     L_8FE770
        lda     #$0002
        stz     $0372
        stz     wP2UsesPad1
        stz     wPlayer
        sta     wTwoBoards
        stz     $096c
        stz     wTotalWins
        stz     wTotalWins+2
        jsl     L_80B85A
        jmp     L_808004
@ifTmpB0NonZero2:
        dec     $b0
        bne     @ifTmpB0NonZero3
        lda     #$0005                  ; menu choice 2: SURVIVAL mode ($0A46=$0A48=5)
        sta     wSurvivalDropShots
        sta     wSurvival
        lda     $b2
        bne     @ifTmpB2NonZero2
        stz     $0372
        stz     wP2UsesPad1
        stz     wPlayer
        stz     wTwoBoards
        jsl     L_80B85A
        jmp     L_808004
@ifTmpB2NonZero2:
        lda     #$0002
        stz     $0372
        stz     wP2UsesPad1
        sta     wPlayer
        stz     wTwoBoards
        jsl     L_80B85A
        jmp     L_808004
@ifTmpB0NonZero3:
        jmp     L_808019
