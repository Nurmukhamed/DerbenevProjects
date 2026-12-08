; original File = C:\Downloads\T\hex\genccp_10.HEX

    processor 16F628A
    #include <P16F628A.INC>
    __config 0x1E02
;   _CP_ON & _DATA_CP_ON & _LVP_OFF & _BODEN_OFF & _MCLRE_OFF & _PWRTE_ON & _WDT_OFF 
;   & _HS_OSC 

;   EEPROM-Data
    Org 0x2100
    DE 0xAA, 0x00, 0x00, 0x01, 0x00, 0x00, 0x32, 0x56   ;  ......2V
    DE 0xA2, 0x17, 0x04, 0x05, 0x0A, 0x19               ;  ......

; RAM-Variable
LRAM_0x0B equ 0x0B
LRAM_0x0C equ 0x0C
LRAM_0x0E equ 0x0E
LRAM_0x0F equ 0x0F
LRAM_0x10 equ 0x10
LRAM_0x12 equ 0x12
LRAM_0x15 equ 0x15
LRAM_0x16 equ 0x16
LRAM_0x17 equ 0x17
LRAM_0x18 equ 0x18
LRAM_0x1A equ 0x1A
LRAM_0x1B equ 0x1B
LRAM_0x1C equ 0x1C
LRAM_0x1D equ 0x1D
LRAM_0x1F equ 0x1F
LRAM_0x21 equ 0x21
LRAM_0x22 equ 0x22
LRAM_0x23 equ 0x23
LRAM_0x24 equ 0x24
LRAM_0x25 equ 0x25
LRAM_0x26 equ 0x26
LRAM_0x2A equ 0x2A
LRAM_0x2B equ 0x2B
LRAM_0x2C equ 0x2C
LRAM_0x2D equ 0x2D
LRAM_0x2E equ 0x2E
LRAM_0x2F equ 0x2F
LRAM_0x30 equ 0x30
LRAM_0x31 equ 0x31
LRAM_0x32 equ 0x32
LRAM_0x33 equ 0x33
LRAM_0x34 equ 0x34
LRAM_0x35 equ 0x35
LRAM_0x39 equ 0x39
LRAM_0x3A equ 0x3A
LRAM_0x3B equ 0x3B
LRAM_0x3C equ 0x3C
LRAM_0x3D equ 0x3D
LRAM_0x3E equ 0x3E
LRAM_0x3F equ 0x3F
LRAM_0x40 equ 0x40
LRAM_0x41 equ 0x41
LRAM_0x42 equ 0x42
LRAM_0x43 equ 0x43
LRAM_0x44 equ 0x44
LRAM_0x45 equ 0x45
LRAM_0x46 equ 0x46
LRAM_0x47 equ 0x47
LRAM_0x48 equ 0x48
LRAM_0x49 equ 0x49
LRAM_0x4A equ 0x4A
LRAM_0x4B equ 0x4B
LRAM_0x4C equ 0x4C
LRAM_0x4D equ 0x4D
LRAM_0x4E equ 0x4E
LRAM_0x4F equ 0x4F
LRAM_0x50 equ 0x50
LRAM_0x51 equ 0x51
LRAM_0x52 equ 0x52
LRAM_0x53 equ 0x53
LRAM_0x54 equ 0x54
LRAM_0x55 equ 0x55
LRAM_0x56 equ 0x56
LRAM_0x57 equ 0x57
LRAM_0x58 equ 0x58
LRAM_0x59 equ 0x59
LRAM_0x5A equ 0x5A
LRAM_0x5B equ 0x5B
LRAM_0x5C equ 0x5C
LRAM_0x5D equ 0x5D
LRAM_0x5E equ 0x5E
LRAM_0x5F equ 0x5F
LRAM_0x60 equ 0x60
LRAM_0x61 equ 0x61
LRAM_0x62 equ 0x62
LRAM_0x63 equ 0x63
LRAM_0x64 equ 0x64
LRAM_0x65 equ 0x65
LRAM_0x66 equ 0x66
LRAM_0x67 equ 0x67
LRAM_0x68 equ 0x68
LRAM_0x72 equ 0x72
LRAM_0x73 equ 0x73

; Program

    Org 0x0000

;   Reset-Vector
    GOTO LADR_0x00D3

    Org 0x0004

;   Interrupt-Vector
    MOVWF LRAM_0x72
    SWAPF STATUS,W
    MOVWF LRAM_0x73
    BCF STATUS,RP0       ; !!Bank Register-Bank(0/1)-Select
    CLRF LRAM_0x0E
    CLRF LRAM_0x0F
    CLRF LRAM_0x15
    CLRF LRAM_0x16
    BTFSC PORTB,3        ; !!Bank!! PORTB - TRISB - PORTB - TRISB
    GOTO LADR_0x002C
    BTFSC LRAM_0x46,0
    GOTO LADR_0x0022
    BCF LRAM_0x17,0
    NOP
    MOVF LRAM_0x0E,W
    ADDLW 0x04           ;   b'00000100'  d'004'
    MOVWF LRAM_0x15
    MOVF LRAM_0x32,W
    BSF LRAM_0x17,0
    ADDWF LRAM_0x15,F
LADR_0x0018
    BTFSC PORTB,3        ; !!Bank!! PORTB - TRISB - PORTB - TRISB
    GOTO LADR_0x0018
    MOVF LRAM_0x2F,W
    ADDWF LRAM_0x16,F
    MOVF LRAM_0x2E,W
    ADDWF LRAM_0x15,F
    MOVF STATUS,W
    ANDLW 0x01           ;   b'00000001'  d'001'
    ADDWF LRAM_0x16,F
    GOTO LADR_0x0048
LADR_0x0022
    MOVF LRAM_0x2F,W
    MOVWF LRAM_0x16
    MOVF LRAM_0x2E,W
    MOVWF LRAM_0x15
    BTFSS LRAM_0x48,4
    BCF LRAM_0x17,0
    BSF LRAM_0x47,1
    BTFSC LRAM_0x47,6
    BSF LRAM_0x48,5
    GOTO LADR_0x0048
LADR_0x002C
    BTFSC LRAM_0x46,1
    GOTO LADR_0x003F
    BSF LRAM_0x17,0
    MOVF LRAM_0x0E,W
    ADDLW 0x04           ;   b'00000100'  d'004'
    MOVWF LRAM_0x15
    MOVF LRAM_0x2E,W
    BCF LRAM_0x17,0
    ADDWF LRAM_0x15,F
LADR_0x0035
    BTFSS PORTB,3        ; !!Bank!! PORTB - TRISB - PORTB - TRISB
    GOTO LADR_0x0035
    MOVF LRAM_0x33,W
    ADDWF LRAM_0x16,F
    MOVF LRAM_0x32,W
    ADDWF LRAM_0x15,F
    MOVF STATUS,W
    ANDLW 0x01           ;   b'00000001'  d'001'
    ADDWF LRAM_0x16,F
    GOTO LADR_0x0048
LADR_0x003F
    MOVF LRAM_0x33,W
    MOVWF LRAM_0x16
    MOVF LRAM_0x32,W
    MOVWF LRAM_0x15
    BTFSS LRAM_0x48,5
    BSF LRAM_0x17,0
    BSF LRAM_0x47,0
    BTFSC LRAM_0x47,7
    BSF LRAM_0x48,4
LADR_0x0048
    BCF LRAM_0x0C,2
    SWAPF LRAM_0x73,W
    MOVWF STATUS
    SWAPF LRAM_0x72,F
    SWAPF LRAM_0x72,W
    RETFIE
LADR_0x004E
    ADDWF PCL,F          ; !!Program-Counter-Modification
    RETLW 0xC0           ;   b'11000000'  d'192'
    RETLW 0xF9           ;   b'11111001'  d'249'
    RETLW 0xA4           ;   b'10100100'  d'164'
    RETLW 0xB0           ;   b'10110000'  d'176'
    RETLW 0x99           ;   b'10011001'  d'153'
    RETLW 0x92           ;   b'10010010'  d'146'
    RETLW 0x82           ;   b'10000010'  d'130'
    RETLW 0xF8           ;   b'11111000'  d'248'
    RETLW 0x80           ;   b'10000000'  d'128'
    RETLW 0x90           ;   b'10010000'  d'144'
    RETLW 0x88           ;   b'10001000'  d'136'
    RETLW 0x83           ;   b'10000011'  d'131'
    RETLW 0xC6           ;   b'11000110'  d'198'
    RETLW 0xA1           ;   b'10100001'  d'161'
    RETLW 0x86           ;   b'10000110'  d'134'
    RETLW 0x8E           ;   b'10001110'  d'142'
    RETLW 0xBF           ;   b'10111111'  d'191'
    RETLW 0xFE           ;   b'11111110'  d'254'
    RETLW 0xF7           ;   b'11110111'  d'247'
    RETLW 0x91           ;   b'10010001'  d'145'
    RETLW 0xAB           ;   b'10101011'  d'171'
    RETLW 0xCE           ;   b'11001110'  d'206'
    RETLW 0xA3           ;   b'10100011'  d'163'
    RETLW 0xC1           ;   b'11000001'  d'193'
    RETLW 0xC7           ;   b'11000111'  d'199'
    RETLW 0x92           ;   b'10010010'  d'146'
    RETLW 0xAF           ;   b'10101111'  d'175'
    RETLW 0x89           ;   b'10001001'  d'137'
    RETLW 0xA7           ;   b'10100111'  d'167'
    RETLW 0x8C           ;   b'10001100'  d'140'
    RETLW 0xFF           ;   b'11111111'  d'255'
