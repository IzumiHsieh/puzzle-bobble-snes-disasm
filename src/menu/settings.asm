; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: settings.asm                                                         |
; |                                                                            |
; | description: settings and high score defaults and validation               |
; +----------------------------------------------------------------------------+

.segment "menu_code"

; ------------------------------------------------------------------------------

; [ BuildButtonMap ]  $8FAC52
; fills wButtonMap of both players from wButtonSettings

BuildButtonMap:
.a16
.i16
        lda     #$0000
        tax
@loop:
        sta     wButtonMap,x
        sta     wButtonMap+14,x
        inx
        inx
        cpx     #$000e
        bne     @loop
        stz     $b0
        stz     $b2
@loop2:
        ldx     $b0
        lda     wButtonSettings,x
        beq     @skipIfVar0b20Zero
        ldx     $b2
        dec     a
        bne     @ifCountNonZero
        lda     f:PadMasks
        sta     wButtonMap,x
        lda     f:PadMasks+2
        sta     wButtonMap+2,x
        lda     f:PadMasks+4
        sta     wButtonMap+4,x
        lda     f:PadMasks+6
        sta     wButtonMap+6,x
        bra     @skipIfVar0b20Zero
@ifCountNonZero:
        lda     f:PadMasks
        sta     wButtonMap+8,x
        lda     f:PadMasks+2
        sta     wButtonMap+10,x
@skipIfVar0b20Zero:
        ldx     $b0
        lda     wButtonSettings+2,x
        beq     @skipIfVar0b22Zero
        ldx     $b2
        dec     a
        bne     @ifCountNonZero2
        lda     f:ShoulderMasks
        ora     wButtonMap,x
        sta     wButtonMap,x
        lda     f:ShoulderMasks+2
        ora     wButtonMap+2,x
        sta     wButtonMap+2,x
        bra     @skipIfVar0b22Zero
@ifCountNonZero2:
        dec     a
        bne     @ifCountNonZero3
        lda     f:ShoulderMasks
        ora     wButtonMap+8,x
        sta     wButtonMap+8,x
        lda     f:ShoulderMasks+2
        ora     wButtonMap+10,x
        sta     wButtonMap+10,x
        bra     @skipIfVar0b22Zero
@ifCountNonZero3:
        lda     f:ShoulderMasks
        ora     f:ShoulderMasks+2
        ora     wButtonMap+12,x
        sta     wButtonMap+12,x
@skipIfVar0b22Zero:
        inc     $b0
        inc     $b0
        inc     $b0
        inc     $b0
        ldy     #$0000
@loop3:
        ldx     $b0
        lda     wButtonSettings,x
        beq     @skipIfVar0b20Zero2
        dec     a
        asl     a
        tax
        lda     f:ButtonMapOffsets,x
        clc
        adc     $b2
        pha
        phy
        plx
        lda     f:ButtonMasks,x
        plx
        ora     wButtonMap,x
        sta     wButtonMap,x
@skipIfVar0b20Zero2:
        inc     $b0
        inc     $b0
        iny
        iny
        cpy     #$0008
        bne     @loop3
        lda     $b0
        cmp     #$0018
        bcs     @return
        lda     #$000c
        sta     $b0
        lda     #$000e
        sta     $b2
        jmp     @loop2
@return:
        rts

; ------------------------------------------------------------------------------

; [ LeaveOptions ]  $8FAD32
; the end of OptionsScreen: stores the button map and the options

LeaveOptions:
        lda     #$000c
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        ldx     #$001e
@countLoop:
        jsl     WaitFrame
        dex
        bne     @countLoop
        lda     #$0000
        sta     $b6
        stz     $b4
        stz     $b0
        jsl     QueueSound
        jsr     BuildButtonMap
        jsr     StoreOptions
        rts

; ------------------------------------------------------------------------------

; [ OptionsScreen ]  $8FAD60
; the options ($b4 = 0) or the button settings ($b4 = 1). the button settings return to
; the options. $0538-$053d are the choices on the screen: game level, strength of the
; computer, match length. $0540 is the sound mode, which the screen neither shows nor changes

