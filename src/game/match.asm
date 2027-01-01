; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: match.asm                                                            |
; |                                                                            |
; | description: same-color group search                                       |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; [ ClearVisitedOfPlayer ]  $80D44A
; player Y

ClearVisitedOfPlayer:
.a16
        tya
        lsr     a
        xba
        sta     $b0
        tax

; ------------------------------------------------------------------------------

; [ ClearVisited ]  $80D450

ClearVisited:
        lda     #$0000
        sta     f:wBoardVisited,x
        txa
        clc
        adc     #$d401
        tax
        tay
        iny
        lda     #$00fd
        mvn     #$7f,#$7f
        rtl

; ------------------------------------------------------------------------------

; [ CountMatchGroup ]  $80D466
; flood fill of same value; count in $B4; 3+ pops

; Resets S to the player's private stack and clears wBoardVisited, both shared
; with a suspended MaskScan.
CountMatchGroup:
        php
        phb
        longai
        tsc
        sta     $b8
        ldx     wPlayer
        lda     f:MatchStackBase,x
        tcs
        lda     $b0
        and     #$000e
        sta     $bc
        lda     $b0
        and     #$00f0
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     $be
        lda     wPlayer
        tax
        lda     wCeilingRow,x
        sta     $dc
        lda     wRowParity,x
        eor     $be
        and     #$0001
        ora     $bc
        sta     $bc
        txa
        lsr     a
        xba
        sta     $b0
        tax
        jsl     ClearVisited
        stz     $b4
        lda     $bc
        pha
        lda     $be
        pha
        jsr     MatchVisit
        pla
        pla
        lda     $b8
        tcs
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ MatchVisit ]  $80D4B9

MatchVisit:
        lda     $05,s
        bmi     @done
        cmp     #$000f
        bcs     @done
        lda     $03,s
        cmp     $dc                     ; row check: from ceiling row $DC ...
        bmi     @done
        cmp     #$000e                  ; ... to row 13
        bcs     @done
        asl     a                       ; row*16
        asl     a
        asl     a
        asl     a
        ora     $05,s                   ; OR in pos (stack)
        ora     $b0                     ; player page
        and     #$01fe                  ; drop parity bit: word offset
        tax
        lda     .loword(wBoard),x
        cmp     $b2                     ; same value as the group?
        bne     @done
        lda     .loword(wBoardVisited),x ; already visited?
        bne     @done
        inc     a
        sta     .loword(wBoardVisited),x
        inc     $b4
        lda     $05,s                   ; neighbor: left (pos-2)
        dec     a
        dec     a
        pha
        lda     $05,s
        pha
        jsr     MatchVisit
        pla
        pla
        lda     $05,s                   ; neighbor: right (pos+2)
        inc     a
        inc     a
        pha
        lda     $05,s
        pha
        jsr     MatchVisit
        pla
        pla
        lda     $05,s                   ; neighbor: up-left (pos-1, row-1)
        dec     a
        pha
        lda     $05,s
        dec     a
        pha
        jsr     MatchVisit
        pla
        pla
        lda     $05,s                   ; neighbor: up-right (pos+1, row-1)
        inc     a
        pha
        lda     $05,s
        dec     a
        pha
        jsr     MatchVisit
        pla
        pla
        lda     $05,s                   ; neighbor: down-left (pos-1, row+1)
        dec     a
        pha
        lda     $05,s
        inc     a
        pha
        jsr     MatchVisit
        pla
        pla
        lda     $05,s                   ; neighbor: down-right (pos+1, row+1)
        inc     a
        pha
        lda     $05,s
        inc     a
        pha
        jsr     MatchVisit
        pla
        pla
@done:
        rts
