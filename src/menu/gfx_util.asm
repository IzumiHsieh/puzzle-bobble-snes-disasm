; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: gfx_util.asm                                                         |
; |                                                                            |
; | description: DMA, palette, tilemap, fade, sprite and math helpers          |
; +----------------------------------------------------------------------------+

.segment "menu_code"

; ------------------------------------------------------------------------------

; [ L_8F810E ]  $8F810E

L_8F810E:
.a16
.i16
        ldy     #$0400
        lda     #$0000
        tax
@8115:
        sta     $7fb000,x
        inx
        inx
        dey
        bne     @8115
        rtl

; ------------------------------------------------------------------------------

; [ L_8F811F ]  $8F811F

L_8F811F:
        ldy     #$0400
        lda     #$0000
        tax
@8126:
        sta     $7e2000,x
        inx
        inx
        dey
        bne     @8126
        rtl

; ------------------------------------------------------------------------------

; [ L_8F8130 ]  $8F8130

L_8F8130:
        lda     #.loword(Gfx_8DED7D)
        sta     $c0
        stz     $c4
        lda     #$0060
        sta     $b0
        shorta
        lda     #^Gfx_8DED7D
        sta     $c2
        lda     #$7f
        sta     $c6
        longa
        jsl     DecompressGfx
        lda     #$0600
        sta     hDASL0
        lda     #$4d00
        sta     hVMADDL
        stz     hA1TL0
        shorta
        lda     #$7f
        sta     hA1B0
        lda     #$01
        sta     hDMAP0
        lda     #$18
        sta     hBBAD0
        lda     #$01
        sta     hMDMAEN
        longa
        lda     #$0004
        sta     $b0
        ldx     #$0000
@817b:
        lda     f:D_8DF303,x
        sta     wPalBuf+$38,x
        inx
        inx
        dec     $b0
        bne     @817b
        lda     #$3c00
        sta     $09fa
        rtl

; ------------------------------------------------------------------------------

; [ L_8F818F ]  $8F818F

L_8F818F:
        lda     $b0
        sta     hDASL0
        lda     $c4
        sta     hVMADDL
        lda     $c0
        sta     hA1TL0
        shorta
        lda     $c2
        sta     hA1B0
        lda     #$01
        sta     hDMAP0
        lda     #$18
        sta     hBBAD0
        lda     #$01
        sta     hMDMAEN
        longa
        rtl

; ------------------------------------------------------------------------------

; [ L_8F81B7 ]  $8F81B7

L_8F81B7:
        lda     $b0
        sta     hDASL0
        lda     $c4
        sta     hVMADDL
        lda     $c0
        sta     hA1TL0
        shorta
        lda     #$80
        sta     hVMAIN
        lda     $c2
        sta     hA1B0
        lda     #$00
        sta     hDMAP0
        lda     #$19
        sta     hBBAD0
        lda     #$01
        sta     hMDMAEN
        longa
        rtl

; ------------------------------------------------------------------------------

; [ L_8F81E4 ]  $8F81E4

L_8F81E4:
        ldx     $b2
        ldy     #$0000
@81e9:
        lda     [$c0],y
        sta     wPalBuf,x
        inx
        inx
        iny
        iny
        dec     $b0
        bne     @81e9
        rtl

; ------------------------------------------------------------------------------

; [ L_8F81F7 ]  $8F81F7

L_8F81F7:
        lda     $b4
        ldx     $b0
        ldy     $b2
@81fd:
        sta     wPalBuf,y
        iny
        iny
        dex
        bne     @81fd
        rtl

; ------------------------------------------------------------------------------

; [ L_8F8206 ]  $8F8206

L_8F8206:
        shorta
        lda     #$80
        sta     hINIDISP
        sta     hVMAIN
        longa
        lda     $c4
        sta     hVMADDL
        lda     $b6
        beq     @8251
        ldx     $b0
        lda     $b0
        dec     a
        asl     a
        tay
@8222:
        lda     [$c0],y
        clc
        adc     $b4
        eor     #$4000
        sta     hVMDATAL
        dey
        dey
        dex
        bne     @8222
        lda     $c4
        clc
        adc     #$0020
        sta     hVMADDL
        sta     $c4
        lda     $b0
        asl     a
        clc
        adc     $c0
        sta     $c0
        lda     $b0
        dec     a
        asl     a
        tay
        ldx     $b0
        dec     $b2
        bne     @8222
        rtl