OptionsScreen:
        jsl     WaitFrame
        jsl     WaitFrame
        lda     #$0005
        sec
        sbc     wDropSetting
        cmp     #$0002
        bcc     @skipIfTbl8584A5ResultBelow2
        dec     a
@skipIfTbl8584A5ResultBelow2:
        sta     $0538
        lda     wDifficulty
        sta     $053a
        lda     wMatchLength
        lsr     a
        sta     $053c
        lda     wSoundMode
        sta     $0540
        lda     $b4
        and     #$0001
        sta     $052a
        asl     a
        tax
        lda     f:OptionsLastMessage,x
        sta     $052c
        lda     f:OptionsBoxShapeTbl,x
        sta     $052e
        lda     f:OptionsItems,x
        sta     $0530
        sta     $0532
        lda     f:OptionsBoxPosTbl,x
        sta     $0536
        lda     f:OptionsCursorYTbl,x
        sta     $0534
        lda     $052a
        beq     @skipIfVar052aZero
        lda     $0530
        sec
        sbc     $04d2
        sta     $0530
        lda     $0532
        sec
        sbc     $04d4
        sta     $0532
@skipIfVar052aZero:
        stz     $04d6
        stz     $04d8
        stz     $04f0
        lda     #.loword(BubCursorList)
        sta     $04e2
        lda     #.loword(BobCursorList)
        sta     $04de
        lda     #$0078
        sta     $04e4
        sta     $04ec
        stz     $04e6
        stz     $04ee
        stz     $04ea
        jsl     ClearBg3Map
        lda     #$ffff
@loop:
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
        jsr     DrawMessage
        pla
        cmp     $052c
        bne     @loop
        jsr     DrawOptionsBox
        lda     #$000f
        sta     wINIDISP
        bra     @join
@loop2:
        jsl     WaitFrame
@join:
        jsr     DrawOptionsSprites
        jsr     DrawOptionsBox
        jsr     DrawOptionValues
        jsr     HandleOptionsInput
        lda     $b4
        bne     @ifTmpB4NonZero
        jmp     LeaveOptions
@ifTmpB4NonZero:
        dec     a
        bne     @ifCountNonZero
        jsr     StoreOptions
        lda     #$000c
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        ldx     #$001e
@countLoop:
        jsl     WaitFrame
        dex
        bne     @countLoop
        jsr     OptionsScreen
        jmp     OptionsScreen
@ifCountNonZero:
        jmp     @loop2

; ------------------------------------------------------------------------------

; [ CheckBcd ]  $8FAE6B
; $b0 = 0 if it is a BCD number, $ffff if not.
; bug: it also rejects the digit 9

CheckBcd:
        lda     $b0
        and     #$000f
        cmp     #$0009
        bcs     @join
        lda     $b0
        and     #$00f0
        cmp     #$0090
        bcs     @join
        lda     $b0
        and     #$0f00
        cmp     #$0900
        bcs     @join
        lda     $b0
        and     #$f000
        cmp     #$9000
        bcs     @join
        stz     $b0
        rts
@join:
        stz     $b0
        dec     $b0
        rts

; ------------------------------------------------------------------------------

; [ CheckSavedData ]  $8FAE9B
; $b0 = 0 if all settings and records in RAM are possible values

CheckSavedData:
        stz     $b0
        lda     wBestStage
        cmp     #$0065
        bcc     @ifVar0b40Below101
        jmp     @join3
@ifVar0b40Below101:
        lda     wBestScoreLo
        sta     $b0
        jsr     CheckBcd
        lda     $b0
        sta     $be
        lda     wBestScoreHi
        sta     $b0
        jsr     CheckBcd
        lda     $b0
        ora     $be
        sta     $be
        lda     wBestComWins
        sta     $b0
        jsr     CheckBcd
        lda     $b0
        ora     $be
        sta     $be
        lda     wBestVsWins
        sta     $b0
        jsr     CheckBcd
        lda     $b0
        ora     $be
        sta     $be
        lda     wBestComLosses
        sta     $b0
        jsr     CheckBcd
        lda     $b0
        ora     $be
        sta     $be
        lda     wBestVsLosses
        sta     $b0
        jsr     CheckBcd
        lda     $b0
        ora     $be
        sta     $be
        lda     wBestComDraws
        cmp     #$0064
        bcc     @ifVar0b4aBelow100
        jmp     @join3
