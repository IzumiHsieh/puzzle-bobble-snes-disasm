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
@f1df:
        lda     f:D_80F1A4,x
        sta     wPalBuf+$1e0,x
        dex
        dex
        bpl     @f1df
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
        beq     @f20d
        jmp     L_80F293
@f20d:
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
@f257:
        ldy     wPlayer
        jsr     L_80F344
        phy
        ldx     #$0001
        jsr     L_80F521
        ply
        lda     $0a40
        bne     @f27a
        lda     $09e8,y
        bpl     @f257
        ldx     #$003c
        jsr     L_80F521
        lda     $0a40
        bne     @f27a
@f27a:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_80F27D ]  $80F27D

L_80F27D:
        pha
        lda     wDemoMode
        beq     @f291
        lda     wJoy1Press
        ora     wJoy2Press
        and     #$1000
        beq     @f291
        sta     $0a40
@f291:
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
@f2d6:
        ldy     #$0000
        jsr     L_80F344
        ldy     #$0002
        jsr     L_80F344
        ldx     #$0001
        jsr     L_80F521
        lda     $09e8
        and     $09ea
        bpl     @f2d6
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
@f31a:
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
        bne     @f31a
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
@f347:
        lda     $09e8,y
        bmi     @f39f
        dec     a
        sta     $09e8,y
        bmi     @f39f
        ldx     $09e4,y
        dex
        dex
        txa
        sta     $09e4,y
        lda     f:wBoard,x
        beq     @f347
        cmp     #$ffff
        beq     @f347
        pha
        lda     $09ec,y
        bne     @f389
        sta     f:wBoard,x
        stx     $b4
        jsl     L_80A856
        pla
        sta     $b4
        jsl     L_80E099
        jsl     SpawnBallSprite
        stz     $b4
        jsl     RedrawCell
        bra     @f39f
@f389:
        pla
        ora     #$8000
        sta     f:wBoard,x
        pha
        stx     $b4
        jsl     L_80A856
        pla
        sta     $b4
        jsl     RedrawCell
@f39f:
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
        bne     @f3d5
        jmp     @f4a9
@f3d5:
        dec     a
        beq     @f445
        dec     a
        beq     @f425
        lda     #$0050
        sta     $09f4,y
        dey
        iny
        bne     @f403
        lda     $09e8,y
        cmp     #$000e
        bcc     @f3f4
        lda     .loword(D_80F4BC),y
        sta     $09f0,y
        rts
@f3f4:
        asl     a
        asl     a
        asl     a
        sec
        sbc     #$0070
        clc
        adc     .loword(D_80F4BC),y
        sta     $09f0,y
        rts
@f403:
        lda     $09e8,y
        cmp     #$000e
        bcc     @f412
        lda     .loword(D_80F4BC),y
        sta     $09f0,y
        rts
@f412:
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
@f425:
        lda     .loword(D_80F4BC),y
        sta     $09f0,y
        lda     $09e8,y
        cmp     #$000a
        bcc     @f43a
        lda     #$0050
        sta     $09f4,y
        rts
@f43a:
        asl     a
        asl     a
        asl     a
        sec
        sbc     #$0000
        sta     $09f4,y
        rts
@f445:
        lda     $09e8,y
        asl     a
        asl     a
        and     #$01fc
        bit     #$0100
        bne     @f464
        and     #$00fe
        tax
        lda     f:AimTbl2,x
        sta     $b0
        lda     f:AimTbl1,x
        sta     $b2
        bra     @f47c
@f464:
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
@f47c:
        lda     $b0
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        bit     #$0800
        beq     @f48b
        ora     #$f000
        inc     a
@f48b:
        clc
        adc     .loword(D_80F4BC),y
        sta     $09f0,y
        lda     $b2
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        bit     #$0800
        beq     @f4a1
        ora     #$f000
        inc     a
@f4a1:
        clc
        adc     #$0050
        sta     $09f4,y
        rts
@f4a9:
        lda     $09e8,y
        asl     a
        asl     a
        asl     a
        and     #$01f8
        bit     #$0100
        bne     @f464
        eor     #$01f8
        bra     @f464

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
        bne     @f51f
        jsl     L_8584A5
        plx
        dex
        bne     L_80F506
        rts
@f51f:
        plx
        rts

; ------------------------------------------------------------------------------

; [ L_80F521 ]  $80F521

L_80F521:
        phx
        jsl     L_85F43A
        lda     wTwoBoards
        beq     @f541
        lda     wPlayer
        pha
        eor     #$0002
        sta     wPlayer
        jsl     CharacterAnimScripts
        jsl     CharacterDraw
        pla
        sta     wPlayer
@f541:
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
        jsl     L_85EAD3
        jsl     L_85EF7A
        jsl     SpriteSlotFinish
        jsr     L_80F4C0
        jsr     L_80F27D
        lda     $0a40
        bne     @f589
        jsl     L_8584A5
        plx
        dex
        bne     L_80F521
        rts
@f589:
        plx
        rts

; ------------------------------------------------------------------------------

; [ L_80F58B ]  $80F58B

L_80F58B:
        phx
        jsl     L_85F43A
        lda     wTwoBoards
        beq     @f5ab
        lda     wPlayer
        pha
        eor     #$0002
        sta     wPlayer
        jsl     CharacterAnimScripts
        jsl     CharacterDraw
        pla
        sta     wPlayer
@f5ab:
        jsl     CharacterAnimScripts
        jsl     CharacterDraw
        jsr     L_80F4C0
        jsr     L_80F27D
        lda     $0a40
        bne     @f5c7
        jsl     L_8584A5
        plx
        dex
        bne     L_80F58B
        rts
@f5c7:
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