@8251:
        ldx     $b0
        ldy     #$0000
@8256:
        lda     [$c0],y
        clc
        adc     $b4
        sta     hVMDATAL
        iny
        iny
        dex
        bne     @8256
        lda     $c4
        clc
        adc     #$0020
        sta     hVMADDL
        sta     $c4
        ldx     $b0
        dec     $b2
        bne     @8256
        rtl

; ------------------------------------------------------------------------------

; [ L_8F8275 ]  $8F8275

L_8F8275:
        lda     $c4
        sta     hVMADDL
        ldx     $b0
        ldy     #$0000
        shorta
        lda     #$00
        sta     hVMAIN
@8286:
        lda     [$c0],y
        sta     hVMDATAL
        iny
        dex
        bne     @8286
        longa
        lda     $c4
        clc
        adc     #$0080
        sta     hVMADDL
        sta     $c4
        shorta
        ldx     $b0
        dec     $b2
        bne     @8286
        longa
        rtl

; ------------------------------------------------------------------------------

; [ L_8F82A7 ]  $8F82A7

L_8F82A7:
        lda     $b6
        bne     @82d7
        ldx     $c4
        ldy     #$0000
        lda     $b0
        sta     $b6
@82b4:
        lda     [$c0],y
        clc
        adc     $b4
        sta     $7fb000,x
        inx
        inx
        iny
        iny
        dec     $b6
        bne     @82b4
        lda     $b0
        sta     $b6
        lda     $c4
        clc
        adc     #$0040
        sta     $c4
        tax
        dec     $b2
        bne     @82b4
        rtl
@82d7:
        ldy     #$0000
        lda     $b0
        sta     $b6
        asl     a
        clc
        adc     $c4
        sta     $c4
        tax
@82e5:
        dex
        dex
        lda     [$c0],y
        clc
        adc     $b4
        eor     #$4000
        sta     $7fb000,x
        iny
        iny
        dec     $b6
        bne     @82e5
        lda     $b0
        sta     $b6
        lda     $c4
        clc
        adc     #$0040
        sta     $c4
        tax
        dec     $b2
        bne     @82e5
        rtl

; ------------------------------------------------------------------------------

; [ L_8F830B ]  $8F830B

; copies $b0 x $b2 tilemap words from [$c0] to the buffer at $7e:2000
CopyTileRect:
L_8F830B:
        ldx     $c4
        ldy     #$0000
        lda     $b0
        sta     $b6
@8314:
        lda     [$c0],y
        clc
        adc     $b4
        sta     $7e2000,x
        inx
        inx
        iny
        iny
        dec     $b6
        bne     @8314
        lda     $b0
        sta     $b6
        lda     $c4
        clc
        adc     #$0040
        sta     $c4
        tax
        dec     $b2
        bne     @8314
        rtl

; ------------------------------------------------------------------------------

; [ L_8F8337 ]  $8F8337

; zero-terminated ASCII at [$c0]; tile = $180 + character
DrawAsciiString:
L_8F8337:
        ldx     $c4
        ldy     #$0000
@833c:
        shorta
        lda     [$c0],y
        beq     @8357
        longa
        and     #$00ff
        clc
        adc     #$0180
        ora     $09fa
        sta     $7e2000,x
        inx
        inx
        iny
        bra     @833c
@8357:
        longa
        rtl

; ------------------------------------------------------------------------------

; [ L_8F835A ]  $8F835A

L_8F835A:
        ldx     $b0
        ldy     #$0000
@835f:
        lda     [$c0],y
        and     #$7c00
        sta     $bc
        lda     wPalBuf,x
        and     #$7c00
        sec
        sbc     #$0400
        cmp     $bc
        bcs     @8376
        lda     $bc
@8376:
        sta     $be
        lda     [$c0],y
        and     #$03e0
        sta     $bc
        lda     wPalBuf,x
        and     #$03e0
        sec
        sbc     #$0020
        cmp     $bc
        bcs     @838f
        lda     $bc
