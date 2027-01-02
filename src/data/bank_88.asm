; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: bank_88.asm                                                          |
; |                                                                            |
; | description: Graphics and palettes (raw data)                              |
; +----------------------------------------------------------------------------+

.segment "bank_88"

; ------------------------------------------------------------------------------

; $888000-$88FFFF (32768 bytes, trailing $ff padding is trimmed)

        packed_gfx BgTiles_888000, "888000"
BoxMap_88838B:
        .incbin "build/graphics/88838B.bin"
BgPal_8885CB:
        .incbin "build/graphics/8885CB.bin"
        packed_gfx BgTiles_88860B, "88860B"
PillarMap_88865F:
        .incbin "build/graphics/88865F.bin"
BgPal_888681:
        .incbin "assets/gfx/888681.pal"
        packed_gfx BgTiles_8886E1, "8886E1"
CeilingMap_8887AA:
        .incbin "build/graphics/8887AA.bin"
        .incbin "assets/data/bank_88/888000.bin", $080a, $0060
        packed_gfx BgTiles_88886A, "88886A"
BgMap_888B10:
        .incbin "build/graphics/888B10.bin"
BgPal_889310:
        .incbin "build/graphics/889310.bin"
        packed_gfx BgTiles_889350, "889350"
BoxMap_88975C:
        .incbin "build/graphics/88975C.bin"
BgPal_88999C:
        .incbin "build/graphics/88999C.bin"
        packed_gfx BgTiles_8899DC, "8899DC"
PillarMap_889A85:
        .incbin "build/graphics/889A85.bin"
BgPal_889AA7:
        .incbin "assets/gfx/889AA7.pal"
        packed_gfx BgTiles_889B07, "889B07"
CeilingMap_889BA1:
        .incbin "build/graphics/889BA1.bin"
        .incbin "assets/data/bank_88/888000.bin", $1c01, $0060
        packed_gfx BgTiles_889C61, "889C61"
BgMap_88A179:
        .incbin "build/graphics/88A179.bin"
BgPal_88A879:
        .incbin "build/graphics/88A879.bin"
; graphics: bubbles, 8-bit tiles. 1536 bytes per cell value (1-12), each with
; 4 images of 24x16 pixels shifted right by 0, 2, 4 and 6
BallTiles:
        .incbin "build/graphics/88A8B9.bin"
        .incbin "assets/data/bank_88/888000.bin", $76b9, $0080
; palettes of the Super Drunk bubble (cell value 12), copied to colors 64-79.
; UpdateBossBubbleColors counts from here: +$000 at round start, +$100 flash after a
; hit, then by health +$180 (9-12), +$1a0 (5-8), +$1c0 (1-4), +$1e0 (0)
ObjPalBoss:
        .incbin "assets/gfx/88F739.pal"
        .incbin "assets/data/bank_88/888000.bin", $7759, $0060
; palette
ObjPal0:
        .incbin "build/graphics/88F7B9.bin"
; palette
ObjPal1:
        .incbin "build/graphics/88F7D9.bin"
; palette
ObjPal2:
        .incbin "build/graphics/88F7F9.bin"
; palette
ObjPal3:
        .incbin "build/graphics/88F819.bin"
; +$100: hit flash
BossBubbleFlashPal:
        .incbin "assets/data/bank_88/888000.bin", $7839, $0020
; three palettes for LoadStageSpritePal, which is never called
UnusedStagePals:
        .incbin "assets/data/bank_88/888000.bin", $7859, $0060
; +$180: by health, four palettes of 32 bytes
BossBubbleHealthPals:
        .incbin "assets/data/bank_88/888000.bin", $78b9, $0747
