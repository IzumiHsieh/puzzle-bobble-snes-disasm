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

; compressed graphics: the TOTAL plate of the versus display and its digits
; 798 bytes, 1024 unpacked
        packed_gfx TotalPlateGfx, "838000"
; a tilemap of 10x5 tiles and a palette for an older plate. nothing seems to use them
UnusedPlateMap:
        .incbin "assets/data/bank_83/838000.bin", $031e, $0064
UnusedPlatePal:
        .incbin "assets/data/bank_83/838000.bin", $0382, $0020
; graphics: bubble shape, 8-bit tiles, 4 pre-shifted images (0 = opaque)
BallMask:
        .incbin "build/graphics/8383A2.bin"
; graphics: 4-bit tiles of the launcher and its wheel, loaded at VRAM $0040
LauncherTiles:
        .incbin "build/graphics/8389A2.bin"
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
        .incbin "build/graphics/8392C2.bin"
EndingLauncherPal:
        .incbin "assets/data/bank_83/838000.bin", $6ac2, $0020
; compressed graphics: the gauge between two boards (8-bit tiles)
        packed_gfx AttackGaugeTiles, "83EAE2"
        .incbin "assets/data/bank_83/838000.bin", $6b96, $0008
; palette
BgPal7Round:
        .incbin "build/graphics/83EB9E.bin"
; graphics: Bub and Bob, 4-bit tiles, not compressed. only SoundMenu loads them
MenuBubTiles:
        .incbin "assets/data/bank_83/838000.bin", $6bbe, $1000
MenuBubPal:
        .incbin "assets/data/bank_83/838000.bin", $7bbe, $0020
; palette
ObjPalBob:
        .incbin "build/graphics/83FBDE.bin"
; unused space, holds edited graphics that outgrow their place
GfxSlot_end_83:
        .incbin "build/graphics/end_83.bin"
