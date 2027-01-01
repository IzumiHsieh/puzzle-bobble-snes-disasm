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

D_80FBA4:
        .incbin "assets/data/bank_80/80fba4.bin", $0000, $0004
D_80FBA8:
        .incbin "assets/data/bank_80/80fba4.bin", $0004

; ------------------------------------------------------------------------------

; [ L_80FBAC ]  $80FBAC

L_80FBAC:
        php
        longai
        stz     $09bc
        stz     $09be
        stz     $09b8
        stz     $09ba
        stz     $09c0
        stz     $09c2
        stz     $09c8
        stz     $09ca
        stz     $09c4
        stz     $09c6
        stz     $09cc
        stz     $09ce
        stz     wGlintStep
        stz     wGlintStep+2
        stz     wGlintTimer
        stz     wGlintTimer+2
        stz     $09dc
        stz     $09de
        stz     wGlintCell
        stz     wGlintCell+2
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_80FBED ]  $80FBED

L_80FBED:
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

; [ L_80FC17 ]  $80FC17

L_80FC17:
        phy
        php
        phb
        phk
        plb
        longai
        ldy     wPlayer
        jsr     L_80FBED
        sta     $09c4,y
        lda     $b4
        sta     $09cc,y
        plb
        plp
        ply
        rtl

; ------------------------------------------------------------------------------

; [ L_80FC30 ]  $80FC30

L_80FC30:
        phx
        phy
        php
        phb
        phk
        plb
        longai
        lda     $09cc,y
        tax
        lda     f:wBoard,x
        beq     @return
        lda     $09cc,y
        sta     $09c8,y
        lda     $09c4,y
        sta     $09c0,y
        lda     #$0001
        sta     $09bc,y
        dec     a
        dec     a
        sta     $09b8,y
@return:
        plb
        plp
        ply
        plx
        rtl

; ------------------------------------------------------------------------------

; [ L_80FC5E ]  $80FC5E

L_80FC5E:
        phy
        php
        phb
        phk
        plb
        longai
        ldy     wPlayer
        clc
        lda     #$0c00
        adc     $09c0,y
        sta     $09c0,y
        lda     #$0c00
        adc     $09c4,y
        sta     $09c4,y
        lda     #$0c00
        adc     $09dc,y
        sta     $09dc,y
        lda     #$0010
        adc     $09c8,y
        sta     $09c8,y
        lda     #$0010
        adc     $09cc,y
        sta     $09cc,y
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
        jsr     L_80FCC0
        jsr     GlintUpdate             ; glint, player 1 board (Y=0)
        ldy     #$0002
        jsr     L_80FCC0
        jsr     GlintUpdate             ; glint, player 2 board (Y=2)
        plb
        plp
        ply
        rtl

; ------------------------------------------------------------------------------

; [ L_80FCC0 ]  $80FCC0

L_80FCC0:
        phy
        lda     $09c8,y
        tax
        lda     f:wBoard,x
        beq     @join
        lda     $09bc,y
        beq     @return
        dec     a
        bne     @join
        lda     $09b8,y
        inc     a
        sta     $09b8,y
        asl     a
        tax
        lda     .loword(D_80FD39),x
@join:
        sta     $09bc,y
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
        jsr     L_80FBED
        sta     $09dc,y
        lda     #$0000
        bra     @loop
@join2:
        sta     wGlintTimer,y
        ply
        rts

; ------------------------------------------------------------------------------

; $80FD39-$80FD70 (56 bytes)

D_80FD39:
        .incbin "assets/data/bank_80/80fd39.bin", $0000, $000c
D_80FD45:
        .incbin "assets/data/bank_80/80fd39.bin", $000c, $000a
D_80FD4F:
        .incbin "assets/data/bank_80/80fd39.bin", $0016, $000a
D_80FD59:
        .incbin "assets/data/bank_80/80fd39.bin", $0020, $000a
GlintFrameTbl:
        .incbin "assets/data/bank_80/80fd39.bin", $002a, $0008
D_80FD6B:
        .incbin "assets/data/bank_80/80fd39.bin", $0032

; ------------------------------------------------------------------------------

; [ L_80FD71 ]  $80FD71

L_80FD71:
        phy
        php
        phb
        phk
        plb
        longai
        stz     $be
        ldy     wTwoBoards
        lda     .loword(D_80FBA4),y
        sta     $c0
        lda     .loword(D_80FBA8),y
        sta     $c4
        lda     $098a
        bne     @ifVar098aNonZero
        ldy     #$0000
        jsr     L_80FDBF
        ldy     #$0002
        jsr     L_80FDBF
        ldy     #$0000
        jsr     L_80FDEC
        ldy     #$0002
        jsr     L_80FDEC
        bra     @join
@ifVar098aNonZero:
        jsr     L_80FE32
        jsr     L_80FE32
        jsr     L_80FE32
        jsr     L_80FE32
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

; [ L_80FDBF ]  $80FDBF

L_80FDBF:
.a16
        lda     $09bc,y
        beq     L_80FE32
        lda     wShakeOffset,y
        xba
        eor     #$ffff
        sec
        adc     $09c0,y
        sta     $b0
        lda     $09b8,y
        asl     a
        tay
        clc
        lda     .loword(D_80FD45),y
        bmi     L_80FE32
        adc     $b0
        sta     $b0
        lda     .loword(D_80FD4F),y
        sta     $b2
        lda     .loword(D_80FD59),y
        sta     $b4
        bra     L_80FE3B

; ------------------------------------------------------------------------------

; [ L_80FDEC ]  $80FDEC

L_80FDEC:
        lda     wTwoBoards
        bne     @skipIfTwoBoardsNonZero
        cpy     wPlayer
        bne     L_80FE32
@skipIfTwoBoardsNonZero:
        lda     $09d0
        bne     L_80FE32
        lda     wShakeOffset,y
        xba
        eor     #$ffff
        sec
        adc     $09dc,y
        sta     $b0
        lda     wGlintStep,y
        asl     a
        tax
        lda     .loword(D_80FD6B),x
        beq     L_80FE32
        lda     wGlintCell,y
        tax
        lda     f:wBoard,x
        dec     a
        cmp     #$0007
        bcs     L_80FE32
        asl     a
        tax
        lda     f:BallSpriteTiles,x
        ora     #$3000
        sta     $b2
        lda     #$0080
        sta     $b4
        bra     L_80FE3B

; ------------------------------------------------------------------------------

; [ L_80FE32 ]  $80FE32

L_80FE32:
        lda     #$e000
        sta     $b0
        stz     $b2
        stz     $b4

L_80FE3B:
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

D_80FE56:
        .incbin "assets/data/bank_80/80fe56.bin"
