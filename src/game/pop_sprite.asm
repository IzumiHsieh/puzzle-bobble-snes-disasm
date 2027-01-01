; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: pop_sprite.asm                                                       |
; |                                                                            |
; | description: ball pop animation sprites                                    |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; [ InitPops ]  $80E058
; empties the list of the 16 popping bubbles: $7f:d800 timer (0 = free), $7f:d900 tiles,
; $7f:da00 x, $7f:db00 y

InitPops:
        php
        phb
        longai
        lda     wTwoBoards
        bne     @ifTwoBoardsNonZero
        ldx     #$01d2
        stx     wPopOam
        ldx     #$031e
        stx     wPopOamHi
        ldx     #$001e
        stx     wPopLast
        bra     @join
@ifTwoBoardsNonZero:
        ldx     #$0112
        stx     wPopOam
        ldx     #$0312
        stx     wPopOamHi
        ldx     #$001e
        stx     wPopLast
@join:
        shorta
        lda     #$7f
        pha
        plb
        longa
@countLoop:
        stz     .loword(wPopTimer),x
        dex
        dex
        bpl     @countLoop
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ SpawnPop ]  $80E099
; bubble $b4 pops at position $b0, $b2 of the board picture

SpawnPop:
        phx
        phy
        php
        phb
        longi
        ldy     wPopLast
        shorta
        lda     #$7f
        pha
        plb
        longa
@countLoop:
        lda     .loword(wPopTimer),y
        beq     @ifVard800Zero
        dey
        dey
        bpl     @countLoop
@return:
        plb
        plp
        ply
        plx
        rtl
@ifVard800Zero:
        inc     a
        sta     .loword(wPopTimer),y
        lda     f:wTwoBoards
        asl     a
        ora     f:wPlayer
        tax
        lda     f:PopScreenX,x
        clc
        adc     $b0
        sta     .loword(wPopX),y
        lda     #$001f
        clc
        adc     $b2
        xba
        sta     .loword(wPopY),y
        lda     $b4
        dec     a
        asl     a
        tax
        lda     f:PopTiles,x
        sta     .loword(wPopTile),y
        bra     @return

; ------------------------------------------------------------------------------

; [ UpdatePops ]  $80E0E8
; counts the timers. a pop is shown for 16 frames

UpdatePops:
        php
        phb
        longi
        ldy     wPopLast
        shorta
        lda     #$7f
        pha
        plb
        longa
@countLoop:
        lda     .loword(wPopTimer),y
        beq     @skipIfVard800Zero
        inc     a
        cmp     #$0012
        bcc     @skipIfCountBelow18
        lda     #$0000
@skipIfCountBelow18:
        sta     .loword(wPopTimer),y
@skipIfVard800Zero:
        dey
        dey
        bpl     @countLoop
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ DrawPops ]  $80E10F
; draws the popping bubbles, one sprite at first and then four. wAltSprites is always set
; during a game, so only the routine in sprite_alt.asm is used

DrawPops:
        php
        phb
        phk
        plb
        longai
        lda     wAltSprites
        beq     @ifVar0a02Zero
        plb
        plp
        jml     DrawPopsAlt
@ifVar0a02Zero:
        lda     wPopOamHi
        sta     $b8
        lda     wPopOam
        sta     $c0
        inc     a
        inc     a
        sta     $c4
        inc     a
        inc     a
        sta     $c8
        inc     a
        inc     a
        sta     $cc
        inc     a
        inc     a
        sta     $d0
        inc     a
        inc     a
        sta     $d4
        inc     a
        inc     a
        sta     $d8
        inc     a
        inc     a
        sta     $dc
        ldx     wPopLast
        txa
        pha
        asl     a
        asl     a
        asl     a
        tay
        pla
        lsr     a
        sta     $be
@loop:
        lda     wPopTimer,x
        bne     @ifVar7fd800NonZero
        jmp     @skipIfVar7fd800Zero
@ifVar7fd800NonZero:
        dec     a
        dec     a
        lsr     a
        and     #$0006
        asl     a
        asl     a
        sta     $b0
        lda     wPopTile,x
        and     #$fffe
        sta     $b2
        lda     wPopTile,x
        and     #$0001
        xba
        lsr     a
        lsr     a
        lsr     a
        phx
        ora     $b0
        tax
        lda     .loword(PopFrames),x
        adc     $b2
        sta     ($c4),y
        lda     .loword(PopFrames+2),x
        adc     $b2
        sta     ($cc),y
        lda     .loword(PopFrames+4),x
        adc     $b2
        sta     ($d4),y
        lda     .loword(PopFrames+6),x
        adc     $b2
        sta     ($dc),y
        plx
        lda     wPopY,x
        and     #$ff00
        ora     wPopX,x
        sta     $b2
        phx
        lda     wPopTimer,x
        dec     a
        dec     a
        and     #$000c
        beq     @ifCountNoBits000C
        ldx     $b0
        clc
        lda     .loword(PopPositions),x
        adc     $b2
        sta     ($c0),y
        clc
        lda     .loword(PopPositions+2),x
        adc     $b2
        sta     ($c8),y
        clc
        lda     .loword(PopPositions+4),x
        adc     $b2
        sta     ($d0),y
        clc
        lda     .loword(PopPositions+6),x
        adc     $b2
        sta     ($d8),y
        bra     @join
@ifCountNoBits000C:
        ldx     $b0
        clc
        lda     .loword(PopPositions),x
        adc     $b2
        sta     ($c0),y
        lda     #$e000
        sta     ($c8),y
        sta     ($d0),y
        sta     ($d8),y
@join:
        plx
        shorta
        lda     wPopTimer,x
        sec
        sbc     #$0e
        and     #$0c
        beq     @ifVar7fd800NoBits0C
        lda     #$aa
        bra     @join2
@ifVar7fd800NoBits0C:
        lda     #$82
@join2:
        phy
        ldy     $be
        sta     ($b8),y
        dey
        sty     $be
        ply
        longa
        tya
        sec
        sbc     #$0010
        tay
        bmi     @return
@skipIfVar7fd800Zero:
        dex
        dex
        bmi     @loop2
        jmp     @loop
@loop2:
        lda     #$e000
        sta     ($c0),y
        sta     ($c8),y
        sta     ($d0),y
        sta     ($d8),y
        tya
        sec
        sbc     #$0010
        tay
        bpl     @loop2
@return:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; $80E22F-$80E23E (16 bytes)

CharSlotTbl:
        .incbin "assets/data/bank_80/80e22f.bin", $0000, $0008
CharHideSlotTbl:
        .incbin "assets/data/bank_80/80e22f.bin", $0008
