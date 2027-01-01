; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: screen.asm                                                           |
; |                                                                            |
; | description: screen setup and clear                                        |
; +----------------------------------------------------------------------------+

.segment "menu_code"

; ------------------------------------------------------------------------------

; [ L_8F8000 ]  $8F8000

L_8F8000:
        shorta
        stz     hSETINI
        stz     hCGWSEL
        stz     wCGADSUB
        stz     wMOSAIC
        lda     #$80
        sta     hINIDISP
        sta     hVMAIN
        stz     hMDMAEN
        stz     hHDMAEN
        lda     #$09
        sta     hBGMODE
        lda     #$50
        sta     hBG1SC
        lda     #$58
        sta     hBG2SC
        lda     #$5c
        sta     hBG3SC
        lda     #$00
        sta     hBG12NBA
        lda     #$44
        sta     hBG34NBA
        lda     #$03
        sta     hOBSEL
        lda     #$17
        sta     hTM
        stz     hW12SEL
        stz     hW34SEL
        stz     hWOBJSEL
        longa
        stz     $03b6
        stz     wHDMAEN
        stz     wBG1HOFS
        stz     wBG1VOFS
        stz     wBG2HOFS
        stz     wBG2VOFS
        stz     wBG3HOFS
        stz     wBG3VOFS
        rtl

; ------------------------------------------------------------------------------

; [ L_8F8068 ]  $8F8068

L_8F8068:
        shorta
        stz     hSETINI
        stz     hCGWSEL
        stz     wCGADSUB
        stz     wMOSAIC
        stz     hMDMAEN
        stz     hHDMAEN
        lda     #$07
        sta     hBGMODE
        lda     #$03
        sta     hOBSEL
        lda     #$11
        sta     hTM
        stz     hTS
        stz     hW12SEL
        stz     hW34SEL
        stz     hWOBJSEL
        longa
        stz     $03b6
        stz     wHDMAEN
        stz     wBG1HOFS
        stz     wBG1VOFS
        rtl

; ------------------------------------------------------------------------------

; [ L_8F80A6 ]  $8F80A6

L_8F80A6:
.i16
        stz     hVMADDL
        lda     #.loword(D_8F810C)
        sta     hA1TL0
        shorta
        lda     #$09
        sta     hDMAP0
        lda     #$18
        sta     hBBAD0
        lda     #^D_8F810C
        sta     hA1B0
        lda     #$00
        sta     hDASL0
        lda     #$80
        sta     hINIDISP
        lda     #$01
        sta     hMDMAEN
        longa
        ldy     #$0400
        lda     #$0000
        tax
@countLoop:
        sta     $7e2000,x
        sta     $7fb000,x
        inx
        inx
        dey
        bne     @countLoop
        ldy     #$0080
        ldx     #$0000
        lda     #$e000
@countLoop2:
        sta     wOamBuf,x
        stz     wOamBuf+2,x
        inx
        inx
        inx
        inx
        dey
        bne     @countLoop2
        ldy     #$0010
        ldx     #$0000
        lda     $b0
@countLoop3:
        sta     wOamHiBuf,x
        inx
        inx
        dey
        bne     @countLoop3
        rtl

; ------------------------------------------------------------------------------

; $8F810C-$8F810D (2 bytes)

D_8F810C:
        .incbin "assets/data/bank_8f/8f810c.bin"