LADR_0x006E
    ADDWF PCL,F          ; !!Program-Counter-Modification
    RETLW 0x01           ;   b'00000001'  d'001'
    RETLW 0x02           ;   b'00000010'  d'002'
    RETLW 0x04           ;   b'00000100'  d'004'
    RETLW 0x10           ;   b'00010000'  d'016'
LADR_0x0073
    ADDWF PCL,F          ; !!Program-Counter-Modification
    RETLW 0x1B           ;   b'00011011'  d'027'
    RETLW 0x0E           ;   b'00001110'  d'014'
    RETLW 0x18           ;   b'00011000'  d'024'
    RETLW 0x00           ;   b'00000000'  d'000'
    RETLW 0x0F           ;   b'00001111'  d'015'
    RETLW 0x16           ;   b'00010110'  d'022'
    RETLW 0x19           ;   b'00011001'  d'025'
    RETLW 0x1C           ;   b'00011100'  d'028'
    RETLW 0x1D           ;   b'00011101'  d'029'
    RETLW 0x17           ;   b'00010111'  d'023'
    RETLW 0x18           ;   b'00011000'  d'024'
    RETLW 0x19           ;   b'00011001'  d'025'
    RETLW 0x1B           ;   b'00011011'  d'027'
    RETLW 0x0E           ;   b'00001110'  d'014'
    RETLW 0x1A           ;   b'00011010'  d'026'
    RETLW 0x0C           ;   b'00001100'  d'012'
    RETLW 0x1B           ;   b'00011011'  d'027'
    RETLW 0x12           ;   b'00010010'  d'018'
    RETLW 0x1B           ;   b'00011011'  d'027'
    RETLW 0x1C           ;   b'00011100'  d'028'
    RETLW 0x14           ;   b'00010100'  d'020'
    RETLW 0x12           ;   b'00010010'  d'018'
    RETLW 0x1E           ;   b'00011110'  d'030'
    RETLW 0x1E           ;   b'00011110'  d'030'
    RETLW 0x1E           ;   b'00011110'  d'030'
    RETLW 0x1E           ;   b'00011110'  d'030'
    RETLW 0x1E           ;   b'00011110'  d'030'
    RETLW 0x1E           ;   b'00011110'  d'030'
LADR_0x0090
    ADDWF PCL,F          ; !!Program-Counter-Modification
    GOTO LADR_0x03F3
    GOTO LADR_0x040E
    GOTO LADR_0x03F7
    GOTO LADR_0x03FF
    GOTO LADR_0x0403
    GOTO LADR_0x0422
    GOTO LADR_0x03FB
    GOTO LADR_0x0407
    GOTO LADR_0x041F
    GOTO LADR_0x042E
LADR_0x009B
    ADDWF PCL,F          ; !!Program-Counter-Modification
    RETLW 0x04           ;   b'00000100'  d'004'
    RETLW 0x02           ;   b'00000010'  d'002'
    RETLW 0x11           ;   b'00010001'  d'017'
    RETLW 0x05           ;   b'00000101'  d'005'
    RETLW 0x03           ;   b'00000011'  d'003'
LADR_0x00A1
    ADDWF PCL,F          ; !!Program-Counter-Modification
    GOTO LADR_0x0433
    GOTO LADR_0x0435
    GOTO LADR_0x0437
    GOTO LADR_0x043C
    GOTO LADR_0x043E
    GOTO LADR_0x0437
    GOTO LADR_0x0442
    GOTO LADR_0x043E
    GOTO LADR_0x0437
    GOTO LADR_0x0444
    GOTO LADR_0x0449
    GOTO LADR_0x043C
    GOTO LADR_0x043E
    GOTO LADR_0x0437
    GOTO LADR_0x0442
    GOTO LADR_0x043E
    GOTO LADR_0x0437
    GOTO LADR_0x044B
    GOTO LADR_0x0449
    GOTO LADR_0x044D
    GOTO LADR_0x043E
    GOTO LADR_0x0437
    GOTO LADR_0x044F
    GOTO LADR_0x0449
    GOTO LADR_0x044D
    GOTO LADR_0x043E
    GOTO LADR_0x0437
    GOTO LADR_0x0451
    GOTO LADR_0x0449
LADR_0x00BF
    ADDWF PCL,F          ; !!Program-Counter-Modification
    GOTO LADR_0x0487
    GOTO LADR_0x0487
    GOTO LADR_0x048F
    GOTO LADR_0x048F
LADR_0x00C4
    ADDWF PCL,F          ; !!Program-Counter-Modification
    GOTO LADR_0x0513
    GOTO LADR_0x04E9
    GOTO LADR_0x04C6
    GOTO LADR_0x04A3
LADR_0x00C9
    ADDWF PCL,F          ; !!Program-Counter-Modification
    GOTO LADR_0x054F
    GOTO LADR_0x055C
    GOTO LADR_0x0569
    GOTO LADR_0x0572
LADR_0x00CE
    ADDWF PCL,F          ; !!Program-Counter-Modification
    GOTO LADR_0x052E
    GOTO LADR_0x0536
    GOTO LADR_0x053E
    GOTO LADR_0x053F
LADR_0x00D3
    CLRF PORTA           ; !!Bank!! PORTA - TRISA - Unimplemented - Unimplemented
    CLRF PORTB           ; !!Bank!! PORTB - TRISB - PORTB - TRISB
    BSF STATUS,RP0       ; !!Bank Register-Bank(0/1)-Select
    MOVLW 0xE0           ;   b'11100000'  d'224'
    MOVWF PORTA          ; !!Bank!! PORTA - TRISA - Unimplemented - Unimplemented
    MOVLW 0x00           ;   b'00000000'  d'000'
    MOVWF PORTB          ; !!Bank!! PORTB - TRISB - PORTB - TRISB
    BCF STATUS,RP0       ; !!Bank Register-Bank(0/1)-Select
    CLRW
    BCF STATUS,RP0       ; !!Bank Register-Bank(0/1)-Select
    BCF STATUS,RP1       ; !!Bank Register-Bank(2/3)-Select
    MOVWF LRAM_0x0B
    MOVWF LRAM_0x0C
    BSF STATUS,RP0       ; !!Bank Register-Bank(0/1)-Select
    MOVWF LRAM_0x0C
    BCF STATUS,RP0       ; !!Bank Register-Bank(0/1)-Select
    MOVLW 0x07           ;   b'00000111'  d'007'
    MOVWF LRAM_0x1F
    CLRF LRAM_0x18
    CLRF LRAM_0x12
    CLRF LRAM_0x17
    BSF STATUS,RP0       ; !!Bank Register-Bank(0/1)-Select
    CLRF LRAM_0x1F
    BCF STATUS,RP0       ; !!Bank Register-Bank(0/1)-Select
    CLRF LRAM_0x10
    MOVLW 0x20           ;   b'00100000'  d'032'  " "
    MOVWF FSR
LADR_0x00EE
    CLRF INDF
    MOVF FSR,W
    INCF FSR,F
    XORLW 0x7F           ;   b'01111111'  d'127'  ""
    BTFSS STATUS,Z
    GOTO LADR_0x00EE
    MOVLW 0x01           ;   b'00000001'  d'001'
    MOVWF LRAM_0x10
    MOVLW 0x08           ;   b'00001000'  d'008'
    MOVWF LRAM_0x17
    BSF STATUS,RP0       ; !!Bank Register-Bank(0/1)-Select
    MOVLW 0x03           ;   b'00000011'  d'003'
    MOVWF TMR0           ; !!Bank!! TMR0 - OPTION_REG - TMR0 - OPTION_REG
    BCF STATUS,RP0       ; !!Bank Register-Bank(0/1)-Select
    MOVLW 0x4D           ;   b'01001101'  d'077'  "M"
    MOVWF LRAM_0x12
    BSF STATUS,RP0       ; !!Bank Register-Bank(0/1)-Select
    MOVLW 0x7C           ;   b'01111100'  d'124'  "|"
    MOVWF LRAM_0x12
    BCF LRAM_0x0C,1
    BCF STATUS,RP0       ; !!Bank Register-Bank(0/1)-Select
    CALL LADR_0x060F
    MOVLW 0x06           ;   b'00000110'  d'006'
    CALL LADR_0x03DD
    BSF LRAM_0x47,2
    BSF LRAM_0x47,5
    BSF LRAM_0x47,3
    BSF LRAM_0x0B,PEIE
    BSF LRAM_0x0B,GIE
LADR_0x010B
    NOP
    NOP
