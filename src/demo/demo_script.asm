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
        beq     @f26b
        ldx     wPlayer
        lda     $0a88,x
        bmi     @f243
        beq     @f22a
        dec     $0a88,x
        bne     @f243
@f22a:
        ldy     $0a94,x
        lda     a:$0000,y
        bmi     @f243
        sta     $0a88,x
        iny
        iny
        lda     a:$0000,y
        iny
        iny
        sta     $0a8c,x
        tya
        sta     $0a94,x
@f243:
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
@f26b:
        ldx     wPlayer
        lda     $0a90,x
        cmp     wJoyHeld
        beq     @f296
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
@f296:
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
        beq     @f2b9
        dec     a
        asl     a
        asl     a
        tay
        lda     .loword(D_8CF90C),y
        sta     $0a7a
        lda     .loword(D_8CF90E),y
        sta     $0a7c
@f2b9:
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
        bpl     @f2ce
        dey
        dey
        lda     a:$0000,y
@f2ce:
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
        beq     @f309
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
@f309:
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
        beq     @f366
        lda     $0a66
        bne     @f33b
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
        bra     @f366
@f33b:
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
@f366:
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
        beq     @f38c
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
@f38c:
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
