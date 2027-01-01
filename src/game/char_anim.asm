; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: char_anim.asm                                                        |
; |                                                                            |
; | description: player character animation                                    |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; [ L_80E23F ]  $80E23F

L_80E23F:
        php
        phb
        phk
        plb
        longai
        stz     $0906
        ldy     #$0000
        jsr     L_80E256
        iny
        iny
        jsr     L_80E256
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_80E256 ]  $80E256

L_80E256:
        lda     #$0000
        sta     $0914,y
        sta     $0918,y
        lda     #.loword(D_80E8E7)
        sta     $b0
        lda     #.loword(D_80E935)
        sta     $b2
        jsl     L_85BF87
        lda     $b0
        sta     $091c,y
        lda     #$0001
        sta     $0924,y
        lda     #$0000
        sta     $0920,y
        sta     $0928,y
        sta     $0910,y
        lda     $b2
        sta     $092c,y
        lda     #$0001
        sta     $0934,y
        lda     #$0000
        sta     $0930,y
        sta     $0938,y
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
        jml     L_85BFA4
@ifCpuCharZero:
        lda     $0924,y
        dec     a
        bne     @skipIfVar0924IsNot1
        lda     $091c,y
@loop:
        tax
        lda     a:$0000,x
        bpl     @ifVar0000Positive
        lda     $0906
        beq     @ifVar0906Zero
        lda     a:$0000,x
        inc     a
        beq     @skipIfCountZero
        dec     a
        sta     $0908,y
@skipIfCountZero:
        lda     $0908,y
        bra     @loop
@ifVar0906Zero:
        lda     $0920,y
        bne     @ifVar0920NonZero
        lda     #.loword(D_80E8E7)
        bra     @join
@ifVar0920NonZero:
        lda     #.loword(D_80E911)
@join:
        sta     $091c,y
        bra     @loop
@ifVar0000Positive:
        sta     $0928,y
        sta     $0910,y
        txa
        clc
        adc     #$0004
        sta     $091c,y
        lda     a:$0002,x
@skipIfVar0924IsNot1:
        sta     $0924,y
        lda     $0934,y
        dec     a
        bne     @skipIfVar0934IsNot1
        lda     $092c,y
@loop2:
        tax
        lda     a:$0000,x
        bpl     @ifVar0000Positive2
        lda     $0906
        beq     @ifVar0906Zero2
        lda     $090c,y
        bra     @loop2
@ifVar0906Zero2:
        lda     #.loword(D_80E935)
        sta     $092c,y
        bra     @loop2
@ifVar0000Positive2:
        sta     $0938,y
        txa
        clc
        adc     #$0004
        sta     $092c,y
        lda     a:$0002,x
@skipIfVar0934IsNot1:
        sta     $0934,y
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; $80E32B-$80E336 (12 bytes)

D_80E32B:
        .incbin "assets/data/bank_80/80e32b.bin", $0000, $0008
D_80E333:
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
        lda     .loword(D_80E333),y
        sta     $b2
        lda     $0930,y
        beq     @ifVar0930Zero
        lda     wWheelStep,y
        clc
        adc     #$0005
        bra     @join
@ifVar0930Zero:
        lda     $0938,y
        dec     a
@join:
        sta     $ba
        stz     $bc
        cmp     #$000f
        bcc     @join3
        ldx     $0914,y
        beq     @ifVar0914Zero
        lda     $0918,y
        inc     a
        cmp     #$000c
        bne     @join2
        inx
        bra     @join2
@ifVar0914Zero:
        lda     $0918,y
        dec     a
        cmp     #$fff4
        bne     @join2
        dex
@join2:
        sta     $0918,y
        clc
        adc     $b0
        sta     $b0
        txa
        sta     $0914,y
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
        lda     .loword(D_80E333),y
        sta     $b2
        lda     $0928,y
        clc
        adc     #$0016
        sta     $ba
        inc     $bc
        jsr     BuildCharSprites
        lda     $0906
        beq     @return
        lda     #$a808
        sta     $b0
        ldy     wPlayer
        lda     .loword(D_80E333),y
        sta     $b2
        lda     #$ffff
        sta     $bc
        stz     $ba
        lda     $0928,y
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
        lda     .loword(D_80E32B),x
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
        lda     .loword(D_80E529),x
        eor     $b2
        sta     wOamBuf+2,y
        lda     .loword(D_80E52B),x
        bmi     @skipIfTbl80E52BNegative
        eor     $b4
        sbc     $b8
        clc
        adc     $b0
@skipIfTbl80E52BNegative:
        sta     wOamBuf+4,y
        lda     .loword(D_80E52D),x
        eor     $b2
        sta     wOamBuf+6,y
        lda     .loword(D_80E52F),x
        bmi     @skipIfTbl80E52FNegative
        eor     $b4
        sbc     $b6
        clc
        adc     $b0
