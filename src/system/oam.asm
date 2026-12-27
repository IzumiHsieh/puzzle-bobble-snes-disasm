; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: oam.asm                                                              |
; |                                                                            |
; | description: OAM slot allocator                                            |
; +----------------------------------------------------------------------------+

.segment "system_code"

; ------------------------------------------------------------------------------

; [ L_85DE6C ]  $85DE6C

L_85DE6C:
        php
        phb
        phk
        plb
        longai
        lda     $082e
        inc     a
        and     #$0007
        sta     $082e
        bne     @de88
        lda     $082c
        lsr     a
        asl     a
        inc     a
        inc     a
        sta     $082c
@de88:
        lda     $082c
        cmp     #$0006
        bcc     @de93
        stz     $082c
@de93:
        ldy     $0a0e
        bne     @deae
@de98:
        ldy     $0a0e
        bne     @deab
        ldy     $0a06
        lda     #$e000
        sta     wOamBuf,y
        jsr     L_85DF1A
        bra     @de98
@deab:
        plb
        plp
        rtl
@deae:
        lda     $0a0c
        cmp     #$0008
        beq     @deab
        tay
        asl     a
        pha
        lda     $0a0a
@debc:
        lsr     a
        lsr     a
        dey
        bne     @debc
        sta     $b0
        ply
        lda     .loword(D_85DED5-2),y
        ldy     $0a08
        and     wOamHiBuf,y
        ora     $b0
        sta     wOamHiBuf,y
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; $85DED5-$85DEE2 (14 bytes)

D_85DED5:
        .incbin "assets/data/bank_85/85ded5.bin"

; ------------------------------------------------------------------------------

; [ L_85DEE3 ]  $85DEE3

L_85DEE3:
        php
        phb
        phk
        plb
        longai
        stz     $0a0e
        jsr     L_85DF3A
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_85DEF2 ]  $85DEF2

L_85DEF2:
        phb
        phk
        plb
        jsr     L_85DF13
        plb
        rtl

; ------------------------------------------------------------------------------

; $85DEFA-$85DF01 (8 bytes)

D_85DEFA:
        .incbin "assets/data/bank_85/85defa.bin"

; ------------------------------------------------------------------------------

; [ L_85DF02 ]  $85DF02

L_85DF02:
        phb
        phk
        plb
        lsr     $0a0a
        lsr     $0a0a
        ora     $0a0a
        jsr     L_85DF20
        plb
        rtl

; ------------------------------------------------------------------------------

; [ L_85DF13 ]  $85DF13

L_85DF13:
        lda     $0a0a
        lsr     a
        lsr     a
        bra     L_85DF20

; ------------------------------------------------------------------------------

; [ L_85DF1A ]  $85DF1A

L_85DF1A:
        lda     $0a0a
        lsr     a
        sec
        ror     a

; ------------------------------------------------------------------------------

; [ L_85DF20 ]  $85DF20

L_85DF20:
        sta     $0a0a
        ldy     $0a0c
        dey
        bne     L_85DF5B
        ldy     $0a08
        sta     wOamHiBuf,y
        ldy     $0a04

L_85DF32:
        lda     a:$0000,y
        bpl     L_85DF43
        sta     $0a0e

; ------------------------------------------------------------------------------

; [ L_85DF3A ]  $85DF3A

L_85DF3A:
        ldy     wTwoBoards
        lda     .loword(D_85DF69),y
        tay
        bra     L_85DF32

L_85DF43:
.a16
        iny
        iny
        sty     $0a04
        pha
        asl     a
        asl     a
        sta     $0a06
        pla
        lsr     a
        lsr     a
        sta     $0a08
        lda     #$0008
        sta     $0a0c
        rts

L_85DF5B:
        sty     $0a0c
        lda     $0a06
        clc
        adc     #$0004
        sta     $0a06
        rts

; ------------------------------------------------------------------------------

; $85DF69-$85DF94 (44 bytes)

D_85DF69:
        .incbin "assets/data/bank_85/85df69.bin"
