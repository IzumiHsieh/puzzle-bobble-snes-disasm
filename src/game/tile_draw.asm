; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: tile_draw.asm                                                        |
; |                                                                            |
; | description: masked ball tile drawing, one unrolled loop per tile phase    |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; $8088A1: the four sub-tile phases of BlitBall (board_gfx.asm), indexed by
; (b2 & 6). Each entry shifts the mask ($c8) and source ($cc) pointers back by
; 0/-4/-8/-12 bytes for its phase, then runs that phase's unrolled masked blit
; twice. Decoded from the ROM by "make rip"

BallPhaseTbl:
.include "assets/ptr/tbl88a1.inc"

; ------------------------------------------------------------------------------

; [ BallPhase0 ]  $8088A9
; phase 0: no pointer shift; blit via BallPhase0Blit (twice)

BallPhase0:
.a16
.i16
        tyx
        jsr     BallPhase0Blit
        jsr     BallPhase0Blit

; ------------------------------------------------------------------------------

; [ BallPhase0Blit ]  $8088B0
; Unrolled masked blit for phase 0. Reads a destination tile-pointer pair
; ($7fd000,x and $7fd080,x), then for each word of the tile does
; dest AND mask ([$c8]) OR source ([$cc]) and writes it to both buffers
; ($c0 and $c4). BallPhase1Blit..3Blit are the same for the other phases.

BallPhase0Blit:
        lda     wCellTilePicture,x
        sta     $c0
        lda     wCellTileCopy,x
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
        lda     wCellTilePicture,x
        sta     $c0
        lda     wCellTileCopy,x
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
        lda     wCellTilePicture,x
        sta     $c0
        lda     wCellTileCopy,x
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

; [ BallPhase1 ]  $808CC4
; phase 1: mask/source back 4 bytes; blit via BallPhase1Blit (twice)

BallPhase1:
        tyx
        lda     $c8
        clc
        adc     #$fffc
        sta     $c8
        lda     $cc
        clc
        adc     #$fffc
        sta     $cc
        jsr     BallPhase1Blit
        jsr     BallPhase1Blit

; ------------------------------------------------------------------------------

; [ BallPhase1Blit ]  $808CDB
; phase-1 unrolled masked blit (see BallPhase0Blit)

BallPhase1Blit:
        lda     wCellTilePicture,x
        sta     $c0
        lda     wCellTileCopy,x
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
        lda     wCellTilePicture,x
        sta     $c0
        lda     wCellTileCopy,x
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
        lda     wCellTilePicture,x
        sta     $c0
        lda     wCellTileCopy,x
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

; [ BallPhase2 ]  $80916F
; phase 2: mask/source back 8 bytes; blit via BallPhase2Blit (twice)

BallPhase2:
        tyx
        lda     $c8
        clc
        adc     #$fff8
        sta     $c8
        lda     $cc
        clc
        adc     #$fff8
        sta     $cc
        jsr     BallPhase2Blit
        jsr     BallPhase2Blit

; ------------------------------------------------------------------------------

; [ BallPhase2Blit ]  $809186
; phase-2 unrolled masked blit (see BallPhase0Blit)

BallPhase2Blit:
        lda     wCellTilePicture,x
        sta     $c0
        lda     wCellTileCopy,x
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
        lda     wCellTilePicture,x
        sta     $c0
        lda     wCellTileCopy,x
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
        lda     wCellTilePicture,x
        sta     $c0
        lda     wCellTileCopy,x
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

; [ BallPhase3 ]  $80961A
; phase 3: mask/source back 12 bytes; blit via BallPhase3Blit (twice)

BallPhase3:
        tyx
        lda     $c8
        clc
        adc     #$fff4
        sta     $c8
        lda     $cc
        clc
        adc     #$fff4
        sta     $cc
        jsr     BallPhase3Blit
        jsr     BallPhase3Blit

; ------------------------------------------------------------------------------

; [ BallPhase3Blit ]  $809631
; phase-3 unrolled masked blit (see BallPhase0Blit)

BallPhase3Blit:
        lda     wCellTilePicture,x
        sta     $c0
        lda     wCellTileCopy,x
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
        lda     wCellTilePicture,x
        sta     $c0
        lda     wCellTileCopy,x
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
        lda     wCellTilePicture,x
        sta     $c0
        lda     wCellTileCopy,x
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
