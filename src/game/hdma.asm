; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: hdma.asm                                                             |
; |                                                                            |
; | description: HDMA channel setup for the playfield                          |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; [ L_809AC5 ]  $809AC5

L_809AC5:
        jsr     L_809AC9
        rtl

; ------------------------------------------------------------------------------

; [ L_809AC9 ]  $809AC9

; per-scanline tables. lines 32-165 use video mode 4, where BG1 is a
; 256-color picture of the board that the game draws itself
SetupPlayfieldHdma:
L_809AC9:
        php
        longai
        ldx     #$003e
@countLoop:
        lda     f:D_809BAB,x
        sta     $7fd100,x
        lda     f:D_809BB8,x
        sta     $7fd140,x
        dex
        dex
        bpl     @countLoop
        lda     #.loword(D_809B62)
        sta     hA1TL2
        lda     #.loword(D_809B6B)
        sta     hA1TL3
        lda     #.loword(D_809B80)
        sta     hA1TL4
        lda     #.loword(D_809B95)
        sta     hA1TL5
        lda     #$d100
        sta     hA1TL6
        lda     #$d140
        sta     hA1TL7
        shorta
        lda     #$00
        sta     hDMAP2
        lda     #$2c
        sta     hBBAD2
        lda     #$04
        sta     hDMAP3
        lda     #$05
        sta     hBBAD3
        lda     #$04
        sta     hDMAP4
        lda     #$09
        sta     hBBAD4
        lda     #$02
        sta     hDMAP5
        lda     #$0e
        sta     hBBAD5
        lda     #$02
        sta     hDMAP6
        lda     #$10
        sta     hBBAD6
        lda     #$02
        sta     hDMAP7
        lda     #$12
        sta     hBBAD7
        phk
        pla
        sta     hA1B2
        sta     hA1B3
        sta     hA1B4
        sta     hA1B5
        lda     #$7f
        sta     hA1B6
        sta     hA1B7
        lda     #$fc
        sta     wHDMAEN
        plp
        rts

; ------------------------------------------------------------------------------

; $809B62-$809BC4 (99 bytes)

D_809B62:
        .incbin "assets/data/bank_80/809b62.bin", $0000, $0009
D_809B6B:
        .incbin "assets/data/bank_80/809b62.bin", $0009, $0015
D_809B80:
        .incbin "assets/data/bank_80/809b62.bin", $001e, $0015
D_809B95:
        .incbin "assets/data/bank_80/809b62.bin", $0033, $0016
D_809BAB:
        .incbin "assets/data/bank_80/809b62.bin", $0049, $000d
D_809BB8:
        .incbin "assets/data/bank_80/809b62.bin", $0056
