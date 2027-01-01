; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: sound_menu.asm                                                       |
; |                                                                            |
; | description: leftover sound test with names, never called (in bank $8b)    |
; +----------------------------------------------------------------------------+

.segment "bank_8b"

; ------------------------------------------------------------------------------

; $8BF5F8-$8BF876 (639 bytes)

SoundMenuTitle:
        .incbin "assets/data/bank_8b/8b8000.bin", $75f8, $0015
SoundMenuDate:
        .incbin "assets/data/bank_8b/8b8000.bin", $760d, $000b
SoundMenuSe:
        .incbin "assets/data/bank_8b/8b8000.bin", $7618, $000a
SoundMenuBgm:
        .incbin "assets/data/bank_8b/8b8000.bin", $7622, $000a
SoundMenuStop:
        .incbin "assets/data/bank_8b/8b8000.bin", $762c, $000b
SoundMenuExit:
        .incbin "assets/data/bank_8b/8b8000.bin", $7637, $0005
; spaces
SoundMenuBlank:
        .incbin "assets/data/bank_8b/8b8000.bin", $763c, $0015
; number and name of each sound effect
SoundMenuSeNames:
        .incbin "assets/data/bank_8b/8b8000.bin", $7651, $0129
; and of each piece of music
SoundMenuBgmNames:
        .incbin "assets/data/bank_8b/8b8000.bin", $777a, $006d
; sequence number and address of the name. 27 entries, but the menu stops after the 22nd
SoundMenuSeTbl:
        .incbin "assets/data/bank_8b/8b8000.bin", $77e7, $006c
; 9 entries
SoundMenuBgmTbl:
        .incbin "assets/data/bank_8b/8b8000.bin", $7853, $0024

; ------------------------------------------------------------------------------

; [ SoundMenu ]  $8BF877
; leftover sound test. nothing calls it, but it works. up and down choose the line, left and
; right the sound, the other buttons play it or leave. $b2 and $b4 are kept for the caller, as
; in other menus. $04d8 is the line, $04dc and $04de are offsets in the two tables

SoundMenu:
.a16
.i16
        lda     $b2
        sta     $04d4
        lda     $b4
        sta     $059a
        jsl     SetupScreen
        lda     #$0000
        sta     $b0
        jsl     ClearScreen
        jsl     LoadAsciiFont
        lda     #$001f
        sta     hTM
        lda     #$0001
        sta     wSendBg2Map
        sta     wSendBg3Map
        lda     #.loword(Gfx_8ADFAD)
        sta     $c0
        stz     $c4
        lda     #$000b
        sta     $b0
        shorta
        lda     #^Gfx_8ADFAD
        sta     $c2
        lda     #$7f
        sta     $c6
        longa
        jsl     DecompressGfx
        lda     #$0160
        sta     $b0
        lda     #$0000
        sta     $c0
        lda     #$0f60
        sta     $c4
        shorta
        lda     #$7f
        sta     $c2
        longa
        jsl     CopyToVram
        lda     #$0020
        sta     $b0
        lda     #$0080
        sta     $b2
        lda     #.loword(TitleStarPals)
        sta     $c0
        shorta
        lda     #^TitleStarPals
        sta     $c2
        longa
        jsl     LoadPalette
        lda     #$1000
        sta     $b0
        lda     #.loword(MenuBubTiles)
        sta     $c0
        lda     #$6000
        sta     $c4
        shorta
        lda     #^MenuBubTiles
        sta     $c2
        longa
        jsl     CopyToVram
        lda     #$0002
        sta     wOamHiBuf
        lda     #$0020
        sta     $051c
        lda     #$2000
        sta     $051e
        stz     $0520
        lda     #$0010
        sta     $051a
        lda     #$008f
        sta     $0522
        lda     #.loword(UnusedCursorAnim)
        sta     $0524
        lda     #$8671
        sta     $0526
        lda     #.loword(BubCursorList)
        sta     $0528
        dec     $04d2
        lda     #$0010
        sta     $b0
        lda     #$0100
        sta     $b2
        lda     #.loword(MenuBubPal)
        sta     $c0
        shorta
        lda     #^MenuBubPal
        sta     $c2
        longa
        jsl     LoadPalette
        lda     #.loword(SoundMenuTitle)
        sta     $c0
        lda     #$0108
        sta     $c4
        shorta
        lda     #^SoundMenuTitle
        sta     $c2
        longa
        jsl     DrawAsciiString
        lda     #.loword(SoundMenuDate)
        sta     $c0
        lda     #$0160
        sta     $c4
        shorta
        lda     #^SoundMenuTitle
        sta     $c2
        longa
        jsl     DrawAsciiString
        lda     #.loword(SoundMenuSe)
        sta     $c0
        lda     #$0210
        sta     $c4
        shorta
        lda     #^SoundMenuTitle
        sta     $c2
        longa
        jsl     DrawAsciiString
        lda     #.loword(SoundMenuBgm)
        sta     $c0
        lda     #$02d0
        sta     $c4
        shorta
        lda     #^SoundMenuTitle
        sta     $c2
        longa
        jsl     DrawAsciiString
        lda     #.loword(SoundMenuStop)
        sta     $c0
        lda     #$0390
        sta     $c4
        shorta
        lda     #^SoundMenuTitle
        sta     $c2
        longa
        jsl     DrawAsciiString
        lda     #.loword(SoundMenuExit)
        sta     $c0
        lda     #$0450
        sta     $c4
        shorta
        lda     #^SoundMenuTitle
        sta     $c2
        longa
        jsl     DrawAsciiString
        lda     #.loword(SoundMenuSeNames)
        sta     $c0
        lda     #$0258
        sta     $c4
        shorta
        lda     #^SoundMenuTitle
        sta     $c2
        longa
        jsl     DrawAsciiString
        lda     #.loword(SoundMenuBgmNames)
        sta     $c0
        lda     #$0318
        sta     $c4
        shorta
        lda     #^SoundMenuTitle
        sta     $c2
        longa
        jsl     DrawAsciiString
        stz     $04d8
        stz     $04dc
        stz     $04de
        stz     $04e2
        lda     #$0078
        sta     $04e4
        stz     $04ea
        stz     $04ec
        stz     $04f0
        lda     #$000f
        sta     wINIDISP
        jsl     WaitFrame
