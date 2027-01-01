; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: tutorial.asm                                                         |
; |                                                                            |
; | description: how-to-play demo: text window, lever and button               |
; +----------------------------------------------------------------------------+

.segment "system_code"

; size of the font and column of the title, from assets/text/tutorial.png
.include "build/tutorial/defines.inc"

; ------------------------------------------------------------------------------

; [ InitDemoRound ]  $85E954
; called at the start of every round, does nothing outside demos.
; tutorial: scrolls the board 64 pixels to the left, loads the text font and the
; lever and button sprites, draws the empty window on BG3.
; all demos: resets input playback

InitDemoRound:
        php
        phb
        phk
        plb
        longai
        lda     wDemoMode
        beq     @notDemo
        dec     a
        beq     @tutorial
        jmp     @initInput
@notDemo:
        jmp     @return
@tutorial:
        lda     #$0040                  ; BG1-BG3 horizontal scroll
        sta     wBG1HOFS
        sta     wBG2HOFS
        sta     wBG3HOFS
        lda     f:TutorialTextPal       ; BG3 palette 7, colors 1-3
        sta     wPalBuf+$3a
        lda     f:TutorialTextPal+2
        sta     wPalBuf+$3c
        lda     f:TutorialTextPal+4
        sta     wPalBuf+$3e
        ldx     #$001e
@palLoop:
        lda     f:TutorialObjPal,x      ; sprite palette 6
        sta     wPalBuf+$1c0,x
        dex
        dex
        bne     @palLoop
        lda     #^Gfx_82D645
        sta     $c2
        lda     #$007e
        sta     $c6
        lda     #.loword(Gfx_82D645)
        sta     $c0
        lda     #$8000
        sta     $c4
        jsl     DecompressGfx
        lda     #$7800                  ; sprite tiles $180-$1a3
        sta     hVMADDL
        lda     #$0480
        sta     hDASL0
        lda     #$8000
        sta     hA1TL0
        shorta
        lda     #$80
        sta     hVMAIN
        lda     #$7e
        sta     hA1B0
        lda     #$18
        sta     hBBAD0
        lda     #$01
        sta     hDMAP0
        sta     hMDMAEN
        longai
        lda     #^Gfx_82DA4E
        sta     $c2
        lda     #$007e
        sta     $c6
        lda     #.loword(Gfx_82DA4E)
        sta     $c0
        lda     #$8000
        sta     $c4
        jsl     DecompressGfx
        lda     #$1400                  ; BG3 tiles from $280
        sta     hVMADDL
        lda     #TutorialFontBytes
        sta     hDASL0
        lda     #$8000
        sta     hA1TL0
        shorta
        lda     #$80
        sta     hVMAIN
        lda     #$7e
        sta     hA1B0
        lda     #$18
        sta     hBBAD0
        lda     #$01
        sta     hDMAP0
        sta     hMDMAEN
        longai
        lda     #$0000
        jsr     DrawTutorialMessage     ; empty window
        lda     #$5800                  ; BG3 tilemap
        sta     hVMADDL
        lda     #$0800
        sta     hDASL0
        lda     #$e000
        sta     hA1TL0
        shorta
        lda     #$7f
        sta     hA1B0
        lda     #$18
        sta     hBBAD0
        lda     #$01
        sta     hDMAP0
        sta     hMDMAEN
        longai
        lda     #$003c                  ; text and input both start after 60 frames
        sta     wTutorialMsgTimer
        stz     wTutorialMsgPos
        stz     wTutorialPressTimer
        sta     wTutorialInputTimer
        stz     wTutorialInput
        stz     wTutorialInputPrev
        stz     wTutorialInputPos
; wDemoRecord picks the input stream: 0 = the one in the ROM, 1 = play the
; recording at $0c00 (P1) and $0d00 (P2), 2 or more = clear it, to record a new
; one. nothing in the game sets it, so it is always 0
@initInput:
        lda     wDemoRecord
        beq     @playRom
        dec     a
        beq     @playRecording
        lda     #.loword(wDemoRecordBuf)
        sta     wDemoInputPtr
        lda     #.loword(wDemoRecordBuf+$0100)
        sta     wDemoInputPtr+2
        bra     @clearBuffers
