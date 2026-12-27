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
D_8AD31B:
        .incbin "assets/data/bank_8a/8a8000.bin", $531b, $0270
D_8AD58B:
        .incbin "assets/data/bank_8a/8a8000.bin", $558b, $0080
D_8AD60B:
        .incbin "assets/data/bank_8a/8a8000.bin", $560b, $0060
D_8AD66B:
        .incbin "assets/data/bank_8a/8a8000.bin", $566b, $0038
D_8AD6A3:
        .incbin "assets/data/bank_8a/8a8000.bin", $56a3, $00a4
D_8AD747:
        .incbin "assets/data/bank_8a/8a8000.bin", $5747, $06e8
D_8ADE2F:
        .incbin "assets/data/bank_8a/8a8000.bin", $5e2f, $001e
D_8ADE4D:
        .incbin "assets/data/bank_8a/8a8000.bin", $5e4d, $0020
D_8ADE6D:
        .incbin "assets/data/bank_8a/8a8000.bin", $5e6d, $0040
D_8ADEAD:
        .incbin "assets/data/bank_8a/8a8000.bin", $5ead, $0020
D_8ADECD:
        .incbin "assets/data/bank_8a/8a8000.bin", $5ecd, $0020
D_8ADEED:
        .incbin "assets/data/bank_8a/8a8000.bin", $5eed, $0080
D_8ADF6D:
        .incbin "assets/data/bank_8a/8a8000.bin", $5f6d, $0020
D_8ADF8D:
        .incbin "assets/data/bank_8a/8a8000.bin", $5f8d, $0020
; compressed graphics: stars
; 242 bytes, 352 unpacked. preview: assets/gfx/8ADFAD.png
Gfx_8ADFAD:
        .incbin "assets/gfx/8ADFAD.lz"
D_8AE09F:
        .incbin "assets/data/bank_8a/8a8000.bin", $609f, $1000
D_8AF09F:
        .incbin "assets/data/bank_8a/8a8000.bin", $709f, $0040
; compressed graphics: unknown format (possibly a tilemap)
; 1901 bytes, 4672 unpacked. preview: assets/gfx/8AF0DF.png
Gfx_8AF0DF:
        .incbin "assets/gfx/8AF0DF.lz"
D_8AF84C:
        .incbin "assets/data/bank_8a/8a8000.bin", $784c, $0380
D_8AFBCC:
        .incbin "assets/data/bank_8a/8a8000.bin", $7bcc, $0012
D_8AFBDE:
        .incbin "assets/data/bank_8a/8a8000.bin", $7bde
