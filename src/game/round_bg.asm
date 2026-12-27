; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: round_bg.asm                                                         |
; |                                                                            |
; | description: round background and border tilemaps                          |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; $80C539-$80C99E (1126 bytes)

D_80C539:
        .incbin "assets/data/bank_80/80c539.bin", $0000, $0008
; one word per block of rounds: background number + 1
; blocks: rounds 1-8, then seven rounds each (9-15, 16-22, ... 93-99)
D_80C541:
        .incbin "assets/data/bank_80/80c539.bin", $0008, $001e
D_80C55F:
        .incbin "assets/data/bank_80/80c539.bin", $0026, $0002
D_80C561:
        .incbin "assets/data/bank_80/80c539.bin", $0028, $005e
D_80C5BF:
        .incbin "assets/data/bank_80/80c539.bin", $0086, $0002
D_80C5C1:
        .incbin "assets/data/bank_80/80c539.bin", $0088, $005e
D_80C61F:
        .incbin "assets/data/bank_80/80c539.bin", $00e6, $0002
D_80C621:
        .incbin "assets/data/bank_80/80c539.bin", $00e8, $005e
D_80C67F:
        .incbin "assets/data/bank_80/80c539.bin", $0146, $0002
D_80C681:
        .incbin "assets/data/bank_80/80c539.bin", $0148, $005e
D_80C6DF:
        .incbin "assets/data/bank_80/80c539.bin", $01a6, $0002
D_80C6E1:
        .incbin "assets/data/bank_80/80c539.bin", $01a8, $005e
D_80C73F:
        .incbin "assets/data/bank_80/80c539.bin", $0206, $0002
D_80C741:
        .incbin "assets/data/bank_80/80c539.bin", $0208, $005e
D_80C79F:
        .incbin "assets/data/bank_80/80c539.bin", $0266, $0002
D_80C7A1:
        .incbin "assets/data/bank_80/80c539.bin", $0268, $005e
D_80C7FF:
        .incbin "assets/data/bank_80/80c539.bin", $02c6, $0002
D_80C801:
        .incbin "assets/data/bank_80/80c539.bin", $02c8, $005e
D_80C85F:
        .incbin "assets/data/bank_80/80c539.bin", $0326, $0002
D_80C861:
        .incbin "assets/data/bank_80/80c539.bin", $0328, $005e
D_80C8BF:
        .incbin "assets/data/bank_80/80c539.bin", $0386, $0002
D_80C8C1:
        .incbin "assets/data/bank_80/80c539.bin", $0388, $005e
D_80C91F:
        .incbin "assets/data/bank_80/80c539.bin", $03e6, $0002
D_80C921:
        .incbin "assets/data/bank_80/80c539.bin", $03e8, $005e
; one word per background. bits 0-1 = wBackgroundStyle
; style 1: rounds 16-22 and 93-99. style 2: rounds 51-57. others: 0
D_80C97F:
        .incbin "assets/data/bank_80/80c539.bin", $0446

; ------------------------------------------------------------------------------

; [ L_80C99F ]  $80C99F

L_80C99F:
        php
        phb
        phk
        plb
        longai
        lda     #$0000
        sta     wBgAnimStep
        sta     wBgAnimAccum
        sta     wBgAnimCount
        stz     wClearWait
        lda     wTwoBoards
        beq     @c9cb
        lda     wCpuLevel
        ora     wCpuLevel+2
        beq     @c9c7
        lda     #$0001
@c9c7:
        inc     a
        jmp     @c9f5
@c9cb:
        lda     wSurvival
        beq     @c9d6
        lda     #$000f
        jmp     @c9f5
@c9d6:
        ldy     wPlayer
        lda     wRound,y
        ldy     #$0000
        dec     a
        sec
        sbc     #$0008
        bcc     @c9ee
        iny
@c9e7:
        iny
        sbc     #$0007
        bcs     @c9e7
        dey
@c9ee:
        tya
        asl     a
        tay
        lda     .loword(D_80C541),y
        dec     a
