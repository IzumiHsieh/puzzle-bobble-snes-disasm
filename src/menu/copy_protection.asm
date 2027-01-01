; +----------------------------------------------------------------------------+
; |                             PUZZLE BOBBLE (J)                              |
; +----------------------------------------------------------------------------+
; | file: copy_protection.asm                                                  |
; |                                                                            |
; | description: copier check at boot, and the text after it                   |
; +----------------------------------------------------------------------------+

.segment "menu_code"

; ------------------------------------------------------------------------------

; [ CheckCopier ]  $8FF359
; copy protection. the cartridge has no save memory, but a copier usually does.
; if a byte at $70:0000 keeps what is written to it, show a warning and stop

CheckCopier:
.a16
.i16
        nop
        php
        phb
        phk
        plb
        shortai
        lda     #$00
        sta     $700000
        cmp     $700000
        bne     @return
        lda     #$55
        sta     $700000
        cmp     $700000
        beq     @copier
@return:
        plb
        plp
        rtl
@copier:
        longai
        jsl     SetupScreen
        lda     #$0000
        sta     $b0
        jsl     ClearScreen
        jsl     LoadAsciiFont
        lda     #$0001
        sta     wSendBg3Map
        lda     #.loword(CopierText1)
        sta     $c0
        lda     #$01d2
        sta     $c4
        shorta
        lda     #^CopierText1
        sta     $c2
        longa
        jsl     DrawAsciiString
        lda     #.loword(CopierText2)
        sta     $c0
        lda     #$024c
        sta     $c4
        shorta
        lda     #^CopierText2
        sta     $c2
        longa
        jsl     DrawAsciiString
        lda     #.loword(CopierText3)
        sta     $c0
        lda     #$02ce
        sta     $c4
        shorta
        lda     #^CopierText3
        sta     $c2
        longa
        jsl     DrawAsciiString
        lda     #.loword(CopierText4)
        sta     $c0
        lda     #$0352
        sta     $c4
        shorta
        lda     #^CopierText4
        sta     $c2
        longa
        jsl     DrawAsciiString
        lda     #.loword(CopierText5)
        sta     $c0
        lda     #$040e
        sta     $c4
        shorta
        lda     #^CopierText5
        sta     $c2
        longa
        jsl     DrawAsciiString
        jsl     WaitFrame
@stop:
        bra     @stop

; ------------------------------------------------------------------------------

; $8FF408-$8FF45F (88 bytes)
; the warning, five lines of ASCII, each ended by 0

CopierText1:
        .incbin "assets/data/bank_8f/8ff359.bin", $00af, $000e
CopierText2:
        .incbin "assets/data/bank_8f/8ff359.bin", $00bd, $0014
CopierText3:
        .incbin "assets/data/bank_8f/8ff359.bin", $00d1, $0013
CopierText4:
        .incbin "assets/data/bank_8f/8ff359.bin", $00e4, $000e
CopierText5:
        .incbin "assets/data/bank_8f/8ff359.bin", $00f2, $0015

; ------------------------------------------------------------------------------

; $8FF460-$8FF5DC (381 bytes)
; a message in romanized japanese for whoever looks into the ROM, ended by 0. nothing shows it

HiddenMessage:
        .incbin "assets/data/bank_8f/8ff359.bin", $0107, $017d

; ------------------------------------------------------------------------------

; $8FF5DD-$8FFFFF (2595 bytes)
; fills the rest of the bank: a piece of assembler source text, a listing of sound data

LeftoverSourceText:
        .incbin "assets/data/bank_8f/8ff359.bin", $0284
