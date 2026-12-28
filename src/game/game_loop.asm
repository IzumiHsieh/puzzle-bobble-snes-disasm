; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: game_loop.asm                                                        |
; |                                                                            |
; | description: round loop: init, frame update, pause, player input           |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; [ L_80B85A ]  $80B85A

L_80B85A:
        php
        phb
        longai
@b85e:
        jsl     L_8CF29E
        stz     $0a72
        stz     $09ae
        lda     #$0001
        sta     $09fc
        lda     wDemoMode
        beq     @b878
        dec     a
        beq     @b883
        bra     @b880
@b878:
        lda     $0992
        cmp     #$0033
        bcc     @b883
@b880:
        stz     $09fc
@b883:
        ldy     wPlayer
        lda     #$0000
        sta     wScoreLo,y
        sta     wScoreHi,y
        stz     $0972
        stz     $095c
        stz     $095e
@b898:
        stz     $0838
        stz     $083a
        stz     $0840
        stz     $0aec
        lda     #$ffff
        sta     $09fe
        sta     $0a02
        lda     wSurvival
        beq     @b8be
        stz     wCpuLevel
        stz     wCpuLevel+2
        stz     $08fe
        stz     $0900
@b8be:
        jsl     CpuInit
        jsl     ReloadSoundBank
        jsr     L_80B9E3
        shorta
        lda     #$80
        sta     wINIDISP
        stz     $03b8
        longai
        lda     #$0001
        sta     $03ba
        jsl     L_8584A5
        lda     wDemoMode
        bne     @b8e8
        jsl     L_85BAB7
@b8e8:
        lda     $0838
        bit     #$a000
        beq     @b912
        lda     wDemoMode
        beq     @b8f8
        jmp     @b9e0
@b8f8:
        lda     $0992
        inc     a
        cmp     #$0065
        bcc     @b904
        jmp     @b9d8
@b904:
        sta     wRound
        sta     wRound+2
        sta     $0992
        stz     $09fc
        bra     @b898
@b912:
        lda     wDemoMode
        beq     @b91a
        jmp     @b9e0
@b91a:
        lda     wTwoBoards
        beq     @b96d
        lda     $0992
        inc     a
        sta     wRound
        sta     wRound+2
        sta     $0992
        lda     wCpuLevel
        ora     wCpuLevel+2
        beq     @b939
        lda     #$0002
        bra     @b93e
@b939:
        lda     $0b3c
        lsr     a
        inc     a
@b93e:
        cmp     $095c
        beq     @b961
        cmp     $095e
        beq     @b961
        lda     wCpuLevel
        ora     wCpuLevel+2
        beq     @b955
        lda     #$0003
        bra     @b959
@b955:
        lda     $0b3c
        inc     a
@b959:
        cmp     $0992
        bcc     @b961
        jmp     @b898
@b961:
        lda     #$0001
        sta     wRound
        sta     wRound+2
        sta     $0992
@b96d:
        lda     wRoundResult
        sta     $b0
        lda     wTwoBoards
        sta     $b2
        lda     wTwoBoards
        beq     @b99f
        lda     wCpuLevel
        beq     @b984
        lda     #$ffff
@b984:
        sta     $b2
        lda     wRoundResult
        and     #$0001
        sta     $b4
        lda     wRoundResult
        lsr     a
        sta     $b6
        jsl     L_8FE770
        lda     $b0
        bne     @b9e0
        jmp     @b85e
@b99f:
        inc     wPasswordValue
        lda     wPasswordValue
        cmp     #$0064
        bne     @b9ad
        dec     wPasswordValue
@b9ad:
        stz     $b0
        lda     wSurvival
        beq     @b9b9
        lda     #$0002
        sta     $b0
@b9b9:
        lda     wTwoBoards
        beq     @b9c3
        lda     #$0001
        sta     $b0
@b9c3:
        lda     wPlayer
        beq     @b9cb
        lda     #$ffff
@b9cb:
        sta     $b2
        jsl     L_8FB164
        lda     $b0
        bne     @b9e0
        jmp     @b85e
@b9d8:
        jsl     StoryEnding
        jsl     L_8FF281
