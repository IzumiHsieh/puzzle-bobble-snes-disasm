; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: char_anim.asm                                                        |
; |                                                                            |
; | description: player character animation                                    |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; [ InitCharacters ]  $80E23F
; both characters stand still

InitCharacters:
        php
        phb
        phk
        plb
        longai
        stz     wResultAnim
        ldy     #$0000
        jsr     InitCharacter
        iny
        iny
        jsr     InitCharacter
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ InitCharacter ]  $80E256
; a character has two layers with a script each: the dragon beside the launcher, and the one
; who turns the wheel

InitCharacter:
        lda     #$0000
        sta     wCharWalkPhase,y
        sta     wCharWalkStep,y
        lda     #.loword(CharStandScript)
        sta     $b0
        lda     #.loword(WheelStandScript)
        sta     $b2
        jsl     GetOppScripts
        lda     $b0
        sta     wCharScript,y
        lda     #$0001
        sta     wCharTimer,y
        lda     #$0000
        sta     wCharImpatient,y
        sta     wCharFrame,y
        sta     wCharFrameShown,y
        lda     $b2
        sta     wWheelScript,y
        lda     #$0001
        sta     wWheelTimer,y
        lda     #$0000
        sta     wWheelTurning,y
        sta     wWheelCharFrame,y
        rts

; ------------------------------------------------------------------------------

; [ CharacterAnimScripts ]  $80E299

; character animation scripts (tentative). no RNG calls
CharacterAnimScripts:
        php
        phb
        phk
        plb
        longai
        ldy     wPlayer
        lda     wCpuChar,y
        beq     @ifCpuCharZero
        plb
        plp
        jml     OppAnimScripts
@ifCpuCharZero:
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
        lda     wCharImpatient,y
        bne     @ifVar0920NonZero
        lda     #.loword(CharStandScript)
        bra     @join
@ifVar0920NonZero:
        lda     #.loword(CharImpatientScript)
@join:
        sta     wCharScript,y
        bra     @loop
@ifVar0000Positive:
        sta     wCharFrame,y
        sta     wCharFrameShown,y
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
        lda     #.loword(WheelStandScript)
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

; $80E32B-$80E336 (12 bytes)

CharScreenX:
        .incbin "assets/data/bank_80/80e32b.bin", $0000, $0008
CharAttr:
        .incbin "assets/data/bank_80/80e32b.bin", $0008

; ------------------------------------------------------------------------------

; [ CharacterDraw ]  $80E337

CharacterDraw:
        php
        phb
        phk
        plb
        longai
        ldy     wPlayer
        lda     wCpuChar,y
        beq     @ifCpuCharZero
        plb
        plp
        jml     OppDraw
@ifCpuCharZero:
        lda     #$a834
        sta     $b0
        lda     .loword(CharAttr),y
        sta     $b2
        lda     wWheelTurning,y
        beq     @ifVar0930Zero
        lda     wWheelStep,y
        clc
        adc     #$0005
        bra     @join
@ifVar0930Zero:
        lda     wWheelCharFrame,y
        dec     a
@join:
        sta     $ba
        stz     $bc
        cmp     #$000f
        bcc     @join3
        ldx     wCharWalkPhase,y
        beq     @ifVar0914Zero
        lda     wCharWalkStep,y
        inc     a
        cmp     #$000c
        bne     @join2
        inx
        bra     @join2
@ifVar0914Zero:
        lda     wCharWalkStep,y
        dec     a
        cmp     #$fff4
        bne     @join2
        dex
@join2:
        sta     wCharWalkStep,y
        clc
        adc     $b0
        sta     $b0
        txa
        sta     wCharWalkPhase,y
        beq     @join3
        lda     $ba
        clc
        adc     #$0004
        sta     $ba
