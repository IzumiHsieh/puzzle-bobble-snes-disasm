; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: macros.inc                                                           |
; |                                                                            |
; | description: register size macros                                          |
; +----------------------------------------------------------------------------+

; set accumulator (a) and index (i) register sizes. each is a single rep/sep.

.macro longa
        .a16
        rep     #$20
.endmacro

.macro shorta
        .a8
        sep     #$20
.endmacro

.macro longi
        .i16
        rep     #$10
.endmacro

.macro shorti
        .i8
        sep     #$10
.endmacro

.macro longai
        .a16
        .i16
        rep     #$30
.endmacro

.macro shortai
        .a8
        .i8
        sep     #$30
.endmacro