@b9e0:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_80B9E3 ]  $80B9E3

L_80B9E3:
        shorta
        lda     #$80
        sta     wINIDISP
        stz     $03b8
        longai
        lda     #$0001
        sta     $03ba
        jsl     L_8584A5
        longai
        jsl     L_8F8000
        lda     #$0000
        sta     $b0
        jsl     L_8F80A6
        longai
        phk
        plb
        jsl     L_80858C
        jsl     L_80D29A
        jsl     L_80855F
        jsl     L_80C99F
        jsl     L_80840B
        jsl     L_80DCEA
        jsl     L_80E058
        jsl     L_80FBAC
        jsl     L_80E23F
        jsl     L_80EAA9
        jsl     L_85E2F9
        jsl     L_85E8CC
        jsr     L_80C0A3
        longai
        stz     $081a
        lda     #$00c0
        sta     wTurnSpeed
        sta     $0848
        stz     wTurnAccum
        stz     $084c
        lda     #$0040
        sta     wAimAngle
        sta     wAimAngle+2
        sta     $08b6
        sta     $08b8
        sta     wAim
        sta     wAim+2
        stz     wBallCount
        stz     wBallCount+2
        stz     $081c
        stz     wWildBallPending
        stz     wBossFlag
        jsl     L_809CEC
        ldy     wTwoBoards
        bne     @ba99
        ldy     wPlayer
        lda     wRound,y
        sta     $b0
        cmp     #$0064
        bne     @ba93
        lda     #$ffff
        sta     wBossFlag
@ba93:
        jsl     LoadLevel
        bra     @baa5
@ba99:
        jsl     L_80D86E
        jsl     L_85F4CC
        jsl     L_85F587
@baa5:
        jsl     InitRoundBothPlayers
        jsl     L_85E954
        jsl     L_85EECF
        lda     wDemoMode
        ora     wSurvival
        beq     @babf
        inc     wBallCount              ; demo and survival: count = balls + 1,
        inc     wBallCount+2            ; so an empty board reads 1
@babf:
        shorta
        jsl     L_809AC5
        lda     #$01
        sta     $036e
        jsl     L_8584A5
        stz     $03ba
        lda     #$0f
        sta     wINIDISP
        longai
        lda     wBossFlag
        beq     @bae2
        ldy     #$0004
        bra     @baf9
@bae2:
        lda     wSurvival
        beq     @baec
        ldy     #$0006
        bra     @baf9
@baec:
        ldy     wTwoBoards
        beq     @baf9
        lda     wCpuLevel
        ora     wCpuLevel+2
        bne     @bb06
@baf9:
        lda     .loword(D_80C539),y
        sta     $b6
        stz     $b4
        stz     $b0
        jsl     QueueSound
@bb06:
        stz     $0b00
        stz     $0842
        stz     $0844
        lda     #$00a0
        sta     $098c
        stz     wClearTimer
        stz     wClearWait
        stz     wRoundResult
        jmp     @bd4b
@bb21:
        longai
        lda     $0aec
        beq     @bb3d
        inc     a
        cmp     #$003c
        bne     @bb3a
        lda     wSurvival
        beq     @bb37
        jsl     L_80EEB6
@bb37:
        lda     #$0000
@bb3a:
        sta     $0aec
@bb3d:
        lda     $098c
        beq     @bbaa
        dec     a
        sta     $098c
        beq     @bb7a
        cmp     #$0078
        bne     @bbaa
        ldy     wTwoBoards
        beq     @bb57
        lda     $0992
        bra     @bb5d
@bb57:
        ldy     wPlayer
        lda     wRound,y
@bb5d:
        sta     $b0
        jsl     L_80EEDE
        lda     wDemoMode
        bne     @bbaa
        lda     #$000f
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        bra     @bbaa
@bb7a:
        lda     wDemoMode
        bne     @bb8f
        lda     #$0010
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
@bb8f:
        lda     wSurvival
        beq     @bba0
        jsl     L_80EF8D
        lda     #$0001
        sta     $0aec
        bra     @bbaa
@bba0:
        jsl     L_80EEB6
        lda     #$0028
        sta     $0aec
