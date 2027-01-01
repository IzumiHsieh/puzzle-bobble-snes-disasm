; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: round_bg.asm                                                         |
; |                                                                            |
; | description: round background and border tilemaps                          |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; $80C539-$80C99E (1126 bytes)

D_80C539:
        .incbin "assets/data/bank_80/80c539.bin", $0000, $0008
; one word per block of rounds: background number + 1
; blocks: rounds 1-8, then seven rounds each (9-15, 16-22, ... 93-99)
D_80C541:
        .incbin "assets/data/bank_80/80c539.bin", $0008, $001e
; compressed tiles of the box (top bar and floor), loaded at VRAM $0960.
; per background: one board, two boards
BgHudTilesTbl:
        .faraddr BgTiles_868000, BgTiles_868000   ; bg 0
        .faraddr BgTiles_86955B, BgTiles_86CF0F   ; bg 1
        .faraddr BgTiles_86AABC, BgTiles_868000   ; bg 2
        .faraddr BgTiles_86BD0A, BgTiles_868000   ; bg 3
        .faraddr BgTiles_86CF0F, BgTiles_868000   ; bg 4
        .faraddr BgTiles_86E39A, BgTiles_868000   ; bg 5
        .faraddr BgTiles_878000, BgTiles_868000   ; bg 6
        .faraddr BgTiles_8791E7, BgTiles_868000   ; bg 7
        .faraddr BgTiles_87A339, BgTiles_868000   ; bg 8
        .faraddr BgTiles_87B78D, BgTiles_868000   ; bg 9
        .faraddr BgTiles_87CA68, BgTiles_868000   ; bg 10
        .faraddr BgTiles_87DC1D, BgTiles_868000   ; bg 11
        .faraddr BgTiles_888000, BgTiles_868000   ; bg 12
        .faraddr BgTiles_889350, BgTiles_868000   ; bg 13
        .faraddr BgTiles_87DC1D, BgTiles_868000   ; bg 14
        .faraddr BgTiles_86E39A, BgTiles_868000   ; bg 15
; 32 colors from color 32. per background: one board, two boards
BgPalColor32Tbl:
        .faraddr BgPal_86888B, BgPal_86888B   ; bg 0
        .faraddr BgPal_869B32, BgPal_86D752   ; bg 1
        .faraddr BgPal_86B0FD, BgPal_86888B   ; bg 2
        .faraddr BgPal_86C302, BgPal_86888B   ; bg 3
        .faraddr BgPal_86D752, BgPal_86888B   ; bg 4
        .faraddr BgPal_86E949, BgPal_86888B   ; bg 5
        .faraddr BgPal_878556, BgPal_86888B   ; bg 6
        .faraddr BgPal_87977B, BgPal_86888B   ; bg 7
        .faraddr BgPal_87A9DA, BgPal_86888B   ; bg 8
        .faraddr BgPal_87BD93, BgPal_86888B   ; bg 9
        .faraddr BgPal_87CF94, BgPal_86888B   ; bg 10
        .faraddr BgPal_87E1B1, BgPal_86888B   ; bg 11
        .faraddr BgPal_8885CB, BgPal_86888B   ; bg 12
        .faraddr BgPal_88999C, BgPal_86888B   ; bg 13
        .faraddr BgPal_87E1B1, BgPal_86888B   ; bg 14
        .faraddr BgPal_86E949, BgPal_86888B   ; bg 15
; tilemaps of the box, one pointer per background: one board, two boards
BoxMapTbl:
D_80C61F:
        .incbin "assets/data/bank_80/80c539.bin", $00e6, $0002
D_80C621:
        .incbin "assets/data/bank_80/80c539.bin", $00e8, $005e
