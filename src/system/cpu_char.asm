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
        sta     $0902
        lda     #$3c00
        sta     $0904
        ldx     #$0000
        lda     $08fe,x
        bne     @bf0d
        inx
        inx
        lda     $08fe,x
        bne     @bf0d
        plb
        plp
        rtl
@bf0d:
        sta     $b0
        txa
        eor     #$0002
        tay
        lda     $0902,y
        sta     $0902,x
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
@bf41:
        lda     [$c4],y
        sta     wPalBuf+$1a0,x
        dex
        dex
        dey
        dey
        bpl     @bf41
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

; [ L_85BF87 ]  $85BF87

L_85BF87:
        php
        phb
        phk
        plb
        longai
        lda     $08fe,y
        beq     @bfa1
        dec     a
        asl     a
        asl     a
        asl     a
        tax
        lda     .loword(D_85DDCE),x
        sta     $b0
        lda     .loword(D_85DDCC),x
        sta     $b2
@bfa1:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_85BFA4 ]  $85BFA4

L_85BFA4:
        php
        phb
        phk
        plb
        longai
        ldy     wPlayer
        lda     $08fe,y
        dec     a
        asl     a
        asl     a
        asl     a
        tax
        lda     .loword(D_85DDCC),x
        sta     $b4
        lda     .loword(D_85DDCE),x
        sta     $b0
        lda     .loword(D_85DDD0),x
        sta     $b2
        lda     $0924,y
        dec     a
        bne     @c024
        lda     $091c,y
@bfcd:
        tax
        lda     a:$0000,x
        bpl     @c00e
        lda     $0906
        beq     @bfe7
        lda     a:$0000,x
        inc     a
        beq     @bfe2
        dec     a
        sta     $0908,y
@bfe2:
        lda     $0908,y
        bra     @bfcd
@bfe7:
        lda     a:$0000,x
        inc     a
        beq     @bffe
        eor     #$ffff
        clc
        adc     #$0005
        sta     $0910,y
        inx
        inx
        lda     a:$0000,x
        bra     @c016
@bffe:
        lda     $0920,y
        bne     @c007
        lda     $b0
        bra     @c009
@c007:
        lda     $b2
@c009:
        sta     $091c,y
        bra     @bfcd
@c00e:
        pha
        lda     #$0000
        sta     $0910,y
        pla
@c016:
        sta     $0928,y
        txa
        clc
        adc     #$0004
        sta     $091c,y
        lda     a:$0002,x
@c024:
        sta     $0924,y
        lda     $0934,y
        dec     a
        bne     @c055
        lda     $092c,y
@c030:
        tax
        lda     a:$0000,x
        bpl     @c047
        lda     $0906
        beq     @c040
        lda     $090c,y
        bra     @c030
@c040:
        lda     $b4
        sta     $092c,y
        bra     @c030
@c047:
        sta     $0938,y
        txa
        clc
        adc     #$0004
        sta     $092c,y
        lda     a:$0002,x
@c055:
        sta     $0934,y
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
        lda     .loword(D_85DE1C),x
        sta     $092c,y
        sta     $090c,y
        lda     .loword(D_85DE20),x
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
        rtl

; ------------------------------------------------------------------------------

; [ L_85C096 ]  $85C096

L_85C096:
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
        lda     .loword(D_85DDCE),x
        sta     $091c,y
        pla
        and     #$0001
        sta     $0920,y
        lda     #$0001
        sta     $0924,y
        sta     $0928,y
        sta     $0910,y
        rtl

; ------------------------------------------------------------------------------

; [ L_85C0BE ]  $85C0BE

L_85C0BE:
        phk
        plb
        lda     $b0
        sta     $0930,y
        beq     @c0db
        lda     $08fe,y
        dec     a
        asl     a
        asl     a
        asl     a
        tax
        lda     .loword(D_85DDCC),x
        sta     $092c,y
        lda     #$0001
        sta     $0934,y
@c0db:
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
        lda     .loword(D_85C2C8),y
        sta     $b2
        lda     $08fe,y
        dec     a
        asl     a
        asl     a
        tax
        lda     .loword(D_85DDA4),x
        sta     $c0
        lda     .loword(D_85DDA6),x
        sta     $c4
        lda     $0930,y
        beq     @c107
        lda     $08fa,y
        bra     @c10a
@c107:
        lda     $0938,y
