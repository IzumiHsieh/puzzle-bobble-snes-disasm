; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: oam.asm                                                              |
; |                                                                            |
; | description: OAM slot allocator                                            |
; +----------------------------------------------------------------------------+

.segment "system_code"

; ------------------------------------------------------------------------------

; [ SpriteSlotFinish ]  $85DE6C

; hide every slot not used this frame (also steps a counter at $082c)
SpriteSlotFinish:
        php
        phb
        phk
        plb
        longai
        lda     $082e
        inc     a
        and     #$0007
        sta     $082e
        bne     @skipIfCountHasBits0007
        lda     $082c
        lsr     a
        asl     a
        inc     a
        inc     a
        sta     $082c
@skipIfCountHasBits0007:
        lda     $082c
        cmp     #$0006
        bcc     @skipIfVar082cBelow6
        stz     $082c
@skipIfVar082cBelow6:
        ldy     wSprWrapped
        bne     @ifSprWrappedNonZero
@loop:
        ldy     wSprWrapped
        bne     @return
        ldy     wSprOffset
        lda     #$e000
        sta     wOamBuf,y
        jsr     SpriteSlotLarge
        bra     @loop
@return:
        plb
        plp
        rtl
@ifSprWrappedNonZero:
        lda     wSprLeft
        cmp     #$0008
        beq     @return
        tay
        asl     a
        pha
        lda     wSprHiBits
@countLoop:
        lsr     a
        lsr     a
        dey
        bne     @countLoop
        sta     $b0
        ply
        lda     .loword(SlotMasks-2),y
        ldy     wSprHiOffset
        and     wOamHiBuf,y
        ora     $b0
        sta     wOamHiBuf,y
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; $85DED5-$85DEE2 (14 bytes)

; high table bits of the last 1 to 7 sprites of a group
SlotMasks:
        .incbin "assets/data/bank_85/85ded5.bin"

; ------------------------------------------------------------------------------

; [ SpriteSlotReset ]  $85DEE3

; sprite slot allocator: start a new frame. wSprOffset / wSprHiOffset are the
; next slot in wOamBuf / wOamHiBuf. only listed slots are handed out, and at the
; end of the list it wraps to the start, so it cannot run past the buffer
SpriteSlotReset:
        php
        phb
        phk
        plb
        longai
        stz     wSprWrapped
        jsr     SpriteSlotRewind
        plb
        plp
        rtl

; ------------------------------------------------------------------------------

; [ SpriteSlotSmallFar ]  $85DEF2

SpriteSlotSmallFar:
        phb
        phk
        plb
        jsr     SpriteSlotSmall
        plb
        rtl

; ------------------------------------------------------------------------------

; [ SpriteSlotLargeFar ]  $85DEFA
; not called by anything

SpriteSlotLargeFar:
.a16
.i16
        phb
        phk
        plb
        jsr     SpriteSlotLarge
        plb
        rtl

; ------------------------------------------------------------------------------

; [ SpriteSlotCustomFar ]  $85DF02

SpriteSlotCustomFar:
        phb
        phk
        plb
        lsr     wSprHiBits
        lsr     wSprHiBits
        ora     wSprHiBits
        jsr     SpriteSlotStore
        plb
        rtl

; ------------------------------------------------------------------------------

; [ SpriteSlotSmall ]  $85DF13

; finish the current slot (high bits: small size) and take the next one
SpriteSlotSmall:
        lda     wSprHiBits
        lsr     a
        lsr     a
        bra     SpriteSlotStore

; ------------------------------------------------------------------------------

; [ SpriteSlotLarge ]  $85DF1A

; finish the current slot (high bits: large size) and take the next one
SpriteSlotLarge:
        lda     wSprHiBits
        lsr     a
        sec
        ror     a

; ------------------------------------------------------------------------------

; [ SpriteSlotStore ]  $85DF20

SpriteSlotStore:
        sta     wSprHiBits
        ldy     wSprLeft
        dey
        bne     SpriteSlotAdvance
        ldy     wSprHiOffset
        sta     wOamHiBuf,y
        ldy     wSprListPtr

SpriteSlotNextGroup:
        lda     a:$0000,y
        bpl     SpriteSlotUseGroup
        sta     wSprWrapped

; ------------------------------------------------------------------------------

; [ SpriteSlotRewind ]  $85DF3A

; load the list for one or two boards; entries are first sprite numbers of
; groups of 8, ended by a negative word (stored in wSprWrapped)
SpriteSlotRewind:
        ldy     wTwoBoards
        lda     .loword(SpriteSlotLists),y
        tay
        bra     SpriteSlotNextGroup

SpriteSlotUseGroup:
.a16
        iny
        iny
        sty     wSprListPtr
        pha
        asl     a
        asl     a
        sta     wSprOffset
        pla
        lsr     a
        lsr     a
        sta     wSprHiOffset
        lda     #$0008
        sta     wSprLeft
        rts

SpriteSlotAdvance:
        sty     wSprLeft
        lda     wSprOffset
        clc
        adc     #$0004
        sta     wSprOffset
        rts

; ------------------------------------------------------------------------------

; $85DF69-$85DF94 (44 bytes)

SpriteSlotLists:
        .include "assets/ptr/SpriteSlotLists.inc"
SpriteSlotList1:
        .incbin "assets/data/bank_85/85df69.bin", $0004, $0016
SpriteSlotList2:
        .incbin "assets/data/bank_85/85df69.bin", $001a, $0012
