; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: special_effect.asm                                                   |
; |                                                                            |
; | description: fire / water / thunder ball effects                           |
; +----------------------------------------------------------------------------+

.segment "system_code"

; ------------------------------------------------------------------------------

; $85E2EF-$85E2F8 (10 bytes)

D_85E2EF:
        .incbin "assets/data/bank_85/85e2ef.bin", $0000, $0008
D_85E2F7:
        .incbin "assets/data/bank_85/85e2ef.bin", $0008

; ------------------------------------------------------------------------------

; [ L_85E2F9 ]  $85E2F9

L_85E2F9:
        php
        phb
        phk
        plb
        longai
        lda     wTwoBoards
        bne     @return
        stz     wEffectBusy
        jsr     L_85E325
        lda     .loword(D_85E2F7)
        lsr     a
        lsr     a
        tay
        lda     #$aaaa
        sta     wOamHiBuf,y
        lda     wOamHiBuf+2,y
        and     #$ff00
        ora     #$00aa
        sta     wOamHiBuf+2,y
@return:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_85E325 ]  $85E325

L_85E325:
        lda     .loword(D_85E2F7)
        asl     a
        asl     a
        tay
        ldx     #$000c
        lda     #$e000
@countLoop:
        sta     wOamBuf,y
        iny
        iny
        iny
        iny
        dex
        bne     @countLoop
        rts

; ------------------------------------------------------------------------------

; [ StartSpecialEffect ]  $85E33C
; A = special type; skipped in 2P

StartSpecialEffect:
        php
        phb
        phk
        plb
        longai
        pha
        lda     wTwoBoards
        bne     L_85E3A2
        clc
        lda     $b0
        sta     $0a2c
        adc     #$004e
        sta     $0a1a
        clc
        lda     $b2
        sta     $0a2e
        adc     #$001f
        sta     $0a1c
        stz     $0a1e
        stz     $0a20
        lda     #$0002
        sta     $0a2a
        lda     $b4                     ; effect origin = special ball: row
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        and     #$000f
        sta     $0a32
        ldx     wPlayer
        eor     wRowParity,x            ; parity
        and     #$0001
        ora     $b4
        and     #$000f
        sta     $0a30                   ; effect origin: pos
        pla
        sta     wEffectBusy
        cmp     #$0009
        beq     Fire_Setup
        cmp     #$000a
        beq     Thunder_Setup
        cmp     #$000b
        beq     Water_Setup
        stz     wEffectBusy

L_85E39F:
        plb
        plp
        rtl

L_85E3A2:
        pla
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ Fire_Setup ]  $85E3A6
; effect script $E7AB

Fire_Setup:
        pha
        lda     #$0015
        jsr     L_85E456
        pla
        ldx     $b4
        stx     $0a36
        stx     $0a3e
        lda     #$3e00
        sta     $0a26
        lda     #.loword(FireScript)
        sta     wEffectScript
        stz     $0a38
        stz     $0a3a
        bra     L_85E43F

; ------------------------------------------------------------------------------

; [ Thunder_Setup ]  $85E3CA
; script $E7E3 (bolt goes right) or $E80F (left)

Thunder_Setup:
        pha
        lda     #$0016
        jsr     L_85E456
        pla
        pei     ($b4)
        sta     $b4
        jsl     SpawnPop
        plx
        stx     $0a36
        stx     $0a3e
        lda     #$3200
        sta     $0a26
        stz     $0a38
        stz     $0a3a
        phy
        ldy     wPlayer
        lda     wAim,y                  ; thunder direction from bit 6 of $08BE (aim)
        ply
        and     #$0040
        sta     $0a28
        bne     @ifAimHasBits0040
        lda     #.loword(ThunderScriptR)
        sta     wEffectScript
        bra     L_85E43F
@ifAimHasBits0040:
        lda     #.loword(ThunderScriptL)
        sta     wEffectScript
        bra     L_85E43F

; ------------------------------------------------------------------------------

; [ Water_Setup ]  $85E40D
; script $E83B; picks the new color

Water_Setup:
        pha
        lda     #$0017
        jsr     L_85E456
        pla
        pei     ($b4)
        sta     $b4
        jsl     SpawnPop
        plx
        stx     $0a36
        stx     $0a3e
        lda     #$3400
        sta     $0a26
        stz     $0a1e
        stz     $0a22
        lda     #.loword(WaterScript)
        sta     wEffectScript
        stz     $0a38
        jsr     WaterPickColor          ; color for water ball
        sta     $0a3a

L_85E43F:
        lda     $0a1a
        and     #$00ff
        pha
        lda     $0a1c
        and     #$00ff
        xba
        ora     $01,s
        sta     $0a24
        pla
        jmp     L_85E39F

; ------------------------------------------------------------------------------

; [ L_85E456 ]  $85E456

