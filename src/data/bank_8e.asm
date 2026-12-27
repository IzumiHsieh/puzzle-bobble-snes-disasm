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
D_8E83B6:
        .incbin "assets/data/bank_8e/8e8000.bin", $03b6, $1bfd
D_8E9FB3:
        .incbin "assets/data/bank_8e/8e8000.bin", $1fb3, $0280
D_8EA233:
        .incbin "assets/data/bank_8e/8e8000.bin", $2233, $0020
D_8EA253:
        .incbin "assets/data/bank_8e/8e8000.bin", $2253, $0e39
D_8EB08C:
        .incbin "assets/data/bank_8e/8e8000.bin", $308c, $0700
D_8EB78C:
        .incbin "assets/data/bank_8e/8e8000.bin", $378c, $0020
D_8EB7AC:
        .incbin "assets/data/bank_8e/8e8000.bin", $37ac, $03ad
D_8EBB59:
        .incbin "assets/data/bank_8e/8e8000.bin", $3b59, $0150
D_8EBCA9:
        .incbin "assets/data/bank_8e/8e8000.bin", $3ca9, $0800
D_8EC4A9:
        .incbin "assets/data/bank_8e/8e8000.bin", $44a9, $0020
D_8EC4C9:
        .incbin "assets/data/bank_8e/8e8000.bin", $44c9
