; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: password_screen.asm                                                  |
; |                                                                            |
; | description: password entry screen                                         |
; +----------------------------------------------------------------------------+

.segment "menu_code"

; ------------------------------------------------------------------------------

; $8FB53A-$8FB5ED (180 bytes)

D_8FB53A:
        .incbin "assets/data/bank_8f/8fb53a.bin", $0000, $0048
D_8FB582:
        .incbin "assets/data/bank_8f/8fb53a.bin", $0048, $0024
D_8FB5A6:
        .incbin "assets/data/bank_8f/8fb53a.bin", $006c, $0024
D_8FB5CA:
        .incbin "assets/data/bank_8f/8fb53a.bin", $0090

; ------------------------------------------------------------------------------

; [ L_8FB5EE ]  $8FB5EE

L_8FB5EE:
.a16
.i16
        ldx     #$0000
@b5f1:
        lda     $052a,x
        sta     $b0
        lda     $04d8
        cmp     #$0022
        beq     @b611
        txa
        lsr     a
        cmp     $04ec
        bne     @b611
        lda     $04ea
        and     #$0001
        bne     @b611
        stz     $b4
        bra     @b616
@b611:
        lda     #$2000
        sta     $b4
@b616:
        txa
        asl     a
        clc
        adc     #$0194
        sta     $c0
        phx
        jsr     L_8F96E7
        plx
        inx
        inx
        cpx     #$000c
        bne     @b5f1
        rts

; ------------------------------------------------------------------------------

; [ L_8FB62B ]  $8FB62B

L_8FB62B:
        jsl     L_8F810E
        lda     $04d8
        asl     a
        tax
        lda     f:D_8FB53A,x
        sta     $c0
        txa
        lsr     a
        tax
        lda     f:D_8FB582,x
        and     #$00ff
        sta     $b0
        lda     #$2010
        sta     $b4
        jsr     L_8F9780
        lda     #$0086
        sta     $c0
        stz     $b0
        lda     $04f0
        beq     @b663
        cmp     #$0003
        bcs     @b663
        stz     $b4
        bra     @b668
@b663:
        lda     #$2010
        sta     $b4
@b668:
        jsr     L_8F9780
        lda     #$0005
        sta     $b0
        stz     $b2
        lda     $04f0
        beq     @b680
        cmp     #$0003
        bcs     @b680
        stz     $b4
        bra     @b685
@b680:
        lda     #$2000
        sta     $b4
@b685:
        stz     $b6
        lda     $04f0
        beq     @b691
        lda     $04ee
        sta     $b6
@b691:
        jsr     L_8F969E
        rts

; ------------------------------------------------------------------------------

; [ PasswordScreen ]  $8FB695
; entry $052A-$0534, cursor char $04D8, position $04EC; $22 END, $23 cancel

PasswordScreen:
        stz     $04d6
        stz     $04d8
        lda     #.loword(D_8F8A47)
        sta     $04e2
        lda     #$0078
        sta     $04e4
        stz     $04e6
        stz     $04ea
        stz     $04ec
        stz     $04ee
        stz     $04f0
        lda     #$0020
        sta     $052a
        sta     $052c
        sta     $052e
        sta     $0530
        sta     $0532
        sta     $0534
        sta     $0536
        sta     $0538
        sta     $053a
        sta     $053c
        sta     $053e
        sta     $0540
        jsl     L_8F811F
        lda     #$ffff
@b6e4:
        inc     a
        pha
        lda     #$0005
        sta     $b0
        pla
        pha
        sta     $b2
        lda     #$2000
        sta     $b4
        stz     $b6
        jsr     L_8F969E
        pla
        cmp     #$0006
        bne     @b6e4
        jsr     L_8FB62B
        stz     wPasswordValue
        lda     #$000f
        sta     wINIDISP
        bra     @b711
@b70d:
        jsl     L_8584A5
@b711:
        lda     $04d6
        bne     @b71f
        lda     #$001e
        sta     $04d6
        inc     $04ea
@b71f:
        dec     $04d6
        lda     wJoy1Press
        and     $04d2
        sta     $04e0
        lda     wJoy2Press
        and     $04d4
        ora     $04e0
        and     #$d0c0
        sta     $04e0
        lda     $04f0
        beq     @b742
        stz     $04e0
