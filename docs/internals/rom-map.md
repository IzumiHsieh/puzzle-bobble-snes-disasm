# ROM map

The code banks, in ROM order.

| Start | File | Contents |
|---|---|---|
| `$808000` | `src/game/main.asm` | boot loop, attract demos, mode select and dispatch |
| `$808292` | `src/game/ceiling_scroll.asm` | ceiling height and shake offsets for the board columns |
| `$80840B` | `src/game/board_gfx.asm` | board tilemap setup, shadow tile upload, cell redraw |
| `$8088A1` | `src/game/tile_draw.asm` | masked ball tile drawing, one unrolled loop per tile phase |
| `$809AC5` | `src/game/hdma.asm` | HDMA channel setup for the playfield |
| `$809BC5` | `src/game/aim_guide.asm` | dotted shot guide |
| `$809CEC` | `src/game/board.asm` | board clear, ceiling drop, shot path lookup |
| `$809DF6` | `src/game/round_init.asm` | per-player round setup, first two balls |
| `$809E82` | `src/game/held_ball.asm` | current and next ball sprites |
| `$809FCB` | `src/game/player_state.asm` | player state machine (states 0-16) |
| `$80A836` | `src/game/cell_pos.asm` | board cell to screen position |
| `$80A8B4` | `src/game/attack.asm` | balls dropped from below, 2P attack queue |
| `$80AAE0` | `src/game/drop_timer.asm` | shots between ceiling drops, gauge adjustments |
| `$80ABC9` | `src/game/launcher_gfx.asm` | launcher arrow frame selection |
| `$80B85A` | `src/game/game_loop.asm` | round loop: init, frame update, pause, player input |
| `$80C054` | `src/game/bottom_check.asm` | detects balls below the limit line, sets the round result |
| `$80C0A3` | `src/game/round_gfx.asm` | loads round palettes and graphics |
| `$80C177` | `src/game/pause.asm` | pause window |
| `$80C4A6` | `src/game/button_map.asm` | joypad button assignments |
| `$80C539` | `src/game/round_bg.asm` | round background and border tilemaps |
| `$80CEC0` | `src/game/launcher_tiles.asm` | launcher tilemap for the current aim |
| `$80D035` | `src/game/ceiling_gfx.asm` | ceiling tilemap |
| `$80D18D` | `src/game/warning.asm` | warning blink and ceiling shake timing, background wait |
| `$80D29A` | `src/game/hud.asm` | score and counter tilemaps |
| `$80D44A` | `src/game/match.asm` | same-color group search |
| `$80D53A` | `src/game/floating.asm` | floating ball search (flood fill from the ceiling) |
| `$80D66E` | `src/game/color_mask.asm` | color mask from the reachable balls |
| `$80D77D` | `src/game/level.asm` | level data loader |
| `$80D86E` | `src/game/random_rows.asm` | random starting rows for survival and two players |
| `$80DBCF` | `src/game/roll_color.asm` | RNG ball color selection |
| `$80DCEA` | `src/game/ball_sprite.asm` | falling and flying ball sprites |
| `$80E058` | `src/game/pop_sprite.asm` | ball pop animation sprites |
| `$80E23F` | `src/game/char_anim.asm` | player character animation |
| `$80EAA9` | `src/game/launcher_anim.asm` | launcher operator animation |
| `$80EE22` | `src/game/message.asm` | round start / clear message tilemaps |
| `$80F1A4` | `src/game/round_end.asm` | win / lose sequence |
| `$80F5E9` | `src/game/board_sprite.asm` | sprite copies of board balls |
| `$80F6D9` | `src/game/result_sprite.asm` | win / lose sprites |
| `$80F911` | `src/game/result_gfx.asm` | win / lose graphics and palettes |
| `$80FBA4` | `src/game/glint.asm` | ball glint effect |
| (none) | `src/game/moved_sprites.asm` | only in hacks: loads the sprite sheet from another bank |
| `$80FF00` | `src/game/reset.asm` | reset entry point |
| `$80FFB0` | `src/game/header.asm` | SNES header and vectors |
| `$858000` | `src/system/init.asm` | hardware/RAM init, warm boot check, frame interrupt body |
| `$8583D0` | `src/system/vblank.asm` | per-frame register update, joypad read, vblank hook |
| `$858487` | `src/system/task.asm` | cooperative task switcher (WaitFrame = wait one frame) |
| `$8584EA` | `src/system/hw_regs.asm` | PPU/CPU register clear |
| `$8588E8` | `src/system/rng.asm` | frame counter and RNG |
| `$8589C5` | `src/system/spc_upload.asm` | SPC700 upload and sound data |
| `$85B6F5` | `src/system/sound_test.asm` | leftover sound test program, never called |
| `$85B8BB` | `src/system/sound.asm` | sound command queue |
| `$85BA4A` | `src/system/score.asm` | high score check, score addition, bonus tables |
| `$85BEE9` | `src/system/cpu_char.asm` | VS CPU opponent characters |
| `$85DE6C` | `src/system/oam.asm` | OAM slot allocator |
| `$85DF95` | `src/system/sprite_alt.asm` | sprite drawing code that the game uses (`wAltSprites`) |
| `$85E2EF` | `src/system/special_effect.asm` | fire / water / thunder ball effects |
| `$85E8B5` | `src/system/wild_ball.asm` | removed ball counters and wild ball |
| `$85E954` | `src/system/tutorial.asm` | how-to-play demo: text window, lever and button |
| `$85EE5B` | `src/system/demo_input.asm` | demo hooks for the ball color roll and the joypad |
| `$85EECF` | `src/system/boss.asm` | boss graphics, animation and health palette |
| `$85F43A` | `src/system/vs_hud.asm` | 2P win counters |
| `$85F64A` | `src/system/cpu_player.asm` | VS CPU player logic |
| `$85FE93` | `src/system/sound_restart.asm` | reloads the sound data between modes |
| `$8BF5F8` | `src/menu/sound_menu.asm` | leftover sound test with names, never called |
| `$8C8000` | `src/demo/demo_data.asm` | raw data ahead of the bank $8C code |
| `$8CF06A` | `src/demo/round_bonus.asm` | boss / survival bonus messages |
| `$8CF0FE` | `src/demo/demo_script.asm` | demo scripts: messages, input, balls, two-player boards |
| `$8CF98A` | `src/demo/boss_clear.asm` | boss defeat: board clear and palette fade |
| `$8CFB95` | `src/demo/pause_code.asm` | button codes entered while paused |
| `$8F8000` | `src/menu/screen.asm` | screen setup and clear |
| `$8F810E` | `src/menu/gfx_util.asm` | DMA, palette, tilemap, fade, sprite and math helpers |
| `$8F8EBF` | `src/menu/decompress.asm` | graphics decompression, 32/16 divide |
| `$8F8F39` | `src/menu/password.asm` | password encode and decode |
| `$8F969E` | `src/menu/text.asm` | text and digit drawing, menu backgrounds |
| `$8F9A9C` | `src/menu/logo.asm` | boot logo |
| `$8F9DF9` | `src/menu/title.asm` | title screen |
| `$8FA459` | `src/menu/mode_menu.asm` | mode select menu |
| `$8FA781` | `src/menu/options.asm` | option screens |
| `$8FAC52` | `src/menu/settings.asm` | settings and high score defaults and validation |
| `$8FB01C` | `src/menu/continue.asm` | game over / continue screen |
| `$8FB53A` | `src/menu/password_screen.asm` | password entry screen |
| `$8FBB6D` | `src/menu/ending.asm` | ending control |
| `$8FC4BA` | `src/menu/ending_scenes.asm` | ending scenes |
| `$8FE38E` | `src/menu/vs_menu.asm` | VS character select and match result |
| `$8FEB10` | `src/menu/handicap.asm` | 2P handicap select |
| `$8FEE91` | `src/menu/ranking.asm` | high score screen |
| `$8FF359` | `src/menu/copy_protection.asm` | copier check at boot, hidden message |

Raw data banks: `$81`, `$82`, `$83`, `$84`, `$86`, `$87`, `$88`, `$89`, `$8A`, `$8B`, `$8D`, `$8E`
(`src/data/`).

The listing also decoded a few bytes at `$88E821` and `$8A8F24`-`$8A8FB5`, marked "?". Nothing
references them and they do not look like code, so they are part of the raw data here.

## Gaps in the code banks

These parts belong to no routine, and no instruction refers to them directly. None is code.

| Address | Bytes | Contents |
|---|---|---|
| `$80FE56`-`$80FEFF` | 170 | padding (`$ff`) |
| `$80FF0D`-`$80FF67` | 91 | padding (`$ff`) |
| `$80FF6D`-`$80FFAF` | 67 | padding (`$ff`), then `$aa` `$bb` at the end |
| `$80FFB0`-`$80FFDF` | 48 | SNES header |
| `$8584EA`-`$8584F9` | 16 | 8 words, purpose unknown |
| `$8FEADC`-`$8FEB0F` | 52 | copy of `VersusExpressions`, not used |

[`unresolved-pointers.txt`](unresolved-pointers.txt) lists numbers in the code that may be addresses.