LADR_0x010D
    BTFSS LRAM_0x0C,1
    GOTO LADR_0x010D
    BCF LRAM_0x0C,1
    CALL LADR_0x0595
    NOP
    BTFSS LRAM_0x46,2
    GOTO LADR_0x01A3
    MOVLW 0xE8           ;   b'11101000'  d'232'
    ANDWF PORTB,F        ; !!Bank!! PORTB - TRISB - PORTB - TRISB
    MOVLW 0x1F           ;   b'00011111'  d'031'
    IORWF PORTA,F        ; !!Bank!! PORTA - TRISA - Unimplemented - Unimplemented
    MOVLW 0xE0           ;   b'11100000'  d'224'
    IORWF PORTB,F        ; !!Bank!! PORTB - TRISB - PORTB - TRISB
    BCF LRAM_0x46,2
    DECF LRAM_0x2A,W
    CALL LADR_0x006E
    BSF STATUS,RP0       ; !!Bank Register-Bank(0/1)-Select
    IORWF PORTB,F        ; !!Bank!! PORTB - TRISB - PORTB - TRISB
    BCF STATUS,RP0       ; !!Bank Register-Bank(0/1)-Select
    NOP
    NOP
    NOP
    ANDWF PORTB,W        ; !!Bank!! PORTB - TRISB - PORTB - TRISB
    BTFSS STATUS,Z
    GOTO LADR_0x013A
    MOVF LRAM_0x2A,W
    SUBWF LRAM_0x60,W
    BTFSS STATUS,Z
    GOTO LADR_0x013F
    MOVLW 0x7D           ;   b'01111101'  d'125'  "}"
    SUBWF LRAM_0x5F,W
    BTFSC STATUS,C
    GOTO LADR_0x0138
    BCF LRAM_0x46,5
    MOVLW 0x06           ;   b'00000110'  d'006'
    SUBWF LRAM_0x5F,W
    BTFSS STATUS,Z
    GOTO LADR_0x0136
    BSF LRAM_0x46,4
    MOVF LRAM_0x2A,W
    MOVWF LRAM_0x60
LADR_0x0136
    INCF LRAM_0x5F,F
    GOTO LADR_0x0145
LADR_0x0138
    BSF LRAM_0x46,5
    GOTO LADR_0x0145
LADR_0x013A
    MOVF LRAM_0x2A,W
    SUBWF LRAM_0x60,W
    BTFSS STATUS,Z
    GOTO LADR_0x0148
    GOTO LADR_0x0141
LADR_0x013F
    MOVF LRAM_0x2A,W
    MOVWF LRAM_0x60
LADR_0x0141
    CLRF LRAM_0x5F
    BCF LRAM_0x46,4
    BCF LRAM_0x46,5
    GOTO LADR_0x0148
LADR_0x0145
    MOVLW 0x28           ;   b'00101000'  d'040'  "("
    MOVWF LRAM_0x61
    BCF LRAM_0x46,6
LADR_0x0148
    MOVLW 0x00           ;   b'00000000'  d'000'
    BSF STATUS,RP0       ; !!Bank Register-Bank(0/1)-Select
    MOVWF PORTB          ; !!Bank!! PORTB - TRISB - PORTB - TRISB
    BCF STATUS,RP0       ; !!Bank Register-Bank(0/1)-Select
    BTFSS LRAM_0x47,2
    GOTO LADR_0x0150
    MOVF LRAM_0x66,W
    CALL LADR_0x00A1
LADR_0x0150
    DECFSZ LRAM_0x2B,F
    GOTO LADR_0x016C
    MOVLW 0x05           ;   b'00000101'  d'005'
    MOVWF LRAM_0x2B
    CALL LADR_0x047A
    CALL LADR_0x03EE
    MOVF LRAM_0x67,F
    BTFSC STATUS,Z
    GOTO LADR_0x015A
    DECF LRAM_0x67,F
LADR_0x015A
    DECFSZ LRAM_0x2C,F
    GOTO LADR_0x015F
    MOVLW 0x0A           ;   b'00001010'  d'010'
    MOVWF LRAM_0x2C
    NOP
LADR_0x015F
    DECFSZ LRAM_0x2D,F
    GOTO LADR_0x016C
    MOVLW 0x19           ;   b'00011001'  d'025'
    MOVWF LRAM_0x2D
    MOVLW 0x08           ;   b'00001000'  d'008'
    XORWF LRAM_0x46,F
    MOVF LRAM_0x61,W
    BTFSC STATUS,Z
    GOTO LADR_0x016B
    DECFSZ LRAM_0x61,F
    GOTO LADR_0x016B
    BSF LRAM_0x46,6
LADR_0x016B
    NOP
LADR_0x016C
    NOP
    BTFSS LRAM_0x47,5
    GOTO LADR_0x010B
    BCF LRAM_0x47,5
    BTFSS LRAM_0x47,3
    GOTO LADR_0x017C
    BCF LRAM_0x47,3
    CALL LADR_0x05E9
    MOVF LRAM_0x21,W
    IORWF LRAM_0x22,W
    IORWF LRAM_0x23,W
    IORWF LRAM_0x24,W
    BTFSC STATUS,Z
    GOTO LADR_0x010B
    CALL LADR_0x02E3
    GOTO LADR_0x0187
LADR_0x017C
    BTFSS LRAM_0x47,4
    GOTO LADR_0x010B
    BCF LRAM_0x47,4
    CALL LADR_0x05E9
    MOVF LRAM_0x21,W
    IORWF LRAM_0x22,W
    IORWF LRAM_0x23,W
    IORWF LRAM_0x24,W
    BTFSC STATUS,Z
    GOTO LADR_0x010B
    CALL LADR_0x030C
LADR_0x0187
    MOVF LRAM_0x3A,W
    MOVWF LRAM_0x2E
    MOVF LRAM_0x3B,W
    MOVWF LRAM_0x2F
    MOVF LRAM_0x3C,W
    MOVWF LRAM_0x30
    MOVF LRAM_0x3D,W
    MOVWF LRAM_0x31
    MOVF LRAM_0x3E,W
    MOVWF LRAM_0x32
    MOVF LRAM_0x3F,W
    MOVWF LRAM_0x33
    MOVF LRAM_0x40,W
    MOVWF LRAM_0x34
    MOVF LRAM_0x41,W
    MOVWF LRAM_0x35
    CALL LADR_0x05F1
    MOVLW 0x09           ;   b'00001001'  d'009'
    MOVWF LRAM_0x17
    CLRF LRAM_0x0F
    CLRF LRAM_0x0E
    MOVLW 0x01           ;   b'00000001'  d'001'
    MOVWF LRAM_0x16
    BCF LRAM_0x0C,2
    BSF STATUS,RP0       ; !!Bank Register-Bank(0/1)-Select
    BSF LRAM_0x0C,2
    BCF STATUS,RP0       ; !!Bank Register-Bank(0/1)-Select
    GOTO LADR_0x010B
LADR_0x01A3
    DECFSZ LRAM_0x2A,F
    GOTO LADR_0x01A7
    MOVLW 0x04           ;   b'00000100'  d'004'
    MOVWF LRAM_0x2A
LADR_0x01A7
    MOVLW 0x58           ;   b'01011000'  d'088'  "X"
    MOVWF FSR
    DECF LRAM_0x2A,W
    ADDWF FSR,F
    CALL LADR_0x006E
    MOVWF LRAM_0x5C
    MOVF LRAM_0x5E,W
    ANDWF LRAM_0x5C,W
    BTFSC STATUS,Z
    GOTO LADR_0x01B3
    BTFSS LRAM_0x46,3
    GOTO LADR_0x01BA
LADR_0x01B3
    MOVLW 0xE0           ;   b'11100000'  d'224'
    IORWF INDF,W
    ANDWF PORTA,F        ; !!Bank!! PORTA - TRISA - Unimplemented - Unimplemented
    MOVLW 0x08           ;   b'00001000'  d'008'
    IORWF INDF,W
    ANDWF PORTB,F        ; !!Bank!! PORTB - TRISB - PORTB - TRISB
    ANDWF PORTB,F        ; !!Bank!! PORTB - TRISB - PORTB - TRISB
LADR_0x01BA
    MOVF LRAM_0x5C,W
    ANDWF LRAM_0x5D,W
    BTFSS STATUS,Z
    BCF PORTB,7          ; !!Bank!! PORTB - TRISB - PORTB - TRISB
    MOVF LRAM_0x5C,W
    IORWF PORTB,F        ; !!Bank!! PORTB - TRISB - PORTB - TRISB
    BSF LRAM_0x46,2
    GOTO LADR_0x010B
LADR_0x01C2
    CLRF LRAM_0x42
    CLRF LRAM_0x43
    MOVF LRAM_0x24,W
    MOVWF LRAM_0x42
    CALL LADR_0x01E1
    MOVF LRAM_0x23,W
    ADDWF LRAM_0x42,F
    MOVF STATUS,W
    ANDLW 0x01           ;   b'00000001'  d'001'
    ADDWF LRAM_0x43,F
    CALL LADR_0x01E1
    MOVF LRAM_0x22,W
    ADDWF LRAM_0x42,F
    MOVF STATUS,W
    ANDLW 0x01           ;   b'00000001'  d'001'
    ADDWF LRAM_0x43,F
    CALL LADR_0x01E1
    MOVF LRAM_0x21,W
    ADDWF LRAM_0x42,F
    MOVF STATUS,W
    ANDLW 0x01           ;   b'00000001'  d'001'
    ADDWF LRAM_0x43,F
    RETURN
    MOVWF LRAM_0x44
    BCF STATUS,C
    RLF LRAM_0x44,F
    RLF LRAM_0x44,F
    RLF LRAM_0x44,F
    ADDWF LRAM_0x44,F
    ADDWF LRAM_0x44,W
    RETURN