@bbaa:
        ldy     wTwoBoards
        beq     @bbb2
        jmp     @bc5a
@bbb2:
        lda     wClearTimer
        bpl     @bbba
        jmp     @bc5a
@bbba:
        bne     @bbd8
        ldy     wPlayer
        lda     wBallCount,y            ; 0 starts the clear sequence. survival
        beq     @bbc7                   ; never gets here: its count is balls + 1
        jmp     @bc5a
@bbc7:
        lda     wClearWait
        bmi     @bbd5
        lda     #$0001
        sta     wClearWait
        jmp     @bc5a
@bbd5:
        lda     #$0000
@bbd8:
        inc     a
        sta     wClearTimer
        cmp     #$0003
        bne     @bbf0
        stz     $036e
        pha
        phx
        phy
        jsl     L_80F994
        ply
        plx
        pla
        bra     @bbfd
@bbf0:
        cmp     #$0004
        bne     @bbfd
        pha
        lda     #$0001
        sta     $036e
        pla
@bbfd:
        cmp     #$003c
        bne     @bc15
        jsl     L_80EFA4
        lda     #$0021
        sta     $b6
        stz     $b4
        stz     $b0
        jsl     QueueSound
        bra     @bc5a
@bc15:
        cmp     #$00b4
        bne     @bc25
        lda     $0844
        sta     $b0
        jsl     L_80EFE8
        bra     @bc5a
@bc25:
        pha
        lda     wBossFlag
        beq     @bc4e
        pla
        cmp     #$012c
        bne     @bc37
        jsl     L_8CF06A
        bra     @bc5a
@bc37:
        cmp     #$01a4
        bne     @bc41
        inc     $0a98
        bra     @bc5a
@bc41:
        cmp     #$01ea
        bne     @bc5a
        lda     #$8000
        sta     wClearTimer
        bra     @bc5a
@bc4e:
        pla
        cmp     #$012c
        bne     @bc5a
        lda     #$8000
        sta     wClearTimer
@bc5a:
        lda     $098c
        bne     @bc82
        lda     wClearWait
        bne     @bc82
        lda     $0842
        inc     a
        cmp     #$003c
        bne     @bc7f
        lda     $0844
        inc     a
        cmp     #$03e7
        bcc     @bc79
        lda     #$03e7
@bc79:
        sta     $0844
        lda     #$0000
@bc7f:
        sta     $0842
@bc82:
        clc
        lda     $08e6
        bne     @bc94
        lda     $08ea
        stz     $08ea
        adc     $08ee
        sta     $08ee
@bc94:
        clc
        lda     $08e8
        bne     @bca6
        lda     $08ec
        stz     $08ec
        adc     $08f0
        sta     $08f0
@bca6:
        jsl     BackgroundAnim
        jsl     L_80DDE7
        jsl     L_80E0E8
        jsl     UpdateBoardEffects
        jsl     RunSpecialEffect
        jsl     L_80DF3F
        jsl     L_80E10F
        jsl     L_80FD71
        jsl     L_80F5E9
        jsl     L_80D3E5
        jsl     L_85E638
        jsl     L_85EAC8
        jsl     L_85EF7A
        ldy     wTwoBoards
        bne     @bd12
        ldy     wPlayer
        lda     wSurvival               ; survival: a clear only ends the stage
        beq     @bcec                   ; once the player state is also 0
        lda     wPlayerState,y
        bne     @bd17
@bcec:
        lda     wClearTimer
        bpl     @bd12
        lda     #$8000
        sta     $0838
        rts
@bcf8:
        jsl     LoseSequence
        lda     $0a40
        beq     @bd0b
        lda     #$2000
        sta     $0838
        sta     $0a72
        rts
@bd0b:
        lda     #$4000
        sta     $0838
        rts
@bd12:
        lda     wRoundResult
        bne     @bcf8
@bd17:
        lda     wTwoBoards
        bne     @bd29
        lda     wPlayer
        bne     @bd26
        lda     wJoy2
        bra     @bd29
@bd26:
        lda     wJoy1
