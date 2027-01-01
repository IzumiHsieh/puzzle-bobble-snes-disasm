; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: launcher_anim.asm                                                    |
; |                                                                            |
; | description: launcher operator animation                                   |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; [ InitLauncherAnim ]  $80EAA9

InitLauncherAnim:
        php
        phb
        phk
        plb
        longai
        ldy     #$0000
        jsr     InitLauncherAnim1
        iny
        iny
        jsr     InitLauncherAnim1
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ InitLauncherAnim1 ]  $80EABD

InitLauncherAnim1:
        lda     #.loword(TubeStandScript)
        sta     wTubeScript,y
        lda     #$0001
        sta     wTubeTimer,y
        lda     #$0000
        sta     wTubeFrame,y
        lda     #.loword(HurryScript)
        sta     wHurryScript,y
        lda     #$0001
        sta     wHurryTimer,y
        lda     #$0000
        sta     wHurryFrame,y
        rts

; ------------------------------------------------------------------------------

; [ UpdateLauncherAnim ]  $80EAE2
; runs two scripts: the blowing tube, and the warning to hurry up. the second one waits 300
; frames (see GetHurryDelay), then counts down from 5 with a sound, and then shoots.
; $fffe plays the sound, $fffd shoots, $fffc makes the character impatient

UpdateLauncherAnim:
        php
        phb
        phk
        plb
        ldy     wPlayer
        lda     wTubeTimer,y
        dec     a
        bne     @skipIfVar0940IsNot1
        lda     wTubeScript,y
@loop:
        tax
        lda     a:$0000,x
        bpl     @ifVar0000Positive
        lda     #.loword(TubeStandScript)
        sta     wTubeScript,y
        bra     @loop
@ifVar0000Positive:
        sta     wTubeFrame,y
        txa
        clc
        adc     #$0004
        sta     wTubeScript,y
        lda     a:$0002,x
@skipIfVar0940IsNot1:
        sta     wTubeTimer,y
        lda     wPlayerState,y
        bne     @return
        lda     wHurryTimer,y
        dec     a
        bpl     @skipIfCountPositive
        lda     wHurryScript,y
@loop2:
        tax
@loop3:
        lda     a:$0000,x
        cmp     #$fffe
        bne     @ifVar0000IsNotxFFFE
        lda     #$0012
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        inx
        inx
        bra     @loop3
@ifVar0000IsNotxFFFE:
        cmp     #$fffd
        bne     @ifAIsNotxFFFD
        lda     #$0001
        sta     wForcedShot,y
        inx
        inx
        bra     @loop3
@ifAIsNotxFFFD:
        cmp     #$fffc
        bne     @ifAIsNotxFFFC
        lda     #$0001
        jsl     StartCharacterAnim
        inx
        inx
        bra     @loop3
@ifAIsNotxFFFC:
        cmp     #$0000
        bpl     @ifANotUnder0
        lda     #.loword(HurryScript)
        sta     wHurryScript,y
        bra     @loop2
@ifANotUnder0:
        sta     wHurryFrame,y
        txa
        clc
        adc     #$0004
        sta     wHurryScript,y
        jsr     GetHurryDelay
@skipIfCountPositive:
        sta     wHurryTimer,y
@return:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; $80EB7C-$80EB83 (8 bytes)

LauncherScreenX:
        .incbin "assets/data/bank_80/80eb7c.bin"

; ------------------------------------------------------------------------------

; [ DrawLauncherAnim ]  $80EB84
; draws the blowing tube and the warning with the countdown

DrawLauncherAnim:
        php
        phb
        phk
        plb
        longai
        lda     wTwoBoards
        asl     a
        ora     wPlayer
        tay
        lda     .loword(LauncherSlots),y
        sta     $c4
        pha
        lsr     a
        lsr     a
        tax
        ldy     wPlayer
        lda     wTubeFrame,y
        dec     a
        and     #$0002
        bne     @ifCountHasBits0002
        lda     #$aaaa
        bra     @join
@ifCountHasBits0002:
        lda     #$aaa2
@join:
        sta     wOamHiBuf,x
        stz     $c8
        lda     #$a018
        sta     $b0
        lda     #$3800
        sta     $b2
        ldy     wPlayer
        lda     wTubeFrame,y
        dec     a
        asl     a
        asl     a
        asl     a
        adc     #.loword(TubeSprites)
        sta     $ba
        stz     $bc
        lda     #$0002
        sta     $be
        jsr     DrawLauncherSprites
        pla
        asl     a
        asl     a
        tax
        ldy     wPlayer
        tya
        and     wTwoBoards
        beq     @join2
        lda     wTubeFrame,y
        dec     a
        and     #$0002
        beq     @join2
        lda     wOamBuf+4,x
        clc
        adc     #$0008
        sta     wOamBuf+4,x
