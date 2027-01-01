; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: continue.asm                                                         |
; |                                                                            |
; | description: game over / continue screen                                   |
; +----------------------------------------------------------------------------+

.segment "menu_code"

; ------------------------------------------------------------------------------

; [ DrawGameOverPortrait ]  $8FB01C
; draws the crying Bub or Bob

DrawGameOverPortrait:
.a16
        lda     $04d4
        and     #$0001
        sta     $b0
        lda     #$0005
        sta     $b2
        lda     $04d4
        and     #$0001
        clc
        adc     #$0006
        sta     $b4
        jsr     DrawPortrait
        rts

; ------------------------------------------------------------------------------

; [ DrawContinueScreen ]  $8FB039
; draws CONTINUE? with the two choices, or GAME OVER

DrawContinueScreen:
.i16
        ldx     #$0000
        lda     #$0010
@loop:
        sta     $7fb000,x
        inx
        inx
        cpx     #$0800
        bne     @loop
        lda     $051a
        beq     @ifVar051aZero
        jmp     @ifVar051aNonZero
@ifVar051aZero:
        lda     $04dc
        cmp     #$0002
        beq     @ifVar04dcIs2
        stz     $b6
        lda     #$0012
        sta     $b0
        lda     #$0002
        sta     $b2
        lda     #$3410
        sta     $b4
        lda     #.loword(ContinueMap)
        sta     $c0
        shorta
        lda     #^ContinueMap
        sta     $c2
        longa
        lda     #$018e
        sta     $c4
        jsl     CopyTileRectBg2
        bra     @join
@ifVar04dcIs2:
        lda     #$0009
        sta     $b0
        lda     #$0003
        sta     $b2
        lda     #$2000
        sta     $b4
        stz     $b6
        jsr     DrawMessage
@join:
        lda     $04da
        asl     a
        tax
        lda     f:ContinueBoxPos,x
        sta     $c0
        lda     #$0001
        sta     $b0
        lda     #$2010
        sta     $b4
        jsr     DrawMenuBox
        lda     #$0038
        sta     $b0
        lda     $04da
        asl     a
        tax
        lda     f:ContinueCursorY,x
        sta     $b2
        lda     $04d4
        and     #$0002
        tax
        lda     f:ContinueCursorAttr,x
        sta     $b4
        stz     $b6
        ldx     $04e0
        lda     f:BubCursorAnim,x
        sta     $c0
        lda     #$008f
        sta     $c2
        jsl     DrawSpriteList
        rts
@ifVar051aNonZero:
        stz     $b6
        lda     #$0012
        sta     $b0
        lda     #$0002
        sta     $b2
        lda     #$3410
        sta     $b4
        lda     #.loword(GameOverMap)
        sta     $c0
        shorta
        lda     #^GameOverMap
        sta     $c2
        longa
        lda     #$038e
        sta     $c4
        jsl     CopyTileRectBg2
        jsr     DrawGameOverPortrait
        lda     #$e000
        sta     wOamBuf
        sta     wOamBuf+4
        sta     wOamBuf+8
        sta     wOamBuf+$0c
        stz     wOamBuf+2
        stz     wOamBuf+6
        stz     wOamBuf+$0a
        stz     wOamBuf+$0e
        rts

; ------------------------------------------------------------------------------

; [ LeaveContinueScreen ]  $8FB127
; fades out. after GAME OVER it shows the ranking and returns $b0 = 1, otherwise 0

LeaveContinueScreen:
        ldx     #$0020
@countLoop:
        phx
        lda     #$0000
        sta     $b0
        lda     #$0100
        sta     $b2
        jsl     FadePaletteToBlack
        plx
        jsl     WaitFrame
        dex
        bne     @countLoop
        stz     wSendBg2Map
        stz     wSendBg3Map
        lda     $04da
        sta     $b0
        beq     @return
        lda     #$0024
        sta     $b6
        stz     $b4
        stz     $b0
        jsl     QueueSound
        jsl     RankingScreen
        stz     $b0
        inc     $b0
@return:
        rtl

; ------------------------------------------------------------------------------

; [ ContinueScreen ]  $8FB164
; asks whether to go on, and shows GAME OVER if not. $b0: 0 one player (GAME OVER comes
; with a password), 1 against the computer, 2 survival (asks for another try instead of
; CONTINUE?). $b2 = $ffff if joypad 2 plays. returns $b0 = 0 to go on