@join3:
        jsr     BuildCharSprites
        lda     #$a808
        sta     $b0
        ldy     wPlayer
        lda     .loword(CharAttr),y
        sta     $b2
        lda     wCharFrame,y
        clc
        adc     #$0016
        sta     $ba
        inc     $bc
        jsr     BuildCharSprites
        lda     wResultAnim
        beq     @return
        lda     #$a808
        sta     $b0
        ldy     wPlayer
        lda     .loword(CharAttr),y
        sta     $b2
        lda     #$ffff
        sta     $bc
        stz     $ba
        lda     wCharFrame,y
        cmp     #$0014
        bcs     @join4
        sbc     #$000f
        bcc     @join4
        inc     a
        sta     $ba
@join4:
        jsr     BuildCharSprites
@return:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ BuildCharSprites ]  $80E3EE

; build one character from fixed slots; mirrored for player 2
BuildCharSprites:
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
        lda     .loword(CharScreenX),x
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
        lda     .loword(CharSlotTbl),y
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
        lda     .loword(CharFrameSprites),x
        bmi     @skipIfCharFrameSpritesNegative
        eor     $b4
        sbc     $b6
        clc
        adc     $b0
@skipIfCharFrameSpritesNegative:
        sta     wOamBuf,y
        lda     .loword(CharFrameSprites+2),x
        eor     $b2
        sta     wOamBuf+2,y
        lda     .loword(CharFrameSprites+4),x
        bmi     @skipIfTbl80E52BNegative
        eor     $b4
        sbc     $b8
        clc
        adc     $b0
@skipIfTbl80E52BNegative:
        sta     wOamBuf+4,y
        lda     .loword(CharFrameSprites+6),x
        eor     $b2
        sta     wOamBuf+6,y
        lda     .loword(CharFrameSprites+8),x
        bmi     @skipIfTbl80E52FNegative
        eor     $b4
        sbc     $b6
        clc
        adc     $b0
@skipIfTbl80E52FNegative:
        sta     wOamBuf+8,y
        lda     .loword(CharFrameSprites+10),x
        eor     $b2
        sta     wOamBuf+$0a,y
        lda     .loword(CharFrameSprites+12),x
        bmi     @skipIfTbl80E533Negative
        eor     $b4
        sbc     $b6
        clc
        adc     $b0
@skipIfTbl80E533Negative:
        sta     wOamBuf+$0c,y
        lda     .loword(CharFrameSprites+14),x
        eor     $b2
        sta     wOamBuf+$0e,y
        rts
@ifCountZero:
        lda     wTwoBoards
        asl     a
        ora     wPlayer
        tay
        lda     .loword(CharHideSlotTbl),y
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
        tax
        lda     .loword(CharExtraSprites),x
        bmi     @skipIfCharExtraSpritesNegative
        eor     $b4
        sbc     $b6
        clc
        adc     $b0
@skipIfCharExtraSpritesNegative:
        sta     wOamBuf+$10,y
        lda     .loword(CharExtraSprites+2),x
        eor     $b2
        sta     wOamBuf+$12,y
        lda     .loword(CharExtraSprites+4),x
        bmi     @skipIfTbl80E8CBNegative
        eor     $b4
        sbc     $b6
        clc
        adc     $b0
@skipIfTbl80E8CBNegative:
        sta     wOamBuf+$14,y
        lda     .loword(CharExtraSprites+6),x
        eor     $b2
        sta     wOamBuf+$16,y
@return:
        rts

; ------------------------------------------------------------------------------

; $80E527-$80E9F0 (1226 bytes)

; 16 bytes per frame: 4 x (position word: x low, y high; tile/attribute word)
; a character is two layers, each choosing its own frame. frames 13-22 and
; 34-57 are win / lose art (see StartResultAnim)
CharFrameSprites:
        .incbin "assets/data/bank_80/80e527.bin", $0000, $0002
        .incbin "assets/data/bank_80/80e527.bin", $0002, $0002
        .incbin "assets/data/bank_80/80e527.bin", $0004, $0002
        .incbin "assets/data/bank_80/80e527.bin", $0006, $0002
        .incbin "assets/data/bank_80/80e527.bin", $0008, $0002
        .incbin "assets/data/bank_80/80e527.bin", $000a, $0002
        .incbin "assets/data/bank_80/80e527.bin", $000c, $0002
        .incbin "assets/data/bank_80/80e527.bin", $000e, $0392
