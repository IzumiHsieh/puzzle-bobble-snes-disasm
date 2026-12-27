; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: tile_draw.asm                                                        |
; |                                                                            |
; | description: masked ball tile drawing, one unrolled loop per tile phase    |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; $8088A1: pointer table (Tbl88A1_0-3), decoded from the ROM by "make rip"

Tbl88A1:
.include "assets/ptr/tbl88a1.inc"

; ------------------------------------------------------------------------------

; [ Tbl88A1_0 ]  $8088A9

Tbl88A1_0:
.a16
.i16
        tyx
        jsr     L_8088B0
        jsr     L_8088B0

; ------------------------------------------------------------------------------

; [ L_8088B0 ]  $8088B0

L_8088B0:
        lda     $7fd000,x
        sta     $c0
        lda     $7fd080,x
        sta     $c4
        inx
        inx
        ldy     #$0000
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     $c8
        clc
        adc     #$0040
        sta     $c8
        lda     $cc
        clc
        adc     #$0040
        sta     $cc
        lda     $7fd000,x
        sta     $c0
        lda     $7fd080,x
        sta     $c4
        inx
        inx
        ldy     #$0000
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     $c8
        clc
        adc     #$0040
        sta     $c8
        lda     $cc
        clc
        adc     #$0040
        sta     $cc
        lda     $7fd000,x
        sta     $c0
        lda     $7fd080,x
        sta     $c4
        inx
        inx
        ldy     #$0000
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        rts

; ------------------------------------------------------------------------------

; [ Tbl88A1_1 ]  $808CC4

Tbl88A1_1:
        tyx
        lda     $c8
        clc
        adc     #$fffc
        sta     $c8
        lda     $cc
        clc
        adc     #$fffc
        sta     $cc
        jsr     L_808CDB
        jsr     L_808CDB

; ------------------------------------------------------------------------------

; [ L_808CDB ]  $808CDB

L_808CDB:
        lda     $7fd000,x
        sta     $c0
        lda     $7fd080,x
        sta     $c4
        inx
        inx
        ldy     #$0000
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     $c8
        clc
        adc     #$0010
        sta     $c8
        lda     $cc
        clc
        adc     #$0010
        sta     $cc
        lda     $7fd000,x
        sta     $c0
        lda     $7fd080,x
        sta     $c4
        inx
        inx
        ldy     #$0000
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     $c8
        clc
        adc     #$0030
        sta     $c8
        lda     $cc
        clc
        adc     #$0030
        sta     $cc
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     $c8
        clc
        adc     #$ffd0
        sta     $c8
        lda     $cc
        clc
        adc     #$ffd0
        sta     $cc
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     $c8
        clc
        adc     #$0030
        sta     $c8
        lda     $cc
        clc
        adc     #$0030
        sta     $cc
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     $c8
        clc
        adc     #$ffd0
        sta     $c8
        lda     $cc
        clc
        adc     #$ffd0
        sta     $cc
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     $c8
        clc
        adc     #$0030
        sta     $c8
        lda     $cc
        clc
        adc     #$0030
        sta     $cc
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     $c8
        clc
        adc     #$ffd0
        sta     $c8
        lda     $cc
        clc
        adc     #$ffd0
        sta     $cc
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     $c8
        clc
        adc     #$0030
        sta     $c8
        lda     $cc
        clc
        adc     #$0030
        sta     $cc
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     $c8
        clc
        adc     #$0010
        sta     $c8
        lda     $cc
        clc
        adc     #$0010
        sta     $cc
        lda     $7fd000,x
        sta     $c0
        lda     $7fd080,x
        sta     $c4
        inx
        inx
        ldy     #$0000
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     $c8
        clc
        adc     #$0030
        sta     $c8
        lda     $cc
        clc
        adc     #$0030
        sta     $cc
        rts

; ------------------------------------------------------------------------------

; [ Tbl88A1_2 ]  $80916F

Tbl88A1_2:
        tyx
        lda     $c8
        clc
        adc     #$fff8
        sta     $c8
        lda     $cc
        clc
        adc     #$fff8
        sta     $cc
        jsr     L_809186
        jsr     L_809186

; ------------------------------------------------------------------------------

; [ L_809186 ]  $809186

