; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: main.asm                                                             |
; |                                                                            |
; | description: boot loop, attract demos, mode select and dispatch            |
; +----------------------------------------------------------------------------+

.segment "game_code"

; ------------------------------------------------------------------------------

; $808000-$808003 (4 bytes)

D_808000:
        .incbin "assets/data/bank_80/808000.bin"

; ------------------------------------------------------------------------------

; [ L_808004 ]  $808004

L_808004:
        longai
        lda     #$0001
        stz     $036e
        stz     $0370
        sta     $0372
        sta     $03ba
        jsl     L_8F9A9C

L_808019:
        jsl     L_8F9DF9
        lda     $b0
        beq     @8024
        jmp     @81b6
@8024:
        lda     #$0001
        sta     wDemoMode
        stz     wSurvival
        stz     $0372
        stz     $0826
        stz     wPlayer
        stz     wTwoBoards
        stz     wCpuLevel
        stz     wCpuLevel+2
        stz     $08fe
        stz     $0900
        lda     #$0001
        sta     wRound
        sta     wRound+2
        sta     $0992
        lda     #$ffff
        sta     $0a70
        jsl     L_80B85A
        lda     $0a72
        beq     @8063
        jmp     @81a1
@8063:
        lda     $0a6c
        inc     a
        sta     $0a6c
        dec     a
        and     #$0003
        beq     @8079
        dec     a
        beq     @807c
        dec     a
        beq     @807f
        jmp     @8082
@8079:
        jmp     @8085
@807c:
        jmp     @80cd
@807f:
        jmp     @810f
@8082:
        jmp     @8154
@8085:
        lda     #$0002
        sta     wDemoMode
        stz     wSurvival
        stz     $0372
        stz     $0826
        stz     wPlayer
        lda     #$0002
        sta     wTwoBoards
        stz     wCpuLevel
        stz     wCpuLevel+2
        stz     $08fe
        stz     $0900
        lda     #$0001
        sta     wRound
        sta     wRound+2
        sta     $0992
        lda     #$04b0
        sta     $0a70
        jsl     L_80B85A
        lda     $0a72
        lda     $0a72
        beq     @80ca
        jmp     @81a1
@80ca:
        jmp     @8196
@80cd:
        lda     #$0003
        sta     wDemoMode
        stz     wSurvival
        stz     $0372
        stz     $0826
        stz     wPlayer
        stz     wTwoBoards
        stz     wCpuLevel
        stz     wCpuLevel+2
        stz     $08fe
        stz     $0900
        lda     #$0013
        sta     wRound
        sta     wRound+2
        sta     $0992
        lda     #$0384
        sta     $0a70
        jsl     L_80B85A
        lda     $0a72
        beq     @810c
        jmp     @81a1
@810c:
        jmp     @8196
@810f:
        lda     #$0004
        sta     wDemoMode
        stz     wSurvival
        stz     $0372
        stz     $0826
        stz     wPlayer
        stz     wTwoBoards
        stz     wCpuLevel
        stz     wCpuLevel+2
        stz     $08fe
        stz     $0900
        lda     #$0011
        sta     wRound
        sta     wRound+2
        sta     $0992
        lda     #$0384
        sta     $0a70
        jsl     L_80B85A
        lda     $0a72
        lda     $0a72
        beq     @8151
        jmp     @81a1
@8151:
        jmp     @8196
@8154:
        lda     #$0005
        sta     wDemoMode
        stz     wSurvival
        stz     $0372
        stz     $0826
        stz     wPlayer
        stz     wTwoBoards
        stz     wCpuLevel
        stz     wCpuLevel+2
        stz     $08fe
        stz     $0900
        lda     #$000c
        sta     wRound
        sta     wRound+2
        sta     $0992
        lda     #$0384
        sta     $0a70
        jsl     L_80B85A
        lda     $0a72
        lda     $0a72
        beq     @8196
        jmp     @81a1
@8196:
        jsl     L_8FF281
        lda     $b0
        bne     @81a1
        jmp     L_808004
@81a1:
        lda     #$0000
        sta     $b6
        stz     $b4
        stz     $b0
        jsl     QueueSound
        lda     #$ffff
        sta     $b0
        jmp     L_808019
@81b6:
        stz     wDemoMode
        stz     $b4
        jsl     ModeMenu
        lda     #$0004
        sta     wSurvivalDropShots
        stz     wSurvival
        lda     $b4
        bne     @81cd
        inc     a
@81cd:
        sta     wRound
        sta     wRound+2
        sta     $0992
        lda     $b0
        pha
        lda     $b2
        pha
        lda     #$0080
        sta     wINIDISP
        jsl     L_8584A5
        jsl     L_8F8000
        lda     #$0000
        sta     $b0
        jsl     L_8F80A6
        pla
        sta     $b2
        pla
        sta     $b0

; ------------------------------------------------------------------------------

; [ ModeDispatch ]  $8081F9
; $B0: 0 one player, 1 two-sided match, 2 survival

ModeDispatch:
        lda     $b0
        bne     @822a
        lda     $b2
        bne     @8214
        stz     $0372
        stz     $0826
        stz     wPlayer
        stz     wTwoBoards
        jsl     L_80B85A
        jmp     L_808004
@8214:
        lda     #$0002
        stz     $0372
        stz     $0826
        sta     wPlayer
        stz     wTwoBoards
        jsl     L_80B85A
        jmp     L_808004
@822a:
        dec     $b0
        bne     @8255
        stz     $b4
        stz     $b6
        jsl     L_8FE770
        lda     #$0002
        stz     $0372
        stz     $0826
        stz     wPlayer
        sta     wTwoBoards
        stz     $096c
        stz     $0960
        stz     $0962
        jsl     L_80B85A
        jmp     L_808004
@8255:
        dec     $b0
        bne     @828f
        lda     #$0005                  ; menu choice 2: SURVIVAL mode ($0A46=$0A48=5)
        sta     wSurvivalDropShots
        sta     wSurvival
        lda     $b2
        bne     @8279
        stz     $0372
        stz     $0826
        stz     wPlayer
        stz     wTwoBoards
        jsl     L_80B85A
        jmp     L_808004
@8279:
        lda     #$0002
        stz     $0372
        stz     $0826
        sta     wPlayer
        stz     wTwoBoards
        jsl     L_80B85A
        jmp     L_808004
@828f:
        jmp     L_808019
