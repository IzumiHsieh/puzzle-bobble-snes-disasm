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

D_80ABC9:
        .incbin "assets/data/bank_80/80abc9.bin", $0000, $0008
D_80ABD1:
        .incbin "assets/data/bank_80/80abc9.bin", $0008, $0008
D_80ABD9:
        .incbin "assets/data/bank_80/80abc9.bin", $0010

; ------------------------------------------------------------------------------

; [ L_80ABDD ]  $80ABDD

; aim arrow: picks the frame for wAimAngle and builds its sprites
DrawArrow:
L_80ABDD:
        php
        phb
        phk
        plb
        longai
        ldy     wPlayer
        lda     .loword(D_80ABD9),y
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
        lda     .loword(D_80AC5A),y
        clc
        adc     #$92c2
        ldy     wPlayer
        sta     $08c2,y
        lda     #$0083
        sta     $08c6,y
        lda     wTwoBoards
        asl     a
        ora     wPlayer
        tay
        lda     .loword(D_80ABD1),y
        sta     $b0
        lda     wTwoBoards
        asl     a
        ora     wPlayer
        tay
        lda     .loword(D_80ABC9),y
        tay
        lda     #$000b
        sta     $b6
@countLoop:
        lda     .loword(D_80AD5A),x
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
D_80AC5A:
        .incbin "assets/data/bank_80/80ac5a.bin", $0000, $0100
; per angle: screen position of the 11 arrow sprites
ArrowPosTbl:
D_80AD5A:
        .incbin "assets/data/bank_80/80ac5a.bin", $0100