L_809186:
        lda     $7fd000,x
        sta     $c0
        lda     $7fd080,x
        sta     $c4
        inx
        inx
        ldy     #$0000
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     $c8
        clc
        adc     #$0010
        sta     $c8
        lda     $cc
        clc
        adc     #$0010
        sta     $cc
        lda     $7fd000,x
        sta     $c0
        lda     $7fd080,x
        sta     $c4
        inx
        inx
        ldy     #$0000
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     $c8
        clc
        adc     #$0030
        sta     $c8
        lda     $cc
        clc
        adc     #$0030
        sta     $cc
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     $c8
        clc
        adc     #$ffd0
        sta     $c8
        lda     $cc
        clc
        adc     #$ffd0
        sta     $cc
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     $c8
        clc
        adc     #$0030
        sta     $c8
        lda     $cc
        clc
        adc     #$0030
        sta     $cc
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     $c8
        clc
        adc     #$ffd0
        sta     $c8
        lda     $cc
        clc
        adc     #$ffd0
        sta     $cc
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     $c8
        clc
        adc     #$0030
        sta     $c8
        lda     $cc
        clc
        adc     #$0030
        sta     $cc
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     $c8
        clc
        adc     #$ffd0
        sta     $c8
        lda     $cc
        clc
        adc     #$ffd0
        sta     $cc
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     $c8
        clc
        adc     #$0030
        sta     $c8
        lda     $cc
        clc
        adc     #$0030
        sta     $cc
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     $c8
        clc
        adc     #$0010
        sta     $c8
        lda     $cc
        clc
        adc     #$0010
        sta     $cc
        lda     $7fd000,x
        sta     $c0
        lda     $7fd080,x
        sta     $c4
        inx
        inx
        ldy     #$0000
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     $c8
        clc
        adc     #$0030
        sta     $c8
        lda     $cc
        clc
        adc     #$0030
        sta     $cc
        rts

; ------------------------------------------------------------------------------

; [ Tbl88A1_3 ]  $80961A

Tbl88A1_3:
        tyx
        lda     $c8
        clc
        adc     #$fff4
        sta     $c8
        lda     $cc
        clc
        adc     #$fff4
        sta     $cc
        jsr     L_809631
        jsr     L_809631

; ------------------------------------------------------------------------------

; [ L_809631 ]  $809631

L_809631:
        lda     $7fd000,x
        sta     $c0
        lda     $7fd080,x
        sta     $c4
        inx
        inx
        ldy     #$0000
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     $c8
        clc
        adc     #$0010
        sta     $c8
        lda     $cc
        clc
        adc     #$0010
        sta     $cc
        lda     $7fd000,x
        sta     $c0
        lda     $7fd080,x
        sta     $c4
        inx
        inx
        ldy     #$0000
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     $c8
        clc
        adc     #$0030
        sta     $c8
        lda     $cc
        clc
        adc     #$0030
        sta     $cc
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     $c8
        clc
        adc     #$ffd0
        sta     $c8
        lda     $cc
        clc
        adc     #$ffd0
        sta     $cc
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     $c8
        clc
        adc     #$0030
        sta     $c8
        lda     $cc
        clc
        adc     #$0030
        sta     $cc
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     $c8
        clc
        adc     #$ffd0
        sta     $c8
        lda     $cc
        clc
        adc     #$ffd0
        sta     $cc
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     $c8
        clc
        adc     #$0030
        sta     $c8
        lda     $cc
        clc
        adc     #$0030
        sta     $cc
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     $c8
        clc
        adc     #$ffd0
        sta     $c8
        lda     $cc
        clc
        adc     #$ffd0
        sta     $cc
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     $c8
        clc
        adc     #$0030
        sta     $c8
        lda     $cc
        clc
        adc     #$0030
        sta     $cc
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     $c8
        clc
        adc     #$0010
        sta     $c8
        lda     $cc
        clc
        adc     #$0010
        sta     $cc
        lda     $7fd000,x
        sta     $c0
        lda     $7fd080,x
        sta     $c4
        inx
        inx
        ldy     #$0000
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        and     [$c8],y
        ora     [$cc],y
        sta     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     ($c0),y
        sta     ($c4),y
        iny
        iny
        lda     $c8
        clc
        adc     #$0030
        sta     $c8
        lda     $cc
        clc
        adc     #$0030
        sta     $cc
        rts
