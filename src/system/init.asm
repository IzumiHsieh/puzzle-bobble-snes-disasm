; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: init.asm                                                             |
; |                                                                            |
; | description: hardware/RAM init, warm boot check, frame interrupt body      |
; +----------------------------------------------------------------------------+

.segment "system_code"

; ------------------------------------------------------------------------------

; $858000-$85800F (16 bytes)

WarmBootSig:
        .incbin "assets/data/bank_85/858000.bin"

; ------------------------------------------------------------------------------

; [ Init ]  $858010
; clears RAM, sets up hardware

Init:
.i16
        shorta
        lda     #$85
        pha
        plb
        longa
        ldy     #$000e
@801b:
        lda     .loword(WarmBootSig),y
        cmp     wWarmBootSig,y
        bne     @803c
        dey
        dey
        bpl     @801b
        dex
@8028:
        stz     $00,x
        dex
        dex
        cpx     #$0b6a
        bpl     @8028
        ldx     #$0b02
@8034:
        stz     $00,x
        dex
        dex
        bpl     @8034
        bra     @8050
@803c:
        dex
@803d:
        stz     $00,x
        dex
        dex
        bpl     @803d
        ldy     #$000e
@8046:
        lda     .loword(WarmBootSig),y
        sta     wWarmBootSig,y
        dey
        dey
        bpl     @8046
@8050:
        jsl     L_8FAF97
        lda     #$4040
        sta     a:$00ac
        lda     #$4040
        sta     a:$00a8
        ldx     #$2000
        lda     #$0000
@8066:
        sta     $7e0000,x
        inx
        inx
        bne     @8066
        ldx     #$0000
        lda     #$0000
@8074:
        sta     $7f0000,x
        inx
        inx
        bne     @8074
        lda     #$0080
        sta     hINIDISP
        jsr     L_8587F1
        lda     #$0001
        sta     hMEMSEL
        shorta
        stz     hMDMAEN
        stz     hHDMAEN
        lda     #$80
        sta     hVMAIN
        longa
        ldx     #$8000
        stz     hVMADDL
@80a0:
        stz     hVMDATAL
        dex
        bne     @80a0
        shorta
        ldx     #$0100
        stz     hCGADD
@80ae:
        stz     hCGDATA
        stz     hCGDATA
        dex
        bne     @80ae
        longa
        lda     #$e000
        sta     $010e
        stz     $0110
        ldx     #$010e
        ldy     #$0112
        lda     #$01ff
        mvn     #$00,#$85
        stz     wOamHiBuf
        ldx     #$0312
        ldy     #$0314
        lda     #$001d
        mvn     #$00,#$85
        longa
        ldy     #$0110
        ldx     wOamBuf
        stz     hOAMADDL
        shorta
@80ea:
        lda     $00,x
        sta     hOAMDATA
        inx
        lda     $00,x
        sta     hOAMDATA
        inx
        dey
        bne     @80ea
        longa
        stz     wPalBuf
        ldx     #$061a
        ldy     #$061c
        lda     #$01fe
        mvn     #$00,#$85
        longa
        lda     #.loword(SoundData1)
        sta     $c0
        lda     #^SoundData1
        sta     $c2
        jsl     UploadSoundData
        lda     #.loword(SoundData2)
        sta     $c0
        lda     #^SoundData2
        sta     $c2
        jsl     UploadSoundData
        lda     #.loword(SoundData3)
        sta     $c0
        lda     #^SoundData3
        sta     $c2
        jsl     UploadSoundData
        jsl     L_85BA4A
        jsr     L_85899D
        shorta
        lda     #$09
        sta     hBGMODE
        stz     hCGWSEL
        stz     wCGADSUB
        stz     wCOLDATA
        lda     #$17
        sta     hTM
        shorta
        stz     hBG1VOFS
        stz     hBG1VOFS
        stz     hBG2VOFS
        stz     hBG2VOFS
        stz     hBG3VOFS
        stz     hBG3VOFS
        lda     hRDNMI
        lda     #$01
        sta     hNMITIMEN
        cli
        lda     #$50
        sta     hBG1SC
        lda     #$58
        sta     hBG2SC
        lda     #$4c
        sta     hBG3SC
        lda     #$00
        sta     hBG12NBA
        lda     #$44
        sta     hBG34NBA
        lda     #$03
        sta     hOBSEL
        longa
        lda     #$0001
        sta     $0372
        lda     #$061a
        sta     $03bc
        lda     #$0000
        sta     $03be
        lda     #$0200
        sta     $03c0
        lda     #$0001
        sta     $03ba
        longa
        php
        longai
        lda     #$0001
        jsl     L_8584C8
        shorta
        lda     #$80
        sta     $01,x
        sta     $0b,x
        longa
        lda     #$7fff
        sta     $09,x
        plp
        lda     #$000f
        sta     wINIDISP
        stz     $03b8
        stz     $0348
        lda     #$0112
        sta     $034a
        lda     #$030e
        sta     $034c
        lda     #$0312
        sta     $0356
        lda     #$0330
        sta     $0358
        lda     #$0001
        sta     $035a
        lda     #$8000
        sta     $035c