@skipIfTbl80E52FNegative:
        sta     wOamBuf+8,y
        lda     .loword(D_80E531),x
        eor     $b2
        sta     wOamBuf+$0a,y
        lda     .loword(D_80E533),x
        bmi     @skipIfTbl80E533Negative
        eor     $b4
        sbc     $b6
        clc
        adc     $b0
@skipIfTbl80E533Negative:
        sta     wOamBuf+$0c,y
        lda     .loword(D_80E535),x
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
        lda     .loword(D_80E8C9),x
        eor     $b2
        sta     wOamBuf+$12,y
        lda     .loword(D_80E8CB),x
        bmi     @skipIfTbl80E8CBNegative
        eor     $b4
        sbc     $b6
        clc
        adc     $b0
@skipIfTbl80E8CBNegative:
        sta     wOamBuf+$14,y
        lda     .loword(D_80E8CD),x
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
D_80E529:
        .incbin "assets/data/bank_80/80e527.bin", $0002, $0002
D_80E52B:
        .incbin "assets/data/bank_80/80e527.bin", $0004, $0002
D_80E52D:
        .incbin "assets/data/bank_80/80e527.bin", $0006, $0002
D_80E52F:
        .incbin "assets/data/bank_80/80e527.bin", $0008, $0002
D_80E531:
        .incbin "assets/data/bank_80/80e527.bin", $000a, $0002
D_80E533:
        .incbin "assets/data/bank_80/80e527.bin", $000c, $0002
D_80E535:
        .incbin "assets/data/bank_80/80e527.bin", $000e, $0392
; 8 bytes per entry: 2 more sprites, same format
CharExtraSprites:
        .incbin "assets/data/bank_80/80e527.bin", $03a0, $0002
D_80E8C9:
        .incbin "assets/data/bank_80/80e527.bin", $03a2, $0002
D_80E8CB:
        .incbin "assets/data/bank_80/80e527.bin", $03a4, $0002
D_80E8CD:
        .incbin "assets/data/bank_80/80e527.bin", $03a6, $001a
D_80E8E7:
        .incbin "assets/data/bank_80/80e527.bin", $03c0, $002a
D_80E911:
        .incbin "assets/data/bank_80/80e527.bin", $03ea, $0024
D_80E935:
        .incbin "assets/data/bank_80/80e527.bin", $040e, $00a4
D_80E9D9:
        .incbin "assets/data/bank_80/80e527.bin", $04b2, $0002
D_80E9DB:
        .incbin "assets/data/bank_80/80e527.bin", $04b4, $000e
D_80E9E9:
        .incbin "assets/data/bank_80/80e527.bin", $04c2, $0002
D_80E9EB:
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
        sta     $0906
        lda     wCpuChar,y
        beq     @ifCpuCharZero
        jsl     OppStartResultAnim
        bra     @return
@ifCpuCharZero:
        txa
        asl     a
        asl     a
        tax
        lda     .loword(D_80E9E9),x
        sta     $092c,y
        sta     $090c,y
        lda     .loword(D_80E9EB),x
        sta     $091c,y
        sta     $0908,y
        lda     #$0000
        sta     $0930,y
        sta     $0920,y
        lda     #$0001
        sta     $0934,y
        sta     $0938,y
        sta     $0924,y
        sta     $0928,y
        sta     $0910,y
@return:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_80EA3D ]  $80EA3D

L_80EA3D:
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
        jsl     L_85C096
        bra     @return
@ifCpuCharZero:
        txa
        asl     a
        asl     a
        tax
        lda     .loword(D_80E9D9),x
        sta     $091c,y
        lda     .loword(D_80E9DB),x
        sta     $0920,y
        lda     #$0001
        sta     $0924,y
        sta     $0928,y
        sta     $0910,y
@return:
        plb
        plp
        ply
        plx
        rtl

; ------------------------------------------------------------------------------

; [ L_80EA75 ]  $80EA75

L_80EA75:
        phy
        php
        phb
        phk
        plb
        longai
        ldy     wPlayer
        lda     wCpuChar,y
        beq     @ifCpuCharZero
        jsl     L_85C0BE
        bra     @return
@ifCpuCharZero:
        lda     $b0
        sta     $0930,y
        beq     @return
        lda     #.loword(D_80E935)
        sta     $092c,y
        lda     #$0001
        sta     $0934,y
@return:
        plb
        plp
        ply
        rtl

; ------------------------------------------------------------------------------

; $80EAA1-$80EAA8 (8 bytes)

D_80EAA1:
        .incbin "assets/data/bank_80/80eaa1.bin"
