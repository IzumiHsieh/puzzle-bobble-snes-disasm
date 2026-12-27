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
; compressed graphics: effect frames
; 853 bytes, 1056 unpacked. preview: assets/gfx/869F3F.png
Gfx_869F3F:
        .incbin "assets/gfx/869F3F.lz"
D_86A294:
        .incbin "assets/data/bank_86/868000.bin", $2294, $0800
D_86AA94:
        .incbin "assets/data/bank_86/868000.bin", $2a94, $08f9
; compressed graphics: small effect tiles
; 317 bytes, 352 unpacked. preview: assets/gfx/86B38D.png
Gfx_86B38D:
        .incbin "assets/gfx/86B38D.lz"
D_86B4CA:
        .incbin "assets/data/bank_86/868000.bin", $34ca, $0800
D_86BCCA:
        .incbin "assets/data/bank_86/868000.bin", $3cca
