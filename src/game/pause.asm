; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: pause.asm                                                            |
; |                                                                            |
; | description: pause window                                                  |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; [ DrawPause ]  $80C177
; draws PAUSE, once or twice

DrawPause:
        lda     wTwoBoards
        bne     @ifTwoBoardsNonZero
        jmp     DrawPause1
@ifTwoBoardsNonZero:
        jmp     DrawPause2

; ------------------------------------------------------------------------------

; [ SetPause ]  $80C182
; A = wPauseState. pauses or resumes the music, and hides or shows the board

SetPause:
.a16
.i16
        beq     @ifZero
        lda     #$0094
        sta     $b6
        lda     #$0002
        sta     $b4
        stz     $b0
        jsl     QueueSound
        lda     wTwoBoards
        bne     @ifTwoBoardsNonZero
        jsr     DrawPause1
        ldx     #$0014
        jmp     HideBoard
@ifTwoBoardsNonZero:
        jsr     DrawPause2
        ldx     #$0004
        jsr     HideBoard
        ldx     #$0024
        jmp     HideBoard
@ifZero:
        lda     #$0014
        sta     $b6
        lda     #$0002
        sta     $b4
        stz     $b0
        jsl     QueueSound
        lda     wTwoBoards
        bne     @ifTwoBoardsNonZero2
        ldx     #$0014
        jmp     ShowBoard
@ifTwoBoardsNonZero2:
        ldx     #$0004
        jsr     ShowBoard
        ldx     #$0024
        jmp     ShowBoard

; ------------------------------------------------------------------------------

; [ HideBoard ]  $80C1D8
; keeps 12 columns of the tilemap in $7e:3100 and clears them, so that nobody can think with
; the game paused. X = first column * 2

HideBoard:
        ldy     #$000c
        phy
        phx
@loop:
        lda     $7fb100,x
        sta     $7e3100,x
        lda     $7fb140,x
        sta     $7e3140,x
        lda     $7fb180,x
        sta     $7e3180,x
        lda     $7fb1c0,x
        sta     $7e31c0,x
        lda     $7fb200,x
        sta     $7e3200,x
        lda     $7fb240,x
        sta     $7e3240,x
        lda     $7fb280,x
        sta     $7e3280,x
        lda     $7fb2c0,x
        sta     $7e32c0,x
        lda     $7fb300,x
        sta     $7e3300,x
        lda     $7fb340,x
        sta     $7e3340,x
        lda     $7fb380,x
        sta     $7e3380,x
        lda     $7fb3c0,x
        sta     $7e33c0,x
        lda     $7fb400,x
        sta     $7e3400,x
        lda     $7fb440,x
        sta     $7e3440,x
        lda     $7fb480,x
        sta     $7e3480,x
        lda     $7fb4c0,x
        sta     $7e34c0,x
        lda     $7fb500,x
        sta     $7e3500,x
        lda     $7fb540,x
        sta     $7e3540,x
        lda     $7fb580,x
        sta     $7e3580,x
        lda     $7fb5c0,x
        sta     $7e35c0,x
        lda     $7fb600,x
        sta     $7e3600,x
        lda     $7fb640,x
        sta     $7e3640,x
        lda     $7fb680,x
        sta     $7e3680,x
        lda     $7fb6c0,x
        sta     $7e36c0,x
        inx
        inx
        dey
        beq     @ifCountZero
        jmp     @loop
@ifCountZero:
        plx
        ply
        lda     #$0000
@loop2:
        sta     $7fb100,x
        sta     $7fb140,x
        sta     $7fb180,x
        sta     $7fb1c0,x
        sta     $7fb200,x
        sta     $7fb240,x
        sta     $7fb280,x
        sta     $7fb2c0,x
        sta     $7fb300,x
        sta     $7fb340,x
        sta     $7fb380,x
        sta     $7fb3c0,x
        sta     $7fb400,x
        sta     $7fb440,x
        sta     $7fb480,x
        sta     $7fb4c0,x
        sta     $7fb500,x
        sta     $7fb540,x
        sta     $7fb580,x
        sta     $7fb5c0,x
        sta     $7fb600,x
        sta     $7fb640,x
        sta     $7fb680,x
        sta     $7fb6c0,x
        inx
        inx
        dey
        beq     @return
        jmp     @loop2
@return:
        rts

; ------------------------------------------------------------------------------

; [ ShowBoard ]  $80C313
; puts them back

