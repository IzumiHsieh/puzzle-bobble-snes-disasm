; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: hw_regs.asm                                                          |
; |                                                                            |
; | description: PPU/CPU register clear                                        |
; +----------------------------------------------------------------------------+

.segment "system_code"

; ------------------------------------------------------------------------------

; $8584EA-$8584F9 (16 bytes)
; 8 words that nothing refers to. as x and y they would be points spread over the screen

UnusedWords:
        .incbin "assets/data/bank_85/8584ea.bin", $0000, $0010

; ------------------------------------------------------------------------------

; [ DrawSpriteGroup ]  $8584FA
; leftover sprite group drawer, not called by anything. draws the group at X (in the
; current data bank) with its origin at x = $034e, y = $0350. a group is a count, then for
; each sprite x, height above the origin, tile word and size (0 small, else large), all words.
; $0346 mirrors it: 1 left to right, 2 upside down, 3 both

DrawSpriteGroup:
.a16
.i16
        longai
        lda     $0346
        beq     @normal
        cmp     #$0001
        beq     @mirrorX
        cmp     #$0002
        beq     @mirrorY
@both:
        jmp     DrawSpriteGroupFlipXY
@normal:
        jmp     DrawSpriteGroupPlain
@mirrorX:
        jmp     DrawSpriteGroupFlipX
@mirrorY:
        jmp     DrawSpriteGroupFlipY

; ------------------------------------------------------------------------------

; [ DrawSpriteGroupFlipY ]  $858517

DrawSpriteGroupFlipY:
        php
        longai
        pha
        phx
        phy
        ldy     a:$0000,x
        phx
        inx
        inx
        stz     $0360
@findHeight:
        lda     a:$0002,x
        cmp     $0360
        bcc     @notHigher
        sta     $0360
@notHigher:
        txa
        clc
        adc     #$0008
        tax
        dey
        bne     @findHeight
        lda     $034e
        sta     $035e
        lda     $0350
        sec
        sbc     $0360
        sta     $0360
        plx
        ldy     a:$0000,x
        inx
        inx
@spriteLoop:
        lda     $035e
        clc
        adc     a:$0000,x
        sta     $034e
        lda     $0360
        clc
        adc     a:$0002,x
        sec
        sbc     #$000f
        sta     $0350
        lda     a:$0004,x
        eor     #$8000
        sta     $0352
        lda     a:$0006,x
        sta     $0354
        bne     @add
        lda     #$0008
        clc
        adc     $0350
        sta     $0350
@add:
        jsr     AddSprite
        txa
        clc
        adc     #$0008
        tax
        dey
        bne     @spriteLoop
        longai
        ply
        plx
        pla
        plp
        rtl

; ------------------------------------------------------------------------------

; [ DrawSpriteGroupFlipXY ]  $858596

DrawSpriteGroupFlipXY:
        php
        longai
        pha
        phx
        phy
        ldy     a:$0000,x
        phx
        inx
        inx
        stz     $0360
@findHeight:
        lda     a:$0002,x
        cmp     $0360
        bcc     @notHigher
        sta     $0360
@notHigher:
        txa
        clc
        adc     #$0008
        tax
        dey
        bne     @findHeight
        lda     $034e
        sta     $035e
        lda     $0350
        sec
        sbc     $0360
        sta     $0360
        lda     $034e
        sec
        sbc     #$0010
        sta     $035e
        plx
        ldy     a:$0000,x
        inx
        inx
@spriteLoop:
        lda     $035e
        sec
        sbc     a:$0000,x
        sta     $034e
        lda     $0360
        clc
        adc     a:$0002,x
        sec
        sbc     #$000f
        sta     $0350
        lda     a:$0004,x
        eor     #$c000
        sta     $0352
        lda     a:$0006,x
        sta     $0354
        bne     @add
        lda     #$0008
        clc
        adc     $034e
        sta     $034e
        lda     #$0008
        clc
        adc     $0350
        sta     $0350
