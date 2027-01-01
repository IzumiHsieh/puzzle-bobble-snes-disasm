; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: round_music.asm                                                      |
; |                                                                            |
; | description: more than one music for the one-player rounds. not in the     |
; | original game, and only here if assets/sound/round_music.txt asks for it   |
; +----------------------------------------------------------------------------+

.segment "system_code"

; ------------------------------------------------------------------------------

.if MusicByRound

; [ PickRoundMusic ]
; puts the music of a round in $b6. Y: offset in RoundMusic, 0 for the one-player rounds

PickRoundMusic:
.a16
.i16
        cpy     #$0000
        beq     @byRound
        lda     .loword(RoundMusic),y
        sta     $b6
        rtl
@byRound:
        ldx     #$fffc
@next:
        inx
        inx
        inx
        inx
        lda     wStage
        cmp     f:RoundMusicList,x
        bcc     @next
        lda     f:RoundMusicList+2,x
        sta     $b6
        rtl

; first round and number of the music, the last rounds first
RoundMusicList:
        ROUND_MUSIC_LIST

.endif