ContinueScreen:
        lda     $b0
        sta     $04dc
        lda     $b2
        sta     $04d4
        eor     #$ffff
        sta     $04d2
        jsl     SetupScreen
        shorta
        lda     #$52
        sta     hBG1SC
        lda     #$11
        sta     hBG12NBA
        lda     #$00
        sta     hBG34NBA
        longa
        lda     #$aaaa
        sta     $b0
        jsl     ClearScreen
        lda     #$001f
        sta     hTM
        lda     #$0001
        stz     wSendSign
        sta     wSendBg2Map
        sta     wSendBg3Map
        jsr     DrawMenuBackground
        lda     #$0202
        sta     wOamHiBuf
        lda     #.loword(Gfx_89CA5D)
        sta     $c0
        stz     $c4
        lda     #$0002
        sta     $b0
        shorta
        lda     #^Gfx_89CA5D
        sta     $c2
        lda     #$7f
        sta     $c6
        longa
        jsl     DecompressGfx
        lda     #$0040
        sta     $b0
        lda     #$0000
        sta     $c0
        lda     #$1110
        sta     $c4
        shorta
        lda     #$7f
        sta     $c2
        longa
        jsl     CopyToVram
        lda     #$0004
        sta     $b0
        lda     #$0040
        sta     $b2
        lda     #.loword(MenuPatternPal)
        sta     $c0
        shorta
        lda     #^MenuPatternPal
        sta     $c2
        longa
        jsl     LoadPalette
        lda     #.loword(Gfx_8E8000)
        sta     $c0
        stz     $c4
        lda     #$0006
        sta     $b0
        shorta
        lda     #^Gfx_8E8000
        sta     $c2
        lda     #$7f
        sta     $c6
        longa
        jsl     DecompressGfx
        lda     #$00c0
        sta     $b0
        lda     #$0000
        sta     $c0
        lda     #$1130
        sta     $c4
        shorta
        lda     #$7f
        sta     $c2
        longa
        jsl     CopyToVram
        lda     #.loword(Gfx_8D8000)
        sta     $c0
        stz     $c4
        lda     #$02c6
        sta     $b0
        shorta
        lda     #^Gfx_8D8000
        sta     $c2
        lda     #$7f
        sta     $c6
        longa
        jsl     DecompressGfx
        lda     #$58c0
        sta     $b0
        lda     #$0000
        sta     $c0
        lda     #$1190
        sta     $c4
        shorta
        lda     #$7f
        sta     $c2
        longa
        jsl     CopyToVram
        lda     #.loword(Gfx_8DF4A8)
        sta     $c0
        stz     $c4
        lda     #$0032
        sta     $b0
        shorta
        lda     #^Gfx_8DF4A8
        sta     $c2
        lda     #$7f
        sta     $c6
        longa
        jsl     DecompressGfx
        lda     #$0640
        sta     $b0
        lda     #$0000
        sta     $c0
        lda     #$4900
        sta     $c4
        shorta
        lda     #$7f
        sta     $c2
        longa
        jsl     CopyToVram
        lda     #$0010
        sta     $b0
        lda     #$00a0
        sta     $b2
        lda     #.loword(LetteringPal)
        sta     $c0
        shorta
        lda     #^LetteringPal
        sta     $c2
        longa
        jsl     LoadPalette
        lda     #.loword(Gfx_89D886)
        sta     $c0
        stz     $c4
        lda     #$020d
        sta     $b0
        shorta
        lda     #^Gfx_89D886
        sta     $c2
        lda     #$7f
        sta     $c6
        longa
        jsl     DecompressGfx
        lda     #$20d0
        sta     $b0
        lda     #$0000
        sta     $c0
        lda     #$0008
        sta     $c4
        shorta
        lda     #$7f
        sta     $c2
        longa
        jsl     CopyToVram
        lda     #$0008
        sta     $b0
        lda     #$0000
        sta     $b2
        lda     #.loword(MenuTextPal)
        sta     $c0
        shorta
        lda     #^MenuTextPal
        sta     $c2
        longa
        jsl     LoadPalette
        lda     #.loword(Gfx_82A634)
        sta     $c0
        stz     $c4
        lda     #$0200
        sta     $b0
        shorta
        lda     #^Gfx_82A634
        sta     $c2
        lda     #$7f
        sta     $c6
        longa
        jsl     DecompressGfx
        lda     #$4000
        sta     $b0
        lda     #$0000
        sta     $c0
        lda     #$6000
        sta     $c4
        shorta
        lda     #$7f
        sta     $c2
        longa
        jsl     CopyToVram
        lda     #$0020
        sta     $b0
        lda     #$0100
        sta     $b2
        lda     #.loword(MenuBubPal)
        sta     $c0
        shorta
        lda     #^MenuBubPal
        sta     $c2
        longa
        jsl     LoadPalette
        stz     $04da
        lda     #$0078
        sta     $04de
        stz     $04e0
        stz     $051a
        stz     $04f0
        lda     #$0009
        sta     $b0
        lda     #$0000
        sta     $b2
        lda     #$2000
        sta     $b4
        stz     $b6
        jsr     DrawMessage
        lda     #$0009
        sta     $b0
        lda     #$0001
        sta     $b2
        lda     #$2000
        sta     $b4
        stz     $b6
        jsr     DrawMessage
        lda     #$0008
        sta     $b0
        lda     #$0000
        sta     $b2
        lda     #.loword(MenuTextPal)
        sta     $c0
        shorta
        lda     #^MenuTextPal
        sta     $c2
        longa
        jsl     LoadPalette
        lda     #$0004
        sta     $b0
        lda     #$0040
        sta     $b2
        lda     #.loword(MenuPatternPal)
        sta     $c0
        shorta
        lda     #^MenuPatternPal
        sta     $c2
        longa
        jsl     LoadPalette
        lda     #$0010
        sta     $b0
        lda     #$0140
        sta     $b2
        lda     #.loword(VersusLetteringPal)
        sta     $c0
        shorta
        lda     #^VersusLetteringPal
        sta     $c2
        longa
        jsl     LoadPalette
        lda     #$000f
        sta     wINIDISP
        lda     #$0024
        sta     $b6
        stz     $b4
        stz     $b0
        jsl     QueueSound
        bra     @join
