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

; music of a normal round, a match, round 100 and survival
RoundMusic:
        ROUND_MUSIC_TABLE               ; from assets/sound/round_music.txt
; one word per block of rounds: background number + 1
; blocks: rounds 1-8, then seven rounds each (9-15, 16-22, ... 93-99)
RoundBackgroundTbl:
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
        .faraddr BoxMap_86840B, BoxMap_86864B   ; bg 0
        .faraddr BoxMap_8698F2, BoxMap_86D512   ; bg 1
        .faraddr BoxMap_86AEBD, BoxMap_86864B   ; bg 2
        .faraddr BoxMap_86C0C2, BoxMap_86864B   ; bg 3
        .faraddr BoxMap_86D2D2, BoxMap_86864B   ; bg 4
        .faraddr BoxMap_86E709, BoxMap_86864B   ; bg 5
        .faraddr BoxMap_878316, BoxMap_86864B   ; bg 6
        .faraddr BoxMap_87953B, BoxMap_86864B   ; bg 7
        .faraddr BoxMap_87A79A, BoxMap_86864B   ; bg 8
        .faraddr BoxMap_87BB53, BoxMap_86864B   ; bg 9
        .faraddr BoxMap_87CD54, BoxMap_86864B   ; bg 10
        .faraddr BoxMap_87DF71, BoxMap_86864B   ; bg 11
        .faraddr BoxMap_88838B, BoxMap_86864B   ; bg 12
        .faraddr BoxMap_88975C, BoxMap_86864B   ; bg 13
        .faraddr BoxMap_87DF71, BoxMap_86864B   ; bg 14
        .faraddr BoxMap_86E709, BoxMap_86864B   ; bg 15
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
; tilemaps of the ceiling that comes down: 12x2 tiles of solid ceiling, then 12x2 tiles with
; its lower edge. one pointer per background:
; one board, two boards
CeilingMapTbl:
        .faraddr CeilingMap_868B13, CeilingMap_868B13   ; bg 0
        .faraddr CeilingMap_869E7F, CeilingMap_869E7F   ; bg 1
        .faraddr CeilingMap_86B2CD, CeilingMap_86B2CD   ; bg 2
        .faraddr CeilingMap_86C4CC, CeilingMap_86C4CC   ; bg 3
        .faraddr CeilingMap_86D966, CeilingMap_86D966   ; bg 4
        .faraddr CeilingMap_86EADC, CeilingMap_869E7F   ; bg 5
        .faraddr CeilingMap_8786DF, CeilingMap_8786DF   ; bg 6
        .faraddr CeilingMap_8798F2, CeilingMap_869E7F   ; bg 7
        .faraddr CeilingMap_87ABBE, CeilingMap_869E7F   ; bg 8
        .faraddr CeilingMap_87BF70, CeilingMap_869E7F   ; bg 9
        .faraddr CeilingMap_87D11D, CeilingMap_87D11D   ; bg 10
        .faraddr CeilingMap_87E3E2, CeilingMap_87E3E2   ; bg 11
        .faraddr CeilingMap_8887AA, CeilingMap_869E7F   ; bg 12
        .faraddr CeilingMap_889BA1, CeilingMap_889BA1   ; bg 13
        .faraddr CeilingMap_87E3E2, CeilingMap_889BA1   ; bg 14
        .faraddr CeilingMap_86EADC, CeilingMap_889BA1   ; bg 15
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
        .faraddr PillarMap_868975, PillarMap_868975   ; bg 0
        .faraddr PillarMap_869C66, PillarMap_86D7E8   ; bg 1
        .faraddr PillarMap_86B1BD, PillarMap_868975   ; bg 2
        .faraddr PillarMap_86C3A1, PillarMap_868975   ; bg 3
        .faraddr PillarMap_86D7E8, PillarMap_868975   ; bg 4
        .faraddr PillarMap_86E9AF, PillarMap_868975   ; bg 5
        .faraddr PillarMap_8785C2, PillarMap_868975   ; bg 6
        .faraddr PillarMap_8797E2, PillarMap_868975   ; bg 7
        .faraddr PillarMap_87AAC6, PillarMap_868975   ; bg 8
        .faraddr PillarMap_87BE2D, PillarMap_868975   ; bg 9
        .faraddr PillarMap_87D000, PillarMap_868975   ; bg 10
        .faraddr PillarMap_87E26F, PillarMap_868975   ; bg 11
        .faraddr PillarMap_88865F, PillarMap_868975   ; bg 12
        .faraddr PillarMap_889A85, PillarMap_868975   ; bg 13
        .faraddr PillarMap_87E26F, PillarMap_868975   ; bg 14
        .faraddr PillarMap_86E9AF, PillarMap_868975   ; bg 15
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
BackgroundStyleTbl:
        .incbin "assets/data/bank_80/80c539.bin", $0446

