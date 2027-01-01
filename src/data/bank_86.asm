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

        packed_gfx BgTiles_868000, "868000"
        .incbin "assets/data/bank_86/868000.bin", $040b, $0480
BgPal_86888B:
        .incbin "build/graphics/86888B.bin"
        packed_gfx BgTiles_8688CB, "8688CB"
        .incbin "assets/data/bank_86/868000.bin", $0975, $0022
BgPal_868997:
        .incbin "assets/gfx/868997.pal"
        packed_gfx BgTiles_8689F7, "8689F7"
        .incbin "assets/data/bank_86/868000.bin", $0b13, $00c0
        packed_gfx BgTiles_868BD3, "868BD3"
BgMap_868E33:
        .incbin "build/graphics/868E33.bin"
BgPal_869533:
        .incbin "build/graphics/869533.bin"
        packed_gfx BgTiles_86955B, "86955B"
        .incbin "assets/data/bank_86/868000.bin", $18f2, $0240
BgPal_869B32:
        .incbin "build/graphics/869B32.bin"
        packed_gfx BgTiles_869B72, "869B72"
        .incbin "assets/data/bank_86/868000.bin", $1c66, $0022
BgPal_869C88:
        .incbin "assets/gfx/869C88.pal"
        packed_gfx BgTiles_869CE8, "869CE8"
        .incbin "assets/data/bank_86/868000.bin", $1e7f, $00c0
; compressed graphics: background scenery (2-bit tiles)
; 853 bytes, 1056 unpacked. preview: assets/gfx/869F3F.png
        packed_gfx Gfx_869F3F, "869F3F"
StarSkyMap:
BgMap_86A294:
        .incbin "build/graphics/86A294.bin"
StarSkyPal:
BgPal_86AA94:
        .incbin "build/graphics/86AA94.bin"
        packed_gfx BgTiles_86AABC, "86AABC"
        .incbin "assets/data/bank_86/868000.bin", $2ebd, $0240
BgPal_86B0FD:
        .incbin "build/graphics/86B0FD.bin"
        packed_gfx BgTiles_86B13D, "86B13D"
        .incbin "assets/data/bank_86/868000.bin", $31bd, $0022
BgPal_86B1DF:
        .incbin "assets/gfx/86B1DF.pal"
        packed_gfx BgTiles_86B23F, "86B23F"
        .incbin "assets/data/bank_86/868000.bin", $32cd, $00c0
; compressed graphics: background scenery (2-bit tiles)
; 317 bytes, 352 unpacked. preview: assets/gfx/86B38D.png
        packed_gfx Gfx_86B38D, "86B38D"
BubbleSkyMap:
BgMap_86B4CA:
        .incbin "build/graphics/86B4CA.bin"
BubbleSkyPal:
BgPal_86BCCA:
        .incbin "build/graphics/86BCCA.bin"
        packed_gfx BgTiles_86BD0A, "86BD0A"
        .incbin "assets/data/bank_86/868000.bin", $40c2, $0240
BgPal_86C302:
        .incbin "build/graphics/86C302.bin"
        packed_gfx BgTiles_86C342, "86C342"
        .incbin "assets/data/bank_86/868000.bin", $43a1, $0022
BgPal_86C3C3:
        .incbin "assets/gfx/86C3C3.pal"
        packed_gfx BgTiles_86C423, "86C423"
        .incbin "assets/data/bank_86/868000.bin", $44cc, $00c0
        packed_gfx BgTiles_86C58C, "86C58C"
BgMap_86C7CF:
        .incbin "build/graphics/86C7CF.bin"
BgPal_86CECF:
        .incbin "build/graphics/86CECF.bin"
        packed_gfx BgTiles_86CF0F, "86CF0F"
        .incbin "assets/data/bank_86/868000.bin", $52d2, $0480
BgPal_86D752:
        .incbin "build/graphics/86D752.bin"
        packed_gfx BgTiles_86D792, "86D792"
        .incbin "assets/data/bank_86/868000.bin", $57e8, $0022
BgPal_86D80A:
        .incbin "assets/gfx/86D80A.pal"
        packed_gfx BgTiles_86D86A, "86D86A"
        .incbin "assets/data/bank_86/868000.bin", $5966, $00c0
        packed_gfx BgTiles_86DA26, "86DA26"
BgMap_86DC5A:
        .incbin "build/graphics/86DC5A.bin"
BgPal_86E35A:
        .incbin "build/graphics/86E35A.bin"
        packed_gfx BgTiles_86E39A, "86E39A"
        .incbin "assets/data/bank_86/868000.bin", $6709, $0240
BgPal_86E949:
        .incbin "build/graphics/86E949.bin"
        packed_gfx BgTiles_86E989, "86E989"
        .incbin "assets/data/bank_86/868000.bin", $69af, $0022
BgPal_86E9D1:
        .incbin "assets/gfx/86E9D1.pal"
        packed_gfx BgTiles_86EA31, "86EA31"
        .incbin "assets/data/bank_86/868000.bin", $6adc, $00c0
        packed_gfx BgTiles_86EB9C, "86EB9C"
BgMap_86ECD9:
        .incbin "build/graphics/86ECD9.bin"
BgPal_86F3D9:
        .incbin "build/graphics/86F3D9.bin"
; unused space, holds edited graphics that outgrow their place
GfxSlot_end_86:
        .incbin "build/graphics/end_86.bin"