@838f:
        ora     $be
        sta     $be
        lda     [$c0],y
        and     #$001f
        sta     $bc
        lda     wPalBuf,x
        and     #$001f
        dec     a
        cmp     $bc
        bcs     @83a7
        lda     $bc
@83a7:
        ora     $be
        sta     wPalBuf,x
        inx
        inx
        iny
        iny
        dec     $b2
        bne     @835f
        rtl

; ------------------------------------------------------------------------------

; [ L_8F83B5 ]  $8F83B5

L_8F83B5:
        ldx     $b0
        ldy     #$0000
@83ba:
        lda     [$c0],y
        and     #$7c00
        sta     $bc
        lda     wPalBuf,x
        and     #$7c00
        clc
        adc     #$0400
        cmp     $bc
        bmi     @83d1
        lda     $bc
@83d1:
        sta     $be
        lda     [$c0],y
        and     #$03e0
        sta     $bc
        lda     wPalBuf,x
        and     #$03e0
        clc
        adc     #$0020
        cmp     $bc
        bmi     @83ea
        lda     $bc
@83ea:
        ora     $be
        sta     $be
        lda     [$c0],y
        and     #$001f
        sta     $bc
        lda     wPalBuf,x
        and     #$001f
        inc     a
        cmp     $bc
        bmi     @8402
        lda     $bc
@8402:
        ora     $be
        sta     wPalBuf,x
        inx
        inx
        iny
        iny
        dec     $b2
        bne     @83ba
        rtl

; ------------------------------------------------------------------------------

; [ L_8F8410 ]  $8F8410

L_8F8410:
        ldy     $b0
@8412:
        lda     wPalBuf,y
        and     #$7c00
        sec
        sbc     #$0400
        bpl     @8421
        lda     #$0000
@8421:
        sta     $be
        lda     wPalBuf,y
        and     #$03e0
        sec
        sbc     #$0020
        bpl     @8432
        lda     #$0000
@8432:
        ora     $be
        sta     $be
        lda     wPalBuf,y
        and     #$001f
        dec     a
        bpl     @8442
        lda     #$0000
@8442:
        ora     $be
        sta     wPalBuf,y
        iny
        iny
        dec     $b2
        bne     @8412
        rtl

; ------------------------------------------------------------------------------

; [ L_8F844E ]  $8F844E

L_8F844E:
        ldx     $b0
        ldy     #$0000
@8453:
        lda     $b4
        and     #$7c00
        sta     $bc
        lda     wPalBuf,x
        and     #$7c00
        cmp     $bc
        beq     @8471
        bcc     @846d
        sec
        sbc     #$0400
        jmp     @8471
@846d:
        clc
        adc     #$0400
@8471:
        sta     $be
        lda     $b4
        and     #$03e0
        sta     $bc
        lda     wPalBuf,x
        and     #$03e0
        cmp     $bc
        beq     @8491
        bcc     @848d
        sec
        sbc     #$0020
        jmp     @8491
@848d:
        clc
        adc     #$0020
@8491:
        ora     $be
        sta     $be
        lda     $b4
        and     #$001f
        sta     $bc
        lda     wPalBuf,x
        and     #$001f
        cmp     $bc
        beq     @84aa
        bcc     @84a9
        dec     a
@84a9:
        inc     a
@84aa:
        ora     $be
        sta     wPalBuf,x
        inx
        inx
        iny
        iny
        dec     $b2
        bne     @8453
        rtl

; ------------------------------------------------------------------------------

; [ L_8F84B8 ]  $8F84B8

L_8F84B8:
        lda     $c0
        inc     a
        inc     a
        sta     $c4
        lda     $c2
        sta     $c6
        lda     $b6
        asl     a
        asl     a
        tax
        ldy     #$0000
@84ca:
        lda     [$c0],y
        inc     a
        bne     @84d2
        jmp     @856c
@84d2:
        lda     [$c4],y
        inc     a
        bne     @850f
        sta     wOamBuf+2,x
        lda     #$e000
        sta     wOamBuf,x
        phx
        phy
        txy
        txa
        and     #$0003
        tax
        tya
        and     #$00fc
        asl     a
        tay
        inx
        shorta
        lda     #$bf
