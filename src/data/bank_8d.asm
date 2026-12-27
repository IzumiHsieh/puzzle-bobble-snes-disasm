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

D_8D8000:
        .incbin "assets/data/bank_8d/8d8000.bin", $0000, $5968
D_8DD968:
        .incbin "assets/data/bank_8d/8d8000.bin", $5968, $1347
D_8DECAF:
        .incbin "assets/data/bank_8d/8d8000.bin", $6caf, $000a
D_8DECB9:
        .incbin "assets/data/bank_8d/8d8000.bin", $6cb9, $0020
D_8DECD9:
        .incbin "assets/data/bank_8d/8d8000.bin", $6cd9, $000c
D_8DECE5:
        .incbin "assets/data/bank_8d/8d8000.bin", $6ce5, $000c
D_8DECF1:
        .incbin "assets/data/bank_8d/8d8000.bin", $6cf1, $000c
D_8DECFD:
        .incbin "assets/data/bank_8d/8d8000.bin", $6cfd, $0060
D_8DED5D:
        .incbin "assets/data/bank_8d/8d8000.bin", $6d5d, $0020
D_8DED7D:
        .incbin "assets/data/bank_8d/8d8000.bin", $6d7d, $0586
D_8DF303:
        .incbin "assets/data/bank_8d/8d8000.bin", $7303, $0008
D_8DF30B:
        .incbin "assets/data/bank_8d/8d8000.bin", $730b, $0018
D_8DF323:
        .incbin "assets/data/bank_8d/8d8000.bin", $7323, $0165
D_8DF488:
        .incbin "assets/data/bank_8d/8d8000.bin", $7488, $0020
D_8DF4A8:
        .incbin "assets/data/bank_8d/8d8000.bin", $74a8, $0559
D_8DFA01:
        .incbin "assets/data/bank_8d/8d8000.bin", $7a01, $0048
D_8DFA49:
        .incbin "assets/data/bank_8d/8d8000.bin", $7a49, $004c
D_8DFA95:
        .incbin "assets/data/bank_8d/8d8000.bin", $7a95, $0090
D_8DFB25:
        .incbin "assets/data/bank_8d/8d8000.bin", $7b25
