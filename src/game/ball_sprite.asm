; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: ball_sprite.asm                                                      |
; |                                                                            |
; | description: falling and flying ball sprites                               |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; [ InitFallingBalls ]  $80DCEA
; empties the list of the 32 moving balls: $7f:f100 speed (0 = free), $7f:dc00 kind (0 falls,
; 1 rises from below, 2 a freed monster that falls), $7f:d600 x, $7f:d700 y, $7f:f200 tile

InitFallingBalls:
        php
        phb
        longai
        lda     wTwoBoards
        bne     @ifTwoBoardsNonZero
        ldx     #$0262
        stx     wFallOam
        ldx     #$0327
        stx     wFallOamHi
        ldx     #$003e
        stx     wFallLast
        bra     @join
@ifTwoBoardsNonZero:
        ldx     #$0222
        stx     wFallOam
        ldx     #$0323
        stx     wFallOamHi
        ldx     #$003e
        stx     wFallLast
@join:
        shorta
        lda     #$7f
        pha
        plb
        longa
@countLoop:
        stz     .loword(wFallSpeed),x
        dex
        dex
        bpl     @countLoop
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ SpawnFallingBall ]  $80DD2B
; ball $b4 falls from position $b0, $b2 of the board picture

SpawnFallingBall:
        phx
        phy
        php
        phb
        longi
        ldy     wFallLast
        shorta
        lda     #$7f
        pha
        plb
        longa
@countLoop:
        lda     .loword(wFallSpeed),y
        beq     @ifVarf100Zero
        dey
        dey
        bpl     @countLoop
@return:
        plb
        plp
        ply
        plx
        rtl
@ifVarf100Zero:
        sta     .loword(wFallKind),y
        inc     a
        sta     .loword(wFallSpeed),y
        lda     f:wTwoBoards
        asl     a
        ora     f:wPlayer
        tax
        lda     f:BallScreenX,x
        clc
        adc     $b0
        sta     .loword(wFallX),y
        lda     #$0020
        clc
        adc     $b2
        xba
        sta     .loword(wFallY),y
        lda     $b4
        dec     a
        asl     a
        tax
        lda     f:BallSpriteTiles,x
        sta     .loword(wFallTile),y
        bra     @return

; ------------------------------------------------------------------------------

; [ SpawnRisingBall ]  $80DD7D
; ball $b4, sent by the opponent, rises from below to position $b0, $b2. returns in $b6 how
; many frames it takes

SpawnRisingBall:
        phx
        phy
        php
        phb
        longi
        ldy     wFallLast
        shorta
        lda     #$7f
        pha
        plb
        longa
@countLoop:
        lda     .loword(wFallSpeed),y
        beq     @ifVarf100Zero
        dey
        dey
        bpl     @countLoop
@skipIfACarryClear:
        stz     $b6
@return:
        plb
        plp
        ply
        plx
        rtl
@ifVarf100Zero:
        lda     #$00b0
        sec
        sbc     $b2
        bcc     @skipIfACarryClear
        pha
        lsr     a
        lsr     a
        lsr     a
        sta     $b6
        pla
        pha
        ora     #$8000
        sta     .loword(wFallSpeed),y
        lda     #$0001
        sta     .loword(wFallKind),y
        lda     f:wTwoBoards
        asl     a
        ora     f:wPlayer
        tax
        lda     f:BallScreenX,x
        clc
        adc     $b0
        sta     .loword(wFallX),y
        pla
        clc
        adc     $b2
        adc     #$0020
        xba
        sta     .loword(wFallY),y
        lda     $b4
        dec     a
        asl     a
        tax
        lda     f:BallSpriteTiles,x
        sta     .loword(wFallTile),y
        bra     @return

; ------------------------------------------------------------------------------

; [ MoveFallingBalls ]  $80DDE7
; one step for each ball. falling ones get faster, rising ones move 8 lines up and sway

MoveFallingBalls:
        php
        phb
        longi
        ldy     wFallLast
        shorta
        lda     #$7f
        pha
        plb
        longa
        lda     #$0000
        sta     f:wBallRising
@countLoop:
        lda     .loword(wFallSpeed),y
        beq     @join
        lda     .loword(wFallKind),y
        beq     @skipIfVardc00Zero
        dec     a
        beq     @ifCountZero
        jsr     AnimateMonster
@skipIfVardc00Zero:
        lda     .loword(wFallSpeed),y
        clc
        adc     #$0030
        sta     .loword(wFallSpeed),y
        adc     .loword(wFallY),y
        sta     .loword(wFallY),y
        cmp     #$e000
        bcc     @join
@skipIfVarf100Positive:
        lda     #$0000
        sta     .loword(wFallSpeed),y
@join:
        dey
        dey
        bpl     @countLoop
        plb
        plp
        rtl
@ifCountZero:
        lda     #$ffff
        sta     f:wBallRising
        lda     .loword(wFallSpeed),y
        sec
        sbc     #$0008
        bpl     @skipIfVarf100Positive
        sta     .loword(wFallSpeed),y
        and     #$001f
        cmp     #$0018
        bcc     @ifABelow24
        lda     .loword(wFallX),y
        dec     a
        sta     .loword(wFallX),y
        bra     @join2
@ifABelow24:
        cmp     #$0008
        bcc     @ifABelow8
        lda     .loword(wFallX),y
        inc     a
        sta     .loword(wFallX),y
        bra     @join2
