; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: attack.asm                                                           |
; |                                                                            |
; | description: balls dropped from below, 2P attack queue                     |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; $80A8B4-$80A8BB (8 bytes)

; one bit per lane, for $089a
LaneBits:
        .incbin "assets/data/bank_80/80a8b4.bin"

; ------------------------------------------------------------------------------

; [ DropBallFromBelow ]  $80A8BC
; one ball in a random zigzag lane (2P attack / boss)

DropBallFromBelow:
        phy
        phx
        php
        phb
        phk
        plb
        longai
        ldy     wPlayer
        lda     $0896,y
        beq     @chooseLane
        phx
        tyx
        inc     wBallCount,x
        plx
        lda     wBallsToDrop,y
        bra     @findCell
@chooseLane:
        lda     wRngSeed
        lsr     a
        lsr     a
        and     #$0007
        beq     @haveStart
        dec     a
@haveStart:
        phx
        tax
@laneLoop:
        lda     .loword(LaneBits),x
        and     $089a,y
        beq     @laneFound
        inx
        cpx     #$0007
        bcc     @laneLoop
        ldx     #$0000
        bra     @laneLoop
@laneFound:
        lda     .loword(LaneBits),x
        and     #$00ff
        ora     $089a,y
        sta     $089a,y
        txa
        tyx
        inc     wBallCount,x
        plx
@findCell:
        jsl     ScriptedOverride
        asl     a
        sta     $b0
        tya
        lsr     a
        xba
        ora     $b0
        sta     $b0
        lda     wRowParity,y
        bne     @oddParity
        ldy     #$0022
        bra     @search
@oddParity:
        ldy     #$0046
@search:
        lda     #$0012
        sta     $b2
@pathLoop:
        lda     .loword(LanePaths),y
        clc
        adc     $b0
        tax
        lda     f:wBoard,x
        bne     @pathEnd
        stx     $b4
        dey
        dey
        dec     $b2
        bne     @pathLoop
@pathEnd:
        lda     $b2
        cmp     #$0012
        beq     @done
        ldy     wPlayer
@rollLoop:
        jsl     RngNext
        and     #$0007
        inc     a
        ldx     wBossFlag
        beq     @place
        cmp     #$0001
        beq     @rollLoop
@place:
        jsl     ScriptedOverride
        ldx     $b4
        sta     f:wBoard,x              ; write dropped ball: A=color, X=cell
        pha
        jsr     GetCellPosition
        pla
        sta     $b4
        jsl     SpawnRisingBall
        lda     $b6
        bne     @addFalling
        jsl     RedrawCell
        bra     @done
@addFalling:
        jsr     AddRisingBall
@done:
        plb
        plp
        plx
        ply
        rts

; ------------------------------------------------------------------------------

; $80A981-$80A9C8 (72 bytes)

; the way of a ball up a lane: 18 steps through the 12 rows, read from the last one to the
; first. board offsets in lane 0, for wRowParity 0 and then for 1
LanePaths:
        .incbin "assets/data/bank_80/80a981.bin"

; ------------------------------------------------------------------------------

; [ ClearRisingBalls ]  $80A9C9
; empties the list of 10 balls that rise from below

ClearRisingBalls:
        php
        longai
        ldx     #$0012
        lda     #$0000
        iny
        dey
        bne     @player2
@clearLoop:
        sta     wDropAnimTimer,x
        dex
        dex
        bpl     @clearLoop
        plp
        rts
@player2:
        sta     wDropAnimTimer+$20,x
        dex
        dex
        bpl     @player2
        plp
        rts

; ------------------------------------------------------------------------------

; [ AddRisingBall ]  $80A9EA
; ball $b4 arrives at $b0, $b2 in $b6 frames

AddRisingBall:
        php
        longai
        ldx     #$0012
        iny
        dey
        bne     @freeSlotLoop2
@freeSlotLoop:
        lda     wDropAnimTimer,x
        beq     @store
        dex
        dex
        bne     @freeSlotLoop
@store:
        lda     $b6
        sta     wDropAnimTimer,x
        lda     $b4
        sta     wDropAnimTimer+$40,x
        lda     $b2
        sta     wDropAnimTimer+$c0,x
        lda     $b0
        sta     wDropAnimTimer+$80,x
        plp
        rts
@freeSlotLoop2:
        lda     wDropAnimTimer+$20,x
        beq     @store2
        dex
        dex
        bne     @freeSlotLoop2
@store2:
        lda     $b6
        sta     wDropAnimTimer+$20,x
        lda     $b4
        sta     wDropAnimTimer+$60,x
        lda     $b2
        sta     wDropAnimTimer+$e0,x
        lda     $b0
        sta     wDropAnimTimer+$a0,x
        plp
        rts

; ------------------------------------------------------------------------------

; [ UpdateRisingBalls ]  $80AA3C
; draws the balls that have arrived into the board, one per frame. $b8 = 0 when all are done

UpdateRisingBalls:
        php
        longai
        stz     $b8
        stz     $ba
        ldx     #$0012
        iny
        dey
        bne     @slotLoop2
@slotLoop:
        lda     wDropAnimTimer,x
        beq     @nextSlot
        pha
        ora     $b8
        sta     $b8
        pla
        bmi     @arrived
        dec     a
        bne     @storeTimer
@arrived:
        lda     $ba
        bne     @storeTimer
        dec     a
        sta     $ba
        lda     wDropAnimTimer+$40,x
        sta     $b4
        lda     wDropAnimTimer+$c0,x
        sta     $b2
        lda     wDropAnimTimer+$80,x
        sta     $b0
        lda     $b8
        pha
        lda     $ba
        pha
        phy
        phx
        jsl     RedrawCell
        plx
        ply
        pla
        sta     $ba
        pla
        sta     $b8
        lda     #$0000
@storeTimer:
        sta     wDropAnimTimer,x
@nextSlot:
        dex
        dex
        bpl     @slotLoop
        plp
        rts
@slotLoop2:
        lda     wDropAnimTimer+$20,x
        beq     @nextSlot2
        pha
        ora     $b8
        sta     $b8
        pla
        bmi     @arrived2
        dec     a
        bne     @storeTimer2
@arrived2:
        lda     $ba
        bne     @storeTimer2
        dec     a
        sta     $ba
        lda     wDropAnimTimer+$60,x
        sta     $b4
        lda     wDropAnimTimer+$e0,x
        sta     $b2
        lda     wDropAnimTimer+$a0,x
        sta     $b0
        lda     $b8
        pha
        lda     $ba
        pha
        phy
        phx
        jsl     RedrawCell
        plx
        ply
        pla
        sta     $ba
        pla
        sta     $b8
        lda     #$0000
@storeTimer2:
        sta     wDropAnimTimer+$20,x
@nextSlot2:
        dex
        dex
        bpl     @slotLoop2
        plp
        rts
