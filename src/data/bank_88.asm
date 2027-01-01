; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: bank_88.asm                                                          |
; |                                                                            |
; | description: Graphics and palettes (raw data)                              |
; +----------------------------------------------------------------------------+

.segment "bank_88"

; ------------------------------------------------------------------------------

; $888000-$88FFFF (32768 bytes, trailing $ff padding is trimmed)

D_888000:
BgTiles_888000:
        .incbin "assets/gfx/888000.lz"
        .incbin "assets/data/bank_88/888000.bin", $038b, $0240
BgPal_8885CB:
        .incbin "assets/gfx/8885CB.pal"
BgTiles_88860B:
        .incbin "assets/gfx/88860B.lz"
        .incbin "assets/data/bank_88/888000.bin", $065f, $0022
BgPal_888681:
        .incbin "assets/gfx/888681.pal"
BgTiles_8886E1:
        .incbin "assets/gfx/8886E1.lz"
        .incbin "assets/data/bank_88/888000.bin", $07aa, $00c0
BgTiles_88886A:
        .incbin "assets/gfx/88886A.lz"
BgMap_888B10:
        .incbin "assets/gfx/888B10.map"
        .incbin "assets/data/bank_88/888000.bin", $1210, $0100
BgPal_889310:
        .incbin "assets/gfx/889310.pal"
BgTiles_889350:
        .incbin "assets/gfx/889350.lz"
        .incbin "assets/data/bank_88/888000.bin", $175c, $0240
BgPal_88999C:
        .incbin "assets/gfx/88999C.pal"
BgTiles_8899DC:
        .incbin "assets/gfx/8899DC.lz"
        .incbin "assets/data/bank_88/888000.bin", $1a85, $0022
BgPal_889AA7:
        .incbin "assets/gfx/889AA7.pal"
BgTiles_889B07:
        .incbin "assets/gfx/889B07.lz"
        .incbin "assets/data/bank_88/888000.bin", $1ba1, $00c0
BgTiles_889C61:
        .incbin "assets/gfx/889C61.lz"
BgMap_88A179:
        .incbin "assets/gfx/88A179.map"
BgPal_88A879:
        .incbin "assets/gfx/88A879.pal"
; graphics: bubbles, 8-bit tiles. 1536 bytes per cell value (1-12), each with
; 4 images of 24x16 pixels shifted right by 0, 2, 4 and 6
BallTiles:
D_88A8B9:
        .incbin "assets/data/bank_88/888000.bin", $28b9, $0010
D_88A8C9:
        .incbin "assets/data/bank_88/888000.bin", $28c9, $4e70
; palettes of the Super Drunk bubble (cell value 12), copied to colors 64-79.
; UpdateBossBubbleColors counts from here: +$000 at round start, +$100 flash after a
; hit, then by health +$180 (9-12), +$1a0 (5-8), +$1c0 (1-4), +$1e0 (0)
ObjPalBoss:
        .incbin "assets/gfx/88F739.pal"
        .incbin "assets/data/bank_88/888000.bin", $7759, $0060
; palette
ObjPal0:
        .incbin "assets/gfx/88F7B9.pal"
; palette
ObjPal1:
        .incbin "assets/gfx/88F7D9.pal"
; palette
ObjPal2:
        .incbin "assets/gfx/88F7F9.pal"
; palette
ObjPal3:
        .incbin "assets/gfx/88F819.pal"
; +$100: hit flash
BossBubbleFlashPal:
        .incbin "assets/data/bank_88/888000.bin", $7839, $0020
; three palettes for LoadStageSpritePal, which is never called
UnusedStagePals:
        .incbin "assets/data/bank_88/888000.bin", $7859, $0060
; +$180: by health, four palettes of 32 bytes
BossBubbleHealthPals:
        .incbin "assets/data/bank_88/888000.bin", $78b9, $0747
