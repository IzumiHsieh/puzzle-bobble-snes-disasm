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

; for each of the 36 choices: position of the box, its shape (bytes), and where the cursor
; goes up and down from there (bytes). 0-31 characters, 32 forward, 33 back, 34 end,
; 35 previous screen
PasswordBoxPos:
        .incbin "assets/data/bank_8f/8fb53a.bin", $0000, $0048
PasswordBoxShape:
        .incbin "assets/data/bank_8f/8fb53a.bin", $0048, $0024
PasswordCursorUp:
        .incbin "assets/data/bank_8f/8fb53a.bin", $006c, $0024
PasswordCursorDown:
        .incbin "assets/data/bank_8f/8fb53a.bin", $0090

; ------------------------------------------------------------------------------

; [ DrawPasswordEntry ]  $8FB5EE
; draws the 6 characters entered so far. the one at the cursor blinks

DrawPasswordEntry:
.a16
.i16
        ldx     #$0000
@loop:
        lda     $052a,x
        sta     $b0
        lda     $04d8
        cmp     #$0022
        beq     @join
        txa
        lsr     a
        cmp     $04ec
        bne     @join
        lda     $04ea
        and     #$0001
        bne     @join
        stz     $b4
        bra     @join2
@join:
        lda     #$2000
        sta     $b4
@join2:
        txa
        asl     a
        clc
        adc     #$0194
        sta     $c0
        phx
        jsr     DrawGlyph
        plx
        inx
        inx
        cpx     #$000c
        bne     @loop
        rts

; ------------------------------------------------------------------------------

; [ DrawPasswordCursor ]  $8FB62B
; draws the box at the chosen character and the speech bubble with the message. $04ee is
; how often in a row the same wrong password was entered: "wrong password", then "I said
; it is wrong", then only dots

DrawPasswordCursor:
        jsl     ClearBg2Map
        lda     $04d8
        asl     a
        tax
        lda     f:PasswordBoxPos,x
        sta     $c0
        txa
        lsr     a
        tax
        lda     f:PasswordBoxShape,x
        and     #$00ff
        sta     $b0
        lda     #$2010
        sta     $b4
        jsr     DrawMenuBox
        lda     #$0086
        sta     $c0
        stz     $b0
        lda     $04f0
        beq     @join
        cmp     #$0003
        bcs     @join
        stz     $b4
        bra     @join2
@join:
        lda     #$2010
        sta     $b4
@join2:
        jsr     DrawMenuBox
        lda     #$0005
        sta     $b0
        stz     $b2
        lda     $04f0
        beq     @join3
        cmp     #$0003
        bcs     @join3
        stz     $b4
        bra     @join4
@join3:
        lda     #$2000
        sta     $b4
@join4:
        stz     $b6
        lda     $04f0
        beq     @skipIfVar04f0Zero
        lda     $04ee
        sta     $b6
@skipIfVar04f0Zero:
        jsr     DrawMessage
        rts

; ------------------------------------------------------------------------------

; [ PasswordScreen ]  $8FB695
; entry $052A-$0534, cursor char $04D8, position $04EC; $22 END, $23 cancel

PasswordScreen:
        stz     $04d6
        stz     $04d8
        lda     #.loword(BubCursorList)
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
        jsl     ClearBg3Map
        lda     #$ffff
@loop:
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
        jsr     DrawMessage
        pla
        cmp     #$0006
        bne     @loop
        jsr     DrawPasswordCursor
        stz     wPasswordValue
        lda     #$000f
        sta     wINIDISP
        bra     @join
@loop2:
        jsl     WaitFrame
@join:
        lda     $04d6
        bne     @skipIfVar04d6NonZero
        lda     #$001e
        sta     $04d6
        inc     $04ea
@skipIfVar04d6NonZero:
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
        beq     @skipIfVar04f0Zero
        stz     $04e0
@skipIfVar04f0Zero:
        lda     $04e0
        and     #$8080
        beq     @join2
        lda     #$000b
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        lda     $04d8
        cmp     #$0020
        bne     @ifVar04d8IsNot32
        inc     $04ec
        lda     $04ec
        cmp     #$0006
        bne     @join2
        dec     $04ec
        bra     @join2
@ifVar04d8IsNot32:
        cmp     #$0021
        bne     @ifAIsNot33
        dec     $04ec
        bpl     @join2
        inc     $04ec
        bra     @join2
@ifAIsNot33:
        cmp     #$0022
        bne     @ifAIsNot34
        jmp     @join3
@ifAIsNot34:
        stz     $b0
        cmp     #$0023
        bne     @ifAIsNot35
        jmp     @skipIfAIs35
@ifAIsNot35:
        lda     $04ec
        asl     a
        tax
        lda     $04d8
        sta     $052a,x
        inc     $04ec
        lda     $04ec
        cmp     #$0006
        bne     @join2
        dec     $04ec
@join2:
        lda     $04e0
        and     #$4040
        beq     @skipIfVar04e0NoBits4040
        lda     #$000b
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        lda     $04ec
        beq     @skipIfVar04ecZero
        dec     a
        dec     $04ec
@skipIfVar04ecZero:
        asl     a
        tax
@loop3:
        lda     $052c,x
        sta     $052a,x
        inx
        inx
        cpx     #$000a
        bcc     @loop3
        lda     #$0020
        sta     $0534
@skipIfVar04e0NoBits4040:
        lda     $04e0
        and     #$1000
        bne     @ifVar04e0HasBits1000
        jmp     @join4