@c9f5:
        sta     $b0
        lda     wTwoBoards
        lsr     a
        adc     $b0
        adc     $b0
        tay
        lda     .loword(D_80C97F),y
        pha
        and     #$0003
        sta     wBackgroundStyle
        pla
        and     #$0010
        xba
        asl     a
        asl     a
        sta     $08d8
        lda     $b0
        asl     a
        adc     $b0
        asl     a
        sta     $b0
        lda     wTwoBoards
        lsr     a
        ora     wTwoBoards
        adc     $b0
        tay
        phy
        phy
        lda     .loword(D_80C55F),y
        sta     $c0
        lda     .loword(D_80C561),y
        sta     $c2
        lda     .loword(D_80C73F),y
        sta     $c4
        lda     .loword(D_80C741),y
        sta     $c6
        lda     .loword(D_80C85F),y
        sta     $c8
        lda     .loword(D_80C861),y
        sta     $ca
        lda     .loword(D_80C67F),y
        sta     $cc
        lda     .loword(D_80C681),y
        sta     $ce
        jsr     L_80CAB6
        ply
        lda     .loword(D_80C5BF),y
        sta     $c0
        lda     .loword(D_80C5C1),y
        sta     $c2
        lda     .loword(D_80C79F),y
        sta     $c4
        lda     .loword(D_80C7A1),y
        sta     $c6
        lda     .loword(D_80C8BF),y
        sta     $c8
        lda     .loword(D_80C8C1),y
        sta     $ca
        jsr     L_80CCC5
        ply
        lda     .loword(D_80C61F),y
        sta     $c0
        lda     .loword(D_80C621),y
        sta     $c2
        lda     .loword(D_80C7FF),y
        sta     $c4
        lda     .loword(D_80C801),y
        sta     $c6
        lda     .loword(D_80C91F),y
        sta     $c8
        lda     .loword(D_80C921),y
        sta     $ca
        jsl     L_80EE70
        lda     .loword(D_80C6DF),y
        sta     $08da
        lda     .loword(D_80C6E1),y
        sta     $08dc
        stz     $08de
        stz     $08e0
        stz     wCeilingRow
        stz     wCeilingRow+2
        jsr     L_80CD28
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_80CAB6 ]  $80CAB6

L_80CAB6:
        php
        phb
        longa
        lda     wTwoBoards
        beq     @cac2
        jmp     @cb52
@cac2:
        shorta
        lda     #$80
        sta     hVMAIN
        lda     #$83
        pha
        plb
        longai
        ldx     #$89a2
        ldy     #$0330
        lda     #$0040
        jsr     L_80CC0B
        shorta
        lda     #$82
        pha
        plb
        longa
        ldx     #$d3df
        ldy     #$01a0
        lda     #$0e60
        jsr     L_80CC1A
        shorta
        lda     #$82
        pha
        plb
        longa
        ldx     #$8bb5
        ldy     #$0260
        lda     #$0380
        jsr     L_80CC1A
        shorta
        lda     $c2
        pha
        plb
        longa
        ldx     $c0
        ldy     #$0500
        lda     #$0960
        jsr     L_80CC1A
        shorta
        lda     $c6
        pha
        plb
        longa
        ldx     $c4
        ldy     #$0140
        lda     #$1000
        jsr     L_80CC1A
        shorta
        lda     $ca
        pha
        plb
        longa
        ldx     $c8
        ldy     #$0380
        lda     #$05e0
        jsr     L_80CC1A
        shorta
        lda     $ce
        pha
        plb
        longa
        ldx     $cc
        ldy     #$0180
        lda     #$1140
        jsr     L_80CC1A
        plb
        plp
        rts