@playRecording:
        lda     #.loword(wDemoRecordBuf)
        sta     wDemoInputPtr
        lda     #.loword(wDemoRecordBuf+$0100)
        sta     wDemoInputPtr+2
        bra     @resetInput
; in the tutorial the index is -4 and this loads two words of bank $8d. it does
; not matter, since the tutorial does not use these pointers
@playRom:
        lda     wDemoMode
        dec     a
        dec     a
        asl     a
        asl     a
        tax
        lda     f:DemoInputPtrs,x
        sta     wDemoInputPtr
        lda     f:DemoInputPtrs+2,x
        sta     wDemoInputPtr+2
        bra     @resetInput
@clearBuffers:
        ldx     #$00fe
        lda     #$ffff
@clearLoop:
        sta     wDemoRecordBuf,x
        sta     wDemoRecordBuf+$0100,x
        dex
        dex
        bpl     @clearLoop
@resetInput:
        stz     wDemoInputTimer
        stz     wDemoInput
        stz     wDemoInputPrev
        stz     wDemoInputTimer+2
        stz     wDemoInput+2
        stz     wDemoInputPrev+2
@return:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ UpdateTutorial ]  $85EAC8
; tutorial, per frame: shift all sprites, draw the lever and button, and go to
; the next message when it is time

UpdateTutorial:
        phx
        php
        phb
        phk
        plb
        longai
        stz     $be
        bra     UpdateTutorialMain

; ------------------------------------------------------------------------------

; [ UpdateTutorialRoundEnd ]  $85EAD3
; the same for the frames of the losing sequence. shifts only the sprites in
; TutorialShiftSlots

UpdateTutorialRoundEnd:
        phx
        php
        phb
        phk
        plb
        longai
        lda     #$ffff
        sta     $be

UpdateTutorialMain:
        lda     wDemoMode
        dec     a
        bne     @return
        jsr     ShiftTutorialSprites
        jsr     DrawTutorialControls
        lda     wTutorialMsgTimer
        beq     @return
        dec     a
        sta     wTutorialMsgTimer
        bne     @return
        ldx     wTutorialMsgPos
        lda     f:TutorialScript,x      ; message
        bmi     @return                 ; end: the last one stays
        pha
        inx
        inx
        lda     f:TutorialScript,x      ; frames
        inx
        inx
        stx     wTutorialMsgPos
        sta     wTutorialMsgTimer
        pla
        jsr     DrawTutorialMessage
        lda     #$5900                  ; upload only rows 8-13, in the next vblank
        sta     f:wSignDest
        lda     #$007f
        sta     f:wSignSrc+2
        lda     #$e200
        sta     f:wSignSrc
        lda     #$0180
        sta     f:wSignSize
        inc     wSendSign
@return:
        plb
        plp
        plx
        rtl

; ------------------------------------------------------------------------------

; $85EB35-$85EB6C (56 bytes)

; sprites to shift during the losing sequence: count, offset in wOamBuf. a
; negative word ends the list
TutorialShiftSlots:
        .incbin "assets/data/bank_85/85eb35.bin", $0000, $001e
; for two boards. not used: the tutorial has one
TutorialShiftSlots2P:
        .incbin "assets/data/bank_85/85eb35.bin", $001e, $0016
TutorialShiftPtrs:
        .incbin "assets/data/bank_85/85eb35.bin", $0034

; ------------------------------------------------------------------------------

; [ ShiftTutorialSprites ]  $85EB6D
; moves sprites 64 pixels to the left, like the backgrounds. $be = 0: all 128,
; else the ones listed in TutorialShiftPtrs

ShiftTutorialSprites:
        lda     $be
        beq     @allSprites
        ldy     wTwoBoards
        lda     .loword(TutorialShiftPtrs),y
        sta     $c0
@rangeLoop:
        lda     ($c0)
        bmi     @return
        inc     $c0
        inc     $c0
        tay
        lda     ($c0)
        inc     $c0
        inc     $c0
        tax
        jsr     ShiftSpriteRange
        bra     @rangeLoop
@return:
        rts
@allSprites:
.a16
.i16
        ldx     #$0000
        ldy     #$0080