@add:
        jsr     AddSprite
        txa
        clc
        adc     #$0008
        tax
        dey
        bne     @spriteLoop
        longai
        ply
        plx
        pla
        plp
        rtl

; ------------------------------------------------------------------------------

; [ DrawSpriteGroupPlain ]  $858629

DrawSpriteGroupPlain:
        php
        longai
        pha
        phx
        phy
        ldy     a:$0000,x
        inx
        inx
        lda     $034e
        sta     $035e
        lda     $0350
        sta     $0360
@spriteLoop:
        lda     $035e
        clc
        adc     a:$0000,x
        sta     $034e
        lda     $0360
        sec
        sbc     a:$0002,x
        sta     $0350
        lda     a:$0004,x
        sta     $0352
        lda     a:$0006,x
        sta     $0354
        jsr     AddSprite
        txa
        clc
        adc     #$0008
        tax
        dey
        bne     @spriteLoop
        longai
        ply
        plx
        pla
        plp
        rtl

; ------------------------------------------------------------------------------

; [ DrawSpriteGroupBack ]  $858673
; the same as DrawSpriteGroupPlain, but takes slots from the end of wOamBuf

DrawSpriteGroupBack:
        longai
        ldy     a:$0000,x
        inx
        inx
        lda     $034e
        sta     $035e
        lda     $0350
        sta     $0360
@spriteLoop:
        lda     $035e
        clc
        adc     a:$0000,x
        sta     $034e
        lda     $0360
        sec
        sbc     a:$0002,x
        sta     $0350
        lda     a:$0004,x
        sta     $0352
        lda     a:$0006,x
        sta     $0354
        jsr     AddSpriteBack
        txa
        clc
        adc     #$0008
        tax
        dey
        bne     @spriteLoop
        rtl

; ------------------------------------------------------------------------------

; [ DrawSpriteGroupFlipX ]  $8586B3

DrawSpriteGroupFlipX:
        php
        longai
        pha
        phx
        phy
        ldy     a:$0000,x
        inx
        inx
        lda     $034e
        sec
        sbc     #$0010
        sta     $035e
        lda     $0350
        sta     $0360
@spriteLoop:
        lda     a:$0006,x
        sta     $0354
        bne     @large
        lda     $035e
        clc
        adc     #$0008
        bra     @add
@large:
        lda     $035e
@add:
        sec
        sbc     a:$0000,x
        sta     $034e
        lda     $0360
        sec
        sbc     a:$0002,x
        sta     $0350
        lda     a:$0004,x
        eor     #$4000
        sta     $0352
        jsr     AddSprite
        txa
        clc
        adc     #$0008
        tax
        dey
        bne     @spriteLoop
        longai
        ply
        plx
        pla
        plp
        rtl

; ------------------------------------------------------------------------------

; [ AddSprite ]  $85870F
; adds the sprite in $034e-$0355 (x, y, tile word, size) at the next free slot, if it is
; on screen. $034a and $0356 point to the slot and its high table word, $035a is its bit

AddSprite:
        phx
        phy
        ldx     $034a
        ldy     $0356
        lda     $034e
        cmp     #$0100
        bcc     @xOk
        cmp     #$fff0
        bcs     @xOk
        jmp     @return
@xOk:
        lda     $0350
        cmp     #$00f0
        bcc     @yOk
        cmp     #$fff0
        bcs     @yOk
        jmp     @return
@yOk:
        lda     $034e
        bpl     @xPositive
        lda     $035a
        ora     a:$0000,y
        sta     a:$0000,y
        lda     $034e
@xPositive:
        shorta
        sta     $00,x
        lda     $0350
        sta     $01,x
        longa
        lda     $0352
        sta     $02,x
        asl     $035a
        lda     $0354
        beq     @small
        lda     $035a
        ora     a:$0000,y
        sta     a:$0000,y