; compressed tiles. per background: one board, two boards
BgTiles1140Tbl:
        .faraddr BgTiles_8689F7, BgTiles_8689F7   ; bg 0
        .faraddr BgTiles_869CE8, BgTiles_869CE8   ; bg 1
        .faraddr BgTiles_86B23F, BgTiles_86B23F   ; bg 2
        .faraddr BgTiles_86C423, BgTiles_86C423   ; bg 3
        .faraddr BgTiles_86D86A, BgTiles_86D86A   ; bg 4
        .faraddr BgTiles_86EA31, BgTiles_869CE8   ; bg 5
        .faraddr BgTiles_878644, BgTiles_878644   ; bg 6
        .faraddr BgTiles_879864, BgTiles_869CE8   ; bg 7
        .faraddr BgTiles_87AB48, BgTiles_869CE8   ; bg 8
        .faraddr BgTiles_87BEAF, BgTiles_869CE8   ; bg 9
        .faraddr BgTiles_87D082, BgTiles_87D082   ; bg 10
        .faraddr BgTiles_87E2F1, BgTiles_87E2F1   ; bg 11
        .faraddr BgTiles_8886E1, BgTiles_869CE8   ; bg 12
        .faraddr BgTiles_889B07, BgTiles_889B07   ; bg 13
        .faraddr BgTiles_87E2F1, BgTiles_889B07   ; bg 14
        .faraddr BgTiles_86EA31, BgTiles_889B07   ; bg 15
D_80C6DF:
        .incbin "assets/data/bank_80/80c539.bin", $01a6, $0002
D_80C6E1:
        .incbin "assets/data/bank_80/80c539.bin", $01a8, $005e
; compressed tiles. per background: one board, two boards
; (the side pillars of the box, 256-color tiles)
BgTiles1000Tbl:
        .faraddr BgTiles_8688CB, BgTiles_8688CB   ; bg 0
        .faraddr BgTiles_869B72, BgTiles_86D792   ; bg 1
        .faraddr BgTiles_86B13D, BgTiles_8688CB   ; bg 2
        .faraddr BgTiles_86C342, BgTiles_8688CB   ; bg 3
        .faraddr BgTiles_86D792, BgTiles_8688CB   ; bg 4
        .faraddr BgTiles_86E989, BgTiles_8688CB   ; bg 5
        .faraddr BgTiles_878596, BgTiles_8688CB   ; bg 6
        .faraddr BgTiles_8797BB, BgTiles_8688CB   ; bg 7
        .faraddr BgTiles_87AA1A, BgTiles_8688CB   ; bg 8
        .faraddr BgTiles_87BDD3, BgTiles_8688CB   ; bg 9
        .faraddr BgTiles_87CFD4, BgTiles_8688CB   ; bg 10
        .faraddr BgTiles_87E1F1, BgTiles_8688CB   ; bg 11
        .faraddr BgTiles_88860B, BgTiles_8688CB   ; bg 12
        .faraddr BgTiles_8899DC, BgTiles_8688CB   ; bg 13
        .faraddr BgTiles_87E1F1, BgTiles_8688CB   ; bg 14
        .faraddr BgTiles_86E989, BgTiles_8688CB   ; bg 15
; 48 colors from color 0. per background: one board, two boards
BgPalColor0Tbl:
        .faraddr BgPal_868997, BgPal_868997   ; bg 0
        .faraddr BgPal_869C88, BgPal_86D80A   ; bg 1
        .faraddr BgPal_86B1DF, BgPal_868997   ; bg 2
        .faraddr BgPal_86C3C3, BgPal_868997   ; bg 3
        .faraddr BgPal_86D80A, BgPal_868997   ; bg 4
        .faraddr BgPal_86E9D1, BgPal_868997   ; bg 5
        .faraddr BgPal_8785E4, BgPal_868997   ; bg 6
        .faraddr BgPal_879804, BgPal_868997   ; bg 7
        .faraddr BgPal_87AAE8, BgPal_868997   ; bg 8
        .faraddr BgPal_87BE4F, BgPal_868997   ; bg 9
        .faraddr BgPal_87D022, BgPal_868997   ; bg 10
        .faraddr BgPal_87E291, BgPal_868997   ; bg 11
        .faraddr BgPal_888681, BgPal_868997   ; bg 12
        .faraddr BgPal_889AA7, BgPal_868997   ; bg 13
        .faraddr BgPal_87E291, BgPal_868997   ; bg 14
        .faraddr BgPal_86E9D1, BgPal_868997   ; bg 15