@loop:
        lda     $04d8
        cmp     #$0003
        bne     @readPads
        lda     wJoy1
        and     #$9080
        bne     @exitPressed
        lda     wJoy2
        and     #$9080
        beq     @readPads
@exitPressed:
        stz     wSendBg2Map
        lda     #$000c
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        lda     #$0000
        sta     $b6
        stz     $b4
        stz     $b0
        jsl     QueueSound
        lda     #$0010
@fadeWait:
        jsl     WaitFrame
        dec     a
        bne     @fadeWait
        lda     $04d4
        sta     $b2
        lda     $059a
        sta     $b4
        rtl
@readPads:
        jsl     WaitFrame
        lda     wJoy1
        and     #$bf80
        sta     $04ee
        lda     wJoy2
        and     #$bf80
        ora     $04ee
        sta     $04ee
        lda     $04ee
        bne     @anyHeld
        jmp     @noneHeld
@anyHeld:
        dec     $04ec
        lda     $04ea
        bne     @repeat
        dec     $04ea
        lda     #$0018
        sta     $04ec
        bra     @move
@repeat:
        lda     $04ec
        beq     @repeatNow
        jmp     @draw
@repeatNow:
        lda     #$0008
        sta     $04ec
@move:
        lda     $04d8
        lda     $04ee
        and     #$0800
        beq     @checkDown
        dec     $04d8
        bmi     @wrapUp
        jmp     @placeBub
@wrapUp:
        lda     #$0003
        sta     $04d8
        jmp     @placeBub
@checkDown:
        lda     $04ee
        and     #$2400
        beq     @checkLeft
        inc     $04d8
        lda     $04d8
        cmp     #$0004
        beq     @wrapDown
        jmp     @placeBub
@wrapDown:
        stz     $04d8
        jmp     @placeBub
@checkLeft:
        lda     $04ee
        and     #$0200
        beq     @checkRight
        lda     #$fffc
        sta     $b0
        lda     $04d8
        beq     @changeSe
        dec     a
        beq     @changeBgm
        jmp     @placeBub
@checkRight:
        lda     $04ee
        and     #$0100
        bne     @right
        jmp     @play
@right:
        lda     #$0004
        sta     $b0
        lda     $04d8
        beq     @changeSe
        dec     a
        beq     @changeBgm
        jmp     @placeBub
@changeSe:
        lda     $04dc
        clc
        adc     $b0
        sta     $04dc
        bmi     @seBelow
        cmp     #$0058
        bcc     @showSe
        stz     $04dc
        bra     @showSe
@seBelow:
        lda     #$0054
        sta     $04dc