; ------------------------------------------------------------------------------

; [ LoadRoundBackground ]  $80C99F
; picks the background for the round or mode, and loads its graphics, colors and tilemaps

LoadRoundBackground:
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
        lda     .loword(RoundBackgroundTbl),y
        dec     a
@join:
        sta     $b0
.if ArrowByBackground
        jsr     LoadArrowColors
.endif
        lda     wTwoBoards
        lsr     a
        adc     $b0
        adc     $b0
        tay
        lda     .loword(BackgroundStyleTbl),y
        pha
        and     #$0003
        sta     wBackgroundStyle
        pla
        and     #$0010
        xba
        asl     a
        asl     a
        sta     wPillarFlip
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
        jsr     LoadPlayfieldGfx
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
        jsr     LoadRoundPalettes
        ply
        lda     .loword(BoxMapTbl),y
        sta     $c0
        lda     .loword(BoxMapTbl+2),y
        sta     $c2
        lda     .loword(PillarMapTbl),y
        sta     $c4
        lda     .loword(PillarMapTbl+2),y
        sta     $c6
        lda     .loword(BgSceneMapTbl),y
        sta     $c8
        lda     .loword(BgSceneMapTbl+2),y
        sta     $ca
        jsl     PrepareSceneMap
        lda     .loword(CeilingMapTbl),y
        sta     wCeilingMap
        lda     .loword(CeilingMapTbl+2),y
        sta     wCeilingMap+2
        stz     wCeilingMapRow
        stz     wCeilingMapRow+2
        stz     wCeilingRow
        stz     wCeilingRow+2
        jsr     LoadPlayfieldMaps
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ LoadPlayfieldGfx ]  $80CAB6

; decompresses the graphics of the round into video memory
LoadPlayfieldGfx:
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
        lda     #^LauncherTiles
        pha
        plb
        longai
        ldx     #.loword(LauncherTiles)
        ldy     #$0330
        lda     #$0040
        jsr     CopyWordsToVram
        shorta
        lda     #^ScoreTiles
        pha
        plb
        longa
        ldx     #.loword(ScoreTiles)
        ldy     #$01a0
        lda     #$0e60
        jsr     UnpackToVramKeep
        shorta
        lda     #^SignTiles
        pha
        plb
        longa
        ldx     #.loword(SignTiles)
        ldy     #$0260
        lda     #$0380
        jsr     UnpackToVramKeep
        shorta
        lda     $c2
        pha
        plb
        longa
        ldx     $c0
        ldy     #$0500
        lda     #$0960
        jsr     UnpackToVramKeep
        shorta
        lda     $c6
        pha
        plb
        longa
        ldx     $c4
        ldy     #$0140
        lda     #$1000
        jsr     UnpackToVramKeep
        shorta
        lda     $ca
        pha
        plb
        longa
        ldx     $c8
        ldy     #$0380
        lda     #$05e0
        jsr     UnpackToVramKeep
        shorta
        lda     $ce
        pha
        plb
        longa
        ldx     $cc
        ldy     #$0180
        lda     #$1140
        jsr     UnpackToVramKeep
        plb
        plp
        rts
@ifTwoBoardsNonZero:
        shorta
        lda     #$80
        sta     hVMAIN
        lda     #^LauncherTiles
        pha
        plb
        longai
        ldx     #.loword(LauncherTiles)
        ldy     #$0330
        lda     #$0040
        jsr     CopyWordsToVram
        shorta
        lda     #^ScoreTiles
        pha
        plb
        longa
        ldx     #.loword(ScoreTiles)
        ldy     #$0180
        lda     #$0c00
        jsr     UnpackToVramKeep
        shorta
        lda     #^WinGemTiles
        pha
        plb
        longa
        ldx     #.loword(WinGemTiles)
        ldy     #$0040
        lda     #$0ca0
        jsr     UnpackToVramKeep
        shorta
        lda     #^AttackGaugeTiles
        pha
        plb
        longa
        ldx     #.loword(AttackGaugeTiles)
        ldy     #$0080
        lda     #$0e40
        jsr     UnpackToVramKeep
        shorta
        lda     #^SignTiles
        pha
        plb
        longa
        ldx     #.loword(SignTiles)
        ldy     #SignWords
        lda     #$0380
        jsr     UnpackToVramKeep
        shorta
        lda     $c2
        pha
        plb
        longa
        ldx     $c0
        ldy     #$0380
        lda     #$0880
        jsr     UnpackToVramKeep
        shorta
        lda     $c6
        pha
        plb
        longa
        ldx     $c4
        ldy     #$00c0
        lda     #$0d80
        jsr     UnpackToVramKeep
        shorta
        lda     $ca
        pha
        plb
        longa
        ldx     $c8
        ldy     #$02a0
        lda     #$05e0
        jsr     UnpackToVramKeep
        shorta
        lda     #^TotalPlateGfx
        pha
        plb
        longa
        ldx     #.loword(TotalPlateGfx)
        ldy     #$0140
        lda     #$0ec0
        jsr     UnpackVersusGfx
        plb
        plp
        rts