@84f3:
        dex
        beq     @84fb
        sec
        ror     a
        ror     a
        bra     @84f3
@84fb:
        and     wOamHiBuf,y
        sta     wOamHiBuf,y
        ply
        plx
        longa
        inx
        inx
        inx
        inx
        iny
        iny
        iny
        iny
        bra     @84ca
@850f:
        dec     a
        clc
        adc     $b4
        sta     wOamBuf+2,x
        lda     [$c0],y
        and     #$00ff
        clc
        adc     $b0
        sta     $b8
        phx
        phy
        lda     $b6
        lsr     a
        lsr     a
        tay
        lda     $b6
        and     #$0003
        tax
        inx
        shorta
        lda     #$40
        xba
        lda     $b9
@8535:
        dex
        beq     @8540
        lsr     a
        lsr     a
        xba
        lsr     a
        lsr     a
        xba
        bra     @8535
@8540:
        xba
        eor     #$ff
        and     wOamHiBuf,y
        sta     wOamHiBuf,y
        xba
        ora     wOamHiBuf,y
        sta     wOamHiBuf,y
        ply
        plx
        lda     $b8
        sta     wOamBuf,x
        inx
        iny
        lda     [$c0],y
        clc
        adc     $b2
        sta     wOamBuf,x
        longa
        inx
        inx
        inx
        iny
        iny
        iny
        jmp     @84ca
@856c:
        longa
        rtl

; ------------------------------------------------------------------------------

; [ L_8F856F ]  $8F856F

L_8F856F:
        lda     $b0
        sta     hWRDIVL
        jsr     L_8F85B0
        sta     $b2
        lda     hRDDIVL
        sta     hWRDIVL
        jsr     L_8F85B0
        asl     a
        asl     a
        asl     a
        asl     a
        ora     $b2
        sta     $b2
        lda     hRDDIVL
        sta     hWRDIVL
        jsr     L_8F85B0
        xba
        ora     $b2
        sta     $b2
        lda     hRDDIVL
        sta     hWRDIVL
        jsr     L_8F85B0
        xba
        asl     a
        asl     a
        asl     a
        asl     a
        ora     $b2
        sta     $b2
        lda     hRDDIVL
        sta     $b0
        rtl

; ------------------------------------------------------------------------------

; [ L_8F85B0 ]  $8F85B0

L_8F85B0:
        shorta
        lda     #$0a
        sta     hWRDIVB
        longa
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        lda     hRDMPYL
        rts

; ------------------------------------------------------------------------------

; [ L_8F85C4 ]  $8F85C4

L_8F85C4:
        lda     $b0
        and     #$f000
        xba
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     $b4
        lda     #$03e8
        jsr     L_8F860E
        sta     $b6
        lda     $b0
        and     #$0f00
        xba
        sta     $b4
        lda     #$0064
        jsr     L_8F860E
        clc
        adc     $b6
        sta     $b6
        lda     $b0
        and     #$00f0
        lsr     a
        sta     $b2
        lsr     a
        lsr     a
        lsr     a
        sta     $b4
        clc
        adc     $b2
        clc
        adc     $b4
        clc
        adc     $b6
        sta     $b6
        lda     $b0
        and     #$000f
        clc
        adc     $b6
        sta     $b2
        rtl

; ------------------------------------------------------------------------------

; [ L_8F860E ]  $8F860E

L_8F860E:
        shorta
        sta     hM7A
        xba
        sta     hM7A
        longa
        lda     $b4
        shorta
        sta     hM7B
        longa
        lda     hMPYL
        rts

; ------------------------------------------------------------------------------

; [ L_8F8626 ]  $8F8626

L_8F8626:
        lda     $b0
        clc
        adc     $b2
        adc     $b4
        sta     $be
        beq     @8666
        lda     #$0064
        sta     $b4
        lda     $b0
        jsr     L_8F860E
        sta     $b0
        lda     $be
        sta     $b2
        jsl     L_8F8F18
        lda     $b4
        sta     $bc
        lda     #$0064
        sta     $b4
        lda     $b0
        jsr     L_8F860E
        sta     $b0
        lda     $be
        sta     $b2
        jsl     L_8F8F18
        lda     $b4
        sta     $b2
        lda     $bc
        sta     $b0
        rtl
