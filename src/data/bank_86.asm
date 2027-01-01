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
BgTiles_868000:
        .incbin "assets/gfx/868000.lz"
        .incbin "assets/data/bank_86/868000.bin", $040b, $0480
BgPal_86888B:
        .incbin "assets/gfx/86888B.pal"
BgTiles_8688CB:
        .incbin "assets/gfx/8688CB.lz"
        .incbin "assets/data/bank_86/868000.bin", $0975, $0022
BgPal_868997:
        .incbin "assets/gfx/868997.pal"
BgTiles_8689F7:
        .incbin "assets/gfx/8689F7.lz"
        .incbin "assets/data/bank_86/868000.bin", $0b13, $00c0
BgTiles_868BD3:
        .incbin "assets/gfx/868BD3.lz"
BgMap_868E33:
        .incbin "assets/gfx/868E33.map"
BgPal_869533:
        .incbin "assets/gfx/869533.pal"
BgTiles_86955B:
        .incbin "assets/gfx/86955B.lz"
        .incbin "assets/data/bank_86/868000.bin", $18f2, $0240
BgPal_869B32:
        .incbin "assets/gfx/869B32.pal"
BgTiles_869B72:
        .incbin "assets/gfx/869B72.lz"
        .incbin "assets/data/bank_86/868000.bin", $1c66, $0022
BgPal_869C88:
        .incbin "assets/gfx/869C88.pal"
BgTiles_869CE8:
        .incbin "assets/gfx/869CE8.lz"
        .incbin "assets/data/bank_86/868000.bin", $1e7f, $00c0
; compressed graphics: background scenery (2-bit tiles)
; 853 bytes, 1056 unpacked. preview: assets/gfx/869F3F.png
Gfx_869F3F:
        .incbin "assets/gfx/869F3F.lz"
StarSkyMap:
BgMap_86A294:
        .incbin "assets/gfx/86A294.map"
        .incbin "assets/data/bank_86/868000.bin", $2994, $0100
StarSkyPal:
BgPal_86AA94:
        .incbin "assets/gfx/86AA94.pal"
BgTiles_86AABC:
        .incbin "assets/gfx/86AABC.lz"
        .incbin "assets/data/bank_86/868000.bin", $2ebd, $0240
BgPal_86B0FD:
        .incbin "assets/gfx/86B0FD.pal"
BgTiles_86B13D:
        .incbin "assets/gfx/86B13D.lz"
        .incbin "assets/data/bank_86/868000.bin", $31bd, $0022
BgPal_86B1DF:
        .incbin "assets/gfx/86B1DF.pal"
BgTiles_86B23F:
        .incbin "assets/gfx/86B23F.lz"
        .incbin "assets/data/bank_86/868000.bin", $32cd, $00c0
; compressed graphics: background scenery (2-bit tiles)
; 317 bytes, 352 unpacked. preview: assets/gfx/86B38D.png
Gfx_86B38D:
        .incbin "assets/gfx/86B38D.lz"
BubbleSkyMap:
BgMap_86B4CA:
        .incbin "assets/gfx/86B4CA.map"
        .incbin "assets/data/bank_86/868000.bin", $3bca, $0100
BubbleSkyPal:
BgPal_86BCCA:
        .incbin "assets/gfx/86BCCA.pal"
BgTiles_86BD0A:
        .incbin "assets/gfx/86BD0A.lz"
        .incbin "assets/data/bank_86/868000.bin", $40c2, $0240
BgPal_86C302:
        .incbin "assets/gfx/86C302.pal"
BgTiles_86C342:
        .incbin "assets/gfx/86C342.lz"
        .incbin "assets/data/bank_86/868000.bin", $43a1, $0022
BgPal_86C3C3:
        .incbin "assets/gfx/86C3C3.pal"
BgTiles_86C423:
        .incbin "assets/gfx/86C423.lz"
        .incbin "assets/data/bank_86/868000.bin", $44cc, $00c0
BgTiles_86C58C:
        .incbin "assets/gfx/86C58C.lz"
BgMap_86C7CF:
        .incbin "assets/gfx/86C7CF.map"
BgPal_86CECF:
        .incbin "assets/gfx/86CECF.pal"
BgTiles_86CF0F:
        .incbin "assets/gfx/86CF0F.lz"
        .incbin "assets/data/bank_86/868000.bin", $52d2, $0480
BgPal_86D752:
        .incbin "assets/gfx/86D752.pal"
BgTiles_86D792:
        .incbin "assets/gfx/86D792.lz"
        .incbin "assets/data/bank_86/868000.bin", $57e8, $0022
BgPal_86D80A:
        .incbin "assets/gfx/86D80A.pal"
BgTiles_86D86A:
        .incbin "assets/gfx/86D86A.lz"
        .incbin "assets/data/bank_86/868000.bin", $5966, $00c0
BgTiles_86DA26:
        .incbin "assets/gfx/86DA26.lz"
BgMap_86DC5A:
        .incbin "assets/gfx/86DC5A.map"
BgPal_86E35A:
        .incbin "assets/gfx/86E35A.pal"
BgTiles_86E39A:
        .incbin "assets/gfx/86E39A.lz"
        .incbin "assets/data/bank_86/868000.bin", $6709, $0240
BgPal_86E949:
        .incbin "assets/gfx/86E949.pal"
BgTiles_86E989:
        .incbin "assets/gfx/86E989.lz"
        .incbin "assets/data/bank_86/868000.bin", $69af, $0022
BgPal_86E9D1:
        .incbin "assets/gfx/86E9D1.pal"
BgTiles_86EA31:
        .incbin "assets/gfx/86EA31.lz"
        .incbin "assets/data/bank_86/868000.bin", $6adc, $00c0
BgTiles_86EB9C:
        .incbin "assets/gfx/86EB9C.lz"
BgMap_86ECD9:
        .incbin "assets/gfx/86ECD9.map"
BgPal_86F3D9:
        .incbin "assets/gfx/86F3D9.pal"