@bd29:
        lda     wDemoMode
        beq     @bd3f
        lda     $0a72
        bne     @bd38
        dec     $0a70
        bne     @bd3f
@bd38:
        lda     #$2000
        sta     $0838
        rts
@bd3f:
        jsl     SpriteSlotFinish
@bd43:
        jsl     L_85F43A
        jsl     L_8584A5
@bd4b:
        jsl     SpriteSlotReset
        stz     $083c
        stz     $083e
        lda     wTwoBoards
        beq     @bd6b
        stz     wPlayer
        jsr     L_80BDE5
        lda     #$0002
        sta     wPlayer
        jsr     L_80BDE5
        bra     @bd77
@bd6b:
        jsr     L_80BDE5
        lda     $09fc
        beq     @bd77
        jsl     DrawAimGuide
@bd77:
        stz     $083a
        lda     $09fe
        beq     @bd82
        jmp     @bb21
@bd82:
        lda     $083c
        beq     @bdc4
        eor     $0840
        sta     $0840
        jsr     L_80C182
        lda     $0840
        bne     @bdc0
        jsl     L_8CFBDA
        dec     a
        beq     @bdb5
        dec     a
        bne     @bdc4
        lda     wSurvival
        beq     @bdc4
        lda     $0b00
        eor     #$0001
        sta     $0b00
        ldx     wPlayer
        sta     wCpuLevel,x
        bra     @bdc4
@bdb5:
        lda     $09fc
        eor     #$0001
        sta     $09fc
        bra     @bdc4
@bdc0:
        jsl     L_8CFB95
@bdc4:
        lda     $0840
        bne     @bdcc
        jmp     @bb21
@bdcc:
        lda     #$ffff
        sta     $083a
        jsl     SpriteSlotFinish
        jsr     L_80C177
        lda     $083c
        bne     @bde2
        jsl     L_8CFBB9
@bde2:
        jmp     @bd43

; ------------------------------------------------------------------------------

; [ L_80BDE5 ]  $80BDE5

L_80BDE5:
        jsr     L_80C4A6
        ldy     wPlayer
        bne     @bdfb
@bded:
        lda     wJoy1
        sta     wJoyHeld
        lda     wJoy1Press
        sta     wJoyPress
        bra     @be0c
@bdfb:
        lda     $0826
        bne     @bded
        lda     wJoy2
        sta     wJoyHeld
        lda     wJoy2Press
        sta     wJoyPress
@be0c:
        jsl     L_85EE70
        jsl     CpuUpdate
        lda     wSurvival
        bne     @be1e
        lda     wCpuLevel,y
        bne     @be35
@be1e:
        lda     wJoyPress
        pha
        and     #$1000
        ora     $083c
        sta     $083c
        pla
        and     #$2000
        ora     $083e
        sta     $083e
@be35:
        lda     wJoy1Press
        ora     wJoy2Press
        and     #$1000
        sta     $0a72
        lda     $083a
        beq     @be47
        rts
@be47:
        stz     $b0
        stz     $b4
        ; --- steering. $b0 / $b4 collect -1 or +1 per input; only the sign of
        ; the total is used, so wAimAngle moves at most one step per frame
        lda     wAimAngle,y
        sta     $b2
        lda     wJoyPress
        bit     wBtnStepLeft
        beq     @be5a
        dec     $b0
@be5a:
        bit     wBtnStepRight
        beq     @be61
        inc     $b0
@be61:
        lda     wJoyHeld
        bit     wBtnLeft
        beq     @be6b
        dec     $b4
@be6b:
        bit     wBtnRight
        beq     @be72
        inc     $b4
@be72:
        bit     wBtnCenter
        beq     @be86
        ldx     $b2
        cpx     #$0040
        beq     @be86
        bcc     @be84
        dec     $b4
        bra     @be86
@be84:
        inc     $b4
@be86:
        bit     wBtnOutward
        beq     @be9a
        ldx     $b2
        cpx     #$0040
        beq     @be9a
        bcc     @be98
        inc     $b4
        bra     @be9a
@be98:
        dec     $b4