@8666:
        stz     $b0
        stz     $b2
        rtl

; ------------------------------------------------------------------------------

; $8F866B-$8F8EBE (2132 bytes)

D_8F866B:
        .incbin "assets/data/bank_8f/8f866b.bin", $0000, $0006
D_8F8671:
        .incbin "assets/data/bank_8f/8f866b.bin", $0006, $0002
D_8F8673:
        .incbin "assets/data/bank_8f/8f866b.bin", $0008, $0028
D_8F869B:
        .incbin "assets/data/bank_8f/8f866b.bin", $0030, $0002
D_8F869D:
        .incbin "assets/data/bank_8f/8f866b.bin", $0032, $000e
D_8F86AB:
        .incbin "assets/data/bank_8f/8f866b.bin", $0040, $0002
D_8F86AD:
        .incbin "assets/data/bank_8f/8f866b.bin", $0042, $0028
D_8F86D5:
        .incbin "assets/data/bank_8f/8f866b.bin", $006a, $0010
D_8F86E5:
        .incbin "assets/data/bank_8f/8f866b.bin", $007a, $000c
D_8F86F1:
        .incbin "assets/data/bank_8f/8f866b.bin", $0086, $000c
D_8F86FD:
        .incbin "assets/data/bank_8f/8f866b.bin", $0092, $0010
D_8F870D:
        .incbin "assets/data/bank_8f/8f866b.bin", $00a2, $0040
D_8F874D:
        .incbin "assets/data/bank_8f/8f866b.bin", $00e2, $0008
D_8F8755:
        .incbin "assets/data/bank_8f/8f866b.bin", $00ea, $0008
D_8F875D:
        .incbin "assets/data/bank_8f/8f866b.bin", $00f2, $0002
D_8F875F:
        .incbin "assets/data/bank_8f/8f866b.bin", $00f4, $006a
D_8F87C9:
        .incbin "assets/data/bank_8f/8f866b.bin", $015e, $0002
D_8F87CB:
        .incbin "assets/data/bank_8f/8f866b.bin", $0160, $0066
D_8F8831:
        .incbin "assets/data/bank_8f/8f866b.bin", $01c6, $0008
D_8F8839:
        .incbin "assets/data/bank_8f/8f866b.bin", $01ce, $0008
D_8F8841:
        .incbin "assets/data/bank_8f/8f866b.bin", $01d6, $0008
D_8F8849:
        .incbin "assets/data/bank_8f/8f866b.bin", $01de, $0024
D_8F886D:
        .incbin "assets/data/bank_8f/8f866b.bin", $0202, $000c
D_8F8879:
        .incbin "assets/data/bank_8f/8f866b.bin", $020e, $0008
D_8F8881:
        .incbin "assets/data/bank_8f/8f866b.bin", $0216, $0008
D_8F8889:
        .incbin "assets/data/bank_8f/8f866b.bin", $021e, $0008
D_8F8891:
        .incbin "assets/data/bank_8f/8f866b.bin", $0226, $0002
D_8F8893:
        .incbin "assets/data/bank_8f/8f866b.bin", $0228, $001a
D_8F88AD:
        .incbin "assets/data/bank_8f/8f866b.bin", $0242, $0002
D_8F88AF:
        .incbin "assets/data/bank_8f/8f866b.bin", $0244, $002a
D_8F88D9:
        .incbin "assets/data/bank_8f/8f866b.bin", $026e, $0002
D_8F88DB:
        .incbin "assets/data/bank_8f/8f866b.bin", $0270, $0032
D_8F890D:
        .incbin "assets/data/bank_8f/8f866b.bin", $02a2, $0004
D_8F8911:
        .incbin "assets/data/bank_8f/8f866b.bin", $02a6, $0002
D_8F8913:
        .incbin "assets/data/bank_8f/8f866b.bin", $02a8, $0002
D_8F8915:
        .incbin "assets/data/bank_8f/8f866b.bin", $02aa, $0132
D_8F8A47:
        .incbin "assets/data/bank_8f/8f866b.bin", $03dc
