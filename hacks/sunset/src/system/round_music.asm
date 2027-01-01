; +----------------------------------------------------------------------------+
; | the sunset hack: music for the one-player rounds                           |
; +----------------------------------------------------------------------------+

.segment "system_code"

; ------------------------------------------------------------------------------

; [ PickRoundMusic ]
; puts the music of a round in $b6. Y: offset in RoundMusic, 0 for the one-player rounds. they
; have a second piece from round 51 on. it is number 31, which the original game never plays

PickRoundMusic:
.a16
.i16
        lda     .loword(RoundMusic),y
        cpy     #$0000
        bne     @store
        ldx     wStage
        cpx     #51
        bcc     @store
        lda     #31
@store:
        sta     $b6
        rtl
