; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: bank_84.asm                                                          |
; |                                                                            |
; | description: Graphics (raw data)                                           |
; +----------------------------------------------------------------------------+

.segment "bank_84"

; ------------------------------------------------------------------------------

; $848000-$84FFFF (32768 bytes, trailing $ff padding is trimmed)

        packed_gfx BgTiles_848000, "848000"
BgMap_848311:
        .incbin "build/graphics/848311.bin"
BgPal_848A11:
        .incbin "build/graphics/848A11.bin"
; opponent 0 art
        packed_gfx OppArt00, "848A31"
; opponent 0 palette
OppPal00:
        .incbin "assets/gfx/849116.pal"
; opponent 1 art
        packed_gfx OppArt01, "849136"
; opponent 1 palette
OppPal01:
        .incbin "build/graphics/849CB9.bin"
; opponent 2 art
        packed_gfx OppArt02, "849CD9"
; opponent 2 palette
OppPal02:
        .incbin "build/graphics/84A7CA.bin"
; opponent 3 art
        packed_gfx OppArt03, "84A7EA"
; opponent 3 palette
OppPal03:
        .incbin "build/graphics/84AE1E.bin"
; opponent 4 art
        packed_gfx OppArt04, "84AE3E"
; opponent 4 palette
OppPal04:
        .incbin "build/graphics/84B9B9.bin"
; opponent 5 art
        packed_gfx OppArt05, "84B9D9"
; opponent 5 palette
OppPal05:
        .incbin "build/graphics/84C5B7.bin"
; opponent 6 art
        packed_gfx OppArt06, "84C5D7"
; opponent 6 palette
OppPal06:
        .incbin "build/graphics/84D2CF.bin"
; opponent 7 art
        packed_gfx OppArt07, "84D2EF"
; opponent 7 palette
OppPal07:
        .incbin "build/graphics/84DF24.bin"
; opponent 8 art
        packed_gfx OppArt08, "84DF44"
; opponent 8 palette
OppPal08:
        .incbin "build/graphics/84EB47.bin"
; opponent 9 art
        packed_gfx OppArt09, "84EB67"
; opponent 9 palette
OppPal09:
        .incbin "build/graphics/84F183.bin"
; opponent 10 art
        packed_gfx OppArt10, "84F1A3"
; opponent 10 palette
OppPal10:
        .incbin "build/graphics/84F898.bin"
; unused space, holds edited graphics that outgrow their place
GfxSlot_end_84:
        .incbin "build/graphics/end_84.bin"
