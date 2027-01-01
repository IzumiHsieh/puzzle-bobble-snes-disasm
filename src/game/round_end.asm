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

D_80F1A4:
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
        stz     $0a40
        lda     #$8000
        sta     $0ab4
        stz     $036e
        lda     #$0001
        sta     $03ba
        ldx     #$001e
@countLoop:
        lda     f:D_80F1A4,x
        sta     wPalBuf+$1e0,x
        dex
        dex
        bpl     @countLoop
        jsr     L_80F998
        jsr     L_80F4C0
        jsr     L_80F4EF
        jsr     L_80F4D8
        ldx     #$0001
        jsr     L_80F521
        lda     #$0001
        sta     $036e
        stz     $03ba
        lda     wTwoBoards
        beq     @ifTwoBoardsZero
        jmp     L_80F293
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
        jsr     L_80F4EF
        jsr     L_80FA16
        lda     #$0070
        sta     $09e8
        sta     $09ea
        lda     #$00e0
        sta     $09e4
        lda     #$01e0
        sta     $09e6
        lda     wRoundResult
        and     #$0001
        sta     $09ec
        lda     wRoundResult
        and     #$0002
        sta     $09ee
@loop:
        ldy     wPlayer
        jsr     L_80F344
        phy
        ldx     #$0001
        jsr     L_80F521
        ply
        lda     $0a40
        bne     @return
        lda     $09e8,y
        bpl     @loop
        ldx     #$003c
        jsr     L_80F521
        lda     $0a40
        bne     @return
@return:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_80F27D ]  $80F27D

L_80F27D:
        pha
        lda     wDemoMode
        beq     @return
        lda     wJoy1Press
        ora     wJoy2Press
        and     #$1000
        beq     @return
        sta     $0a40
@return:
        pla
        rts

L_80F293:
        lda     #$0004
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        jsr     L_80F4EF
        jsr     L_80FA16
        lda     #$0070
        sta     $09e8
        sta     $09ea
        lda     #$00e0
        sta     $09e4
        lda     #$01e0
        sta     $09e6
        lda     wRoundResult
        and     #$0001
        sta     $09ec
        lda     wRoundResult
        and     #$0002
        sta     $09ee
        ldx     #$0008
        jsr     L_80F521
@loop:
        ldy     #$0000
        jsr     L_80F344
        ldy     #$0002
        jsr     L_80F344
        ldx     #$0001
        jsr     L_80F521
        lda     $09e8
        and     $09ea
        bpl     @loop
        ldx     #$003c
        jsr     L_80F521
        lda     #$0001
        sta     $03ba
        stz     $036e
        jsr     L_80FB5C
        jsr     L_80F911
        jsr     L_80F4D8
        ldx     #$0001
        jsr     L_80F521
        lda     #$0001
        sta     $036e
        jsr     L_80F3A0
        ldx     #$00b4
@countLoop:
        phx
        jsl     SpriteSlotReset
        jsr     L_80F3BD
        jsl     L_80F6D9
        jsl     L_80F5E9
        jsl     SpriteSlotFinish
        ldx     #$0001
        jsr     L_80F58B
        plx
        dex
        bne     @countLoop
        stz     $03ba
        ldx     #$0001
        jsr     L_80F506
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_80F344 ]  $80F344

L_80F344:
        sty     wPlayer
@loop:
        lda     $09e8,y
        bmi     @return
        dec     a
        sta     $09e8,y
        bmi     @return
        ldx     $09e4,y
        dex
        dex
        txa
        sta     $09e4,y
        lda     f:wBoard,x
        beq     @loop
        cmp     #$ffff
        beq     @loop
        pha
        lda     $09ec,y
        bne     @ifVar09ecNonZero
        sta     f:wBoard,x
        stx     $b4
        jsl     GetCellPositionFar
        pla
        sta     $b4
        jsl     L_80E099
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

; [ L_80F3A0 ]  $80F3A0

L_80F3A0:
        ldy     #$0000
        jsr     L_80F3A9
        ldy     #$0002

; ------------------------------------------------------------------------------

; [ L_80F3A9 ]  $80F3A9

L_80F3A9:
        lda     #$0000
        sta     $09e8,y
        sta     $09e4,y
        jsl     RngNext
        and     #$0003
        sta     $09ec,y
        rts

; ------------------------------------------------------------------------------

; [ L_80F3BD ]  $80F3BD

L_80F3BD:
        ldy     #$0000
        jsr     L_80F3C6
        ldy     #$0002

; ------------------------------------------------------------------------------

; [ L_80F3C6 ]  $80F3C6

L_80F3C6:
        lda     $09e8,y
        inc     a
        sta     $09e8,y
        lda     $09ec,y
        bne     @ifVar09ecNonZero
        jmp     @ifVar09ecZero
