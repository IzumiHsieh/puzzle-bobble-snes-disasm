; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: data_main.asm                                                        |
; |                                                                            |
; | description: raw data banks                                                |
; +----------------------------------------------------------------------------+

.p816

.include "macros.inc"
.include "hardware.inc"
.include "ram.inc"
.include "globals.inc"

; ------------------------------------------------------------------------------

; compressed tiles, built from the pictures in assets/graphics. if an edit makes them outgrow
; their place, tools/build_graphics.py puts them somewhere else and GfxAt_ tells where
.macro packed_gfx label, id
.ident(.concat("GfxSlot_", id)):
        .incbin .concat("build/graphics/", id, ".bin")
label := .ident(.concat("GfxAt_", id))
.endmacro

; ------------------------------------------------------------------------------

.include "bank_81.asm"
.include "bank_82.asm"
.include "bank_83.asm"
.include "bank_84.asm"
.include "bank_86.asm"
.include "bank_87.asm"
.include "bank_88.asm"
.include "bank_89.asm"
.include "bank_8a.asm"
.include "bank_8b.asm"
.include "../menu/sound_menu.asm"
.include "bank_8d.asm"
.include "bank_8e.asm"
.include "build/graphics/places.inc"
