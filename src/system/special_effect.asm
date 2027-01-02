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

; y, x of the rows of DrawBottomRowsAlt, by wTwoBoards * 2 + wPlayer
BottomRowPositions:
        .incbin "assets/data/bank_85/85e2ef.bin", $0000, $0008
; the effects use sprites 100-111
EffectFirstSprite:
        .incbin "assets/data/bank_85/85e2ef.bin", $0008

; ------------------------------------------------------------------------------

; [ InitSpecialEffect ]  $85E2F9
; hides the 12 sprites of the effects and makes them 16x16

InitSpecialEffect:
        php
        phb
        phk
        plb
        longai
        lda     wTwoBoards
        bne     @return
        stz     wEffectBusy
        jsr     HideEffectSprites
        lda     .loword(EffectFirstSprite)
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

; [ HideEffectSprites ]  $85E325

HideEffectSprites:
        lda     .loword(EffectFirstSprite)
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
        bne     StartEffectSkip
        clc
        lda     $b0
        sta     wEffectCellX
        adc     #$004e
        sta     wEffectX
        clc
        lda     $b2
        sta     wEffectCellY
        adc     #$001f
        sta     wEffectY
        stz     wEffectAnimPos
        stz     wEffectAnimTimer
        lda     #$0002
        sta     wEffectCellTimer
        lda     $b4                     ; effect origin = special ball: row
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        and     #$000f
        sta     wEffectRow
        ldx     wPlayer
        eor     wRowParity,x            ; parity
        and     #$0001
        ora     $b4
        and     #$000f
        sta     wEffectCol                   ; effect origin: pos
        pla
        sta     wEffectBusy
        cmp     #$0009
        beq     Fire_Setup
        cmp     #$000a
        beq     Thunder_Setup
        cmp     #$000b
        beq     Water_Setup
        stz     wEffectBusy

StartEffectReturn:
        plb
        plp
        rtl

StartEffectSkip:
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
        jsr     PlayEffectSound
        pla
        ldx     $b4
        stx     wEffectCell
        stx     wEffectOwnCell
        lda     #$3e00
        sta     wEffectAttr
        lda     #.loword(FireScript)
        sta     wEffectScript
        stz     wEffectValue
        stz     wEffectColor
        bra     StoreEffectPos

; ------------------------------------------------------------------------------

; [ Thunder_Setup ]  $85E3CA
; script $E7E3 (bolt goes right) or $E80F (left)

Thunder_Setup:
        pha
        lda     #$0016
        jsr     PlayEffectSound
        pla
        pei     ($b4)
        sta     $b4
        jsl     SpawnPop
        plx
        stx     wEffectCell
        stx     wEffectOwnCell
        lda     #$3200
        sta     wEffectAttr
        stz     wEffectValue
        stz     wEffectColor
        phy
        ldy     wPlayer
        lda     wAim,y                  ; thunder direction from bit 6 of $08BE (aim)
        ply
        and     #$0040
        sta     wThunderLeft
        bne     @ifAimHasBits0040
        lda     #.loword(ThunderScriptR)
        sta     wEffectScript
        bra     StoreEffectPos
@ifAimHasBits0040:
        lda     #.loword(ThunderScriptL)
        sta     wEffectScript
        bra     StoreEffectPos

; ------------------------------------------------------------------------------

; [ Water_Setup ]  $85E40D
; script $E83B; picks the new color

Water_Setup:
        pha
        lda     #$0017
        jsr     PlayEffectSound
        pla
        pei     ($b4)
        sta     $b4
        jsl     SpawnPop
        plx
        stx     wEffectCell
        stx     wEffectOwnCell
        lda     #$3400
        sta     wEffectAttr
        stz     wEffectAnimPos
        stz     wEffectFrame
        lda     #.loword(WaterScript)
        sta     wEffectScript
        stz     wEffectValue
        jsr     WaterPickColor          ; color for water ball
        sta     wEffectColor

