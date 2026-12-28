; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: title.asm                                                            |
; |                                                                            |
; | description: title screen                                                  |
; +----------------------------------------------------------------------------+

.segment "menu_code"

; positions and labels of the English lines, from assets/title/title.txt
        .include "build/title/defines.inc"

; ------------------------------------------------------------------------------

; [ L_8F9DF9 ]  $8F9DF9

L_8F9DF9:
.a16
        lda     $b0
        sta     $04d2
        inc     $0372
        lda     #$0000
        sta     $b6
        stz     $b4
        stz     $b0
        jsl     QueueSound
        jsl     L_8F8000
        lda     #$aaaa
        sta     $b0
        jsl     L_8F80A6
        jsl     L_8F8130
        stz     $036e
        stz     $0370
        stz     $0372
        inc     $0372
        lda     #$0114
        sta     hTM
        sta     $04da
        lda     #$0022
        sta     hBG34NBA
        shorta
        lda     #$02
        sta     hCGWSEL
        lda     #$05
        sta     wCGADSUB
        longa
        lda     #.loword(Gfx_898000)
        sta     $c0
        stz     $c4
        lda     #$0305
        sta     $b0
        shorta
        lda     #^Gfx_898000
        sta     $c2
        lda     #$7f
        sta     $c6
        longa
        jsl     DecompressGfx
        lda     #$3050
        sta     $b0
        lda     #$0000
        sta     $c0
        lda     #$2008
        sta     $c4
        shorta
        lda     #$7f
        sta     $c2
        longa
        jsl     L_8F818F
        lda     #.loword(Gfx_8E83B6)
        sta     $c0
        stz     $c4
        lda     #$00f5
        sta     $b0
        shorta
        lda     #^Gfx_8E83B6
        sta     $c2
        lda     #$7f
        sta     $c6
        longa
        jsl     DecompressGfx
        lda     #$1ea0
        sta     $b0
        lda     #$0000
        sta     $c0
        lda     #$0010
        sta     $c4
        shorta
        lda     #$7f
        sta     $c2
        longa
        jsl     L_8F818F
        lda     #.loword(Gfx_8ADFAD)
        sta     $c0
        stz     $c4
        lda     #$000b
        sta     $b0
        shorta
        lda     #^Gfx_8ADFAD
        sta     $c2
        lda     #$7f
        sta     $c6
        longa
        jsl     DecompressGfx
        lda     #$0160
        sta     $b0
        lda     #$0000
        sta     $c0
        lda     #$0f60
        sta     $c4
        shorta
        lda     #$7f
        sta     $c2
        longa
        jsl     L_8F818F
        lda     #.loword(Gfx_89CAB1)
        sta     $c0
        stz     $c4
        lda     #$00a0
        sta     $b0
        shorta
        lda     #^Gfx_89CAB1
        sta     $c2
        lda     #$7f
        sta     $c6
        longa
        jsl     DecompressGfx
        lda     #$1400
        sta     $b0
        lda     #$0000
        sta     $c0
        lda     #$6000
        sta     $c4
        shorta
        lda     #$7f
        sta     $c2
        longa
        jsl     L_8F818F
        lda     #$0014
        sta     $b0
        lda     #$0000
        sta     $b2
        lda     #.loword(D_89CA0D)
        sta     $c0
        shorta
        lda     #^D_89CA0D
        sta     $c2
        longa
        jsl     L_8F81E4
        lda     #$0020
        sta     $b0
        lda     #$0040
        sta     $b2
        lda     #$0000
        sta     $b4
        jsl     L_8F81F7
        lda     #$0020
        sta     $b0
        lda     #$0080
        sta     $b2
        lda     #.loword(D_8AF09F)
        sta     $c0
        shorta
        lda     #^D_8AF09F
        sta     $c2
        longa
        jsl     L_8F81E4
        lda     #$0030
        sta     $b0
        lda     #$0100
        sta     $b2
        lda     #.loword(D_89D826)
        sta     $c0
        shorta
        lda     #^D_89D826
        sta     $c2
        longa
        jsl     L_8F81E4
        lda     #$0014
        sta     $b0
        lda     #$0010
        sta     $b2
        lda     #$0800
        sta     $b4
        lda     #$0000
        sta     $b6
        lda     #.loword(TitleLogoMap)
        sta     $c0
        shorta
        lda     #^TitleLogoMap
        sta     $c2
        longa
        lda     #$5066
        sta     $c4
        jsl     L_8F8206
        lda     $04d2
        beq     @9fba
        jmp     @a1b9