; 8 bytes per entry: 2 more sprites, same format
CharExtraSprites:
        .incbin "assets/data/bank_80/80e527.bin", $03a0, $0002
        .incbin "assets/data/bank_80/80e527.bin", $03a2, $0002
        .incbin "assets/data/bank_80/80e527.bin", $03a4, $0002
        .incbin "assets/data/bank_80/80e527.bin", $03a6, $001a
; scripts: pairs of frame and time. a negative word goes back to the start of the loop
CharStandScript:
        .incbin "assets/data/bank_80/80e527.bin", $03c0, $002a
CharImpatientScript:
        .incbin "assets/data/bank_80/80e527.bin", $03ea, $0024
WheelStandScript:
        .incbin "assets/data/bank_80/80e527.bin", $040e, $00a4
; for StartCharacterAnim: script, and whether the character is impatient after it
CharAnimTbl:
        .incbin "assets/data/bank_80/80e527.bin", $04b2, $0002
        .incbin "assets/data/bank_80/80e527.bin", $04b4, $000e
; scripts of the two layers: win, lose
ResultAnimTbl:
        .incbin "assets/data/bank_80/80e527.bin", $04c2, $0002
        .incbin "assets/data/bank_80/80e527.bin", $04c4

; ------------------------------------------------------------------------------

; [ StartResultAnim ]  $80E9F1

; win (a = 0) or lose (a = 1) animation. its frames use the art that the
; result screen loads over tiles $50-$8f of the common sprite sheet
StartResultAnim:
        php
        phb
        phk
        plb
        longai
        tax
        lda     #$ffff
        sta     wResultAnim
        lda     wCpuChar,y
        beq     @ifCpuCharZero
        jsl     OppStartResultAnim
        bra     @return
@ifCpuCharZero:
        txa
        asl     a
        asl     a
        tax
        lda     .loword(ResultAnimTbl),x
        sta     wWheelScript,y
        sta     wResultWheelLoop,y
        lda     .loword(ResultAnimTbl+2),x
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
@return:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ StartCharacterAnim ]  $80EA3D
; starts animation A of the one who loads the launcher: 0 stand, 1 impatient,
; 2 shoot, 3 not used

StartCharacterAnim:
        phx
        phy
        php
        phb
        phk
        plb
        longai
        ldy     wPlayer
        tax
        lda     wCpuChar,y
        beq     @ifCpuCharZero
        jsl     OppStartAnim
        bra     @return
@ifCpuCharZero:
        txa
        asl     a
        asl     a
        tax
        lda     .loword(CharAnimTbl),x
        sta     wCharScript,y
        lda     .loword(CharAnimTbl+2),x
        sta     wCharImpatient,y
        lda     #$0001
        sta     wCharTimer,y
        sta     wCharFrame,y
        sta     wCharFrameShown,y
@return:
        plb
        plp
        ply
        plx
        rtl

; ------------------------------------------------------------------------------

; [ SetWheelTurning ]  $80EA75
; $b0 nonzero: the one at the wheel turns it, following wWheelStep

SetWheelTurning:
        phy
        php
        phb
        phk
        plb
        longai
        ldy     wPlayer
        lda     wCpuChar,y
        beq     @ifCpuCharZero
        jsl     OppSetWheelTurning
        bra     @return
@ifCpuCharZero:
        lda     $b0
        sta     wWheelTurning,y
        beq     @return
        lda     #.loword(WheelStandScript)
        sta     wWheelScript,y
        lda     #$0001
        sta     wWheelTimer,y
@return:
        plb
        plp
        ply
        rtl

; ------------------------------------------------------------------------------

; $80EAA1-$80EAA8 (8 bytes)

LauncherSlots:
        .incbin "assets/data/bank_80/80eaa1.bin"
