; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: ending.asm                                                           |
; |                                                                            |
; | description: ending control                                                |
; +----------------------------------------------------------------------------+

.segment "menu_code"

; ------------------------------------------------------------------------------

; [ L_8FBB6D ]  $8FBB6D

L_8FBB6D:
.a16
.i16
        ldx     #$0020
@bb70:
        phx
        lda     #$0000
        sta     $b0
        lda     #$0100
        sta     $b2
        jsl     L_8F8410
        ldx     #$0000
@bb82:
        lda     $0449,x
        sec
        sbc     #$0400
        bpl     @bb8e
        lda     #$0000
@bb8e:
        sta     $0449,x
        inx
        inx
        inx
        inx
        inx
        cpx     #$005f
        bne     @bb82
        plx
        jsl     L_8584A5
        jsl     L_8584A5
        dex
        bne     @bb70
        shorta
        stz     hW12SEL
        stz     hW34SEL
        stz     hWOBJSEL
        stz     hWBGLOG
        stz     hWOBJLOG
        lda     #$00
        sta     hTMW
        longa
        stz     $03b8
        rtl

; ------------------------------------------------------------------------------

; [ VersusEnding ]  $8FBBC3

VersusEnding:
        jsl     L_8F8000
        lda     #$aaaa
        sta     $b0
        jsl     L_8F80A6
        jsl     L_8F8130
        lda     #$000c
        sta     $b0
        lda     #$0028
        sta     $b2
        lda     #.loword(D_8DF30B)
        sta     $c0
        shorta
        lda     #^D_8DF30B
        sta     $c2
        longa
        jsl     L_8F81E4
        lda     #$001f
        sta     hTM
        stz     $036e
        stz     $0370
        stz     $0372
        lda     #.loword(Gfx_8EB7AC)
        sta     $c0
        stz     $c4
        lda     #$0033
        sta     $b0
        shorta
        lda     #^Gfx_8EB7AC
        sta     $c2
        lda     #$7f
        sta     $c6
        longa
        jsl     DecompressGfx
        lda     #$0660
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
        lda     #$0010
        sta     $b0
        lda     #$0040
        sta     $b2
        lda     #.loword(D_8EC4A9)
        sta     $c0
        shorta
        lda     #^D_8EC4A9
        sta     $c2
        longa
        jsl     L_8F81E4
        lda     #$0018
        sta     $b0
        lda     #$0007
        sta     $b2
        lda     #$0800
        sta     $b4
        lda     #$0000
        sta     $b6
        lda     #.loword(D_8EBB59)
        sta     $c0
        shorta
        lda     #^D_8EBB59
        sta     $c2
        longa
        lda     #$5224
        sta     $c4
        jsl     L_8F8206
        lda     #$0020
        sta     $b0
        lda     #$0020
        sta     $b2
        lda     #$0800
        sta     $b4
        lda     #$0000
        sta     $b6
        lda     #.loword(D_8EBCA9)
        sta     $c0
        shorta
        lda     #^D_8EBCA9
        sta     $c2
        longa
        lda     #$5800
        sta     $c4
        jsl     L_8F8206
        lda     #$ffc8
        sta     $0362
        stz     $04d2
        lda     #$0001
        sta     $04d6
        stz     $04d8
        lda     #$00dc
        sta     $04da
        ldx     #$0000
@bcbf:
        lda     f:D_8FBAFD,x
        sta     $0446,x
        inx
        inx
        cpx     #$0060
        bcc     @bcbf
        shorta
        lda     #$33
        sta     hW12SEL
        stz     hW34SEL
        stz     hWOBJSEL
        stz     hWBGLOG
        stz     hWOBJLOG
        lda     #$03
        sta     hTMW
        lda     #$01
        sta     hDMAP6
        lda     #$26
        sta     hBBAD6
        lda     #$8f
        sta     hA1B6
        longa
        lda     #.loword(D_8FBB58)
        sta     hA1TL6
        shorta
        lda     #$03
        sta     hDMAP7
        lda     #$21
        sta     hBBAD7
        lda     #$00
        sta     hA1B7
        longa
        lda     #$0446
        sta     hA1TL7
        lda     #$00c0
        sta     $03b8
        jsl     L_8584A5
        lda     #$0025
        sta     $b6
        stz     $b4
        stz     $b0
        jsl     QueueSound
        lda     #$000f
        sta     wINIDISP
        lda     #$0001
        sta     $0372
@bd38:
        lda     $04d2
        cmp     #$0348
        bcc     @bd48
        cmp     #$1716
        bcs     @bd48
        jsr     ScrollCredits
@bd48:
        lda     $04d2
        and     #$0003
        bne     @bd53
        dec     $0364
@bd53:
        lda     $04d2
        cmp     #$133c
        bcc     @bd6b
        lda     $0362
        beq     @bd6b
        lda     $04d2
        and     #$0007
        bne     @bd6b
        inc     $0362
