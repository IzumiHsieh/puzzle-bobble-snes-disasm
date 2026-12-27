; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: roll_color.asm                                                       |
; |                                                                            |
; | description: RNG ball color selection                                      |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; [ RollColor ]  $80DBCF
; returns color 1-8 from RNG and mask $08AE; divisor is never 0

RollColor:
        phx
        phy
        php
        phb
        phk
        plb
        longai
        lda     wBossFlag
        beq     @dbe7
        lda     #$007f
        ldy     wPlayer
        sta     wColorMask,y
        bra     @dbfd
@dbe7:
        ldy     wPlayer
        lda     wColorMask,y
        and     #$00ff
        bne     @dbfd
        lda     #$00ff
        sta     wColorMask,y
        ldy     #$0008
        bra     @dc0a
@dbfd:
        ldx     #$0008
        ldy     #$0000
@dc03:
        lsr     a
        bcc     @dc07
        iny
@dc07:
        dex
        bne     @dc03
@dc0a:
        lda     wRngSeed                ; RNG bit mix
        lsr     a
        xba
        eor     wRngSeed
        lsr     a
        lsr     a
        sta     hWRDIVL
        tya
        shorta
        sta     hWRDIVB                 ; divisor = number of colors (1..8)
        longa
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        lda     hRDDIVL
        sta     $b0
        lda     hRDMPYL
        sta     $b0
        ldy     wPlayer
        lda     wColorMask,y
        ldy     #$0000
        ldx     #$0008
        lsr     a
        bcc     @dc44
        cpy     $b0
        beq     @dc7b
        iny
@dc44:
        dex
        lsr     a
        bcc     @dc4d
        cpy     $b0
        beq     @dc7b
        iny
@dc4d:
        dex
        lsr     a
        bcc     @dc56
        cpy     $b0
        beq     @dc7b
        iny
@dc56:
        dex
        lsr     a
        bcc     @dc5f
        cpy     $b0
        beq     @dc7b
        iny
@dc5f:
        dex
        lsr     a
        bcc     @dc68
        cpy     $b0
        beq     @dc7b
        iny
@dc68:
        dex
        lsr     a
        bcc     @dc71
        cpy     $b0
        beq     @dc7b
        iny
@dc71:
        dex
        lsr     a
        bcc     @dc7a
        cpy     $b0
        beq     @dc7b
        iny
@dc7a:
        dex
@dc7b:
        txa
        plb
        plp
        ply
        plx
        rtl

; ------------------------------------------------------------------------------

; [ RollColorFixedMask ]  $80DC81
; roll with a fixed mask, then restore

RollColorFixedMask:
        phx
        phy
        php
        phb
        phk
        plb
        longai
        pei     ($b0)
        lda     #$00ff
        sta     $b0
        lda     wTwoBoards
        beq     @dca9
        lda     wCpuLevel
        ora     wCpuLevel+2
        beq     @dcb3
        tay
        dey
        lda     .loword(D_80DCD8),y
        and     #$00ff
        sta     $b0
        bra     @dcb3
@dca9:
        lda     wBossFlag
        beq     @dcb3
        lda     #$007f                  ; mask: $7F if $0AAA, else $FF (all 8 colors, board ignored)
        sta     $b0
@dcb3:
        ldy     wPlayer
        lda     wColorMask,y
        pha
        lda     $b0
        sta     wColorMask,y
        jsl     RngNext                 ; advance RNG, then roll
        jsl     RollColor
        tax
        pla
        ldy     wPlayer
        sta     wColorMask,y
        txa
        plx
        stx     $b0
        plb
        plp
        ply
        plx
        rtl

; ------------------------------------------------------------------------------

; $80DCD8-$80DCE9 (18 bytes)

D_80DCD8:
        .incbin "assets/data/bank_80/80dcd8.bin", $0000, $000a
D_80DCE2:
        .incbin "assets/data/bank_80/80dcd8.bin", $000a
