; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: menu_main.asm                                                        |
; |                                                                            |
; | description: bank $8F: title, menus, password, ending                      |
; +----------------------------------------------------------------------------+

.p816

.include "macros.inc"
.include "hardware.inc"
.include "ram.inc"
.include "globals.inc"

; ------------------------------------------------------------------------------

.include "screen.asm"
.include "gfx_util.asm"
.include "decompress.asm"
.include "password.asm"
.include "text.asm"
.include "logo.asm"
.include "title.asm"
.include "mode_menu.asm"
.include "options.asm"
.include "settings.asm"
.include "continue.asm"
.include "password_screen.asm"
.include "ending.asm"
.include "ending_scenes.asm"
.include "vs_menu.asm"
.include "handicap.asm"
.include "ranking.asm"
.include "copy_protection.asm"
