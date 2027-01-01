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

        packed_gfx BgTiles_828000, "828000"
BgMap_828495:
        .incbin "build/graphics/828495.bin"
BgPal_828B95:
        .incbin "build/graphics/828B95.bin"
; compressed graphics: signs, like ROUND and READY (2-bit tiles)
        packed_gfx SignTiles, "828BB5"
SignMaps:
        .incbin "build/graphics/828F2F.bin"
; colors 28-31
SignPal:
        .incbin "build/graphics/829B63.bin"
; compressed graphics: large lettering
; 1588 bytes, 2560 unpacked. preview: assets/gfx/829B6B.png
        packed_gfx Gfx_829B6B, "829B6B"
ResultTextPal:
        .incbin "assets/data/bank_82/828000.bin", $219f, $0020
; compressed graphics: large lettering
; 1109 bytes, 2048 unpacked. preview: assets/gfx/82A1BF.png
        packed_gfx Gfx_82A1BF, "82A1BF"
DrawTextPal:
        .incbin "assets/data/bank_82/828000.bin", $2614, $0020
; compressed graphics: sprites: characters, balls, effects, HURRY, PAUSE
; 11467 bytes, 16384 unpacked. preview: assets/gfx/82A634.png
        packed_gfx Gfx_82A634, "82A634"
FallingMonsterPals:
        .incbin "assets/data/bank_82/828000.bin", $52ff, $0080
; palette
ObjPal4:
        .incbin "build/graphics/82D37F.bin"
; palette
ObjPalBub:
        .incbin "build/graphics/82D39F.bin"
; palette
ObjPal7:
        .incbin "build/graphics/82D3BF.bin"
; compressed graphics: digits and letters of the score
        packed_gfx ScoreTiles, "82D3DF"
        .incbin "assets/data/bank_82/828000.bin", $55e5, $0060
; compressed graphics: lever and button of the tutorial
; 1001 bytes, 1536 unpacked ($480 are loaded). preview: assets/gfx/82D645.png
        packed_gfx Gfx_82D645, "82D645"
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
        packed_gfx BossGfx, "82F339"
; colors of Super Drunk
BossPal:
        .incbin "build/graphics/82FE1C.bin"
; and after the last hit
BossBluePal:
        .incbin "build/graphics/82FE5C.bin"
; compressed graphics: gems for rounds won, two boards
        packed_gfx WinGemTiles, "82FE7C"
        .incbin "assets/data/bank_82/828000.bin", $7ee4, $0028
; unused space, holds edited graphics that outgrow their place
GfxSlot_end_82:
        .incbin "build/graphics/end_82.bin"
