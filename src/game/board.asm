; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: board.asm                                                            |
; |                                                                            |
; | description: board clear, ceiling drop, shot path lookup                   |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; [ ClearBoards ]  $809CEC
; empties the boards of both players

ClearBoards:
        php
        phb
        shorta
        lda     #$7f
        pha
        plb
        longai
        lda     #$0000
        ldx     #$01fe
@clearLoop:
        sta     .loword(wBoard),x
        dex
        dex
        bpl     @clearLoop
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ CeilingDrop ]  $809D06
; shifts board down one row, flips parity $0856

CeilingDrop:
        php
        phb
        jsl     MoveEffectsDown
        shorta
        longi
        ldy     wPlayer
        lda     wRowParity,y
        eor     #$01
        sta     wRowParity,y            ; flip parity
        lda     #$7f
        pha
        plb
        longai
        lda     f:wPlayer
        lsr     a
        xba
        tax
        ldy     #$0008
@columnLoop:
        lda     .loword(wBoard+$c0),x   ; shift rows 0..12 down to 1..13, one word column per pass
        sta     .loword(wBoard+$d0),x
        lda     .loword(wBoard+$b0),x
        sta     .loword(wBoard+$c0),x
        lda     .loword(wBoard+$a0),x
        sta     .loword(wBoard+$b0),x
        lda     .loword(wBoard+$90),x
        sta     .loword(wBoard+$a0),x
        lda     .loword(wBoard+$80),x
        sta     .loword(wBoard+$90),x
        lda     .loword(wBoard+$70),x
        sta     .loword(wBoard+$80),x
        lda     .loword(wBoard+$60),x
        sta     .loword(wBoard+$70),x
        lda     .loword(wBoard+$50),x
        sta     .loword(wBoard+$60),x
        lda     .loword(wBoard+$40),x
        sta     .loword(wBoard+$50),x
        lda     .loword(wBoard+$30),x
        sta     .loword(wBoard+$40),x
        lda     .loword(wBoard+$20),x
        sta     .loword(wBoard+$30),x
        lda     .loword(wBoard+$10),x
        sta     .loword(wBoard+$20),x
        lda     .loword(wBoard),x
        sta     .loword(wBoard+$10),x
        lda     f:wSurvival             ; survival (and 2P): empty top row
        bne     @emptyTopRow
        lda     f:wTwoBoards
        bne     @emptyTopRow
        lda     #$ffff                  ; normal level: solid ceiling
        bra     @storeTopCell
@emptyTopRow:
        lda     #$0000
@storeTopCell:
        sta     .loword(wBoard),x       ; write new top row
        inx
        inx
        dey
        bne     @columnLoop
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ PredictShot ]  $809D98
; walks path table for angle $08BA; sets landing $087A and time $0882

PredictShot:
        php
        phb
        shorta
        lda     #$81
        pha
        plb
        longai
        ldy     wPlayer
        tya
        lsr     a
        xba
        sta     $b0
        lda     wAimAngle,y
        and     #$007f
        asl     a
        tax
        lda     wRowParity,y
        bne     @oddParity
        lda     .loword(ShotPathTblRow8),x
        bra     @haveTable
@oddParity:
        lda     .loword(ShotPathTblRow7),x
@haveTable:
        tay
@pathLoop:
        lda     a:$0000,y
        and     #$00ff
        cmp     #$00ff
        beq     @pathEnd
        ora     $b0
        tax
        lda     f:wBoard,x
        bne     @pathEnd
        iny
        iny
        iny
        bra     @pathLoop
@pathEnd:
        tyx
        ldy     wPlayer
        lda     a:$0001,x
        and     #$00ff
        asl     a
        asl     a
        sta     wShotTime,y
        lda     a:$0002,x
        and     #$00ff
        ora     $b0
        sta     wLandingCell,y
        plb
        plp
        rtl