@cb52:
        shorta
        lda     #$80
        sta     hVMAIN
        lda     #$83
        pha
        plb
        longai
        ldx     #$89a2
        ldy     #$0330
        lda     #$0040
        jsr     L_80CC0B
        shorta
        lda     #$82
        pha
        plb
        longa
        ldx     #$d3df
        ldy     #$0180
        lda     #$0c00
        jsr     L_80CC1A
        shorta
        lda     #$82
        pha
        plb
        longa
        ldx     #$fe7c
        ldy     #$0040
        lda     #$0ca0
        jsr     L_80CC1A
        shorta
        lda     #$83
        pha
        plb
        longa
        ldx     #$eae2
        ldy     #$0080
        lda     #$0e40
        jsr     L_80CC1A
        shorta
        lda     #$82
        pha
        plb
        longa
        ldx     #$8bb5
        ldy     #$0258
        lda     #$0380
        jsr     L_80CC1A
        shorta
        lda     $c2
        pha
        plb
        longa
        ldx     $c0
        ldy     #$0380
        lda     #$0880
        jsr     L_80CC1A
        shorta
        lda     $c6
        pha
        plb
        longa
        ldx     $c4
        ldy     #$00c0
        lda     #$0d80
        jsr     L_80CC1A
        shorta
        lda     $ca
        pha
        plb
        longa
        ldx     $c8
        ldy     #$02a0
        lda     #$05e0
        jsr     L_80CC1A
        shorta
        lda     #$83
        pha
        plb
        longa
        ldx     #$8000
        ldy     #$0140
        lda     #$0ec0
        jsr     L_80CC81
        plb
        plp
        rts

; ------------------------------------------------------------------------------

; [ L_80CC0B ]  $80CC0B

L_80CC0B:
        sta     hVMADDL
@cc0e:
        lda     a:$0000,x
        sta     hVMDATAL
        inx
        inx
        dey
        bne     @cc0e
        rts

; ------------------------------------------------------------------------------

; [ L_80CC1A ]  $80CC1A

L_80CC1A:
        sta     hVMADDL
        pei     ($c0)
        pei     ($c2)
        pei     ($c4)
        pei     ($c6)
        pei     ($c8)
        pei     ($ca)
        pei     ($cc)
        pei     ($ce)
        phy
        shorta
        phb
        pla
        sta     $c2
        lda     #$7e
        sta     $c6
        longa
        stx     $c0
        lda     #$8000
        sta     $c4
        jsl     DecompressGfx
        longai
        pla
        asl     a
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
        longai
        pla
        sta     $ce
        pla
        sta     $cc
        pla
        sta     $ca
        pla
        sta     $c8
        pla
        sta     $c6
        pla
        sta     $c4
        pla
        sta     $c2
        pla
        sta     $c0
        rts

; ------------------------------------------------------------------------------

; [ L_80CC81 ]  $80CC81

L_80CC81:
        pei     ($c0)
        pei     ($c2)
        pei     ($c4)
        pei     ($c6)
        pei     ($c8)
        pei     ($ca)
        pei     ($cc)
        pei     ($ce)
        phy
        shorta
        phb
        pla
        sta     $c2
        lda     #$7f
        sta     $c6
        longa
        stx     $c0
        lda     #$f400
        sta     $c4
        jsl     DecompressGfx
        longai
        pla
        pla
        sta     $ce
        pla
        sta     $cc
        pla
        sta     $ca
        pla
        sta     $c8
        pla
        sta     $c6
        pla
        sta     $c4
        pla
        sta     $c2
        pla
        sta     $c0
        rts

; ------------------------------------------------------------------------------

; [ L_80CCC5 ]  $80CCC5

L_80CCC5:
        php
        phb
        shorta
        lda     $c6
        pha
        plb
        longai
        ldx     $c4
        ldy     #$0000
        lda     #$0030
        jsr     L_80CD17
        shorta
        lda     $c2
        pha
        plb
        longa
        ldx     $c0
        ldy     #$0040
        lda     #$0020
        jsr     L_80CD17
        shorta
        lda     $ca
        pha
        plb
        longa
        ldx     $c8
        ldy     #$0000
        lda     #$0020
        jsr     L_80CD17
        shorta
        lda     #$82
        pha
        plb
        longa
        ldx     #$9b63
        ldy     #$0038
        lda     #$0004
        jsr     L_80CD17
        plb
        plp
        rts

; ------------------------------------------------------------------------------

; [ L_80CD17 ]  $80CD17

L_80CD17:
        sta     $b0
@cd19:
        lda     a:$0000,x
        sta     wPalBuf,y
        inx
        inx
        iny
        iny
        dec     $b0
        bne     @cd19
        rts

; ------------------------------------------------------------------------------

; [ L_80CD28 ]  $80CD28

L_80CD28:
        php
        phb
        longa
        lda     wTwoBoards
        beq     @cd34
        jmp     @cda8
