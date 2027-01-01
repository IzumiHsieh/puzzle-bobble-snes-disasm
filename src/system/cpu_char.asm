; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: cpu_char.asm                                                         |
; |                                                                            |
; | description: VS CPU opponent characters                                    |
; +----------------------------------------------------------------------------+

.segment "system_code"

; ------------------------------------------------------------------------------

; [ LoadOppArt ]  $85BEE9

; opponent art to VRAM $7800 (tile $180) and its palette, from CharArtTbl.
; the opponent number ($08fe) is 0-10, taken from CpuCharacterTbl
LoadOppArt:
        php
        phb
        phk
        plb
        longai
        lda     #$3a00
        sta     wCharPalette
        lda     #$3c00
        sta     wCharPalette+2
        ldx     #$0000
        lda     wCpuChar,x
        bne     @ifCpuCharNonZero
        inx
        inx
        lda     wCpuChar,x
        bne     @ifCpuCharNonZero
        plb
        plp
        rtl
@ifCpuCharNonZero:
        sta     $b0
        txa
        eor     #$0002
        tay
        lda     wCharPalette,y
        sta     wCharPalette,x
        lda     $b0
        asl     a
        adc     $b0
        asl     a
        tay
        lda     .loword(CharArtTbl),y
        sta     $c0
        lda     .loword(CharArtTbl+2),y
        sta     $c2
        lda     .loword(CharArtTbl+3),y
        sta     $c4
        lda     .loword(CharArtTbl+5),y
        sta     $c6
        txa
        asl     a
        asl     a
        asl     a
        asl     a
        adc     #$001e
        tax
        ldy     #$001e
@countLoop:
        lda     [$c4],y
        sta     wPalBuf+$1a0,x
        dex
        dex
        dey
        dey
        bpl     @countLoop
        lda     #$007e
        sta     $c6
        lda     #$8000
        sta     $c4
        jsl     DecompressGfx
        longai
        lda     #$7800
        sta     hVMADDL
        lda     #$1000
        sta     hDASL0
        lda     #$8000
        sta     hA1TL0
        shorta
        lda     #$7e
        sta     hA1B0
        lda     #$18
        sta     hBBAD0
        lda     #$01
        sta     hDMAP0
        sta     hMDMAEN
        longa
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ GetOppScripts ]  $85BF87
; the first scripts of opponent wCpuChar in $b0 (loader) and $b2 (wheel). keeps them for a human

GetOppScripts:
        php
        phb
        phk
        plb
        longai
        lda     wCpuChar,y
        beq     @return
        dec     a
        asl     a
        asl     a
        asl     a
        tax
        lda     .loword(OppScripts+2),x
        sta     $b0
        lda     .loword(OppScripts),x
        sta     $b2
@return:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ OppAnimScripts ]  $85BFA4
; CharacterAnimScripts for a computer opponent

OppAnimScripts:
        php
        phb
        phk
        plb
        longai
        ldy     wPlayer
        lda     wCpuChar,y
        dec     a
        asl     a
        asl     a
        asl     a
        tax
        lda     .loword(OppScripts),x
        sta     $b4
        lda     .loword(OppScripts+2),x
        sta     $b0
        lda     .loword(OppScripts+4),x
        sta     $b2
        lda     wCharTimer,y
        dec     a
        bne     @skipIfVar0924IsNot1
        lda     wCharScript,y
@loop:
        tax
        lda     a:$0000,x
        bpl     @ifVar0000Positive
        lda     wResultAnim
        beq     @ifVar0906Zero
        lda     a:$0000,x
        inc     a
        beq     @skipIfCountZero
        dec     a
        sta     wResultCharLoop,y
@skipIfCountZero:
        lda     wResultCharLoop,y
        bra     @loop
@ifVar0906Zero:
        lda     a:$0000,x
        inc     a
        beq     @ifCountZero
        eor     #$ffff
        clc
        adc     #$0005
        sta     wCharFrameShown,y
        inx
        inx
        lda     a:$0000,x
        bra     @join2
@ifCountZero:
        lda     wCharImpatient,y
        bne     @ifVar0920NonZero
        lda     $b0
        bra     @join
@ifVar0920NonZero:
        lda     $b2
@join:
        sta     wCharScript,y
        bra     @loop
@ifVar0000Positive:
        pha
        lda     #$0000
        sta     wCharFrameShown,y
        pla
@join2:
        sta     wCharFrame,y
        txa
        clc
        adc     #$0004
        sta     wCharScript,y
        lda     a:$0002,x
@skipIfVar0924IsNot1:
        sta     wCharTimer,y
        lda     wWheelTimer,y
        dec     a
        bne     @skipIfVar0934IsNot1
        lda     wWheelScript,y
@loop2:
        tax
        lda     a:$0000,x
        bpl     @ifVar0000Positive2
        lda     wResultAnim
        beq     @ifVar0906Zero2
        lda     wResultWheelLoop,y
        bra     @loop2
@ifVar0906Zero2:
        lda     $b4
        sta     wWheelScript,y
        bra     @loop2