@ifVar04e0HasBits1000:
        lda     $04d8
        cmp     #$0022
        bcs     @ifVar04d8AtLeast34
        jmp     @join4
@ifVar04d8AtLeast34:
        lda     #$000b
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        lda     $04d8
        cmp     #$0022
        beq     @join3
        stz     $b0
        jmp     @skipIfAIs35
@join3:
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
        beq     @skipIfVar0534Zero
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
        bne     @ifTmpB0NonZero
@skipIfVar0534Zero:
        lda     #$0086
        sta     $c0
        stz     $b0
        stz     $b4
        jsr     DrawMenuBox
        lda     #$0005
        sta     $b0
        stz     $b2
        stz     $b4
        stz     $b6
        jsr     DrawMessage
        jsl     WaitFrame
        jsl     WaitFrame
        inc     $04ee
        lda     $04ee
        cmp     #$0004
        bne     @skipIfVar04eeIsNot4
        dec     $04ee
@skipIfVar04eeIsNot4:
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
        jsr     DrawMessage
        lda     #$0078
        sta     $04f0
        lda     $04ee
        cmp     #$0003
        beq     @skipIfVar04eeIs3
        lda     #$0001
        sta     $04e4
        stz     $04e6
@skipIfVar04eeIs3:
        jmp     @join4
@ifTmpB0NonZero:
        lda     $b2
        sta     $052a
@skipIfAIs35:
        lda     $b0
        sta     $04d2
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
        lda     $04d2
        sta     $b0
        lda     $04d4
        sta     $b2
        eor     #$ffff
        sta     $04d2
        lda     $052a
        sta     $b4
        rtl
@join4:
        lda     $04f0
        beq     @ifVar04f0Zero
        stz     $04e0
        jmp     @ifVar04e0Zero
@ifVar04f0Zero:
        lda     wJoy1
        and     $04d2
        sta     $04e0
        lda     wJoy2
        and     $04d4
        ora     $04e0
        and     #$0f00
        sta     $04e0
        lda     $04e0
        bne     @ifVar04e0NonZero
        jmp     @ifVar04e0Zero
@ifVar04e0NonZero:
        dec     $04de
        lda     $04dc
        bne     @ifVar04dcNonZero
        dec     $04dc
        lda     #$0018
        sta     $04de
        bra     @join5
@ifVar04dcNonZero:
        lda     $04de
        beq     @ifVar04deZero
        jmp     @join11
@ifVar04deZero:
        lda     #$0008
        sta     $04de
@join5:
        lda     $04e0
        and     #$0800
        beq     @skipIfVar04e0NoBits0800
        lda     #$000b
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        lda     $04d8
        tax
        lda     f:PasswordCursorUp,x
        and     #$00ff
        sta     $04d8
@skipIfVar04e0NoBits0800:
        lda     $04e0
        and     #$0400
        beq     @skipIfVar04e0NoBits0400
        lda     #$000b
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        lda     $04d8
        tax
        lda     f:PasswordCursorDown,x
        and     #$00ff
        sta     $04d8
@skipIfVar04e0NoBits0400:
        lda     $04e0
        and     #$0200
        beq     @skipIfVar04e0NoBits0200
        lda     $04d8
        cmp     #$0023
        beq     @join6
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
        bne     @join6
        lda     #$0022
        sta     $04d8
@skipIfVar04e0NoBits0200:
        lda     $04e0
        and     #$0100
        beq     @join6
        lda     $04d8
        cmp     #$0023
        beq     @join6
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
        bne     @join6
        lda     #$0020
        sta     $04d8
@join6:
        lda     #$0078
        sta     $04e4
        stz     $04e6
        lda     #.loword(BubCursorList)
        sta     $04e2
        bra     @join11
@ifVar04e0Zero:
        stz     $04dc
        stz     $04de
        dec     $04e4
        bne     @join11
        inc     $04e6
        inc     $04e6
        inc     $04e6
        inc     $04e6
@loop4:
        ldx     $04e6
        lda     $04ee
        cmp     #$0003
        beq     @join7
        lda     $04f0
        beq     @join7
        lda     f:BubWrongAnim,x
        bra     @join8
@join7:
        lda     f:BubCursorAnim,x
@join8:
        bne     @ifTbl8F8671NonZero
        stz     $04e6
        bra     @loop4
@ifTbl8F8671NonZero:
        sta     $04e2
        lda     $04ee
        cmp     #$0003
        beq     @join9
        lda     $04f0
        beq     @join9
        lda     f:BubWrongAnim+2,x
        bra     @join10
@join9:
        lda     f:BubCursorAnim+2,x
@join10:
        sta     $04e4
@join11:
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
        jsl     DrawSpriteList
        jsr     DrawPasswordCursor
        jsr     DrawPasswordEntry
        lda     $04f0
        beq     @join12
        dec     $04f0
        lda     $04f0
        cmp     #$0001
        bne     @join12
        lda     #$0001
        sta     $04e4
        stz     $04e6
@join12:
        jmp     @loop2

; ------------------------------------------------------------------------------

; $8FBAFD-$8FBB6C (112 bytes)

; hdma table for the background color of the versus ending, copied to $0446 so that it can
; fade: lines, color number (2 bytes, 0), color
NightSkyGradient:
        .incbin "assets/data/bank_8f/8fbafd.bin", $0000, $005b
; hdma table for window 1: nothing in the top and bottom 32 lines
NightSkyWindowHdma:
        .incbin "assets/data/bank_8f/8fbafd.bin", $005b, $000d
; closes the versus ending, from the "end|" line of the credits
TheEndText:
        .incbin "build/credits/the_end.bin"
