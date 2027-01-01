; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: demo_script.asm                                                      |
; |                                                                            |
; | description: demo scripts: input playback and ball sequences               |
; +----------------------------------------------------------------------------+

.segment "demo_code"

; ------------------------------------------------------------------------------

; $8CF0FE-$8CF20D (272 bytes)

; tutorial messages: message number (0 = none), frames. a negative number ends
; the script and leaves the last message up. built from assets/text/tutorial.txt
TutorialScript:
        .incbin "build/tutorial/script.bin", $0000, $005e
; tutorial input: frames, buttons held (joypad bits). ends like TutorialScript
TutorialInput:
        .incbin "assets/data/bank_8c/8cf0fe.bin", $005e

; ------------------------------------------------------------------------------

; [ PlayDemoInput ]  $8CF20E
; wDemoMode 2-5: replaces the current player's joypad with a stream of
; (frames, buttons held) words. $ffff ends the stream; the last buttons stay
; held. a real Start press is kept, so it still ends the demo.
; tail of DemoInputOverride, which pushed P and DB
;
; if wDemoRecord is 2 it does the opposite, and writes the joypad to the stream
; in the same format. nothing in the game sets wDemoRecord

PlayDemoInput:
        longai
        phk
        plb
        phx
        phy
        lda     wDemoRecord
        dec     a
        dec     a                       ; 2 = record, anything else plays
        beq     @record
        ldx     wPlayer
        lda     wDemoInputTimer,x       ; frames left in this entry
        bmi     @apply
        beq     @nextEntry
        dec     wDemoInputTimer,x
        bne     @apply
@nextEntry:
        ldy     wDemoInputPtr,x
        lda     a:$0000,y
        bmi     @apply                  ; end of stream: keep the last buttons
        sta     wDemoInputTimer,x
        iny
        iny
        lda     a:$0000,y
        iny
        iny
        sta     wDemoInput,x
        tya
        sta     wDemoInputPtr,x
@apply:
        lda     wJoyPress
        and     #$1000
        sta     wJoyPress
        lda     wDemoInputPrev,x
        pha
        lda     wDemoInput,x
        sta     wDemoInputPrev,x
        sta     wJoyHeld
        pla
        eor     #$ffff                  ; newly pressed = held now, not before
        and     wDemoInput,x
        ora     wJoyPress
        sta     wJoyPress
        ply
        plx
        plb
        plp
        rtl
; writes an entry whenever the buttons change. the last one is not written until
; then, and the size of the buffer ($100 bytes per player) is not checked
@record:
        ldx     wPlayer
        lda     wDemoInputPrev,x
        cmp     wJoyHeld
        beq     @countFrame
        ldy     wDemoInputPtr,x
        sta     a:$0002,y
        lda     wDemoInputTimer,x
        sta     a:$0000,y
        iny
        iny
        iny
        iny
        tya
        sta     wDemoInputPtr,x
        lda     wJoyHeld
        sta     wDemoInputPrev,x
        lda     #$0000
        sta     wDemoInputTimer,x
@countFrame:
        inc     wDemoInputTimer,x
        ply
        plx
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ InitDemoBalls ]  $8CF29E
; points both players at the ball list of this demo

InitDemoBalls:
        php
        phb
        phk
        plb
        longai
        lda     wDemoMode
        beq     @return
        dec     a
        asl     a
        asl     a
        tay
        lda     .loword(DemoBallPtrs),y
        sta     wDemoBallPtr
        lda     .loword(DemoBallPtrs+2),y
        sta     wDemoBallPtr+2
@return:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ NextDemoBall ]  $8CF2BC
; tail of DemoBallOverride, which pushed P, DB and A (the rolled color).
; Y = player * 2. returns the next color of the ball list in A. at a negative
; word it returns the color before it again

NextDemoBall:
        phk
        plb
        pla                             ; drop the rolled color
        phy
        lda     wDemoBallPtr,y
        tay
        lda     a:$0000,y
        bpl     @haveBall
        dey
        dey
        lda     a:$0000,y
@haveBall:
        iny
        iny
        pha
        phx
        lda     $05,s                   ; the player (Y) again
        tax
        tya
        sta     wDemoBallPtr,x
        plx
        pla
        ply
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ InitDemoBoards ]  $8CF2DF
; two-player demo: start of the two fixed boards and of the list of balls sent
; from below. also returns Y = $43, the last of 68 cells (9 rows) for
; FillRandomRows, instead of its usual $25 (5 rows)

InitDemoBoards:
        pha
        php
        phb
        phk
        plb
        longai
        lda     wDemoMode
        beq     @return
        lda     #.loword(DemoBoardP1)
        sta     wDemoBoardPtr
        lda     #.loword(DemoDropList)
        sta     wDemoDropPtr
        lda     #.loword(DemoBoardP2)
        sta     wDemoBoardPtr+2
        lda     #.loword(DemoDropList)
        sta     wDemoDropPtr+2
        stz     wDemoBoardNibble
        ldy     #$0043
