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
D_89AACD:
        .incbin "assets/data/bank_89/898000.bin", $2acd, $15e0
D_89C0AD:
        .incbin "assets/data/bank_89/898000.bin", $40ad, $0960
D_89CA0D:
        .incbin "assets/data/bank_89/898000.bin", $4a0d, $0028
D_89CA35:
        .incbin "assets/data/bank_89/898000.bin", $4a35, $0028
; compressed graphics: two tiles
; 44 bytes, 64 unpacked. preview: assets/gfx/89CA5D.png
Gfx_89CA5D:
        .incbin "assets/gfx/89CA5D.lz"
D_89CA89:
        .incbin "assets/data/bank_89/898000.bin", $4a89, $0020
D_89CAA9:
        .incbin "assets/data/bank_89/898000.bin", $4aa9, $0008
; compressed graphics: title text and dragons
; 3445 bytes, 5120 unpacked. preview: assets/gfx/89CAB1.png
Gfx_89CAB1:
        .incbin "assets/gfx/89CAB1.lz"
D_89D826:
        .incbin "assets/data/bank_89/898000.bin", $5826, $0060
; compressed graphics: line-art characters (bit depth unconfirmed)
; menu font, 2-bit tiles. 4155 bytes, 8416 unpacked. preview: assets/gfx/89D886.png
Gfx_89D886:
        .incbin "assets/gfx/89D886.lz"
; tilemap rectangles: one per character or whole sentence
TextMaps:
D_89E8C1:
        .incbin "assets/data/bank_89/898000.bin", $68c1, $151e
D_89FDDF:
        .incbin "assets/data/bank_89/898000.bin", $7ddf, $0010
D_89FDEF:
        .incbin "assets/data/bank_89/898000.bin", $7def