@be9a:
        lda     $b0
        sta     $b6
        clc
        lda     wTurnSpeed,y
        adc     wTurnAccum,y
        sta     wTurnAccum,y
        cmp     #$0100
        bcc     @beba
        sbc     #$0100
        sta     wTurnAccum,y
        clc
        lda     $b4
        adc     $b0
        sta     $b0
@beba:
        lda     wJoyPress
        bit     wBtnFire                ; fire: request a shot (state 0 -> 1)
        beq     @becd
        pha
        lda     wPlayerState,y
        bne     @becc
        inc     a
        sta     wPlayerState,y
@becc:
        pla
@becd:
        lda     wClearTimer
        beq     @bed8
        stz     $b0
        stz     $b4
        stz     $b6
@bed8:
        lda     wAimAngle,y
        pha
        ldx     $b0
        beq     @bee6
        bmi     @bee5
        inc     a
        bra     @bee6
@bee5:
        dec     a
@bee6:
        cmp     #$0004                  ; clamp to 4..124, whatever it held
        beq     @befa
        bcs     @bef2
        lda     #$0004
        bra     @befa
@bef2:
        cmp     #$007c
        bcc     @bf00
        lda     #$007c
@befa:
        stz     $b0
        stz     $b4
        stz     $b6
@bf00:
        sta     wAimAngle,y
        cmp     #$0040
        beq     @bf0b
        sta     wAim,y
@bf0b:
        lda     $b4
        clc
        adc     $b6
        beq     @bf34
        bmi     @bf19
        lda     #$0001
        bra     @bf1c
@bf19:
        lda     #$ffff
@bf1c:
        clc
        adc     $08b6,y
        bpl     @bf28
        clc
        adc     #$0030
        bra     @bf31
@bf28:
        sec
        sbc     #$0030
        bcs     @bf28
        adc     #$0030
@bf31:
        sta     $08b6,y
@bf34:
        pla
        lda     wBtnLeft
        ora     wBtnRight
        ora     wBtnCenter
        ora     wBtnOutward
        and     wJoyHeld
        beq     @bf4a
        lda     $b0
        ora     $b4
@bf4a:
        sta     $b0
        jsl     L_80EA75
        jsl     L_80ABDD
        jsl     PredictShot
        jsl     L_80CEC0
        jsl     PlayerStateDispatch
        jsl     L_809EA2
        lda     $098c
        bne     @bf6e
        lda     wClearWait
        beq     @bf74
@bf6e:
        jsl     L_80EDD8
        bra     @bf78
@bf74:
        jsl     L_80D243
@bf78:
        jsl     L_8083C1
        jsl     CharacterAnimScripts
        jsl     CharacterDraw
        jsl     L_80EAE2
        jsl     L_80EB84
        jsr     CheckBoardLost
        ldy     wTwoBoards
        beq     @bf95
        rts
@bf95:
        lda     wDemoMode
        dec     a
        bne     @bf9e
        jmp     @c021
@bf9e:
        lda     wSurvival
        beq     @bfd7
        lda     #$1c15
        sta     $b2
        stz     $b4
        stz     $b6
        ldx     #$0020
        lda     #$0012
        jsl     L_80D340
        lda     #$1c15
        sta     $b2
        stz     $b4
        stz     $b6
        ldx     #$0028
        lda     #$1134
        jsl     L_80D340
        ldx     #$0019
        stx     $b2
        lda     $0972
        sta     $b0
        jsl     L_80D2AD
@bfd7:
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
        bne     @bff3
        lda     #$0567
        bra     @bff6
@bff3:
        lda     #$089a
@bff6:
        phy
        ldy     $0b00
        beq     @bfff
        lda     #$0179
@bfff:
        ply
        stz     $b4
        stz     $b6
        jsl     L_80D340
        lda     #$1c00
        sta     $b2
        inx
        inx
        stz     $b4
        stz     $b6
        lda     wScoreHi,y
        jsl     L_80D340
        lda     wScoreLo,y
        jsl     L_80D340
@c021:
        rts

; ------------------------------------------------------------------------------

; $80C022-$80C053 (50 bytes)

D_80C022:
        .incbin "assets/data/bank_80/80c022.bin"
