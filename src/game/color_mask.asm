; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: color_mask.asm                                                       |
; |                                                                            |
; | description: color mask from the reachable balls                           |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; [ MaskScanResume ]  $80D66E

MaskScanResume:
        php
        phb
        shorta
        lda     #$7f
        pha
        plb
        longai
        lda     f:wPlayer
        lsr     a
        xba
        sta     $b0
        tsc
        sta     $b8
        lda     $ba
        tcs
        jmp     MaskScanStep

; ------------------------------------------------------------------------------

; [ MaskScanStart ]  $80D689
; build color mask from reachable balls

MaskScanStart:
        php
        phb
        longai
        lda     #$000b
        sta     $be
        lda     wPlayer
        tax
        tsc
        sta     $b8
        lda     f:MatchStackBase,x
        tcs
        lda     wRowParity,x
        eor     $be
        and     #$0001
        sta     $bc
        txa
        lsr     a
        xba
        sta     $b0
        tax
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
        stz     $b4
        lda     $bc
        pha
        lda     $be
        pha
        jsr     MaskScanStep
        pla
        pla
        lda     $b8
        tcs
        plb
        plp
        clc
        rtl

; Suspends the scan until a later frame: its stack stays in the player's private
; page. CountMatchGroup uses the same page (see notes/findings.md, "The Dance glitch").
MaskScanYield:
        tsc
        sta     $ba
        lda     $b8
        tcs
        plb
        plp
        sec
        rtl

; MaskScanVisit jumps here to drop a cell that is out of bounds (pos <= -2 or
; >= 16, row < 0 or >= 14): a bare return, no mark, no colour, no recursion.
MaskScanStop:
        rts

; ------------------------------------------------------------------------------

; [ MaskScanStep ]  $80D6E2

; Frame budget entry: zero the step counter, then visit.  MaskScanResume jumps
; here, so a resumed scan gets a fresh 96-visit budget while its stack stays
; parked in the private page.
MaskScanStep:
        stz     $d8

; ------------------------------------------------------------------------------

; [ MaskScanVisit ]  $80D6E4
; Recursive hex-grid flood through empty cells, OR-ing the colour of each
; occupied neighbour into $B4. Only empty cells recurse; a ball is a leaf
; (harvested, not expanded), so an enclosed ball never reaches the mask. One
; of three near-identical flood fills that
; share this private stack page and wBoardVisited (MatchVisit, FloodAttached
; are the others); the only one that can yield mid-recursion. Each frame is
; 6 bytes: return addr, row ($03,s), pos ($05,s). See notes/findings.md,
; "Three flood fills share one private stack".

MaskScanVisit:
        lda     $d8
        inc     a
        cmp     #$0060
        bcs     MaskScanYield
        sta     $d8
        lda     $05,s
        inc     a
        beq     @visitNeighbors           ; pos was $ffff: expand WITHOUT marking
        bmi     MaskScanStop
        cmp     #$0010
        beq     @visitNeighbors           ; pos was 16: same unmarked expand
        bcs     MaskScanStop
        lda     $03,s
        bmi     MaskScanStop
        cmp     #$000e
        bcs     MaskScanStop
        asl     a
        asl     a
        asl     a
        asl     a
        ora     $05,s
        ora     $b0
        and     #$01fe
        tax
        lda     .loword(wBoardVisited),x
        bne     @done
        inc     a
        sta     .loword(wBoardVisited),x
        lda     .loword(wBoard),x
        bmi     @done
        beq     @visitNeighbors
        dec     a
        asl     a
        tax
        lda     f:ColorBits,x
        ora     $b4
        sta     $b4
        bra     @done
@visitNeighbors:
        lda     $05,s
        dec     a
        dec     a
        pha
        lda     $05,s
        pha
        jsr     MaskScanVisit
        pla
        pla
        lda     $05,s
        inc     a
        inc     a
        pha
        lda     $05,s
        pha
        jsr     MaskScanVisit
        pla
        pla
        lda     $05,s
        dec     a
        pha
        lda     $05,s
        dec     a
        pha
        jsr     MaskScanVisit
        pla
        pla
        lda     $05,s
        inc     a
        pha
        lda     $05,s
        dec     a
        pha
        jsr     MaskScanVisit
        pla
        pla
        lda     $05,s
        dec     a
        pha
        lda     $05,s
        inc     a
        pha
        jsr     MaskScanVisit
        pla
        pla
        lda     $05,s
        inc     a
        pha
        lda     $05,s
        inc     a
        pha
        jsr     MaskScanVisit
        pla
        pla
@done:
        rts