@bd6b:
        lda     $04d2
        cmp     #$16f8
        bne     @bd8e
        lda     #$0010
        sta     $b0
        lda     #$0040
        sta     $b2
        lda     #.loword(D_8EC4C9)
        sta     $c0
        shorta
        lda     #^D_8EC4C9
        sta     $c2
        longa
        jsl     L_8F81E4
@bd8e:
        lda     $04d2
        cmp     #$1716
        bne     @bdaf
        stz     $0366
        lda     #.loword(TheEndText)
        sta     $c0
        lda     #$05a8
        sta     $c4
        shorta
        lda     #^TheEndText
        sta     $c2
        longa
        jsl     L_8F8337
@bdaf:
        lda     $04d2
        cmp     #$1842
        bne     @bdba
        jmp     L_8FBB6D
@bdba:
        jsl     L_8584A5
        inc     $04d2
        jmp     @bd38

; ------------------------------------------------------------------------------

; [ StoryEnding ]  $8FBDC4

StoryEnding:
        jsl     L_8F8000
        lda     #$aaaa
        sta     $b0
        jsl     L_8F80A6
        jsl     L_8F8130
        lda     #$001f
        sta     hTM
        stz     $036e
        stz     $0370
        stz     $0372
        stz     wPalBuf
        lda     #.loword(Gfx_8DD968)
        sta     $c0
        stz     $c4
        lda     #$00e0
        sta     $b0
        shorta
        lda     #^Gfx_8DD968
        sta     $c2
        lda     #$7f
        sta     $c6
        longa
        jsl     DecompressGfx
        lda     #$1c00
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
        lda     #.loword(Gfx_82A634)
        sta     $c0
        stz     $c4
        lda     #$0200
        sta     $b0
        shorta
        lda     #^Gfx_82A634
        sta     $c2
        lda     #$7f
        sta     $c6
        longa
        jsl     DecompressGfx
        lda     #$1200
        sta     $b0
        lda     #$0200
        sta     $c0
        lda     #$7000
        sta     $c4
        shorta
        lda     #$7f
        sta     $c2
        longa
        jsl     L_8F818F
        lda     #$0c00
        sta     $b0
        lda     #$1800
        sta     $c0
        lda     #$7900
        sta     $c4
        shorta
        lda     #$7f
        sta     $c2
        longa
        jsl     L_8F818F
        lda     #$0100
        sta     $b0
        lda     #$2400
        sta     $c0
        lda     #$7900
        sta     $c4
        shorta
        lda     #$7f
        sta     $c2
        longa
        jsl     L_8F818F
        lda     #$0100
        sta     $b0
        lda     #$2600
        sta     $c0
        lda     #$7a00
        sta     $c4
        shorta
        lda     #$7f
        sta     $c2
        longa
        jsl     L_8F818F
        lda     #.loword(OppArt00)
        sta     $c0
        stz     $c4
        lda     #$0040
        sta     $b0
        shorta
        lda     #^OppArt00
        sta     $c2
        lda     #$7f
        sta     $c6
        longa
        jsl     DecompressGfx
        lda     #$0800
        sta     $b0
        lda     #$0000
        sta     $c0
        lda     #$7400
        sta     $c4
        shorta
        lda     #$7f
        sta     $c2
        longa
        jsl     L_8F818F
        lda     #.loword(Gfx_8A8000)
        sta     $c0
        stz     $c4
        lda     #$0317
        sta     $b0
        shorta
        lda     #^Gfx_8A8000
        sta     $c2
        lda     #$7f
        sta     $c6
        longa
        jsl     DecompressGfx
        lda     #$62e0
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
        lda     #.loword(Gfx_86B38D)
        sta     $c0
        stz     $c4
        lda     #$0016
        sta     $b0
        shorta
        lda     #^Gfx_86B38D
        sta     $c2
        lda     #$7f
        sta     $c6
        longa
        jsl     DecompressGfx
        lda     #$0160
        sta     $b0
        lda     #$0000
        sta     $c0
        lda     #$4008
        sta     $c4
        shorta
        lda     #$7f
        sta     $c2
        longa
        jsl     L_8F818F
        lda     #.loword(Gfx_8DF4A8)
        sta     $c0
        stz     $c4
        lda     #$0032
        sta     $b0
        shorta
        lda     #^Gfx_8DF4A8
        sta     $c2
        lda     #$7f
        sta     $c6
        longa
        jsl     DecompressGfx
        lda     #$0640
        sta     $b0
        lda     #$0000
        sta     $c0
        lda     #$3800
        sta     $c4
        shorta
        lda     #$7f
        sta     $c2
        longa
        jsl     L_8F818F
        lda     #$0010
        sta     $b0
        lda     #$00e0
        sta     $b2
        lda     #.loword(D_8DFB25)
        sta     $c0
        shorta
        lda     #^D_8DFB25
        sta     $c2
        longa
        jsl     L_8F81E4
        lda     #$0660
        sta     $b0
        lda     #.loword(D_8389A2)
        sta     $c0
        lda     #$3180
        sta     $c4
        shorta
        lda     #^D_8389A2
        sta     $c2
        longa
        jsl     L_8F818F
        stz     $04d2
        stz     $04d4
        lda     #$0001
        sta     $04d6
        stz     $04d8
        lda     #$00dc
        sta     $04da
        lda     #$0080
        sta     wINIDISP
        jsl     L_8584A5
        lda     #$000f
        sta     wINIDISP
        lda     #$0001
        sta     $0372