@9fba:
        lda     #$ba60
        sta     wOamBuf
        lda     #$3000
        sta     wOamBuf+2
        lda     #$ba71
        sta     wOamBuf+4
        lda     #$3002
        sta     wOamBuf+6
        lda     #$ba82
        sta     wOamBuf+8
        lda     #$3004
        sta     wOamBuf+$0a
        lda     #$ba93
        sta     wOamBuf+$0c
        lda     #$3006
        sta     wOamBuf+$0e
        stz     $04d2
        stz     $04d4
        stz     $04d6
        stz     $04d8
        stz     $04dc
        stz     $04f0
        jsl     L_8584A5
        lda     #$000f
        sta     wINIDISP
        lda     #$0023
        sta     $b6
        stz     $b4
        stz     $b0
        jsl     QueueSound
        bra     @a02c
@a015:
        jsl     L_8584A5
        lda     wJoy1Press
        and     #$9080
        bne     @a029
        lda     wJoy2Press
        and     #$9080
        beq     @a02c
@a029:
        jmp     @a1b9
@a02c:
        inc     $04dc
        lda     $04dc
        cmp     #$0174
        bmi     @a03a
        jmp     @a1b9
@a03a:
        lda     $04d2
        beq     @a042
        jmp     @a133
@a042:
        ldx     $04d4
        lda     f:D_8F9C5E,x
        eor     #$ffff
        beq     @a051
        jmp     @a0cd
@a051:
        lda     $04f0
        and     #$0001
        bne     @a086
        lda     #$5870
        sta     wOamBuf
        lda     #$300a
        sta     wOamBuf+2
        lda     #$5880
        sta     wOamBuf+4
        lda     #$300c
        sta     wOamBuf+6
        lda     #$e000
        sta     wOamBuf+8
        lda     #$e000
        sta     wOamBuf+$0c
        lda     $04f0
        ora     #$0001
        sta     $04f0
@a086:
        lda     #$0014
        sta     $b0
        lda     #$0014
        sta     $b2
        lda     #$0000
        sta     $b4
        shorta
        lda     #$89
        sta     $c2
        longa
        lda     #.loword(D_89C0AD)
        sta     $c0
        lda     #$00cc
        sta     $c4
        lda     #$0008
        sta     $04d2
        lda     $04f0
        and     #$8000
        beq     @a0bd
        lda     $c0
        clc
        adc     #$0320
        sta     $c0
@a0bd:
        jsl     L_8F830B
        lda     $04f0
        eor     #$8000
        sta     $04f0
        jmp     @a133
@a0cd:
        lda     f:D_8F9C5E,x
        and     #$000f
        sta     $04d2
        lda     #$0014
        sta     $b0
        lda     #$0014
        sta     $b2
        lda     #$0000
        sta     $b4
        lda     f:D_8F9C5E,x
        and     #$fff0
        clc
        adc     #.loword(D_89AACD)
        sta     $c0
        shorta
        lda     #^D_89AACD
        sta     $c2
        longa
        lda     #$00cc
        sta     $c4
        jsl     L_8F830B
        inc     $04d4
        inc     $04d4
        lda     $04d4
        cmp     #$0026
        bne     @a133
        lda     #$0014
        sta     $b0
        lda     #$0000
        sta     $b2
        lda     #.loword(D_89CA35)
        sta     $c0
        shorta
        lda     #^D_89CA35
        sta     $c2
        longa
        jsl     L_8F81E4
        lda     #$3008
        sta     wOamBuf+2