LADR_0x01E1
    MOVF LRAM_0x42,W
    MOVWF LRAM_0x44
    MOVF LRAM_0x43,W
    MOVWF LRAM_0x45
    BCF STATUS,C
    RLF LRAM_0x42,F
    RLF LRAM_0x43,F
    RLF LRAM_0x42,F
    RLF LRAM_0x43,F
    RLF LRAM_0x42,F
    RLF LRAM_0x43,F
    MOVF LRAM_0x45,W
    ADDWF LRAM_0x43,F
    MOVF LRAM_0x44,W
    ADDWF LRAM_0x42,F
    MOVF STATUS,W
    ANDLW 0x01           ;   b'00000001'  d'001'
    ADDWF LRAM_0x43,F
    MOVF LRAM_0x45,W
    ADDWF LRAM_0x43,F
    MOVF LRAM_0x44,W
    ADDWF LRAM_0x42,F
    MOVF STATUS,W
    ANDLW 0x01           ;   b'00000001'  d'001'
    ADDWF LRAM_0x43,F
    RETURN
LADR_0x01FB
    BCF LRAM_0x55,0
    MOVF LRAM_0x4D,W
    SUBWF LRAM_0x49,W
    MOVF STATUS,W
    ANDLW 0x01           ;   b'00000001'  d'001'
    XORLW 0x01           ;   b'00000001'  d'001'
    SUBWF LRAM_0x4A,W
    MOVWF LRAM_0x57
    MOVF STATUS,W
    ANDLW 0x01           ;   b'00000001'  d'001'
    XORLW 0x01           ;   b'00000001'  d'001'
    IORWF LRAM_0x55,F
    MOVF LRAM_0x4E,W
    SUBWF LRAM_0x57,W
    MOVF STATUS,W
    ANDLW 0x01           ;   b'00000001'  d'001'
    XORLW 0x01           ;   b'00000001'  d'001'
    IORWF LRAM_0x55,W
    CLRF LRAM_0x55
    SUBWF LRAM_0x4B,W
    MOVWF LRAM_0x57
    MOVF STATUS,W
    ANDLW 0x01           ;   b'00000001'  d'001'
    XORLW 0x01           ;   b'00000001'  d'001'
    IORWF LRAM_0x55,F
    MOVF LRAM_0x4F,W
    SUBWF LRAM_0x57,W
    MOVF STATUS,W
    ANDLW 0x01           ;   b'00000001'  d'001'
    XORLW 0x01           ;   b'00000001'  d'001'
    IORWF LRAM_0x55,W
    CLRF LRAM_0x55
    SUBWF LRAM_0x4C,W
    MOVWF LRAM_0x57
    MOVF STATUS,W
    ANDLW 0x01           ;   b'00000001'  d'001'
    XORLW 0x01           ;   b'00000001'  d'001'
    IORWF LRAM_0x55,F
    MOVF LRAM_0x50,W
    SUBWF LRAM_0x57,W
    MOVF STATUS,W
    ANDLW 0x01           ;   b'00000001'  d'001'
    XORLW 0x01           ;   b'00000001'  d'001'
    IORWF LRAM_0x55,F
    MOVF LRAM_0x55,W
    RETURN
LADR_0x0229
    BCF LRAM_0x55,0
    MOVF LRAM_0x4D,W
    SUBWF LRAM_0x49,F
    MOVF STATUS,W
    ANDLW 0x01           ;   b'00000001'  d'001'
    XORLW 0x01           ;   b'00000001'  d'001'
    SUBWF LRAM_0x4A,F
    MOVF STATUS,W
    ANDLW 0x01           ;   b'00000001'  d'001'
    XORLW 0x01           ;   b'00000001'  d'001'
    IORWF LRAM_0x55,F
    MOVF LRAM_0x4E,W
    SUBWF LRAM_0x4A,F
    MOVF STATUS,W
    ANDLW 0x01           ;   b'00000001'  d'001'
    XORLW 0x01           ;   b'00000001'  d'001'
    IORWF LRAM_0x55,W
    CLRF LRAM_0x55
    SUBWF LRAM_0x4B,F
    MOVF STATUS,W
    ANDLW 0x01           ;   b'00000001'  d'001'
    XORLW 0x01           ;   b'00000001'  d'001'
    IORWF LRAM_0x55,F
    MOVF LRAM_0x4F,W
    SUBWF LRAM_0x4B,F
    MOVF STATUS,W
    ANDLW 0x01           ;   b'00000001'  d'001'
    XORLW 0x01           ;   b'00000001'  d'001'
    IORWF LRAM_0x55,W
    CLRF LRAM_0x55
    SUBWF LRAM_0x4C,F
    MOVF STATUS,W
    ANDLW 0x01           ;   b'00000001'  d'001'
    XORLW 0x01           ;   b'00000001'  d'001'
    IORWF LRAM_0x55,F
    MOVF LRAM_0x50,W
    SUBWF LRAM_0x4C,F
    MOVF STATUS,W
    ANDLW 0x01           ;   b'00000001'  d'001'
    XORLW 0x01           ;   b'00000001'  d'001'
    IORWF LRAM_0x55,F
    MOVF LRAM_0x55,W
    RETURN
LADR_0x0254
    CLRF LRAM_0x51
    CLRF LRAM_0x52
    CLRF LRAM_0x53
    CLRF LRAM_0x54
    MOVF LRAM_0x4D,W
    IORWF LRAM_0x4E,W
    IORWF LRAM_0x4F,W
    IORWF LRAM_0x50,W
    BTFSC STATUS,Z
    RETURN
    CLRF LRAM_0x55
    CLRF LRAM_0x56
LADR_0x0260
    INCF LRAM_0x56,F
    BCF STATUS,C
    RLF LRAM_0x4D,F
    RLF LRAM_0x4E,F
    RLF LRAM_0x4F,F
    RLF LRAM_0x50,F
    BTFSS STATUS,C
    GOTO LADR_0x0260
    GOTO LADR_0x026A
LADR_0x0269
    BCF STATUS,C
LADR_0x026A
    RRF LRAM_0x50,F
    RRF LRAM_0x4F,F
    RRF LRAM_0x4E,F
    RRF LRAM_0x4D,F
    CALL LADR_0x01FB
    BTFSS LRAM_0x55,0
    GOTO LADR_0x0273
    BCF STATUS,C
    GOTO LADR_0x0275
LADR_0x0273
    CALL LADR_0x0229
    BSF STATUS,C
LADR_0x0275
    RLF LRAM_0x51,F
    RLF LRAM_0x52,F
    RLF LRAM_0x53,F
    RLF LRAM_0x54,F
    DECFSZ LRAM_0x56,F
    GOTO LADR_0x0269
    RETURN
LADR_0x027C
    CLRF LRAM_0x55
    MOVF LRAM_0x49,W
    ADDWF LRAM_0x4D,W
    MOVWF LRAM_0x51
    MOVF STATUS,W
    ANDLW 0x01           ;   b'00000001'  d'001'
    ADDWF LRAM_0x4A,W
    MOVWF LRAM_0x52
    MOVF STATUS,W
    ANDLW 0x01           ;   b'00000001'  d'001'
    IORWF LRAM_0x55,F
    MOVF LRAM_0x4E,W
    ADDWF LRAM_0x52,F
    MOVF STATUS,W
    ANDLW 0x01           ;   b'00000001'  d'001'
    IORWF LRAM_0x55,W
    CLRF LRAM_0x55
    ADDWF LRAM_0x4B,W
    MOVWF LRAM_0x53
    MOVF STATUS,W
    ANDLW 0x01           ;   b'00000001'  d'001'
    IORWF LRAM_0x55,F
    MOVF LRAM_0x4F,W
    ADDWF LRAM_0x53,F
    MOVF STATUS,W
    ANDLW 0x01           ;   b'00000001'  d'001'
    IORWF LRAM_0x55,W
    CLRF LRAM_0x55
    ADDWF LRAM_0x4C,W
    MOVWF LRAM_0x54
    MOVF STATUS,W
    ANDLW 0x01           ;   b'00000001'  d'001'
    IORWF LRAM_0x55,F
    MOVF LRAM_0x50,W
    ADDWF LRAM_0x54,F
    MOVF STATUS,W
    ANDLW 0x01           ;   b'00000001'  d'001'
    IORWF LRAM_0x55,F
    MOVF LRAM_0x51,W
    MOVWF LRAM_0x4D
    MOVF LRAM_0x52,W
    MOVWF LRAM_0x4E
    MOVF LRAM_0x53,W
    MOVWF LRAM_0x4F
    MOVF LRAM_0x54,W
    MOVWF LRAM_0x50
    MOVF LRAM_0x55,W
    RETURN
LADR_0x02AC
    CLRF LRAM_0x51
    CLRF LRAM_0x52
    CLRF LRAM_0x53
    CLRF LRAM_0x54
    MOVF LRAM_0x4D,W
    MOVWF LRAM_0x56
    MOVLW 0x08           ;   b'00001000'  d'008'
    MOVWF LRAM_0x57
LADR_0x02B4
    RRF LRAM_0x56,F
    BTFSS STATUS,C
    GOTO LADR_0x02D9
    CLRF LRAM_0x55
    MOVF LRAM_0x49,W
    ADDWF LRAM_0x51,F
    MOVF STATUS,W
    ANDLW 0x01           ;   b'00000001'  d'001'
    ADDWF LRAM_0x52,F
    MOVF STATUS,W
    ANDLW 0x01           ;   b'00000001'  d'001'
    IORWF LRAM_0x55,F
    MOVF LRAM_0x4A,W
    ADDWF LRAM_0x52,F
    MOVF STATUS,W
    ANDLW 0x01           ;   b'00000001'  d'001'
    IORWF LRAM_0x55,W
    CLRF LRAM_0x55
    ADDWF LRAM_0x53,F
    MOVF STATUS,W
    ANDLW 0x01           ;   b'00000001'  d'001'
    IORWF LRAM_0x55,F
    MOVF LRAM_0x4B,W
    ADDWF LRAM_0x53,F
    MOVF STATUS,W
    ANDLW 0x01           ;   b'00000001'  d'001'
    IORWF LRAM_0x55,W
    CLRF LRAM_0x55
    ADDWF LRAM_0x54,F
    MOVF STATUS,W
    ANDLW 0x01           ;   b'00000001'  d'001'
    IORWF LRAM_0x55,F
    MOVF LRAM_0x4C,W
    ADDWF LRAM_0x54,F
    MOVF STATUS,W
    ANDLW 0x01           ;   b'00000001'  d'001'
    IORWF LRAM_0x55,F