; 17-row tilemaps of a side pillar, one pointer per background: one board, two boards
PillarMapTbl:
D_80C7FF:
        .incbin "assets/data/bank_80/80c539.bin", $02c6, $0002
D_80C801:
        .incbin "assets/data/bank_80/80c539.bin", $02c8, $005e
; 2-bit tiles of the scenery, loaded at VRAM $05e0. per background: one board, two boards
BgSceneTilesTbl:
        .faraddr BgTiles_868BD3, BgTiles_828000   ; bg 0
        .faraddr Gfx_869F3F, BgTiles_828000   ; bg 1
        .faraddr Gfx_86B38D, BgTiles_828000   ; bg 2
        .faraddr BgTiles_86C58C, BgTiles_828000   ; bg 3
        .faraddr BgTiles_86DA26, BgTiles_828000   ; bg 4
        .faraddr BgTiles_86EB9C, BgTiles_828000   ; bg 5
        .faraddr BgTiles_87879F, BgTiles_828000   ; bg 6
        .faraddr BgTiles_8799B2, BgTiles_828000   ; bg 7
        .faraddr BgTiles_87AC7E, BgTiles_828000   ; bg 8
        .faraddr BgTiles_87C030, BgTiles_828000   ; bg 9
        .faraddr BgTiles_87D1DD, BgTiles_828000   ; bg 10
        .faraddr BgTiles_87E4A2, BgTiles_828000   ; bg 11
        .faraddr BgTiles_88886A, BgTiles_828000   ; bg 12
        .faraddr BgTiles_889C61, BgTiles_828000   ; bg 13
        .faraddr BgTiles_87F04E, BgTiles_828000   ; bg 14
        .faraddr BgTiles_848000, BgTiles_828000   ; bg 15
; colors 0-31 (scenery uses these). per background: one board, two boards
BgScenePalTbl:
        .faraddr BgPal_869533, BgPal_828B95   ; bg 0
        .faraddr BgPal_86AA94, BgPal_828B95   ; bg 1
        .faraddr BgPal_86BCCA, BgPal_828B95   ; bg 2
        .faraddr BgPal_86CECF, BgPal_828B95   ; bg 3
        .faraddr BgPal_86E35A, BgPal_828B95   ; bg 4
        .faraddr BgPal_86F3D9, BgPal_828B95   ; bg 5
        .faraddr BgPal_8791A7, BgPal_828B95   ; bg 6
        .faraddr BgPal_87A2F9, BgPal_828B95   ; bg 7
        .faraddr BgPal_87B74D, BgPal_828B95   ; bg 8
        .faraddr BgPal_87CA28, BgPal_828B95   ; bg 9
        .faraddr BgPal_87DBDD, BgPal_828B95   ; bg 10
        .faraddr BgPal_87F00E, BgPal_828B95   ; bg 11
        .faraddr BgPal_889310, BgPal_828B95   ; bg 12
        .faraddr BgPal_88A879, BgPal_828B95   ; bg 13
        .faraddr BgPal_87FA17, BgPal_828B95   ; bg 14
        .faraddr BgPal_848A11, BgPal_828B95   ; bg 15
; 32x28 tilemap; the game adds $bb to each nonzero entry. per background: one board, two boards
BgSceneMapTbl:
        .faraddr BgMap_868E33, BgMap_828495   ; bg 0
        .faraddr BgMap_86A294, BgMap_828495   ; bg 1
        .faraddr BgMap_86B4CA, BgMap_828495   ; bg 2
        .faraddr BgMap_86C7CF, BgMap_828495   ; bg 3
        .faraddr BgMap_86DC5A, BgMap_828495   ; bg 4
        .faraddr BgMap_86ECD9, BgMap_828495   ; bg 5
        .faraddr BgMap_878AA7, BgMap_828495   ; bg 6
        .faraddr BgMap_879BF9, BgMap_828495   ; bg 7
        .faraddr BgMap_87B04D, BgMap_828495   ; bg 8
        .faraddr BgMap_87C328, BgMap_828495   ; bg 9
        .faraddr BgMap_87D4DD, BgMap_828495   ; bg 10
        .faraddr BgMap_87E90E, BgMap_828495   ; bg 11
        .faraddr BgMap_888B10, BgMap_828495   ; bg 12
        .faraddr BgMap_88A179, BgMap_828495   ; bg 13
        .faraddr BgMap_87F317, BgMap_828495   ; bg 14
        .faraddr BgMap_848311, BgMap_828495   ; bg 15
