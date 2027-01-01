; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: message.asm                                                          |
; |                                                                            |
; | description: round start / clear message tilemaps                          |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; $80EE22-$80EE6F (78 bytes)

; frames to add to the 300 for handicap 1 to 5: 0, -30, -90, -160, -240
HandicapHurryTimes:
        .incbin "assets/data/bank_80/80ee22.bin", $0000, $000a
; 4 bytes per sign: height, width, offset in SignMaps. 0 ROUND, 1 FINAL ROUND, 2 ROUND CLEAR,
; 3-5 SEC and PTS, 8-10 PTS, 11 READY, 12 GO, 13-16 SPECIAL BONUS.
; 6 and 7 point to the digits. DrawSignDigit takes their address from there
SignTbl:
        .incbin "assets/data/bank_80/80ee22.bin", $000a, $0001
        .incbin "assets/data/bank_80/80ee22.bin", $000b, $0001
        .incbin "assets/data/bank_80/80ee22.bin", $000c, $001c
        .incbin "assets/data/bank_80/80ee22.bin", $0028

; ------------------------------------------------------------------------------

; [ PrepareSceneMap ]  $80EE70
; copies the tilemap of the scenery to $7f:e000, where signs are drawn into it and taken out.
; the copy instruction is built at $7f:e800, because its banks are part of the code

PrepareSceneMap:
        phy
        phx
        php
        phb
        phk
        plb
        longai
        lda     #$7f54
        sta     $7fe800
        lda     $ca
        and     #$00ff
        ora     #$6b00
        sta     $7fe802
        ldx     $c8
        ldy     #$e000
        lda     #$07ff
        jsl     $7fe800
        shorta
        lda     #$7f
        pha
        plb
        longa
        ldy     #$07fe
@countLoop:
        lda     $e000,y
        beq     @skipIfVare000Zero
        adc     #$00bb
@skipIfVare000Zero:
        sta     $e000,y
        dey
        dey
        bpl     @countLoop
        plb
        plp
        plx
        ply
        rtl

; ------------------------------------------------------------------------------

; [ HideSign ]  $80EEB6
; puts the scenery back where the sign was

HideSign:
        php
        phb
        phk
        plb
        longai
        lda     wDemoMode
        bne     @return
        stz     wMessageActive
        stz     wHideBoardEffects
        lda     #$0002
        sta     wSendSign
        lda     wSignSrc
        sec
        sbc     #$e800
        clc
        adc     #$e000
        sta     wSignSrc
@return:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ ShowRoundSign ]  $80EEDE
; ROUND and number $b0, FINAL ROUND for the last one of a match between two people, or READY in
; survival

ShowRoundSign:
        php
        phb
        phk
        plb
        longai
        lda     wDemoMode
        bne     @return
        lda     #$ffff
        sta     wMessageActive
        sta     wHideBoardEffects
        lda     wSurvival
        beq     @ifSurvivalZero
        jmp     @ifSurvivalNonZero
@ifSurvivalZero:
        lda     $b0
        sta     $ba
        stz     $bc
        ldy     wTwoBoards
        beq     @join
        dec     a
        cmp     wMatchLength
        bne     @join
        inc     $bc
@join:
        lda     wCpuLevel
        ora     wCpuLevel+2
        beq     @skipIfCpuLevelZero
        stz     $bc
@skipIfCpuLevelZero:
        stz     $be
        lda     wTwoBoards
        bne     @ifTwoBoardsNonZero
        ldy     #$0254
        jsr     DrawRoundSign
        bra     @return
@ifTwoBoardsNonZero:
        pei     ($ba)
        ldy     #$0244
        jsr     DrawRoundSign
        pla
        sta     $ba
        ldy     #$0264
        jsr     DrawRoundSign
@return:
        plb
        plp
        rtl
@ifSurvivalNonZero:
        stz     $be
        ldy     #$0254
        lda     #$000b
        jsr     DrawSign
        bra     @return

; ------------------------------------------------------------------------------

; [ DrawRoundSign ]  $80EF47
; sign $bc at Y, with number $ba if it is ROUND

DrawRoundSign:
        lda     $bc
        phy
        jsr     DrawSign
        ply
        lda     $bc
        bne     @return
        pea     $0000
        lda     $ba
        pha
        jsl     L_85BC3E
        pla
        sta     $ba
        plx
        ldx     #$0004
        cmp     #$1000
        bcs     @join
        dex
        cmp     #$0100
        bcs     @join
        dex
        cmp     #$0010
        bcs     @join
        dex
@join:
        txa
        eor     #$ffff
        inc     a
        inc     a
        asl     a
        clc
        adc     #$010a
        pha
        tya
        clc
        adc     $01,s
        tay
        pla
        lda     $ba
        jsr     DrawSignNumber
@return:
        rts

; ------------------------------------------------------------------------------

; [ ShowGoSign ]  $80EF8D
; GO, for survival

ShowGoSign:
        php
        phb
        phk
        plb
        longai
        lda     #$0001
        sta     $be
        ldy     #$0254
        lda     #$000c
        jsr     DrawSign
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ ShowClearSign ]  $80EFA4
; ROUND CLEAR

ShowClearSign:
        php
        phb
        phk
        plb
        longai
        lda     wDemoMode
        bne     @return
        lda     #$ffff
        sta     wMessageActive
        sta     wHideBoardEffects
        stz     $be
        ldy     #$02c8
        lda     #$0002
        jsr     DrawSign
@return:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ UnusedSign ]  $80EFC6
; draws sign 6, which shows only parts of the digits. not called by anything

