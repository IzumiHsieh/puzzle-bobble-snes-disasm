; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: demo_script.asm                                                      |
; |                                                                            |
; | description: demo scripts: input playback and ball sequences               |
; +----------------------------------------------------------------------------+

.segment "demo_code"

; ------------------------------------------------------------------------------

; $8CF0FE-$8CF20D (272 bytes)

TutorialScript:
        .incbin "assets/data/bank_8c/8cf0fe.bin", $0000, $005e
D_8CF15C:
        .incbin "assets/data/bank_8c/8cf0fe.bin", $005e

; ------------------------------------------------------------------------------

; [ L_8CF20E ]  $8CF20E

L_8CF20E:
        longai
        phk
        plb
        phx
        phy
        lda     $0a86
        dec     a
        dec     a
        beq     @ifVar0a86Is2
        ldx     wPlayer
        lda     $0a88,x
        bmi     @join
        beq     @skipIfVar0a88Zero
        dec     $0a88,x
        bne     @join
@skipIfVar0a88Zero:
        ldy     $0a94,x
        lda     a:$0000,y
        bmi     @join
        sta     $0a88,x
        iny
        iny
        lda     a:$0000,y
        iny
        iny
        sta     $0a8c,x
        tya
        sta     $0a94,x
@join:
        lda     wJoyPress
        and     #$1000
        sta     wJoyPress
        lda     $0a90,x
        pha
        lda     $0a8c,x
        sta     $0a90,x
        sta     wJoyHeld
        pla
        eor     #$ffff
        and     $0a8c,x
        ora     wJoyPress
        sta     wJoyPress
        ply
        plx
        plb
        plp
        rtl
@ifVar0a86Is2:
        ldx     wPlayer
        lda     $0a90,x
        cmp     wJoyHeld
        beq     @skipIfVar0a90IsJoyHeld
        ldy     $0a94,x
        sta     a:$0002,y
        lda     $0a88,x
        sta     a:$0000,y
        iny
        iny
        iny
        iny
        tya
        sta     $0a94,x
        lda     wJoyHeld
        sta     $0a90,x
        lda     #$0000
        sta     $0a88,x
@skipIfVar0a90IsJoyHeld:
        inc     $0a88,x
        ply
        plx
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_8CF29E ]  $8CF29E

L_8CF29E:
        php
        phb
        phk
        plb
        longai
        lda     wDemoMode
        beq     @return
        dec     a
        asl     a
        asl     a
        tay
        lda     .loword(D_8CF90C),y
        sta     $0a7a
        lda     .loword(D_8CF90E),y
        sta     $0a7c
@return:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_8CF2BC ]  $8CF2BC

L_8CF2BC:
        phk
        plb
        pla
        phy
        lda     $0a7a,y
        tay
        lda     a:$0000,y
        bpl     @skipIfVar0000Positive
        dey
        dey
        lda     a:$0000,y
@skipIfVar0000Positive:
        iny
        iny
        pha
        phx
        lda     $05,s
        tax
        tya
        sta     $0a7a,x
        plx
        pla
        ply
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_8CF2DF ]  $8CF2DF

L_8CF2DF:
        pha
        php
        phb
        phk
        plb
        longai
        lda     wDemoMode
        beq     @return
        lda     #.loword(D_8CF8A0)
        sta     $0a62
        lda     #.loword(D_8CF8E6)
        sta     $0a68
        lda     #.loword(D_8CF8C3)
        sta     $0a64
        lda     #.loword(D_8CF8E6)
        sta     $0a6a
        stz     $0a66
        ldy     #$0043
@return:
        plb
        plp
        pla
        rtl

; ------------------------------------------------------------------------------

; [ L_8CF30D ]  $8CF30D

L_8CF30D:
        pha
        php
        phb
        phk
        plb
        longai
        lda     wDemoMode
        beq     @return
        lda     $0a66
        bne     @ifVar0a66NonZero
        phy
        ldy     $0a62
        lda     a:$0022,y
        and     #$000f
        sta     $b4
        ldy     $0a64
        lda     a:$0022,y
        and     #$000f
        sta     $b6
        inc     $0a66
        ply
        bra     @return
@ifVar0a66NonZero:
        phy
        ldy     $0a62
        lda     a:$0022,y
        and     #$00f0
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     $b4
        dey
        sty     $0a62
        ldy     $0a64
        lda     a:$0022,y
        and     #$00f0
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     $b6
        dey
        sty     $0a64
        dec     $0a66
        ply
@return:
        plb
        plp
        pla
        rtl

; ------------------------------------------------------------------------------

; [ ScriptedOverride ]  $8CF36A
; if $0A6E!=0, replace A with value from stream $0A68

ScriptedOverride:
        php
        phb
        phk
        plb
        longai
        pha
        lda     wDemoMode
        beq     @return
        pla
        phx
        ldx     $0a68,y
        lda     a:$0000,x
        and     #$000f
        inx
        pha
        txa
        sta     $0a68,y
        pla
        plx
        plb
        plp
        rtl
@return:
        pla
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; $8CF390-$8CF989 (1530 bytes)

D_8CF390:
        .incbin "assets/data/bank_8c/8cf390.bin", $0000, $0002
D_8CF392:
        .incbin "assets/data/bank_8c/8cf390.bin", $0002, $050e
D_8CF8A0:
        .incbin "assets/data/bank_8c/8cf390.bin", $0510, $0023
D_8CF8C3:
        .incbin "assets/data/bank_8c/8cf390.bin", $0533, $0023
D_8CF8E6:
        .incbin "assets/data/bank_8c/8cf390.bin", $0556, $0026
D_8CF90C:
        .incbin "assets/data/bank_8c/8cf390.bin", $057c, $0002
D_8CF90E:
        .incbin "assets/data/bank_8c/8cf390.bin", $057e
