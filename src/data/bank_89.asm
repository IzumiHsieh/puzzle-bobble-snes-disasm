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

D_898000:
        .incbin "assets/data/bank_89/898000.bin", $0000, $2acd
D_89AACD:
        .incbin "assets/data/bank_89/898000.bin", $2acd, $15e0
D_89C0AD:
        .incbin "assets/data/bank_89/898000.bin", $40ad, $0960
D_89CA0D:
        .incbin "assets/data/bank_89/898000.bin", $4a0d, $0028
D_89CA35:
        .incbin "assets/data/bank_89/898000.bin", $4a35, $0028
D_89CA5D:
        .incbin "assets/data/bank_89/898000.bin", $4a5d, $002c
D_89CA89:
        .incbin "assets/data/bank_89/898000.bin", $4a89, $0020
D_89CAA9:
        .incbin "assets/data/bank_89/898000.bin", $4aa9, $0008
D_89CAB1:
        .incbin "assets/data/bank_89/898000.bin", $4ab1, $0d75
D_89D826:
        .incbin "assets/data/bank_89/898000.bin", $5826, $0060
D_89D886:
        .incbin "assets/data/bank_89/898000.bin", $5886, $103b
D_89E8C1:
        .incbin "assets/data/bank_89/898000.bin", $68c1, $151e
D_89FDDF:
        .incbin "assets/data/bank_89/898000.bin", $7ddf, $0010
D_89FDEF:
        .incbin "assets/data/bank_89/898000.bin", $7def
