; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: bank_83.asm                                                          |
; |                                                                            |
; | description: Graphics, palettes and tilemaps (raw data)                    |
; +----------------------------------------------------------------------------+

.segment "bank_83"

; ------------------------------------------------------------------------------

; $838000-$83FFFF (32768 bytes, trailing $ff padding is trimmed)

D_838000:
        .incbin "assets/data/bank_83/838000.bin", $0000, $03a2
; graphics: bubble shape, 8-bit tiles, 4 pre-shifted images (0 = opaque)
BallMask:
        .incbin "assets/data/bank_83/838000.bin", $03a2, $0600
; graphics: 4-bit tiles of the launcher and its wheel, loaded at VRAM $0040
LauncherTiles:
        .incbin "assets/data/bank_83/838000.bin", $09a2, $0660
; graphics: launcher wheel, 24 frames of 14 tilemap words
WheelMaps:
        .incbin "assets/data/bank_83/838000.bin", $1002, $0002
        .incbin "assets/data/bank_83/838000.bin", $1004, $0002
        .incbin "assets/data/bank_83/838000.bin", $1006, $0002
        .incbin "assets/data/bank_83/838000.bin", $1008, $0002
        .incbin "assets/data/bank_83/838000.bin", $100a, $0002
        .incbin "assets/data/bank_83/838000.bin", $100c, $0002
        .incbin "assets/data/bank_83/838000.bin", $100e, $0002
        .incbin "assets/data/bank_83/838000.bin", $1010, $0002
        .incbin "assets/data/bank_83/838000.bin", $1012, $0002
        .incbin "assets/data/bank_83/838000.bin", $1014, $0002
        .incbin "assets/data/bank_83/838000.bin", $1016, $0002
        .incbin "assets/data/bank_83/838000.bin", $1018, $0002
        .incbin "assets/data/bank_83/838000.bin", $101a, $0002
        .incbin "assets/data/bank_83/838000.bin", $101c, $02a6
; graphics: aim arrow, 64 frames of 11 4-bit sprite tiles
ArrowTiles:
        .incbin "assets/data/bank_83/838000.bin", $12c2, $5800
EndingLauncherPal:
        .incbin "assets/data/bank_83/838000.bin", $6ac2, $00dc
; palette
BgPal7Round:
        .incbin "assets/gfx/83EB9E.pal"
        .incbin "assets/data/bank_83/838000.bin", $6bbe, $1000
MenuBubPal:
        .incbin "assets/data/bank_83/838000.bin", $7bbe, $0020
; palette
ObjPalBob:
        .incbin "assets/gfx/83FBDE.pal"
