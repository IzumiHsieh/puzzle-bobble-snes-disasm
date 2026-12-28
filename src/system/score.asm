; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: score.asm                                                            |
; |                                                                            |
; | description: high score check, score addition, bonus tables                |
; +----------------------------------------------------------------------------+

.segment "system_code"

; ------------------------------------------------------------------------------

; [ L_85BA4A ]  $85BA4A

L_85BA4A:
        php
        phb
        phk
        plb
        shortai
        lda     #$f4
        sta     $b0
        lda     #$7f
        sta     $b4
        sta     $b6
        jsl     QueueSound
        lda     #$f0
        sta     $b0
        lda     #$01
        sta     $b4
        lda     #$ff
        sta     $b6
        jsl     QueueSound
        lda     #$f1
        sta     $b0
        lda     #$01
        sta     $b4
        lda     #$ff
        sta     $b6
        jsl     QueueSound
        lda     #$f2
        sta     $b0
        lda     #$01
        sta     $b4
        lda     #$ff
        sta     $b6
        jsl     QueueSound
        lda     #$f3
        sta     $b0
        lda     #$01
        sta     $b4
        lda     #$ff
        sta     $b6
        jsl     QueueSound
        stz     $b0
        stz     $b4
        stz     $b6
        jsl     QueueSound
        jsl     QueueSound
        jsl     QueueSound
        jsl     QueueSound
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_85BAB7 ]  $85BAB7

L_85BAB7:
        php
        phb
        phk
        plb
        longai
        lda     wSurvival
        bne     @bad5
        lda     wTwoBoards
        beq     @bb1d
        lda     wCpuLevel
        ora     wCpuLevel+2
        beq     @bad2
        jmp     @bb99
@bad2:
        jmp     @bb55
@bad5:
        ldy     wPlayer
        lda     $0972
        cmp     $0b52
        beq     @bae5
        bcs     @bb02
        jmp     @bbda
@bae5:
        ldy     wPlayer
        lda     wScoreHi,y
        cmp     $0b56
        beq     @baf5
        bcs     @bb02
        jmp     @bbda
@baf5:
        lda     wScoreLo,y
        cmp     $0b54
        beq     @baff
        bcs     @bb02
@baff:
        jmp     @bbda
@bb02:
        lda     wScoreLo,y
        sta     $0b54
        lda     wScoreHi,y
        sta     $0b56
        lda     $0972
        sta     $0b52
        lda     #$0008
        tsb     $0b58
        jmp     @bbda
@bb1d:
        ldy     wPlayer
        lda     wScoreHi,y
        cmp     $0b44
        beq     @bb2d
        bcs     @bb3a
        jmp     @bbda
@bb2d:
        lda     wScoreLo,y
        cmp     $0b42
        beq     @bb37
        bcs     @bb3a
@bb37:
        jmp     @bbda
@bb3a:
        lda     wScoreLo,y
        sta     $0b42
        lda     wScoreHi,y
        sta     $0b44
        lda     $0992
        sta     $0b40
        lda     #$0001
        tsb     $0b58
        jmp     @bbda
@bb55:
        lda     $0b4c
        sta     $b6
        lda     $0b4e
        sta     $b8
        lda     $0b50
        sta     $ba
        lda     $0960
        sta     $b0
        lda     $0962
        sta     $b2
        lda     $096c
        sta     $b4
        lda     #$0004
        jsr     L_85BBDD
        lda     $b0
        ldy     $b2
        sta     $b2
        sty     $b0
        lda     #$0004
        jsr     L_85BBDD
        lda     $b6
        sta     $0b4c
        lda     $b8
        sta     $0b4e
        lda     $ba
        sta     $0b50
        jmp     @bbda
@bb99:
        lda     $0b46
        sta     $b6
        lda     $0b48
        sta     $b8
        lda     $0b4a
        sta     $ba
        lda     wCpuLevel
        beq     @bbb0
        lda     #$0002