StoreEffectPos:
        lda     wEffectX
        and     #$00ff
        pha
        lda     wEffectY
        and     #$00ff
        xba
        ora     $01,s
        sta     wEffectPos
        pla
        jmp     StartEffectReturn

; ------------------------------------------------------------------------------

; [ PlayEffectSound ]  $85E456
; sound A. keeps $b0-$b6

PlayEffectSound:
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
; steps the effect script at wEffectScript

RunSpecialEffect:
        php
        phb
        phk
        plb
        longai
        lda     wTwoBoards
        bne     RunEffectReturn
        lda     wEffectBusy
        beq     RunEffectReturn
        jsr     Effect_ApplyCell
        cmp     #$0009
        beq     Fire_Animate
        cmp     #$000a
        beq     Thunder_Animate
        cmp     #$000b
        bne     RunEffectReturn
        jmp     Water_Animate

RunEffectReturn:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ Fire_Animate ]  $85E4A0

Fire_Animate:
        lda     wEffectAnimTimer
        bne     @skipIfVar0a20NonZero
        ldy     wEffectAnimPos
        lda     .loword(FireAnim),y
        bne     @ifTbl85E70BNonZero
        stz     wEffectBusy
        bra     RunEffectReturn
@ifTbl85E70BNonZero:
        dec     a
        asl     a
        tax
        lda     .loword(FireFrames),x
        sta     wEffectFrame
        iny
        iny
        lda     .loword(FireAnim),y
        iny
        iny
        sty     wEffectAnimPos
@skipIfVar0a20NonZero:
        dec     a
        sta     wEffectAnimTimer
        bra     RunEffectReturn

; ------------------------------------------------------------------------------

; [ Thunder_Animate ]  $85E4CB

Thunder_Animate:
        lda     wEffectAnimTimer
        bne     @skipIfVar0a20NonZero
        ldy     wEffectAnimPos
@wait:
        lda     .loword(ThunderAnim),y
        bne     @ifTbl85E791NonZero
        tay
        bra     @wait
@ifTbl85E791NonZero:
        dec     a
        asl     a
        tax
        lda     .loword(ThunderFrames),x
        sta     wEffectFrame
        iny
        iny
        lda     .loword(ThunderAnim),y
        iny
        iny
        sty     wEffectAnimPos
@skipIfVar0a20NonZero:
        dec     a
        sta     wEffectAnimTimer
        lda     wEffectPos
        and     #$ff00
        sta     $b0
        lda     wEffectPos
        and     #$00ff
        ldy     wThunderLeft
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
        sta     wEffectPos
        jmp     RunEffectReturn

; ------------------------------------------------------------------------------

; [ Water_Animate ]  $85E523

Water_Animate:
        lda     wEffectAnimTimer
        inc     a
        cmp     #$0002
        bne     @skipIfCountIsNot2
        lda     wEffectAnimPos
        cmp     #$000e
        bcs     @ifVar0a1eAtLeast14
        inc     a
        sta     wEffectAnimPos
        bra     @ifABelowxE000
@ifVar0a1eAtLeast14:
        clc
        lda     #$0800
        adc     wEffectPos
        sta     wEffectPos
        cmp     #$e000
        bcc     @ifABelowxE000
        stz     wEffectBusy
        jmp     RunEffectReturn
@ifABelowxE000:
        lda     #$0000
@skipIfCountIsNot2:
        sta     wEffectAnimTimer
        lda     wEffectFrame
        inc     a
        cmp     #$0003
        bne     @skipIfCountIsNot3
        lda     wEffectAttr
        eor     #$4000
        sta     wEffectAttr
        lda     #$0000
@skipIfCountIsNot3:
        sta     wEffectFrame
        jmp     RunEffectReturn

EffectCellWait:
        pla
        rts

; ------------------------------------------------------------------------------

; [ Effect_ApplyCell ]  $85E572
; shared: fire/thunder write 0 (destroy), water writes the new color (recolor)

