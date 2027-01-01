; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: bank_8a.asm                                                          |
; |                                                                            |
; | description: Palettes and tilemaps (raw data)                              |
; +----------------------------------------------------------------------------+

.segment "bank_8a"

; ------------------------------------------------------------------------------

; $8A8000-$8AFFFF (32768 bytes, trailing $ff padding is trimmed)

; compressed graphics: round background art
; 21275 bytes, 25312 unpacked. preview: assets/gfx/8A8000.png
Gfx_8A8000:
        .incbin "assets/gfx/8A8000.lz"
TreasureMap:
        .incbin "assets/data/bank_8a/8a8000.bin", $531b, $0270
EndingGrassMap:
        .incbin "assets/data/bank_8a/8a8000.bin", $558b, $0080
FallingBookMap:
        .incbin "assets/data/bank_8a/8a8000.bin", $560b, $0060
EndingNightMap:
        .incbin "assets/data/bank_8a/8a8000.bin", $566b, $0038
EndingLauncherMap:
        .incbin "assets/data/bank_8a/8a8000.bin", $56a3, $0038
; the row of monsters, two pictures of 18x3 tiles
ParadeMap1:
        .incbin "assets/data/bank_8a/8a8000.bin", $56db, $006c
ParadeMap2:
        .incbin "assets/data/bank_8a/8a8000.bin", $5747, $06e8
EndingBagMap:
        .incbin "assets/data/bank_8a/8a8000.bin", $5e2f, $001e
TreasurePal:
        .incbin "assets/data/bank_8a/8a8000.bin", $5e4d, $0020
EndingNightPal:
        .incbin "assets/data/bank_8a/8a8000.bin", $5e6d, $0040
EndingNightPal2:
        .incbin "assets/data/bank_8a/8a8000.bin", $5ead, $0020
FallingBookPal:
        .incbin "assets/data/bank_8a/8a8000.bin", $5ecd, $0020
ParadePal:
        .incbin "assets/data/bank_8a/8a8000.bin", $5eed, $0080
PanelPal:
        .incbin "assets/data/bank_8a/8a8000.bin", $5f6d, $0020
BookPal:
        .incbin "assets/data/bank_8a/8a8000.bin", $5f8d, $0020
; compressed graphics: stars
; 242 bytes, 352 unpacked. preview: assets/gfx/8ADFAD.png
Gfx_8ADFAD:
        .incbin "assets/gfx/8ADFAD.lz"
; two tilemaps of 32x32 tiles, shown in turn
TitleStarMaps:
        .incbin "assets/data/bank_8a/8a8000.bin", $609f, $1000
TitleStarPals:
        .incbin "assets/data/bank_8a/8a8000.bin", $709f, $0040
; compressed graphics: unknown format (possibly a tilemap)
; 1901 bytes, 4672 unpacked. preview: assets/gfx/8AF0DF.png
Gfx_8AF0DF:
        .incbin "assets/gfx/8AF0DF.lz"
; mode 7 tilemap, 32x28 tiles
TaitoLogoMap:
        .incbin "assets/data/bank_8a/8a8000.bin", $784c, $0380
TaitoLogoPal:
        .incbin "assets/data/bank_8a/8a8000.bin", $7bcc, $0012
TaitoTextPal:
        .incbin "assets/data/bank_8a/8a8000.bin", $7bde