@bbb0:
        tay
        lda     $0960,y
        sta     $b0
        tya
        eor     #$0002
        tay
        lda     $0960,y
        sta     $b2
        lda     $096c
        sta     $b4
        lda     #$0002
        jsr     L_85BBDD
        lda     $b6
        sta     $0b46
        lda     $b8
        sta     $0b48
        lda     $ba
        sta     $0b4a
@bbda:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_85BBDD ]  $85BBDD

L_85BBDD:
        pha
        lda     $b0
        cmp     $b6
        bcc     @bc09
        bne     @bbf8
        clc
        lda     $b8
        adc     $ba
        sta     $bc
        clc
        lda     $b2
        adc     $b4
        cmp     $bc
        bcc     @bbf8
        bra     @bc09
@bbf8:
        lda     $b0
        sta     $b6
        lda     $b2
        sta     $b8
        lda     $b4
        sta     $ba
        lda     $01,s
        tsb     $0b58
@bc09:
        pla
        rts

; ------------------------------------------------------------------------------

; [ AddScore ]  $85BC0B
; BCD, capped

AddScore:
        phy
        php
        phb
        phk
        plb
        longai
        ldy     wTwoBoards
        bne     @bc3a
        ldy     wPlayer
        sed
        clc
        lda     $08,s
        adc     wScoreLo,y
        sta     wScoreLo,y
        lda     $0a,s
        adc     wScoreHi,y
        sta     wScoreHi,y
        bcc     @bc3a
        lda     #$9990
        sta     wScoreLo,y
        lda     #$9999
        sta     wScoreHi,y
@bc3a:
        plb
        plp
        ply
        rtl

; ------------------------------------------------------------------------------

; [ L_85BC3E ]  $85BC3E

L_85BC3E:
        phy
        php
        phb
        phk
        plb
        longai
        lda     #$0000
        pha
        pha
        ldy     #$0070
@bc4d:
        sec
        lda     $0c,s
        sbc     .loword(D_85BC9C),y
        sta     $0c,s
        lda     $0e,s
        sbc     .loword(D_85BC9E),y
        sta     $0e,s
        bcc     @bc6f
        clc
        lda     $01,s
        adc     .loword(D_85BC98),y
        sta     $01,s
        lda     $03,s
        adc     .loword(D_85BC9A),y
        sta     $03,s
        bra     @bc4d
@bc6f:
        lda     $0c,s
        adc     .loword(D_85BC9C),y
        sta     $0c,s
        lda     $0e,s
        adc     .loword(D_85BC9E),y
        sta     $0e,s
        tya
        sec
        sbc     #$0008
        tay
        bpl     @bc4d
        clc
        lda     $01,s
        adc     $0c,s
        sta     $0c,s
        lda     $03,s
        adc     $0e,s
        sta     $0e,s
        pla
        pla
        plb
        plp
        ply
        rtl

; ------------------------------------------------------------------------------

; $85BC98-$85BD0F (120 bytes)

D_85BC98:
        .incbin "assets/data/bank_85/85bc98.bin", $0000, $0002
D_85BC9A:
        .incbin "assets/data/bank_85/85bc98.bin", $0002, $0002
D_85BC9C:
        .incbin "assets/data/bank_85/85bc98.bin", $0004, $0002
D_85BC9E:
        .incbin "assets/data/bank_85/85bc98.bin", $0006

; ------------------------------------------------------------------------------

; [ L_85BD10 ]  $85BD10

L_85BD10:
        phx
        phy
        php
        phb
        phk
        plb
        longai
        ldy     wTwoBoards
        bne     @bd49
        ldy     wPlayer
        cmp     #$000a
        bcs     @bd4e
        asl     a
        tax
        sed
        clc
        lda     .loword(PopScoreTbl),x
        adc     wScoreLo,y
        sta     wScoreLo,y
        lda     #$0000
        adc     wScoreHi,y
        sta     wScoreHi,y
        bcc     @bd49
        lda     #$9990
        sta     wScoreLo,y
        lda     #$9999
        sta     wScoreHi,y
