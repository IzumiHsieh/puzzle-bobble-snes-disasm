; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: floating.asm                                                         |
; |                                                                            |
; | description: floating ball search (flood fill from the ceiling)            |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; [ FindFloating ]  $80D53A
; flood from ceiling; unvisited balls fall
; Called from State05_MarkFloating after a normal shot, and once from
; BossClearStep (boss_clear.asm) after the boss-defeat clear cinematic.

FindFloating:
        php
        phb
        longai
        tsc
        sta     $b8
        ldx     wPlayer
        lda     f:MatchStackBase,x      ; switch to the player's private stack
        tcs
        lda     wPlayer
        tax
        lda     wCeilingRow,x           ; ceiling row $08E2 (only ever seen cleared to 0)
        sta     $dc
        asl     a
        asl     a
        asl     a
        asl     a
        sta     $de
        lda     wRowParity,x
        eor     wCeilingRow,x
        and     #$0001
        sta     $bc                     ; first pos on ceiling row: 0 or 1
        txa
        lsr     a
        xba
        sta     $b0
        clc
        adc     $de
        tax
        txa
        clc
        adc     #$d400
        tay
        txa
        clc
        adc     #$d200
        tax
        lda     #$00ff
        sec
        sbc     $de
        mvn     #$7f,#$7f               ; copy board $D200 -> $D400 (mark every ball as floating)
        ; side effect: this also wipes MaskScan's visited marks.  Empty cells
        ; read 0 = "unvisited" to MaskScanVisit, so a suspended scan refloods
        ; them on the next falling frame (see notes/findings.md, "Stack
        ; overlap" and "Why the scan keeps descending").
        lda     $bc
        pha
        lda     $dc
        pha
        jsr     FloodAttached           ; flood from 8 positions along the ceiling
        lda     $03,s
        inc     a
        inc     a
        sta     $03,s
        jsr     FloodAttached
        lda     $03,s
        inc     a
        inc     a
        sta     $03,s
        jsr     FloodAttached
        lda     $03,s
        inc     a
        inc     a
        sta     $03,s
        jsr     FloodAttached
        lda     $03,s
        inc     a
        inc     a
        sta     $03,s
        jsr     FloodAttached
        lda     $03,s
        inc     a
        inc     a
        sta     $03,s
        jsr     FloodAttached
        lda     $03,s
        inc     a
        inc     a
        sta     $03,s
        jsr     FloodAttached
        lda     $03,s
        inc     a
        inc     a
        sta     $03,s
        jsr     FloodAttached
        pla
        pla
        lda     $b8
        tcs
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ FloodAttached ]  $80D5D1
; recursive; stack args pos,row. Clears $D400 for every occupied cell linked to the ceiling

FloodAttached:
        lda     $05,s
        bmi     @done
        cmp     #$000f                  ; pos must be 0..14
        bcs     @done
        lda     $03,s
        cmp     $dc
        bmi     @done
        cmp     #$000e                  ; row must be < 14
        bcs     @done
        asl     a
        asl     a
        asl     a
        asl     a
        ora     $05,s
        ora     $b0
        and     #$01fe
        tax
        lda     .loword(wBoard),x
        beq     @done                   ; empty: stop
        lda     .loword(wBoardVisited),x
        beq     @done                   ; already cleared (visited): stop
        lda     #$0000
        sta     .loword(wBoardVisited),x ; attached: clear mark
        lda     $05,s
        dec     a
        dec     a
        pha
        lda     $05,s
        pha
        jsr     FloodAttached           ; left
        pla
        pla
        lda     $05,s
        inc     a
        inc     a
        pha
        lda     $05,s
        pha
        jsr     FloodAttached           ; right
        pla
        pla
        lda     $05,s
        dec     a
        pha
        lda     $05,s
        dec     a
        pha
        jsr     FloodAttached           ; up-left (pos-1, row-1)
        pla
        pla
        lda     $05,s
        inc     a
        pha
        lda     $05,s
        dec     a
        pha
        jsr     FloodAttached           ; up-right (pos+1, row-1)
        pla
        pla
        lda     $05,s
        dec     a
        pha
        lda     $05,s
        inc     a
        pha
        jsr     FloodAttached           ; down-left (pos-1, row+1)
        pla
        pla
        lda     $05,s
        inc     a
        pha
        lda     $05,s
        inc     a
        pha
        jsr     FloodAttached           ; down-right (pos+1, row+1)
        pla
        pla
@done:
        rts

; ------------------------------------------------------------------------------

; $80D650-$80D66D (30 bytes)

D_80D650:
        .incbin "assets/data/bank_80/80d650.bin", $0000, $001a
; CountMatchGroup, FindFloating and the color mask scan (color_mask.asm) all
; move S here while they run, and all three share the visited marks at
; wBoardVisited. P1 = $1bff, P2 = $13ff. Whichever controller started the
; current game is "P1" here: see ModeDispatch in main.asm for 1-player and
; survival modes, which can run entirely in the P2 slot
MatchStackBase:
        .incbin "assets/data/bank_80/80d650.bin", $001a