@ifVar0000Positive2:
        sta     wWheelCharFrame,y
        txa
        clc
        adc     #$0004
        sta     wWheelScript,y
        lda     a:$0002,x
@skipIfVar0934IsNot1:
        sta     wWheelTimer,y
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ OppStartResultAnim ]  $85C05B

OppStartResultAnim:
        phk
        plb
        dec     a
        asl     a
        asl     a
        asl     a
        pha
        txa
        asl     a
        adc     $01,s
        tax
        pla
        lda     .loword(OppResultScripts),x
        sta     wWheelScript,y
        sta     wResultWheelLoop,y
        lda     .loword(OppResultScripts+4),x
        sta     wCharScript,y
        sta     wResultCharLoop,y
        lda     #$0000
        sta     wWheelTurning,y
        sta     wCharImpatient,y
        lda     #$0001
        sta     wWheelTimer,y
        sta     wWheelCharFrame,y
        sta     wCharTimer,y
        sta     wCharFrame,y
        sta     wCharFrameShown,y
        rtl

; ------------------------------------------------------------------------------

; [ OppStartAnim ]  $85C096
; StartCharacterAnim for a computer opponent. A = opponent, X = animation

OppStartAnim:
        phk
        plb
        phx
        dec     a
        asl     a
        asl     a
        asl     a
        pha
        txa
        asl     a
        adc     $01,s
        tax
        pla
        lda     .loword(OppScripts+2),x
        sta     wCharScript,y
        pla
        and     #$0001
        sta     wCharImpatient,y
        lda     #$0001
        sta     wCharTimer,y
        sta     wCharFrame,y
        sta     wCharFrameShown,y
        rtl

; ------------------------------------------------------------------------------

; [ OppSetWheelTurning ]  $85C0BE
; SetWheelTurning for a computer opponent

OppSetWheelTurning:
        phk
        plb
        lda     $b0
        sta     wWheelTurning,y
        beq     @return
        lda     wCpuChar,y
        dec     a
        asl     a
        asl     a
        asl     a
        tax
        lda     .loword(OppScripts),x
        sta     wWheelScript,y
        lda     #$0001
        sta     wWheelTimer,y
@return:
        rtl

; ------------------------------------------------------------------------------

; [ OppDraw ]  $85C0DC

; draw a computer opponent: two layers, plus extra sprites for some characters
OppDraw:
        php
        phb
        phk
        plb
        longai
        lda     #$a834
        sta     $b0
        lda     .loword(OppAttributes),y
        sta     $b2
        lda     wCpuChar,y
        dec     a
        asl     a
        asl     a
        tax
        lda     .loword(OppFrameTbls),x
        sta     $c0
        lda     .loword(OppFrameTbls+2),x
        sta     $c4
        lda     wWheelTurning,y
        beq     @ifVar0930Zero
        lda     wWheelStep,y
        bra     @join
@ifVar0930Zero:
        lda     wWheelCharFrame,y
@join:
        sta     $ba
        stz     $bc
        jsr     BuildOppSprites
        lda     $c4
        sta     $c0
        lda     #$a808
        sta     $b0
        ldy     wPlayer
        lda     .loword(OppAttributes),y
        sta     $b2
        lda     wCharFrame,y
        sta     $ba
        inc     $bc
        jsr     BuildOppSprites
        lda     wResultAnim
        beq     @return
        lda     #$a808
        sta     $b0
        ldy     wPlayer
        lda     .loword(OppAttributes),y
        sta     $b2
        lda     #$ffff
        sta     $bc
        stz     $ba
        lda     wCpuChar,y
        cmp     #$0002
        bne     @ifCpuCharIsNot2
        lda     #.loword(OppExtraSprites)
        bra     @join2
@ifCpuCharIsNot2:
        cmp     #$0008
        bne     @join3
        lda     #.loword(OppExtraSprites)
@join2:
        sta     $c0
        lda     wCharFrame,y
        cmp     #$000f
        bcs     @join3
        sbc     #$000b
        bcc     @join3
        inc     a
        sta     $ba
@join3:
        jsr     BuildOppSprites
@return:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ BuildOppSprites ]  $85C172

; a = frame in $ba, table in $c0 (16 bytes per frame, same format as
; CharFrameSprites). writes fixed OAM slots, so it cannot run past the buffer
BuildOppSprites:
        lda     wTwoBoards
        and     wPlayer
        bne     @ifTwoBoardsHasMaskPlayer
        stz     $b4
        lda     #$ffff
        sta     $b6
        sta     $b8
        bra     @join
@ifTwoBoardsHasMaskPlayer:
        lda     #$4000
        eor     $b2
        sta     $b2
        lda     #$00ff
        sta     $b4
        lda     #$00d6
        sta     $b6
        lda     #$00de
        sta     $b8
        lda     $b0
        eor     #$00ff
        clc
        sbc     #$00ce
        sta     $b0
@join:
        lda     wTwoBoards
        asl     a
        ora     wPlayer
        tax
        lda     .loword(OppPositions),x
        adc     $b0
        sta     $b0
        lda     $bc
        inc     a
        bne     @ifCountNonZero
        jmp     @ifCountZero
