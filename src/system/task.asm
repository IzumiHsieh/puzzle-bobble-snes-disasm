; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: task.asm                                                             |
; |                                                                            |
; | description: cooperative task switcher (L_8584A5 = wait one frame)         |
; +----------------------------------------------------------------------------+

.segment "system_code"

; ------------------------------------------------------------------------------

; [ L_858487 ]  $858487

L_858487:
        longai
        phb
        tsc
        sta     wMainSP
        stz     wCurTask

L_858491:
        lda     wCurTask
        asl     a
        tax
        lda     wTaskActive,x
        beq     L_8584B7
        lda     wTaskSP,x
        tcs
        plb
        pla
        plx
        ply
        plp
        rtl

; ------------------------------------------------------------------------------

; [ L_8584A5 ]  $8584A5

L_8584A5:
        php
        longai
        phy
        phx
        pha
        phb
        longai
        lda     wCurTask
        asl     a
        tax
        tsc
        sta     wTaskSP,x

L_8584B7:
        inc     wCurTask
        lda     #$0008
        cmp     wCurTask
        bne     L_858491
        lda     wMainSP
        tcs
        plb
        rts

; ------------------------------------------------------------------------------

; [ L_8584C8 ]  $8584C8

L_8584C8:
        php
        longai
        and     #$000f
        pha
        asl     a
        tay
        pla
        xba
        lsr     a
        lsr     a
        adc     #$1c34
        sta     wTaskSP,y
        tax
        lda     #$0001
        sta     wTaskActive,y
        shorta
        lda     #$00
        sta     $08,x
        plp
        rtl