@b742:
        lda     $04e0
        and     #$8080
        beq     @b7ac
        lda     #$000b
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        lda     $04d8
        cmp     #$0020
        bne     @b772
        inc     $04ec
        lda     $04ec
        cmp     #$0006
        bne     @b7ac
        dec     $04ec
        bra     @b7ac
@b772:
        cmp     #$0021
        bne     @b781
        dec     $04ec
        bpl     @b7ac
        inc     $04ec
        bra     @b7ac
@b781:
        cmp     #$0022
        bne     @b789
        jmp     @b815
@b789:
        stz     $b0
        cmp     #$0023
        bne     @b793
        jmp     @b8fc
@b793:
        lda     $04ec
        asl     a
        tax
        lda     $04d8
        sta     $052a,x
        inc     $04ec
        lda     $04ec
        cmp     #$0006
        bne     @b7ac
        dec     $04ec
@b7ac:
        lda     $04e0
        and     #$4040
        beq     @b7e2
        lda     #$000b
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        lda     $04ec
        beq     @b7cd
        dec     a
        dec     $04ec
@b7cd:
        asl     a
        tax
@b7cf:
        lda     $052c,x
        sta     $052a,x
        inx
        inx
        cpx     #$000a
        bcc     @b7cf
        lda     #$0020
        sta     $0534
@b7e2:
        lda     $04e0
        and     #$1000
        bne     @b7ed
        jmp     @b93e
@b7ed:
        lda     $04d8
        cmp     #$0022
        bcs     @b7f8
        jmp     @b93e
@b7f8:
        lda     #$000b
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        lda     $04d8
        cmp     #$0022
        beq     @b815
        stz     $b0
        jmp     @b8fc
@b815:
        lda     $052a
        eor     $0536
        sta     $b0
        lda     $052c
        eor     $0538
        ora     $b0
        sta     $b0
        lda     $052e
        eor     $053a
        ora     $b0
        sta     $b0
        lda     $0530
        eor     $053c
        ora     $b0
        sta     $b0
        lda     $0532
        eor     $053e
        ora     $b0
        sta     $b0
        lda     $0534
        eor     $0540
        ora     $b0
        beq     @b889
        stz     $04ee
        lda     $052a
        sta     $0536
        sta     $b0
        lda     $052c
        sta     $0538
        sta     $b2
        lda     $052e
        sta     $053a
        sta     $b4
        lda     $0530
        sta     $053c
        sta     $b6
        lda     $0532
        sta     $053e
        sta     $b8
        lda     $0534
        sta     $0540
        sta     $ba
        jsr     DecodePassword          ; decode the entry
        lda     $b0
        bne     @b8f7
@b889:
        lda     #$0086
        sta     $c0
        stz     $b0
        stz     $b4
        jsr     L_8F9780
        lda     #$0005
        sta     $b0
        stz     $b2
        stz     $b4
        stz     $b6
        jsr     L_8F969E
        jsl     L_8584A5
        jsl     L_8584A5
        inc     $04ee
        lda     $04ee
        cmp     #$0004
        bne     @b8b9
        dec     $04ee
@b8b9:
        lda     #$0003
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        lda     #$0005
        sta     $b0
        stz     $b2
        lda     #$2000
        sta     $b4
        lda     $04ee
        sta     $b6
        jsr     L_8F969E
        lda     #$0078
        sta     $04f0
        lda     $04ee
        cmp     #$0003
        beq     @b8f4
        lda     #$0001
        sta     $04e4
        stz     $04e6
@b8f4:
        jmp     @b93e
@b8f7:
        lda     $b2
        sta     $052a
@b8fc:
        lda     $b0
        sta     $04d2
        lda     #$000c
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        ldx     #$001e
@b914:
        jsl     L_8584A5
        dex
        bne     @b914
        lda     #$0000
        sta     $b6
        stz     $b4
        stz     $b0
        jsl     QueueSound
        lda     $04d2
        sta     $b0
        lda     $04d4
        sta     $b2
        eor     #$ffff
        sta     $04d2
        lda     $052a
        sta     $b4
        rtl
