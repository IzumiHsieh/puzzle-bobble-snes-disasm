; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: boss.asm                                                             |
; |                                                                            |
; | description: boss graphics, animation and health palette                   |
; +----------------------------------------------------------------------------+

.segment "system_code"

; ------------------------------------------------------------------------------

; [ InitBoss ]  $85EECF
; round 100: resets the variables of Super Drunk and loads his colors and graphics

InitBoss:
        php
        phb
        phk
        plb
        longai
        lda     wBossFlag
        bne     @ifBossFlagNonZero
        jmp     @return
@ifBossFlagNonZero:
        stz     wWhiteFade
        stz     wBossClearPos
        stz     $0a9c
        stz     $0a9e
        stz     wBossClearPhase
        lda     #$0001
        sta     wBossAnimTimer
        stz     wBossAnimPos
        stz     wBossNextAnim
        stz     wBossAttack
        stz     wBossFlash
        stz     wBossTurnBlue
        lda     #$000c
        sta     wBossHP
        stz     wBossShots
        stz     wBossHits
        lda     #$1800
        sta     wBossY
        stz     wBossSpeedY
        lda     wPlayer
        eor     #$0002
        asl     a
        asl     a
        asl     a
        asl     a
        adc     #$001e
        tay
        ldx     #$001e
@countLoop:
        lda     f:BossPal,x
        sta     wPalBuf+$1a0,y
        dey
        dey
        dex
        dex
        bne     @countLoop
        lda     #^BossGfx
        sta     $c2
        lda     #$007e
        sta     $c6
        lda     #.loword(BossGfx)
        sta     $c0
        lda     #$8000
        sta     $c4
        jsl     DecompressGfx
        lda     #$7800
        sta     hVMADDL
        lda     #$1000
        sta     hDASL0
        lda     #$8000
        sta     hA1TL0
        shorta
        lda     #$80
        sta     hVMAIN
        lda     #$7e
        sta     hA1B0
        lda     #$18
        sta     hBBAD0
        lda     #$01
        sta     hDMAP0
        sta     hMDMAEN
@return:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ UpdateBoss ]  $85EF7A
; one frame of Super Drunk, and the fade to white at the end of the round

UpdateBoss:
        php
        phb
        phk
        plb
        longai
        lda     wBossFlag
        beq     @return
        jsr     MoveBoss
        jsr     UpdateBossAnim
        jsr     DrawBoss
        jsr     UpdateBossBubbleColors
@return:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ StartBossAttack ]  $85EF94
; he waves his staff once the current animation is over. wBossAttack is negative when it is
; time to send the balls

StartBossAttack:
        php
        phb
        phk
        plb
        longai
        lda     #$000a
        sta     wBossNextAnim
        lda     #$0001
        sta     wBossAttack
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ StartBossDefeat ]  $85EFA9
; the last hit: he shakes, turns blue, and falls off the screen

StartBossDefeat:
        php
        phb
        phk
        plb
        longai
        lda     #$003c
        sta     wBossAnimPos
        stz     wBossNextAnim
        stz     wBossAttack
        lda     #$0001
        sta     wBossAnimTimer
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ StartBossHit ]  $85EFC4
; he shakes for a moment

StartBossHit:
        php
        phb
        phk
        plb
        longai
        lda     #$002a
        sta     wBossAnimPos
        stz     wBossNextAnim
        stz     wBossAttack
        lda     #$0001
        sta     wBossAnimTimer
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ MoveBoss ]  $85EFDF
; the jump and fall at the end. off the screen it sets the ball counts to 0, which clears
; the round

MoveBoss:
        lda     wBossSpeedY
        beq     @return
        clc
        adc     #$0040
        sta     wBossSpeedY
        clc
        adc     wBossY
        cmp     #$e000
        bcc     @skipIfABelowxE000
        stz     wBallCount
        stz     wBallCount+2
        stz     wBossSpeedY
        lda     #$e000
@skipIfABelowxE000:
        sta     wBossY
@return:
        rts

; ------------------------------------------------------------------------------

; [ UpdateBossAnim ]  $85F004
; steps through BossAnims

UpdateBossAnim:
        lda     wBossAnimTimer
        beq     @return
        dec     a
        sta     wBossAnimTimer
        bne     @return
@loop:
        ldy     wBossAnimPos
@loop2:
        lda     .loword(BossAnims),y
        bpl     @ifTbl85F3A8Positive
        tay
        iny
        bne     @ifCountNonZero
        ldy     wBossNextAnim
        stz     wBossNextAnim
        bra     @loop2
@ifCountNonZero:
        iny
        bne     @ifCountNonZero2
        lda     #$ffff
        sta     wBossAttack
        inc     wBossAnimPos
        inc     wBossAnimPos
        bra     @loop
@ifCountNonZero2:
        iny
        bne     @ifCountNonZero3
        lda     #$001a
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        lda     #$fdff
        sta     wBossSpeedY
        inc     wBossAnimPos
        inc     wBossAnimPos
        bra     @loop