LADR_0x02D9
    BCF STATUS,C
    RLF LRAM_0x49,F
    RLF LRAM_0x4A,F
    RLF LRAM_0x4B,F
    RLF LRAM_0x4C,F
    DECFSZ LRAM_0x57,F
    GOTO LADR_0x02B4
    MOVF LRAM_0x56,W
    MOVWF LRAM_0x4D
    RETURN
LADR_0x02E3
    CALL LADR_0x01C2
    MOVF LRAM_0x42,W
    MOVWF LRAM_0x4D
    MOVWF LRAM_0x49
    MOVF LRAM_0x43,W
    MOVWF LRAM_0x4E
    MOVWF LRAM_0x4A
    CLRF LRAM_0x4F
    CLRF LRAM_0x50
    CLRF LRAM_0x4B
    CLRF LRAM_0x4C
    MOVF LRAM_0x25,W
    BTFSC STATUS,Z
    GOTO LADR_0x0301
    MOVWF LRAM_0x44
LADR_0x02F2
    MOVLW 0x03           ;   b'00000011'  d'003'
    MOVWF LRAM_0x45
LADR_0x02F4
    BCF STATUS,C
    RLF LRAM_0x4D,F
    RLF LRAM_0x4E,F
    RLF LRAM_0x4F,F
    RLF LRAM_0x50,F
    DECFSZ LRAM_0x45,F
    GOTO LADR_0x02F4
    CALL LADR_0x027C
    CALL LADR_0x027C
    MOVLW 0x4D           ;   b'01001101'  d'077'  "M"
    CALL LADR_0x0453
    DECFSZ LRAM_0x44,F
    GOTO LADR_0x02F2
LADR_0x0301
    MOVLW 0x00           ;   b'00000000'  d'000'
    MOVWF LRAM_0x49
    MOVLW 0x65           ;   b'01100101'  d'101'  "e"
    MOVWF LRAM_0x4A
    MOVLW 0xCD           ;   b'11001101'  d'205'
    MOVWF LRAM_0x4B
    MOVLW 0x1D           ;   b'00011101'  d'029'
    MOVWF LRAM_0x4C
    CALL LADR_0x0254
    MOVLW 0x36           ;   b'00110110'  d'054'  "6"
    CALL LADR_0x0460
LADR_0x030C
    BCF LRAM_0x48,4
    BCF LRAM_0x48,5
    MOVF LRAM_0x39,W
    BTFSC STATUS,Z
    GOTO LADR_0x0322
    MOVLW 0x36           ;   b'00110110'  d'054'  "6"
    CALL LADR_0x0453
    MOVLW 0x64           ;   b'01100100'  d'100'  "d"
    MOVWF LRAM_0x4D
    CLRF LRAM_0x4E
    CLRF LRAM_0x4F
    CLRF LRAM_0x50
    CALL LADR_0x0254
    MOVLW 0x51           ;   b'01010001'  d'081'  "Q"
    CALL LADR_0x0453
    MOVF LRAM_0x26,W
    MOVWF LRAM_0x4D
    CLRF LRAM_0x4E
    CLRF LRAM_0x4F
    CLRF LRAM_0x50
    CALL LADR_0x02AC
    GOTO LADR_0x0332
LADR_0x0322
    MOVLW 0x36           ;   b'00110110'  d'054'  "6"
    CALL LADR_0x0453
    MOVF LRAM_0x26,W
    MOVWF LRAM_0x4D
    CLRF LRAM_0x4E
    CLRF LRAM_0x4F
    CLRF LRAM_0x50
    CALL LADR_0x02AC
    MOVLW 0x51           ;   b'01010001'  d'081'  "Q"
    CALL LADR_0x0453
    MOVLW 0x64           ;   b'01100100'  d'100'  "d"
    MOVWF LRAM_0x4D
    CLRF LRAM_0x4E
    CLRF LRAM_0x4F
    CLRF LRAM_0x50
    CALL LADR_0x0254
LADR_0x0332
    MOVLW 0x3E           ;   b'00111110'  d'062'  ">"
    CALL LADR_0x0460
    MOVLW 0x4D           ;   b'01001101'  d'077'  "M"
    CALL LADR_0x0460
    MOVLW 0x36           ;   b'00110110'  d'054'  "6"
    CALL LADR_0x0453
    CALL LADR_0x0229
    MOVLW 0x3A           ;   b'00111010'  d'058'  ":"
    CALL LADR_0x046D
    MOVF LRAM_0x3D,W
    IORWF LRAM_0x3C,W
    IORWF LRAM_0x3B,W
    BTFSS STATUS,Z
    GOTO LADR_0x0347
    MOVLW 0x28           ;   b'00101000'  d'040'  "("
    SUBWF LRAM_0x3A,W
    BTFSC STATUS,C
    GOTO LADR_0x0347
    BCF LRAM_0x46,1
    BSF LRAM_0x46,0
    GOTO LADR_0x0355
LADR_0x0347
    BSF LRAM_0x46,1
    MOVF LRAM_0x41,W
    IORWF LRAM_0x40,W
    IORWF LRAM_0x3F,W
    BTFSS STATUS,Z
    GOTO LADR_0x0354
    MOVLW 0x28           ;   b'00101000'  d'040'  "("
    SUBWF LRAM_0x3E,W
    BTFSC STATUS,C
    GOTO LADR_0x0354
    BCF LRAM_0x46,0
    BSF LRAM_0x46,1
    GOTO LADR_0x0355
LADR_0x0354
    BSF LRAM_0x46,0
LADR_0x0355
    BCF LRAM_0x48,3
    BCF LRAM_0x48,2
    BCF LRAM_0x48,1
    BCF LRAM_0x48,0
    BCF LRAM_0x47,6
    BCF LRAM_0x47,7
    BCF LRAM_0x48,5
    BCF LRAM_0x48,4
    MOVF LRAM_0x41,W
    IORWF LRAM_0x40,W
    BTFSS STATUS,Z
    GOTO LADR_0x0363
    BCF LRAM_0x47,6
    GOTO LADR_0x0377
LADR_0x0363
    BSF LRAM_0x47,6
    BSF LRAM_0x48,5
    MOVLW 0x50           ;   b'01010000'  d'080'  "P"
    SUBWF LRAM_0x3F,W
    BTFSS STATUS,C
    GOTO LADR_0x036B
    BCF LRAM_0x48,0
    BCF LRAM_0x48,1
LADR_0x036B
    MOVLW 0x80           ;   b'10000000'  d'128'
    SUBWF LRAM_0x3F,F
    MOVF STATUS,W
    ANDLW 0x01           ;   b'00000001'  d'001'
    XORLW 0x01           ;   b'00000001'  d'001'
    SUBWF LRAM_0x40,F
    MOVF STATUS,W
    ANDLW 0x01           ;   b'00000001'  d'001'
    XORLW 0x01           ;   b'00000001'  d'001'
    SUBWF LRAM_0x41,F
    BSF LRAM_0x48,2
    BSF LRAM_0x48,3
LADR_0x0377
    MOVF LRAM_0x3D,W
    IORWF LRAM_0x3C,W
    BTFSC STATUS,Z
    GOTO LADR_0x0390
    BSF LRAM_0x47,7
    BSF LRAM_0x48,4
    MOVLW 0x50           ;   b'01010000'  d'080'  "P"
    SUBWF LRAM_0x3B,W
    BTFSS STATUS,C
    GOTO LADR_0x0384
    BCF LRAM_0x48,2
    BCF LRAM_0x48,3
    GOTO LADR_0x0390
LADR_0x0384
    MOVLW 0x80           ;   b'10000000'  d'128'
    SUBWF LRAM_0x3B,F
    MOVF STATUS,W
    ANDLW 0x01           ;   b'00000001'  d'001'
    XORLW 0x01           ;   b'00000001'  d'001'
    SUBWF LRAM_0x3C,F
    MOVF STATUS,W
    ANDLW 0x01           ;   b'00000001'  d'001'
    XORLW 0x01           ;   b'00000001'  d'001'
    SUBWF LRAM_0x3D,F
    BSF LRAM_0x48,0
    BSF LRAM_0x48,1
LADR_0x0390
    MOVLW 0x3A           ;   b'00111010'  d'058'  ":"
    CALL LADR_0x0453
    BTFSS LRAM_0x46,1
    GOTO LADR_0x03A0
    BTFSS LRAM_0x46,0
    GOTO LADR_0x0398
    MOVLW 0x08           ;   b'00001000'  d'008'
    GOTO LADR_0x0399
LADR_0x0398
    MOVLW 0x15           ;   b'00010101'  d'021'
