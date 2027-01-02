; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: game_main.asm                                                        |
; |                                                                            |
; | description: bank $80: main program and gameplay                           |
; +----------------------------------------------------------------------------+

.p816

.include "macros.inc"
.include "hardware.inc"
.include "ram.inc"
.include "globals.inc"
.include "build/sound/round_music.inc"
.include "build/graphics/arrow_switch.inc"

; ------------------------------------------------------------------------------

.include "main.asm"
.include "ceiling_scroll.asm"
.include "board_gfx.asm"
.include "tile_draw.asm"
.include "hdma.asm"
.include "aim_guide.asm"
.include "board.asm"
.include "round_init.asm"
.include "held_ball.asm"
.include "player_state.asm"
.include "cell_pos.asm"
.include "attack.asm"
.include "drop_timer.asm"
.include "launcher_gfx.asm"
.include "game_loop.asm"
.include "bottom_check.asm"
.include "round_gfx.asm"
.include "pause.asm"
.include "button_map.asm"
.include "round_bg.asm"
.include "arrow_colors.asm"
.include "launcher_tiles.asm"
.include "ceiling_gfx.asm"
.include "warning.asm"
.include "hud.asm"
.include "match.asm"
.include "floating.asm"
.include "color_mask.asm"
.include "level.asm"
.include "random_rows.asm"
.include "roll_color.asm"
.include "ball_sprite.asm"
.include "pop_sprite.asm"
.include "char_anim.asm"
.include "launcher_anim.asm"
.include "message.asm"
.include "round_end.asm"
.include "board_sprite.asm"
.include "result_sprite.asm"
.include "result_gfx.asm"
.include "glint.asm"
.include "moved_sprites.asm"
.include "reset.asm"
.include "header.asm"