@ifCountNonZero:
        lda     wTwoBoards
        asl     a
        ora     wPlayer
        tay
        lda     .loword(OppSpriteSlots),y
        lsr     a
        lsr     a
        clc
        adc     $bc
        tay
        lda     $ba
        asl     a
        asl     a
        asl     a
        asl     a
        clc
        adc     $c0
        tax
        shorta
        lda     #$08
        sta     wOamHiBuf,y
        longa
        tya
        asl     a
        asl     a
        asl     a
        asl     a
        tay
        lda     a:$0000,x
        bmi     @skipIfVar0000Negative
        eor     $b4
        sbc     $b6
        clc
        adc     $b0
@skipIfVar0000Negative:
        sta     wOamBuf,y
        lda     a:$0002,x
        eor     $b2
        sta     wOamBuf+2,y
        lda     a:$0004,x
        bmi     @skipIfVar0004Negative
        eor     $b4
        sbc     $b8
        clc
        adc     $b0
@skipIfVar0004Negative:
        sta     wOamBuf+4,y
        lda     a:$0006,x
        eor     $b2
        sta     wOamBuf+6,y
        lda     a:$0008,x
        bmi     @skipIfVar0008Negative
        eor     $b4
        sbc     $b6
        clc
        adc     $b0
@skipIfVar0008Negative:
        sta     wOamBuf+8,y
        lda     a:$000a,x
        eor     $b2
        sta     wOamBuf+$0a,y
        lda     a:$000c,x
        bmi     @skipIfVar000cNegative
        eor     $b4
        sbc     $b6
        clc
        adc     $b0
@skipIfVar000cNegative:
        sta     wOamBuf+$0c,y
        lda     a:$000e,x
        eor     $b2
        sta     wOamBuf+$0e,y
        rts
@ifCountZero:
        lda     wTwoBoards
        asl     a
        ora     wPlayer
        tay
        lda     .loword(OppExtraSlots),y
        lsr     a
        lsr     a
        tay
        lda     wOamHiBuf,y
        and     #$000f
        sta     wOamHiBuf,y
        tya
        asl     a
        asl     a
        asl     a
        asl     a
        tay
        lda     #$e000
        sta     wOamBuf+8,y
        sta     wOamBuf+$0c,y
        sta     wOamBuf+$10,y
        sta     wOamBuf+$14,y
        sta     wOamBuf+$18,y
        sta     wOamBuf+$1c,y
        lda     $ba
        beq     @return
        dec     a
        asl     a
        asl     a
        asl     a
        adc     $c0
        tax
        lda     a:$0000,x
        bmi     @skipIfVar0000Negative2
        eor     $b4
        sbc     $b6
        clc
        adc     $b0
@skipIfVar0000Negative2:
        sta     wOamBuf+$10,y
        lda     a:$0002,x
        eor     $b2
        sta     wOamBuf+$12,y
        lda     a:$0004,x
        bmi     @skipIfVar0004Negative2
        eor     $b4
        sbc     $b6
        clc
        adc     $b0
@skipIfVar0004Negative2:
        sta     wOamBuf+$14,y
        lda     a:$0006,x
        eor     $b2
        sta     wOamBuf+$16,y
@return:
        rts

; ------------------------------------------------------------------------------

; $85C2B0-$85DE6B (7100 bytes)

; first sprite of an opponent. the next three tables are also read by wTwoBoards * 2 + wPlayer
OppSpriteSlots:
        .incbin "assets/data/bank_85/85c2b0.bin", $0000, $0008
; first sprite of the group with the extra sprites
OppExtraSlots:
        .incbin "assets/data/bank_85/85c2b0.bin", $0008, $0008
; added to the position (y, x)
OppPositions:
        .incbin "assets/data/bank_85/85c2b0.bin", $0010, $0008
; first tile and attributes, for each player
OppAttributes:
        .incbin "assets/data/bank_85/85c2b0.bin", $0018, $0004
; frame tables and scripts of the opponents, found through the tables after OppExtraSprites
        .incbin "assets/data/bank_85/85c2b0.bin", $001c, $0516
; 2 more sprites for opponents 2 and 8, in frames 12 to 14 of the result. then more frames
; and scripts
OppExtraSprites:
        .incbin "assets/data/bank_85/85c2b0.bin", $0532, $15c2
; per opponent 1-10: addresses of its two frame tables (body, second layer)
OppFrameTbls:
        .incbin "assets/data/bank_85/85c2b0.bin", $1af4, $0002
        .incbin "assets/data/bank_85/85c2b0.bin", $1af6, $0026
; per opponent 1-10, addresses of 4 scripts: at the wheel, standing, impatient, shooting
OppScripts:
        .incbin "assets/data/bank_85/85c2b0.bin", $1b1c, $0002
        .incbin "assets/data/bank_85/85c2b0.bin", $1b1e, $0002
        .incbin "assets/data/bank_85/85c2b0.bin", $1b20, $004c
; and 4 more: at the wheel after winning and losing, loading after winning and losing
OppResultScripts:
        .incbin "assets/data/bank_85/85c2b0.bin", $1b6c, $0004
        .incbin "assets/data/bank_85/85c2b0.bin", $1b70
