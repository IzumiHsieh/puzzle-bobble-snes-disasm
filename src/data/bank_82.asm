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

D_828000:
        .incbin "assets/data/bank_82/828000.bin", $0000, $0f2f
D_828F2F:
        .incbin "assets/data/bank_82/828000.bin", $0f2f, $0002
D_828F31:
        .incbin "assets/data/bank_82/828000.bin", $0f31, $0026
D_828F57:
        .incbin "assets/data/bank_82/828000.bin", $0f57, $0002
D_828F59:
        .incbin "assets/data/bank_82/828000.bin", $0f59, $0c12
D_829B6B:
        .incbin "assets/data/bank_82/828000.bin", $1b6b, $0634
D_82A19F:
        .incbin "assets/data/bank_82/828000.bin", $219f, $0020
D_82A1BF:
        .incbin "assets/data/bank_82/828000.bin", $21bf, $0455
D_82A614:
        .incbin "assets/data/bank_82/828000.bin", $2614, $0020
D_82A634:
        .incbin "assets/data/bank_82/828000.bin", $2634, $2ccb
D_82D2FF:
        .incbin "assets/data/bank_82/828000.bin", $52ff, $0080
D_82D37F:
        .incbin "assets/data/bank_82/828000.bin", $537f, $0020
D_82D39F:
        .incbin "assets/data/bank_82/828000.bin", $539f, $0020
D_82D3BF:
        .incbin "assets/data/bank_82/828000.bin", $53bf, $0286
D_82D645:
        .incbin "assets/data/bank_82/828000.bin", $5645, $03e9
D_82DA2E:
        .incbin "assets/data/bank_82/828000.bin", $5a2e, $0020
D_82DA4E:
        .incbin "assets/data/bank_82/828000.bin", $5a4e, $1427
D_82EE75:
        .incbin "assets/data/bank_82/828000.bin", $6e75, $04be
D_82F333:
        .incbin "assets/data/bank_82/828000.bin", $7333, $0002
D_82F335:
        .incbin "assets/data/bank_82/828000.bin", $7335, $0002
D_82F337:
        .incbin "assets/data/bank_82/828000.bin", $7337, $0002
D_82F339:
        .incbin "assets/data/bank_82/828000.bin", $7339, $0ae3
D_82FE1C:
        .incbin "assets/data/bank_82/828000.bin", $7e1c, $0040
D_82FE5C:
        .incbin "assets/data/bank_82/828000.bin", $7e5c
