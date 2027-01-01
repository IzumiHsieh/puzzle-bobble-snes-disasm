; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: task.asm                                                             |
; |                                                                            |
; | description: cooperative task switcher (WaitFrame = wait one frame)         |
; +----------------------------------------------------------------------------+

.segment "system_code"

; ------------------------------------------------------------------------------

; [ RunTasks ]  $858487

RunTasks:
        longai
        phb
        tsc
        sta     wMainSP
        stz     wCurTask

RunNextTask:
        lda     wCurTask
        asl     a
        tax
        lda     wTaskActive,x
        beq     NextTask
        lda     wTaskSP,x
        tcs
        plb
        pla
        plx
        ply
        plp
        rtl

; ------------------------------------------------------------------------------

; [ WaitFrame ]  $8584A5

; Cooperative: only one task is ever started (the game). No interrupts exist, so
; nothing runs "in between" except what a task calls before it waits.
WaitFrame:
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

NextTask:
        inc     wCurTask
        lda     #$0008
        cmp     wCurTask
        bne     RunNextTask
        lda     wMainSP
        tcs
        plb
        rts

; ------------------------------------------------------------------------------

; [ StartTask ]  $8584C8

StartTask:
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