L_85E456:
        pei     ($b0)
        pei     ($b2)
        pei     ($b4)
        pei     ($b6)
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        pla
        sta     $b6
        pla
        sta     $b4
        pla
        sta     $b2
        pla
        sta     $b0
        rts

; ------------------------------------------------------------------------------

; [ RunSpecialEffect ]  $85E478
; steps the effect script at $0A3C

RunSpecialEffect:
        php
        phb
        phk
        plb
        longai
        lda     wTwoBoards
        bne     L_85E49D
        lda     wEffectBusy
        beq     L_85E49D
        jsr     Effect_ApplyCell
        cmp     #$0009
        beq     Fire_Animate
        cmp     #$000a
        beq     Thunder_Animate
        cmp     #$000b
        bne     L_85E49D
        jmp     Water_Animate

L_85E49D:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ Fire_Animate ]  $85E4A0

Fire_Animate:
        lda     $0a20
        bne     @skipIfVar0a20NonZero
        ldy     $0a1e
        lda     .loword(D_85E70B),y
        bne     @ifTbl85E70BNonZero
        stz     wEffectBusy
        bra     L_85E49D
@ifTbl85E70BNonZero:
        dec     a
        asl     a
        tax
        lda     .loword(D_85E725),x
        sta     $0a22
        iny
        iny
        lda     .loword(D_85E70B),y
        iny
        iny
        sty     $0a1e
@skipIfVar0a20NonZero:
        dec     a
        sta     $0a20
        bra     L_85E49D

; ------------------------------------------------------------------------------

; [ Thunder_Animate ]  $85E4CB

Thunder_Animate:
        lda     $0a20
        bne     @skipIfVar0a20NonZero
        ldy     $0a1e
@wait:
        lda     .loword(D_85E791),y
        bne     @ifTbl85E791NonZero
        tay
        bra     @wait
@ifTbl85E791NonZero:
        dec     a
        asl     a
        tax
        lda     .loword(D_85E79B),x
        sta     $0a22
        iny
        iny
        lda     .loword(D_85E791),y
        iny
        iny
        sty     $0a1e
@skipIfVar0a20NonZero:
        dec     a
        sta     $0a20
        lda     $0a24
        and     #$ff00
        sta     $b0
        lda     $0a24
        and     #$00ff
        ldy     $0a28
        beq     @ifVar0a28Zero
        dec     a
        dec     a
        cmp     #$0000
        bpl     @join
        stz     wEffectBusy
        bra     @join
@ifVar0a28Zero:
        inc     a
        inc     a
        cmp     #$00f0
        bmi     @join
        stz     wEffectBusy
@join:
        ora     $b0
        sta     $0a24
        jmp     L_85E49D

; ------------------------------------------------------------------------------

; [ Water_Animate ]  $85E523

Water_Animate:
        lda     $0a20
        inc     a
        cmp     #$0002
        bne     @skipIfCountIsNot2
        lda     $0a1e
        cmp     #$000e
        bcs     @ifVar0a1eAtLeast14
        inc     a
        sta     $0a1e
        bra     @ifABelowxE000
@ifVar0a1eAtLeast14:
        clc
        lda     #$0800
        adc     $0a24
        sta     $0a24
        cmp     #$e000
        bcc     @ifABelowxE000
        stz     wEffectBusy
        jmp     L_85E49D
@ifABelowxE000:
        lda     #$0000
@skipIfCountIsNot2:
        sta     $0a20
        lda     $0a22
        inc     a
        cmp     #$0003
        bne     @skipIfCountIsNot3
        lda     $0a26
        eor     #$4000
        sta     $0a26
        lda     #$0000
@skipIfCountIsNot3:
        sta     $0a22
        jmp     L_85E49D

L_85E570:
        pla
        rts

; ------------------------------------------------------------------------------

; [ Effect_ApplyCell ]  $85E572
; shared: fire/thunder write 0 (destroy), water writes the new color (recolor)

Effect_ApplyCell:
        pha
        lda     $0a2a
        beq     L_85E570
        dec     a
        sta     $0a2a
        bne     L_85E570
        ldx     $0a36
        lda     f:wBoard,x
        beq     @join2
        bmi     @join2
        lda     $0a38
        bmi     @join2
        sta     $b4
        lda     $0a2c
        sta     $b0
        lda     $0a2e
        sta     $b2
        ldy     wPlayer
        phy
        jsl     RedrawCell
        ply
        ldx     $0a36
        lda     $0a38
        sta     f:wBoard,x              ; effect writes cell (0 = destroy, else recolor)
        pha
        php
        beq     @ifVar0a38Zero
        lda     #$0500
        bra     @join
@ifVar0a38Zero:
        lda     #$0800
@join:
        cpx     $0a3e
        beq     @skipIfXIsVar0a3e
        pea     $0000
        pha
        jsl     AddScore
        pla
        pla