@return:
        plb
        plp
        pla
        rtl

; ------------------------------------------------------------------------------

; [ NextDemoCell ]  $8CF30D
; two-player demo: replaces the rolled colors $b4 (P1) and $b6 (P2) with the
; next cell of each fixed board. boards are read from the last cell to the
; first: low nibble, high nibble, then the byte before. 0 leaves the cell empty,
; but the caller still counts it in wBallCount

NextDemoCell:
        pha
        php
        phb
        phk
        plb
        longai
        lda     wDemoMode
        beq     @return
        lda     wDemoBoardNibble
        bne     @highNibble
        phy
        ldy     wDemoBoardPtr
        lda     a:$0022,y
        and     #$000f
        sta     $b4
        ldy     wDemoBoardPtr+2
        lda     a:$0022,y
        and     #$000f
        sta     $b6
        inc     wDemoBoardNibble
        ply
        bra     @return
@highNibble:
        phy
        ldy     wDemoBoardPtr
        lda     a:$0022,y
        and     #$00f0
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     $b4
        dey
        sty     wDemoBoardPtr
        ldy     wDemoBoardPtr+2
        lda     a:$0022,y
        and     #$00f0
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     $b6
        dey
        sty     wDemoBoardPtr+2
        dec     wDemoBoardNibble
        ply
@return:
        plb
        plp
        pla
        rtl

; ------------------------------------------------------------------------------

; [ ScriptedOverride ]  $8CF36A
; in a demo, replaces A with the next byte of the player's list of balls sent
; from below (wDemoDropPtr). Y = player * 2. DropBallFromBelow calls it twice
; per ball: lane, then color

ScriptedOverride:
        php
        phb
        phk
        plb
        longai
        pha
        lda     wDemoMode
        beq     @notDemo
        pla
        phx
        ldx     wDemoDropPtr,y
        lda     a:$0000,x
        and     #$000f
        inx
        pha
        txa
        sta     wDemoDropPtr,y
        pla
        plx
        plb
        plp
        rtl
@notDemo:
        pla
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; $8CF390-$8CF989 (1530 bytes)

; input streams for wDemoMode 2-5: P1, P2. one-player demos list the same twice
DemoInputPtrs:
        .incbin "assets/data/bank_8c/8cf390.bin", $0000, $0010

; (frames, buttons held). each fills a $100 byte buffer padded with $ffff, just
; like the recording buffers at $0c00 and $0d00 (see PlayDemoInput)
DemoInputVersusP1:
        .incbin "assets/data/bank_8c/8cf390.bin", $0010, $0100
DemoInputVersusP2:
        .incbin "assets/data/bank_8c/8cf390.bin", $0110, $0100
DemoInputRound19:
        .incbin "assets/data/bank_8c/8cf390.bin", $0210, $0100
DemoInputRound17:
        .incbin "assets/data/bank_8c/8cf390.bin", $0310, $0100
DemoInputRound12:
        .incbin "assets/data/bank_8c/8cf390.bin", $0410, $0100

; boards of the two-player demo. byte 0 is not used, then one nibble per cell
; from the top left, high nibble first, in rows of 8 and 7. 0 = empty
DemoBoardP1:
        .incbin "assets/data/bank_8c/8cf390.bin", $0510, $0023
DemoBoardP2:
        .incbin "assets/data/bank_8c/8cf390.bin", $0533, $0023

; balls sent from below in the two-player demo: 19 pairs of lane (0-6), color.
; both players start at the first. there is no end marker
DemoDropList:
        .incbin "assets/data/bank_8c/8cf390.bin", $0556, $0026

; ball lists for wDemoMode 1-5: P1, P2
DemoBallPtrs:
        .incbin "assets/data/bank_8c/8cf390.bin", $057c, $0014

; colors, one word each: first ball, first next ball, then one per shot. only
; the tutorial's list has an end marker ($ffff)
DemoBallsTutorial:
        .incbin "assets/data/bank_8c/8cf390.bin", $0590, $002a
DemoBallsVersusP1:
        .incbin "assets/data/bank_8c/8cf390.bin", $05ba, $000e
; 7 words, but the demo takes 8: the last "next" ball is the first word of
; DemoBallsRound19
DemoBallsVersusP2:
        .incbin "assets/data/bank_8c/8cf390.bin", $05c8, $000e
DemoBallsRound19:
        .incbin "assets/data/bank_8c/8cf390.bin", $05d6, $000c
DemoBallsRound17:
        .incbin "assets/data/bank_8c/8cf390.bin", $05e2, $000c
DemoBallsRound12:
        .incbin "assets/data/bank_8c/8cf390.bin", $05ee