; one word per background. bits 0-1 = wBackgroundStyle
; style 1: rounds 16-22 and 93-99. style 2: rounds 51-57. others: 0
D_80C97F:
        .incbin "assets/data/bank_80/80c539.bin", $0446

; ------------------------------------------------------------------------------

; [ L_80C99F ]  $80C99F

L_80C99F:
        php
        phb
        phk
        plb
        longai
        lda     #$0000
        sta     wBgAnimStep
        sta     wBgAnimAccum
        sta     wBgAnimCount
        stz     wClearWait
        lda     wTwoBoards
        beq     @ifTwoBoardsZero
        lda     wCpuLevel
        ora     wCpuLevel+2
        beq     @skipIfCpuLevelZero
        lda     #$0001
@skipIfCpuLevelZero:
        inc     a
        jmp     @join
@ifTwoBoardsZero:
        lda     wSurvival
        beq     @ifSurvivalZero
        lda     #$000f
        jmp     @join
@ifSurvivalZero:
        ldy     wPlayer
        lda     wRound,y
        ldy     #$0000
        dec     a
        sec
        sbc     #$0008
        bcc     @skipIfCountCarryClear
        iny
@loop:
        iny
        sbc     #$0007
        bcs     @loop
        dey
@skipIfCountCarryClear:
        tya
        asl     a
        tay
        lda     .loword(D_80C541),y
        dec     a
@join:
        sta     $b0
        lda     wTwoBoards
        lsr     a
        adc     $b0
        adc     $b0
        tay
        lda     .loword(D_80C97F),y
        pha
        and     #$0003
        sta     wBackgroundStyle
        pla
        and     #$0010
        xba
        asl     a
        asl     a
        sta     $08d8
        lda     $b0
        asl     a
        adc     $b0
        asl     a
        sta     $b0
        lda     wTwoBoards
        lsr     a
        ora     wTwoBoards
        adc     $b0
        tay
        phy
        phy
        lda     .loword(BgHudTilesTbl),y
        sta     $c0
        lda     .loword(BgHudTilesTbl+2),y
        sta     $c2
        lda     .loword(BgTiles1000Tbl),y
        sta     $c4
        lda     .loword(BgTiles1000Tbl+2),y
        sta     $c6
        lda     .loword(BgSceneTilesTbl),y
        sta     $c8
        lda     .loword(BgSceneTilesTbl+2),y
        sta     $ca
        lda     .loword(BgTiles1140Tbl),y
        sta     $cc
        lda     .loword(BgTiles1140Tbl+2),y
        sta     $ce
        jsr     L_80CAB6
        ply
        lda     .loword(BgPalColor32Tbl),y
        sta     $c0
        lda     .loword(BgPalColor32Tbl+2),y
        sta     $c2
        lda     .loword(BgPalColor0Tbl),y
        sta     $c4
        lda     .loword(BgPalColor0Tbl+2),y
        sta     $c6
        lda     .loword(BgScenePalTbl),y
        sta     $c8
        lda     .loword(BgScenePalTbl+2),y
        sta     $ca
        jsr     L_80CCC5
        ply
        lda     .loword(D_80C61F),y
        sta     $c0
        lda     .loword(D_80C621),y
        sta     $c2
        lda     .loword(D_80C7FF),y
        sta     $c4
        lda     .loword(D_80C801),y
        sta     $c6
        lda     .loword(BgSceneMapTbl),y
        sta     $c8
        lda     .loword(BgSceneMapTbl+2),y
        sta     $ca
        jsl     L_80EE70
        lda     .loword(D_80C6DF),y
        sta     $08da
        lda     .loword(D_80C6E1),y
        sta     $08dc
        stz     $08de
        stz     $08e0
        stz     wCeilingRow
        stz     wCeilingRow+2
        jsr     L_80CD28
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_80CAB6 ]  $80CAB6