@bd49:
        plb
        plp
        ply
        plx
        rtl
@bd4e:
        sec
        sbc     #$000a
        bcc     @bd7b
        pha
        sed
        clc
        lda     #$3800
        adc     wScoreLo,y
        sta     wScoreLo,y
        lda     #$0000
        adc     wScoreHi,y
        sta     wScoreHi,y
        cld
        bcc     @bd78
        lda     #$9990
        sta     wScoreLo,y
        lda     #$9999
        sta     wScoreHi,y
@bd78:
        pla
        bra     @bd4e
@bd7b:
        adc     #$000a
@bd7e:
        dec     a
        bmi     @bd49
        pha
        sed
        clc
        lda     #$0380
        adc     wScoreLo,y
        sta     wScoreLo,y
        lda     #$0000
        adc     wScoreHi,y
        sta     wScoreHi,y
        cld
        bcc     @bda5
        lda     #$9990
        sta     wScoreLo,y
        lda     #$9999
        sta     wScoreHi,y
@bda5:
        pla
        bra     @bd7e

; ------------------------------------------------------------------------------

; $85BDA8-$85BDBB (20 bytes)

PopScoreTbl:
        .incbin "assets/data/bank_85/85bda8.bin"

; ------------------------------------------------------------------------------

; [ L_85BDBC ]  $85BDBC

L_85BDBC:
        phx
        phy
        php
        phb
        phk
        plb
        longai
        ldy     wTwoBoards
        bne     @bdf9
        ldy     wPlayer
        cmp     #$0011
        bcc     @bdd4
        lda     #$0011
@bdd4:
        asl     a
        asl     a
        tax
        sed
        clc
        lda     .loword(D_85BE00),x
        adc     wScoreLo,y
        sta     wScoreLo,y
        lda     .loword(FallScoreTbl),x
        adc     wScoreHi,y
        sta     wScoreHi,y
        bcc     @bdf9
        lda     #$9990
        sta     wScoreLo,y
        lda     #$9999
        sta     wScoreHi,y
@bdf9:
        plb
        plp
        ply
        plx
        rtl

; ------------------------------------------------------------------------------

; $85BDFE-$85BE45 (72 bytes)

FallScoreTbl:
        .incbin "assets/data/bank_85/85bdfe.bin", $0000, $0002
D_85BE00:
        .incbin "assets/data/bank_85/85bdfe.bin", $0002

; ------------------------------------------------------------------------------

; [ L_85BE46 ]  $85BE46

L_85BE46:
        phy
        php
        phb
        phk
        plb
        longai
        ldy     #$0000
        sec
        sbc     #$0001
        bcc     @be65
@be56:
        sec
        sbc     #$000a
        bcc     @be65
        iny
        iny
        iny
        iny
        cpy     #$0030
        bne     @be56
@be65:
        lda     .loword(D_85BE73),y
        sta     $b2
        lda     .loword(D_85BE75),y
        sta     $b0
        plb
        plp
        ply
        rtl

; ------------------------------------------------------------------------------

; $85BE73-$85BEE8 (118 bytes)

D_85BE73:
        .incbin "assets/data/bank_85/85be73.bin", $0000, $0002
D_85BE75:
        .incbin "assets/data/bank_85/85be73.bin", $0002, $0032
; per opponent: compressed art, palette
CharArtTbl:
        .faraddr OppArt00, OppPal00   ; 0
        .faraddr OppArt01, OppPal01   ; 1
        .faraddr OppArt02, OppPal02   ; 2
        .faraddr OppArt03, OppPal03   ; 3
        .faraddr OppArt04, OppPal04   ; 4
        .faraddr OppArt05, OppPal05   ; 5
        .faraddr OppArt06, OppPal06   ; 6
        .faraddr OppArt07, OppPal07   ; 7
        .faraddr OppArt08, OppPal08   ; 8
        .faraddr OppArt09, OppPal09   ; 9
        .faraddr OppArt10, OppPal10   ; 10
