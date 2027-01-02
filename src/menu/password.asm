; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: password.asm                                                         |
; |                                                                            |
; | description: password encode and decode                                    |
; +----------------------------------------------------------------------------+

.segment "menu_code"

; ------------------------------------------------------------------------------

; [ EncodePassword ]  $8F8F39
; makes the 6 characters $b0-$ba from wRound and wPasswordValue. the last one is random
; (wFrameCounter) and is xored into the others. see DecodePassword

EncodePassword:
.a16
        lda     wRound
        and     #$007f
        sta     $bc
        lda     wPasswordValue
        and     #$07ff
        sta     $be
        and     #$000f
        sta     $c0
        lda     $be
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        and     #$000f
        clc
        adc     $c0
        sta     $c0
        lda     $be
        xba
        and     #$000f
        clc
        adc     $c0
        sta     $c0
        lda     $bc
        and     #$000f
        clc
        adc     $c0
        sta     $c0
        lda     $bc
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        and     #$000f
        clc
        adc     $c0
        and     #$007f
        sta     $c0
        stz     $b0
        stz     $b2
        stz     $b4
        stz     $b6
        stz     $b8
        lda     wFrameCounter
        and     #$001f
        sta     $ba
        lda     $bc
        lsr     a
        rol     $b0
        lsr     a
        rol     $b2
        lsr     a
        rol     $b4
        lsr     a
        rol     $b6
        lsr     a
        rol     $b8
        lsr     a
        rol     $b0
        lsr     a
        rol     $b2
        lda     $be
        lsr     a
        rol     $b4
        lsr     a
        rol     $b6
        lsr     a
        rol     $b8
        lsr     a
        rol     $b0
        lsr     a
        rol     $b2
        lsr     a
        rol     $b4
        lsr     a
        rol     $b6
        lsr     a
        rol     $b8
        lsr     a
        rol     $b0
        lsr     a
        rol     $b2
        lsr     a
        rol     $b4
        lda     $c0
        lsr     a
        rol     $b6
        lsr     a
        rol     $b8
        lsr     a
        rol     $b0
        lsr     a
        rol     $b2
        lsr     a
        rol     $b4
        lsr     a
        rol     $b6
        lsr     a
        rol     $b8
        lda     $b0
        eor     $ba
        sta     $b0
        lda     $b2
        eor     $ba
        sta     $b2
        lda     $b4
        eor     $ba
        sta     $b4
        lda     $b6
        eor     $ba
        sta     $b6
        lda     $b8
        eor     $ba
        sta     $b8
        rts

; ------------------------------------------------------------------------------

; [ DecodePassword ]  $8F9004
; in: chars $B0-$BA; out: $B0!=0 ok, $B2 round (1-100), $09F8 value (1-999)

DecodePassword:
        lda     $b0
        eor     $ba
        sta     $b0
        lda     $b2
        eor     $ba
        sta     $b2
        lda     $b4
        eor     $ba
        sta     $b4
        lda     $b6
        eor     $ba
        sta     $b6
        lda     $b8
        eor     $ba
        sta     $b8
        lsr     $b8
        rol     a
        lsr     $b6
        rol     a
        lsr     $b4
        rol     a
        lsr     $b2
        rol     a
        lsr     $b0
        rol     a
        lsr     $b8
        rol     a
        lsr     $b6
        rol     a
        and     #$007f
        sta     $c4
        lsr     $b4
        rol     a
        lsr     $b2
        rol     a
        lsr     $b0
        rol     a
        lsr     $b8
        rol     a
        lsr     $b6
        rol     a
        lsr     $b4
        rol     a
        lsr     $b2
        rol     a
        lsr     $b0
        rol     a
        lsr     $b8
        rol     a
        lsr     $b6
        rol     a
        lsr     $b4
        rol     a
        and     #$07ff
        sta     $be
        lsr     $b2
        rol     a
        lsr     $b0
        rol     a
        lsr     $b8
        rol     a
        lsr     $b6
        rol     a
        lsr     $b4
        rol     a
        lsr     $b2
        rol     a
        lsr     $b0
        rol     a
        and     #$007f
        sta     $bc
        and     #$000f
        sta     $c0
        lda     $bc
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        and     #$000f
        clc
        adc     $c0
        sta     $c0
        lda     $be
        and     #$000f
        clc
        adc     $c0
        sta     $c0
        lda     $be
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        and     #$000f
        clc
        adc     $c0
        sta     $c0
        lda     $be
        xba
        and     #$000f
        clc
        adc     $c0
        and     #$007f
        sta     $c0
        stz     $b0
        stz     wPasswordValue
        lda     $c0
        cmp     $c4
        bne     @done
        lda     $bc
        beq     @done
        cmp     #$0065
        bcs     @done
        sta     $b2
        lda     $be
        beq     @done
        cmp     #$03e8
        bcs     @done
        sta     wPasswordValue
        dec     $b0
@done:
        rts

; ------------------------------------------------------------------------------

; $8F90DA-$8F969D (1476 bytes)

MessageRecords:
        .incbin "assets/data/bank_8f/8f90da.bin", $0000, $0216
; offset in TextMaps of the digits 0-9
DigitGlyphTbl:
        .incbin "assets/data/bank_8f/8f90da.bin", $0216, $0014
; offset in TextMaps of each password character: 0-31 kana, 32 blank circle
GlyphTbl:
        .incbin "assets/data/bank_8f/8f90da.bin", $022a, $0042
; shapes of the speech bubble: width, height, tilemap address
MenuBoxShapes:
        .include "assets/ptr/MenuBoxShapes.inc"
; message records: screen position, then pointers to {width, height, offset in TextMaps}
MessageLines:
        .include "assets/ptr/MessageLines.inc"
; the lists of MessageGroupTbl
MessageLists:
        .include "assets/ptr/MessageLists.inc"
; 11 lists of message records
MessageGroupTbl:
        .include "assets/ptr/MessageGroupTbl.inc"
; shapes of the speech bubble
MenuBoxTbl:
        .include "assets/ptr/MenuBoxTbl.inc"
