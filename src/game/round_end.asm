; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: round_end.asm                                                        |
; |                                                                            |
; | description: win / lose sequence                                           |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; $80F1A4-$80F1C3 (32 bytes)

GrayBallPal:
        .incbin "assets/data/bank_80/80f1a4.bin"

; ------------------------------------------------------------------------------

; [ LoseSequence ]  $80F1C4

; game over sequence; one player returns early, the rest is for two players
LoseSequence:
        php
        phb
        phk
        plb
        longai
        stz     wDemoSkipped
        lda     #$8000
        sta     wBossFlash
        stz     wSendSign
        lda     #$0001
        sta     wSendPalette
        ldx     #$001e
@countLoop:
        lda     f:GrayBallPal,x
        sta     wPalBuf+$1e0,x
        dex
        dex
        bpl     @countLoop
        jsr     LoadResultArt
        jsr     HideTubePuff
        jsr     HideBoardEffects
        jsr     HideHeldBalls
        ldx     #$0001
        jsr     RunRoundEnd
        lda     #$0001
        sta     wSendSign
        stz     wSendPalette
        lda     wTwoBoards
        beq     @ifTwoBoardsZero
        jmp     LoseSequenceTwoPlayers
@ifTwoBoardsZero:
        lda     #$0000
        sta     $b6
        stz     $b4
        stz     $b0
        jsl     QueueSound
        lda     #$0011
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        jsr     HideBoardEffects
        jsr     MakeGrayBalls
        lda     #$0070
        sta     wEndBoardLeft
        sta     wEndBoardLeft+2
        lda     #$00e0
        sta     wEndBoardCell
        lda     #$01e0
        sta     wEndBoardCell+2
        lda     wRoundResult
        and     #$0001
        sta     wEndBoardLost
        lda     wRoundResult
        and     #$0002
        sta     wEndBoardLost+2
@loop:
        ldy     wPlayer
        jsr     EndBoardStep
        phy
        ldx     #$0001
        jsr     RunRoundEnd
        ply
        lda     wDemoSkipped
        bne     @return
        lda     wEndBoardLeft,y
        bpl     @loop
        ldx     #$003c
        jsr     RunRoundEnd
        lda     wDemoSkipped
        bne     @return
@return:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ CheckDemoExit ]  $80F27D
; start ends a demo

CheckDemoExit:
        pha
        lda     wDemoMode
        beq     @return
        lda     wJoy1Press
        ora     wJoy2Press
        and     #$1000
        beq     @return
        sta     wDemoSkipped
@return:
        pla
        rts

; ------------------------------------------------------------------------------

; [ LoseSequenceTwoPlayers ]  $80F293
; the end of a match round: the boards are cleared, and the result moves in

LoseSequenceTwoPlayers:
        lda     #$0004
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        jsr     HideBoardEffects
        jsr     MakeGrayBalls
        lda     #$0070
        sta     wEndBoardLeft
        sta     wEndBoardLeft+2
        lda     #$00e0
        sta     wEndBoardCell
        lda     #$01e0
        sta     wEndBoardCell+2
        lda     wRoundResult
        and     #$0001
        sta     wEndBoardLost
        lda     wRoundResult
        and     #$0002
        sta     wEndBoardLost+2
        ldx     #$0008
        jsr     RunRoundEnd
@loop:
        ldy     #$0000
        jsr     EndBoardStep
        ldy     #$0002
        jsr     EndBoardStep
        ldx     #$0001
        jsr     RunRoundEnd
        lda     wEndBoardLeft
        and     wEndBoardLeft+2
        bpl     @loop
        ldx     #$003c
        jsr     RunRoundEnd
        lda     #$0001
        sta     wSendPalette
        stz     wSendSign
        jsr     CountMatchResult
        jsr     LoadResultTextArt
        jsr     HideHeldBalls
        ldx     #$0001
        jsr     RunRoundEnd
        lda     #$0001
        sta     wSendSign
        jsr     InitResultTexts
        ldx     #$00b4
@countLoop:
        phx
        jsl     SpriteSlotReset
        jsr     MoveResultTexts
        jsl     DrawResultTexts
        jsl     DrawBoardSprites
        jsl     SpriteSlotFinish
        ldx     #$0001
        jsr     RunResult
        plx
        dex
        bne     @countLoop
        stz     wSendPalette
        ldx     #$0001
        jsr     WaitResult
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ EndBoardStep ]  $80F344
; next ball of the board of player Y, from the bottom up: it turns gray if the player lost,
; and pops otherwise

EndBoardStep:
        sty     wPlayer
