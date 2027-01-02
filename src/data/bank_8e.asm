; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: bank_8e.asm                                                          |
; |                                                                            |
; | description: Graphics and tilemaps (raw data)                              |
; +----------------------------------------------------------------------------+

.segment "bank_8e"

; ------------------------------------------------------------------------------

; $8E8000-$8EFFFF (32768 bytes, trailing $ff padding is trimmed)

; compressed graphics: speech bubble of the menus
; 62 bytes, 192 unpacked. preview: assets/gfx/8E8000.png
        packed_gfx Gfx_8E8000, "8E8000"
; its tilemaps, see MenuBoxTbl
MenuBoxMaps:
        .incbin "assets/data/bank_8e/8e8000.bin", $003e, $0378
; compressed graphics: title logo
; 7840 bytes unpacked (245 tiles). Gfx_8E83B6, its tilemap (20x16) and palette
; are built from assets/title/logo.png
        .include "build/title/logo_slot.inc"
TitleLogoMap:
        .incbin "build/title/logo_map.bin"
TitleLogoPalette:
        .incbin "build/title/logo_palette.bin"
; compressed graphics: outline art
; 3641 bytes, 3744 unpacked. preview: assets/gfx/8EA253.png
        packed_gfx Gfx_8EA253, "8EA253"
CurtainMap:
        .incbin "assets/data/bank_8e/8e8000.bin", $308c, $0700
CurtainPal:
        .incbin "assets/data/bank_8e/8e8000.bin", $378c, $0020
; compressed graphics: scenery
; 941 bytes, 1632 unpacked. preview: assets/gfx/8EB7AC.png
        packed_gfx Gfx_8EB7AC, "8EB7AC"
NightHouseMap:
        .incbin "assets/data/bank_8e/8e8000.bin", $3b59, $0150
NightStarsMap:
        .incbin "assets/data/bank_8e/8e8000.bin", $3ca9, $0800
NightHousePal:
        .incbin "assets/data/bank_8e/8e8000.bin", $44a9, $0020
; NightHousePal with the lights in the house off
NightHouseDarkPal:
        .incbin "assets/data/bank_8e/8e8000.bin", $44c9
; unused space, holds the menu font if an edit makes it outgrow bank $89
        .include "build/text/font_overflow.inc"
; holds the credits if an edit makes them outgrow bank $8F
        .include "build/credits/overflow.inc"
; edited title screen data that no longer fits its place
        .include "build/title/overflow.inc"
; tutorial text that no longer fits bank $82
        .include "build/tutorial/overflow.inc"
; sound streams that had to make room for edited samples
        .include "build/sound/overflow.inc"
; colors of the arrow for each background
        .include "build/graphics/arrow_colors.inc"
; and edited graphics
GfxSlot_end_8E:
        .incbin "build/graphics/end_8E.bin"
