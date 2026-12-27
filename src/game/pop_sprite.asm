; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: pop_sprite.asm                                                       |
; |                                                                            |
; | description: ball pop animation sprites                                    |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; [ L_80E058 ]  $80E058

L_80E058:
        php
        phb
        longai
        lda     wTwoBoards
        bne     @e075
        ldx     #$01d2
        stx     $099c
        ldx     #$031e
        stx     $099e
        ldx     #$001e
        stx     $09a0
        bra     @e087
@e075:
        ldx     #$0112
        stx     $099c
        ldx     #$0312
        stx     $099e
        ldx     #$001e
        stx     $09a0
@e087:
        shorta
        lda     #$7f
        pha
        plb
        longa
@e08f:
        stz     $d800,x
        dex
        dex
        bpl     @e08f
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_80E099 ]  $80E099

L_80E099:
        phx
        phy
        php
        phb
        longi
        ldy     $09a0
        shorta
        lda     #$7f
        pha
        plb
        longa
@e0aa:
        lda     $d800,y
        beq     @e0b8
        dey
        dey
        bpl     @e0aa
@e0b3:
        plb
        plp
        ply
        plx
        rtl
@e0b8:
        inc     a
        sta     $d800,y
        lda     f:wTwoBoards
        asl     a
        ora     f:wPlayer
        tax
        lda     f:D_80DFD0,x
        clc
        adc     $b0
        sta     $da00,y
        lda     #$001f
        clc
        adc     $b2
        xba
        sta     $db00,y
        lda     $b4
        dec     a
        asl     a
        tax
        lda     f:D_80DFB8,x
        sta     $d900,y
        bra     @e0b3

; ------------------------------------------------------------------------------

; [ L_80E0E8 ]  $80E0E8

L_80E0E8:
        php
        phb
        longi
        ldy     $09a0
        shorta
        lda     #$7f
        pha
        plb
        longa
@e0f7:
        lda     $d800,y
        beq     @e108
        inc     a
        cmp     #$0012
        bcc     @e105
        lda     #$0000
@e105:
        sta     $d800,y
@e108:
        dey
        dey
        bpl     @e0f7
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_80E10F ]  $80E10F

L_80E10F:
        php
        phb
        phk
        plb
        longai
        lda     $0a02
        beq     @e120
        plb
        plp
        jml     L_85E0CE
@e120:
        lda     $099e
        sta     $b8
        lda     $099c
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
        ldx     $09a0
        txa
        pha
        asl     a
        asl     a
        asl     a
        tay
        pla
        lsr     a
        sta     $be
@e153:
        lda     $7fd800,x
        bne     @e15c
        jmp     @e212
@e15c:
        dec     a
        dec     a
        lsr     a
        and     #$0006
        asl     a
        asl     a
        sta     $b0
        lda     $7fd900,x
        and     #$fffe
        sta     $b2
        lda     $7fd900,x
        and     #$0001
        xba
        lsr     a
        lsr     a
        lsr     a
        phx
        ora     $b0
        tax
        lda     .loword(D_80E018),x
        adc     $b2
        sta     ($c4),y
        lda     .loword(D_80E01A),x
        adc     $b2
        sta     ($cc),y
        lda     .loword(D_80E01C),x
        adc     $b2
        sta     ($d4),y
        lda     .loword(D_80E01E),x
        adc     $b2
        sta     ($dc),y
        plx
        lda     $7fdb00,x
        and     #$ff00
        ora     $7fda00,x
        sta     $b2
        phx
        lda     $7fd800,x
        dec     a
        dec     a
        and     #$000c
        beq     @e1d8
        ldx     $b0
        clc
        lda     .loword(D_80DFD8),x
        adc     $b2
        sta     ($c0),y
        clc
        lda     .loword(D_80DFDA),x
        adc     $b2
        sta     ($c8),y
        clc
        lda     .loword(D_80DFDC),x
        adc     $b2
        sta     ($d0),y
        clc
        lda     .loword(D_80DFDE),x
        adc     $b2
        sta     ($d8),y
        bra     @e1eb
@e1d8:
        ldx     $b0
        clc
        lda     .loword(D_80DFD8),x
        adc     $b2
        sta     ($c0),y
        lda     #$e000
        sta     ($c8),y
        sta     ($d0),y
        sta     ($d8),y
@e1eb:
        plx
        shorta
        lda     $7fd800,x
        sec
        sbc     #$0e
        and     #$0c
        beq     @e1fd
        lda     #$aa
        bra     @e1ff
@e1fd:
        lda     #$82
@e1ff:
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
        bmi     @e22c
@e212:
        dex
        dex
        bmi     @e219
        jmp     @e153
@e219:
        lda     #$e000
        sta     ($c0),y
        sta     ($c8),y
        sta     ($d0),y
        sta     ($d8),y
        tya
        sec
        sbc     #$0010
        tay
        bpl     @e219
@e22c:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; $80E22F-$80E23E (16 bytes)

CharSlotTbl:
        .incbin "assets/data/bank_80/80e22f.bin", $0000, $0008
CharHideSlotTbl:
        .incbin "assets/data/bank_80/80e22f.bin", $0008
