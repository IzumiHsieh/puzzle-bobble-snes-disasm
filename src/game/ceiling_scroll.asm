; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: ceiling_scroll.asm                                                   |
; |                                                                            |
; | description: ceiling height and shake offsets for the board columns        |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; $808292-$808299 (8 bytes)

D_808292:
        .incbin "assets/data/bank_80/808292.bin"

; ------------------------------------------------------------------------------

; [ L_80829A ]  $80829A

L_80829A:
        php
        phb
        shorta
        lda     #$7f
        pha
        plb
        longai
        lda     f:wSurvival
        bne     @join
        lda     f:wTwoBoards
        bne     @join
        lda     f:wPlayer
        tax
        lda     f:wCeilingRow,x
        inc     a
        sta     f:wCeilingRow,x
@join:
        lda     f:wTwoBoards
        asl     a
        ora     f:wPlayer
        tax
        lda     f:D_808292,x
        tax
        lda     f:wPlayer
        tay
        jsr     L_8082D8
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_8082D8 ]  $8082D8

L_8082D8:
        phx
        tyx
        lda     f:$0008ca,x
        clc
        adc     #$000c
        cmp     #$00c0
        bcc     @skipIfVar0008caBelow192
        lda     #$0000
@skipIfVar0008caBelow192:
        sta     f:$0008ca,x
        plx
        phx
        dex
        dex
        txa
        and     #$003e
        tax
        lda     $d0c0,x
        sec
        adc     #$0004
        and     #$000f
        sta     $be
        dec     a
        and     #$00ff
        ora     #$a000
        ldy     #$000c
@countLoop:
        sta     $d0c0,x
        inx
        inx
        dey
        bne     @countLoop
        plx
        lda     $be
        bne     @ifTmpBENonZero
        jmp     @return
@ifTmpBENonZero:
        ldy     #$000c
@loop:
        lda     $b580,x
        pha
        lda     $b5c0,x
        pha
        lda     $b540,x
        sta     $b5c0,x
        lda     $b500,x
        sta     $b580,x
        lda     $b4c0,x
        sta     $b540,x
        lda     $b480,x
        sta     $b500,x
        lda     $b440,x
        sta     $b4c0,x
        lda     $b400,x
        sta     $b480,x
        lda     $b3c0,x
        sta     $b440,x
        lda     $b380,x
        sta     $b400,x
        lda     $b340,x
        sta     $b3c0,x
        lda     $b300,x
        sta     $b380,x
        lda     $b2c0,x
        sta     $b340,x
        lda     $b280,x
        sta     $b300,x
        lda     $b240,x
        sta     $b2c0,x
        lda     $b200,x
        sta     $b280,x
        lda     $b1c0,x
        sta     $b240,x
        lda     $b180,x
        sta     $b200,x
        lda     $b140,x
        sta     $b1c0,x
        lda     $b100,x
        sta     $b180,x
        lda     $b0c0,x
        sta     $b140,x
        lda     $b080,x
        sta     $b100,x
        lda     $b040,x
        sta     $b0c0,x
        lda     $b000,x
        sta     $b080,x
        pla
        sta     $b040,x
        pla
        sta     $b000,x
        inx
        inx
        dey
        beq     @ifCountZero
        jmp     @loop
@ifCountZero:
        jsl     L_80D035
@return:
        rts

; ------------------------------------------------------------------------------

; [ L_8083C1 ]  $8083C1

L_8083C1:
        php
        phb
        shorta
        lda     #$7f
        pha
        plb
        longai
        lda     f:wTwoBoards
        asl     a
        ora     f:wPlayer
        tax
        lda     f:D_808292,x
        tax
        lda     f:wPlayer
        tay
        jsr     L_8083E5
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_8083E5 ]  $8083E5

L_8083E5:
        dex
        dex
        txa
        and     #$003e
        tay
        lda     f:wPlayer
        tax
        lda     f:wShakeOffset,x
        clc
        adc     $d0c0,y
        and     #$00ff
        ora     #$a000
        ldx     #$000c
@countLoop:
        sta     $d1c0,y
        iny
        iny
        dex
        bne     @countLoop
        rts
