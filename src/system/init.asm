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
@countLoop:
        lda     .loword(WarmBootSig),y
        cmp     wWarmBootSig,y
        bne     @ifWarmBootSigIsNotWarmBootSig
        dey
        dey
        bpl     @countLoop
        dex
@loop:
        stz     $00,x
        dex
        dex
        cpx     #$0b6a
        bpl     @loop
        ldx     #$0b02
@countLoop2:
        stz     $00,x
        dex
        dex
        bpl     @countLoop2
        bra     @skipIfCountNegative
@ifWarmBootSigIsNotWarmBootSig:
        dex
@countLoop3:
        stz     $00,x
        dex
        dex
        bpl     @countLoop3
        ldy     #$000e
@countLoop4:
        lda     .loword(WarmBootSig),y
        sta     wWarmBootSig,y
        dey
        dey
        bpl     @countLoop4
@skipIfCountNegative:
        jsl     InitSavedData
        lda     #$4040
        sta     a:$00ac
        lda     #$4040
        sta     a:$00a8
        ldx     #$2000
        lda     #$0000
@loop2:
        sta     $7e0000,x
        inx
        inx
        bne     @loop2
        ldx     #$0000
        lda     #$0000
@loop3:
        sta     $7f0000,x
        inx
        inx
        bne     @loop3
        lda     #$0080
        sta     hINIDISP
        jsr     ResetRegisters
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
@countLoop5:
        stz     hVMDATAL
        dex
        bne     @countLoop5
        shorta
        ldx     #$0100
        stz     hCGADD
@countLoop6:
        stz     hCGDATA
        stz     hCGDATA
        dex
        bne     @countLoop6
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
@countLoop7:
        lda     $00,x
        sta     hOAMDATA
        inx
        lda     $00,x
        sta     hOAMDATA
        inx
        dey
        bne     @countLoop7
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
        jsl     ResetSound
        jsr     InitTaskStackMarks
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
        sta     wSendBg3Map
        lda     #$061a
        sta     wPaletteSrc
        lda     #$0000
        sta     wPaletteStart
        lda     #$0200
        sta     wPaletteSize
        lda     #$0001
        sta     wSendPalette
        longa
        php
        longai
        lda     #$0001
        jsl     StartTask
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
        stz     wHDMAEN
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

FrameEnd:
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
        lda     wSendPalette
        beq     @skipIfVar03baZero
        lda     wPaletteSize
        sta     hDASL1
        lda     wPaletteSrc
        sta     hA1TL1
        shorta
        stz     hA1B1
        lda     #$22
        sta     hBBAD1
        stz     hDMAP1
        lda     #$02
        tsb     $03b6
@skipIfVar03baZero:
        shorta
        longi
@wait:
        lda     hRDNMI
        bmi     @wait
@wait2:
        lda     hRDNMI
        bpl     @wait2
        lda     hRDNMI
        lda     #$80
        sta     hINIDISP
        longa
        stz     hOAMADDL
        shorta
        lda     wPaletteStart
        sta     hCGADD
        lda     #$80
        sta     hVMAIN
        lda     $03b6
        sta     hMDMAEN
        longa
        lda     wVramDma
        beq     @skipIfVar0374Zero
        stz     wVramDma
        shorta
        lda     wVramDmaVMAIN
        sta     hVMAIN
        lda     wVramDmaDMAP
        sta     hDMAP0
        lda     wVramDmaBBAD
        sta     hBBAD0
        lda     wVramDmaSrc+2
        sta     hA1B0
        longa
        lda     wVramDmaSrc
        sta     hA1TL0
        lda     wVramDmaDest
        sta     hVMADDL
        lda     wVramDmaSize
        sta     hDASL0
        shorta
        lda     #$01
        sta     hMDMAEN
@skipIfVar0374Zero:
        shorta
        lda     #$80
        sta     hVMAIN
        longa
        lda     wSendBg2Map
        beq     @skipIfVar0370Zero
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
@skipIfVar0370Zero:
        longa
        lda     wSendBg3Map
        beq     @skipIfVar0372Zero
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
@skipIfVar0372Zero:
        longa
        lda     wSendSign
        beq     @skipIfVar036eZero
        dec     a
        bne     @ifCountNonZero
        lda     #$5c80
        sta     hVMADDL
        lda     #$04c0
        sta     hDASL0
        lda     #$b100
        sta     hA1TL0
        shorta
        lda     #$7f
        sta     hA1B0
        bra     @join
@ifCountNonZero:
        longa
        sta     wSendSign
        lda     wSignDest
        sta     hVMADDL
        lda     wSignSize
        sta     hDASL0
        lda     wSignSrc
        sta     hA1TL0
        shorta
        lda     wSignSrc+2
        sta     hA1B0
@join:
        lda     #$18
        sta     hBBAD0
        lda     #$01
        sta     hDMAP0
        lda     #$01
        sta     hMDMAEN
        jsl     PlayfieldVBlank
@skipIfVar036eZero:
        shorta
        lda     wHDMAEN
        sta     hHDMAEN
        longa
        jsl     CallHook038C
        longai
        lda     wBG1HOFS
        shorta
        sta     hBG1HOFS
        xba
        sta     hBG1HOFS
        longa
        lda     wBG1VOFS
        dec     a
        shorta
        sta     hBG1VOFS
        xba
        sta     hBG1VOFS
        longa
        lda     wBG2HOFS
        shorta
        sta     hBG2HOFS
        xba
        sta     hBG2HOFS
        longa
        lda     wBG2VOFS
        dec     a
        shorta
        sta     hBG2VOFS
        xba
        sta     hBG2VOFS
        longa
        lda     wBG3HOFS
        shorta
        sta     hBG3HOFS
        xba
        sta     hBG3HOFS
        longa
        lda     wBG3VOFS
        shorta
        sta     hBG3VOFS
        xba
        sta     hBG3VOFS
