; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: bank_88.asm                                                          |
; |                                                                            |
; | description: Graphics and palettes (raw data)                              |
; +----------------------------------------------------------------------------+

.segment "bank_88"

; ------------------------------------------------------------------------------

; $888000-$88FFFF (32768 bytes, trailing $ff padding is trimmed)

D_888000:
        .incbin "assets/data/bank_88/888000.bin", $0000, $28b9
D_88A8B9:
        .incbin "assets/data/bank_88/888000.bin", $28b9, $0010
D_88A8C9:
        .incbin "assets/data/bank_88/888000.bin", $28c9, $4e70
D_88F739:
        .incbin "assets/data/bank_88/888000.bin", $7739, $0080
D_88F7B9:
        .incbin "assets/data/bank_88/888000.bin", $77b9, $0020
D_88F7D9:
        .incbin "assets/data/bank_88/888000.bin", $77d9, $0020
D_88F7F9:
        .incbin "assets/data/bank_88/888000.bin", $77f9, $0020
D_88F819:
        .incbin "assets/data/bank_88/888000.bin", $7819