LADR_0x0399
    MOVWF LRAM_0x4D
    CLRF LRAM_0x4E
    CLRF LRAM_0x4F
    CLRF LRAM_0x50
    CALL LADR_0x0229
    MOVLW 0x3A           ;   b'00111010'  d'058'  ":"
    CALL LADR_0x046D
LADR_0x03A0
    NOP
    MOVLW 0x3E           ;   b'00111110'  d'062'  ">"
    CALL LADR_0x0453
    BTFSS LRAM_0x46,0
    RETURN
    BTFSS LRAM_0x46,1
    GOTO LADR_0x03A9
    MOVLW 0x08           ;   b'00001000'  d'008'
    GOTO LADR_0x03AA
LADR_0x03A9
    MOVLW 0x15           ;   b'00010101'  d'021'
LADR_0x03AA
    MOVWF LRAM_0x4D
    CLRF LRAM_0x4E
    CLRF LRAM_0x4F
    CLRF LRAM_0x50
    CALL LADR_0x0229
    MOVLW 0x3E           ;   b'00111110'  d'062'  ">"
    CALL LADR_0x046D
    RETURN
LADR_0x03B2
    MOVWF LRAM_0x65
    CLRF LRAM_0x64
    MOVLW 0x0A           ;   b'00001010'  d'010'
    BCF STATUS,C
LADR_0x03B6
    SUBWF LRAM_0x65,F
    BTFSS STATUS,C
    GOTO LADR_0x03BB
    INCF LRAM_0x64,F
    GOTO LADR_0x03B6
LADR_0x03BB
    ADDWF LRAM_0x65,F
    RETURN
LADR_0x03BD
    INCF FSR,F
    MOVF INDF,W
    MOVWF LRAM_0x65
    BCF STATUS,C
    RLF LRAM_0x65,F
    RLF LRAM_0x65,F
    RLF LRAM_0x65,F
    ADDWF LRAM_0x65,F
    ADDWF LRAM_0x65,F
    DECF FSR,F
    MOVF INDF,W
    ADDWF LRAM_0x65,F
    MOVF LRAM_0x65,W
    RETURN
LADR_0x03CB
    SUBWF LRAM_0x65,W
    BTFSC STATUS,C
    GOTO LADR_0x03D0
    INCF LRAM_0x65,F
    GOTO LADR_0x03D1
LADR_0x03D0
    CLRF LRAM_0x65
LADR_0x03D1
    MOVF LRAM_0x65,W
    RETURN
LADR_0x03D3
    MOVWF LRAM_0x64
    MOVF LRAM_0x65,W
    BTFSC STATUS,Z
    GOTO LADR_0x03D9
    DECF LRAM_0x65,F
    GOTO LADR_0x03DB
LADR_0x03D9
    MOVF LRAM_0x64,W
    MOVWF LRAM_0x65
LADR_0x03DB
    MOVF LRAM_0x65,W
    RETURN
LADR_0x03DD
    MOVWF LRAM_0x44
    BCF STATUS,C
    RLF LRAM_0x44,F
    RLF LRAM_0x44,F
    MOVLW 0x5B           ;   b'01011011'  d'091'  "["
    MOVWF FSR
    MOVLW 0x04           ;   b'00000100'  d'004'
    MOVWF LRAM_0x45
LADR_0x03E5
    MOVF LRAM_0x44,W
    CALL LADR_0x0073
    CALL LADR_0x004E
    MOVWF INDF
    DECF FSR,F
    INCF LRAM_0x44,F
    DECFSZ LRAM_0x45,F
    GOTO LADR_0x03E5
    RETURN
LADR_0x03EE
    BTFSS LRAM_0x46,7
    RETURN
    BCF LRAM_0x46,7
    MOVF LRAM_0x62,W
    GOTO LADR_0x0090
LADR_0x03F3
    CLRF LRAM_0x5E
    CLRF LRAM_0x5D
    MOVLW 0x00           ;   b'00000000'  d'000'
    GOTO LADR_0x03DD
LADR_0x03F7
    CLRF LRAM_0x5E
    CLRF LRAM_0x5D
    MOVLW 0x01           ;   b'00000001'  d'001'
    GOTO LADR_0x03DD
LADR_0x03FB
    CLRF LRAM_0x5E
    CLRF LRAM_0x5D
    MOVLW 0x02           ;   b'00000010'  d'002'
    GOTO LADR_0x03DD
LADR_0x03FF
    CLRF LRAM_0x5E
    CLRF LRAM_0x5D
    MOVLW 0x03           ;   b'00000011'  d'003'
    GOTO LADR_0x03DD
LADR_0x0403
    CLRF LRAM_0x5E
    CLRF LRAM_0x5D
    MOVLW 0x04           ;   b'00000100'  d'004'
    GOTO LADR_0x03DD
LADR_0x0407
    MOVF LRAM_0x63,W
    CALL LADR_0x006E
    MOVWF LRAM_0x5E
    INCF LRAM_0x63,W
    CALL LADR_0x006E
    IORWF LRAM_0x5E,F
    GOTO LADR_0x040F
LADR_0x040E
    CLRF LRAM_0x5E
LADR_0x040F
    MOVF LRAM_0x21,W
    CALL LADR_0x004E
    MOVWF LRAM_0x58
    MOVF LRAM_0x22,W
    CALL LADR_0x004E
    MOVWF LRAM_0x59
    MOVF LRAM_0x23,W
    CALL LADR_0x004E
    MOVWF LRAM_0x5A
    MOVF LRAM_0x24,W
    CALL LADR_0x004E
    MOVWF LRAM_0x5B
    MOVF LRAM_0x25,W
    CALL LADR_0x009B
    MOVWF LRAM_0x5D
    RETURN
LADR_0x041F
    MOVLW 0x03           ;   b'00000011'  d'003'
    MOVWF LRAM_0x5E
    GOTO LADR_0x0423
LADR_0x0422
    CLRF LRAM_0x5E
LADR_0x0423
    MOVLW 0x05           ;   b'00000101'  d'005'
    CALL LADR_0x03DD
    MOVF LRAM_0x26,W
    CALL LADR_0x03B2
    MOVF LRAM_0x65,W
    CALL LADR_0x004E
    MOVWF LRAM_0x58
    MOVF LRAM_0x64,W
    CALL LADR_0x004E
    MOVWF LRAM_0x59
    RETURN
LADR_0x042E
    MOVLW 0x02           ;   b'00000010'  d'002'
    SUBWF LRAM_0x25,W
    BTFSS STATUS,C
    GOTO LADR_0x03FF
    GOTO LADR_0x0403
LADR_0x0433
    MOVLW 0x00           ;   b'00000000'  d'000'
    GOTO LADR_0x0445
LADR_0x0435
    MOVLW 0x64           ;   b'01100100'  d'100'  "d"
    GOTO LADR_0x043F
LADR_0x0437
    MOVF LRAM_0x67,F
    BTFSS STATUS,Z
    RETURN
    INCF LRAM_0x66,F
    RETURN
LADR_0x043C
    MOVLW 0x02           ;   b'00000010'  d'002'
    GOTO LADR_0x0445
LADR_0x043E
    MOVLW 0x32           ;   b'00110010'  d'050'  "2"
LADR_0x043F
    MOVWF LRAM_0x67
    INCF LRAM_0x66,F
    RETURN
LADR_0x0442
    MOVLW 0x09           ;   b'00001001'  d'009'
    GOTO LADR_0x0445
LADR_0x0444
    MOVLW 0x01           ;   b'00000001'  d'001'
LADR_0x0445
    MOVWF LRAM_0x62
    BSF LRAM_0x46,7
    INCF LRAM_0x66,F
    RETURN
LADR_0x0449
    BCF LRAM_0x47,2
    RETURN
LADR_0x044B
    MOVLW 0x07           ;   b'00000111'  d'007'
    GOTO LADR_0x0445
LADR_0x044D
    MOVLW 0x06           ;   b'00000110'  d'006'
    GOTO LADR_0x0445
LADR_0x044F
    MOVLW 0x08           ;   b'00001000'  d'008'
    GOTO LADR_0x0445
LADR_0x0451
    MOVLW 0x05           ;   b'00000101'  d'005'
    GOTO LADR_0x0445
LADR_0x0453
    MOVWF FSR
    MOVF INDF,W
    MOVWF LRAM_0x49
    INCF FSR,F
    MOVF INDF,W
    MOVWF LRAM_0x4A
    INCF FSR,F
    MOVF INDF,W
    MOVWF LRAM_0x4B
    INCF FSR,F
    MOVF INDF,W
    MOVWF LRAM_0x4C
    RETURN
LADR_0x0460
    MOVWF FSR
    MOVF LRAM_0x51,W
    MOVWF INDF
    INCF FSR,F
    MOVF LRAM_0x52,W
    MOVWF INDF
    INCF FSR,F
    MOVF LRAM_0x53,W
    MOVWF INDF
    INCF FSR,F
    MOVF LRAM_0x54,W
    MOVWF INDF
    RETURN
LADR_0x046D
    MOVWF FSR
    MOVF LRAM_0x49,W
    MOVWF INDF
    INCF FSR,F
    MOVF LRAM_0x4A,W
    MOVWF INDF
    INCF FSR,F
    MOVF LRAM_0x4B,W
    MOVWF INDF
    INCF FSR,F
    MOVF LRAM_0x4C,W
    MOVWF INDF
    RETURN