@c10a:
        sta     $ba
        stz     $bc
        jsr     BuildOppSprites
        lda     $c4
        sta     $c0
        lda     #$a808
        sta     $b0
        ldy     wPlayer
        lda     .loword(D_85C2C8),y
        sta     $b2
        lda     $0928,y
        sta     $ba
        inc     $bc
        jsr     BuildOppSprites
        lda     $0906
        beq     @c16f
        lda     #$a808
        sta     $b0
        ldy     wPlayer
        lda     .loword(D_85C2C8),y
        sta     $b2
        lda     #$ffff
        sta     $bc
        stz     $ba
        lda     $08fe,y
        cmp     #$0002
        bne     @c152
        lda     #.loword(D_85C7E2)
        bra     @c15a
@c152:
        cmp     #$0008
        bne     @c16c
        lda     #.loword(D_85C7E2)
@c15a:
        sta     $c0
        lda     $0928,y
        cmp     #$000f
        bcs     @c16c
        sbc     #$000b
        bcc     @c16c
        inc     a
        sta     $ba
@c16c:
        jsr     BuildOppSprites
@c16f:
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
        bne     @c185
        stz     $b4
        lda     #$ffff
        sta     $b6
        sta     $b8
        bra     @c1a6
@c185:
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
@c1a6:
        lda     wTwoBoards
        asl     a
        ora     wPlayer
        tax
        lda     .loword(D_85C2C0),x
        adc     $b0
        sta     $b0
        lda     $bc
        inc     a
        bne     @c1bd
        jmp     @c244
@c1bd:
        lda     wTwoBoards
        asl     a
        ora     wPlayer
        tay
        lda     .loword(D_85C2B0),y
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
        bmi     @c1f3
        eor     $b4
        sbc     $b6
        clc
        adc     $b0
@c1f3:
        sta     wOamBuf,y
        lda     a:$0002,x
        eor     $b2
        sta     wOamBuf+2,y
        lda     a:$0004,x
        bmi     @c20a
        eor     $b4
        sbc     $b8
        clc
        adc     $b0
@c20a:
        sta     wOamBuf+4,y
        lda     a:$0006,x
        eor     $b2
        sta     wOamBuf+6,y
        lda     a:$0008,x
        bmi     @c221
        eor     $b4
        sbc     $b6
        clc
        adc     $b0
@c221:
        sta     wOamBuf+8,y
        lda     a:$000a,x
        eor     $b2
        sta     wOamBuf+$0a,y
        lda     a:$000c,x
        bmi     @c238
        eor     $b4
        sbc     $b6
        clc
        adc     $b0
@c238:
        sta     wOamBuf+$0c,y
        lda     a:$000e,x
        eor     $b2
        sta     wOamBuf+$0e,y
        rts
@c244:
        lda     wTwoBoards
        asl     a
        ora     wPlayer
        tay
        lda     .loword(D_85C2B8),y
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
        beq     @c2af
        dec     a
        asl     a
        asl     a
        asl     a
        adc     $c0
        tax
        lda     a:$0000,x
        bmi     @c28d
        eor     $b4
        sbc     $b6
        clc
        adc     $b0
@c28d:
        sta     wOamBuf+$10,y
        lda     a:$0002,x
        eor     $b2
        sta     wOamBuf+$12,y
        lda     a:$0004,x
        bmi     @c2a4
        eor     $b4
        sbc     $b6
        clc
        adc     $b0
@c2a4:
        sta     wOamBuf+$14,y
        lda     a:$0006,x
        eor     $b2
        sta     wOamBuf+$16,y
@c2af:
        rts

; ------------------------------------------------------------------------------

; $85C2B0-$85DE6B (7100 bytes)

D_85C2B0:
        .incbin "assets/data/bank_85/85c2b0.bin", $0000, $0008
D_85C2B8:
        .incbin "assets/data/bank_85/85c2b0.bin", $0008, $0008
D_85C2C0:
        .incbin "assets/data/bank_85/85c2b0.bin", $0010, $0008
D_85C2C8:
        .incbin "assets/data/bank_85/85c2b0.bin", $0018, $051a
D_85C7E2:
        .incbin "assets/data/bank_85/85c2b0.bin", $0532, $15c2
; per opponent 1-10: addresses of its two frame tables (body, second layer)
D_85DDA4:
        .incbin "assets/data/bank_85/85c2b0.bin", $1af4, $0002
D_85DDA6:
        .incbin "assets/data/bank_85/85c2b0.bin", $1af6, $0026
D_85DDCC:
        .incbin "assets/data/bank_85/85c2b0.bin", $1b1c, $0002
D_85DDCE:
        .incbin "assets/data/bank_85/85c2b0.bin", $1b1e, $0002
D_85DDD0:
        .incbin "assets/data/bank_85/85c2b0.bin", $1b20, $004c
D_85DE1C:
        .incbin "assets/data/bank_85/85c2b0.bin", $1b6c, $0004
D_85DE20:
        .incbin "assets/data/bank_85/85c2b0.bin", $1b70
