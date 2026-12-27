; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: bank_86.asm                                                          |
; |                                                                            |
; | description: Graphics (raw data)                                           |
; +----------------------------------------------------------------------------+

.segment "bank_86"

; ------------------------------------------------------------------------------

; $868000-$86FFFF (32768 bytes, trailing $ff padding is trimmed)

D_868000:
        .incbin "assets/data/bank_86/868000.bin", $0000, $1f3f
D_869F3F:
        .incbin "assets/data/bank_86/868000.bin", $1f3f, $0355
D_86A294:
        .incbin "assets/data/bank_86/868000.bin", $2294, $0800
D_86AA94:
        .incbin "assets/data/bank_86/868000.bin", $2a94, $08f9
D_86B38D:
        .incbin "assets/data/bank_86/868000.bin", $338d, $013d
D_86B4CA:
        .incbin "assets/data/bank_86/868000.bin", $34ca, $0800
D_86BCCA:
        .incbin "assets/data/bank_86/868000.bin", $3cca