@a133:
        dec     $04d2
        lda     $04d6
        bne     @a163
        ldx     $04d8
        lda     f:D_8F9CAC,x
        eor     #$ffff
        beq     @a163
        lda     f:D_8F9CAC,x
        sta     $04d6
        shorta
        lda     $04da
        eor     #$10
        sta     $04da
        sta     hTM
        longa
        inc     $04d8
        inc     $04d8
@a163:
        dec     $04d6
        lda     $04dc
        cmp     #$014c
        bmi     @a1b6
        lda     #$0040
        sta     $b0
        lda     #$0010
        sta     $b2
        lda     #.loword(TitleLogoPalette)
        sta     $c0
        shorta
        lda     #^TitleLogoPalette
        sta     $c2
        longa
        jsl     L_8F83B5
        lda     #$0002
        sta     $b0
        lda     #$0012
        sta     $b2
        lda     #$4a54
        sta     $b4
        jsl     L_8F844E
        shorta
        lda     #$45
        sta     wCGADSUB
        longa
        lda     $04dc
        cmp     #$015c
        bne     @a1b6
        lda     #$0405
        sta     hTM
        sta     $04da
@a1b6:
        jmp     @a015
@a1b9:
        lda     #$e000
        sta     wOamBuf
        lda     #$e000
        sta     wOamBuf+4
        lda     #$0010
        sta     $b0
        lda     #$0040
        sta     $b2
        lda     #.loword(TitleLogoPalette)
        sta     $c0
        shorta
        lda     #^TitleLogoPalette
        sta     $c2
        longa
        jsl     L_8F81E4
        lda     #$0020
        sta     $b0
        lda     #$00a8
        sta     $b2
        stz     $b4
        lda     #$0020
        sta     $b6
        lda     #$008f
        sta     $c2
        lda     #.loword(D_8F9D28)
        sta     $c0
        jsl     L_8F84B8
        lda     #$00c0
        sta     $b0
        lda     #$00a8
        sta     $b2
        stz     $b4
        lda     #$0022
        sta     $b6
        lda     #$008f
        sta     $c2
        lda     #.loword(D_8F9D28)
        sta     $c0
        jsl     L_8F84B8
        stz     $04d2
        stz     $04d4
        stz     $04d6
        stz     $04d8
        stz     $04da
        stz     $04dc
        lda     #$0258
        sta     $04de
        jsl     L_8584A5
        inc     $0370
        lda     #.loword(TitleCopyright1)
        sta     $c0
        lda     #TitleCopyright1Pos
        sta     $c4
        shorta
        lda     #^TitleCopyright1
        sta     $c2
        longa
        jsl     L_8F8337
        lda     #.loword(TitleCopyright2)
        sta     $c0
        lda     #TitleCopyright2Pos
        sta     $c4
        shorta
        lda     #^TitleCopyright2
        sta     $c2
        longa
        jsl     L_8F8337
        lda     #$0044
        sta     hBG34NBA
        lda     #$0017
        sta     hTM
        lda     #$000f
        sta     wINIDISP
        bra     @a2df
@a27d:
        jsl     L_8584A5
        lda     $04de
        cmp     #$023a
        bne     @a296
        lda     #$0000
        sta     $b6
        stz     $b4
        stz     $b0
        jsl     QueueSound
@a296:
        stz     $051a
        stz     $051c
        lda     wJoy1Press
        and     #$9080
        bne     @a2af
        lda     wJoy2Press
        and     #$9080
        beq     @a2df
        dec     $051c
@a2af:
        lda     #$000c
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        dec     $051a
        lda     #$0020
        sta     $04d2
