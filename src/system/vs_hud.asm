; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: vs_hud.asm                                                           |
; |                                                                            |
; | description: 2P win counters                                               |
; +----------------------------------------------------------------------------+

.segment "system_code"

; ------------------------------------------------------------------------------

; [ L_85F43A ]  $85F43A

L_85F43A:
        php
        phb
        phk
        plb
        longai
        lda     wTwoBoards
        beq     @return
        jsr     L_85F44B
@return:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_85F44B ]  $85F44B

L_85F44B:
        lda     $0964
        inc     a
        cmp     #$0005
        bcc     @skipIfCountBelow5
        lda     $0968
        inc     a
        cmp     #$0006
        bcc     @skipIfCountBelow6
        lda     #$0000
@skipIfCountBelow6:
        sta     $0968
        lda     #$0000
@skipIfCountBelow5:
        sta     $0964
        ldx     #$0004
        ldy     wWins
        lda     #$1cd0
        jsr     L_85F47E
        ldx     #$0024
        ldy     wWins+2
        lda     #$1cd3

; ------------------------------------------------------------------------------

; [ L_85F47E ]  $85F47E

L_85F47E:
        sta     $7fb800,x
        inx
        inx
        inc     a
        sta     $7fb800,x
        inx
        inx
        inc     a
        sta     $7fb800,x
        inx
        inx
        lda     $0968
        asl     a
        asl     a
        sta     $b0
        cpy     #$0005
        bcc     @loop
        ldy     #$0005
@loop:
        dey
        bmi     @return
        lda     $b0
        clc
        adc     #$0004
        cmp     #$0018
        bcc     @skipIfTmpB0Below24
        lda     #$0000
@skipIfTmpB0Below24:
        sta     $b0
        phy
        tay
        lda     .loword(D_85F422),y
        sta     $7fb800,x
        lda     .loword(D_85F424),y
        sta     $7fb802,x
        inx
        inx
        inx
        inx
        ply
        bra     @loop
@return:
        rts

; ------------------------------------------------------------------------------

; [ L_85F4CC ]  $85F4CC

L_85F4CC:
        php
        phb
        phk
        plb
        longai
        lda     wTotalWins
        xba
        ora     wTotalWins+2
        sta     $b0
        ldx     #$000e
        clc
@countLoop:
        lda     .loword(D_85F5F2),x
        adc     #$0cec
        sta     $7fb8d8,x
        lda     .loword(D_85F602),x
        adc     #$0cec
        sta     $7fb918,x
        lda     .loword(D_85F612),x
        adc     #$0cec
        sta     $7fb958,x
        dex
        dex
        bpl     @countLoop
        jsr     L_85F507
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_85F507 ]  $85F507

L_85F507:
        shorta
        lda     #$7f
        pha
        plb
        longai
        ldx     #$03fe
@countLoop:
        lda     $f400,x
        sta     $f800,x
        dex
        dex
        bpl     @countLoop
        ldy     #$0012
        lda     $b0
        and     #$f000
        xba
        jsr     L_85F549
        ldy     #$0014
        lda     $b0
        and     #$0f00
        xba
        jsr     L_85F54D
        ldy     #$001a
        lda     $b0
        and     #$00f0
        jsr     L_85F549
        ldy     #$001c
        lda     $b0
        and     #$000f
        bra     L_85F54D

; ------------------------------------------------------------------------------

; [ L_85F549 ]  $85F549

L_85F549:
        lsr     a
        lsr     a
        lsr     a
        lsr     a

; ------------------------------------------------------------------------------

; [ L_85F54D ]  $85F54D

L_85F54D:
        asl     a
        tax
        phx
        phy
        jsr     L_85F55F
        clc
        pla
        adc     #$0010
        tay
        pla
        adc     #$0014
        tax

; ------------------------------------------------------------------------------

; [ L_85F55F ]  $85F55F

L_85F55F:
        lda     f:D_85F622,x
        xba
        lsr     a
        lsr     a
        lsr     a
        pha
        tyx
        lda     f:D_85F5F2,x
        xba
        lsr     a
        lsr     a
        lsr     a
        tay
        plx
        lda     #$0010
        sta     $be
@countLoop:
        lda     $f400,x
        sta     $f800,y
        inx
        inx
        iny
        iny
        dec     $be
        bne     @countLoop
        rts

; ------------------------------------------------------------------------------

; [ L_85F587 ]  $85F587

L_85F587:
        php
        longai
        lda     #$0ec0
        sta     hVMADDL
        lda     #$0280
        sta     hDASL0
        lda     #$f800
        sta     hA1TL0
        shorta
        lda     #$80
        sta     hVMAIN
        lda     #$7f
        sta     hA1B0
        lda     #$18
        sta     hBBAD0
        lda     #$01
        sta     hDMAP0
        sta     hMDMAEN
        stz     $0964
        stz     $0968
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_85F5BD ]  $85F5BD

L_85F5BD:
        php
        longai
        lda     #$0280
        sta     wVramDmaSize
        lda     #$0ec0
        sta     wVramDmaDest
        lda     #$007f
        sta     wVramDmaSrc+2
        lda     #$f800
        sta     wVramDmaSrc
        lda     #$0001
        sta     wVramDmaDMAP
        lda     #$0080
        sta     wVramDmaVMAIN
        lda     #$2118
        sta     wVramDmaBBAD
        lda     #$0001
        sta     wVramDma
        plp
        rtl

; ------------------------------------------------------------------------------

; $85F5F2-$85F649 (88 bytes)

D_85F5F2:
        .incbin "assets/data/bank_85/85f5f2.bin", $0000, $0010
D_85F602:
        .incbin "assets/data/bank_85/85f5f2.bin", $0010, $0010
D_85F612:
        .incbin "assets/data/bank_85/85f5f2.bin", $0020, $0010
D_85F622:
        .incbin "assets/data/bank_85/85f5f2.bin", $0030
