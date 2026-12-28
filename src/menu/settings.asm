; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: settings.asm                                                         |
; |                                                                            |
; | description: settings and high score defaults and validation               |
; +----------------------------------------------------------------------------+

.segment "menu_code"

; ------------------------------------------------------------------------------

; [ L_8FAC52 ]  $8FAC52

L_8FAC52:
.a16
.i16
        lda     #$0000
        tax
@ac56:
        sta     $0b04,x
        sta     $0b12,x
        inx
        inx
        cpx     #$000e
        bne     @ac56
        stz     $b0
        stz     $b2
@ac67:
        ldx     $b0
        lda     $0b20,x
        beq     @ac9f
        ldx     $b2
        dec     a
        bne     @ac91
        lda     f:D_8FA76D
        sta     $0b04,x
        lda     f:D_8FA76F
        sta     $0b06,x
        lda     f:D_8FA771
        sta     $0b08,x
        lda     f:D_8FA773
        sta     $0b0a,x
        bra     @ac9f
@ac91:
        lda     f:D_8FA76D
        sta     $0b0c,x
        lda     f:D_8FA76F
        sta     $0b0e,x
@ac9f:
        ldx     $b0
        lda     $0b22,x
        beq     @ace8
        ldx     $b2
        dec     a
        bne     @acc1
        lda     f:D_8FA775
        ora     $0b04,x
        sta     $0b04,x
        lda     f:D_8FA777
        ora     $0b06,x
        sta     $0b06,x
        bra     @ace8
@acc1:
        dec     a
        bne     @acda
        lda     f:D_8FA775
        ora     $0b0c,x
        sta     $0b0c,x
        lda     f:D_8FA777
        ora     $0b0e,x
        sta     $0b0e,x
        bra     @ace8
@acda:
        lda     f:D_8FA775
        ora     f:D_8FA777
        ora     $0b10,x
        sta     $0b10,x
@ace8:
        inc     $b0
        inc     $b0
        inc     $b0
        inc     $b0
        ldy     #$0000
@acf3:
        ldx     $b0
        lda     $0b20,x
        beq     @ad12
        dec     a
        asl     a
        tax
        lda     f:D_8FA763,x
        clc
        adc     $b2
        pha
        phy
        plx
        lda     f:D_8FA779,x
        plx
        ora     $0b04,x
        sta     $0b04,x
@ad12:
        inc     $b0
        inc     $b0
        iny
        iny
        cpy     #$0008
        bne     @acf3
        lda     $b0
        cmp     #$0018
        bcs     @ad31
        lda     #$000c
        sta     $b0
        lda     #$000e
        sta     $b2
        jmp     @ac67
@ad31:
        rts

L_8FAD32:
        lda     #$000c
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        ldx     #$001e
@ad45:
        jsl     L_8584A5
        dex
        bne     @ad45
        lda     #$0000
        sta     $b6
        stz     $b4
        stz     $b0
        jsl     QueueSound
        jsr     L_8FAC52
        jsr     L_8FA781
        rts

; ------------------------------------------------------------------------------

; [ L_8FAD60 ]  $8FAD60

L_8FAD60:
        jsl     L_8584A5
        jsl     L_8584A5
        lda     #$0005
        sec
        sbc     $0b38
        cmp     #$0002
        bcc     @ad75
        dec     a
@ad75:
        sta     $0538
        lda     $0b3a
        sta     $053a
        lda     $0b3c
        lsr     a
        sta     $053c
        lda     $0b3e
        sta     $0540
        lda     $b4
        and     #$0001
        sta     $052a
        asl     a
        tax
        lda     f:D_8FA6F9,x
        sta     $052c
        lda     f:D_8FA6FD,x
        sta     $052e
        lda     f:D_8FA701,x
        sta     $0530
        sta     $0532
        lda     f:D_8FA705,x
        sta     $0536
        lda     f:D_8FA709,x
        sta     $0534
        lda     $052a
        beq     @add4
        lda     $0530
        sec
        sbc     $04d2
        sta     $0530
        lda     $0532
        sec
        sbc     $04d4
        sta     $0532
@add4:
        stz     $04d6
        stz     $04d8
        stz     $04f0
        lda     #.loword(D_8F8A47)
        sta     $04e2
        lda     #.loword(D_8F8915)
        sta     $04de
        lda     #$0078
        sta     $04e4
        sta     $04ec
        stz     $04e6
        stz     $04ee
        stz     $04ea
        jsl     L_8F811F
        lda     #$ffff
@ae02:
        inc     a
        pha
        lda     $052a
        inc     a
        inc     a
        inc     a
        sta     $b0
        pla
        pha
        sta     $b2
        lda     #$2000
        sta     $b4
        stz     $b6
        jsr     L_8F969E
        pla
        cmp     $052c
        bne     @ae02
        jsr     L_8FA892
        lda     #$000f
        sta     wINIDISP
        bra     @ae2f
@ae2b:
        jsl     L_8584A5
@ae2f:
        jsr     L_8FA7B3
        jsr     L_8FA892
        jsr     L_8FA8BD
        jsr     L_8FA99A
        lda     $b4
        bne     @ae42
        jmp     L_8FAD32