; ------------------------------------------------------------------------------

; [ ShiftSpriteRange ]  $85EB95
; X = offset in wOamBuf, Y = number of sprites. skips sprites at y >= $e0.
; subtracts from x and y as one word, so x < 64 also moves the sprite up a line

ShiftSpriteRange:
        lda     wOamBuf,x
        cmp     #$e000
        bcs     @hidden
        sbc     #$003f                  ; carry is clear: subtracts $40
        sta     wOamBuf,x
@hidden:
        inx
        inx
        inx
        inx
        dey
        bne     ShiftSpriteRange
        rts

; ------------------------------------------------------------------------------

; [ DrawTutorialMessage ]  $85EBAB
; A = message (1-12, 0 = none). draws the window, the title (message 13) and the
; message to the BG3 tilemap buffer at $7f:e000

DrawTutorialMessage:
        pha
        lda     #$0017
        sta     $b0
        lda     #$0004
        sta     $b2
        lda     #$0010
        sta     $be
        lda     #$0014
        sta     $bc
        jsr     DrawTutorialWindow
        lda     #TutorialTitleColumn
        sta     $b0
        lda     #$0005
        sta     $b2
        lda     #$000d                  ; title: "how to play"
        jsr     DrawTutorialMap
        lda     #$0018
        sta     $b0
        lda     $01,s
        dec     a
        asl     a
        tay
        lda     .loword(TutorialRows),y
        sta     $b2
        pla
        bne     DrawTutorialMap
        rts

; ------------------------------------------------------------------------------

; [ DrawTutorialMap ]  $85EBE6
; A = message (1-13), $b0 = column, $b2 = row. its map follows those of the
; messages before it, so their sizes are added up. columns wrap at 32

DrawTutorialMap:
        dec     a
        asl     a
        tay
        lda     .loword(TutorialDims),y
        and     #$00ff
        sta     $be
        lda     .loword(TutorialDimsH),y
        and     #$00ff
        sta     $bc
        lda     #$0000
@offsetLoop:
        dey
        dey
        bmi     @haveOffset
        clc
        adc     .loword(TutorialSizes),y
        bra     @offsetLoop
@haveOffset:
        clc
        adc     #.loword(TutorialMaps)
        sta     $c0
        lda     #^TutorialMaps
        sta     $c2
        ldy     #$0000
        lda     $b2
        xba
        lsr     a
        lsr     a
        sta     $b2
        asl     $b0
@rowLoop:
        lda     $b0
        sta     $b4
        lda     $be
        sta     $ba
@columnLoop:
        lda     $b2
        ora     $b4
        tax
        lda     [$c0],y
        iny
        iny
        clc
        adc     #$3e7f
        sta     $7fe000,x
        lda     $b4
        inc     a
        inc     a
        and     #$003e
        sta     $b4
        dec     $ba
        bne     @columnLoop
        lda     $b2
        clc
        adc     #$0040
        sta     $b2
        dec     $bc
        bne     @rowLoop
        rts

; ------------------------------------------------------------------------------

; $85EC50-$85EC9F (80 bytes)
; built from assets/text/tutorial.png and tutorial.txt

; messages 1-13 and the window tiles. bytes of each map
TutorialSizes:
        .incbin "build/tutorial/tables.bin", $0000, $001c
; width, height in tiles, one byte each
TutorialDims:
        .incbin "build/tutorial/tables.bin", $001c, $0001
TutorialDimsH:
        .incbin "build/tutorial/tables.bin", $001d, $001b
; row of messages 1-12, centered around row 11
TutorialRows:
        .incbin "build/tutorial/tables.bin", $0038

; ------------------------------------------------------------------------------

; [ DrawTutorialWindow ]  $85ECA0
; $b0 = column, $b2 = row, $be = width, $bc = height. uses the four map words
; after message 13: corner, top edge, left edge, inside. the right and bottom
; sides are the same tiles, flipped

DrawTutorialWindow:
.a16
.i16
        stz     $b6
        ldy     #$001a
        lda     #$0000
@offsetLoop:
        dey
        dey
        bmi     @haveOffset
        clc
        adc     .loword(TutorialSizes),y
        bra     @offsetLoop