; decompresses the graphics of the round into video memory
LoadPlayfieldGfx:
L_80CAB6:
        php
        phb
        longa
        lda     wTwoBoards
        beq     @ifTwoBoardsZero
        jmp     @ifTwoBoardsNonZero
@ifTwoBoardsZero:
        shorta
        lda     #$80
        sta     hVMAIN
        lda     #$83
        pha
        plb
        longai
        ldx     #$89a2
        ldy     #$0330
        lda     #$0040
        jsr     L_80CC0B
        shorta
        lda     #$82
        pha
        plb
        longa
        ldx     #$d3df
        ldy     #$01a0
        lda     #$0e60
        jsr     L_80CC1A
        shorta
        lda     #$82
        pha
        plb
        longa
        ldx     #$8bb5
        ldy     #$0260
        lda     #$0380
        jsr     L_80CC1A
        shorta
        lda     $c2
        pha
        plb
        longa
        ldx     $c0
        ldy     #$0500
        lda     #$0960
        jsr     L_80CC1A
        shorta
        lda     $c6
        pha
        plb
        longa
        ldx     $c4
        ldy     #$0140
        lda     #$1000
        jsr     L_80CC1A
        shorta
        lda     $ca
        pha
        plb
        longa
        ldx     $c8
        ldy     #$0380
        lda     #$05e0
        jsr     L_80CC1A
        shorta
        lda     $ce
        pha
        plb
        longa
        ldx     $cc
        ldy     #$0180
        lda     #$1140
        jsr     L_80CC1A
        plb
        plp
        rts
@ifTwoBoardsNonZero:
        shorta
        lda     #$80
        sta     hVMAIN
        lda     #$83
        pha
        plb
        longai
        ldx     #$89a2
        ldy     #$0330
        lda     #$0040
        jsr     L_80CC0B
        shorta
        lda     #$82
        pha
        plb
        longa
        ldx     #$d3df
        ldy     #$0180
        lda     #$0c00
        jsr     L_80CC1A
        shorta
        lda     #$82
        pha
        plb
        longa
        ldx     #$fe7c
        ldy     #$0040
        lda     #$0ca0
        jsr     L_80CC1A
        shorta
        lda     #$83
        pha
        plb
        longa
        ldx     #$eae2
        ldy     #$0080
        lda     #$0e40
        jsr     L_80CC1A
        shorta
        lda     #$82
        pha
        plb
        longa
        ldx     #$8bb5
        ldy     #$0258
        lda     #$0380
        jsr     L_80CC1A
        shorta
        lda     $c2
        pha
        plb
        longa
        ldx     $c0
        ldy     #$0380
        lda     #$0880
        jsr     L_80CC1A
        shorta
        lda     $c6
        pha
        plb
        longa
        ldx     $c4
        ldy     #$00c0
        lda     #$0d80
        jsr     L_80CC1A
        shorta
        lda     $ca
        pha
        plb
        longa
        ldx     $c8
        ldy     #$02a0
        lda     #$05e0
        jsr     L_80CC1A
        shorta
        lda     #$83
        pha
        plb
        longa
        ldx     #$8000
        ldy     #$0140
        lda     #$0ec0
        jsr     L_80CC81
        plb
        plp
        rts

; ------------------------------------------------------------------------------

; [ L_80CC0B ]  $80CC0B

L_80CC0B:
        sta     hVMADDL
@countLoop:
        lda     a:$0000,x
        sta     hVMDATAL
        inx
        inx
        dey
        bne     @countLoop
        rts

; ------------------------------------------------------------------------------

; [ L_80CC1A ]  $80CC1A