@small:
        rol     $035a
        bne     @sameWord
        rol     $035a
        iny
        iny
        sty     $0356
@sameWord:
        inx
        inx
        inx
        inx
        stx     $034a
@return:
        ply
        plx
        rts

; ------------------------------------------------------------------------------

; [ AddSpriteBack ]  $858780
; the same from the last slot down, with $034c, $0358 and $035c

AddSpriteBack:
        phx
        phy
        ldx     $034c
        ldy     $0358
        lda     $034e
        cmp     #$0100
        bcc     @xOk
        cmp     #$fff0
        bcs     @xOk
        jmp     @return
@xOk:
        lda     $0350
        cmp     #$00f0
        bcc     @yOk
        cmp     #$fff0
        bcs     @yOk
        jmp     @return
@yOk:
        lda     $0354
        beq     @small
        lda     $035c
        ora     a:$0000,y
        sta     a:$0000,y
@small:
        lsr     $035c
        lda     $034e
        bpl     @xPositive
        lda     $035c
        ora     a:$0000,y
        sta     a:$0000,y
        lda     $034e
@xPositive:
        shorta
        sta     $00,x
        lda     $0350
        sta     $01,x
        longa
        lda     $0352
        sta     $02,x
        ror     $035c
        bne     @sameWord
        ror     $035c
        dey
        dey
        sty     $0358
@sameWord:
        dex
        dex
        dex
        dex
        stx     $034c
@return:
        ply
        plx
        rts

; ------------------------------------------------------------------------------

; [ ResetRegisters ]  $8587F1
; screen off, and a start value for every PPU and CPU register

ResetRegisters:
        php
        shorta
        lda     #$8f
        sta     hINIDISP
        stz     hOBSEL
        stz     hOAMADDL
        stz     hOAMADDH
        stz     hBGMODE
        stz     hMOSAIC
        stz     hBG1SC
        stz     hBG2SC
        stz     hBG3SC
        stz     hBG4SC
        stz     hBG12NBA
        stz     hBG34NBA
        stz     hBG1HOFS
        stz     hBG1HOFS
        stz     hBG1VOFS
        stz     hBG1VOFS
        stz     hBG2HOFS
        stz     hBG2HOFS
        stz     hBG2VOFS
        stz     hBG2VOFS
        stz     hBG3HOFS
        stz     hBG3HOFS
        stz     hBG3VOFS
        stz     hBG3VOFS
        stz     hBG4HOFS
        stz     hBG4HOFS
        stz     hBG4VOFS
        stz     hBG4VOFS
        lda     #$80
        sta     hVMAIN
        stz     hVMADDL
        stz     hVMADDH
        stz     hM7SEL
        stz     hM7A
        lda     #$01
        sta     hM7A
        stz     hM7B
        stz     hM7B
        stz     hM7C
        stz     hM7C
        stz     hM7D
        lda     #$01
        sta     hM7D
        stz     hM7X
        stz     hM7X
        stz     hM7Y
        stz     hM7Y
        stz     hCGADD
        stz     hW12SEL
        stz     hW34SEL
        stz     hWOBJSEL
        stz     hWH0
        stz     hWH1
        stz     hWH2
        stz     hWH3
        stz     hWBGLOG
        stz     hWOBJLOG
        stz     hTM
        stz     hTS
        stz     hTMW
        stz     hTSW
        lda     #$30
        sta     hCGWSEL
        stz     hCGADSUB
        lda     #$e0
        sta     hCOLDATA
        stz     hSETINI
        stz     hNMITIMEN
        lda     #$ff
        sta     hWRIO
        stz     hWRMPYA
        stz     hWRMPYB
        stz     hWRDIVL
        stz     hWRDIVH
        stz     hWRDIVB
        stz     hHTIMEL
        stz     hHTIMEH
        stz     hVTIMEL
        stz     hVTIMEH
        stz     hMDMAEN
        stz     hHDMAEN
        stz     hMEMSEL
        plp
        rts
