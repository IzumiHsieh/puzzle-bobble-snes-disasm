; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: warning.asm                                                          |
; |                                                                            |
; | description: warning blink and ceiling shake timing (tentative)            |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; [ L_80D18D ]  $80D18D

L_80D18D:
        php
        longai
        lda     f:$0008d6
        lsr     a
        beq     @d19a
        jmp     @d1fb
@d19a:
        lda     $098c
        bne     @d1d7
        lda     $0990
        bmi     @d1d7
        bne     @d1d9
        lda     f:$0008d6
        beq     @d1d7
        lda     $7fd188
        clc
        adc     #$0010
        sta     $7fd188
        bpl     @d1bd
        eor     #$ffff
@d1bd:
        and     $7f00
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sec
        adc     $7fd186
        sta     $7fd186
        xba
        and     #$00ff
        sta     $7fd184
@d1d7:
        plp
        rtl
@d1d9:
        lda     f:$0008d6
        beq     @d1f3
        lda     $0990
        bmi     @d1f9
        lda     $7fd184
        inc     a
        inc     a
        and     #$00fe
        sta     $7fd184
        bne     @d1f9
@d1f3:
        lda     #$8000
        sta     $0990
@d1f9:
        plp
        rtl
@d1fb:
        lda     $098c
        bne     @d1d7
        lda     $0990
        bmi     @d1d7
        beq     @d20d
        lda     $7fd184
        beq     @d1f3
@d20d:
        lda     $7fd188
        and     #$00ff
        inc     a
        sta     $7fd188
        cmp     #$000a
        bcc     @d234
        lda     #$0000
        sta     $7fd188
        lda     $7fd184
        clc
        adc     #$0040
        and     #$00c0
        sta     $7fd184
@d234:
        lda     $7fd184
        xba
        ora     $7fd188
        sta     $7fd188
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_80D243 ]  $80D243

L_80D243:
        php
        longai
        ldy     wPlayer
        jsr     L_80D24E
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_80D24E ]  $80D24E

L_80D24E:
        lda     wBossFlag
        beq     @d259
        lda     #$0008
        sta     wDropCountdown,y
@d259:
        lda     wDropCountdown,y
        cmp     #$0003
        bcc     @d26e
        lda     #$0000
        sta     $08a6,y
        sta     $08aa,y
        sta     $0834,y
        rts
@d26e:
        asl     a
        asl     a
        asl     a
        dec     a
        pha
        lda     $0834,y
        bne     @d287
        lda     #$0009
        sta     $0834,y
        sta     $0832
        lda     #$000a
        sta     $0830
@d287:
        lda     $08aa,y
        inc     a
        sta     $08aa,y
        and     $01,s
        beq     @d295
        lda     #$0002
@d295:
        sta     $08a6,y
        pla
        rts
