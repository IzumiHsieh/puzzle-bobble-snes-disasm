; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: moved_sprites.asm                                                    |
; |                                                                            |
; | description: only for edited graphics, not in the original game            |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; LoadRoundSprites calls this instead of UnpackToVram when the edited sprite sheet has outgrown
; its place in bank $82, which is the data bank there. same registers

.if SpritesMoved
UnpackMovedSprites:
.a16
.i16
        pha
        shorta
        lda     #^Gfx_82A634
        pha
        plb
        longa
        pla
        jmp     UnpackToVram
.endif