@join2:
        lda     #$ffff
        sta     $c8
        lda     #$9bf8
        sta     $b0
        ldy     wPlayer
        lda     wCharPalette,y
        sta     $b2
        lda     wHurryFrame,y
        asl     a
        asl     a
        adc     #.loword(HurryNumberSprites)
        sta     $ba
        lda     #$0001
        sta     $be
        jsr     DrawLauncherSprites
        lda     #$9bf8
        sta     $b0
        ldy     wPlayer
        lda     wCharPalette,y
        sta     $b2
        lda     wHurryFrame,y
        asl     a
        asl     a
        asl     a
        asl     a
        adc     #.loword(HurrySprites)
        sta     $ba
        lda     #$0004
        sta     $be
        jsr     DrawLauncherSprites
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ DrawLauncherSprites ]  $80EC3F
; draws $be sprites from [$ba]. mirrored for player 2, except the warning ($c8 nonzero)

DrawLauncherSprites:
        lda     wTwoBoards
        and     wPlayer
        bne     @ifTwoBoardsHasMaskPlayer
        stz     $b4
        lda     #$ffff
        sta     $b8
        bra     @join2
@ifTwoBoardsHasMaskPlayer:
        lda     $c8
        bne     @ifTmpC8NonZero
        lda     #$4000
        eor     $b2
        sta     $b2
        lda     #$00ff
        sta     $b4
        lda     #$00de
        sta     $b8
        bra     @join
@ifTmpC8NonZero:
        stz     $b4
        lda     #$ffff
        sta     $b8
@join:
        lda     $b0
        eor     #$00ff
        clc
        sbc     #$00ce
        sta     $b0
@join2:
        lda     wTwoBoards
        asl     a
        ora     wPlayer
        tax
        lda     .loword(LauncherScreenX),x
        adc     $b0
        sta     $b0
        lda     $c4
        adc     $bc
        asl     a
        asl     a
        tax
        lda     $bc
        adc     $be
        sta     $bc
        ldy     #$0000
@countLoop:
        lda     ($ba),y
        bmi     @skipIfTmpBANegative
        eor     $b4
        sbc     $b8
        clc
        adc     $b0
@skipIfTmpBANegative:
        sta     wOamBuf,x
        iny
        iny
        lda     ($ba),y
        iny
        iny
        eor     $b2
        sta     wOamBuf+2,x
        inx
        inx
        inx
        inx
        dec     $be
        bne     @countLoop
        rts

; ------------------------------------------------------------------------------

; $80ECBA-$80EDBD (260 bytes)

TubeSprites:
        .incbin "assets/data/bank_80/80ecba.bin", $0000, $0020
HurrySprites:
        .incbin "assets/data/bank_80/80ecba.bin", $0020, $0070
HurryNumberSprites:
        .incbin "assets/data/bank_80/80ecba.bin", $0090, $001c
TubeStandScript:
        .incbin "assets/data/bank_80/80ecba.bin", $00ac, $0006
TubeBlowScript:
        .incbin "assets/data/bank_80/80ecba.bin", $00b2, $0012
HurryScript:
        .incbin "assets/data/bank_80/80ecba.bin", $00c4

; ------------------------------------------------------------------------------

; [ StartTubeAnim ]  $80EDBE
; the tube blows out the ball

StartTubeAnim:
        phy
        php
        phb
        phk
        plb
        longai
        ldy     wPlayer
        lda     #.loword(TubeBlowScript)
        sta     wTubeScript,y
        lda     #$0001
        sta     wTubeTimer,y
        plb
        plp
        ply
        rtl

; ------------------------------------------------------------------------------

; [ ResetHurry ]  $80EDD8
; starts waiting for the warning again

ResetHurry:
        phy
        php
        phb
        phk
        plb
        longai
        ldy     wPlayer
        lda     #.loword(HurryScript)
        sta     wHurryScript,y
        lda     #$0001
        sta     wHurryTimer,y
        dec     a
        sta     wHurryFrame,y
        plb
        plp
        ply
        rtl

; ------------------------------------------------------------------------------

; [ GetHurryDelay ]  $80EDF6
; the time until the warning: less for a higher handicap, with two human players

GetHurryDelay:
        lda     a:$0002,x
        cmp     #$012c
        bne     @return
        lda     wTwoBoards
        eor     #$0002
        ora     wCpuLevel
        ora     wCpuLevel+2
        beq     @ifTwoBoardsZero
        lda     a:$0002,x
        bra     @return
@ifTwoBoardsZero:
        lda     wHandicap,y
        dec     a
        asl     a
        phx
        tax
        lda     f:HandicapHurryTimes,x
        plx
        clc
        adc     a:$0002,x
@return:
        rts