LADR_0x047A
    BTFSS LRAM_0x46,4
    GOTO LADR_0x0544
    BCF LRAM_0x46,4
    MOVLW 0x01           ;   b'00000001'  d'001'
    SUBWF LRAM_0x62,W
    BTFSC STATUS,Z
    GOTO LADR_0x0485
    MOVLW 0x05           ;   b'00000101'  d'005'
    SUBWF LRAM_0x62,W
    BTFSS STATUS,Z
    GOTO LADR_0x0499
LADR_0x0485
    DECF LRAM_0x60,W
    GOTO LADR_0x00BF
LADR_0x0487
    MOVLW 0x05           ;   b'00000101'  d'005'
    SUBWF LRAM_0x62,W
    BTFSC STATUS,Z
    GOTO LADR_0x048D
    MOVLW 0x18           ;   b'00011000'  d'024'
    GOTO LADR_0x0496
LADR_0x048D
    MOVLW 0x13           ;   b'00010011'  d'019'
    GOTO LADR_0x0496
LADR_0x048F
    MOVLW 0x01           ;   b'00000001'  d'001'
    SUBWF LRAM_0x62,W
    BTFSS STATUS,Z
    GOTO LADR_0x0495
    MOVLW 0x0B           ;   b'00001011'  d'011'
    GOTO LADR_0x0496
LADR_0x0495
    MOVLW 0x03           ;   b'00000011'  d'003'
LADR_0x0496
    MOVWF LRAM_0x66
    BSF LRAM_0x47,2
    RETURN
LADR_0x0499
    MOVLW 0x07           ;   b'00000111'  d'007'
    SUBWF LRAM_0x62,W
    BTFSS STATUS,Z
    GOTO LADR_0x0528
    MOVLW 0x21           ;   b'00100001'  d'033'  "!"
    MOVWF FSR
    MOVF LRAM_0x63,W
    ADDWF FSR,F
    DECF LRAM_0x60,W
    GOTO LADR_0x00C4
LADR_0x04A3
    CALL LADR_0x03BD
    MOVLW 0x03           ;   b'00000011'  d'003'
    SUBWF LRAM_0x25,W
    BTFSC STATUS,Z
    GOTO LADR_0x04AB
LADR_0x04A8
    MOVLW 0x63           ;   b'01100011'  d'099'  "c"
    CALL LADR_0x03CB
    GOTO LADR_0x04BD
LADR_0x04AB
    MOVLW 0x02           ;   b'00000010'  d'002'
    SUBWF LRAM_0x63,W
    BTFSC STATUS,Z
    GOTO LADR_0x04B4
    MOVLW 0x06           ;   b'00000110'  d'006'
    SUBWF LRAM_0x24,W
    BTFSS STATUS,Z
    GOTO LADR_0x04A8
    RETURN
LADR_0x04B4
    MOVF LRAM_0x21,W
    IORWF LRAM_0x22,W
    BTFSS STATUS,Z
    GOTO LADR_0x04BB
    MOVLW 0x3C           ;   b'00111100'  d'060'  "<"
    CALL LADR_0x03CB
    GOTO LADR_0x04BD
LADR_0x04BB
    MOVLW 0x3B           ;   b'00111011'  d'059'  ";"
    CALL LADR_0x03CB
LADR_0x04BD
    CALL LADR_0x03B2
    MOVF LRAM_0x65,W
    MOVWF INDF
    INCF FSR,F
    MOVF LRAM_0x64,W
    MOVWF INDF
    BSF LRAM_0x46,7
    BSF LRAM_0x47,3
    RETURN
LADR_0x04C6
    CALL LADR_0x03BD
    MOVLW 0x03           ;   b'00000011'  d'003'
    SUBWF LRAM_0x25,W
    BTFSC STATUS,Z
    GOTO LADR_0x04CE
LADR_0x04CB
    MOVLW 0x63           ;   b'01100011'  d'099'  "c"
    CALL LADR_0x03D3
    GOTO LADR_0x04E0
LADR_0x04CE
    MOVLW 0x02           ;   b'00000010'  d'002'
    SUBWF LRAM_0x63,W
    BTFSC STATUS,Z
    GOTO LADR_0x04D7
    MOVLW 0x06           ;   b'00000110'  d'006'
    SUBWF LRAM_0x24,W
    BTFSS STATUS,Z
    GOTO LADR_0x04CB
    RETURN
LADR_0x04D7
    MOVF LRAM_0x21,W
    IORWF LRAM_0x22,W
    BTFSS STATUS,Z
    GOTO LADR_0x04DE
    MOVLW 0x3C           ;   b'00111100'  d'060'  "<"
    CALL LADR_0x03D3
    GOTO LADR_0x04E0
LADR_0x04DE
    MOVLW 0x3B           ;   b'00111011'  d'059'  ";"
    CALL LADR_0x03D3
LADR_0x04E0
    CALL LADR_0x03B2
    MOVF LRAM_0x65,W
    MOVWF INDF
    INCF FSR,F
    MOVF LRAM_0x64,W
    MOVWF INDF
    BSF LRAM_0x46,7
    BSF LRAM_0x47,3
    RETURN
LADR_0x04E9
    MOVLW 0x02           ;   b'00000010'  d'002'
    SUBWF LRAM_0x63,W
    BTFSC STATUS,Z
    GOTO LADR_0x04F1
    MOVLW 0x02           ;   b'00000010'  d'002'
    MOVWF LRAM_0x63
    BSF LRAM_0x46,7
    RETURN
LADR_0x04F1
    MOVLW 0x03           ;   b'00000011'  d'003'
    SUBWF LRAM_0x25,W
    BTFSC STATUS,Z
    RETURN
    MOVLW 0x01           ;   b'00000001'  d'001'
    SUBWF LRAM_0x25,W
    BTFSC STATUS,Z
    GOTO LADR_0x04FA
    GOTO LADR_0x04FD
LADR_0x04FA
    MOVLW 0x0E           ;   b'00001110'  d'014'
    MOVWF LRAM_0x66
    BSF LRAM_0x47,2
LADR_0x04FD
    INCF LRAM_0x25,F
    MOVLW 0x03           ;   b'00000011'  d'003'
    SUBWF LRAM_0x25,W
    BTFSS STATUS,Z
    GOTO LADR_0x0510
    MOVLW 0x06           ;   b'00000110'  d'006'
    SUBWF LRAM_0x24,W
    BTFSS STATUS,C
    GOTO LADR_0x0510
    MOVF LRAM_0x21,W
    IORWF LRAM_0x22,W
    IORWF LRAM_0x23,W
    BTFSS STATUS,Z
    GOTO LADR_0x050E
    MOVLW 0x06           ;   b'00000110'  d'006'
    MOVWF LRAM_0x24
    GOTO LADR_0x0510
LADR_0x050E
    MOVLW 0x05           ;   b'00000101'  d'005'
    MOVWF LRAM_0x24
LADR_0x0510
    BSF LRAM_0x47,3
    BSF LRAM_0x46,7
    RETURN
LADR_0x0513
    MOVF LRAM_0x63,W
    BTFSC STATUS,Z
    GOTO LADR_0x0519
    CLRF LRAM_0x63
    BSF LRAM_0x46,7
    RETURN
LADR_0x0519
    MOVF LRAM_0x25,W
    BTFSC STATUS,Z
    RETURN
    MOVLW 0x02           ;   b'00000010'  d'002'
    SUBWF LRAM_0x25,W
    BTFSC STATUS,Z
    GOTO LADR_0x0521
    GOTO LADR_0x0524
LADR_0x0521
    MOVLW 0x0E           ;   b'00001110'  d'014'
    MOVWF LRAM_0x66
    BSF LRAM_0x47,2
LADR_0x0524
    DECF LRAM_0x25,F
    BSF LRAM_0x47,3
    BSF LRAM_0x46,7
    RETURN
LADR_0x0528
    MOVLW 0x08           ;   b'00001000'  d'008'
    SUBWF LRAM_0x62,W
    BTFSS STATUS,Z
    RETURN
    DECF LRAM_0x60,W
    GOTO LADR_0x00CE
LADR_0x052E
    MOVLW 0x03           ;   b'00000011'  d'003'
    SUBWF LRAM_0x26,W
    BTFSC STATUS,Z
    RETURN
    DECF LRAM_0x26,F
    BSF LRAM_0x46,7
    BSF LRAM_0x47,4
    RETURN
LADR_0x0536
    MOVLW 0x61           ;   b'01100001'  d'097'  "a"
    SUBWF LRAM_0x26,W
    BTFSC STATUS,Z
    RETURN
    INCF LRAM_0x26,F
    BSF LRAM_0x46,7
    BSF LRAM_0x47,4
    RETURN
LADR_0x053E
    NOP
LADR_0x053F
    NOP
    MOVLW 0x03           ;   b'00000011'  d'003'
    MOVWF LRAM_0x66
    BSF LRAM_0x47,2
    RETURN
LADR_0x0544
    BTFSS LRAM_0x46,5
    GOTO LADR_0x057B
    MOVF LRAM_0x68,W
    BTFSC STATUS,Z
    GOTO LADR_0x054B
    DECF LRAM_0x68,F
    RETURN
LADR_0x054B
    MOVLW 0x04           ;   b'00000100'  d'004'
    MOVWF LRAM_0x68
    DECF LRAM_0x60,W
    GOTO LADR_0x00C9
LADR_0x054F
    MOVLW 0x08           ;   b'00001000'  d'008'
    SUBWF LRAM_0x62,W
    BTFSS STATUS,Z
    GOTO LADR_0x0554
    GOTO LADR_0x052E