@ifABelow8:
        lda     .loword(wFallX),y
        dec     a
        sta     .loword(wFallX),y
@join2:
        lda     .loword(wFallY),y
        sec
        sbc     #$0800
        sta     .loword(wFallY),y
        bra     @join

; ------------------------------------------------------------------------------

; [ SpawnBallSprite ]  $80DE74
; uses a free slot in $7F:F100, drops the sprite if none

SpawnBallSprite:
        phx
        phy
        php
        phb
        longi
        ldy     wFallLast
        shorta
        lda     #$7f
        pha
        plb
        longa
@countLoop:
        lda     .loword(wFallSpeed),y
        beq     @ifVarf100Zero
        dey
        dey
        bpl     @countLoop
@return:
        plb
        plp
        ply
        plx
        rtl
@ifVarf100Zero:
        lda     #$fc7f
        sta     .loword(wFallSpeed),y
        lda     #$0002
        sta     .loword(wFallKind),y
        lda     f:wTwoBoards
        asl     a
        ora     f:wPlayer
        tax
        lda     f:BallScreenX,x
        clc
        adc     $b0
        sta     .loword(wFallX),y
        lda     #$0020
        clc
        adc     $b2
        xba
        sta     .loword(wFallY),y
        lda     $b4
        dec     a
        asl     a
        asl     a
        asl     a
        sta     .loword(wFallMonster),y
        lda     #$0000
        sta     .loword(wFallTimer),y
        sta     .loword(wFallFrame),y
        jsr     AnimateMonster
        bra     @return

; ------------------------------------------------------------------------------

; [ AnimateMonster ]  $80DED4
; next picture of a freed monster: 4 pictures, 8 frames each

AnimateMonster:
        phx
        lda     .loword(wFallTimer),y
        inc     a
        cmp     #$0008
        bcc     @skipIfCountBelow8
        lda     .loword(wFallFrame),y
        inc     a
        inc     a
        and     #$0006
        sta     .loword(wFallFrame),y
        lda     #$0000
@skipIfCountBelow8:
        sta     .loword(wFallTimer),y
        lda     .loword(wFallMonster),y
        ora     .loword(wFallFrame),y
        tax
        lda     f:MonsterTiles,x
        sta     .loword(wFallTile),y
        plx
        rts

; ------------------------------------------------------------------------------

; $80DEFF-$80DF3E (64 bytes)

; 4 sprite tiles for each of the 8 colors: the monster in the bubble
MonsterTiles:
        .incbin "assets/data/bank_80/80deff.bin"

; ------------------------------------------------------------------------------

; [ DrawFallingBalls ]  $80DF3F
; draws the falling and rising balls and the monsters. wAltSprites is always set
; during a game, so only the routine in sprite_alt.asm is used

DrawFallingBalls:
        php
        phb
        phk
        plb
        longai
        lda     wAltSprites
        beq     @ifVar0a02Zero
        plb
        plp
        jml     DrawFallingBallsAlt
@ifVar0a02Zero:
        lda     wFallOamHi
        sta     $b8
        lda     wFallOam
        sta     $c0
        inc     a
        inc     a
        sta     $c4
        ldx     wFallLast
        txa
        pha
        asl     a
        tay
        pla
        lsr     a
        lsr     a
        lsr     a
        sta     $be
@countLoop:
        lda     wFallSpeed,x
        beq     @skipIfVar7ff100Zero
        lda     wFallTile,x
        sta     ($c4),y
        lda     wFallY,x
        and     #$ff00
        ora     wFallX,x
        sta     ($c0),y
        dey
        dey
        dey
        dey
        bmi     @skipIfCountNegative
@skipIfVar7ff100Zero:
        dex
        dex
        bpl     @countLoop
        lda     #$e000
@countLoop2:
        sta     ($c0),y
        dey
        dey
        dey
        dey
        bpl     @countLoop2
@skipIfCountNegative:
        lda     #$aaaa
        ldy     #$0000
        sta     ($b8),y
        iny
        iny
        sta     ($b8),y
        ldx     wFallLast
        cpx     #$001e
        beq     @return
        iny
        iny
        sta     ($b8),y
        iny
        iny
        sta     ($b8),y
@return:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; $80DFB8-$80E057 (160 bytes)

; for each ball value: tile attributes, and in bit 0 which of the two sets of PopFrames
PopTiles:
        .incbin "assets/data/bank_80/80dfb8.bin", $0000, $0018
; x of the board on the screen: one board (player 1, 2), two boards
PopScreenX:
        .incbin "assets/data/bank_80/80dfb8.bin", $0018, $0008
; positions and tiles of the 4 sprites in each of the 4 steps
PopPositions:
        .incbin "assets/data/bank_80/80dfb8.bin", $0020, $0002
        .incbin "assets/data/bank_80/80dfb8.bin", $0022, $0002
        .incbin "assets/data/bank_80/80dfb8.bin", $0024, $0002
        .incbin "assets/data/bank_80/80dfb8.bin", $0026, $003a
PopFrames:
        .incbin "assets/data/bank_80/80dfb8.bin", $0060, $0002
        .incbin "assets/data/bank_80/80dfb8.bin", $0062, $0002
        .incbin "assets/data/bank_80/80dfb8.bin", $0064, $0002
        .incbin "assets/data/bank_80/80dfb8.bin", $0066
