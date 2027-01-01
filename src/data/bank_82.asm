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

BgTiles_828000:
        .incbin "assets/gfx/828000.lz"
BgMap_828495:
        .incbin "assets/gfx/828495.map"
BgPal_828B95:
        .incbin "assets/gfx/828B95.pal"
        .incbin "assets/data/bank_82/828000.bin", $0bd5, $035a
SignMaps:
        .incbin "assets/data/bank_82/828000.bin", $0f2f, $0002
        .incbin "assets/data/bank_82/828000.bin", $0f31, $0026
        .incbin "assets/data/bank_82/828000.bin", $0f57, $0002
        .incbin "assets/data/bank_82/828000.bin", $0f59, $0c12
; compressed graphics: large lettering
; 1588 bytes, 2560 unpacked. preview: assets/gfx/829B6B.png
Gfx_829B6B:
        .incbin "assets/gfx/829B6B.lz"
ResultTextPal:
        .incbin "assets/data/bank_82/828000.bin", $219f, $0020
; compressed graphics: large lettering
; 1109 bytes, 2048 unpacked. preview: assets/gfx/82A1BF.png
Gfx_82A1BF:
        .incbin "assets/gfx/82A1BF.lz"
DrawTextPal:
        .incbin "assets/data/bank_82/828000.bin", $2614, $0020
; compressed graphics: sprites: characters, balls, effects, HURRY, PAUSE
; 11467 bytes, 16384 unpacked. preview: assets/gfx/82A634.png
Gfx_82A634:
        .incbin "assets/gfx/82A634.lz"
FallingMonsterPals:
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
; compressed graphics: lever and button of the tutorial
; 1001 bytes, 1536 unpacked ($480 are loaded). preview: assets/gfx/82D645.png
Gfx_82D645:
        .incbin "assets/gfx/82D645.lz"
; palette of the lever and button
TutorialObjPal:
        .incbin "assets/data/bank_82/828000.bin", $5a2e, $0020
; compressed graphics: tutorial text, 2-bit tiles. 5159 bytes, 5280 unpacked. preview: assets/gfx/82DA4E.png
; Gfx_82DA4E, built from assets/text/tutorial.png
        .include "build/tutorial/font_slot.inc"
; TutorialMaps: tilemaps of the messages, the title and the window
        .include "build/tutorial/maps_slot.inc"
; colors 1-3 of the tutorial text
TutorialTextPal:
        .incbin "assets/data/bank_82/828000.bin", $7333, $0006
; compressed graphics: characters
; 2787 bytes, 4096 unpacked. preview: assets/gfx/82F339.png
BossGfx:
        .incbin "assets/gfx/82F339.lz"
; colors of Super Drunk
BossPal:
        .incbin "assets/data/bank_82/828000.bin", $7e1c, $0040
; and after the last hit
BossBluePal:
        .incbin "assets/data/bank_82/828000.bin", $7e5c, $00b0
