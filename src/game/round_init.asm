; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: round_init.asm                                                       |
; |                                                                            |
; | description: per-player round setup, first two balls                       |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; [ InitRoundBothPlayers ]  $809DF6

; runs InitRound for P1, then P2, also in one player: two extra color rolls
InitRoundBothPlayers:
        php
        longai
        stz     $0832
        stz     $0830
        ldy     wPlayer
        phy
        ldy     #$0000
        jsr     InitRound
        iny
        iny
        jsr     InitRound
        lda     wTwoBoards
        beq     @join
        lda     wDemoMode
        bne     @join
        lda     wCurBall
        sta     wCurBall+2
        lda     wNextBall
        sta     wNextBall+2
@join:
        ply
        sty     wPlayer
        plp
        rtl

; ------------------------------------------------------------------------------

; [ InitRound ]  $809E2A
; clears player vars, scans mask, rolls current and next ball

InitRound:
        sty     wPlayer
        lda     #$0000
        sta     $084e,y
        sta     wPlayerState,y
        sta     wRowParity,y
        sta     $08f2,y
        sta     $08e6,y
        sta     $08ea,y
        sta     $08ee,y
        sta     $08f6,y
        jsr     L_80A4AA
        jsl     RngNext                 ; RNG advance for FIRST ball
        jsl     RollColor               ; ROLL first ball
        jsl     L_85EE5B
        sta     wCurBall,y              ; -> $0862 current ball
        jsl     RngNext                 ; RNG advance for SECOND ball
        jsl     RollColor               ; ROLL second ball
        jsl     L_85EE5B
        sta     wNextBall,y             ; -> $086E next ball
        lda     #$7f00
        sta     $085a,y
        lda     #$b400
        sta     $085e,y
        lda     #$6100
        sta     $0866,y
        lda     #$c800
        sta     $086a,y
        rts
