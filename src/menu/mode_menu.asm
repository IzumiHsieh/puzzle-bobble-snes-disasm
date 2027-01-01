; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: mode_menu.asm                                                        |
; |                                                                            |
; | description: mode select menu                                              |
; +----------------------------------------------------------------------------+

.segment "menu_code"

; ------------------------------------------------------------------------------

; [ L_8FA459 ]  $8FA459

L_8FA459:
.a16
        jsl     ClearBg2Map
        lda     $04d8
        asl     a
        tay
        lda     $0526
        sta     $c0
        lda     #$008f
        sta     $c2
        lda     [$c0],y
        sta     $c0
        lda     $051e
        sta     $b0
        lda     #$2010
        sta     $b4
        jsr     L_8F9780
        rts

; ------------------------------------------------------------------------------

; [ ModeMenu ]  $8FA47E

ModeMenu:
        stz     $04d2
        stz     $04d4
        lda     $b2
        beq     @ifTmpB2Zero
        dec     $04d4
        lda     #$3230
        sta     $04e8
        bra     @join
@ifTmpB2Zero:
        dec     $04d2
        lda     #$3030
        sta     $04e8
@join:
        lda     $b4
        sta     $051a
        lda     #$0000
        sta     $b6
        stz     $b4
        stz     $b0
        jsl     QueueSound
        jsr     L_8F9904
        lda     #.loword(Gfx_82A634)
        sta     $c0
        stz     $c4
        lda     #$0200
        sta     $b0
        shorta
        lda     #^Gfx_82A634
        sta     $c2
        lda     #$7f
        sta     $c6
        longa
        jsl     DecompressGfx
        lda     #$4000
        sta     $b0
        lda     #$0000
        sta     $c0
        lda     #$6000
        sta     $c4
        shorta
        lda     #$7f
        sta     $c2
        longa
        jsl     CopyToVram
        lda     #$0020
        sta     $b0
        lda     #$0100
        sta     $b2
        lda     #.loword(MenuBubPal)
        sta     $c0
        shorta
        lda     #^MenuBubPal
        sta     $c2
        longa
        jsl     LoadPalette
        jsr     L_8F97B2
        stz     $0b58
@skipIfTmpB0Zero:
        stz     $04d6
        stz     $04d8
        lda     #.loword(D_8F8A47)
        sta     $04e2
        lda     #$0078
        sta     $04e4
        stz     $04e6
        stz     $04ea
        lda     $051a
        asl     a
        tax
        lda     f:D_8FA415,x
        sta     $051c
        lda     f:D_8FA41B,x
        sta     $051e
        lda     f:D_8FA421,x
        sta     $0520
        lda     f:D_8FA427,x
        sta     $0522
        lda     f:D_8FA42D,x
        sta     $0526
        lda     f:D_8FA433,x
        sta     $0524
        jsl     ClearBg3Map
        lda     #$ffff
@loop:
        inc     a
        pha
        lda     $051a
        sta     $b0
        pla
        pha
        sta     $b2
        lda     #$2000
        sta     $b4
        stz     $b6
        jsr     L_8F969E
        pla
        cmp     $051c
        bne     @loop
        jsr     L_8FA459
        stz     wPasswordValue
        lda     #$000f
        sta     wINIDISP
        jmp     @ifJoy2PressNoBits9080
@loop2:
        jsl     WaitFrame
        lda     wJoy1Press
        and     $04d2
        and     #$9080
        bne     @join2
        lda     wJoy2Press
        and     $04d4
        and     #$9080
        bne     @join2
        jmp     @ifJoy2PressNoBits9080
@join2:
.i16
        lda     #$000c
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        ldx     #$001e
@countLoop:
        jsl     WaitFrame
        dex
        bne     @countLoop
        lda     $04d8
        cmp     #$0002
        bne     @ifVar04d8IsNot2
        sta     $b0
        lda     $04d4
        sta     $b2
        stz     wSendBg2Map
        stz     wSendBg3Map
        rtl
@ifVar04d8IsNot2:
        cmp     #$0003
        bne     @ifAIsNot3
        stz     $b4
        jsr     L_8FAD60
        jmp     @skipIfTmpB0Zero
@ifAIsNot3:
        sta     $b4
        lda     $04d4
        sta     $b2
        lda     $051a
        bne     @ifVar051aNonZero
        lda     $b4
        inc     a
        sta     $051a
        jmp     @skipIfTmpB0Zero
@ifVar051aNonZero:
        dec     a
        bne     @join3
        lda     $b4
        beq     @join3
        jsl     PasswordScreen
        lda     $b0
        bne     @join3
        jmp     @skipIfTmpB0Zero