@loop:
        jsl     WaitFrame
@join:
        jsr     DrawContinueScreen
        lda     wJoy1Press
        and     $04d2
        sta     $04e8
        lda     wJoy2Press
        and     $04d4
        ora     $04e8
        sta     $04e8
        and     #$2c00
        beq     @join2
        lda     $051a
        bne     @join2
        lda     #$000b
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        lda     $04da
        inc     a
        and     #$0001
        sta     $04da
        lda     #$0078
        sta     $04de
        stz     $04e0
@join2:
        lda     $04e8
        and     #$9080
        bne     @join4
        lda     $051a
        beq     @join3
        lda     $04dc
        beq     @join3
        inc     $04f0
        lda     $04f0
        cmp     #$0258
        beq     @join4
@join3:
        jmp     @join5
@join4:
        lda     #$000c
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        lda     #$0000
        sta     $b6
        stz     $b4
        stz     $b0
        jsl     QueueSound
        ldx     #$001e
@countLoop:
        jsl     WaitFrame
        dex
        bne     @countLoop
        lda     $051a
        bne     @skipIfVar051aNonZero
        lda     $04da
        sta     $051a
        bne     @ifVar04daNonZero
@skipIfVar051aNonZero:
        jmp     LeaveContinueScreen
@ifVar04daNonZero:
        lda     #$0022
        sta     $b6
        stz     $b4
        stz     $b0
        jsl     QueueSound
        jsl     ClearBg3Map
        lda     $04dc
        bne     @skipIfVar04dcNonZero
        lda     #$0009
        sta     $b0
        lda     #$0002
        sta     $b2
        lda     #$2000
        sta     $b4
        stz     $b6
        jsr     DrawMessage
        jsr     EncodePassword
        lda     $b0
        sta     $052e
        lda     $b2
        sta     $0530
        lda     $b4
        sta     $0532
        lda     $b6
        sta     $0534
        lda     $b8
        sta     $0536
        lda     $ba
        sta     $0538
        ldx     #$0000
@loop2:
        lda     $052e,x
        sta     $b0
        lda     #$2000
        sta     $b4
        txa
        asl     a
        clc
        adc     #$0514
        sta     $c0
        phx
        jsr     DrawGlyph
        plx
        inx
        inx
        cpx     #$000c
        bne     @loop2
@skipIfVar04dcNonZero:
        dec     $04de
        bne     @join5
        inc     $04e0
        inc     $04e0
        inc     $04e0
        inc     $04e0
@loop3:
        ldx     $04e0
        lda     f:BubCursorAnim,x
        bne     @ifTbl8F8671NonZero
        stz     $04e0
        bra     @loop3
@ifTbl8F8671NonZero:
        lda     f:BubCursorAnim+2,x
        sta     $04de
@join5:
        jmp     @loop
