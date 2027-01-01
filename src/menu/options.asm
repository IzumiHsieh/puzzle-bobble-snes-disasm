; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: options.asm                                                          |
; |                                                                            |
; | description: option screens                                                |
; +----------------------------------------------------------------------------+

.segment "menu_code"

; ------------------------------------------------------------------------------

; [ StoreOptions ]  $8FA781
; writes the options on the screen back and tells the sound driver the sound mode

StoreOptions:
.a16
        lda     #$0005
        sec
        sbc     $0538
        cmp     #$0004
        bcs     @skipIfAAtLeast4
        dec     a
@skipIfAAtLeast4:
        sta     wDropSetting
        lda     $053a
        sta     wDifficulty
        lda     $053c
        asl     a
        inc     a
        sta     wMatchLength
        lda     $0540
        sta     wSoundMode
        lda     #$00fd
        sec
        sbc     wSoundMode
        sta     $b0
        jsl     QueueSound
        rts

; ------------------------------------------------------------------------------

; [ DrawOptionsSprites ]  $8FA7B3
; draws Bub beside the chosen line, or Bub and Bob at the top of the button settings

DrawOptionsSprites:
        dec     $04e4
        bne     @skipIfVar04e4NonZero
        inc     $04e6
        inc     $04e6
        inc     $04e6
        inc     $04e6
@loop:
        ldx     $04e6
        lda     f:BubCursorAnim,x
        bne     @ifTbl8F8671NonZero
        stz     $04e6
        bra     @loop
@ifTbl8F8671NonZero:
.i16
        sta     $04e2
        lda     f:BubCursorAnim+2,x
        sta     $04e4
@skipIfVar04e4NonZero:
        lda     $052a
        bne     @ifVar052aNonZero
        ldx     #$0000
@loop2:
        lda     #$e000
        sta     wOamBuf+$10,x
        lda     #$0000
        sta     wOamBuf+$12,x
        inx
        inx
        inx
        inx
        cpx     #$0010
        bne     @loop2
        lda     #$0000
        sta     $b0
        lda     $04d8
        asl     a
        tay
        lda     $0534
        sta     $c0
        lda     #$008f
        sta     $c2
        lda     [$c0],y
        sta     $b2
        lda     $04e8
        sta     $b4
        stz     $b6
        lda     $04e2
        sta     $c0
        lda     #$008f
        sta     $c2
        jsl     DrawSpriteList
        rts
@ifVar052aNonZero:
        dec     $04ec
        bne     @skipIfVar04ecNonZero
        inc     $04ee
        inc     $04ee
        inc     $04ee
        inc     $04ee
@loop3:
        ldx     $04ee
        lda     f:BobCursorAnim,x
        bne     @ifTbl8F86ABNonZero
        stz     $04ee
        bra     @loop3
@ifTbl8F86ABNonZero:
        sta     $04de
        lda     f:BobCursorAnim+2,x
        sta     $04ec
@skipIfVar04ecNonZero:
        lda     #$0020
        sta     $b0
        lda     #$0010
        sta     $b2
        lda     #$3030
        sta     $b4
        stz     $b6
        lda     $04e2
        sta     $c0
        lda     #$008f
        sta     $c2
        jsl     DrawSpriteList
        lda     #$00b0
        sta     $b0
        lda     #$0010
        sta     $b2
        lda     #$3230
        sta     $b4
        lda     #$0004
        sta     $b6
        lda     $04de
        sta     $c0
        lda     #$008f
        sta     $c2
        jsl     DrawSpriteList
        rts

; ------------------------------------------------------------------------------

; [ DrawOptionsBox ]  $8FA892
; draws the speech bubble at the chosen line. the button settings have none

DrawOptionsBox:
        jsl     ClearBg2Map
        lda     $04d8
        asl     a
        tay
        lda     $0536
        beq     @return
        sta     $c4
        lda     #$008f
        sta     $c6
        lda     [$c4],y
        sta     $c0
        lda     $052e
        sta     $c4
        lda     [$c4],y
        sta     $b0
        lda     #$2010
        sta     $b4
        jsr     DrawMenuBox
@return:
        rts

; ------------------------------------------------------------------------------

; [ DrawOptionValues ]  $8FA8BD
; draws the current choice of each option, or of each button. in the button settings the
; chosen line is yellow

DrawOptionValues:
        lda     $052a
        bne     @ifVar052aNonZero
        lda     #$0006
        ldx     #$0000
        pha