@haveOffset:
        clc
        adc     #.loword(TutorialMaps)
        sta     $c0
        lda     #^TutorialMaps
        sta     $c2
        lda     $b2
        xba
        lsr     a
        lsr     a
        sta     $b2
        asl     $b0
@rowLoop:
        lda     $b0
        sta     $b4
        lda     $be
        sta     $ba
@columnLoop:
        lda     $b2
        ora     $b4
        tax
        stz     $b8
        ldy     #$0006                  ; inside
        sec
        lda     $b4
        sbc     $b0
        bne     @notLeft
        dey
        dey
        bra     @checkRow
@notLeft:
        lda     $ba
        dec     a
        bne     @checkRow
        dey
        dey
        lda     #$4000
        sta     $b8
@checkRow:
        lda     $b6
        bne     @notTop
        dey
        dey
        dey
        dey
        bra     @draw
@notTop:
        lda     $bc
        dec     a
        bne     @draw
        dey
        dey
        dey
        dey
        lda     #$8000
        ora     $b8
        sta     $b8
@draw:
        lda     [$c0],y
        ora     $b8
        clc
        adc     #$3e7f
        sta     $7fe000,x
        lda     $b4
        inc     a
        inc     a
        and     #$003e
        sta     $b4
        dec     $ba
        bne     @columnLoop
        lda     $b2
        clc
        adc     #$0040
        sta     $b2
        inc     $b6
        dec     $bc
        bne     @rowLoop
        rts

; ------------------------------------------------------------------------------

; [ DrawTutorialControls ]  $85ED31
; draws the arcade lever and button from the scripted input. the button is shown
; pressed for 6 frames after each A or B press, however long it is held

DrawTutorialControls:
        lda     wTutorialPressTimer
        beq     @checkPress
        dec     a
        sta     wTutorialPressTimer
@checkPress:
        lda     wJoyPress
        bit     #$8080
        beq     @drawButton
        lda     #$0006
        sta     wTutorialPressTimer
@drawButton:
        ldx     #.loword(TutorialButtonUp)
        lda     wTutorialPressTimer
        beq     @haveButton
        ldx     #.loword(TutorialButtonDown)
@haveButton:
        lda     #$8dc0                  ; y, x
        sta     $b0
        jsr     DrawTutorialSprites
        lda     #$8088
        sta     $b0
        lda     wJoyHeld
        bit     #$0200
        bne     @left
        bit     #$0100
        bne     @right
        ldx     #.loword(TutorialLeverCenter)
        bra     DrawTutorialSprites
@left:
        ldx     #.loword(TutorialLeverLeft)
        bra     DrawTutorialSprites
@right:
        ldx     #.loword(TutorialLeverRight)

; ------------------------------------------------------------------------------

; [ DrawTutorialSprites ]  $85ED7A
; X = sprite list, $b0 = position (y in the high byte, x in the low byte)

DrawTutorialSprites:
        lda     a:$0000,x
        bmi     @return
        clc
        adc     $b0
        ldy     wSprOffset
        sta     wOamBuf,y
        lda     a:$0002,x
        clc
        adc     #$3d80
        sta     wOamBuf+2,y
        lda     a:$0004,x
        phx
        jsl     SpriteSlotCustomFar
        pla
        clc
        adc     #$0006
        tax
        bra     DrawTutorialSprites
@return:
        rts

; ------------------------------------------------------------------------------

; $85EDA3-$85EE5A (184 bytes)

; sprite lists, three words each: position (y, x), tile and flips (added to
; $3d80), high table bits ($8000 = large). a negative word ends the list
TutorialButtonUp:
        .incbin "assets/data/bank_85/85eda3.bin", $0000, $0014
TutorialButtonDown:
        .incbin "assets/data/bank_85/85eda3.bin", $0014, $0020
TutorialLeverCenter:
        .incbin "assets/data/bank_85/85eda3.bin", $0034, $002c
TutorialLeverLeft:
        .incbin "assets/data/bank_85/85eda3.bin", $0060, $002c
TutorialLeverRight:
        .incbin "assets/data/bank_85/85eda3.bin", $008c
