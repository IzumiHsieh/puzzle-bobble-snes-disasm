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
BoxMap_86840B:
        .incbin "build/graphics/86840B.bin"
BoxMap_86864B:
        .incbin "build/graphics/86864B.bin"
BgPal_86888B:
        .incbin "build/graphics/86888B.bin"
        packed_gfx BgTiles_8688CB, "8688CB"
PillarMap_868975:
        .incbin "build/graphics/868975.bin"
BgPal_868997:
        .incbin "assets/gfx/868997.pal"
        packed_gfx BgTiles_8689F7, "8689F7"
CeilingMap_868B13:
        .incbin "build/graphics/868B13.bin"
        .incbin "assets/data/bank_86/868000.bin", $0b73, $0060
        packed_gfx BgTiles_868BD3, "868BD3"
BgMap_868E33:
        .incbin "build/graphics/868E33.bin"
BgPal_869533:
        .incbin "build/graphics/869533.bin"
        packed_gfx BgTiles_86955B, "86955B"
BoxMap_8698F2:
        .incbin "build/graphics/8698F2.bin"
BgPal_869B32:
        .incbin "build/graphics/869B32.bin"
        packed_gfx BgTiles_869B72, "869B72"
PillarMap_869C66:
        .incbin "build/graphics/869C66.bin"
BgPal_869C88:
        .incbin "assets/gfx/869C88.pal"
        packed_gfx BgTiles_869CE8, "869CE8"
CeilingMap_869E7F:
        .incbin "build/graphics/869E7F.bin"
        .incbin "assets/data/bank_86/868000.bin", $1edf, $0060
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
BoxMap_86AEBD:
        .incbin "build/graphics/86AEBD.bin"
BgPal_86B0FD:
        .incbin "build/graphics/86B0FD.bin"
        packed_gfx BgTiles_86B13D, "86B13D"
PillarMap_86B1BD:
        .incbin "build/graphics/86B1BD.bin"
BgPal_86B1DF:
        .incbin "assets/gfx/86B1DF.pal"
        packed_gfx BgTiles_86B23F, "86B23F"
CeilingMap_86B2CD:
        .incbin "build/graphics/86B2CD.bin"
        .incbin "assets/data/bank_86/868000.bin", $332d, $0060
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
BoxMap_86C0C2:
        .incbin "build/graphics/86C0C2.bin"
BgPal_86C302:
        .incbin "build/graphics/86C302.bin"
        packed_gfx BgTiles_86C342, "86C342"
PillarMap_86C3A1:
        .incbin "build/graphics/86C3A1.bin"
BgPal_86C3C3:
        .incbin "assets/gfx/86C3C3.pal"
        packed_gfx BgTiles_86C423, "86C423"
CeilingMap_86C4CC:
        .incbin "build/graphics/86C4CC.bin"
        .incbin "assets/data/bank_86/868000.bin", $452c, $0060
        packed_gfx BgTiles_86C58C, "86C58C"
BgMap_86C7CF:
        .incbin "build/graphics/86C7CF.bin"
BgPal_86CECF:
        .incbin "build/graphics/86CECF.bin"
        packed_gfx BgTiles_86CF0F, "86CF0F"
BoxMap_86D2D2:
        .incbin "build/graphics/86D2D2.bin"
BoxMap_86D512:
        .incbin "build/graphics/86D512.bin"
BgPal_86D752:
        .incbin "build/graphics/86D752.bin"
        packed_gfx BgTiles_86D792, "86D792"
PillarMap_86D7E8:
        .incbin "build/graphics/86D7E8.bin"
BgPal_86D80A:
        .incbin "assets/gfx/86D80A.pal"
        packed_gfx BgTiles_86D86A, "86D86A"
CeilingMap_86D966:
        .incbin "build/graphics/86D966.bin"
        .incbin "assets/data/bank_86/868000.bin", $59c6, $0060
        packed_gfx BgTiles_86DA26, "86DA26"
BgMap_86DC5A:
        .incbin "build/graphics/86DC5A.bin"
BgPal_86E35A:
        .incbin "build/graphics/86E35A.bin"
        packed_gfx BgTiles_86E39A, "86E39A"
BoxMap_86E709:
        .incbin "build/graphics/86E709.bin"
BgPal_86E949:
        .incbin "build/graphics/86E949.bin"
        packed_gfx BgTiles_86E989, "86E989"
PillarMap_86E9AF:
        .incbin "build/graphics/86E9AF.bin"
BgPal_86E9D1:
        .incbin "assets/gfx/86E9D1.pal"
        packed_gfx BgTiles_86EA31, "86EA31"
CeilingMap_86EADC:
        .incbin "build/graphics/86EADC.bin"
        .incbin "assets/data/bank_86/868000.bin", $6b3c, $0060
        packed_gfx BgTiles_86EB9C, "86EB9C"
BgMap_86ECD9:
        .incbin "build/graphics/86ECD9.bin"
BgPal_86F3D9:
        .incbin "build/graphics/86F3D9.bin"
; unused space, holds edited graphics that outgrow their place
GfxSlot_end_86:
        .incbin "build/graphics/end_86.bin"
