; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: bank_89.asm                                                          |
; |                                                                            |
; | description: Palettes and menu text tilemaps (raw data)                    |
; +----------------------------------------------------------------------------+

.segment "bank_89"

; ------------------------------------------------------------------------------

; $898000-$89FFFF (32768 bytes, trailing $ff padding is trimmed)

; compressed graphics: unknown format (noise as 4bpp)
; 10957 bytes, 12384 unpacked. preview: assets/gfx/898000.png
Gfx_898000:
        .incbin "assets/gfx/898000.lz"
; tilemaps of the intro, 20x20 tiles each
IntroMaps:
        .incbin "assets/data/bank_89/898000.bin", $2acd, $15e0
; the background behind "IN" (which is sprites), two pictures drawn in turn
IntroInMaps:
        .incbin "assets/data/bank_89/898000.bin", $40ad, $0960
IntroBubPal:
        .incbin "assets/data/bank_89/898000.bin", $4a0d, $0028
IntroBobPal:
        .incbin "assets/data/bank_89/898000.bin", $4a35, $0028
; compressed graphics: two tiles
; 44 bytes, 64 unpacked. preview: assets/gfx/89CA5D.png
Gfx_89CA5D:
        .incbin "assets/gfx/89CA5D.lz"
MenuPatternMap:
        .incbin "assets/data/bank_89/898000.bin", $4a89, $0020
MenuPatternPal:
        .incbin "assets/data/bank_89/898000.bin", $4aa9, $0008
; compressed graphics: title text and dragons
; 3445 bytes, 5120 unpacked. preview: assets/gfx/89CAB1.png
Gfx_89CAB1:
        .incbin "assets/gfx/89CAB1.lz"
TitleSpritePals:
        .incbin "assets/data/bank_89/898000.bin", $5826, $0060
; menu font, 2-bit tiles. 8416 bytes unpacked.
; Gfx_89D886, built from assets/text/menu_font.png
        .include "build/text/font_slot.inc"
; tilemap rectangles: one per character or whole sentence. The sentences come
; from assets/text/menu_text.txt
TextMaps:
        .incbin "build/text/text_maps.bin"
MenuTextPal:
        .incbin "assets/data/bank_89/898000.bin", $7ddf, $0010
RankingBlinkPal:
        .incbin "assets/data/bank_89/898000.bin", $7def