@cd34:
        shorta
        lda     #$80
        sta     hVMAIN
        lda     $c2
        pha
        plb
        longai
        ldx     $c0
        lda     #$0895
        sta     $b0
        ldy     #$0020
        lda     #$5c60
        jsr     L_80CEAC
        lda     $c0
        clc
        adc     #$0040
        tax
        ldy     #$0060
        lda     #$5fa0
        jsr     L_80CEAC
        lda     $c0
        clc
        adc     #$0100
        tay
        ldx     #$0040
        lda     #$00a0
        sta     $b2
        jsr     L_80CE1C
        shorta
        lda     $c6
        pha
        plb
        longa
        ldy     $c4
        ldx     #$0100
        lda     #$007f
        sta     $b0
        lda     #$0220
        sta     $b2
        jsr     L_80CE46
        shorta
        lda     $ca
        pha
        plb
        longa
        ldx     $c8
        lda     #$00bb
        sta     $b0
        ldy     #$0400
        lda     #$5800
        jsr     L_80CEAC
        plb
        plp
        rts
@cda8:
        shorta
        lda     #$80
        sta     hVMAIN
        lda     $c2
        pha
        plb
        longai
        ldx     $c0
        lda     #$0887
        sta     $b0
        ldy     #$0020
        lda     #$5c60
        jsr     L_80CEAC
        lda     $c0
        clc
        adc     #$0040
        tax
        ldy     #$0060
        lda     #$5fa0
        jsr     L_80CEAC
        lda     $c0
        clc
        adc     #$0100
        tay
        ldx     #$0040
        lda     #$00a0
        sta     $b2
        jsr     L_80CE1C
        shorta
        lda     $c6
        pha
        plb
        longa
        ldy     $c4
        ldx     #$0100
        lda     #$006b
        sta     $b0
        lda     #$0220
        sta     $b2
        jsr     L_80CE68
        shorta
        lda     $ca
        pha
        plb
        longa
        ldx     $c8
        lda     #$00bb
        sta     $b0
        ldy     #$0400
        lda     #$5800
        jsr     L_80CEAC
        plb
        plp
        rts

; ------------------------------------------------------------------------------

; [ L_80CE1C ]  $80CE1C

L_80CE1C:
        lda     a:$0000,y
        beq     @ce24
        clc
        adc     $b0
@ce24:
        sta     $7fb800,x
        inx
        inx
        iny
        iny
        dec     $b2
        bne     L_80CE1C
        rts

; ------------------------------------------------------------------------------

; $80CE31-$80CE45 (21 bytes)

D_80CE31:
        .incbin "assets/data/bank_80/80ce31.bin"

; ------------------------------------------------------------------------------

; [ L_80CE46 ]  $80CE46

L_80CE46:
.a16
        jsr     L_80CE92
        clc
@ce4a:
        lda     a:$0000,y
        beq     @ce51
        adc     $b0
@ce51:
        sta     $7fb012,x
        eor     $08d8
        sta     $7fb02c,x
        txa
        adc     #$0040
        tax
        iny
        iny
        dec     $b2
        bne     @ce4a
        rts

; ------------------------------------------------------------------------------

; [ L_80CE68 ]  $80CE68

L_80CE68:
        jsr     L_80CE92
        clc
@ce6c:
        lda     a:$0000,y
        beq     @ce73
        adc     $b0
@ce73:
        sta     $7fb002,x
        sta     $7fb022,x
        eor     $08d8
        sta     $7fb01c,x
        sta     $7fb03c,x
        txa
        adc     #$0040
        tax
        iny
        iny
        dec     $b2
        bne     @ce6c
        rts

; ------------------------------------------------------------------------------

; [ L_80CE92 ]  $80CE92

L_80CE92:
        phx
        pei     ($b2)
        lda     #$0000
@ce98:
        sta     $7fb000,x
        inx
        inx
        dec     $b2
        bne     @ce98
        pla
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     $b2
        plx
        rts

; ------------------------------------------------------------------------------

; [ L_80CEAC ]  $80CEAC

L_80CEAC:
        sta     hVMADDL
@ceaf:
        lda     a:$0000,x
        beq     @ceb7
        clc
        adc     $b0
@ceb7:
        sta     hVMDATAL
        inx
        inx
        dey
        bne     @ceaf
        rts