ShowBoard:
        ldy     #$000c
@loop:
        lda     $7e3100,x
        sta     $7fb100,x
        lda     $7e3140,x
        sta     $7fb140,x
        lda     $7e3180,x
        sta     $7fb180,x
        lda     $7e31c0,x
        sta     $7fb1c0,x
        lda     $7e3200,x
        sta     $7fb200,x
        lda     $7e3240,x
        sta     $7fb240,x
        lda     $7e3280,x
        sta     $7fb280,x
        lda     $7e32c0,x
        sta     $7fb2c0,x
        lda     $7e3300,x
        sta     $7fb300,x
        lda     $7e3340,x
        sta     $7fb340,x
        lda     $7e3380,x
        sta     $7fb380,x
        lda     $7e33c0,x
        sta     $7fb3c0,x
        lda     $7e3400,x
        sta     $7fb400,x
        lda     $7e3440,x
        sta     $7fb440,x
        lda     $7e3480,x
        sta     $7fb480,x
        lda     $7e34c0,x
        sta     $7fb4c0,x
        lda     $7e3500,x
        sta     $7fb500,x
        lda     $7e3540,x
        sta     $7fb540,x
        lda     $7e3580,x
        sta     $7fb580,x
        lda     $7e35c0,x
        sta     $7fb5c0,x
        lda     $7e3600,x
        sta     $7fb600,x
        lda     $7e3640,x
        sta     $7fb640,x
        lda     $7e3680,x
        sta     $7fb680,x
        lda     $7e36c0,x
        sta     $7fb6c0,x
        inx
        inx
        dey
        beq     @return
        jmp     @loop
@return:
        rts

; ------------------------------------------------------------------------------

; $80C3DF-$80C402 (36 bytes)

; see HideSpriteRanges: one board, two boards. PAUSE takes the place of the first sprites
PauseHideList1:
        .incbin "assets/data/bank_80/80c3df.bin", $0000, $0012
PauseHideList2:
        .incbin "assets/data/bank_80/80c3df.bin", $0012

; ------------------------------------------------------------------------------

; [ DrawPause1 ]  $80C403

DrawPause1:
.a16
.i16
        phb
        phk
        plb
        ldx     #.loword(PauseHideList1)
        lda     a:$0002,x
        pha
        jsr     HideSpriteRanges
        plx
        lda     #$6060
        jsr     DrawPauseText
        plb
        rts

; ------------------------------------------------------------------------------

; [ DrawPause2 ]  $80C419

DrawPause2:
        phb
        phk
        plb
        ldx     #.loword(PauseHideList2)
        lda     a:$0002,x
        pha
        jsr     HideSpriteRanges
        plx
        lda     #$6020
        jsr     DrawPauseText
        lda     #$60a0
        jsr     DrawPauseText
        plb
        rts

; ------------------------------------------------------------------------------

; [ HideSpriteRanges ]  $80C435
; hides the sprites in the list at X: number, offset in wOamBuf. 0 ends it

HideSpriteRanges:
        lda     a:$0000,x
        beq     @return
        ldy     a:$0002,x
        phx
        tyx
        tay
        lda     #$e000
@countLoop:
        sta     wOamBuf,x
        inx
        inx
        inx
        inx
        dey
        bne     @countLoop
        plx
        inx
        inx
        inx
        inx
        bra     HideSpriteRanges
@return:
        rts

; ------------------------------------------------------------------------------

; [ DrawPauseText ]  $80C455
; draws PAUSE, 4 sprites at position A, in the colors of the character of the player

DrawPauseText:
        clc
        sta     wOamBuf,x
        adc     #$0010
        sta     wOamBuf+4,x
        adc     #$0010
        sta     wOamBuf+8,x
        adc     #$0010
        sta     wOamBuf+$0c,x
        phy
        ldy     #$0000
        lda     wTwoBoards
        eor     #$0002
        and     wPlayer
        tay
        lda     wCpuChar,y
        beq     @skipIfCpuCharZero
        tya
        eor     #$0002
        tay
@skipIfCpuCharZero:
        lda     wCharPalette,y
        ora     #$014e
        sta     wOamBuf+2,x
        lda     wCharPalette,y
        ora     #$0160
        sta     wOamBuf+6,x
        inc     a
        inc     a
        sta     wOamBuf+$0a,x
        inc     a
        inc     a
        sta     wOamBuf+$0e,x
        txa
        adc     #$0010
        tax
        ply
        rts
