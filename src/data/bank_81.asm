; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: bank_81.asm                                                          |
; |                                                                            |
; | description: Aim tables, level data, shot path tables (raw data)           |
; +----------------------------------------------------------------------------+

.segment "bank_81"

; ------------------------------------------------------------------------------

; $818000-$8181FF (512 bytes)

AimTbl1:
        .incbin "assets/data/bank_81/818000.bin", $0000, $0100
AimTbl2:
        .incbin "assets/data/bank_81/818000.bin", $0100

; ------------------------------------------------------------------------------

; $818200-$818FCE (3535 bytes)

; 101 entries of 35 bytes, built from assets/levels/levels.json
LevelData:
        .incbin "build/levels/level_data.bin"

; ------------------------------------------------------------------------------

; $818FCF-$81FFFF (28721 bytes, trailing $ff padding is trimmed)

ShotPathTblRow8:
        .incbin "assets/data/bank_81/818fcf.bin", $0000, $384a
ShotPathTblRow7:
        .incbin "assets/data/bank_81/818fcf.bin", $384a
