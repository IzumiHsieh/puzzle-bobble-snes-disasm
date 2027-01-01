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
        beq     @notBoss
        lda     #$007f
        ldy     wPlayer
        sta     wColorMask,y
        bra     @countColors
@notBoss:
        ldy     wPlayer
        lda     wColorMask,y
        and     #$00ff
        bne     @countColors
        lda     #$00ff
        sta     wColorMask,y
        ldy     #$0008
        bra     @divide
@countColors:
        ldx     #$0008
        ldy     #$0000
@countBitLoop:
        lsr     a
        bcc     @nextBit
        iny
@nextBit:
        dex
        bne     @countBitLoop
@divide:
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
        bcc     @color1
        cpy     $b0
        beq     @picked
        iny
@color1:
        dex
        lsr     a
        bcc     @color2
        cpy     $b0
        beq     @picked
        iny
@color2:
        dex
        lsr     a
        bcc     @color3
        cpy     $b0
        beq     @picked
        iny
@color3:
        dex
        lsr     a
        bcc     @color4
        cpy     $b0
        beq     @picked
        iny
@color4:
        dex
        lsr     a
        bcc     @color5
        cpy     $b0
        beq     @picked
        iny
@color5:
        dex
        lsr     a
        bcc     @color6
        cpy     $b0
        beq     @picked
        iny
@color6:
        dex
        lsr     a
        bcc     @color7
        cpy     $b0
        beq     @picked
        iny
@color7:
        dex
@picked:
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
        beq     @onePlayer
        lda     wCpuLevel
        ora     wCpuLevel+2
        beq     @rollWithMask
        tay
        dey
        lda     .loword(CpuColorMasks),y
        and     #$00ff
        sta     $b0
        bra     @rollWithMask
@onePlayer:
        lda     wBossFlag
        beq     @rollWithMask
        lda     #$007f                  ; mask: $7F if $0AAA, else $FF (all 8 colors, board ignored)
        sta     $b0
@rollWithMask:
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

; colors that can come against computer opponent 1 to 10, one byte each
CpuColorMasks:
        .incbin "assets/data/bank_80/80dcd8.bin", $0000, $000a
BallScreenX:
        .incbin "assets/data/bank_80/80dcd8.bin", $000a
