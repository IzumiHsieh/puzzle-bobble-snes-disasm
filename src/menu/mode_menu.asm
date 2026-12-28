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
        jsl     L_8F810E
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
        beq     @a493
        dec     $04d4
        lda     #$3230
        sta     $04e8
        bra     @a49c
@a493:
        dec     $04d2
        lda     #$3030
        sta     $04e8
@a49c:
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
        jsl     L_8F818F
        lda     #$0020
        sta     $b0
        lda     #$0100
        sta     $b2
        lda     #.loword(D_83FBBE)
        sta     $c0
        shorta
        lda     #^D_83FBBE
        sta     $c2
        longa
        jsl     L_8F81E4
        jsr     L_8F97B2
        stz     $0b58
@a509:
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
        jsl     L_8F811F
        lda     #$ffff
@a557:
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
        bne     @a557
        jsr     L_8FA459
        stz     wPasswordValue
        lda     #$000f
        sta     wINIDISP
        jmp     @a635
@a581:
        jsl     L_8584A5
        lda     wJoy1Press
        and     $04d2
        and     #$9080
        bne     @a59e
        lda     wJoy2Press
        and     $04d4
        and     #$9080
        bne     @a59e
        jmp     @a635
@a59e:
.i16
        lda     #$000c
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        ldx     #$001e
@a5b1:
        jsl     L_8584A5
        dex
        bne     @a5b1
        lda     $04d8
        cmp     #$0002
        bne     @a5ce
        sta     $b0
        lda     $04d4
        sta     $b2
        stz     $0370
        stz     $0372
        rtl
@a5ce:
        cmp     #$0003
        bne     @a5db
        stz     $b4
        jsr     L_8FAD60
        jmp     @a509
@a5db:
        sta     $b4
        lda     $04d4
        sta     $b2
        lda     $051a
        bne     @a5f0
        lda     $b4
        inc     a
        sta     $051a
        jmp     @a509
@a5f0:
        dec     a
        bne     @a602
        lda     $b4
        beq     @a602
        jsl     PasswordScreen
        lda     $b0
        bne     @a602
        jmp     @a509
@a602:
        stz     wCpuLevel
        stz     wCpuLevel+2
        lda     #$0003
        sta     $0a42
        sta     $0a44
        lda     $051a
        dec     a
        sta     $b0
        cmp     #$0001
        bne     @a62e
        lda     $b4
        bne     @a62e
        lda     $04d2
        inc     a
        sta     wCpuLevel
        lda     $04d4
        inc     a
        sta     wCpuLevel+2
@a62e:
        stz     $0370
        stz     $0372
        rtl
@a635:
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
        bne     @a658
        jmp     @a6a0
@a658:
        lda     #$000b
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        lda     $04e0
        and     #$0800
        beq     @a67e
        dec     $04d8
        bpl     @a68c
        lda     $0520
        dec     a
        sta     $04d8
        bra     @a68c
@a67e:
        inc     $04d8
        lda     $04d8
        cmp     $0520
        bne     @a68c
        stz     $04d8
@a68c:
        jsr     L_8FA459
        lda     #$0078
        sta     $04e4
        stz     $04e6
        lda     #.loword(D_8F8A47)
        sta     $04e2
        bra     @a6c9
@a6a0:
        dec     $04e4
        bne     @a6c9
        inc     $04e6
        inc     $04e6
        inc     $04e6
        inc     $04e6
@a6b1:
        ldx     $04e6
        lda     f:D_8F8671,x
        bne     @a6bf
        stz     $04e6
        bra     @a6b1
@a6bf:
        sta     $04e2
        lda     f:D_8F8673,x
        sta     $04e4
@a6c9:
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
        jsl     L_8F84B8
        jmp     @a581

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