@loop:
        lda     wEndBoardLeft,y
        bmi     @return
        dec     a
        sta     wEndBoardLeft,y
        bmi     @return
        ldx     wEndBoardCell,y
        dex
        dex
        txa
        sta     wEndBoardCell,y
        lda     f:wBoard,x
        beq     @loop
        cmp     #$ffff
        beq     @loop
        pha
        lda     wEndBoardLost,y
        bne     @ifVar09ecNonZero
        sta     f:wBoard,x
        stx     $b4
        jsl     GetCellPositionFar
        pla
        sta     $b4
        jsl     SpawnPop
        jsl     SpawnBallSprite
        stz     $b4
        jsl     RedrawCell
        bra     @return
@ifVar09ecNonZero:
        pla
        ora     #$8000
        sta     f:wBoard,x
        pha
        stx     $b4
        jsl     GetCellPositionFar
        pla
        sta     $b4
        jsl     RedrawCell
@return:
        rts

; ------------------------------------------------------------------------------

; [ InitResultTexts ]  $80F3A0

InitResultTexts:
        ldy     #$0000
        jsr     InitResultText
        ldy     #$0002

; ------------------------------------------------------------------------------

; [ InitResultText ]  $80F3A9
; picks one of 4 ways for the text to come in

InitResultText:
        lda     #$0000
        sta     wEndBoardLeft,y
        sta     wEndBoardCell,y
        jsl     RngNext
        and     #$0003
        sta     wEndBoardLost,y
        rts

; ------------------------------------------------------------------------------

; [ MoveResultTexts ]  $80F3BD

MoveResultTexts:
        ldy     #$0000
        jsr     MoveResultText
        ldy     #$0002

; ------------------------------------------------------------------------------

; [ MoveResultText ]  $80F3C6
; 0 and 1 circle around the board, 2 drops in from above, 3 slides in from the side

MoveResultText:
        lda     wEndBoardLeft,y
        inc     a
        sta     wEndBoardLeft,y
        lda     wEndBoardLost,y
        bne     @ifVar09ecNonZero
        jmp     @ifVar09ecZero
@ifVar09ecNonZero:
        dec     a
        beq     @ifCountZero2
        dec     a
        beq     @ifCountZero
        lda     #$0050
        sta     wResultY,y
        dey
        iny
        bne     @ifCountNonZero
        lda     wEndBoardLeft,y
        cmp     #$000e
        bcc     @ifVar09e8Below14
        lda     .loword(ResultCenterX),y
        sta     wResultX,y
        rts
@ifVar09e8Below14:
        asl     a
        asl     a
        asl     a
        sec
        sbc     #$0070
        clc
        adc     .loword(ResultCenterX),y
        sta     wResultX,y
        rts
@ifCountNonZero:
        lda     wEndBoardLeft,y
        cmp     #$000e
        bcc     @ifVar09e8Below142
        lda     .loword(ResultCenterX),y
        sta     wResultX,y
        rts
@ifVar09e8Below142:
        asl     a
        asl     a
        asl     a
        sec
        sbc     #$0070
        eor     #$ffff
        inc     a
        clc
        adc     .loword(ResultCenterX),y
        sta     wResultX,y
        rts
@ifCountZero:
        lda     .loword(ResultCenterX),y
        sta     wResultX,y
        lda     wEndBoardLeft,y
        cmp     #$000a
        bcc     @ifVar09e8Below10
        lda     #$0050
        sta     wResultY,y
        rts
@ifVar09e8Below10:
        asl     a
        asl     a
        asl     a
        sec
        sbc     #$0000
        sta     wResultY,y
        rts
@ifCountZero2:
        lda     wEndBoardLeft,y
        asl     a
        asl     a
        and     #$01fc
        bit     #$0100
        bne     @ifVar0100HasBits0100
        and     #$00fe
        tax
        lda     f:AimTbl2,x
        sta     $b0
        lda     f:AimTbl1,x
        sta     $b2
        bra     @join
@ifVar0100HasBits0100:
        and     #$00fe
        tax
        lda     f:AimTbl2,x
        eor     #$ffff
        inc     a
        sta     $b0
        lda     f:AimTbl1,x
        eor     #$ffff
        inc     a
        sta     $b2
@join:
        lda     $b0
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        bit     #$0800
        beq     @skipIfVar0800NoBits0800
        ora     #$f000
        inc     a
@skipIfVar0800NoBits0800:
        clc
        adc     .loword(ResultCenterX),y
        sta     wResultX,y
        lda     $b2
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        bit     #$0800
        beq     @skipIfVar0800NoBits08002
        ora     #$f000
        inc     a
@skipIfVar0800NoBits08002:
        clc
        adc     #$0050
        sta     wResultY,y
        rts
@ifVar09ecZero:
        lda     wEndBoardLeft,y
        asl     a
        asl     a
        asl     a
        and     #$01f8
        bit     #$0100
        bne     @ifVar0100HasBits0100
        eor     #$01f8
        bra     @ifVar0100HasBits0100

; ------------------------------------------------------------------------------

