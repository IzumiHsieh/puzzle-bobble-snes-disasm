; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: vs_hud.asm                                                           |
; |                                                                            |
; | description: 2P win counters                                               |
; +----------------------------------------------------------------------------+

.segment "system_code"

; ------------------------------------------------------------------------------

; [ DrawWins ]  $85F43A
; two boards: one gem for each round won in this match, next to 1UP and 2UP

DrawWins:
        php
        phb
        phk
        plb
        longai
        lda     wTwoBoards
        beq     @return
        jsr     UpdateWins
@return:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ UpdateWins ]  $85F44B
; the gems change color every 5 frames

UpdateWins:
        lda     wGemTimer
        inc     a
        cmp     #$0005
        bcc     @skipIfCountBelow5
        lda     wGemFrame
        inc     a
        cmp     #$0006
        bcc     @skipIfCountBelow6
        lda     #$0000
@skipIfCountBelow6:
        sta     wGemFrame
        lda     #$0000
@skipIfCountBelow5:
        sta     wGemTimer
        ldx     #$0004
        ldy     wWins
        lda     #$1cd0
        jsr     DrawWinsOfPlayer
        ldx     #$0024
        ldy     wWins+2
        lda     #$1cd3

; ------------------------------------------------------------------------------

; [ DrawWinsOfPlayer ]  $85F47E
; tiles of 1UP or 2UP from A on, then Y gems (5 at most), at offset X of the top row

DrawWinsOfPlayer:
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
        lda     wGemFrame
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
        lda     .loword(GemTiles),y
        sta     $7fb800,x
        lda     .loword(GemTiles+2),y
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

; [ DrawTotalWins ]  $85F4CC
; the TOTAL plate under the boards: its tilemap, and its tiles with the numbers in them

DrawTotalWins:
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
        lda     .loword(TotalPlateMap),x
        adc     #$0cec
        sta     $7fb8d8,x
        lda     .loword(TotalPlateMap+16),x
        adc     #$0cec
        sta     $7fb918,x
        lda     .loword(TotalPlateMap+32),x
        adc     #$0cec
        sta     $7fb958,x
        dex
        dex
        bpl     @countLoop
        jsr     DrawTotalDigits
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ DrawTotalDigits ]  $85F507
; copies the plate to $7f:f800 and draws the four digits of $b0 into it

DrawTotalDigits:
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
        jsr     DrawTotalDigitHigh
        ldy     #$0014
        lda     $b0
        and     #$0f00
        xba
        jsr     DrawTotalDigit
        ldy     #$001a
        lda     $b0
        and     #$00f0
        jsr     DrawTotalDigitHigh
        ldy     #$001c
        lda     $b0
        and     #$000f
        bra     DrawTotalDigit

; ------------------------------------------------------------------------------

; [ DrawTotalDigitHigh ]  $85F549
; digit in bits 4-7 of A

DrawTotalDigitHigh:
        lsr     a
        lsr     a
        lsr     a
        lsr     a

; ------------------------------------------------------------------------------

; [ DrawTotalDigit ]  $85F54D
; digit A. Y = offset in TotalPlateMap of its top half

DrawTotalDigit:
        asl     a
        tax
        phx
        phy
        jsr     CopyDigitTile
        clc
        pla
        adc     #$0010
        tay
        pla
        adc     #$0014
        tax

; ------------------------------------------------------------------------------

; [ CopyDigitTile ]  $85F55F
; one tile, from offset X of TotalDigitTiles to offset Y of TotalPlateMap

CopyDigitTile:
        lda     f:TotalDigitTiles,x
        xba
        lsr     a
        lsr     a
        lsr     a
        pha
        tyx
        lda     f:TotalPlateMap,x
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

; [ SendTotalPlate ]  $85F587
; sends the plate to VRAM at once, for a screen that is off

SendTotalPlate:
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
        stz     wGemTimer
        stz     wGemFrame
        plp
        rtl

; ------------------------------------------------------------------------------

; [ QueueTotalPlate ]  $85F5BD
; sends it in the next vblank

QueueTotalPlate:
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

; 3 rows of 8 tiles
TotalPlateMap:
        .incbin "assets/data/bank_85/85f5f2.bin", $0000, $0010
        .incbin "assets/data/bank_85/85f5f2.bin", $0010, $0010
        .incbin "assets/data/bank_85/85f5f2.bin", $0020, $0010
; tiles of the digits: 10 top halves, then 10 bottom halves
TotalDigitTiles:
        .incbin "assets/data/bank_85/85f5f2.bin", $0030