LADR_0x0554
    MOVLW 0x07           ;   b'00000111'  d'007'
    SUBWF LRAM_0x62,W
    BTFSS STATUS,Z
    RETURN
    MOVLW 0x18           ;   b'00011000'  d'024'
    MOVWF LRAM_0x66
    BSF LRAM_0x47,2
    RETURN
LADR_0x055C
    MOVLW 0x08           ;   b'00001000'  d'008'
    SUBWF LRAM_0x62,W
    BTFSS STATUS,Z
    GOTO LADR_0x0561
    GOTO LADR_0x0536
LADR_0x0561
    MOVLW 0x07           ;   b'00000111'  d'007'
    SUBWF LRAM_0x62,W
    BTFSS STATUS,Z
    RETURN
    MOVLW 0x18           ;   b'00011000'  d'024'
    MOVWF LRAM_0x66
    BSF LRAM_0x47,2
    RETURN
LADR_0x0569
    MOVLW 0x07           ;   b'00000111'  d'007'
    SUBWF LRAM_0x62,W
    BTFSS STATUS,Z
    RETURN
    MOVLW 0x21           ;   b'00100001'  d'033'  "!"
    MOVWF FSR
    MOVF LRAM_0x63,W
    ADDWF FSR,F
    GOTO LADR_0x04C6
LADR_0x0572
    MOVLW 0x07           ;   b'00000111'  d'007'
    SUBWF LRAM_0x62,W
    BTFSS STATUS,Z
    RETURN
    MOVLW 0x21           ;   b'00100001'  d'033'  "!"
    MOVWF FSR
    MOVF LRAM_0x63,W
    ADDWF FSR,F
    GOTO LADR_0x04A3
LADR_0x057B
    BTFSS LRAM_0x46,6
    GOTO LADR_0x058D
    BCF LRAM_0x46,6
    MOVLW 0x07           ;   b'00000111'  d'007'
    SUBWF LRAM_0x62,W
    BTFSS STATUS,Z
    GOTO LADR_0x0586
    MOVLW 0x03           ;   b'00000011'  d'003'
    MOVWF LRAM_0x66
    BSF LRAM_0x47,2
    GOTO LADR_0x058D
LADR_0x0586
    MOVLW 0x08           ;   b'00001000'  d'008'
    SUBWF LRAM_0x62,W
    BTFSS STATUS,Z
    GOTO LADR_0x058D
    MOVLW 0x18           ;   b'00011000'  d'024'
    MOVWF LRAM_0x66
    BSF LRAM_0x47,2
LADR_0x058D
    BTFSS LRAM_0x47,3
    GOTO LADR_0x0591
    BSF LRAM_0x47,5
    RETURN
LADR_0x0591
    BTFSS LRAM_0x47,4
    RETURN
    BSF LRAM_0x47,5
    RETURN
LADR_0x0595
    BTFSS LRAM_0x47,7
    GOTO LADR_0x05BF
    BTFSS LRAM_0x47,1
    GOTO LADR_0x05BF
    BCF LRAM_0x47,1
    BTFSS LRAM_0x48,1
    GOTO LADR_0x05A3
    MOVLW 0x7F           ;   b'01111111'  d'127'  ""
    MOVWF LRAM_0x2F
    MOVLW 0xF8           ;   b'11111000'  d'248'
    MOVWF LRAM_0x2E
    BCF LRAM_0x48,1
    BSF LRAM_0x48,4
    RETURN
LADR_0x05A3
    MOVF LRAM_0x30,W
    IORWF LRAM_0x31,W
    BTFSC STATUS,Z
    GOTO LADR_0x05B3
    MOVLW 0xFF           ;   b'11111111'  d'255'
    MOVWF LRAM_0x2F
    MOVLW 0xF8           ;   b'11111000'  d'248'
    MOVWF LRAM_0x2E
    MOVLW 0x01           ;   b'00000001'  d'001'
    SUBWF LRAM_0x30,F
    MOVF STATUS,W
    ANDLW 0x01           ;   b'00000001'  d'001'
    XORLW 0x01           ;   b'00000001'  d'001'
    SUBWF LRAM_0x31,F
    BSF LRAM_0x48,4
    RETURN
LADR_0x05B3
    BCF LRAM_0x48,4
    MOVF LRAM_0x3A,W
    MOVWF LRAM_0x2E
    MOVF LRAM_0x3B,W
    MOVWF LRAM_0x2F
    MOVF LRAM_0x3C,W
    MOVWF LRAM_0x30
    MOVF LRAM_0x3D,W
    MOVWF LRAM_0x31
    BTFSC LRAM_0x48,0
    BSF LRAM_0x48,1
    RETURN
LADR_0x05BF
    BTFSS LRAM_0x47,6
    RETURN
    BTFSS LRAM_0x47,0
    RETURN
    BCF LRAM_0x47,0
    BTFSS LRAM_0x48,3
    GOTO LADR_0x05CD
    MOVLW 0x7F           ;   b'01111111'  d'127'  ""
    MOVWF LRAM_0x33
    MOVLW 0xF8           ;   b'11111000'  d'248'
    MOVWF LRAM_0x32
    BCF LRAM_0x48,3
    BSF LRAM_0x48,5
    RETURN
LADR_0x05CD
    MOVF LRAM_0x34,W
    IORWF LRAM_0x35,W
    BTFSC STATUS,Z
    GOTO LADR_0x05DD
    MOVLW 0xFF           ;   b'11111111'  d'255'
    MOVWF LRAM_0x33
    MOVLW 0xF8           ;   b'11111000'  d'248'
    MOVWF LRAM_0x32
    MOVLW 0x01           ;   b'00000001'  d'001'
    SUBWF LRAM_0x34,F
    MOVF STATUS,W
    ANDLW 0x01           ;   b'00000001'  d'001'
    XORLW 0x01           ;   b'00000001'  d'001'
    SUBWF LRAM_0x35,F
    BSF LRAM_0x48,5
    RETURN
LADR_0x05DD
    BCF LRAM_0x48,5
    MOVF LRAM_0x3E,W
    MOVWF LRAM_0x32
    MOVF LRAM_0x3F,W
    MOVWF LRAM_0x33
    MOVF LRAM_0x40,W
    MOVWF LRAM_0x34
    MOVF LRAM_0x41,W
    MOVWF LRAM_0x35
    BTFSC LRAM_0x48,2
    BSF LRAM_0x48,3
    RETURN
LADR_0x05E9
    BSF STATUS,RP0       ; !!Bank Register-Bank(0/1)-Select
    BCF LRAM_0x0C,2
    BCF STATUS,RP0       ; !!Bank Register-Bank(0/1)-Select
    CLRF LRAM_0x17
    BTFSS PORTB,3        ; !!Bank!! PORTB - TRISB - PORTB - TRISB
    RETURN
    BCF PORTB,3          ; !!Bank!! PORTB - TRISB - PORTB - TRISB
    RETURN
LADR_0x05F1
    BCF LRAM_0x0B,GIE
    MOVLW 0x20           ;   b'00100000'  d'032'  " "
    MOVWF FSR
    MOVLW 0x0A           ;   b'00001010'  d'010'
    MOVWF LRAM_0x44
    MOVLW 0x00           ;   b'00000000'  d'000'
    BSF STATUS,RP0       ; !!Bank Register-Bank(0/1)-Select
    MOVWF LRAM_0x1B
    BSF LRAM_0x1C,2
LADR_0x05FA
    BSF STATUS,RP0       ; !!Bank Register-Bank(0/1)-Select
    MOVF INDF,W
    MOVWF LRAM_0x1A
    MOVLW 0x55           ;   b'01010101'  d'085'  "U"
    MOVWF LRAM_0x1D
    MOVLW 0xAA           ;   b'10101010'  d'170'
    MOVWF LRAM_0x1D
    BSF LRAM_0x1C,1
LADR_0x0602
    BTFSC LRAM_0x1C,1
    GOTO LADR_0x0602
    BCF LRAM_0x1C,7
    INCF LRAM_0x1B,F
    BCF STATUS,RP0       ; !!Bank Register-Bank(0/1)-Select
    INCF FSR,F
    DECFSZ LRAM_0x44,F
    GOTO LADR_0x05FA
    BSF STATUS,RP0       ; !!Bank Register-Bank(0/1)-Select
    BCF LRAM_0x1C,2
    BCF STATUS,RP0       ; !!Bank Register-Bank(0/1)-Select
    BSF LRAM_0x0B,GIE
    RETURN
LADR_0x060F
    MOVLW 0x20           ;   b'00100000'  d'032'  " "
    MOVWF FSR
    MOVLW 0x0E           ;   b'00001110'  d'014'
    MOVWF LRAM_0x44
    MOVLW 0x00           ;   b'00000000'  d'000'
    BSF STATUS,RP0       ; !!Bank Register-Bank(0/1)-Select
    MOVWF LRAM_0x1B
LADR_0x0616
    BSF STATUS,RP0       ; !!Bank Register-Bank(0/1)-Select
    BSF LRAM_0x1C,0
LADR_0x0618
    BTFSC LRAM_0x1C,0
    GOTO LADR_0x0618
    MOVF LRAM_0x1A,W
    INCF LRAM_0x1B,F
    BCF STATUS,RP0       ; !!Bank Register-Bank(0/1)-Select
    MOVWF INDF
    INCF FSR,F
    DECFSZ LRAM_0x44,F
    GOTO LADR_0x0616
    RETURN

    End