UnusedSign:
.a16
.i16
        php
        phb
        phk
        plb
        longai
        lda     wDemoMode
        bne     @return
        lda     #$ffff
        sta     wMessageActive
        sta     wHideBoardEffects
        stz     $be
        ldy     #$0246
        lda     #$0006
        jsr     DrawSign
@return:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ ShowTimeBonus ]  $80EFE8
; seconds $b0 and the points for them, which are added to the score

ShowTimeBonus:
        php
        phb
        phk
        plb
        longai
        lda     wDemoMode
        beq     @ifDemoModeZero
        jmp     @return
@ifDemoModeZero:
        lda     #$ffff
        sta     wMessageActive
        sta     wHideBoardEffects
        stz     $be
        lda     $b0
        pha
        ldx     #$0001
        cmp     #$000a
        bcc     @join
        inx
        cmp     #$0064
        bcc     @join
        inx
@join:
        phx
        txa
        inc     a
        inc     a
        ldy     #$024e
        jsr     DrawSign
        plx
        pla
        pha
        pea     $0000
        pha
        jsl     L_85BC3E
        pla
        sta     $bc
        ply
        txa
        dec     a
        eor     #$ffff
        inc     a
        asl     a
        clc
        adc     #$0298
        tay
        lda     $bc
        jsr     DrawSignNumber
        pla
        jsl     L_85BE46
        lda     $b2
        pha
        lda     $b0
        pha
        jsl     AddScore
        pla
        pla
        ldx     #$0008
        lda     $b2
        beq     @ifTmpB2Zero
        ldy     $b0
        phy
        pha
        lda     #$0008
        ldy     #$034e
        jsr     DrawSign
        pla
        and     #$000f
        ldy     #$0350
        jsr     DrawSignDigit
        ldx     #$0004
        ldy     #$0354
        pla
        jsr     DrawSignNumber
        bra     @return
@ifTmpB2Zero:
        lda     #$0000
        ldy     $b0
        phy
        cpy     #$1000
        bcc     @skipIfYBelowx1000
        inc     a
@skipIfYBelowx1000:
        pha
        eor     #$ffff
        clc
        adc     #$000b
        ldy     #$034e
        jsr     DrawSign
        plx
        txa
        inx
        inx
        inx
        eor     #$ffff
        inc     a
        asl     a
        clc
        adc     #$0354
        tay
        pla
        jsr     DrawSignNumber
@return:
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ DrawSignFar ]  $80F0A8

DrawSignFar:
        jsr     DrawSign
        rtl

; ------------------------------------------------------------------------------

; [ DrawSign ]  $80F0AC
; draws sign A of SignTbl at tilemap offset Y and asks for one transfer of it. $be = 0: first
; copy the scenery behind it

DrawSign:
        php
        phb
        phk
        plb
        longai
        phy
        asl     a
        asl     a
        tay
        lda     #$0002
        sta     wSendSign
        lda     #$007f
        sta     wSignSrc+2
        lda     .loword(SignTbl+2),y
        tax
        lda     .loword(SignTbl+1),y
        and     #$00ff
        sta     $b0
        lda     .loword(SignTbl),y
        and     #$00ff
        sta     $b2
        xba
        lsr     a
        lsr     a
        sta     $b4
        ply
        shorta
        lda     #$7f
        pha
        plb
        longa
        lda     $be
        bne     @countLoop2
        inc     a
        sta     $be
        tya
        lsr     a
        adc     #$5800
        sta     f:wSignDest
        tya
        adc     #$e800
        sta     f:wSignSrc
        phx
        phy
        lda     $b4
        sta     f:wSignSize
        lsr     a
        tax
@countLoop:
        lda     $e000,y
        sta     $e800,y
        iny
        iny
        dex
        bne     @countLoop
        ply
        plx
@countLoop2:
        lda     $b0
        sta     $b4
        phy
@countLoop3:
        lda     f:SignMaps,x
        inx
        inx
        adc     #$3c6f
        sta     $e800,y
        iny
        iny
        dec     $b4
        bne     @countLoop3
        ply
        tya
        clc
        adc     #$0040
        tay
        dec     $b2
        bne     @countLoop2
        plb
        plp
        rts

; ------------------------------------------------------------------------------

; [ DrawSignNumber ]  $80F138
; X digits of the BCD number A

DrawSignNumber:
        php
        phb
        longai
        pha
        txa
        dec     a
        asl     a
        asl     a
        pha
        tya
        adc     $01,s
        tay
        pla
        lda     $01,s
@countLoop:
        and     #$000f
        phy
        phx
        jsr     DrawSignDigit
        plx
        ply
        lda     $01,s
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     $01,s
        dey
        dey
        dey
        dey
        dex
        bne     @countLoop
        pla
        plb
        plp
        rts

; ------------------------------------------------------------------------------

; [ DrawSignDigit ]  $80F166

DrawSignDigit:
        php
        phb
        shorta
        pha
        lda     #$7f
        pha
        plb
        pla
        longai
        asl     a
        asl     a
        adc     f:SignTbl+30
        tax
        lda     f:SignMaps,x
        adc     #$3c6f
        sta     $e800,y
        lda     f:SignMaps+2,x
        adc     #$3c6f
        sta     $e802,y
        lda     f:SignMaps+40,x
        adc     #$3c6f
        sta     $e840,y
        lda     f:SignMaps+42,x
        adc     #$3c6f
        sta     $e842,y
        plb
        plp
        rts