L_8581F9:
        longai
        stz     $03b6
        longa
        lda     #$0220
        sta     hDASL0
        lda     #$0112
        sta     hA1TL0
        shorta
        stz     hA1B0
        lda     #$04
        sta     hBBAD0
        stz     hDMAP0
        lda     #$01
        sta     $03b6
        longa
        lda     $03ba
        beq     @8243
        lda     $03c0
        sta     hDASL1
        lda     $03bc
        sta     hA1TL1
        shorta
        stz     hA1B1
        lda     #$22
        sta     hBBAD1
        stz     hDMAP1
        lda     #$02
        tsb     $03b6
@8243:
        shorta
        longi
@8247:
        lda     hRDNMI
        bmi     @8247
@824c:
        lda     hRDNMI
        bpl     @824c
        lda     hRDNMI
        lda     #$80
        sta     hINIDISP
        longa
        stz     hOAMADDL
        shorta
        lda     $03be
        sta     hCGADD
        lda     #$80
        sta     hVMAIN
        lda     $03b6
        sta     hMDMAEN
        longa
        lda     $0374
        beq     @82b0
        stz     $0374
        shorta
        lda     $037a
        sta     hVMAIN
        lda     $0378
        sta     hDMAP0
        lda     $037c
        sta     hBBAD0
        lda     $0382
        sta     hA1B0
        longa
        lda     $0380
        sta     hA1TL0
        lda     $037e
        sta     hVMADDL
        lda     $0376
        sta     hDASL0
        shorta
        lda     #$01
        sta     hMDMAEN
@82b0:
        shorta
        lda     #$80
        sta     hVMAIN
        longa
        lda     $0370
        beq     @82e6
        lda     #$5800
        sta     hVMADDL
        lda     #$0800
        sta     hDASL0
        lda     #$b000
        sta     hA1TL0
        shorta
        lda     #$7f
        sta     hA1B0
        lda     #$18
        sta     hBBAD0
        lda     #$01
        sta     hDMAP0
        lda     #$01
        sta     hMDMAEN
@82e6:
        longa
        lda     $0372
        beq     @8315
        lda     #$5c00
        sta     hVMADDL
        lda     #$0800
        sta     hDASL0
        lda     #$2000
        sta     hA1TL0
        shorta
        lda     #$7e
        sta     hA1B0
        lda     #$18
        sta     hBBAD0
        lda     #$01
        sta     hDMAP0
        lda     #$01
        sta     hMDMAEN
@8315:
        longa
        lda     $036e
        beq     @836c
        dec     a
        bne     @833a
        lda     #$5c80
        sta     hVMADDL
        lda     #$04c0
        sta     hDASL0
        lda     #$b100
        sta     hA1TL0
        shorta
        lda     #$7f
        sta     hA1B0
        bra     @8359
@833a:
        longa
        sta     $036e
        lda     $09b0
        sta     hVMADDL
        lda     $09b2
        sta     hDASL0
        lda     $09b4
        sta     hA1TL0
        shorta
        lda     $09b6
        sta     hA1B0
@8359:
        lda     #$18
        sta     hBBAD0
        lda     #$01
        sta     hDMAP0
        lda     #$01
        sta     hMDMAEN
        jsl     L_80862F
@836c:
        shorta
        lda     $03b8
        sta     hHDMAEN
        longa
        jsl     CallHook038C
        longai
        lda     $0368
        shorta
        sta     hBG1HOFS
        xba
        sta     hBG1HOFS
        longa
        lda     $0362
        dec     a
        shorta
        sta     hBG1VOFS
        xba
        sta     hBG1VOFS
        longa
        lda     $036a
        shorta
        sta     hBG2HOFS
        xba
        sta     hBG2HOFS
        longa
        lda     $0364
        dec     a
        shorta
        sta     hBG2VOFS
        xba
        sta     hBG2VOFS
        longa
        lda     $036c
        shorta
        sta     hBG3HOFS
        xba
        sta     hBG3HOFS
        longa
        lda     $0366
        shorta
        sta     hBG3VOFS
        xba
        sta     hBG3VOFS
