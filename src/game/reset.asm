; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: reset.asm                                                            |
; |                                                                            |
; | description: reset entry point                                             |
; +----------------------------------------------------------------------------+

.segment "reset"

; ------------------------------------------------------------------------------

; [ Reset ]  $80FF00

Reset:
        sei
        clc
        xce
        longai
        ldx     #$1fff
        txs
        jml     Init

; ------------------------------------------------------------------------------

; $80FF0D-$80FF67 (91 bytes, $ff padding)

        .incbin "assets/data/bank_80/80ff0d.bin", $0000, $005b

; ------------------------------------------------------------------------------

; [ InterruptReturn ]  $80FF68
; cop, and brk in emulation mode: nothing to do

InterruptReturn:
        rti

; ------------------------------------------------------------------------------

; [ AbortHang ]  $80FF69
; abort: stops the game

AbortHang:
        bra     AbortHang

; ------------------------------------------------------------------------------

; [ BrkHang ]  $80FF6B
; brk in native mode, so in the running game: stops the game

BrkHang:
        bra     BrkHang

; ------------------------------------------------------------------------------

; $80FF6D-$80FFAF (67 bytes, $ff padding, then $aa $bb)

        .incbin "assets/data/bank_80/80ff0d.bin", $0060