@b93e:
        lda     $04f0
        beq     @b949
        stz     $04e0
        jmp     @ba67
@b949:
        lda     wJoy1
        and     $04d2
        sta     $04e0
        lda     wJoy2
        and     $04d4
        ora     $04e0
        and     #$0f00
        sta     $04e0
        lda     $04e0
        bne     @b969
        jmp     @ba67
@b969:
        dec     $04de
        lda     $04dc
        bne     @b97c
        dec     $04dc
        lda     #$0018
        sta     $04de
        bra     @b98a
@b97c:
        lda     $04de
        beq     @b984
        jmp     @babc
@b984:
        lda     #$0008
        sta     $04de
@b98a:
        lda     $04e0
        and     #$0800
        beq     @b9b0
        lda     #$000b
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        lda     $04d8
        tax
        lda     f:D_8FB5A6,x
        and     #$00ff
        sta     $04d8
@b9b0:
        lda     $04e0
        and     #$0400
        beq     @b9d6
        lda     #$000b
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        lda     $04d8
        tax
        lda     f:D_8FB5CA,x
        and     #$00ff
        sta     $04d8
@b9d6:
        lda     $04e0
        and     #$0200
        beq     @ba16
        lda     $04d8
        cmp     #$0023
        beq     @ba56
        lda     #$000b
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        lda     $04d8
        pha
        and     #$fff8
        sta     $04d8
        pla
        dec     a
        and     #$0007
        ora     $04d8
        sta     $04d8
        cmp     #$0027
        bne     @ba56
        lda     #$0022
        sta     $04d8
@ba16:
        lda     $04e0
        and     #$0100
        beq     @ba56
        lda     $04d8
        cmp     #$0023
        beq     @ba56
        lda     #$000b
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        lda     $04d8
        pha
        and     #$fff8
        sta     $04d8
        pla
        inc     a
        and     #$0007
        ora     $04d8
        sta     $04d8
        cmp     #$0023
        bne     @ba56
        lda     #$0020
        sta     $04d8
@ba56:
        lda     #$0078
        sta     $04e4
        stz     $04e6
        lda     #.loword(D_8F8A47)
        sta     $04e2
        bra     @babc
@ba67:
        stz     $04dc
        stz     $04de
        dec     $04e4
        bne     @babc
        inc     $04e6
        inc     $04e6
        inc     $04e6
        inc     $04e6
@ba7e:
        ldx     $04e6
        lda     $04ee
        cmp     #$0003
        beq     @ba94
        lda     $04f0
        beq     @ba94
        lda     f:D_8F869B,x
        bra     @ba98
@ba94:
        lda     f:D_8F8671,x
@ba98:
        bne     @ba9f
        stz     $04e6
        bra     @ba7e
@ba9f:
        sta     $04e2
        lda     $04ee
        cmp     #$0003
        beq     @bab5
        lda     $04f0
        beq     @bab5
        lda     f:D_8F869D,x
        bra     @bab9
@bab5:
        lda     f:D_8F8673,x
@bab9:
        sta     $04e4
@babc:
        lda     #$fff8
        sta     $b0
        lda     #$0000
        sta     $b2
        lda     $04e8
        sta     $b4
        stz     $b6
        lda     $04e2
        sta     $c0
        lda     #$008f
        sta     $c2
        jsl     L_8F84B8
        jsr     L_8FB62B
        jsr     L_8FB5EE
        lda     $04f0
        beq     @bafa
        dec     $04f0
        lda     $04f0
        cmp     #$0001
        bne     @bafa
        lda     #$0001
        sta     $04e4
        stz     $04e6
@bafa:
        jmp     @b70d

; ------------------------------------------------------------------------------

; $8FBAFD-$8FBB6C (112 bytes)

D_8FBAFD:
        .incbin "assets/data/bank_8f/8fbafd.bin", $0000, $005b
D_8FBB58:
        .incbin "assets/data/bank_8f/8fbafd.bin", $005b, $000d
; closes the versus ending, from the "end|" line of the credits
TheEndText:
        .incbin "build/credits/the_end.bin"