L_80CC1A:
        sta     hVMADDL
        pei     ($c0)
        pei     ($c2)
        pei     ($c4)
        pei     ($c6)
        pei     ($c8)
        pei     ($ca)
        pei     ($cc)
        pei     ($ce)
        phy
        shorta
        phb
        pla
        sta     $c2
        lda     #$7e
        sta     $c6
        longa
        stx     $c0
        lda     #$8000
        sta     $c4
        jsl     DecompressGfx
        longai
        pla
        asl     a
        sta     hDASL0
        lda     #$8000
        sta     hA1TL0
        shorta
        lda     #$7e
        sta     hA1B0
        lda     #$18
        sta     hBBAD0
        lda     #$01
        sta     hDMAP0
        sta     hMDMAEN
        longai
        pla
        sta     $ce
        pla
        sta     $cc
        pla
        sta     $ca
        pla
        sta     $c8
        pla
        sta     $c6
        pla
        sta     $c4
        pla
        sta     $c2
        pla
        sta     $c0
        rts

; ------------------------------------------------------------------------------

; [ L_80CC81 ]  $80CC81

L_80CC81:
        pei     ($c0)
        pei     ($c2)
        pei     ($c4)
        pei     ($c6)
        pei     ($c8)
        pei     ($ca)
        pei     ($cc)
        pei     ($ce)
        phy
        shorta
        phb
        pla
        sta     $c2
        lda     #$7f
        sta     $c6
        longa
        stx     $c0
        lda     #$f400
        sta     $c4
        jsl     DecompressGfx
        longai
        pla
        pla
        sta     $ce
        pla
        sta     $cc
        pla
        sta     $ca
        pla
        sta     $c8
        pla
        sta     $c6
        pla
        sta     $c4
        pla
        sta     $c2
        pla
        sta     $c0
        rts

; ------------------------------------------------------------------------------

; [ L_80CCC5 ]  $80CCC5

; colors of the round, copied to wPalBuf
LoadRoundPalettes:
L_80CCC5:
        php
        phb
        shorta
        lda     $c6
        pha
        plb
        longai
        ldx     $c4
        ldy     #$0000
        lda     #$0030
        jsr     L_80CD17
        shorta
        lda     $c2
        pha
        plb
        longa
        ldx     $c0
        ldy     #$0040
        lda     #$0020
        jsr     L_80CD17
        shorta
        lda     $ca
        pha
        plb
        longa
        ldx     $c8
        ldy     #$0000
        lda     #$0020
        jsr     L_80CD17
        shorta
        lda     #$82
        pha
        plb
        longa
        ldx     #$9b63
        ldy     #$0038
        lda     #$0004
        jsr     L_80CD17
        plb
        plp
        rts

; ------------------------------------------------------------------------------

; [ L_80CD17 ]  $80CD17

L_80CD17:
        sta     $b0
@countLoop:
        lda     a:$0000,x
        sta     wPalBuf,y
        inx
        inx
        iny
        iny
        dec     $b0
        bne     @countLoop
        rts

; ------------------------------------------------------------------------------

; [ L_80CD28 ]  $80CD28

; builds the tilemaps of the box and the scenery
LoadPlayfieldMaps:
L_80CD28:
        php
        phb
        longa
        lda     wTwoBoards
        beq     @ifTwoBoardsZero
        jmp     @ifTwoBoardsNonZero
@ifTwoBoardsZero:
        shorta
        lda     #$80
        sta     hVMAIN
        lda     $c2
        pha
        plb
        longai
        ldx     $c0
        lda     #$0895
        sta     $b0
        ldy     #$0020
        lda     #$5c60
        jsr     L_80CEAC
        lda     $c0
        clc
        adc     #$0040
        tax
        ldy     #$0060
        lda     #$5fa0
        jsr     L_80CEAC
        lda     $c0
        clc
        adc     #$0100
        tay
        ldx     #$0040
        lda     #$00a0
        sta     $b2
        jsr     L_80CE1C
        shorta
        lda     $c6
        pha
        plb
        longa
        ldy     $c4
        ldx     #$0100
        lda     #$007f
        sta     $b0
        lda     #$0220
        sta     $b2
        jsr     L_80CE46
        shorta
        lda     $ca
        pha
        plb
        longa
        ldx     $c8
        lda     #$00bb
        sta     $b0
        ldy     #$0400
        lda     #$5800
        jsr     L_80CEAC
        plb
        plp
        rts