@ifCountNonZero3:
        lda     #$ffff
        sta     wBossTurnBlue
        inc     wBossAnimPos
        inc     wBossAnimPos
        bra     @loop
@ifTbl85F3A8Positive:
        dec     a
        sta     wBossFrame
        iny
        iny
        lda     .loword(BossAnims),y
        iny
        iny
        sta     wBossAnimTimer
        sty     wBossAnimPos
@return:
        rts

; ------------------------------------------------------------------------------

; [ DrawBoss ]  $85F075
; in front of everything once he has no health left

DrawBoss:
        lda     wPlayer
        eor     #$0002
        xba
        clc
        adc     #$0a00
        sta     $b2
        lda     wBossHP
        bne     @skipIfBossHPNonZero
        lda     #$3000
        tsb     $b2
@skipIfBossHPNonZero:
        lda     wBossY
        and     #$ff00
        ora     #$0060
        sta     $b0
        lda     wBossFrame
        asl     a
        tay
        ldx     .loword(BossFrames),y
@loop:
        lda     a:$0000,x
        bmi     @return
        clc
        adc     $b0
        bcs     @skipIfACarrySet
        cmp     #$e000
        bcc     @skipIfABelowxE000
@skipIfACarrySet:
        lda     #$e000
@skipIfABelowxE000:
        ldy     wSprOffset
        sta     wOamBuf,y
        lda     a:$0002,x
        clc
        adc     $b2
        sta     wOamBuf+2,y
        lda     a:$0004,x
        phx
        jsl     SpriteSlotCustomFar
        pla
        clc
        adc     #$0006
        tax
        bra     @loop
@return:
        rts

; ------------------------------------------------------------------------------

; [ BossBubbleColorOfs ]  $85F0D1

; returns the ObjPalBoss offset (last word of a block) for wBossHP
BossBubbleColorOfs:
        lda     wBossHP
        ldx     #$019e
        cmp     #$0009
        bcs     @return
        ldx     #$01be
        cmp     #$0005
        bcs     @return
        ldx     #$01de
        cmp     #$0001
        bcs     @return
        ldx     #$01fe
@return:
        rts

; ------------------------------------------------------------------------------

; [ UpdateBossBubbleColors ]  $85F0F0

; wBossFlash negative: show the flash for that many frames, then the health colors. $8000 stops
; all of it, which LoseSequence uses
UpdateBossBubbleColors:
        lda     wBossFlash
        beq     @join2
        bpl     @ifVar0ab4Positive
        eor     #$ffff
        inc     a
        sta     wBossFlash
        bmi     @return
        ldx     #$011e
        bra     @join
@ifVar0ab4Positive:
        dec     a
        sta     wBossFlash
        bne     @join2
        jsr     BossBubbleColorOfs
@join:
        lda     #$0001
        sta     wSendPalette
        ldy     #$001e
@countLoop:
        lda     f:ObjPalBoss,x
        sta     wPalBuf+$80,y
        dex
        dex
        dey
        dey
        bpl     @countLoop
        jsr     TurnBossBlue
        rts
@join2:
        lda     wWhiteFade
        beq     @ifVar0a98Zero
        lda     #$0001
        sta     wSendPalette
        jsl     UpdateWhiteFade
        rts
@ifVar0a98Zero:
        stz     wSendPalette
        jsr     TurnBossBlue
@return:
        rts

; ------------------------------------------------------------------------------

; [ TurnBossBlue ]  $85F13F
; if wBossTurnBlue is set

TurnBossBlue:
        lda     wBossTurnBlue
        beq     @return
        stz     wBossTurnBlue
        lda     #$0001
        sta     wSendPalette
        lda     wPlayer
        eor     #$0002
        asl     a
        asl     a
        asl     a
        asl     a
        adc     #$001e
        tay
        ldx     #$001e
@countLoop:
        lda     f:BossBluePal,x
        sta     wPalBuf+$1a0,y
        dey
        dey
        dex
        dex
        bne     @countLoop
@return:
        rts

; ------------------------------------------------------------------------------

; $85F16C-$85F439 (718 bytes)

; 8 sprite lists: y and x, tile and attributes, $8000 = 16x16. a negative word ends a list
BossSprites:
        .incbin "assets/data/bank_85/85f16c.bin", $0000, $022c
; frames 0, 1 idle, 2, 3 waving his staff, 4, 6 hit, 5 beaten, 7 upside down
BossFrames:
        .incbin "assets/data/bank_85/85f16c.bin", $022c, $0010
; frame + 1 and duration. offsets: $00 idle, $0a attack, $2a hit, $3c defeat.
; $ffff goes on at wBossNextAnim, $fffe = attack now, $fffd = jump, $fffc = turn blue
BossAnims:
        .incbin "assets/data/bank_85/85f16c.bin", $023c, $007a
; the gem of DrawWins in its 6 colors, two tiles each
GemTiles:
        .incbin "assets/data/bank_85/85f16c.bin", $02b6, $0002
        .incbin "assets/data/bank_85/85f16c.bin", $02b8
