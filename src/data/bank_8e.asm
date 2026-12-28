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

D_8E8000:
        .incbin "assets/data/bank_8e/8e8000.bin", $0000, $03b6
; compressed graphics: title logo
; 7165 bytes, 7840 unpacked. preview: assets/gfx/8E83B6.png
Gfx_8E83B6:
        .incbin "assets/gfx/8E83B6.lz"
D_8E9FB3:
        .incbin "assets/data/bank_8e/8e8000.bin", $1fb3, $0280
D_8EA233:
        .incbin "assets/data/bank_8e/8e8000.bin", $2233, $0020
; compressed graphics: outline art
; 3641 bytes, 3744 unpacked. preview: assets/gfx/8EA253.png
Gfx_8EA253:
        .incbin "assets/gfx/8EA253.lz"
D_8EB08C:
        .incbin "assets/data/bank_8e/8e8000.bin", $308c, $0700
D_8EB78C:
        .incbin "assets/data/bank_8e/8e8000.bin", $378c, $0020
; compressed graphics: scenery
; 941 bytes, 1632 unpacked. preview: assets/gfx/8EB7AC.png
Gfx_8EB7AC:
        .incbin "assets/gfx/8EB7AC.lz"
D_8EBB59:
        .incbin "assets/data/bank_8e/8e8000.bin", $3b59, $0150
D_8EBCA9:
        .incbin "assets/data/bank_8e/8e8000.bin", $3ca9, $0800
D_8EC4A9:
        .incbin "assets/data/bank_8e/8e8000.bin", $44a9, $0020
D_8EC4C9:
        .incbin "assets/data/bank_8e/8e8000.bin", $44c9
; unused space, holds the menu font if an edit makes it outgrow bank $89
        .include "build/text/font_overflow.inc"
; holds the credits if an edit makes them outgrow bank $8F
        .include "build/credits/overflow.inc"
