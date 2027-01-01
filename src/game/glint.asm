; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: glint.asm                                                            |
; |                                                                            |
; | description: ball glint effect                                             |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; $80FBA4-$80FBAB (8 bytes)

EffectOamOffsets:
        .incbin "assets/data/bank_80/80fba4.bin", $0000, $0004
EffectOamHiOffsets:
        .incbin "assets/data/bank_80/80fba4.bin", $0004

; ------------------------------------------------------------------------------

; [ InitBoardEffects ]  $80FBAC

InitBoardEffects:
        php
        longai
        stz     wFlashTimer
        stz     wFlashTimer+2
        stz     wFlashStep
        stz     wFlashStep+2
        stz     wFlashPos
        stz     wFlashPos+2
        stz     wFlashCell
        stz     wFlashCell+2
        stz     wLandingPos
        stz     wLandingPos+2
        stz     wLandingSpotCell
        stz     wLandingSpotCell+2
        stz     wGlintStep
        stz     wGlintStep+2
        stz     wGlintTimer
        stz     wGlintTimer+2
        stz     wGlintPos
        stz     wGlintPos+2
        stz     wGlintCell
        stz     wGlintCell+2
        plp
        rtl

; ------------------------------------------------------------------------------

; [ BoardToScreen ]  $80FBED
; A = screen position (x low, y high) of position $b0, $b2 in the board picture

BoardToScreen:
        phy
        lda     $b2
        clc
        adc     #$0020
        xba
        pha
        lda     wTwoBoards
        beq     @ifTwoBoardsZero
        dey
        bpl     @ifCountPositive
        iny
        lda     #$0010
        bra     @join
@ifCountPositive:
        iny
        lda     #$0090
        bra     @join
@ifTwoBoardsZero:
        lda     #$0050
@join:
        clc
        adc     $b0
        ora     $01,s
        sta     $01,s
        pla
        ply
        rts

; ------------------------------------------------------------------------------

; [ SetLandingSpot ]  $80FC17
; remembers where the shot lands: position and cell $b4

SetLandingSpot:
        phy
        php
        phb
        phk
        plb
        longai
        ldy     wPlayer
        jsr     BoardToScreen
        sta     wLandingPos,y
        lda     $b4
        sta     wLandingSpotCell,y
        plb
        plp
        ply
        rtl

; ------------------------------------------------------------------------------

; [ StartLandingFlash ]  $80FC30
; starts the white flash there, if there is still a ball

StartLandingFlash:
        phx
        phy
        php
        phb
        phk
        plb
        longai
        lda     wLandingSpotCell,y
        tax
        lda     f:wBoard,x
        beq     @return
        lda     wLandingSpotCell,y
        sta     wFlashCell,y
        lda     wLandingPos,y
        sta     wFlashPos,y
        lda     #$0001
        sta     wFlashTimer,y
        dec     a
        dec     a
        sta     wFlashStep,y
@return:
        plb
        plp
        ply
        plx
        rtl

; ------------------------------------------------------------------------------

; [ MoveEffectsDown ]  $80FC5E
; moves the flash and the glint down with the board

MoveEffectsDown:
        phy
        php
        phb
        phk
        plb
        longai
        ldy     wPlayer
        clc
        lda     #$0c00
        adc     wFlashPos,y
        sta     wFlashPos,y
        lda     #$0c00
        adc     wLandingPos,y
        sta     wLandingPos,y
        lda     #$0c00
        adc     wGlintPos,y
        sta     wGlintPos,y
        lda     #$0010
        adc     wFlashCell,y
        sta     wFlashCell,y
        lda     #$0010
        adc     wLandingSpotCell,y
        sta     wLandingSpotCell,y
        lda     #$0010
        adc     wGlintCell,y
        sta     wGlintCell,y
        plb
        plp
        ply
        rtl

; ------------------------------------------------------------------------------

; [ UpdateBoardEffects ]  $80FCA3

UpdateBoardEffects:
        phy
        php
        phb
        phk
        plb
        longai
        ldy     #$0000
        jsr     UpdateLandingFlash
        jsr     GlintUpdate             ; glint, player 1 board (Y=0)
        ldy     #$0002
        jsr     UpdateLandingFlash
        jsr     GlintUpdate             ; glint, player 2 board (Y=2)
        plb
        plp
        ply
        rtl

; ------------------------------------------------------------------------------

; [ UpdateLandingFlash ]  $80FCC0

UpdateLandingFlash:
        phy
        lda     wFlashCell,y
        tax
        lda     f:wBoard,x
        beq     @join
        lda     wFlashTimer,y
        beq     @return
        dec     a
        bne     @join
        lda     wFlashStep,y
        inc     a
        sta     wFlashStep,y
        asl     a
        tax
        lda     .loword(FlashTimes),x
@join:
        sta     wFlashTimer,y
@return:
        ply
        rts

; ------------------------------------------------------------------------------

; [ GlintUpdate ]  $80FCE4
; Y = player*2, once per board per unpaused frame. Picks a random spot; 2nd/3rd RNG call of the frame.
; Empty spot: pick again next frame (an empty P2 board in 1P does this every frame).
; Occupied spot: 3 animation steps of 6 frames, then pick again.

