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

D_848000:
BgTiles_848000:
        .incbin "assets/gfx/848000.lz"
BgMap_848311:
        .incbin "assets/gfx/848311.map"
BgPal_848A11:
        .incbin "assets/gfx/848A11.pal"
; opponent 0 art
OppArt00:
        .incbin "assets/gfx/848A31.lz"
; opponent 0 palette
OppPal00:
        .incbin "assets/gfx/849116.pal"
; opponent 1 art
OppArt01:
        .incbin "assets/gfx/849136.lz"
; opponent 1 palette
OppPal01:
        .incbin "assets/gfx/849CB9.pal"
; opponent 2 art
OppArt02:
        .incbin "assets/gfx/849CD9.lz"
; opponent 2 palette
OppPal02:
        .incbin "assets/gfx/84A7CA.pal"
; opponent 3 art
OppArt03:
        .incbin "assets/gfx/84A7EA.lz"
; opponent 3 palette
OppPal03:
        .incbin "assets/gfx/84AE1E.pal"
; opponent 4 art
OppArt04:
        .incbin "assets/gfx/84AE3E.lz"
; opponent 4 palette
OppPal04:
        .incbin "assets/gfx/84B9B9.pal"
; opponent 5 art
OppArt05:
        .incbin "assets/gfx/84B9D9.lz"
; opponent 5 palette
OppPal05:
        .incbin "assets/gfx/84C5B7.pal"
; opponent 6 art
OppArt06:
        .incbin "assets/gfx/84C5D7.lz"
; opponent 6 palette
OppPal06:
        .incbin "assets/gfx/84D2CF.pal"
; opponent 7 art
OppArt07:
        .incbin "assets/gfx/84D2EF.lz"
; opponent 7 palette
OppPal07:
        .incbin "assets/gfx/84DF24.pal"
; opponent 8 art
OppArt08:
        .incbin "assets/gfx/84DF44.lz"
; opponent 8 palette
OppPal08:
        .incbin "assets/gfx/84EB47.pal"
; opponent 9 art
OppArt09:
        .incbin "assets/gfx/84EB67.lz"
; opponent 9 palette
OppPal09:
        .incbin "assets/gfx/84F183.pal"
; opponent 10 art
OppArt10:
        .incbin "assets/gfx/84F1A3.lz"
; opponent 10 palette
OppPal10:
        .incbin "assets/gfx/84F898.pal"
