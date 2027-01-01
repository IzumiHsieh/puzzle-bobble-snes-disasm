; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: demo_data.asm                                                        |
; |                                                                            |
; | description: raw data ahead of the bank $8C code                           |
; +----------------------------------------------------------------------------+

.segment "demo_code"

; ------------------------------------------------------------------------------

; $8C8000-$8CF069 (28778 bytes)

; built by tools/build_sound.py, because the music and samples can be edited
SoundData2:
        .incbin "build/sound/stream2.bin"
; SoundData4
        .include "build/sound/slot4.inc"