@ifTwoBoardsNonZero:
        shorta
        lda     #$80
        sta     hVMAIN
        lda     $c2
        pha
        plb
        longai
        ldx     $c0
        lda     #$0887
        sta     $b0
        ldy     #$0020
        lda     #$5c60
        jsr     L_80CEAC
        lda     $c0
        clc
        adc     #$0040
        tax
        ldy     #$0060
        lda     #$5fa0
        jsr     L_80CEAC
        lda     $c0
        clc
        adc     #$0100
        tay
        ldx     #$0040
        lda     #$00a0
        sta     $b2
        jsr     L_80CE1C
        shorta
        lda     $c6
        pha
        plb
        longa
        ldy     $c4
        ldx     #$0100
        lda     #$006b
        sta     $b0
        lda     #$0220
        sta     $b2
        jsr     L_80CE68
        shorta
        lda     $ca
        pha
        plb
        longa
        ldx     $c8
        lda     #$00bb
        sta     $b0
        ldy     #$0400
        lda     #$5800
        jsr     L_80CEAC
        plb
        plp
        rts

; ------------------------------------------------------------------------------

; [ L_80CE1C ]  $80CE1C

L_80CE1C:
        lda     a:$0000,y
        beq     @skipIfVar0000Zero
        clc
        adc     $b0
@skipIfVar0000Zero:
        sta     $7fb800,x
        inx
        inx
        iny
        iny
        dec     $b2
        bne     L_80CE1C
        rts

; ------------------------------------------------------------------------------

; [ L_80CE31 ]  $80CE31
; the same as L_80CE1C for the buffer at $7f:b000. not called by anything

L_80CE31:
.a16
.i16
        lda     a:$0000,y
        beq     @skip
        clc
        adc     $b0
@skip:
        sta     $7fb000,x
        inx
        inx
        iny
        iny
        dec     $b2
        bne     L_80CE31
        rts

; ------------------------------------------------------------------------------

; [ L_80CE46 ]  $80CE46

L_80CE46:
.a16
        jsr     L_80CE92
        clc
@countLoop:
        lda     a:$0000,y
        beq     @skipIfVar0000Zero
        adc     $b0
@skipIfVar0000Zero:
        sta     $7fb012,x
        eor     $08d8
        sta     $7fb02c,x
        txa
        adc     #$0040
        tax
        iny
        iny
        dec     $b2
        bne     @countLoop
        rts

; ------------------------------------------------------------------------------

; [ L_80CE68 ]  $80CE68

L_80CE68:
        jsr     L_80CE92
        clc
@countLoop:
        lda     a:$0000,y
        beq     @skipIfVar0000Zero
        adc     $b0
@skipIfVar0000Zero:
        sta     $7fb002,x
        sta     $7fb022,x
        eor     $08d8
        sta     $7fb01c,x
        sta     $7fb03c,x
        txa
        adc     #$0040
        tax
        iny
        iny
        dec     $b2
        bne     @countLoop
        rts

; ------------------------------------------------------------------------------

; [ L_80CE92 ]  $80CE92

L_80CE92:
        phx
        pei     ($b2)
        lda     #$0000
@countLoop:
        sta     $7fb000,x
        inx
        inx
        dec     $b2
        bne     @countLoop
        pla
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     $b2
        plx
        rts

; ------------------------------------------------------------------------------

; [ L_80CEAC ]  $80CEAC

L_80CEAC:
        sta     hVMADDL
@countLoop:
        lda     a:$0000,x
        beq     @skipIfVar0000Zero
        clc
        adc     $b0
@skipIfVar0000Zero:
        sta     hVMDATAL
        inx
        inx
        dey
        bne     @countLoop
        rts
