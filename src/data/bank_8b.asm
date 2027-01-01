; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: bank_8b.asm                                                          |
; |                                                                            |
; | description: Sound data (raw data)                                         |
; +----------------------------------------------------------------------------+

.segment "bank_8b"

; ------------------------------------------------------------------------------

; $8B8000-$8BFFFF (32768 bytes, trailing $ff padding is trimmed)

; built by tools/build_sound.py, because the music and samples can be edited
SoundData1:
        .incbin "build/sound/stream1.bin"
; SoundData3
        .include "build/sound/slot3.inc"
