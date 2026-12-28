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
        lda     $08fe,y
        beq     @e2ad
        plb
        plp
        jml     L_85BFA4
@e2ad:
        lda     $0924,y
        dec     a
        bne     @e2f3
        lda     $091c,y
@e2b6:
        tax
        lda     a:$0000,x
        bpl     @e2e2
        lda     $0906
        beq     @e2d0
        lda     a:$0000,x
        inc     a
        beq     @e2cb
        dec     a
        sta     $0908,y
@e2cb:
        lda     $0908,y
        bra     @e2b6
@e2d0:
        lda     $0920,y
        bne     @e2da
        lda     #.loword(D_80E8E7)
        bra     @e2dd
@e2da:
        lda     #.loword(D_80E911)
@e2dd:
        sta     $091c,y
        bra     @e2b6
@e2e2:
        sta     $0928,y
        sta     $0910,y
        txa
        clc
        adc     #$0004
        sta     $091c,y
        lda     a:$0002,x
@e2f3:
        sta     $0924,y
        lda     $0934,y
        dec     a
        bne     @e325
        lda     $092c,y
@e2ff:
        tax
        lda     a:$0000,x
        bpl     @e317
        lda     $0906
        beq     @e30f
        lda     $090c,y
        bra     @e2ff
@e30f:
        lda     #.loword(D_80E935)
        sta     $092c,y
        bra     @e2ff
@e317:
        sta     $0938,y
        txa
        clc
        adc     #$0004
        sta     $092c,y
        lda     a:$0002,x
@e325:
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
        lda     $08fe,y
        beq     @e34b
        plb
        plp
        jml     OppDraw
@e34b:
        lda     #$a834
        sta     $b0
        lda     .loword(D_80E333),y
        sta     $b2
        lda     $0930,y
        beq     @e363
        lda     $08fa,y
        clc
        adc     #$0005
        bra     @e367
@e363:
        lda     $0938,y
        dec     a
@e367:
        sta     $ba
        stz     $bc
        cmp     #$000f
        bcc     @e3a1
        ldx     $0914,y
        beq     @e381
        lda     $0918,y
        inc     a
        cmp     #$000c
        bne     @e38b
        inx
        bra     @e38b
@e381:
        lda     $0918,y
        dec     a
        cmp     #$fff4
        bne     @e38b
        dex
@e38b:
        sta     $0918,y
        clc
        adc     $b0
        sta     $b0
        txa
        sta     $0914,y
        beq     @e3a1
        lda     $ba
        clc
        adc     #$0004
        sta     $ba
@e3a1:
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
        beq     @e3eb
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
        bcs     @e3e8
        sbc     #$000f
        bcc     @e3e8
        inc     a
        sta     $ba
@e3e8:
        jsr     BuildCharSprites
@e3eb:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ BuildCharSprites ]  $80E3EE

; build one character from fixed slots; mirrored for player 2
BuildCharSprites:
        lda     wTwoBoards
        and     wPlayer
        bne     @e401
        stz     $b4
        lda     #$ffff
        sta     $b6
        sta     $b8
        bra     @e422
@e401:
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
@e422:
        lda     wTwoBoards
        asl     a
        ora     wPlayer
        tax
        lda     .loword(D_80E32B),x
        adc     $b0
        sta     $b0
        lda     $bc
        inc     a
        bne     @e439
        jmp     @e4bd
@e439:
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
        bmi     @e46c
        eor     $b4
        sbc     $b6
        clc
        adc     $b0
@e46c:
        sta     wOamBuf,y
        lda     .loword(D_80E529),x
        eor     $b2
        sta     wOamBuf+2,y
        lda     .loword(D_80E52B),x
        bmi     @e483
        eor     $b4
        sbc     $b8
        clc
        adc     $b0
@e483:
        sta     wOamBuf+4,y
        lda     .loword(D_80E52D),x
        eor     $b2
        sta     wOamBuf+6,y
        lda     .loword(D_80E52F),x
        bmi     @e49a
        eor     $b4
        sbc     $b6
        clc
        adc     $b0
@e49a:
        sta     wOamBuf+8,y
        lda     .loword(D_80E531),x
        eor     $b2
        sta     wOamBuf+$0a,y
        lda     .loword(D_80E533),x
        bmi     @e4b1
        eor     $b4
        sbc     $b6
        clc
        adc     $b0
@e4b1:
        sta     wOamBuf+$0c,y
        lda     .loword(D_80E535),x
        eor     $b2
        sta     wOamBuf+$0e,y
        rts
@e4bd:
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
        beq     @e526
        dec     a
        asl     a
        asl     a
        asl     a
        tax
        lda     .loword(CharExtraSprites),x
        bmi     @e504
        eor     $b4
        sbc     $b6
        clc
        adc     $b0
@e504:
        sta     wOamBuf+$10,y
        lda     .loword(D_80E8C9),x
        eor     $b2
        sta     wOamBuf+$12,y
        lda     .loword(D_80E8CB),x
        bmi     @e51b
        eor     $b4
        sbc     $b6
        clc
        adc     $b0
@e51b:
        sta     wOamBuf+$14,y
        lda     .loword(D_80E8CD),x
        eor     $b2
        sta     wOamBuf+$16,y
@e526:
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
        lda     $08fe,y
        beq     @ea09
        jsl     OppStartResultAnim
        bra     @ea3a
@ea09:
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
@ea3a:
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
        lda     $08fe,y
        beq     @ea54
        jsl     L_85C096
        bra     @ea70
@ea54:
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
@ea70:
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
        lda     $08fe,y
        beq     @ea8a
        jsl     L_85C0BE
        bra     @ea9d
@ea8a:
        lda     $b0
        sta     $0930,y
        beq     @ea9d
        lda     #.loword(D_80E935)
        sta     $092c,y
        lda     #$0001
        sta     $0934,y
@ea9d:
        plb
        plp
        ply
        rtl

; ------------------------------------------------------------------------------

; $80EAA1-$80EAA8 (8 bytes)

D_80EAA1:
        .incbin "assets/data/bank_80/80eaa1.bin"