Effect_ApplyCell:
        pha
        lda     wEffectCellTimer
        beq     EffectCellWait
        dec     a
        sta     wEffectCellTimer
        bne     EffectCellWait
        ldx     wEffectCell
        lda     f:wBoard,x
        beq     @join2
        bmi     @join2
        lda     wEffectValue
        bmi     @join2
        sta     $b4
        lda     wEffectCellX
        sta     $b0
        lda     wEffectCellY
        sta     $b2
        ldy     wPlayer
        phy
        jsl     RedrawCell
        ply
        ldx     wEffectCell
        lda     wEffectValue
        sta     f:wBoard,x              ; effect writes cell (0 = destroy, else recolor)
        pha
        php
        beq     @ifVar0a38Zero
        lda     #$0500
        bra     @join
@ifVar0a38Zero:
        lda     #$0800
@join:
        cpx     wEffectOwnCell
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
        jsl     CountRemovedBall
@join2:
        ldy     wEffectScript
        lda     a:$0000,y
        sta     wEffectCellTimer
        lda     a:$0002,y
        adc     wEffectCol                   ; add script dx to origin pos
        bmi     @join3
        cmp     #$000f
        bcs     @join3
        sta     $b0
        lda     a:$0004,y
        adc     wEffectRow                   ; add script dy to origin row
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
        sta     wEffectCell
        phy
        ldy     wPlayer
        sta     $b4
        jsl     GetCellPositionFar
        ply
        lda     $b0
        sta     wEffectCellX
        lda     $b2
        sta     wEffectCellY
        lda     wEffectColor
        bra     @join4
@join3:
        lda     #$ffff
@join4:
        sta     wEffectValue
        tya
        clc
        adc     #$0006
        sta     wEffectScript
        pla
        rts

; ------------------------------------------------------------------------------

; [ DrawSpecialEffect ]  $85E638
; fire and thunder: the sprite list at wEffectFrame. water: a column of up to 14 parts

DrawSpecialEffect:
        php
        phb
        phk
        plb
        longai
        lda     wTwoBoards
        bne     @return
        jsr     HideEffectSprites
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
        lda     .loword(EffectFirstSprite)
        asl     a
        asl     a
        tay
        ldx     wEffectFrame
        lda     a:$0000,x
        sta     $b0
@countLoop:
        clc
        lda     a:$0002,x
        adc     wEffectPos
        sta     wOamBuf,y
        lda     a:$0004,x
        ora     wEffectAttr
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
        lda     .loword(EffectFirstSprite)
        asl     a
        asl     a
        tay
        clc
        lda     wEffectPos
        sta     $b0
        lda     wEffectAnimPos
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
        ora     wEffectAttr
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
        ora     wEffectAttr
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

; frame + 1 and duration, 0 = end
FireAnim:
        .incbin "assets/data/bank_85/85e70b.bin", $0000, $001a
; addresses of 6 sprite lists, and the lists: number of sprites, then position and tile of each
FireFrames:
        .include "assets/ptr/FireFrames.inc"
FireSprites:
        .incbin "assets/data/bank_85/85e70b.bin", $0026, $0060
; the same for thunder, but 0 = start again
ThunderAnim:
        .incbin "assets/data/bank_85/85e70b.bin", $0086, $000a
ThunderFrames:
        .include "assets/ptr/ThunderFrames.inc"
ThunderSprites:
        .incbin "assets/data/bank_85/85e70b.bin", $0094, $000c
FireScript:
        .incbin "assets/data/bank_85/85e70b.bin", $00a0, $0038
ThunderScriptR:
        .incbin "assets/data/bank_85/85e70b.bin", $00d8, $002c
ThunderScriptL:
        .incbin "assets/data/bank_85/85e70b.bin", $0104, $002c
WaterScript:
        .incbin "assets/data/bank_85/85e70b.bin", $0130