; $80F4BC-$80F4BF (4 bytes)

ResultCenterX:
        .incbin "assets/data/bank_80/80f4bc.bin"

; ------------------------------------------------------------------------------

; [ HideTubePuff ]  $80F4C0

HideTubePuff:
.a16
        lda     wTwoBoards
        asl     a
        tay
        lda     .loword(TubePuffOffsets),y
        phy
        jsr     HideTubePuff1
        ply
        lda     .loword(TubePuffOffsets+2),y

; ------------------------------------------------------------------------------

; [ HideTubePuff1 ]  $80F4D0

HideTubePuff1:
        tay
        lda     #$e000
        sta     wOamBuf+4,y
        rts

; ------------------------------------------------------------------------------

; [ HideHeldBalls ]  $80F4D8

HideHeldBalls:
        ldy     wTwoBoards
        lda     .loword(HeldBallOffsets),y
        tay
        lda     #$e000
        sta     wOamBuf,y
        sta     wOamBuf+8,y
        sta     wOamBuf+4,y
        sta     wOamBuf+$0c,y
        rts

; ------------------------------------------------------------------------------

; [ HideBoardEffects ]  $80F4EF

HideBoardEffects:
        ldy     wTwoBoards
        lda     .loword(BoardEffectOffsets),y
        tay
        lda     #$e000
        sta     wOamBuf,y
        sta     wOamBuf+4,y
        sta     wOamBuf+8,y
        sta     wOamBuf+$0c,y
        rts

; ------------------------------------------------------------------------------

; [ WaitResult ]  $80F506
; waits X frames, without drawing

WaitResult:
        phx
        jsl     L_85F43A
        jsr     HideTubePuff
        jsr     CheckDemoExit
        lda     wDemoSkipped
        bne     @return
        jsl     WaitFrame
        plx
        dex
        bne     WaitResult
        rts
@return:
        plx
        rts

; ------------------------------------------------------------------------------

; [ RunRoundEnd ]  $80F521
; waits X frames, and keeps drawing and moving everything

RunRoundEnd:
        phx
        jsl     L_85F43A
        lda     wTwoBoards
        beq     @skipIfTwoBoardsZero
        lda     wPlayer
        pha
        eor     #$0002
        sta     wPlayer
        jsl     CharacterAnimScripts
        jsl     CharacterDraw
        pla
        sta     wPlayer
@skipIfTwoBoardsZero:
        jsl     CharacterAnimScripts
        jsl     CharacterDraw
        jsl     SpriteSlotReset
        jsl     MoveFallingBalls
        jsl     UpdatePops
        jsl     RunSpecialEffect
        jsl     DrawFallingBalls
        jsl     DrawPops
        jsl     DrawBoardSprites
        jsl     DrawSpecialEffect
        jsl     UpdateTutorialRoundEnd
        jsl     UpdateBoss
        jsl     SpriteSlotFinish
        jsr     HideTubePuff
        jsr     CheckDemoExit
        lda     wDemoSkipped
        bne     @return
        jsl     WaitFrame
        plx
        dex
        bne     RunRoundEnd
        rts
@return:
        plx
        rts

; ------------------------------------------------------------------------------

; [ RunResult ]  $80F58B
; the same with only the characters moving

RunResult:
        phx
        jsl     L_85F43A
        lda     wTwoBoards
        beq     @skipIfTwoBoardsZero
        lda     wPlayer
        pha
        eor     #$0002
        sta     wPlayer
        jsl     CharacterAnimScripts
        jsl     CharacterDraw
        pla
        sta     wPlayer
@skipIfTwoBoardsZero:
        jsl     CharacterAnimScripts
        jsl     CharacterDraw
        jsr     HideTubePuff
        jsr     CheckDemoExit
        lda     wDemoSkipped
        bne     @return
        jsl     WaitFrame
        plx
        dex
        bne     RunResult
        rts
@return:
        plx
        rts

; ------------------------------------------------------------------------------

; $80F5C9-$80F5E8 (32 bytes)

; offsets in wOamBuf of sprites to hide: one board, two boards
TubePuffOffsets:
        .incbin "assets/data/bank_80/80f5c9.bin", $0000, $0002
        .incbin "assets/data/bank_80/80f5c9.bin", $0002, $0006
BoardEffectOffsets:
        .incbin "assets/data/bank_80/80f5c9.bin", $0008, $0004
HeldBallOffsets:
        .incbin "assets/data/bank_80/80f5c9.bin", $000c, $0004
BoardSpriteFirst:
        .incbin "assets/data/bank_80/80f5c9.bin", $0010, $0004
BoardSpriteEnd:
        .incbin "assets/data/bank_80/80f5c9.bin", $0014, $0004
BoardSpritePos:
        .incbin "assets/data/bank_80/80f5c9.bin", $0018
