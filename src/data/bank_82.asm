; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: bank_82.asm                                                          |
; |                                                                            |
; | description: Graphics, palettes and tilemaps (raw data)                    |
; +----------------------------------------------------------------------------+

.segment "bank_82"

; ------------------------------------------------------------------------------

; $828000-$82FFFF (32768 bytes, trailing $ff padding is trimmed)

D_828000:
BgTiles_828000:
        .incbin "assets/gfx/828000.lz"
BgMap_828495:
        .incbin "assets/gfx/828495.map"
BgPal_828B95:
        .incbin "assets/gfx/828B95.pal"
        .incbin "assets/data/bank_82/828000.bin", $0bd5, $035a
D_828F2F:
        .incbin "assets/data/bank_82/828000.bin", $0f2f, $0002
D_828F31:
        .incbin "assets/data/bank_82/828000.bin", $0f31, $0026
D_828F57:
        .incbin "assets/data/bank_82/828000.bin", $0f57, $0002
D_828F59:
        .incbin "assets/data/bank_82/828000.bin", $0f59, $0c12
; compressed graphics: large lettering
; 1588 bytes, 2560 unpacked. preview: assets/gfx/829B6B.png
Gfx_829B6B:
        .incbin "assets/gfx/829B6B.lz"
D_82A19F:
        .incbin "assets/data/bank_82/828000.bin", $219f, $0020
; compressed graphics: large lettering
; 1109 bytes, 2048 unpacked. preview: assets/gfx/82A1BF.png
Gfx_82A1BF:
        .incbin "assets/gfx/82A1BF.lz"
D_82A614:
        .incbin "assets/data/bank_82/828000.bin", $2614, $0020
; compressed graphics: sprites: characters, balls, effects, HURRY, PAUSE
; 11467 bytes, 16384 unpacked. preview: assets/gfx/82A634.png
Gfx_82A634:
        .incbin "assets/gfx/82A634.lz"
D_82D2FF:
        .incbin "assets/data/bank_82/828000.bin", $52ff, $0080
; palette
ObjPal4:
        .incbin "assets/gfx/82D37F.pal"
; palette
ObjPalBub:
        .incbin "assets/gfx/82D39F.pal"
; palette
ObjPal7:
        .incbin "assets/gfx/82D3BF.pal"
        .incbin "assets/data/bank_82/828000.bin", $53df, $0266
; compressed graphics: launcher parts
; 1001 bytes, 1536 unpacked. preview: assets/gfx/82D645.png
Gfx_82D645:
        .incbin "assets/gfx/82D645.lz"
D_82DA2E:
        .incbin "assets/data/bank_82/828000.bin", $5a2e, $0020
; compressed graphics: line-art characters (bit depth unconfirmed)
; tutorial text, 2-bit tiles. 5159 bytes, 5280 unpacked. preview: assets/gfx/82DA4E.png
Gfx_82DA4E:
        .incbin "assets/gfx/82DA4E.lz"
TutorialMaps:
        .incbin "assets/data/bank_82/828000.bin", $6e75, $04be
D_82F333:
        .incbin "assets/data/bank_82/828000.bin", $7333, $0002
D_82F335:
        .incbin "assets/data/bank_82/828000.bin", $7335, $0002
D_82F337:
        .incbin "assets/data/bank_82/828000.bin", $7337, $0002
; compressed graphics: characters
; 2787 bytes, 4096 unpacked. preview: assets/gfx/82F339.png
Gfx_82F339:
        .incbin "assets/gfx/82F339.lz"
D_82FE1C:
        .incbin "assets/data/bank_82/828000.bin", $7e1c, $0040
D_82FE5C:
        .incbin "assets/data/bank_82/828000.bin", $7e5c, $00b0