; ------------------------------------------------------------------------------

; [ CopyWordsToVram ]  $80CC0B
; copies Y words from X (in the current data bank) to VRAM address A

CopyWordsToVram:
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

; [ UnpackToVramKeep ]  $80CC1A
; the same as UnpackToVram, but keeps $c0-$cf

UnpackToVramKeep:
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

; [ UnpackVersusGfx ]  $80CC81
; unpacks graphics of the versus display (vs_hud.asm) from X to $7f:f400. keeps $c0-$cf

UnpackVersusGfx:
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

; [ LoadRoundPalettes ]  $80CCC5

; colors of the round, copied to wPalBuf
LoadRoundPalettes:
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
        jsr     CopyPaletteWords
        shorta
        lda     $c2
        pha
        plb
        longa
        ldx     $c0
        ldy     #$0040
        lda     #$0020
        jsr     CopyPaletteWords
        shorta
        lda     $ca
        pha
        plb
        longa
        ldx     $c8
        ldy     #$0000
        lda     #$0020
        jsr     CopyPaletteWords
        shorta
        lda     #^SignPal
        pha
        plb
        longa
        ldx     #.loword(SignPal)
        ldy     #$0038
        lda     #$0004
        jsr     CopyPaletteWords
        plb
        plp
        rts

; ------------------------------------------------------------------------------

; [ CopyPaletteWords ]  $80CD17
; copies A colors from X (in the current data bank) to wPalBuf + Y

CopyPaletteWords:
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

; [ LoadPlayfieldMaps ]  $80CD28

; builds the tilemaps of the box and the scenery
LoadPlayfieldMaps:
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
        jsr     CopyMapToVram
        lda     $c0
        clc
        adc     #$0040
        tax
        ldy     #$0060
        lda     #$5fa0
        jsr     CopyMapToVram
        lda     $c0
        clc
        adc     #$0100
        tay
        ldx     #$0040
        lda     #$00a0
        sta     $b2
        jsr     CopyBoxFloor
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
        jsr     DrawPillars1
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
        jsr     CopyMapToVram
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
        jsr     CopyMapToVram
        lda     $c0
        clc
        adc     #$0040
        tax
        ldy     #$0060
        lda     #$5fa0
        jsr     CopyMapToVram
        lda     $c0
        clc
        adc     #$0100
        tay
        ldx     #$0040
        lda     #$00a0
        sta     $b2
        jsr     CopyBoxFloor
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
        jsr     DrawPillars2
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
        jsr     CopyMapToVram
        plb
        plp
        rts

; ------------------------------------------------------------------------------

; [ CopyBoxFloor ]  $80CE1C
; copies $b2 words of the floor of the box, where the launcher stands, to the buffer at
; $7f:b800, adding $b0. PlayfieldVBlank sends it, because the wheel in it turns

CopyBoxFloor:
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
        bne     CopyBoxFloor
        rts

; ------------------------------------------------------------------------------

; [ UnusedCopyBoxFloor ]  $80CE31
; the same as CopyBoxFloor for the buffer at $7f:b000. not called by anything

UnusedCopyBoxFloor:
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
        bne     UnusedCopyBoxFloor
        rts

; ------------------------------------------------------------------------------

; [ DrawPillars1 ]  $80CE46
; draws the side pillars for one board: the left one, and its mirror image

DrawPillars1:
.a16
        jsr     ClearPillarRows
        clc
@countLoop:
        lda     a:$0000,y
        beq     @skipIfVar0000Zero
        adc     $b0
@skipIfVar0000Zero:
        sta     $7fb012,x
        eor     wPillarFlip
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

; [ DrawPillars2 ]  $80CE68
; the same for two boards

DrawPillars2:
        jsr     ClearPillarRows
        clc
@countLoop:
        lda     a:$0000,y
        beq     @skipIfVar0000Zero
        adc     $b0
@skipIfVar0000Zero:
        sta     $7fb002,x
        sta     $7fb022,x
        eor     wPillarFlip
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

; [ ClearPillarRows ]  $80CE92
; clears $b2 words of the buffer and makes $b2 the number of rows

ClearPillarRows:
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

; [ CopyMapToVram ]  $80CEAC
; copies Y tilemap words from X (in the current data bank) to VRAM address A, adding $b0 to
; each one that is not 0

CopyMapToVram:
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