@join3:
        stz     wCpuLevel
        stz     wCpuLevel+2
        lda     #$0003
        sta     wHandicap
        sta     wHandicap+2
        lda     $051a
        dec     a
        sta     $b0
        cmp     #$0001
        bne     @join4
        lda     $b4
        bne     @join4
        lda     $04d2
        inc     a
        sta     wCpuLevel
        lda     $04d4
        inc     a
        sta     wCpuLevel+2
@join4:
        stz     wSendBg2Map
        stz     wSendBg3Map
        rtl
@ifJoy2PressNoBits9080:
        lda     wJoy1Press
        and     $04d2
        and     #$2c00
        sta     $04e0
        lda     wJoy2Press
        and     $04d4
        and     #$2c00
        ora     $04e0
        sta     $04e0
        lda     $04e0
        bne     @ifVar04e0NonZero
        jmp     @ifVar04e0Zero
@ifVar04e0NonZero:
        lda     #$000b
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        lda     $04e0
        and     #$0800
        beq     @ifVar04e0NoBits0800
        dec     $04d8
        bpl     @join5
        lda     $0520
        dec     a
        sta     $04d8
        bra     @join5
@ifVar04e0NoBits0800:
        inc     $04d8
        lda     $04d8
        cmp     $0520
        bne     @join5
        stz     $04d8
@join5:
        jsr     L_8FA459
        lda     #$0078
        sta     $04e4
        stz     $04e6
        lda     #.loword(D_8F8A47)
        sta     $04e2
        bra     @skipIfVar04e4NonZero
@ifVar04e0Zero:
        dec     $04e4
        bne     @skipIfVar04e4NonZero
        inc     $04e6
        inc     $04e6
        inc     $04e6
        inc     $04e6
@loop3:
        ldx     $04e6
        lda     f:D_8F8671,x
        bne     @ifTbl8F8671NonZero
        stz     $04e6
        bra     @loop3
@ifTbl8F8671NonZero:
        sta     $04e2
        lda     f:D_8F8673,x
        sta     $04e4
@skipIfVar04e4NonZero:
        lda     $0522
        sta     $b0
        lda     $04d8
        asl     a
        tay
        lda     $0524
        sta     $c0
        lda     #$008f
        sta     $c2
        lda     [$c0],y
        sta     $b2
        lda     $04e8
        sta     $b4
        stz     $b6
        lda     $04e2
        sta     $c0
        lda     #$008f
        sta     $c2
        jsl     DrawSpriteList
        jmp     @loop2

; ------------------------------------------------------------------------------

; $8FA6F9-$8FA780 (136 bytes)

D_8FA6F9:
        .incbin "assets/data/bank_8f/8fa6f9.bin", $0000, $0004
D_8FA6FD:
        .incbin "assets/data/bank_8f/8fa6f9.bin", $0004, $0004
D_8FA701:
        .incbin "assets/data/bank_8f/8fa6f9.bin", $0008, $0004
D_8FA705:
        .incbin "assets/data/bank_8f/8fa6f9.bin", $000c, $0004
D_8FA709:
        .incbin "assets/data/bank_8f/8fa6f9.bin", $0010, $0022
D_8FA72B:
        .incbin "assets/data/bank_8f/8fa6f9.bin", $0032, $000a
D_8FA735:
        .incbin "assets/data/bank_8f/8fa6f9.bin", $003c, $000e
D_8FA743:
        .incbin "assets/data/bank_8f/8fa6f9.bin", $004a, $0008
D_8FA74B:
        .incbin "assets/data/bank_8f/8fa6f9.bin", $0052, $0018
D_8FA763:
        .incbin "assets/data/bank_8f/8fa6f9.bin", $006a, $000a
D_8FA76D:
        .incbin "assets/data/bank_8f/8fa6f9.bin", $0074, $0002
D_8FA76F:
        .incbin "assets/data/bank_8f/8fa6f9.bin", $0076, $0002
D_8FA771:
        .incbin "assets/data/bank_8f/8fa6f9.bin", $0078, $0002
D_8FA773:
        .incbin "assets/data/bank_8f/8fa6f9.bin", $007a, $0002
D_8FA775:
        .incbin "assets/data/bank_8f/8fa6f9.bin", $007c, $0002
D_8FA777:
        .incbin "assets/data/bank_8f/8fa6f9.bin", $007e, $0002
D_8FA779:
        .incbin "assets/data/bank_8f/8fa6f9.bin", $0080