@ifVar09ecNonZero:
        dec     a
        beq     @ifCountZero2
        dec     a
        beq     @ifCountZero
        lda     #$0050
        sta     $09f4,y
        dey
        iny
        bne     @ifCountNonZero
        lda     $09e8,y
        cmp     #$000e
        bcc     @ifVar09e8Below14
        lda     .loword(D_80F4BC),y
        sta     $09f0,y
        rts
@ifVar09e8Below14:
        asl     a
        asl     a
        asl     a
        sec
        sbc     #$0070
        clc
        adc     .loword(D_80F4BC),y
        sta     $09f0,y
        rts
@ifCountNonZero:
        lda     $09e8,y
        cmp     #$000e
        bcc     @ifVar09e8Below142
        lda     .loword(D_80F4BC),y
        sta     $09f0,y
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
        adc     .loword(D_80F4BC),y
        sta     $09f0,y
        rts
@ifCountZero:
        lda     .loword(D_80F4BC),y
        sta     $09f0,y
        lda     $09e8,y
        cmp     #$000a
        bcc     @ifVar09e8Below10
        lda     #$0050
        sta     $09f4,y
        rts
@ifVar09e8Below10:
        asl     a
        asl     a
        asl     a
        sec
        sbc     #$0000
        sta     $09f4,y
        rts
@ifCountZero2:
        lda     $09e8,y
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
        adc     .loword(D_80F4BC),y
        sta     $09f0,y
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
        sta     $09f4,y
        rts
@ifVar09ecZero:
        lda     $09e8,y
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

D_80F4BC:
        .incbin "assets/data/bank_80/80f4bc.bin"

; ------------------------------------------------------------------------------

; [ L_80F4C0 ]  $80F4C0

L_80F4C0:
.a16
        lda     wTwoBoards
        asl     a
        tay
        lda     .loword(D_80F5C9),y
        phy
        jsr     L_80F4D0
        ply
        lda     .loword(D_80F5CB),y

; ------------------------------------------------------------------------------

; [ L_80F4D0 ]  $80F4D0

L_80F4D0:
        tay
        lda     #$e000
        sta     wOamBuf+4,y
        rts

; ------------------------------------------------------------------------------

; [ L_80F4D8 ]  $80F4D8

L_80F4D8:
        ldy     wTwoBoards
        lda     .loword(D_80F5D5),y
        tay
        lda     #$e000
        sta     wOamBuf,y
        sta     wOamBuf+8,y
        sta     wOamBuf+4,y
        sta     wOamBuf+$0c,y
        rts

; ------------------------------------------------------------------------------

; [ L_80F4EF ]  $80F4EF

L_80F4EF:
        ldy     wTwoBoards
        lda     .loword(D_80F5D1),y
        tay
        lda     #$e000
        sta     wOamBuf,y
        sta     wOamBuf+4,y
        sta     wOamBuf+8,y
        sta     wOamBuf+$0c,y
        rts

; ------------------------------------------------------------------------------

; [ L_80F506 ]  $80F506

L_80F506:
        phx
        jsl     L_85F43A
        jsr     L_80F4C0
        jsr     L_80F27D
        lda     $0a40
        bne     @return
        jsl     WaitFrame
        plx
        dex
        bne     L_80F506
        rts
@return:
        plx
        rts

; ------------------------------------------------------------------------------

; [ L_80F521 ]  $80F521

L_80F521:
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
        jsl     L_80DDE7
        jsl     L_80E0E8
        jsl     RunSpecialEffect
        jsl     L_80DF3F
        jsl     L_80E10F
        jsl     L_80F5E9
        jsl     L_85E638
        jsl     UpdateTutorialRoundEnd
        jsl     L_85EF7A
        jsl     SpriteSlotFinish
        jsr     L_80F4C0
        jsr     L_80F27D
        lda     $0a40
        bne     @return
        jsl     WaitFrame
        plx
        dex
        bne     L_80F521
        rts
@return:
        plx
        rts

; ------------------------------------------------------------------------------

; [ L_80F58B ]  $80F58B

L_80F58B:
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
        jsr     L_80F4C0
        jsr     L_80F27D
        lda     $0a40
        bne     @return
        jsl     WaitFrame
        plx
        dex
        bne     L_80F58B
        rts
@return:
        plx
        rts

; ------------------------------------------------------------------------------

; $80F5C9-$80F5E8 (32 bytes)

D_80F5C9:
        .incbin "assets/data/bank_80/80f5c9.bin", $0000, $0002
D_80F5CB:
        .incbin "assets/data/bank_80/80f5c9.bin", $0002, $0006
D_80F5D1:
        .incbin "assets/data/bank_80/80f5c9.bin", $0008, $0004
D_80F5D5:
        .incbin "assets/data/bank_80/80f5c9.bin", $000c, $0004
D_80F5D9:
        .incbin "assets/data/bank_80/80f5c9.bin", $0010, $0004
D_80F5DD:
        .incbin "assets/data/bank_80/80f5c9.bin", $0014, $0004
D_80F5E1:
        .incbin "assets/data/bank_80/80f5c9.bin", $0018