@a2c8:
        jsl     L_8584A5
        dec     $04d2
        bne     @a2c8
@a2d1:
        stz     $0370
        lda     $051a
        sta     $b0
        lda     $051c
        sta     $b2
        rtl
@a2df:
.i16
        dec     $04de
        beq     @a2d1
        lda     $04d6
        bne     @a329
        ldy     #$0000
@a2ec:
        ldx     $04d8
        lda     f:D_8F9CBC,x
        bne     @a2fa
        stz     $04d8
        bra     @a2ec
@a2fa:
        sta     $04d6
        lda     f:D_8F9CBE,x
        sta     $c0
        shorta
        lda     #$8f
        sta     $c2
        longa
        lda     f:D_8F9CC0,x
        sta     $b0
        lda     f:D_8F9CC2,x
        sta     $b2
        stz     $b4
        stz     $b6
        jsl     L_8F84B8
        lda     $04d8
        clc
        adc     #$0008
        sta     $04d8
@a329:
        dec     $04d6
        lda     $04da
        bne     @a374
        ldy     #$0000
@a334:
        ldx     $04dc
        lda     f:D_8F9CD6,x
        bne     @a342
        stz     $04dc
        bra     @a334
@a342:
        sta     $04da
        lda     f:D_8F9CD8,x
        sta     $c0
        shorta
        lda     #$8f
        sta     $c2
        longa
        lda     f:D_8F9CDA,x
        sta     $b0
        lda     f:D_8F9CDC,x
        sta     $b2
        stz     $b4
        lda     #$0008
        sta     $b6
        jsl     L_8F84B8
        lda     $04dc
        clc
        adc     #$0008
        sta     $04dc
@a374:
        dec     $04da
        lda     $04d4
        and     #$00ff
        bne     @a3c1
        lda     $04d4
        and     #$8000
        bne     @a3a5
        lda     #.loword(TitlePrompt)
        sta     $c0
        lda     #TitlePromptPos
        sta     $c4
        shorta
        lda     #^TitlePrompt
        sta     $c2
        longa
        jsl     L_8F8337
        lda     #$801e
        sta     $04d4
        bra     @a3c1
@a3a5:
        lda     #.loword(TitleBlank)
        sta     $c0
        lda     #TitlePromptPos
        sta     $c4
        shorta
        lda     #^TitleBlank
        sta     $c2
        longa
        jsl     L_8F8337
        lda     #$001e
        sta     $04d4
@a3c1:
        dec     $04d4
        lda     $04d2
        and     #$000f
        bne     @a409
        lda     #$0020
        sta     $b0
        lda     #$0020
        sta     $b2
        lda     #$1000
        sta     $b4
        shorta
        lda     #$8a
        sta     $c2
        longa
        lda     #.loword(D_8AE09F)
        sta     $c0
        lda     #$0000
        sta     $c4
        lda     $04d2
        and     #$0010
        bne     @a403
        lda     #$0020
        sta     $04d2
        lda     $c0
        clc
        adc     #$0800
        sta     $c0
@a403:
        stz     $b6
        jsl     L_8F82A7
@a409:
        dec     $04d2
        inc     $036a
        dec     $0364
        jmp     @a27d

; ------------------------------------------------------------------------------

; $8FA415-$8FA458 (68 bytes)

D_8FA415:
        .incbin "assets/data/bank_8f/8fa415.bin", $0000, $0006
D_8FA41B:
        .incbin "assets/data/bank_8f/8fa415.bin", $0006, $0006
D_8FA421:
        .incbin "assets/data/bank_8f/8fa415.bin", $000c, $0006
D_8FA427:
        .incbin "assets/data/bank_8f/8fa415.bin", $0012, $0006
D_8FA42D:
        .incbin "assets/data/bank_8f/8fa415.bin", $0018, $0006
D_8FA433:
        .incbin "assets/data/bank_8f/8fa415.bin", $001e