@ifVar0b4aBelow100:
        lda     wBestVsDraws
        cmp     #$0064
        bcc     @ifVar0b50Below100
        jmp     @join3
@ifVar0b50Below100:
        lda     wBestSurvival
        sta     $b0
        jsr     CheckBcd
        lda     $b0
        ora     $be
        sta     $be
        lda     wBestSurvivalLo
        sta     $b0
        jsr     CheckBcd
        lda     $b0
        ora     $be
        sta     $be
        lda     wBestSurvivalHi
        sta     $b0
        jsr     CheckBcd
        lda     $b0
        ora     $be
        bne     @join3
        ldx     #$0000
@loop:
        lda     wButtonSettings,x
        cmp     f:ButtonChoices,x
        bcs     @join3
        lda     wButtonSettings+12,x
        cmp     f:ButtonChoices,x
        bcs     @join3
        inx
        inx
        cpx     #$000c
        bne     @loop
        lda     wDropSetting
        cmp     #$0005
        beq     @join
        cmp     #$0004
        beq     @join
        cmp     #$0002
        beq     @join
        bra     @join3
@join:
        lda     wDifficulty
        cmp     #$0003
        bcs     @join3
        lda     wMatchLength
        cmp     #$0001
        beq     @join2
        cmp     #$0003
        beq     @join2
        cmp     #$0005
        beq     @join2
        cmp     #$0007
        beq     @join2
        bra     @join3
@join2:
        lda     wSoundMode
        cmp     #$0002
        bcs     @join3
        rts
@join3:
        dec     $b0
        rts

; ------------------------------------------------------------------------------

; [ InitSavedData ]  $8FAF97
; at power-on and reset: resets all settings and records if one of them is not valid.
; they survive a reset otherwise. because of the bug in CheckBcd, a single digit 9 in a
; record is enough to lose everything

InitSavedData:
        jsr     CheckSavedData
        lda     $b0
        beq     @skipIfTmpB0Zero
        ldx     #$0000
@loop:
        lda     f:DefaultOptions,x
        sta     wDropSetting,x
        inx
        inx
        cpx     #$0008
        bne     @loop
        ldx     #$0000
@loop2:
        lda     f:DefaultButtons,x
        sta     wButtonSettings,x
        inx
        inx
        cpx     #$0018
        bne     @loop2
        lda     #$000a
        sta     wBestStage
        lda     #$0000
        sta     wBestScoreLo
        lda     #$0030
        sta     wBestScoreHi
        lda     #$0000
        sta     wBestComWins
        sta     wBestVsWins
        lda     #$0000
        sta     wBestComLosses
        sta     wBestVsLosses
        lda     #$0000
        sta     wBestComDraws
        sta     wBestVsDraws
        lda     #$0050
        sta     wBestSurvival
        lda     #$0000
        sta     wBestSurvivalLo
        lda     #$0003
        sta     wBestSurvivalHi
@skipIfTmpB0Zero:
        jsr     BuildButtonMap
        lda     #$00fd
        sec
        sbc     wSoundMode
        sta     $b0
        jsl     QueueSound
        rtl

; ------------------------------------------------------------------------------

; $8FB010-$8FB01B (12 bytes)

; ContinueScreen: y of Bub, his tile attributes (Bub or Bob), and position of the speech
; bubble, two each
ContinueCursorY:
        .incbin "assets/data/bank_8f/8fb010.bin", $0000, $0004
ContinueCursorAttr:
        .incbin "assets/data/bank_8f/8fb010.bin", $0004, $0004
ContinueBoxPos:
        .incbin "assets/data/bank_8f/8fb010.bin", $0008
