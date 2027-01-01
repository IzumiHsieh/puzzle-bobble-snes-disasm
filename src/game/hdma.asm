; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: hdma.asm                                                             |
; |                                                                            |
; | description: HDMA channel setup for the playfield                          |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; [ SetupPlayfieldHdmaFar ]  $809AC5

SetupPlayfieldHdmaFar:
        jsr     SetupPlayfieldHdma
        rtl

; ------------------------------------------------------------------------------

; [ SetupPlayfieldHdma ]  $809AC9

; per-scanline tables. lines 32-165 use video mode 4, where BG1 is a
; 256-color picture of the board that the game draws itself
SetupPlayfieldHdma:
        php
        longai
        ldx     #$003e
@countLoop:
        lda     f:HdmaBg2Scroll,x
        sta     wHdmaBg2Scroll,x
        lda     f:HdmaBg3Scroll,x
        sta     wHdmaBg3Scroll,x
        dex
        dex
        bpl     @countLoop
        lda     #.loword(HdmaMainScreen)
        sta     hA1TL2
        lda     #.loword(HdmaModeAndMaps)
        sta     hA1TL3
        lda     #.loword(HdmaMapsAndTiles)
        sta     hA1TL4
        lda     #.loword(HdmaBg1Scroll)
        sta     hA1TL5
        lda     #.loword(wHdmaBg2Scroll)
        sta     hA1TL6
        lda     #.loword(wHdmaBg3Scroll)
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

; tables for the split screen: number of lines, then the register values.
; $212c (layers on the screen)
HdmaMainScreen:
        .incbin "assets/data/bank_80/809b62.bin", $0000, $0009
; $2105-$2108 (mode, mosaic, tilemaps of BG1 and BG2)
HdmaModeAndMaps:
        .incbin "assets/data/bank_80/809b62.bin", $0009, $0015
; $2109-$210c (tilemaps of BG3 and BG4, tiles)
HdmaMapsAndTiles:
        .incbin "assets/data/bank_80/809b62.bin", $001e, $0015
; $210e, $2110 and $2112 (vertical scroll of BG1 to BG3). the last two are copied to RAM,
; where PlayfieldVBlank adds the moving background
HdmaBg1Scroll:
        .incbin "assets/data/bank_80/809b62.bin", $0033, $0016
HdmaBg2Scroll:
        .incbin "assets/data/bank_80/809b62.bin", $0049, $000d
HdmaBg3Scroll:
        .incbin "assets/data/bank_80/809b62.bin", $0056
