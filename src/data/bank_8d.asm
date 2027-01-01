; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: bank_8d.asm                                                          |
; |                                                                            |
; | description: Graphics and tilemaps (raw data)                              |
; +----------------------------------------------------------------------------+

.segment "bank_8d"

; ------------------------------------------------------------------------------

; $8D8000-$8DFFFF (32768 bytes, trailing $ff padding is trimmed)

; compressed graphics: character portraits
; 18408 bytes, 22720 unpacked. preview: assets/gfx/8D8000.png
Gfx_8D8000:
        .incbin "assets/gfx/8D8000.lz"
; tilemaps of the portraits, 32 pictures of 8x8 tiles
PortraitMaps:
        .incbin "assets/data/bank_8d/8d8000.bin", $47e8, $1000
; 12 palettes of 16 colors, one per character
PortraitPals:
        .incbin "assets/data/bank_8d/8d8000.bin", $57e8, $0180
; compressed graphics: characters and large lettering
; 4935 bytes, 7168 unpacked. preview: assets/gfx/8DD968.png
Gfx_8DD968:
        .incbin "assets/gfx/8DD968.lz"
DustPal:
        .incbin "assets/data/bank_8d/8d8000.bin", $6caf, $000a
EndingBubPal:
        .incbin "assets/data/bank_8d/8d8000.bin", $6cb9, $0020
BookSparklePal:
        .incbin "assets/data/bank_8d/8d8000.bin", $6cd9, $000c
TreasureSparklePal:
        .incbin "assets/data/bank_8d/8d8000.bin", $6ce5, $000c
CongratulationsPal:
        .incbin "assets/data/bank_8d/8d8000.bin", $6cf1, $000c
FlyingMonsterPals:
        .incbin "assets/data/bank_8d/8d8000.bin", $6cfd, $0060
BookMonsterPal:
        .incbin "assets/data/bank_8d/8d8000.bin", $6d5d, $0020
; compressed graphics: font
; 1414 bytes, 1536 unpacked. preview: assets/gfx/8DED7D.png
Gfx_8DED7D:
        .incbin "assets/gfx/8DED7D.lz"
AsciiFontPal:
        .incbin "assets/data/bank_8d/8d8000.bin", $7303, $0008
CreditsTextPals:
        .incbin "assets/data/bank_8d/8d8000.bin", $730b, $0018
; compressed graphics: "VS." lettering
; 357 bytes, 1024 unpacked. preview: assets/gfx/8DF323.png
Gfx_8DF323:
        .incbin "assets/gfx/8DF323.lz"
VersusLetteringPal:
        .incbin "assets/data/bank_8d/8d8000.bin", $7488, $0020
; compressed graphics: large lettering
; 1369 bytes, 1600 unpacked. preview: assets/gfx/8DF4A8.png
Gfx_8DF4A8:
        .incbin "assets/gfx/8DF4A8.lz"
ContinueMap:
        .incbin "assets/data/bank_8d/8d8000.bin", $7a01, $0048
GoodNightMap:
        .incbin "assets/data/bank_8d/8d8000.bin", $7a49, $004c
GameOverMap:
        .incbin "assets/data/bank_8d/8d8000.bin", $7a95, $0090
LetteringPal:
        .incbin "assets/data/bank_8d/8d8000.bin", $7b25
