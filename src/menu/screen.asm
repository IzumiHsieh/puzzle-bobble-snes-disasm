; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: screen.asm                                                           |
; |                                                                            |
; | description: screen setup and clear                                        |
; +----------------------------------------------------------------------------+

.segment "menu_code"

; ------------------------------------------------------------------------------

; [ SetupScreen ]  $8F8000
; turns the screen off and sets the registers for the menus: mode 1 with BG3 in front, BG1
; map at VRAM $5000, BG2 $5800, BG3 $5c00, tiles at $0000 (BG3 $4000), sprites at $6000

SetupScreen:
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

; [ SetupScreenMode7 ]  $8F8068
; the same for the logo: mode 7

SetupScreenMode7:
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

; [ ClearScreen ]  $8F80A6
; clears VRAM and both tilemap buffers and hides the sprites. $b0 goes to every word of
; wOamHiBuf ($aaaa = all sprites large)

ClearScreen:
.i16
        stz     hVMADDL
        lda     #.loword(ZeroWord)
        sta     hA1TL0
        shorta
        lda     #$09
        sta     hDMAP0
        lda     #$18
        sta     hBBAD0
        lda     #^ZeroWord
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

ZeroWord:
        .incbin "assets/data/bank_8f/8f810c.bin"