@showSe:
        lda     #.loword(SoundMenuBlank)
        sta     $c0
        lda     #$0258
        sta     $c4
        shorta
        lda     #^SoundMenuTitle
        sta     $c2
        longa
        jsl     DrawAsciiString
        lda     $04dc
        clc
        adc     #.loword(SoundMenuSeTbl)
        sta     $c0
        lda     #^SoundMenuTitle
        sta     $c2
        lda     [$c0]
        ldy     #$0002
        lda     [$c0],y
        sta     $c0
        lda     #^SoundMenuTitle
        sta     $c2
        lda     #$0258
        jsl     DrawAsciiString
        jmp     @placeBub
@changeBgm:
        lda     $04de
        clc
        adc     $b0
        sta     $04de
        bmi     @bgmBelow
        cmp     #$0024
        bcc     @showBgm
        stz     $04de
        bra     @showBgm
@bgmBelow:
        lda     #$0020
        sta     $04de
@showBgm:
        lda     #.loword(SoundMenuBlank)
        sta     $c0
        lda     #$0318
        sta     $c4
        shorta
        lda     #^SoundMenuTitle
        sta     $c2
        longa
        jsl     DrawAsciiString
        lda     $04de
        clc
        adc     #.loword(SoundMenuBgmTbl)
        sta     $c0
        lda     #^SoundMenuTitle
        sta     $c2
        lda     [$c0]
        ldy     #$0002
        lda     [$c0],y
        sta     $c0
        lda     #^SoundMenuTitle
        sta     $c2
        lda     #$0318
        jsl     DrawAsciiString
        bra     @placeBub
@play:
        lda     #^SoundMenuTitle
        sta     $c2
        lda     $04d8
        bne     @checkBgm
        lda     $04dc
        clc
        adc     #.loword(SoundMenuSeTbl)
        sta     $c0
        lda     [$c0]
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        bra     @placeBub
@checkBgm:
        dec     a
        bne     @stopSound
        lda     $04de
        clc
        adc     #.loword(SoundMenuBgmTbl)
        sta     $c0
        lda     [$c0]
        sta     $b6
        stz     $b4
        stz     $b0
        jsl     QueueSound
        bra     @placeBub
@stopSound:
        lda     #$0000
        sta     $b6
        stz     $b4
        stz     $b0
        jsl     QueueSound
@placeBub:
        lda     #$0008
        sta     $051c
        ldx     $04d8
        inx
@addLine:
        lda     $051c
        clc
        adc     #$0018
        sta     $051c
        dex
        bne     @addLine
        bra     @draw
@noneHeld:
        stz     $04ea
        stz     $04ec
        dec     $04e4
        bne     @draw
        lda     $04e2
        clc
        adc     #$0004
        sta     $04e2
        tay
        lda     $0522
        sta     $de
        lda     $0526
        sta     $dc
        lda     [$dc],y
        bne     @setFrame
        stz     $04e2
        ldy     #$0000
        lda     [$dc],y
@setFrame:
        sta     $0528
        iny
        iny
        lda     [$dc],y
        sta     $04e4
@draw:
        lda     $051a
        sta     $b0
        lda     $051c
        sta     $b2
        lda     $051e
        sta     $b4
        stz     $b6
        lda     $0522
        sta     $c2
        lda     $0528
        sta     $c0
        jsl     DrawSpriteList
        lda     $04f0
        and     #$000f
        bne     @scroll
        lda     #$0020
        sta     $b0
        lda     #$0020
        sta     $b2
        lda     #$1000
        sta     $b4
        shorta
        lda     #^TitleStarMaps
        sta     $c2
        longa
        lda     #.loword(TitleStarMaps)
        sta     $c0
        lda     #$0000
        sta     $c4
        lda     $04f0
        and     #$0010
        bne     @sendStars
        lda     #$0020
        sta     $04f0
        lda     $c0
        clc
        adc     #$0800
        sta     $c0
@sendStars:
        jsl     CopyTileRectBg2
@scroll:
        dec     $04f0
        inc     wBG2HOFS
        dec     wBG2VOFS
        jmp     @loop

; ------------------------------------------------------------------------------

; $8BFCE3-$8BFFFF (797 bytes)

; not a program but text: 15 lines of assembler source, "db" and 8 hex numbers each, with their
; addresses from $d3c8 on. whatever was in memory when the ROM was put together
LeftoverSourceLines:
        .incbin "assets/data/bank_8b/8b8000.bin", $7ce3
