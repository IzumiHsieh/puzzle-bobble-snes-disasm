; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: ceiling_gfx.asm                                                      |
; |                                                                            |
; | description: ceiling tilemap                                               |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; [ DrawCeiling ]  $80D035
; draws two more rows of ceiling above the board, only in one-player rounds: the lower edge
; the first time, solid ceiling after that

DrawCeiling:
        php
        phb
        phk
        plb
        shorta
        lda     wCeilingMap+2
        pha
        plb
        longai
        lda     wSurvival
        bne     LauncherTilesReturn
        lda     wTwoBoards
        bne     LauncherTilesReturn
        ldy     wPlayer
        lda     wCeilingMapRow,y
        clc
        bne     @ifVar08deNonZero
        lda     #$0030
        adc     wCeilingMap
        bra     @join
@ifVar08deNonZero:
        lda     wCeilingMap
@join:
        pha
        lda     wCeilingMapRow,y
        inc     a
        sta     wCeilingMapRow,y
        pla
        tay
        lda     a:$0000,y
        beq     @skipIfVar0000Zero
        adc     #$0089
@skipIfVar0000Zero:
        sta     $7fafe8,x
        lda     a:$0002,y
        beq     @skipIfVar0002Zero
        adc     #$0089
@skipIfVar0002Zero:
        sta     $7fafea,x
        lda     a:$0004,y
        beq     @skipIfVar0004Zero
        adc     #$0089
@skipIfVar0004Zero:
        sta     $7fafec,x
        lda     a:$0006,y
        beq     @skipIfVar0006Zero
        adc     #$0089
@skipIfVar0006Zero:
        sta     $7fafee,x
        lda     a:$0008,y
        beq     @skipIfVar0008Zero
        adc     #$0089
@skipIfVar0008Zero:
        sta     $7faff0,x
        lda     a:$000a,y
        beq     @skipIfVar000aZero
        adc     #$0089
@skipIfVar000aZero:
        sta     $7faff2,x
        lda     a:$000c,y
        beq     @skipIfVar000cZero
        adc     #$0089
@skipIfVar000cZero:
        sta     $7faff4,x
        lda     a:$000e,y
        beq     @skipIfVar000eZero
        adc     #$0089
@skipIfVar000eZero:
        sta     $7faff6,x
        lda     a:$0010,y
        beq     @skipIfVar0010Zero
        adc     #$0089
@skipIfVar0010Zero:
        sta     $7faff8,x
        lda     a:$0012,y
        beq     @skipIfVar0012Zero
        adc     #$0089
@skipIfVar0012Zero:
        sta     $7faffa,x
        lda     a:$0014,y
        beq     @skipIfVar0014Zero
        adc     #$0089
@skipIfVar0014Zero:
        sta     $7faffc,x
        lda     a:$0016,y
        beq     @skipIfVar0016Zero
        adc     #$0089
@skipIfVar0016Zero:
        sta     $7faffe,x
        lda     a:$0018,y
        beq     @skipIfVar0018Zero
        adc     #$0089
@skipIfVar0018Zero:
        sta     $7fb028,x
        lda     a:$001a,y
        beq     @skipIfVar001aZero
        adc     #$0089
@skipIfVar001aZero:
        sta     $7fb02a,x
        lda     a:$001c,y
        beq     @skipIfVar001cZero
        adc     #$0089
@skipIfVar001cZero:
        sta     $7fb02c,x
        lda     a:$001e,y
        beq     @skipIfVar001eZero
        adc     #$0089
@skipIfVar001eZero:
        sta     $7fb02e,x
        lda     a:$0020,y
        beq     @skipIfVar0020Zero
        adc     #$0089
@skipIfVar0020Zero:
        sta     $7fb030,x
        lda     a:$0022,y
        beq     @skipIfVar0022Zero
        adc     #$0089
@skipIfVar0022Zero:
        sta     $7fb032,x
        lda     a:$0024,y
        beq     @skipIfVar0024Zero
        adc     #$0089
@skipIfVar0024Zero:
        sta     $7fb034,x
        lda     a:$0026,y
        beq     @skipIfVar0026Zero
        adc     #$0089
@skipIfVar0026Zero:
        sta     $7fb036,x
        lda     a:$0028,y
        beq     @skipIfVar0028Zero
        adc     #$0089
@skipIfVar0028Zero:
        sta     $7fb038,x
        lda     a:$002a,y
        beq     @skipIfVar002aZero
        adc     #$0089
@skipIfVar002aZero:
        sta     $7fb03a,x
        lda     a:$002c,y
        beq     @skipIfVar002cZero
        adc     #$0089
@skipIfVar002cZero:
        sta     $7fb03c,x
        lda     a:$002e,y
        beq     @skipIfVar002eZero
        adc     #$0089
@skipIfVar002eZero:
        sta     $7fb03e,x
        plb
        plp
        rtl
