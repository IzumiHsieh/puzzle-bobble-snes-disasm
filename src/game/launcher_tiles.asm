; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: launcher_tiles.asm                                                   |
; |                                                                            |
; | description: launcher tilemap for the current aim                          |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; [ DrawWheel ]  $80CEC0

; launcher wheel: copies the tilemap frame for the current angle
DrawWheel:
        php
        phb
        shorta
        lda     #$83
        pha
        plb
        longai
        lda     wPlayer
        tay
        and     wTwoBoards
        beq     @ifPlayerNoMaskTwoBoards
        lda     wWheelFrame,y
        eor     #$007e
        bra     @join
@ifPlayerNoMaskTwoBoards:
        lda     wWheelFrame,y
@join:
        and     #$007e
        sec
@wait:
        sbc     #$0030
        bcs     @wait
        adc     #$0030
        pha
        lsr     a
        and     #$0007
        sta     wWheelStep,y
        pla
        sta     $b2
        asl     a
        asl     a
        asl     a
        sec
        sbc     $b2
        asl     a
        tay
        lda     wTwoBoards
        beq     @ifTwoBoardsZero
        lda     wPlayer
        beq     @ifPlayerZero
        jmp     @ifPlayerNonZero
@ifPlayerZero:
        ldx     #$00c8
        bra     @join2
@ifTwoBoardsZero:
        ldx     #$00d8
@join2:
        clc
        lda     .loword(WheelMaps),y
        adc     #$0c03
        sta     $7fb804,x
        lda     .loword(WheelMaps+2),y
        adc     #$0c03
        sta     $7fb842,x
        lda     .loword(WheelMaps+4),y
        adc     #$0c03
        sta     $7fb844,x
        lda     .loword(WheelMaps+6),y
        adc     #$0c03
        sta     $7fb880,x
        lda     .loword(WheelMaps+8),y
        adc     #$0c03
        sta     $7fb882,x
        lda     .loword(WheelMaps+10),y
        adc     #$0c03
        sta     $7fb884,x
        lda     .loword(WheelMaps+12),y
        adc     #$0c03
        sta     $7fb80a,x
        lda     .loword(WheelMaps+14),y
        adc     #$0c03
        sta     $7fb80c,x
        lda     .loword(WheelMaps+16),y
        adc     #$0c03
        sta     $7fb84a,x
        lda     .loword(WheelMaps+18),y
        adc     #$0c03
        sta     $7fb84c,x
        lda     .loword(WheelMaps+20),y
        adc     #$0c03
        sta     $7fb84e,x
        lda     .loword(WheelMaps+22),y
        adc     #$0c03
        sta     $7fb88a,x
        lda     .loword(WheelMaps+24),y
        adc     #$0c03
        sta     $7fb88c,x
        lda     .loword(WheelMaps+26),y
        adc     #$0c03
        sta     $7fb88e,x
        plb
        plp
        rtl
@ifPlayerNonZero:
        ldx     #$00e8
        clc
        lda     .loword(WheelMaps),y
        adc     #$4c03
        sta     $7fb80a,x
        lda     .loword(WheelMaps+2),y
        adc     #$4c03
        sta     $7fb84c,x
        lda     .loword(WheelMaps+4),y
        adc     #$4c03
        sta     $7fb84a,x
        lda     .loword(WheelMaps+6),y
        adc     #$4c03
        sta     $7fb88e,x
        lda     .loword(WheelMaps+8),y
        adc     #$4c03
        sta     $7fb88c,x
        lda     .loword(WheelMaps+10),y
        adc     #$4c03
        sta     $7fb88a,x
        lda     .loword(WheelMaps+12),y
        adc     #$4c03
        sta     $7fb804,x
        lda     .loword(WheelMaps+14),y
        adc     #$4c03
        sta     $7fb802,x
        lda     .loword(WheelMaps+16),y
        adc     #$4c03
        sta     $7fb844,x
        lda     .loword(WheelMaps+18),y
        adc     #$4c03
        sta     $7fb842,x
        lda     .loword(WheelMaps+20),y
        adc     #$4c03
        sta     $7fb840,x
        lda     .loword(WheelMaps+22),y
        adc     #$4c03
        sta     $7fb884,x
        lda     .loword(WheelMaps+24),y
        adc     #$4c03
        sta     $7fb882,x
        lda     .loword(WheelMaps+26),y
        adc     #$4c03
        sta     $7fb880,x

LauncherTilesReturn:
        plb
        plp
        rtl