@skipIfXIsVar0a3e:
        plp
        pla
        bne     @join2
        tyx
        dec     wBallCount,x
        jsl     L_85E8B5
@join2:
        ldy     wEffectScript
        lda     a:$0000,y
        sta     $0a2a
        lda     a:$0002,y
        adc     $0a30                   ; add script dx to origin pos
        bmi     @join3
        cmp     #$000f
        bcs     @join3
        sta     $b0
        lda     a:$0004,y
        adc     $0a32                   ; add script dy to origin row
        bmi     @join3
        cmp     #$000e
        bcs     @join3
        asl     a
        asl     a
        asl     a
        asl     a
        ora     $b0
        sta     $b0
        lda     wPlayer
        lsr     a
        xba
        ora     $b0
        and     #$01fe
        sta     $0a36
        phy
        ldy     wPlayer
        sta     $b4
        jsl     GetCellPositionFar
        ply
        lda     $b0
        sta     $0a2c
        lda     $b2
        sta     $0a2e
        lda     $0a3a
        bra     @join4
@join3:
        lda     #$ffff
@join4:
        sta     $0a38
        tya
        clc
        adc     #$0006
        sta     wEffectScript
        pla
        rts

; ------------------------------------------------------------------------------

; [ L_85E638 ]  $85E638

L_85E638:
        php
        phb
        phk
        plb
        longai
        lda     wTwoBoards
        bne     @return
        jsr     L_85E325
        lda     wEffectBusy
        cmp     #$0009
        beq     @join
        cmp     #$000a
        beq     @join
        cmp     #$000b
        beq     @ifAIs11
@return:
        plb
        plp
        rtl
@join:
        lda     .loword(D_85E2F7)
        asl     a
        asl     a
        tay
        ldx     $0a22
        lda     a:$0000,x
        sta     $b0
@countLoop:
        clc
        lda     a:$0002,x
        adc     $0a24
        sta     wOamBuf,y
        lda     a:$0004,x
        ora     $0a26
        sta     wOamBuf+2,y
        iny
        iny
        iny
        iny
        inx
        inx
        inx
        inx
        dec     $b0
        bne     @countLoop
        bra     @return
@ifAIs11:
        lda     .loword(D_85E2F7)
        asl     a
        asl     a
        tay
        clc
        lda     $0a24
        sta     $b0
        lda     $0a1e
        sta     $b2
        lda     #$000b
        sta     $b4
@countLoop2:
        dec     $b2
        bmi     @skipIfTmpB2Negative
        lda     $b0
        cmp     #$e000
        bcs     @skipIfTmpB0AtLeastxE000
        sta     wOamBuf,y
        clc
        adc     #$1000
        sta     $b0
        lda     #$01ae
        ora     $0a26
        sta     wOamBuf+2,y
        iny
        iny
        iny
        iny
        dec     $b4
        beq     @return
        dec     $b2
        bpl     @countLoop2
        lda     $b0
        sec
        sbc     #$0800
        sta     $b0
@skipIfTmpB2Negative:
        lda     $b0
        cmp     #$e000
        bcs     @skipIfTmpB0AtLeastxE000
        sta     wOamBuf,y
        lda     #$01c0
        ora     $0a26
        sta     wOamBuf+2,y
@skipIfTmpB0AtLeastxE000:
        jmp     @return

; ------------------------------------------------------------------------------

; [ WaterPickColor ]  $85E6E7
; rarest color present; ties -> lowest number

WaterPickColor:
        phx
        phy
        ldx     #$000e
        phx
@countLoop:
        dec     wColorCounts,x
        dex
        dex
        bpl     @countLoop
        plx
        txy
        dey
        dey
@countLoop2:
        lda     wColorCounts,x
        cmp     wColorCounts,y
        bcc     @skipIfColorCountsBelowColorCounts
        tyx
@skipIfColorCountsBelowColorCounts:
        dey
        dey
        bpl     @countLoop2
        txa
        lsr     a
        inc     a
        ply
        plx
        rts

; ------------------------------------------------------------------------------

; $85E70B-$85E8B4 (426 bytes)

D_85E70B:
        .incbin "assets/data/bank_85/85e70b.bin", $0000, $001a
D_85E725:
        .incbin "assets/data/bank_85/85e70b.bin", $001a, $006c
D_85E791:
        .incbin "assets/data/bank_85/85e70b.bin", $0086, $000a
D_85E79B:
        .incbin "assets/data/bank_85/85e70b.bin", $0090, $0010
FireScript:
        .incbin "assets/data/bank_85/85e70b.bin", $00a0, $0038
ThunderScriptR:
        .incbin "assets/data/bank_85/85e70b.bin", $00d8, $002c
ThunderScriptL:
        .incbin "assets/data/bank_85/85e70b.bin", $0104, $002c
WaterScript:
        .incbin "assets/data/bank_85/85e70b.bin", $0130