@bfe3:
        lda     $04d4
        bne     @bfee
        jsr     L_8FD7E3
        jmp     @c050
@bfee:
        dec     a
        bne     @bff7
        jsr     L_8FD3D7
        jmp     @c050
@bff7:
        pha
        jsr     ScrollCredits
        pla
        dec     a
        bne     @c00a
        lda     #$0000
        sta     $b0
        jsr     L_8FC581
        jmp     @c050
@c00a:
        dec     a
        bne     @c013
        jsr     L_8FCCD0
        jmp     @c050
@c013:
        dec     a
        bne     @c021
        lda     #$0001
        sta     $b0
        jsr     L_8FC581
        jmp     @c050
@c021:
        dec     a
        bne     @c02f
        lda     #$0002
        sta     $b0
        jsr     L_8FC581
        jmp     @c050
@c02f:
        dec     a
        bne     @c038
        jsr     L_8FDF0C
        jmp     @c050
@c038:
        dec     a
        bne     @c046
        lda     #$0003
        sta     $b0
        jsr     L_8FC581
        jmp     @c050
@c046:
        dec     a
        bne     @c04f
        jsr     L_8FE2AA
        jmp     @c050
@c04f:
        rtl
@c050:
        lda     $04d4
        cmp     #$0001
        bne     @c090
        lda     $04d2
        cmp     #$04b0
        bne     @c090
        lda     #$0000
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
        lda     #$00f3
        sta     $b0
        lda     #$0001
        sta     $b4
        lda     #$00ff
        sta     $b6
        jsl     QueueSound
        lda     #$0025
        sta     $b6
        stz     $b4
        stz     $b0
        jsl     QueueSound
@c090:
        lda     $04d4
        bne     @c0ad
        lda     $04d2
        cmp     #$01c7
        bne     @c0ad
        lda     #$000a
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
@c0ad:
        lda     $04d4
        cmp     #$0001
        bne     @c0e0
        lda     $04d2
        cmp     #$0186
        bne     @c0e0
        lda     #$00f3
        sta     $b0
        lda     #$0001
        sta     $b4
        lda     #$00a0
        sta     $b6
        jsl     QueueSound
        lda     #$0019
        sta     $b6
        lda     #$0009
        sta     $b4
        stz     $b0
        jsl     QueueSound
@c0e0:
        lda     $04d4
        cmp     #$0001
        bne     @c103
        lda     $04d2
        cmp     #$0438
        bne     @c103
        lda     #$00f3
        sta     $b0
        lda     #$003c
        sta     $b4
        lda     #$0000
        sta     $b6
        jsl     QueueSound
@c103:
        jsl     L_8584A5
        jmp     @bfe3

; ------------------------------------------------------------------------------

; $8FC10A-$8FC42D (804 bytes)
; credits script, built from assets/credits/credits.txt. 8 bytes per entry:
; position, string pointer, tile attribute, 8 pixel rows to the next entry
; ($ffff ends it). The strings follow.

        .include "build/credits/slot.inc"

; ------------------------------------------------------------------------------

; [ ScrollCredits ]  $8FC42E

ScrollCredits:
        lda     $04da
        beq     @c439
        dec     $04da
        jmp     @c4b9
@c439:
.a16
.i16
        lda     wFrameCounter
        and     #$0003
        sta     $b0
        lda     $0366
        and     #$0007
        ora     $b0
        bne     @c4ae
        lda     $0366
        asl     a
        asl     a
        asl     a
        clc
        adc     #$0780
        and     #$07ff
        sta     $c4
        tax
        ldy     #$001f
        lda     #$0000
@c461:
        sta     $7e2000,x
        inx
        inx
        dey
        bne     @c461
        lda     $04d6
        inc     a
        beq     @c4ae
        dec     $04d6
        bne     @c4ae
@c475:
        ldx     $04d8
        lda     f:CreditsScript,x
        clc
        adc     $c4
        sta     $c4
        inx
        inx
        lda     f:CreditsScript,x
        sta     $c0
        lda     #.bankbyte(CreditsScript)
        sta     $c2
        inx
        inx
        lda     f:CreditsScript,x
        sta     $09fa
        inx
        inx
        lda     f:CreditsScript,x
        sta     $04d6
        inx
        inx
        stx     $04d8
        jsl     L_8F8337
        lda     $04d6
        beq     @c475
@c4ae:
        lda     wFrameCounter
        and     #$0003
        bne     @c4b9
        inc     $0366
@c4b9:
        rts