; one picker per board. empty spot: pick again next frame (so an empty P2
; board costs one RNG call every unpaused frame). occupied spot: 3 steps of
; 6 frames, then pick again. not run while paused
GlintUpdate:
        phy
        lda     wGlintCell,y            ; glint spot (cell offset)
        tax
        lda     f:wBoard,x              ; spot empty? pick a new one
        beq     @join
        lda     wGlintTimer,y           ; frames left in this step
        beq     @join
        dec     a
        bne     @join2
        lda     wGlintStep,y            ; animation step
        inc     a
@loop:
        sta     wGlintStep,y
        asl     a
        tax
        lda     .loword(GlintFrameTbl),x
        bne     @join2
@join:
        jsl     RngNext                 ; RNG: new glint spot
        and     #$007f                  ; (rng & $7F)*2 mod $A0, + $10: a word in rows 1..10
        asl     a
        cmp     #$00a0
        bcc     @skipIfRngNextResultBelow160
        sbc     #$00a0
@skipIfRngNextResultBelow160:
        clc
        adc     #$0010
        sta     $b0
        tya
        lsr     a
        xba
        ora     $b0
        sta     $b4
        sta     wGlintCell,y            ; save spot
        jsl     GetCellPositionFar
        jsr     BoardToScreen
        sta     wGlintPos,y
        lda     #$0000
        bra     @loop
@join2:
        sta     wGlintTimer,y
        ply
        rts

; ------------------------------------------------------------------------------

; $80FD39-$80FD70 (56 bytes)

FlashTimes:
        .incbin "assets/data/bank_80/80fd39.bin", $0000, $000c
FlashPositions:
        .incbin "assets/data/bank_80/80fd39.bin", $000c, $000a
FlashTiles:
        .incbin "assets/data/bank_80/80fd39.bin", $0016, $000a
FlashHiBits:
        .incbin "assets/data/bank_80/80fd39.bin", $0020, $000a
GlintFrameTbl:
        .incbin "assets/data/bank_80/80fd39.bin", $002a, $0008
GlintVisible:
        .incbin "assets/data/bank_80/80fd39.bin", $0032

; ------------------------------------------------------------------------------

; [ DrawBoardEffects ]  $80FD71
; draws the flash and the glint of both boards, or hides them while a message is shown

DrawBoardEffects:
        phy
        php
        phb
        phk
        plb
        longai
        stz     $be
        ldy     wTwoBoards
        lda     .loword(EffectOamOffsets),y
        sta     $c0
        lda     .loword(EffectOamHiOffsets),y
        sta     $c4
        lda     wHideBoardEffects
        bne     @ifVar098aNonZero
        ldy     #$0000
        jsr     DrawLandingFlash
        ldy     #$0002
        jsr     DrawLandingFlash
        ldy     #$0000
        jsr     DrawGlint
        ldy     #$0002
        jsr     DrawGlint
        bra     @join
@ifVar098aNonZero:
        jsr     DrawNoEffect
        jsr     DrawNoEffect
        jsr     DrawNoEffect
        jsr     DrawNoEffect
@join:
        shorta
        ldy     $c4
        lda     $be
        sta     wOamHiBuf,y
        plb
        plp
        ply
        rtl

; ------------------------------------------------------------------------------

; [ DrawLandingFlash ]  $80FDBF

DrawLandingFlash:
.a16
        lda     wFlashTimer,y
        beq     DrawNoEffect
        lda     wShakeOffset,y
        xba
        eor     #$ffff
        sec
        adc     wFlashPos,y
        sta     $b0
        lda     wFlashStep,y
        asl     a
        tay
        clc
        lda     .loword(FlashPositions),y
        bmi     DrawNoEffect
        adc     $b0
        sta     $b0
        lda     .loword(FlashTiles),y
        sta     $b2
        lda     .loword(FlashHiBits),y
        sta     $b4
        bra     StoreEffectSprite

; ------------------------------------------------------------------------------

; [ DrawGlint ]  $80FDEC
; draws the glint of a normal ball. not while a ball rises from below

DrawGlint:
        lda     wTwoBoards
        bne     @skipIfTwoBoardsNonZero
        cpy     wPlayer
        bne     DrawNoEffect
@skipIfTwoBoardsNonZero:
        lda     wBallRising
        bne     DrawNoEffect
        lda     wShakeOffset,y
        xba
        eor     #$ffff
        sec
        adc     wGlintPos,y
        sta     $b0
        lda     wGlintStep,y
        asl     a
        tax
        lda     .loword(GlintVisible),x
        beq     DrawNoEffect
        lda     wGlintCell,y
        tax
        lda     f:wBoard,x
        dec     a
        cmp     #$0007
        bcs     DrawNoEffect
        asl     a
        tax
        lda     f:BallSpriteTiles,x
        ora     #$3000
        sta     $b2
        lda     #$0080
        sta     $b4
        bra     StoreEffectSprite

; ------------------------------------------------------------------------------

; [ DrawNoEffect ]  $80FE32
; hides the sprite. the other two go on after it: position $b0, tile $b2, high table bits $b4

DrawNoEffect:
        lda     #$e000
        sta     $b0
        stz     $b2
        stz     $b4

StoreEffectSprite:
        ldy     $c0
        lda     $b0
        sta     wOamBuf,y
        lda     $b2
        sta     wOamBuf+2,y
        iny
        iny
        iny
        iny
        sty     $c0
        lda     $be
        lsr     a
        lsr     a
        ora     $b4
        sta     $be
        rts

; ------------------------------------------------------------------------------

; $80FE56-$80FEFF (170 bytes, trailing $ff padding is trimmed)

Padding_80FE56:
        .incbin "assets/data/bank_80/80fe56.bin"
