; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: launcher_gfx.asm                                                     |
; |                                                                            |
; | description: launcher arrow frame selection                                |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; $80ABC9-$80ABDC (20 bytes)

; offset in wOamBuf and position on the screen, each: one board (player 1, 2), two boards.
; then the tile attributes of player 1 and 2
ArrowOamOffsets:
        .incbin "assets/data/bank_80/80abc9.bin", $0000, $0008
ArrowScreenPos:
        .incbin "assets/data/bank_80/80abc9.bin", $0008, $0008
ArrowAttr:
        .incbin "assets/data/bank_80/80abc9.bin", $0010

; ------------------------------------------------------------------------------

; [ DrawArrow ]  $80ABDD

; aim arrow: picks the frame for wAimAngle and builds its sprites
DrawArrow:
        php
        phb
        phk
        plb
        longai
        ldy     wPlayer
        lda     .loword(ArrowAttr),y
        sta     $b4
        lda     wAimAngle,y
        eor     #$007f
        pha
        and     #$0040
        xba
        ora     $b4
        sta     $b4
        pla
        and     #$007f
        asl     a
        sta     $b0
        tay
        asl     a
        adc     $b0
        asl     a
        asl     a
        sec
        sbc     $b0
        tax
        lda     .loword(ArrowOffsetTbl),y
        clc
        adc     #.loword(ArrowTiles)
        ldy     wPlayer
        sta     wArrowTiles,y
        lda     #^ArrowTiles
        sta     wArrowTilesBank,y
        lda     wTwoBoards
        asl     a
        ora     wPlayer
        tay
        lda     .loword(ArrowScreenPos),y
        sta     $b0
        lda     wTwoBoards
        asl     a
        ora     wPlayer
        tay
        lda     .loword(ArrowOamOffsets),y
        tay
        lda     #$000b
        sta     $b6
@countLoop:
        lda     .loword(ArrowPosTbl),x
        clc
        adc     $b0
        sta     wOamBuf,y
        inx
        inx
        lda     $b4
        sta     wOamBuf+2,y
        inc     a
        sta     $b4
        iny
        iny
        iny
        iny
        dec     $b6
        bne     @countLoop
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; $80AC5A-$80B859 (3072 bytes)

; per angle: offset of the arrow frame in ArrowTiles
ArrowOffsetTbl:
        .incbin "assets/data/bank_80/80ac5a.bin", $0000, $0100
; per angle: screen position of the 11 arrow sprites
ArrowPosTbl:
        .incbin "assets/data/bank_80/80ac5a.bin", $0100