@ae42:
        dec     a
        bne     @ae68
        jsr     L_8FA781
        lda     #$000c
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        ldx     #$001e
@ae5b:
        jsl     L_8584A5
        dex
        bne     @ae5b
        jsr     L_8FAD60
        jmp     L_8FAD60
@ae68:
        jmp     @ae2b

; ------------------------------------------------------------------------------

; [ L_8FAE6B ]  $8FAE6B

L_8FAE6B:
        lda     $b0
        and     #$000f
        cmp     #$0009
        bcs     @ae96
        lda     $b0
        and     #$00f0
        cmp     #$0090
        bcs     @ae96
        lda     $b0
        and     #$0f00
        cmp     #$0900
        bcs     @ae96
        lda     $b0
        and     #$f000
        cmp     #$9000
        bcs     @ae96
        stz     $b0
        rts
@ae96:
        stz     $b0
        dec     $b0
        rts

; ------------------------------------------------------------------------------

; [ L_8FAE9B ]  $8FAE9B

L_8FAE9B:
        stz     $b0
        lda     $0b40
        cmp     #$0065
        bcc     @aea8
        jmp     @af94
@aea8:
        lda     $0b42
        sta     $b0
        jsr     L_8FAE6B
        lda     $b0
        sta     $be
        lda     $0b44
        sta     $b0
        jsr     L_8FAE6B
        lda     $b0
        ora     $be
        sta     $be
        lda     $0b46
        sta     $b0
        jsr     L_8FAE6B
        lda     $b0
        ora     $be
        sta     $be
        lda     $0b4c
        sta     $b0
        jsr     L_8FAE6B
        lda     $b0
        ora     $be
        sta     $be
        lda     $0b48
        sta     $b0
        jsr     L_8FAE6B
        lda     $b0
        ora     $be
        sta     $be
        lda     $0b4e
        sta     $b0
        jsr     L_8FAE6B
        lda     $b0
        ora     $be
        sta     $be
        lda     $0b4a
        cmp     #$0064
        bcc     @af05
        jmp     @af94
@af05:
        lda     $0b50
        cmp     #$0064
        bcc     @af10
        jmp     @af94
@af10:
        lda     $0b52
        sta     $b0
        jsr     L_8FAE6B
        lda     $b0
        ora     $be
        sta     $be
        lda     $0b54
        sta     $b0
        jsr     L_8FAE6B
        lda     $b0
        ora     $be
        sta     $be
        lda     $0b56
        sta     $b0
        jsr     L_8FAE6B
        lda     $b0
        ora     $be
        bne     @af94
        ldx     #$0000
@af3d:
        lda     $0b20,x
        cmp     f:D_8FA735,x
        bcs     @af94
        lda     $0b2c,x
        cmp     f:D_8FA735,x
        bcs     @af94
        inx
        inx
        cpx     #$000c
        bne     @af3d
        lda     $0b38
        cmp     #$0005
        beq     @af6a
        cmp     #$0004
        beq     @af6a
        cmp     #$0002
        beq     @af6a
        bra     @af94
@af6a:
        lda     $0b3a
        cmp     #$0003
        bcs     @af94
        lda     $0b3c
        cmp     #$0001
        beq     @af8b
        cmp     #$0003
        beq     @af8b
        cmp     #$0005
        beq     @af8b
        cmp     #$0007
        beq     @af8b
        bra     @af94
@af8b:
        lda     $0b3e
        cmp     #$0002
        bcs     @af94
        rts
@af94:
        dec     $b0
        rts

; ------------------------------------------------------------------------------

; [ L_8FAF97 ]  $8FAF97

L_8FAF97:
        jsr     L_8FAE9B
        lda     $b0
        beq     @afff
        ldx     #$0000
@afa1:
        lda     f:D_8FA743,x
        sta     $0b38,x
        inx
        inx
        cpx     #$0008
        bne     @afa1
        ldx     #$0000
@afb2:
        lda     f:D_8FA74B,x
        sta     $0b20,x
        inx
        inx
        cpx     #$0018
        bne     @afb2
        lda     #$000a
        sta     $0b40
        lda     #$0000
        sta     $0b42
        lda     #$0030
        sta     $0b44
        lda     #$0000
        sta     $0b46
        sta     $0b4c
        lda     #$0000
        sta     $0b48
        sta     $0b4e
        lda     #$0000
        sta     $0b4a
        sta     $0b50
        lda     #$0050
        sta     $0b52
        lda     #$0000
        sta     $0b54
        lda     #$0003
        sta     $0b56
@afff:
        jsr     L_8FAC52
        lda     #$00fd
        sec
        sbc     $0b3e
        sta     $b0
        jsl     QueueSound
        rtl

; ------------------------------------------------------------------------------

; $8FB010-$8FB01B (12 bytes)

D_8FB010:
        .incbin "assets/data/bank_8f/8fb010.bin", $0000, $0004
D_8FB014:
        .incbin "assets/data/bank_8f/8fb010.bin", $0004, $0004
D_8FB018:
        .incbin "assets/data/bank_8f/8fb010.bin", $0008