@loop:
        lda     $052a
        inc     a
        inc     a
        inc     a
        sta     $b0
        lda     #$2000
        sta     $b4
        pla
        pha
        sta     $b2
        phx
        cpx     #$0006
        bne     @skipIfXIsNot6
        inx
        inx
@skipIfXIsNot6:
        lda     $0538,x
        sta     $b6
        jsr     DrawMessage
        plx
        pla
        inc     a
        pha
        inx
        inx
        cpx     #$0006
        bne     @loop
        pla
        rts
@ifVar052aNonZero:
        lda     #$0003
        ldx     #$0000
        pha
@loop2:
        lda     $052a
        inc     a
        inc     a
        inc     a
        sta     $b0
        txa
        lsr     a
        lsr     a
        cmp     $04d8
        bne     @ifXIsNotVar04d8
        lda     #$2400
        bra     @join
@ifXIsNotVar04d8:
        lda     #$2000
@join:
        sta     $b4
        pla
        pha
        sta     $b2
        phx
        txa
        and     #$0002
        beq     @skipIfXNoBits0002
        txa
        lsr     a
        and     #$fffe
        tax
        lda     wButtonSettings,x
@skipIfXNoBits0002:
        sta     $b6
        plx
        phx
        jsr     DrawMessage
        plx
        pla
        inc     a
        pha
        inx
        inx
        lda     $0530
        clc
        adc     #$0006
        asl     a
        sta     $b0
        cpx     $b0
        bne     @loop2
        pla
        lda     #$0010
        ldx     #$0000
        pha
@loop3:
        lda     $052a
        inc     a
        inc     a
        inc     a
        sta     $b0
        txa
        lsr     a
        lsr     a
        cmp     $04f0
        bne     @ifXIsNotVar04f0
        lda     #$2400
        bra     @join2
@ifXIsNotVar04f0:
        lda     #$2000
@join2:
        sta     $b4
        pla
        pha
        sta     $b2
        phx
        txa
        and     #$0002
        beq     @skipIfXNoBits00022
        txa
        lsr     a
        and     #$fffe
        tax
        lda     wButtonSettings+12,x
@skipIfXNoBits00022:
        sta     $b6
        plx
        phx
        jsr     DrawMessage
        plx
        pla
        inc     a
        pha
        inx
        inx
        lda     $0532
        clc
        adc     #$0006
        asl     a
        sta     $b0
        cpx     $b0
        bne     @loop3
        pla
        rts

; ------------------------------------------------------------------------------

; [ HandleOptionsInput ]  $8FA99A
; moves the cursor and changes the choices. in the button settings each player has a cursor.
; returns $b4: 0 = leave, 1 = open the button settings, 2 = stay

HandleOptionsInput:
        lda     #$0002
        sta     $b4
        lda     wJoy1Press
        and     #$9f80
        sta     $04e0
        beq     @skipIfJoy1PressNoBits9F80
        lda     #$0078
        sta     $04e4
        stz     $04e6
        lda     #.loword(BubCursorList)
        sta     $04e2
@skipIfJoy1PressNoBits9F80:
        lda     wJoy2Press
        and     #$9f80
        sta     $04dc
        beq     @skipIfJoy2PressNoBits9F80
        lda     #$0078
        sta     $04ec
        stz     $04ee
        lda     #.loword(BobCursorList)
        sta     $04de
@skipIfJoy2PressNoBits9F80:
        lda     $052a
        beq     @ifVar052aZero
        jmp     @ifVar052aNonZero
@ifVar052aZero:
        lda     $04e0
        and     $04d2
        sta     $04e0
        lda     $04dc
        and     $04d4
        sta     $04dc
        ora     $04e0
        sta     $04e0
        bne     @ifVar04dcNonZero
        jmp     @return
@ifVar04dcNonZero:
        lda     $04e0
        and     #$0800
        beq     @join
        lda     #$000b
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        dec     $04d8
        bpl     @join
        lda     $0530
        dec     a
        sta     $04d8
@join:
        lda     $04e0
        and     #$0400
        beq     @join2
        lda     #$000b
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        inc     $04d8
        lda     $04d8
        cmp     $0530
        bne     @join2
        stz     $04d8
