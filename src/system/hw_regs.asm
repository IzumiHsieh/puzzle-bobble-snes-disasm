; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: hw_regs.asm                                                          |
; |                                                                            |
; | description: PPU/CPU register clear                                        |
; +----------------------------------------------------------------------------+

.segment "system_code"

; ------------------------------------------------------------------------------

; $8584EA-$8587F0 (775 bytes)

D_8584EA:
        .incbin "assets/data/bank_85/8584ea.bin"

; ------------------------------------------------------------------------------

; [ L_8587F1 ]  $8587F1

L_8587F1:
        php
        shorta
        lda     #$8f
        sta     hINIDISP
        stz     hOBSEL
        stz     hOAMADDL
        stz     hOAMADDH
        stz     hBGMODE
        stz     hMOSAIC
        stz     hBG1SC
        stz     hBG2SC
        stz     hBG3SC
        stz     hBG4SC
        stz     hBG12NBA
        stz     hBG34NBA
        stz     hBG1HOFS
        stz     hBG1HOFS
        stz     hBG1VOFS
        stz     hBG1VOFS
        stz     hBG2HOFS
        stz     hBG2HOFS
        stz     hBG2VOFS
        stz     hBG2VOFS
        stz     hBG3HOFS
        stz     hBG3HOFS
        stz     hBG3VOFS
        stz     hBG3VOFS
        stz     hBG4HOFS
        stz     hBG4HOFS
        stz     hBG4VOFS
        stz     hBG4VOFS
        lda     #$80
        sta     hVMAIN
        stz     hVMADDL
        stz     hVMADDH
        stz     hM7SEL
        stz     hM7A
        lda     #$01
        sta     hM7A
        stz     hM7B
        stz     hM7B
        stz     hM7C
        stz     hM7C
        stz     hM7D
        lda     #$01
        sta     hM7D
        stz     hM7X
        stz     hM7X
        stz     hM7Y
        stz     hM7Y
        stz     hCGADD
        stz     hW12SEL
        stz     hW34SEL
        stz     hWOBJSEL
        stz     hWH0
        stz     hWH1
        stz     hWH2
        stz     hWH3
        stz     hWBGLOG
        stz     hWOBJLOG
        stz     hTM
        stz     hTS
        stz     hTMW
        stz     hTSW
        lda     #$30
        sta     hCGWSEL
        stz     hCGADSUB
        lda     #$e0
        sta     hCOLDATA
        stz     hSETINI
        stz     hNMITIMEN
        lda     #$ff
        sta     hWRIO
        stz     hWRMPYA
        stz     hWRMPYB
        stz     hWRDIVL
        stz     hWRDIVH
        stz     hWRDIVB
        stz     hHTIMEL
        stz     hHTIMEH
        stz     hVTIMEL
        stz     hVTIMEH
        stz     hMDMAEN
        stz     hHDMAEN
        stz     hMEMSEL
        plp
        rts