@join2:
        lda     $04d8
        cmp     #$0003
        bcs     @join3
        lda     $04e0
        and     #$0200
        beq     @skipIfVar04e0NoBits0200
        lda     $04d8
        asl     a
        tax
        lda     $0538,x
        dec     a
        bpl     @skipIfCountPositive
        lda     f:OptionChoices,x
        dec     a
@skipIfCountPositive:
        sta     $0538,x
        lda     #$000b
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
@skipIfVar04e0NoBits0200:
        lda     $04e0
        and     #$8180
        beq     @join3
        lda     $04d8
        asl     a
        tax
        lda     $0538,x
        inc     a
        cmp     f:OptionChoices,x
        bcc     @skipIfCountBelowTbl8FA72B
        lda     #$0000
@skipIfCountBelowTbl8FA72B:
        sta     $0538,x
        lda     #$000b
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
@join3:
        lda     $04e0
        and     #$9080
        beq     @return
        stz     $b4
        lda     $04d8
        cmp     #$0004
        beq     @return
        inc     $b4
        cmp     #$0003
        beq     @return
        inc     $b4
        jsr     StoreOptions
@return:
        rts
@ifVar052aNonZero:
        lda     $04e0
        bne     @ifVar04e0NonZero
        jmp     @join7
@ifVar04e0NonZero:
        lda     $04e0
        and     #$0800
        beq     @join4
        lda     #$000b
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        dec     $04d8
        bpl     @join4
        lda     $0530
        dec     a
        sta     $04d8
@join4:
        lda     $04e0
        and     #$0400
        beq     @join5
        lda     #$000b
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        inc     $04d8
        lda     $04d8
        cmp     $0530
        bne     @join5
        stz     $04d8
@join5:
        lda     $04d8
        cmp     #$0006
        beq     @join6
        lda     $04e0
        and     #$0200
        beq     @skipIfVar04e0NoBits02002
        lda     #$000b
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        lda     $04d8
        asl     a
        tax
        lda     wButtonSettings,x
        dec     a
        bpl     @skipIfCountPositive2
        lda     f:ButtonChoices,x
        dec     a
@skipIfCountPositive2:
        sta     wButtonSettings,x
@skipIfVar04e0NoBits02002:
        lda     $04e0
        and     #$8180
        beq     @join6
        lda     #$000b
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        lda     $04d8
        asl     a
        tax
        lda     wButtonSettings,x
        inc     a
        cmp     f:ButtonChoices,x
        bcc     @skipIfCountBelowTbl8FA735
        lda     #$0000
@skipIfCountBelowTbl8FA735:
        sta     wButtonSettings,x
@join6:
        lda     $04e0
        and     #$9080
        beq     @join7
        stz     $b4
        lda     $04d8
        cmp     #$0006
        beq     @join7
        inc     $b4
        inc     $b4
@join7:
        lda     $04dc
        bne     @ifVar04dcNonZero2
        jmp     @return2
@ifVar04dcNonZero2:
        lda     $04dc
        and     #$0800
        beq     @join8
        lda     #$000b
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        dec     $04f0
        bpl     @join8
        lda     $0532
        dec     a
        sta     $04f0
@join8:
        lda     $04dc
        and     #$0400
        beq     @join9
        lda     #$000b
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        inc     $04f0
        lda     $04f0
        cmp     $0532
        bne     @join9
        stz     $04f0
@join9:
        lda     $04f0
        cmp     #$0006
        beq     @join10
        lda     $04dc
        and     #$0200
        beq     @skipIfVar04dcNoBits0200
        lda     #$000b
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        lda     $04f0
        asl     a
        tax
        lda     wButtonSettings+12,x
        dec     a
        bpl     @skipIfCountPositive3
        lda     f:ButtonChoices,x
        dec     a
@skipIfCountPositive3:
        sta     wButtonSettings+12,x
@skipIfVar04dcNoBits0200:
        lda     $04dc
        and     #$8180
        beq     @join10
        lda     #$000b
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        lda     $04f0
        asl     a
        tax
        lda     wButtonSettings+12,x
        inc     a
        cmp     f:ButtonChoices,x
        bcc     @skipIfCountBelowTbl8FA7352
        lda     #$0000
@skipIfCountBelowTbl8FA7352:
        sta     wButtonSettings+12,x
@join10:
        lda     $04dc
        and     #$9080
        beq     @return2
        stz     $b4
        lda     $04f0
        cmp     #$0006
        beq     @return2
        inc     $b4
        inc     $b4
@return2:
        rts
