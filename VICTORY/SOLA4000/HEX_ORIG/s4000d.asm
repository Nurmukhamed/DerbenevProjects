;***********************************
; disassembled by HellFire v3.01.5
;       28 Jan 13 19:13:24
;***********************************

;--Register Definitions--
W	EQU	0x00
F	EQU	0x01

;--Register Files--
INDF		EQU	0x00
TMR0		EQU	0x01
PCL		EQU	0x02
STATUS		EQU	0x03
FSR		EQU	0x04
PORTA		EQU	0x05
PORTB		EQU	0x06
PORTC		EQU	0x07
PORTD		EQU	0x08
PORTE		EQU	0x09
PCLATH		EQU	0x0A
INTCON		EQU	0x0B
PIR1		EQU	0x0C
PIR2		EQU	0x0D
TMR1L		EQU	0x0E
TMR1H		EQU	0x0F
T1CON		EQU	0x10
TMR2		EQU	0x11
T2CON		EQU	0x12
SSPBUF		EQU	0x13
SSPCON		EQU	0x14
CCPR1L		EQU	0x15
CCPR1H		EQU	0x16
CCP1CON		EQU	0x17
RCSTA		EQU	0x18
TXREG		EQU	0x19
RCREG		EQU	0x1A
CCPR2L		EQU	0x1B
CCPR2H		EQU	0x1C
CCP2CON		EQU	0x1D
ADRESH		EQU	0x1E
ADCON0		EQU	0x1F
OPTION_REG		EQU	0x01
TRISA		EQU	0x05
TRISB		EQU	0x06
TRISC		EQU	0x07
TRISD		EQU	0x08
TRISE		EQU	0x09
PIE1		EQU	0x0C
PIE2		EQU	0x0D
PCON		EQU	0x0E
SSPCON2		EQU	0x11
PR2		EQU	0x12
SSPADD		EQU	0x13
SSPSTAT		EQU	0x14
TXSTA		EQU	0x18
SPBRG		EQU	0x19
ADRESL		EQU	0x1E
ADCON1		EQU	0x1F
EEDATA		EQU	0x0C
EEADR		EQU	0x0D
EEDATH		EQU	0x0E
EEADRH		EQU	0x0F
EECON1		EQU	0x0C
EECON2		EQU	0x0D

;--STATUS bits--
C		EQU	0x00
DC		EQU	0x01
Z		EQU	0x02
NOT_PD		EQU	0x03
NOT_TO		EQU	0x04
RP0		EQU	0x05
RP1		EQU	0x06
IRP		EQU	0x07

;--INTCON bits--
RBIF		EQU	0x00
INTF		EQU	0x01
T0IF		EQU	0x02
RBIE		EQU	0x03
INTE		EQU	0x04
T0IE		EQU	0x05
PEIE		EQU	0x06
GIE		EQU	0x07

;--PIR1 bits--
TMR1IF		EQU	0x00
TMR2IF		EQU	0x01
CCP1IF		EQU	0x02
SSPIF		EQU	0x03
TXIF		EQU	0x04
RCIF		EQU	0x05
ADIF		EQU	0x06

;--PIR2 bits--
CCP2IF		EQU	0x00
BCLIF		EQU	0x03
EEIF		EQU	0x04
CMIF		EQU	0x05

;--T1CON bits--
TMR1ON		EQU	0x00
TMR1CS		EQU	0x01
T1SYNC		EQU	0x02
T1OSCEN		EQU	0x03
T1CKPS0		EQU	0x04
T1CKPS1		EQU	0x05

;--T2CON bits--
T2CKPS0		EQU	0x00
T2CKPS1		EQU	0x01
TMR2ON		EQU	0x02
TOUTPS0		EQU	0x03
TOUTPS1		EQU	0x04
TOUTPS2		EQU	0x05
TOUTPS3		EQU	0x06

;--SSPCON bits--
SSPM0		EQU	0x00
SSPM1		EQU	0x01
SSPM2		EQU	0x02
SSPM3		EQU	0x03
CKP		EQU	0x04
SSPEN		EQU	0x05
SSPOV		EQU	0x06
WCOL		EQU	0x07

;--CCP1CON bits--
CCP1M0		EQU	0x00
CCP1M1		EQU	0x01
CCP1M2		EQU	0x02
CCP1M3		EQU	0x03
CCP1Y		EQU	0x04
CCP1X		EQU	0x05

;--RCSTA bits--
RX9D		EQU	0x00
OERR		EQU	0x01
FERR		EQU	0x02
ADDEN		EQU	0x03
CREN		EQU	0x04
SREN		EQU	0x05
RX9		EQU	0x06
SPEN		EQU	0x07

;--CCP2CON bits--
CCP2M0		EQU	0x00
CCP2M1		EQU	0x01
CCP2M2		EQU	0x02
CCP2M3		EQU	0x03
CCP2Y		EQU	0x04
CCP2X		EQU	0x05

;--ADCON0 bits--
ADON		EQU	0x00
GO		EQU	0x02
CHS0		EQU	0x03
CHS1		EQU	0x04
CHS2		EQU	0x05
ADCS0		EQU	0x06
ADCS1		EQU	0x07

;--OPTION_REG bits--
PS0		EQU	0x00
PS1		EQU	0x01
PS2		EQU	0x02
PSA		EQU	0x03
T0SE		EQU	0x04
T0CS		EQU	0x05
INTEDG		EQU	0x06
NOT_RBPU		EQU	0x07

;--PIE1 bits--
TMR1IE		EQU	0x00
TMR2IE		EQU	0x01
CCP1IE		EQU	0x02
SSPIE		EQU	0x03
TXIE		EQU	0x04
RCIE		EQU	0x05
ADIE		EQU	0x06

;--PIE2 bits--
CCP2IE		EQU	0x00
BCLIE		EQU	0x03
EEIE		EQU	0x04

;--PCON bits--
NOT_BOR		EQU	0x00
NOT_POR		EQU	0x01

;--SSPCON2 bits--
SEN		EQU	0x00
RSEN		EQU	0x01
PEN		EQU	0x02
RCEN		EQU	0x03
ACKEN		EQU	0x04
ACKDT		EQU	0x05
ACKSTAT		EQU	0x06
GCEN		EQU	0x07

;--SSPSTAT bits--
BF		EQU	0x00
UA		EQU	0x01
I2C_READ		EQU	0x02
I2C_START		EQU	0x03
I2C_STOP		EQU	0x04
I2C_DATA		EQU	0x05
CKE		EQU	0x06
SMP		EQU	0x07

;--TXSTA bits--
TX9D		EQU	0x00
TRMT		EQU	0x01
BRGH		EQU	0x02
SYNC		EQU	0x04
TXEN		EQU	0x05
TX9		EQU	0x06
CSRC		EQU	0x07

;--ADCON1 bits--
PCFG0		EQU	0x00
PCFG1		EQU	0x01
PCFG2		EQU	0x02
PCFG3		EQU	0x03
ADFM		EQU	0x07

	__config	0x3fff


	org	0x2000
	db	0xFF,0x3F,0xFF,0x3F,0xFF,0x3F,0xFF,0x3F

;	Eeprom memory dump
	org	0x2100
	de	0xFF,0xFF,0xFF,0xFF,0xE8,0x35,0x00,0x00
	de	0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
	de	0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
	de	0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
	de	0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
	de	0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
	de	0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
	de	0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
	de	0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
	de	0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
	de	0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
	de	0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
	de	0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
	de	0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
	de	0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
	de	0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
	de	0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
	de	0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
	de	0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
	de	0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
	de	0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
	de	0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
	de	0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
	de	0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
	de	0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
	de	0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
	de	0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
	de	0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
	de	0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
	de	0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
	de	0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
	de	0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF,0xFF
	de

;*** Programm dump ***

	org	0x0000		;Start address

	movlw	0x00		;b'0000 0000',' ',.00
	movwf	PCLATH
	goto	L_0068
	addlw	0xFF		;b'1111 1111','ÿ',.255
	movwf	0x7C
	movf	STATUS,W
	clrf	STATUS
	movwf	0x7D
	movf	FSR,W
	movwf	0x7E
	movf	PCLATH,W
	movwf	0x7F
	clrf	PCLATH
	btfss	INTCON,T0IF
	goto	L_0029
	bcf	INTCON,T0IF
	movlw	0x0D		;b'0000 1101',' ',.13
	bsf	STATUS,RP0
	bcf	STATUS,RP1
	subwf	0x25,W
	incf	0x25,F
	btfss	STATUS,C
	goto	L_0026
	movlw	0x01		;b'0000 0001',' ',.01
	xorwf	0x21,F
	clrf	0x25
	clrf	0x46
	incf	0x46,F
	movlw	0x08		;b'0000 1000',' ',.08
	subwf	0x3C,W
	incf	0x3C,F
	btfsc	STATUS,C
	clrf	0x3C
	movlw	0x22		;b'0010 0010','"',.34
	subwf	0x3B,W
	incf	0x3B,F
	btfsc	STATUS,C
	clrf	0x3B
L_0026:
	movlw	0x3E		;b'0011 1110','>',.62
	bcf	STATUS,RP0
	movwf	TMR0
L_0029:
	bcf	STATUS,RP0
	bcf	STATUS,RP1
	btfss	PIR1,RCIF
	goto	L_0047
	movf	RCSTA,W
	andlw	0x06		;b'0000 0110',' ',.06
	btfsc	STATUS,Z
	goto	L_0036
	clrf	RCREG
	movlw	0x90		;b'1001 0000','',.144
	movwf	RCSTA
	bcf	RCSTA,CREN
	bsf	RCSTA,CREN
L_0036:
	movlw	0x18		;b'0001 1000','',.24
	subwf	0x25,W
	btfss	STATUS,C
	goto	L_0040
	clrf	RCREG
	movlw	0x90		;b'1001 0000','',.144
	movwf	RCSTA
	bcf	RCSTA,CREN
	bsf	RCSTA,CREN
	goto	L_0047
L_0040:
	movf	0x25,W
	addlw	0x40		;b'0100 0000','@',.64
	movwf	FSR
	bcf	STATUS,IRP
	movf	RCREG,W
	movwf	INDF
	incf	0x25,F
L_0047:
	btfss	PIR1,TMR1IF
	goto	L_005D
	bcf	PIR1,TMR1IF
	movlw	0x05		;b'0000 0101',' ',.05
	movwf	TMR1L
	movlw	0x80		;b'1000 0000','€',.128
	movwf	TMR1H
	bsf	STATUS,RP0
	movf	0x43,F
	btfss	STATUS,Z
	decf	0x43,F
	clrf	0x42
	incf	0x42,F
	bcf	STATUS,RP0
	incf	0x37,F
	movlw	0x2A		;b'0010 1010','*',.42
	subwf	0x37,W
	btfss	STATUS,C
	goto	L_005D
	bsf	STATUS,RP0
	clrf	0x38
	incf	0x38,F
L_005D:
	bcf	STATUS,RP1
	bcf	STATUS,RP0
	movf	0x7E,W
	movwf	FSR
	movf	0x7F,W
	movwf	PCLATH
	movf	0x7D,W
	movwf	STATUS
	swapf	0x7C,F
	swapf	0x7C,W
	retfie
L_0068:
	movlw	0x20		;b'0010 0000',' ',.32
	movwf	FSR
	movlw	0x6E		;b'0110 1110','n',.110
	call	L_0076
	movlw	0xA0		;b'1010 0000',' ',.160
	movwf	FSR
	movlw	0xEA		;b'1110 1010','ê',.234
	call	L_0076
	bcf	PCLATH,4
	bsf	PCLATH,3
	goto	L_0E6A
L_0073:
	xorwf	FSR,W
	clrf	INDF
	incf	FSR,F
L_0076:
	xorwf	FSR,W
	btfss	STATUS,Z
	goto	L_0073
	clrwdt
	retlw	0x00		;b'0000 0000',' ',.00
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	movlw	0x0F		;b'0000 1111',' ',.15
	clrf	STATUS
	movwf	0x69
	goto	L_00D5
L_00D4:
	clrwdt
L_00D5:
	decfsz	0x69,F
	goto	L_00D4
	return
L_00D8:
	movwf	0x74
	incf	0x74,F
L_00DA:
	decf	0x74,F
	btfsc	STATUS,Z
	retlw	0x00		;b'0000 0000',' ',.00
	bcf	STATUS,C
	rlf	0x70,F
	rlf	0x71,F
	rlf	0x72,F
	rlf	0x73,F
	goto	L_00DA
	clrf	STATUS
	movf	0x35,F
	btfsc	STATUS,Z
	goto	L_00F1
	clrf	0x35
L_00E8:
	movf	0x32,W
	bsf	STATUS,RP0
	movwf	0x30
	movf	0x2F,W
	bcf	STATUS,RP0
	movwf	0x32
	bcf	PORTD,2
	bsf	PORTD,3
	return
L_00F1:
	clrf	0x35
	incf	0x35,F
	movf	0x32,W
	bsf	STATUS,RP0
	movwf	0x2F
	movf	0x30,W
	bcf	STATUS,RP0
	movwf	0x32
	bcf	PORTD,3
	bsf	PORTD,2
	return
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	clrf	STATUS
	return
L_0130:
	goto	L_0142
L_0131:
	clrwdt
	btfss	PIR1,TXIF
	goto	L_0142
	movf	0x24,W
	incf	0x23,F
	subwf	0x23,W
	btfsc	STATUS,C
	goto	L_0140
	movf	0x23,W
	addlw	0x45		;b'0100 0101','E',.69
	movwf	FSR
	bcf	STATUS,IRP
	movf	INDF,W
	movwf	TXREG
	goto	L_0142
L_0140:
	clrf	0x23
	clrf	0x24
L_0142:
	bcf	STATUS,RP0
	bcf	STATUS,RP1
	movf	0x24,F
	btfsc	STATUS,Z
	return
	goto	L_0131
L_0148:
	bsf	STATUS,RP0
	bcf	STATUS,RP1
	clrf	0x65
	clrf	0x66
	clrf	0x67
	clrf	0x68
	clrf	0x69
	bcf	STATUS,RP0
	movf	0x3E,W
	movwf	0x6C
	movf	0x3F,W
	movwf	0x6D
	movlw	0x05		;b'0000 0101',' ',.05
	movwf	0x6B
	clrf	0x6A
	movwf	0x30
	goto	L_0185
L_0159:
	movlw	0x0A		;b'0000 1010',' ',.10
	movwf	0x72
	clrf	0x73
	bcf	STATUS,RP0
	bcf	STATUS,RP1
	movf	0x6D,W
	movwf	0x71
	movf	0x6C,W
	movwf	0x70
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_06FF
	movf	0x70,W
	movwf	0x69
	movlw	0x0A		;b'0000 1010',' ',.10
	movwf	0x72
	clrf	0x73
	movf	0x6C,W
	movwf	0x70
	movf	0x6D,W
	movwf	0x71
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_06FF
	bcf	PCLATH,4
	bcf	PCLATH,3
	movf	0x74,W
	movwf	0x6C
	movf	0x75,W
	movwf	0x6D
	movlw	0x00		;b'0000 0000',' ',.00
	subwf	0x6D,W
	movlw	0x0A		;b'0000 1010',' ',.10
	btfsc	STATUS,Z
	subwf	0x6C,W
	btfsc	STATUS,C
	incf	0x30,F
	movf	0x6B,W
	addlw	0xE5		;b'1110 0101','å',.229
	movwf	FSR
	bcf	STATUS,IRP
	movf	0x69,W
	movwf	INDF
	incf	0x6A,F
L_0185:
	decfsz	0x30,F
	goto	L_0188
	goto	L_018B
L_0188:
	decf	0x6B,F
	incfsz	0x6B,W
	goto	L_0159
L_018B:
	bcf	STATUS,RP0
	bcf	STATUS,RP1
	movf	0x6A,W
	return
	clrf	STATUS
	movf	0x27,W
	movwf	0x3E
	clrf	0x3F
	call	L_0148
	clrwdt
	bsf	STATUS,RP0
	movf	0x67,W
	addlw	0x30		;b'0011 0000','0',.48
	bcf	STATUS,RP0
	movwf	0x45
	bsf	STATUS,RP0
	movf	0x68,W
	addlw	0x30		;b'0011 0000','0',.48
	bcf	STATUS,RP0
	movwf	0x46
	bsf	STATUS,RP0
	movf	0x69,W
	addlw	0x30		;b'0011 0000','0',.48
	bcf	STATUS,RP0
	movwf	0x47
	movlw	0x2C		;b'0010 1100',',',.44
	movwf	0x48
	movf	0x21,W
	movwf	0x3E
	clrf	0x3F
	call	L_0148
	clrwdt
	bsf	STATUS,RP0
	movf	0x67,W
	addlw	0x30		;b'0011 0000','0',.48
	bcf	STATUS,RP0
	movwf	0x49
	bsf	STATUS,RP0
	movf	0x68,W
	addlw	0x30		;b'0011 0000','0',.48
	bcf	STATUS,RP0
	movwf	0x4A
	bsf	STATUS,RP0
	movf	0x69,W
	addlw	0x30		;b'0011 0000','0',.48
	bcf	STATUS,RP0
	movwf	0x4B
	movlw	0x2C		;b'0010 1100',',',.44
	movwf	0x4C
	bsf	STATUS,RP0
	movf	0x26,W
	bcf	STATUS,RP0
	movwf	0x3E
	clrf	0x3F
	call	L_0148
	clrwdt
	bsf	STATUS,RP0
	movf	0x67,W
	addlw	0x30		;b'0011 0000','0',.48
	bcf	STATUS,RP0
	movwf	0x4D
	bsf	STATUS,RP0
	movf	0x68,W
	addlw	0x30		;b'0011 0000','0',.48
	bcf	STATUS,RP0
	movwf	0x4E
	bsf	STATUS,RP0
	movf	0x69,W
	addlw	0x30		;b'0011 0000','0',.48
	bcf	STATUS,RP0
	movwf	0x4F
	movlw	0x2C		;b'0010 1100',',',.44
	movwf	0x50
	movf	0x22,W
	movwf	0x3E
	clrf	0x3F
	call	L_0148
	bsf	STATUS,RP0
	movf	0x67,W
	addlw	0x30		;b'0011 0000','0',.48
	bcf	STATUS,RP0
	movwf	0x51
	bsf	STATUS,RP0
	movf	0x68,W
	addlw	0x30		;b'0011 0000','0',.48
	bcf	STATUS,RP0
	movwf	0x52
	bsf	STATUS,RP0
	movf	0x69,W
	addlw	0x30		;b'0011 0000','0',.48
	bcf	STATUS,RP0
	movwf	0x53
	movlw	0x2C		;b'0010 1100',',',.44
	movwf	0x54
	bsf	STATUS,RP0
	movf	0x62,W
	movwf	0x70
	movf	0x63,W
	movwf	0x71
	movf	0x64,W
	movwf	0x72
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_06C0
	bcf	PCLATH,4
	bcf	PCLATH,3
	movf	0x70,W
	bcf	STATUS,RP0
	movwf	0x3E
	movf	0x71,W
	movwf	0x3F
	call	L_0148
	clrwdt
	bsf	STATUS,RP0
	movf	0x65,W
	addlw	0x30		;b'0011 0000','0',.48
	bcf	STATUS,RP0
	movwf	0x55
	bsf	STATUS,RP0
	movf	0x66,W
	addlw	0x30		;b'0011 0000','0',.48
	bcf	STATUS,RP0
	movwf	0x56
	bsf	STATUS,RP0
	movf	0x67,W
	addlw	0x30		;b'0011 0000','0',.48
	bcf	STATUS,RP0
	movwf	0x57
	bsf	STATUS,RP0
	movf	0x68,W
	addlw	0x30		;b'0011 0000','0',.48
	bcf	STATUS,RP0
	movwf	0x58
	bsf	STATUS,RP0
	movf	0x69,W
	addlw	0x30		;b'0011 0000','0',.48
	bcf	STATUS,RP0
	movwf	0x59
	movlw	0x2C		;b'0010 1100',',',.44
	movwf	0x5A
	bsf	STATUS,RP0
	movf	0x5C,W
	movwf	0x70
	movf	0x5D,W
	movwf	0x71
	movf	0x5E,W
	movwf	0x72
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_06C0
	bcf	PCLATH,4
	bcf	PCLATH,3
	movf	0x70,W
	bcf	STATUS,RP0
	movwf	0x3E
	movf	0x71,W
	movwf	0x3F
	call	L_0148
	clrwdt
	bsf	STATUS,RP0
	movf	0x65,W
	addlw	0x30		;b'0011 0000','0',.48
	bcf	STATUS,RP0
	movwf	0x5B
	bsf	STATUS,RP0
	movf	0x66,W
	addlw	0x30		;b'0011 0000','0',.48
	bcf	STATUS,RP0
	movwf	0x5C
	bsf	STATUS,RP0
	movf	0x67,W
	addlw	0x30		;b'0011 0000','0',.48
	bcf	STATUS,RP0
	movwf	0x5D
	bsf	STATUS,RP0
	movf	0x68,W
	addlw	0x30		;b'0011 0000','0',.48
	bcf	STATUS,RP0
	movwf	0x5E
	bsf	STATUS,RP0
	movf	0x69,W
	addlw	0x30		;b'0011 0000','0',.48
	bcf	STATUS,RP0
	movwf	0x5F
	movlw	0x0D		;b'0000 1101',' ',.13
	movwf	0x60
	movlw	0x1C		;b'0001 1100','',.28
	movwf	0x24
	movf	0x45,W
	movwf	TXREG
	goto	L_0130
L_024A:
	clrf	STATUS
	movwf	0x6C
	bsf	STATUS,RP1
	movwf	EEADR
	bsf	STATUS,RP0
	bcf	EECON1,EEPGD
	nop
	bsf	EECON1,RD
	bcf	STATUS,RP0
	movf	EEDATA,W
	bcf	STATUS,RP1
	movwf	0x2E
	return
L_0257:
	bcf	INTCON,GIE
	movlw	0x00		;b'0000 0000',' ',.00
	call	L_024A
	movf	0x2E,W
	movwf	0x69
	movlw	0x01		;b'0000 0001',' ',.01
	call	L_024A
	bsf	STATUS,RP1
	movf	EEDATA,W
	bcf	STATUS,RP1
	movwf	0x6B
	movf	0x69,W
	movwf	0x6A
	movf	0x6B,W
	movwf	0x71
	movf	0x6A,W
	movwf	0x70
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_06FC
	bcf	PCLATH,4
	bcf	PCLATH,3
	movf	0x70,W
	bsf	STATUS,RP0
	movwf	0x62
	movf	0x71,W
	movwf	0x63
	movf	0x72,W
	movwf	0x64
	movlw	0x02		;b'0000 0010',' ',.02
	call	L_024A
	movf	0x2E,W
	movwf	0x69
	movlw	0x03		;b'0000 0011',' ',.03
	call	L_024A
	bsf	STATUS,RP1
	movf	EECON1,W
	bcf	STATUS,RP1
	movwf	0x6B
	movf	0x69,W
	movwf	0x6A
	movf	0x6B,W
	movwf	0x71
	movf	0x6A,W
	movwf	0x70
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_06FC
	bcf	PCLATH,4
	bcf	PCLATH,3
	movf	0x70,W
	bsf	STATUS,RP0
	movwf	0x5C
	movf	0x71,W
	movwf	0x5D
	movf	0x72,W
	movwf	0x5E
	movlw	0x04		;b'0000 0100',' ',.04
	call	L_024A
	movf	0x2E,W
	movwf	0x69
	movlw	0x05		;b'0000 0101',' ',.05
	call	L_024A
	bsf	STATUS,RP1
	movf	EECON1,W
	bcf	STATUS,RP1
	movwf	0x6B
	movf	0x69,W
	movwf	0x6A
	movf	0x6B,W
	movwf	0x71
	movf	0x6A,W
	movwf	0x70
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_06FC
	bcf	PCLATH,4
	bcf	PCLATH,3
	movf	0x70,W
	bsf	STATUS,RP0
	movwf	0x5F
	movf	0x71,W
	movwf	0x60
	movf	0x72,W
	movwf	0x61
	movlw	0x07		;b'0000 0111',' ',.07
	call	L_024A
	movf	0x2E,F
	btfss	STATUS,Z
	goto	L_02B7
	bsf	STATUS,RP0
	clrf	0x31
	incf	0x31,F
	bcf	STATUS,RP0
	clrf	0x31
	incf	0x31,F
L_02B7:
	movlw	0x08		;b'0000 1000',' ',.08
	call	L_024A
	movf	0x2E,F
	btfss	STATUS,Z
	goto	L_02BE
	clrf	0x2C
	incf	0x2C,F
L_02BE:
	bsf	INTCON,GIE
	bsf	STATUS,RP0
	movf	0x5C,W
	movwf	0x73
	movf	0x5D,W
	movwf	0x74
	movf	0x5E,W
	movwf	0x75
	movlw	0xAE		;b'1010 1110','®',.174
	movwf	0x70
	movlw	0x47		;b'0100 0111','G',.71
	movwf	0x71
	movlw	0x3F		;b'0011 1111','?',.63
	movwf	0x72
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_067F
	movf	0x70,W
	movwf	0x59
	movf	0x71,W
	movwf	0x5A
	movf	0x72,W
	movwf	0x5B
	movf	0x59,W
	movwf	0x70
	movf	0x5A,W
	movwf	0x71
	movf	0x5B,W
	movwf	0x72
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_06C0
	movf	0x70,W
	movwf	0x47
	movf	0x71,W
	movwf	0x48
	movf	0x5C,W
	movwf	0x73
	movf	0x5D,W
	movwf	0x74
	movf	0x5E,W
	movwf	0x75
	movlw	0x5C		;b'0101 1100','\',.92
	movwf	0x70
	movlw	0x0F		;b'0000 1111',' ',.15
	movwf	0x71
	movlw	0x3F		;b'0011 1111','?',.63
	movwf	0x72
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_067F
	movf	0x70,W
	movwf	0x59
	movf	0x71,W
	movwf	0x5A
	movf	0x72,W
	movwf	0x5B
	movf	0x59,W
	movwf	0x70
	movf	0x5A,W
	movwf	0x71
	movf	0x5B,W
	movwf	0x72
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_06C0
	movf	0x70,W
	movwf	0x4B
	movf	0x71,W
	movwf	0x4C
	movf	0x5C,W
	movwf	0x73
	movf	0x5D,W
	movwf	0x74
	movf	0x5E,W
	movwf	0x75
	movlw	0x33		;b'0011 0011','3',.51
	movwf	0x70
	movlw	0xB3		;b'1011 0011','³',.179
	movwf	0x71
	movlw	0x3E		;b'0011 1110','>',.62
	movwf	0x72
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_067F
	movf	0x70,W
	movwf	0x59
	movf	0x71,W
	movwf	0x5A
	movf	0x72,W
	movwf	0x5B
	movf	0x59,W
	movwf	0x70
	movf	0x5A,W
	movwf	0x71
	movf	0x5B,W
	movwf	0x72
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_06C0
	movf	0x70,W
	movwf	0x49
	movf	0x71,W
	movwf	0x4A
	movf	0x62,W
	movwf	0x70
	movf	0x63,W
	movwf	0x71
	movf	0x64,W
	movwf	0x72
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_06C0
	bcf	PCLATH,4
	bcf	PCLATH,3
	movf	0x71,W
	subwf	0x48,W
	btfss	STATUS,Z
	goto	L_0337
	movf	0x70,W
	subwf	0x47,W
L_0337:
	btfsc	STATUS,C
	goto	L_033B
	movlw	0x03		;b'0000 0011',' ',.03
	goto	L_034F
L_033B:
	movf	0x62,W
	movwf	0x70
	movf	0x63,W
	movwf	0x71
	movf	0x64,W
	movwf	0x72
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_06C0
	bcf	PCLATH,4
	bcf	PCLATH,3
	movf	0x71,W
	subwf	0x4C,W
	btfss	STATUS,Z
	goto	L_034C
	movf	0x70,W
	subwf	0x4B,W
L_034C:
	btfsc	STATUS,C
	goto	L_0351
	movlw	0x02		;b'0000 0010',' ',.02
L_034F:
	movwf	0x3D
	goto	L_0366
L_0351:
	movf	0x62,W
	movwf	0x70
	movf	0x63,W
	movwf	0x71
	movf	0x64,W
	movwf	0x72
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_06C0
	bcf	PCLATH,4
	bcf	PCLATH,3
	movf	0x71,W
	subwf	0x4A,W
	btfss	STATUS,Z
	goto	L_0362
	movf	0x70,W
	subwf	0x49,W
L_0362:
	clrf	0x3D
	btfsc	STATUS,C
	goto	L_0368
	incf	0x3D,F
L_0366:
	clrf	0x20
	goto	L_036A
L_0368:
	clrf	0x20
	incf	0x20,F
L_036A:
	nop
	bcf	STATUS,RP0
	return
L_036D:
	bsf	STATUS,RP0
	bcf	STATUS,RP1
	movf	0x62,W
	movwf	0x70
	movf	0x63,W
	movwf	0x71
	movf	0x64,W
	movwf	0x72
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_06C0
	movf	0x70,W
	bcf	STATUS,RP0
	movwf	0x69
	movf	0x71,W
	movwf	0x6A
	movf	0x69,W
	movwf	0x2E
	clrf	0x2D
	bcf	PCLATH,4
	bsf	PCLATH,3
	call	L_0CB8
	bcf	PCLATH,4
	bcf	PCLATH,3
	movf	0x6A,W
	movwf	0x2E
	clrf	0x2D
	incf	0x2D,F
	bcf	PCLATH,4
	bsf	PCLATH,3
	goto	L_0CB8
L_038C:
	bsf	STATUS,RP0
	bcf	STATUS,RP1
	movf	0x42,F
	bcf	STATUS,RP0
	btfsc	STATUS,Z
	return
	movf	0x32,F
	btfss	STATUS,Z
	goto	L_03BB
	movlw	0x30		;b'0011 0000','0',.48
	iorwf	T1CON,F
	bsf	STATUS,RP0
	clrf	0x42
	movlw	0x22		;b'0010 0010','"',.34
	incf	0x33,F
	subwf	0x33,W
	btfss	STATUS,C
	goto	L_05B0
	clrf	0x33
	clrf	0x73
	movlw	0x80		;b'1000 0000','€',.128
	movwf	0x74
	movlw	0x3F		;b'0011 1111','?',.63
	movwf	0x75
	movf	0x62,W
	movwf	0x70
	movf	0x63,W
	movwf	0x71
	movf	0x64,W
	movwf	0x72
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_0660
	bcf	PCLATH,4
	bcf	PCLATH,3
	btfss	STATUS,C
	goto	L_03B7
	movlw	0xCD		;b'1100 1101','Í',.205
	movwf	0x73
	movlw	0xCC		;b'1100 1100','Ì',.204
	movwf	0x74
	movlw	0x3D		;b'0011 1101','=',.61
	goto	L_0457
L_03B7:
	clrf	0x62
	clrf	0x63
	clrf	0x64
	goto	L_0543
L_03BB:
	movlw	0xCF		;b'1100 1111','Ï',.207
	andwf	0x10,F
	movf	0x22,W
	subwf	0x21,W
	btfsc	STATUS,C
	goto	L_0461
	movlw	0xB4		;b'1011 0100','´',.180
	movwf	0x74
	movlw	0x1B		;b'0001 1011','',.27
	movwf	0x75
	clrf	0x76
	clrf	0x77
	movf	0x22,W
	movwf	0x70
	clrf	0x71
	clrf	0x72
	clrf	0x73
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_07C3
	movlw	0xFF		;b'1111 1111','ÿ',.255
	movwf	0x74
	movlw	0x00		;b'0000 0000',' ',.00
	clrf	0x75
	clrf	0x76
	clrf	0x77
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_0747
	movf	0x70,W
	bsf	STATUS,RP0
	movwf	0x51
	movf	0x71,W
	movwf	0x52
	bcf	STATUS,RP0
	movf	0x27,W
	movwf	0x74
	clrf	0x75
	clrf	0x76
	clrf	0x77
	bsf	STATUS,RP0
	movf	0x52,W
	movwf	0x71
	movf	0x51,W
	movwf	0x70
	clrf	0x72
	clrf	0x73
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_07C3
	movlw	0x04		;b'0000 0100',' ',.04
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_00D8
	movlw	0xFF		;b'1111 1111','ÿ',.255
	movwf	0x74
	movlw	0x00		;b'0000 0000',' ',.00
	clrf	0x75
	clrf	0x76
	clrf	0x77
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_0747
	movf	0x70,W
	bsf	STATUS,RP0
	movwf	0x51
	movf	0x71,W
	movwf	0x52
	movf	0x53,W
	addwf	0x51,F
	btfsc	STATUS,C
	incf	0x52,F
	movf	0x54,W
	addwf	0x52,F
	movlw	0x10		;b'0001 0000',' ',.16
	movwf	0x72
	movlw	0x27		;b'0010 0111',''',.39
	movwf	0x73
	movf	0x52,W
	movwf	0x71
	movf	0x51,W
	movwf	0x70
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_06FF
	movf	0x70,W
	movwf	0x53
	movf	0x71,W
	movwf	0x54
	movlw	0x10		;b'0001 0000',' ',.16
	movwf	0x72
	movlw	0x27		;b'0010 0111',''',.39
	movwf	0x73
	movf	0x52,W
	movwf	0x71
	movf	0x51,W
	movwf	0x70
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_06FF
	movf	0x74,W
	movwf	0x70
	movf	0x75,W
	movwf	0x71
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_06FC
	movf	0x70,W
	movwf	0x73
	movf	0x71,W
	movwf	0x74
	movf	0x72,W
	movwf	0x75
	movf	0x62,W
	movwf	0x70
	movf	0x63,W
	movwf	0x71
	movf	0x64,W
	movwf	0x72
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_0660
	bcf	PCLATH,4
	bcf	PCLATH,3
	btfsc	STATUS,C
	goto	L_0440
	clrf	0x62
	clrf	0x63
	clrf	0x64
	clrf	0x5F
	clrf	0x60
	clrf	0x61
	goto	L_0543
L_0440:
	movlw	0x10		;b'0001 0000',' ',.16
	movwf	0x72
	movlw	0x27		;b'0010 0111',''',.39
	movwf	0x73
	movf	0x52,W
	movwf	0x71
	movf	0x51,W
	movwf	0x70
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_06FF
	movf	0x74,W
	movwf	0x70
	movf	0x75,W
	movwf	0x71
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_06FC
	movf	0x70,W
	movwf	0x73
	movf	0x71,W
	movwf	0x74
	movf	0x72,W
L_0457:
	movwf	0x75
	movlw	0xE2		;b'1110 0010','â',.226
	movwf	FSR
	bcf	STATUS,IRP
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_060C
	bcf	PCLATH,4
	bcf	PCLATH,3
	goto	L_0543
L_0461:
	bsf	STATUS,RP0
	movf	0x26,F
	btfsc	STATUS,Z
	goto	L_0543
	bcf	STATUS,RP0
	movf	0x21,F
	bsf	STATUS,RP0
	btfsc	STATUS,Z
	goto	L_0544
	clrf	0x27
	incf	0x27,F
	movlw	0x6A		;b'0110 1010','j',.106
	movwf	0x74
	movlw	0x18		;b'0001 1000','',.24
	movwf	0x75
	clrf	0x76
	clrf	0x77
	bcf	STATUS,RP0
	movf	0x21,W
	movwf	0x70
	clrf	0x71
	clrf	0x72
	clrf	0x73
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_07C3
	movlw	0xFF		;b'1111 1111','ÿ',.255
	movwf	0x74
	movlw	0x00		;b'0000 0000',' ',.00
	clrf	0x75
	clrf	0x76
	clrf	0x77
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_0747
	movf	0x70,W
	bsf	STATUS,RP0
	movwf	0x51
	movf	0x71,W
	movwf	0x52
	bcf	STATUS,RP0
	movf	0x27,W
	movwf	0x74
	clrf	0x75
	clrf	0x76
	clrf	0x77
	bsf	STATUS,RP0
	movf	0x52,W
	movwf	0x71
	movf	0x51,W
	movwf	0x70
	clrf	0x72
	clrf	0x73
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_07C3
	movlw	0x04		;b'0000 0100',' ',.04
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_00D8
	movlw	0xFF		;b'1111 1111','ÿ',.255
	movwf	0x74
	movlw	0x00		;b'0000 0000',' ',.00
	clrf	0x75
	clrf	0x76
	clrf	0x77
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_0747
	movf	0x70,W
	bsf	STATUS,RP0
	movwf	0x51
	movf	0x71,W
	movwf	0x52
	movf	0x53,W
	addwf	0x51,F
	btfsc	STATUS,C
	incf	0x52,F
	movf	0x54,W
	addwf	0x52,F
	movlw	0x10		;b'0001 0000',' ',.16
	movwf	0x72
	movlw	0x27		;b'0010 0111',''',.39
	movwf	0x73
	movf	0x52,W
	movwf	0x71
	movf	0x51,W
	movwf	0x70
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_06FF
	movf	0x70,W
	movwf	0x53
	movf	0x71,W
	movwf	0x54
	movlw	0x10		;b'0001 0000',' ',.16
	movwf	0x72
	movlw	0x27		;b'0010 0111',''',.39
	movwf	0x73
	movf	0x52,W
	movwf	0x71
	movf	0x51,W
	movwf	0x70
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_06FF
	movf	0x74,W
	movwf	0x70
	movf	0x75,W
	movwf	0x71
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_06FC
	movf	0x70,W
	movwf	0x73
	movf	0x71,W
	movwf	0x74
	movf	0x72,W
	movwf	0x75
	movlw	0xE2		;b'1110 0010','â',.226
	movwf	FSR
	bcf	STATUS,IRP
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_060E
	bsf	STATUS,RP0
	bcf	STATUS,RP1
	movf	0x62,W
	movwf	0x73
	movf	0x63,W
	movwf	0x74
	movf	0x64,W
	movwf	0x75
	movlw	0x40		;b'0100 0000','@',.64
	movwf	0x70
	movlw	0x9C		;b'1001 1100','œ',.156
	movwf	0x71
	movlw	0x46		;b'0100 0110','F',.70
	movwf	0x72
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_0660
	bcf	PCLATH,4
	bcf	PCLATH,3
	btfsc	STATUS,C
	goto	L_04F9
	movlw	0x40		;b'0100 0000','@',.64
	movwf	0x62
	movlw	0x9C		;b'1001 1100','œ',.156
	movwf	0x63
	movlw	0x46		;b'0100 0110','F',.70
	movwf	0x64
L_04F9:
	call	L_036D
	bcf	PCLATH,4
	bcf	PCLATH,3
	bsf	STATUS,RP0
	movf	0x43,F
	btfss	STATUS,Z
	goto	L_0520
	movlw	0x0F		;b'0000 1111',' ',.15
	bcf	STATUS,RP0
	subwf	0x21,W
	bsf	STATUS,RP0
	btfsc	STATUS,C
	goto	L_0521
	clrf	0x23
	incf	0x23,F
	movf	0x62,W
	movwf	0x5F
	movf	0x63,W
	movwf	0x60
	movf	0x64,W
	movwf	0x61
	movf	0x62,W
	movwf	0x5C
	movf	0x63,W
	movwf	0x5D
	movf	0x64,W
	movwf	0x5E
	bcf	PCLATH,4
	bsf	PCLATH,3
	call	L_0F40
	movlw	0xFF		;b'1111 1111','ÿ',.255
	bsf	STATUS,RP0
	movwf	0x4F
	clrf	0x50
	bcf	PCLATH,4
	bsf	PCLATH,3
	call	L_0AA9
	bcf	PCLATH,4
	bcf	PCLATH,3
L_0520:
	bsf	STATUS,RP0
L_0521:
	movf	0x23,F
	btfss	STATUS,Z
	goto	L_0543
	movf	0x4E,W
	movwf	0x71
	movf	0x4D,W
	movwf	0x70
	incf	0x4D,F
	btfsc	STATUS,Z
	incf	0x4E,F
	movlw	0x38		;b'0011 1000','8',.56
	subwf	0x71,W
	movlw	0x40		;b'0100 0000','@',.64
	btfsc	STATUS,Z
	subwf	0x70,W
	btfss	STATUS,C
	goto	L_0543
	movf	0x62,W
	movwf	0x5F
	movf	0x63,W
	movwf	0x60
	movf	0x64,W
	movwf	0x61
	movf	0x62,W
	movwf	0x5C
	movf	0x63,W
	movwf	0x5D
	movf	0x64,W
	movwf	0x5E
	clrf	0x23
	incf	0x23,F
	bcf	PCLATH,4
	bsf	PCLATH,3
	call	L_0F40
L_0543:
	bsf	STATUS,RP0
L_0544:
	bcf	STATUS,RP1
	movf	0x5C,W
	movwf	0x73
	movf	0x5D,W
	movwf	0x74
	movf	0x5E,W
	movwf	0x75
	movlw	0xAE		;b'1010 1110','®',.174
	movwf	0x70
	movlw	0x47		;b'0100 0111','G',.71
	movwf	0x71
	movlw	0x3F		;b'0011 1111','?',.63
	movwf	0x72
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_067F
	movf	0x70,W
	movwf	0x59
	movf	0x71,W
	movwf	0x5A
	movf	0x72,W
	movwf	0x5B
	movf	0x59,W
	movwf	0x70
	movf	0x5A,W
	movwf	0x71
	movf	0x5B,W
	movwf	0x72
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_06C0
	movf	0x70,W
	movwf	0x47
	movf	0x71,W
	movwf	0x48
	movf	0x5C,W
	movwf	0x73
	movf	0x5D,W
	movwf	0x74
	movf	0x5E,W
	movwf	0x75
	movlw	0x5C		;b'0101 1100','\',.92
	movwf	0x70
	movlw	0x0F		;b'0000 1111',' ',.15
	movwf	0x71
	movlw	0x3F		;b'0011 1111','?',.63
	movwf	0x72
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_067F
	movf	0x70,W
	movwf	0x59
	movf	0x71,W
	movwf	0x5A
	movf	0x72,W
	movwf	0x5B
	movf	0x59,W
	movwf	0x70
	movf	0x5A,W
	movwf	0x71
	movf	0x5B,W
	movwf	0x72
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_06C0
	movf	0x70,W
	movwf	0x4B
	movf	0x71,W
	movwf	0x4C
	movf	0x5C,W
	movwf	0x73
	movf	0x5D,W
	movwf	0x74
	movf	0x5E,W
	movwf	0x75
	movlw	0x33		;b'0011 0011','3',.51
	movwf	0x70
	movlw	0xB3		;b'1011 0011','³',.179
	movwf	0x71
	movlw	0x3E		;b'0011 1110','>',.62
	movwf	0x72
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_067F
	movf	0x70,W
	movwf	0x59
	movf	0x71,W
	movwf	0x5A
	movf	0x72,W
	movwf	0x5B
	movf	0x59,W
	movwf	0x70
	movf	0x5A,W
	movwf	0x71
	movf	0x5B,W
	movwf	0x72
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_06C0
	bcf	PCLATH,4
	bcf	PCLATH,3
	movf	0x70,W
	movwf	0x49
	movf	0x71,W
	movwf	0x4A
	clrf	0x42
	bcf	STATUS,RP0
	clrf	0x36
L_05B0:
	bcf	STATUS,RP0
	return
L_05B2:
	movf	FSR,F
	btfsc	STATUS,Z
	retlw	0x00		;b'0000 0000',' ',.00
	movf	0x72,W
	movwf	INDF
	decf	FSR,F
	movf	0x71,W
	movwf	INDF
	decf	FSR,F
	movf	0x70,W
	movwf	INDF
	retlw	0x00		;b'0000 0000',' ',.00
L_05BE:
	clrf	0x78
	rlf	0x71,W
	rlf	0x72,W
	movwf	0x76
	movf	0x76,W
	btfsc	STATUS,Z
	goto	L_05C9
	rlf	0x78,F
	clrf	0x72
	bsf	0x71,7
	return
L_05C9:
	clrf	0x70
	clrf	0x71
	clrf	0x72
	retlw	0x00		;b'0000 0000',' ',.00
L_05CD:
	bcf	0x78,1
	rlf	0x74,W
	rlf	0x75,W
	movwf	0x77
	movf	0x77,W
	btfsc	STATUS,Z
	goto	L_05D9
	btfsc	STATUS,C
	bsf	0x78,1
	clrf	0x75
	bsf	0x74,7
	return
L_05D9:
	clrf	0x77
	clrf	0x73
	clrf	0x74
	clrf	0x75
	return
L_05DE:
	movf	0x76,W
	btfsc	STATUS,Z
	goto	L_05C9
	bcf	0x71,7
	rrf	0x78,F
	rrf	0x76,W
	movwf	0x72
	btfsc	STATUS,C
	bsf	0x71,7
	goto	L_05B2
L_05E8:
	movf	0x76,F
	btfss	STATUS,Z
	goto	L_05FC
L_05EB:
	clrf	0x70
	clrf	0x71
	clrf	0x72
	goto	L_05B2
L_05EF:
	decf	0x72,W
	btfsc	STATUS,Z
	incf	0x70,F
	btfsc	STATUS,Z
	incf	0x71,F
	btfsc	STATUS,Z
	incf	0x72,F
	bcf	STATUS,C
	rrf	0x72,F
	rrf	0x71,F
	rrf	0x70,F
	incf	0x76,F
	goto	L_05E8
L_05FC:
	movf	0x72,F
	btfss	STATUS,Z
	goto	L_05EF
	movf	0x70,W
	iorwf	0x71,W
	btfsc	STATUS,Z
	goto	L_05EB
L_0603:
	btfsc	0x71,7
	goto	L_05DE
	decf	0x76,F
	btfsc	STATUS,Z
	goto	L_05EB
	bcf	STATUS,C
	rlf	0x70,F
	rlf	0x71,F
	goto	L_0603
L_060C:
	movlw	0x80		;b'1000 0000','€',.128
	xorwf	0x75,F
L_060E:
	movf	INDF,W
	movwf	0x70
	incf	FSR,F
	movf	INDF,W
	movwf	0x71
	incf	FSR,F
	movf	INDF,W
	movwf	0x72
	goto	L_0632
L_0617:
	movf	0x76,W
	subwf	0x77,W
	btfss	STATUS,C
	goto	L_0626
L_061B:
	btfsc	STATUS,Z
	return
	bcf	STATUS,C
	rrf	0x72,F
	rrf	0x71,F
	rrf	0x70,F
	incf	0x76,F
	movf	0x76,W
	subwf	0x77,W
	goto	L_061B
L_0625:
	bcf	STATUS,C
L_0626:
	rrf	0x75,F
	rrf	0x74,F
	rrf	0x73,F
	incf	0x77,F
	movf	0x76,W
	xorwf	0x77,W
	btfsc	STATUS,Z
	return
	goto	L_0625
	movlw	0x80		;b'1000 0000','€',.128
	xorwf	0x75,F
	clrf	FSR
L_0632:
	call	L_05BE
	call	L_05CD
	call	L_0617
	btfss	0x78,0
	goto	L_063F
	comf	0x70,F
	comf	0x71,F
	comf	0x72,F
	incf	0x70,F
	btfsc	STATUS,Z
	incf	0x71,F
	btfsc	STATUS,Z
	incf	0x72,F
L_063F:
	btfss	0x78,1
	goto	L_0649
	comf	0x73,F
	comf	0x74,F
	comf	0x75,F
	incf	0x73,F
	btfsc	STATUS,Z
	incf	0x74,F
	btfsc	STATUS,Z
	incf	0x75,F
L_0649:
	movf	0x73,W
	addwf	0x70,F
	movf	0x74,W
	btfsc	STATUS,C
	incfsz	0x74,W
	addwf	0x71,F
	movf	0x75,W
	btfsc	STATUS,C
	incfsz	0x75,W
	addwf	0x72,F
	clrf	0x78
	btfss	0x72,7
	goto	L_05E8
	comf	0x70,F
	comf	0x71,F
	comf	0x72,F
	incf	0x70,F
	btfsc	STATUS,Z
	incf	0x71,F
	btfsc	STATUS,Z
	incf	0x72,F
	bsf	0x78,0
	goto	L_05E8
L_0660:
	movf	0x72,W
	xorwf	0x75,W
	andlw	0x80		;b'1000 0000','€',.128
	btfsc	STATUS,Z
	goto	L_0669
	rlf	0x75,W
	movf	0x75,W
	iorlw	0x01		;b'0000 0001',' ',.01
	return
L_0669:
	bcf	0x72,7
	movf	0x75,W
	andlw	0x7F		;b'0111 1111','',.127
	subwf	0x72,W
	btfss	STATUS,Z
	goto	L_0677
	movf	0x74,W
	subwf	0x71,W
	btfss	STATUS,Z
	goto	L_0677
	movf	0x73,W
	subwf	0x70,W
	btfsc	STATUS,Z
	return
L_0677:
	movf	STATUS,W
	iorlw	0x02		;b'0000 0010',' ',.02
	btfsc	0x75,7
	xorlw	0x01		;b'0000 0001',' ',.01
	movwf	STATUS
	btfsc	STATUS,C
	iorlw	0x80		;b'1000 0000','€',.128
	return
L_067F:
	clrf	FSR
	call	L_05BE
	call	L_05CD
	clrf	0x79
	clrf	0x7A
	clrf	0x7B
	movlw	0x07		;b'0000 0111',' ',.07
	movwf	0x75
L_0687:
	bcf	STATUS,C
	rrf	0x74,F
	rrf	0x73,F
	btfss	STATUS,C
	goto	L_0697
	movf	0x70,W
	addwf	0x79,F
	movf	0x71,W
	btfsc	STATUS,C
	incfsz	0x71,W
	addwf	0x7A,F
	movf	0x72,W
	btfsc	STATUS,C
	incfsz	0x72,W
	addwf	0x7B,F
	bcf	STATUS,C
L_0697:
	rlf	0x70,F
	rlf	0x71,F
	rlf	0x72,F
	decfsz	0x75,F
	goto	L_0687
	movlw	0x09		;b'0000 1001',' ',.09
	movwf	0x75
	goto	L_06A3
L_069F:
	bcf	STATUS,C
	rrf	0x7B,F
	rrf	0x7A,F
	rrf	0x79,F
L_06A3:
	bcf	STATUS,C
	rrf	0x74,F
	rrf	0x73,F
	btfss	STATUS,C
	goto	L_06B2
	movf	0x70,W
	addwf	0x79,F
	movf	0x71,W
	btfsc	STATUS,C
	incfsz	0x71,W
	addwf	0x7A,F
	movf	0x72,W
	btfsc	STATUS,C
	incfsz	0x72,W
	addwf	0x7B,F
L_06B2:
	decfsz	0x75,F
	goto	L_069F
	rrf	0x78,W
	xorwf	0x78,F
	movf	0x79,W
	movwf	0x70
	movf	0x7A,W
	movwf	0x71
	movf	0x7B,W
	movwf	0x72
	movlw	0x7A		;b'0111 1010','z',.122
	addwf	0x77,W
	addwf	0x76,F
	goto	L_05E8
L_06C0:
	clrf	FSR
	call	L_05BE
	clrf	0x73
	movlw	0x82		;b'1000 0010','‚',.130
	addwf	0x76,F
	btfsc	0x76,7
	goto	L_05C9
	movlw	0xF0		;b'1111 0000','ğ',.240
	addwf	0x76,F
	btfsc	0x76,7
	goto	L_06DC
	movlw	0x18		;b'0001 1000','',.24
	subwf	0x76,W
	btfsc	STATUS,C
	goto	L_05C9
L_06CF:
	movf	0x76,F
	btfss	STATUS,Z
	goto	L_06D5
L_06D2:
	btfsc	0x78,0
	call	L_0739
	return
L_06D5:
	decf	0x76,F
	bcf	STATUS,C
	rlf	0x70,F
	rlf	0x71,F
	rlf	0x72,F
	rlf	0x73,F
	goto	L_06CF
L_06DC:
	bcf	STATUS,C
	rrf	0x72,F
	rrf	0x71,F
	rrf	0x70,F
	incfsz	0x76,F
	goto	L_06DC
	goto	L_06D2
L_06E3:
	btfss	0x73,7
	goto	L_06E8
	bsf	0x78,0
	call	L_0739
	goto	L_06E9
L_06E8:
	clrf	0x78
L_06E9:
	movlw	0x8E		;b'1000 1110','',.142
	movwf	0x76
	clrf	FSR
L_06EC:
	movf	0x73,F
	btfsc	STATUS,Z
	goto	L_05E8
	bcf	STATUS,C
	rrf	0x73,F
	rrf	0x72,F
	rrf	0x71,F
	rrf	0x70,F
	incf	0x76,F
	goto	L_06EC
	clrf	0x72
	btfsc	0x71,7
	decf	0x72,F
	movf	0x72,W
	movwf	0x73
	goto	L_06E3
L_06FC:
	clrf	0x72
	clrf	0x73
	goto	L_06E8
L_06FF:
	clrf	0x76
	clrf	0x74
	clrf	0x75
	movf	0x72,W
	iorwf	0x73,W
	btfss	STATUS,Z
	goto	L_0709
	clrf	0x70
	clrf	0x71
	retlw	0x00		;b'0000 0000',' ',.00
L_0709:
	movlw	0x1F		;b'0001 1111','',.31
	iorwf	0x76,F
	bcf	STATUS,C
L_070C:
	incf	0x76,F
	rlf	0x72,F
	rlf	0x73,F
	btfss	STATUS,C
	goto	L_070C
L_0711:
	rrf	0x73,F
	rrf	0x72,F
	movf	0x73,W
	subwf	0x71,W
	btfss	STATUS,Z
	goto	L_0719
	movf	0x72,W
	subwf	0x70,W
L_0719:
	btfss	STATUS,C
	goto	L_0721
	movf	0x72,W
	subwf	0x70,F
	movf	0x73,W
	btfss	STATUS,C
	incf	0x73,W
	subwf	0x71,F
L_0721:
	rlf	0x74,F
	rlf	0x75,F
	decfsz	0x76,F
	btfsc	0x76,5
	goto	L_0711
	btfss	0x76,7
	goto	L_072D
	comf	0x74,F
	incf	0x74,F
	btfsc	STATUS,Z
	decf	0x75,F
	comf	0x75,F
L_072D:
	movf	0x74,W
	movwf	0x72
	movf	0x75,W
	movwf	0x73
	btfss	0x76,6
	retlw	0x00		;b'0000 0000',' ',.00
	comf	0x70,F
	incf	0x70,F
	btfsc	STATUS,Z
	decf	0x71,F
	comf	0x71,F
	retlw	0x00		;b'0000 0000',' ',.00
L_0739:
	bcf	STATUS,C
	movlw	0xFF		;b'1111 1111','ÿ',.255
	addwf	0x70,F
	comf	0x70,F
	btfss	STATUS,C
	addwf	0x71,F
	comf	0x71,F
	btfss	STATUS,C
	addwf	0x72,F
	comf	0x72,F
	btfss	STATUS,C
	addwf	0x73,F
	comf	0x73,F
	return
L_0747:
	clrf	FSR
	bcf	STATUS,RP0
	bcf	STATUS,RP1
	clrf	0x6E
	clrf	0x78
	clrf	0x79
	clrf	0x7A
	clrf	0x7B
	movf	0x74,W
	iorwf	0x75,W
	iorwf	0x76,W
	iorwf	0x77,W
	btfsc	STATUS,Z
	goto	L_0758
	movlw	0xC0		;b'1100 0000','À',.192
	andwf	0x6E,F
	goto	L_0763
L_0758:
	clrf	0x70
	clrf	0x71
	clrf	0x72
	clrf	0x73
	goto	L_07F1
L_075D:
	bcf	STATUS,C
	rlf	0x74,F
	rlf	0x75,F
	rlf	0x76,F
	rlf	0x77,F
	incf	0x6E,F
L_0763:
	btfss	0x77,7
	goto	L_075D
	incf	0x6E,F
L_0766:
	bcf	STATUS,C
	rlf	0x78,F
	rlf	0x79,F
	rlf	0x7A,F
	rlf	0x7B,F
	movf	0x77,W
	subwf	0x73,W
	btfss	STATUS,Z
	goto	L_0779
	movf	0x76,W
	subwf	0x72,W
	btfss	STATUS,Z
	goto	L_0779
	movf	0x75,W
	subwf	0x71,W
	btfss	STATUS,Z
	goto	L_0779
	movf	0x74,W
	subwf	0x70,W
L_0779:
	btfss	STATUS,C
	goto	L_078B
	bsf	0x78,0
	movf	0x74,W
	subwf	0x70,F
	movf	0x75,W
	btfss	STATUS,C
	incfsz	0x75,W
	subwf	0x71,F
	movf	0x76,W
	btfss	STATUS,C
	incfsz	0x76,W
	subwf	0x72,F
	movf	0x77,W
	btfss	STATUS,C
	incfsz	0x77,W
	subwf	0x73,F
	bcf	STATUS,C
L_078B:
	rrf	0x77,F
	rrf	0x76,F
	rrf	0x75,F
	rrf	0x74,F
	decf	0x6E,F
	movf	0x6E,W
	andlw	0x3F		;b'0011 1111','?',.63
	btfss	STATUS,Z
	goto	L_0766
	btfss	0x6E,6
	goto	L_07A3
	bcf	STATUS,C
	movlw	0xFF		;b'1111 1111','ÿ',.255
	addwf	0x70,F
	comf	0x70,F
	btfss	STATUS,C
	addwf	0x71,F
	comf	0x71,F
	btfss	STATUS,C
	addwf	0x72,F
	comf	0x72,F
	btfss	STATUS,C
	addwf	0x73,F
	comf	0x73,F
L_07A3:
	movf	0x70,W
	movwf	0x74
	movf	0x71,W
	movwf	0x75
	movf	0x72,W
	movwf	0x76
	movf	0x73,W
	movwf	0x77
	movf	0x78,W
	movwf	0x70
	movf	0x79,W
	movwf	0x71
	movf	0x7A,W
	movwf	0x72
	movf	0x7B,W
	movwf	0x73
	btfss	0x6E,7
	goto	L_07F1
	bcf	STATUS,C
	movlw	0xFF		;b'1111 1111','ÿ',.255
	addwf	0x70,F
	comf	0x70,F
	btfss	STATUS,C
	addwf	0x71,F
	comf	0x71,F
	btfss	STATUS,C
	addwf	0x72,F
	comf	0x72,F
	btfss	STATUS,C
	addwf	0x73,F
	comf	0x73,F
	goto	L_07F1
L_07C3:
	clrf	FSR
	movf	0x70,W
	movwf	0x78
	movf	0x71,W
	movwf	0x79
	movf	0x72,W
	movwf	0x7A
	movf	0x73,W
	movwf	0x7B
	clrf	0x72
	clrf	0x73
	clrf	0x70
	clrf	0x71
L_07D0:
	bcf	STATUS,C
	rrf	0x7B,F
	rrf	0x7A,F
	rrf	0x79,F
	rrf	0x78,F
	btfss	STATUS,C
	goto	L_07E5
	movf	0x74,W
	addwf	0x70,F
	movf	0x75,W
	btfsc	STATUS,C
	incfsz	0x75,W
	addwf	0x71,F
	movf	0x76,W
	btfsc	STATUS,C
	incfsz	0x76,W
	addwf	0x72,F
	movf	0x77,W
	btfsc	STATUS,C
	incfsz	0x77,W
	addwf	0x73,F
L_07E5:
	movf	0x78,W
	iorwf	0x79,W
	iorwf	0x7A,W
	iorwf	0x7B,W
	btfsc	STATUS,Z
	goto	L_07F1
	bcf	STATUS,C
	rlf	0x74,F
	rlf	0x75,F
	rlf	0x76,F
	rlf	0x77,F
	goto	L_07D0
L_07F1:
	movf	FSR,F
	btfsc	STATUS,Z
	retlw	0x00		;b'0000 0000',' ',.00
	movf	0x73,W
	movwf	INDF
	decf	FSR,F
	movf	0x72,W
	movwf	INDF
	decf	FSR,F
	movf	0x71,W
	movwf	INDF
	decf	FSR,F
	movf	0x70,W
	movwf	INDF
	retlw	0x00		;b'0000 0000',' ',.00
L_0800:
	addwf	PCL,F
	retlw	0x6E		;b'0110 1110','n',.110
	retlw	0x6C		;b'0110 1100','l',.108
	retlw	0x6A		;b'0110 1010','j',.106
	retlw	0x68		;b'0110 1000','h',.104
	retlw	0x64		;b'0110 0100','d',.100
	retlw	0x63		;b'0110 0011','c',.99
	retlw	0x62		;b'0110 0010','b',.98
	retlw	0x61		;b'0110 0001','a',.97
	retlw	0x5E		;b'0101 1110','^',.94
	retlw	0x5C		;b'0101 1100','\',.92
	retlw	0x5B		;b'0101 1011','[',.91
	retlw	0x59		;b'0101 1001','Y',.89
	retlw	0x58		;b'0101 1000','X',.88
	retlw	0x57		;b'0101 0111','W',.87
	retlw	0x55		;b'0101 0101','U',.85
	retlw	0x54		;b'0101 0100','T',.84
	retlw	0x53		;b'0101 0011','S',.83
	retlw	0x52		;b'0101 0010','R',.82
	retlw	0x50		;b'0101 0000','P',.80
	retlw	0x4F		;b'0100 1111','O',.79
	retlw	0x4E		;b'0100 1110','N',.78
	retlw	0x4D		;b'0100 1101','M',.77
	retlw	0x4C		;b'0100 1100','L',.76
	retlw	0x4B		;b'0100 1011','K',.75
	retlw	0x4A		;b'0100 1010','J',.74
	retlw	0x49		;b'0100 1001','I',.73
	retlw	0x48		;b'0100 1000','H',.72
	retlw	0x47		;b'0100 0111','G',.71
	retlw	0x46		;b'0100 0110','F',.70
	retlw	0x45		;b'0100 0101','E',.69
	retlw	0x44		;b'0100 0100','D',.68
	retlw	0x43		;b'0100 0011','C',.67
	retlw	0x42		;b'0100 0010','B',.66
	retlw	0x41		;b'0100 0001','A',.65
	retlw	0x40		;b'0100 0000','@',.64
	retlw	0x3F		;b'0011 1111','?',.63
	retlw	0x3E		;b'0011 1110','>',.62
	retlw	0x3D		;b'0011 1101','=',.61
	retlw	0x3C		;b'0011 1100','<',.60
	retlw	0x3C		;b'0011 1100','<',.60
	retlw	0x3B		;b'0011 1011',';',.59
	retlw	0x3A		;b'0011 1010',':',.58
	retlw	0x39		;b'0011 1001','9',.57
	retlw	0x39		;b'0011 1001','9',.57
	retlw	0x38		;b'0011 1000','8',.56
	retlw	0x37		;b'0011 0111','7',.55
	retlw	0x37		;b'0011 0111','7',.55
	retlw	0x36		;b'0011 0110','6',.54
	retlw	0x36		;b'0011 0110','6',.54
	retlw	0x35		;b'0011 0101','5',.53
	retlw	0x34		;b'0011 0100','4',.52
	retlw	0x34		;b'0011 0100','4',.52
	retlw	0x33		;b'0011 0011','3',.51
	retlw	0x32		;b'0011 0010','2',.50
	retlw	0x32		;b'0011 0010','2',.50
	retlw	0x31		;b'0011 0001','1',.49
	retlw	0x31		;b'0011 0001','1',.49
	retlw	0x30		;b'0011 0000','0',.48
	retlw	0x30		;b'0011 0000','0',.48
	retlw	0x2F		;b'0010 1111','/',.47
	retlw	0x2F		;b'0010 1111','/',.47
	retlw	0x2E		;b'0010 1110','.',.46
	retlw	0x2D		;b'0010 1101','-',.45
	retlw	0x2D		;b'0010 1101','-',.45
	retlw	0x2C		;b'0010 1100',',',.44
	retlw	0x2C		;b'0010 1100',',',.44
	retlw	0x2B		;b'0010 1011','+',.43
	retlw	0x2B		;b'0010 1011','+',.43
	retlw	0x2A		;b'0010 1010','*',.42
	retlw	0x2A		;b'0010 1010','*',.42
	retlw	0x29		;b'0010 1001',')',.41
	retlw	0x29		;b'0010 1001',')',.41
	retlw	0x28		;b'0010 1000','(',.40
	retlw	0x28		;b'0010 1000','(',.40
	retlw	0x27		;b'0010 0111',''',.39
	retlw	0x27		;b'0010 0111',''',.39
	retlw	0x26		;b'0010 0110','&',.38
	retlw	0x26		;b'0010 0110','&',.38
	retlw	0x25		;b'0010 0101','%',.37
	retlw	0x25		;b'0010 0101','%',.37
	retlw	0x25		;b'0010 0101','%',.37
	retlw	0x24		;b'0010 0100','$',.36
	retlw	0x24		;b'0010 0100','$',.36
	retlw	0x23		;b'0010 0011','#',.35
	retlw	0x23		;b'0010 0011','#',.35
	retlw	0x22		;b'0010 0010','"',.34
	retlw	0x22		;b'0010 0010','"',.34
	retlw	0x21		;b'0010 0001','!',.33
	retlw	0x21		;b'0010 0001','!',.33
	retlw	0x20		;b'0010 0000',' ',.32
	retlw	0x20		;b'0010 0000',' ',.32
	retlw	0x20		;b'0010 0000',' ',.32
	retlw	0x1F		;b'0001 1111','',.31
	retlw	0x1F		;b'0001 1111','',.31
	retlw	0x1E		;b'0001 1110','',.30
	retlw	0x1E		;b'0001 1110','',.30
	retlw	0x1D		;b'0001 1101','',.29
	retlw	0x1D		;b'0001 1101','',.29
	retlw	0x1D		;b'0001 1101','',.29
	retlw	0x1C		;b'0001 1100','',.28
	retlw	0x1C		;b'0001 1100','',.28
	retlw	0x1B		;b'0001 1011','',.27
	retlw	0x1B		;b'0001 1011','',.27
	retlw	0x1B		;b'0001 1011','',.27
	retlw	0x1A		;b'0001 1010','',.26
	retlw	0x1A		;b'0001 1010','',.26
	retlw	0x19		;b'0001 1001','',.25
	retlw	0x19		;b'0001 1001','',.25
	retlw	0x19		;b'0001 1001','',.25
	retlw	0x18		;b'0001 1000','',.24
	retlw	0x18		;b'0001 1000','',.24
	retlw	0x17		;b'0001 0111','',.23
	retlw	0x17		;b'0001 0111','',.23
	retlw	0x16		;b'0001 0110','',.22
	retlw	0x16		;b'0001 0110','',.22
	retlw	0x16		;b'0001 0110','',.22
	retlw	0x15		;b'0001 0101','',.21
	retlw	0x15		;b'0001 0101','',.21
	retlw	0x14		;b'0001 0100','',.20
	retlw	0x14		;b'0001 0100','',.20
	retlw	0x14		;b'0001 0100','',.20
	retlw	0x13		;b'0001 0011','',.19
	retlw	0x13		;b'0001 0011','',.19
	retlw	0x13		;b'0001 0011','',.19
	retlw	0x12		;b'0001 0010','',.18
	retlw	0x12		;b'0001 0010','',.18
	retlw	0x11		;b'0001 0001','',.17
	retlw	0x11		;b'0001 0001','',.17
	retlw	0x11		;b'0001 0001','',.17
	retlw	0x10		;b'0001 0000',' ',.16
	retlw	0x10		;b'0001 0000',' ',.16
	retlw	0x0F		;b'0000 1111',' ',.15
	retlw	0x0F		;b'0000 1111',' ',.15
	retlw	0x0F		;b'0000 1111',' ',.15
	retlw	0x0E		;b'0000 1110',' ',.14
	retlw	0x0E		;b'0000 1110',' ',.14
	retlw	0x0D		;b'0000 1101',' ',.13
	retlw	0x0D		;b'0000 1101',' ',.13
	retlw	0x0D		;b'0000 1101',' ',.13
	retlw	0x0C		;b'0000 1100',' ',.12
	retlw	0x0C		;b'0000 1100',' ',.12
	retlw	0x0B		;b'0000 1011',' ',.11
	retlw	0x0B		;b'0000 1011',' ',.11
	retlw	0x0B		;b'0000 1011',' ',.11
	retlw	0x0A		;b'0000 1010',' ',.10
	retlw	0x0A		;b'0000 1010',' ',.10
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
L_08E0:
	movlw	0xF0		;b'1111 0000','ğ',.240
	clrf	STATUS
	movwf	0x69
	movlw	0x0A		;b'0000 1010',' ',.10
	movwf	0x6A
	goto	L_00E8
L_08E6:
	nop
	clrwdt
	movlw	0xFF		;b'1111 1111','ÿ',.255
	addwf	0x69,F
	btfss	STATUS,C
	decf	0x6A,F
	movf	0x6A,W
	iorwf	0x69,W
	btfsc	STATUS,Z
	return
	goto	L_08E6
L_08F1:
	movlw	0x64		;b'0110 0100','d',.100
	clrf	STATUS
	movwf	0x6B
	movlw	0x19		;b'0001 1001','',.25
	movwf	0x6C
	goto	L_08F9
L_08F7:
	nop
	clrwdt
L_08F9:
	movlw	0xFF		;b'1111 1111','ÿ',.255
	addwf	0x6B,F
	btfss	STATUS,C
	decf	0x6C,F
	movf	0x6C,W
	iorwf	0x6B,W
	btfsc	STATUS,Z
	return
	goto	L_08F7
L_0902:
	bsf	STATUS,RP0
	bcf	STATUS,RP1
	movf	0x31,F
	btfsc	STATUS,Z
	goto	L_0970
	clrwdt
	goto	L_0956
L_0909:
	call	L_08F1
	bsf	STATUS,RP0
	clrf	0x4F
	incf	0x4F,F
	clrf	0x50
	call	L_0AA9
	call	L_08F1
	movlw	0x02		;b'0000 0010',' ',.02
	bsf	STATUS,RP0
	movwf	0x4F
	clrf	0x50
	call	L_0AA9
	call	L_08F1
	movlw	0x04		;b'0000 0100',' ',.04
	bsf	STATUS,RP0
	movwf	0x4F
	clrf	0x50
	call	L_0AA9
	call	L_08F1
	movlw	0x08		;b'0000 1000',' ',.08
	bsf	STATUS,RP0
	movwf	0x4F
	clrf	0x50
	call	L_0AA9
	call	L_08F1
	movlw	0x10		;b'0001 0000',' ',.16
	bsf	STATUS,RP0
	movwf	0x4F
	clrf	0x50
	call	L_0AA9
	call	L_08F1
	movlw	0x20		;b'0010 0000',' ',.32
	bsf	STATUS,RP0
	movwf	0x4F
	clrf	0x50
	call	L_0AA9
	call	L_08F1
	movlw	0x40		;b'0100 0000','@',.64
	bsf	STATUS,RP0
	movwf	0x4F
	clrf	0x50
	call	L_0AA9
	call	L_08F1
	movlw	0x20		;b'0010 0000',' ',.32
	bsf	STATUS,RP0
	movwf	0x4F
	clrf	0x50
	call	L_0AA9
	call	L_08F1
	movlw	0x10		;b'0001 0000',' ',.16
	bsf	STATUS,RP0
	movwf	0x4F
	clrf	0x50
	call	L_0AA9
	call	L_08F1
	movlw	0x08		;b'0000 1000',' ',.08
	bsf	STATUS,RP0
	movwf	0x4F
	clrf	0x50
	call	L_0AA9
	call	L_08F1
	movlw	0x04		;b'0000 0100',' ',.04
	bsf	STATUS,RP0
	movwf	0x4F
	clrf	0x50
	call	L_0AA9
	call	L_08F1
	movlw	0x02		;b'0000 0010',' ',.02
	bsf	STATUS,RP0
	movwf	0x4F
	clrf	0x50
	call	L_0AA9
	bsf	STATUS,RP0
	clrf	0x4F
	incf	0x4F,F
	clrf	0x50
	call	L_0AA9
L_0956:
	bcf	STATUS,RP0
	btfss	PORTB,1
	goto	L_095B
	btfsc	PORTB,2
	goto	L_0909
L_095B:
	btfss	PORTB,1
	goto	L_095F
	btfsc	PORTB,2
	goto	L_0970
L_095F:
	clrf	0x32
	bsf	STATUS,RP0
	clrf	0x28
	incf	0x28,F
	clrf	0x31
	movlw	0x07		;b'0000 0111',' ',.07
	bcf	STATUS,RP0
	movwf	0x2D
	clrf	0x2E
	call	L_0CB8
	bsf	STATUS,RP0
	clrf	0x4F
	clrf	0x50
	call	L_0AA9
	call	L_0F91
	bcf	PCLATH,4
	bsf	PCLATH,3
L_0970:
	bcf	STATUS,RP0
	return
L_0972:
	call	L_08F1
	call	L_08F1
	call	L_08F1
	call	L_08F1
	call	L_08F1
	call	L_08F1
	call	L_08F1
	call	L_08F1
	call	L_08F1
	call	L_08F1
	call	L_08F1
	goto	L_08F1
L_097E:
	movlw	0x64		;b'0110 0100','d',.100
	clrf	STATUS
	movwf	0x6C
	goto	L_0984
L_0982:
	nop
	clrwdt
L_0984:
	decfsz	0x6C,F
	goto	L_0982
	return
L_0987:
	bsf	STATUS,RP0
	bcf	STATUS,RP1
	clrf	0x4F
	clrf	0x50
	bcf	STATUS,RP0
	decfsz	0x32,W
	goto	L_0992
	bsf	STATUS,RP0
	clrf	0x4F
	incf	0x4F,F
	clrf	0x50
L_0992:
	bcf	STATUS,RP0
	movf	0x32,W
	xorlw	0x02		;b'0000 0010',' ',.02
	btfss	STATUS,Z
	goto	L_099B
	movlw	0x03		;b'0000 0011',' ',.03
	bsf	STATUS,RP0
	movwf	0x4F
	clrf	0x50
L_099B:
	bcf	STATUS,RP0
	movf	0x32,W
	xorlw	0x03		;b'0000 0011',' ',.03
	btfss	STATUS,Z
	goto	L_09A4
	movlw	0x07		;b'0000 0111',' ',.07
	bsf	STATUS,RP0
	movwf	0x4F
	clrf	0x50
L_09A4:
	bcf	STATUS,RP0
	movf	0x32,W
	xorlw	0x04		;b'0000 0100',' ',.04
	btfss	STATUS,Z
	goto	L_09AD
	movlw	0x0F		;b'0000 1111',' ',.15
	bsf	STATUS,RP0
	movwf	0x4F
	clrf	0x50
L_09AD:
	bcf	STATUS,RP0
	movf	0x32,W
	xorlw	0x05		;b'0000 0101',' ',.05
	btfss	STATUS,Z
	goto	L_09B6
	movlw	0x1F		;b'0001 1111','',.31
	bsf	STATUS,RP0
	movwf	0x4F
	clrf	0x50
L_09B6:
	bcf	STATUS,RP0
	movf	0x32,W
	xorlw	0x06		;b'0000 0110',' ',.06
	btfss	STATUS,Z
	goto	L_09BF
	movlw	0x3F		;b'0011 1111','?',.63
	bsf	STATUS,RP0
	movwf	0x4F
	clrf	0x50
L_09BF:
	bcf	STATUS,RP0
	movf	0x32,W
	xorlw	0x07		;b'0000 0111',' ',.07
	btfss	STATUS,Z
	goto	L_09C8
	movlw	0x7F		;b'0111 1111','',.127
	bsf	STATUS,RP0
	movwf	0x4F
	clrf	0x50
L_09C8:
	bsf	STATUS,RP0
	movf	0x3D,W
	xorlw	0x02		;b'0000 0010',' ',.02
	btfss	STATUS,Z
	goto	L_09D1
	movlw	0x80		;b'1000 0000','€',.128
	iorwf	0x4F,F
	movlw	0x01		;b'0000 0001',' ',.01
	iorwf	0x50,F
L_09D1:
	decfsz	0x3D,W
	goto	L_09D4
	bsf	0x50,0
L_09D4:
	movf	0x3D,W
	xorlw	0x03		;b'0000 0011',' ',.03
	btfsc	STATUS,Z
	bsf	0x4F,7
	movf	0x3D,F
	bcf	STATUS,RP0
	btfss	STATUS,Z
	return
	movf	0x32,W
	xorlw	0x08		;b'0000 1000',' ',.08
	bsf	STATUS,RP0
	btfsc	STATUS,Z
	goto	L_09F2
	movf	0x21,F
	btfsc	STATUS,Z
	goto	L_09E6
	bsf	0x50,0
	goto	L_09E9
L_09E6:
	movlw	0x7F		;b'0111 1111','',.127
	andwf	0x4F,F
	clrf	0x50
L_09E9:
	bcf	STATUS,RP0
	movf	0x32,F
	btfss	STATUS,Z
	goto	L_09F3
	bsf	STATUS,RP0
	clrf	0x4F
	movlw	0x01		;b'0000 0001',' ',.01
	movwf	0x50
	goto	L_09F3
L_09F2:
	bsf	0x50,0
L_09F3:
	bcf	STATUS,RP0
	return
L_09F5:
	call	L_0987
	movlw	0x0C		;b'0000 1100',' ',.12
	movwf	0x6A
	bcf	PORTD,0
	goto	L_0A0A
L_09FA:
	bsf	STATUS,RP0
	btfss	0x50,3
	goto	L_0A00
	bcf	STATUS,RP0
	bsf	PORTD,0
	goto	L_0A02
L_0A00:
	bcf	STATUS,RP0
	bcf	PORTD,0
L_0A02:
	bcf	STATUS,C
	bsf	STATUS,RP0
	rlf	0x4F,F
	rlf	0x50,F
	call	L_097E
	bsf	TRISD,1
	call	L_097E
	bcf	TRISD,1
L_0A0A:
	decf	0x6A,F
	incfsz	0x6A,W
	goto	L_09FA
	bsf	TRISD,0
	return
L_0A0F:
	movlw	0x66		;b'0110 0110','f',.102
	clrf	STATUS
	movwf	0x69
	movlw	0x08		;b'0000 1000',' ',.08
	movwf	0x6A
	goto	L_0A16
L_0A15:
	clrwdt
L_0A16:
	movlw	0xFF		;b'1111 1111','ÿ',.255
	addwf	0x69,F
	btfss	STATUS,C
	decf	0x6A,F
	movf	0x6A,W
	iorwf	0x69,W
	btfsc	STATUS,Z
	return
	goto	L_0A15
L_0A1F:
	bsf	STATUS,RP0
	bcf	STATUS,RP1
	movf	0x27,F
	bcf	STATUS,RP0
	btfss	STATUS,Z
	return
	bsf	PORTD,6
	movf	PORTB,W
	andlw	0x06		;b'0000 0110',' ',.06
	movwf	0x34
	clrf	0x2B
	xorwf	0x33,W
	btfsc	STATUS,Z
	goto	L_0A30
	call	L_0A0F
	clrf	0x2B
	incf	0x2B,F
L_0A30:
	btfsc	PORTB,1
	btfss	PORTB,2
	goto	L_0A37
	clrf	0x3A
	clrf	0x3B
	clrf	0x3C
	clrf	0x3D
L_0A37:
	btfsc	PORTB,1
	goto	L_0A61
	movf	0x2B,F
	btfsc	STATUS,Z
	goto	L_0A84
	bsf	STATUS,RP0
	movf	0x31,F
	btfsc	STATUS,Z
	goto	L_0A44
	clrf	0x28
	incf	0x28,F
	bcf	STATUS,RP0
	clrf	0x32
L_0A44:
	bcf	STATUS,RP0
	movf	0x2C,F
	btfsc	STATUS,Z
	goto	L_0A4B
	clrf	0x32
	bcf	PORTD,2
	bcf	PORTD,3
L_0A4B:
	clrf	0x3A
	clrf	0x3B
	bsf	STATUS,RP0
	movf	0x3A,F
	btfsc	STATUS,Z
	goto	L_0A58
	clrf	0x3A
	bcf	STATUS,RP0
	clrf	0x32
	incf	0x32,F
	clrf	0x35
	bsf	PORTD,5
	bsf	PORTD,3
L_0A58:
	bcf	STATUS,RP0
	incf	0x32,F
	movlw	0x08		;b'0000 1000',' ',.08
	subwf	0x32,W
	btfss	STATUS,C
	goto	L_0A83
	movlw	0x07		;b'0000 0111',' ',.07
	movwf	0x32
	goto	L_0A83
L_0A61:
	btfsc	PORTB,2
	goto	L_0A84
	movf	0x2B,F
	btfsc	STATUS,Z
	goto	L_0A84
	bsf	STATUS,RP0
	movf	0x31,F
	btfsc	STATUS,Z
	goto	L_0A70
	clrf	0x28
	incf	0x28,F
	bcf	STATUS,RP0
	clrf	0x32
	bcf	PORTD,2
	bcf	PORTD,3
L_0A70:
	bcf	STATUS,RP0
	movf	0x2C,F
	btfsc	STATUS,Z
	goto	L_0A77
	clrf	0x32
	bcf	PORTD,2
	bcf	PORTD,3
L_0A77:
	clrf	0x3A
	clrf	0x3B
	bsf	STATUS,RP0
	movf	0x3A,F
	btfss	STATUS,Z
	goto	L_0A84
	movlw	0x02		;b'0000 0010',' ',.02
	bcf	STATUS,RP0
	subwf	0x32,W
	btfss	STATUS,C
	goto	L_0A84
	decf	0x32,F
L_0A83:
	call	L_09F5
L_0A84:
	bcf	STATUS,RP0
	movf	0x2B,F
	btfss	STATUS,Z
	goto	L_0AA6
	btfss	PORTB,1
	goto	L_0A8C
	btfsc	PORTB,2
	goto	L_0AA6
L_0A8C:
	movf	0x3B,W
	movwf	0x71
	movf	0x3A,W
	movwf	0x70
	incf	0x3A,F
	btfsc	STATUS,Z
	incf	0x3B,F
	movlw	0x00		;b'0000 0000',' ',.00
	subwf	0x71,W
	movlw	0x3D		;b'0011 1101','=',.61
	btfsc	STATUS,Z
	subwf	0x70,W
	btfss	STATUS,C
	goto	L_0AA6
	bsf	STATUS,RP0
	movf	0x3A,F
	btfsc	STATUS,Z
	goto	L_0AA3
	clrf	0x3A
	bcf	STATUS,RP0
	clrf	0x32
	bcf	PORTD,5
	bcf	PORTD,3
L_0AA3:
	call	L_0F91
	bcf	PCLATH,4
	bsf	PCLATH,3
L_0AA6:
	movf	0x34,W
	movwf	0x33
	return
L_0AA9:
	movlw	0x0C		;b'0000 1100',' ',.12
	clrf	STATUS
	movwf	0x6B
	bcf	PORTD,0
	goto	L_0ABE
L_0AAE:
	bsf	STATUS,RP0
	btfss	0x50,3
	goto	L_0AB4
	bcf	STATUS,RP0
	bsf	PORTD,0
	goto	L_0AB6
L_0AB4:
	bcf	STATUS,RP0
	bcf	PORTD,0
L_0AB6:
	bcf	STATUS,C
	bsf	STATUS,RP0
	rlf	0x4F,F
	rlf	0x50,F
	call	L_097E
	bsf	TRISD,1
	call	L_097E
	bcf	TRISD,1
L_0ABE:
	decf	0x6B,F
	incfsz	0x6B,W
	goto	L_0AAE
	bsf	TRISD,0
	return
L_0AC3:
	bsf	STATUS,RP0
	bcf	STATUS,RP1
	movf	0x3A,F
	btfss	STATUS,Z
	goto	L_0BE1
	movf	0x31,F
	bcf	STATUS,RP0
	btfsc	STATUS,Z
	goto	L_0ACE
	clrf	CCPR1L
	goto	L_0BE1
L_0ACE:
	movf	0x32,F
	btfsc	STATUS,Z
	goto	L_0ADB
	movlw	0x08		;b'0000 1000',' ',.08
	subwf	0x32,W
	btfsc	STATUS,C
	goto	L_0ADB
	movlw	0x06		;b'0000 0110',' ',.06
	subwf	0x22,W
	bsf	STATUS,RP0
	clrf	0x37
	btfss	STATUS,C
	incf	0x37,F
L_0ADB:
	bcf	STATUS,RP0
	movf	0x32,W
	xorlw	0x08		;b'0000 1000',' ',.08
	btfss	STATUS,Z
	goto	L_0AEF
	bsf	STATUS,RP0
	movf	0x26,F
	btfss	STATUS,Z
	goto	L_0AEF
	bcf	STATUS,RP0
	clrf	0x32
	bsf	STATUS,RP0
	clrf	0x23
	clrf	0x4D
	clrf	0x4E
	clrf	0x45
	clrf	0x24
	clrf	0x4F
	clrf	0x50
	call	L_0AA9
L_0AEF:
	movlw	0x91		;b'1001 0001','‘',.145
	bcf	STATUS,RP0
	subwf	0x27,W
	bsf	STATUS,RP0
	btfsc	STATUS,C
	goto	L_0B03
	movf	0x27,F
	btfss	STATUS,Z
	goto	L_0B02
	movlw	0x00		;b'0000 0000',' ',.00
	clrf	0x62
	clrf	0x63
	clrf	0x64
	bcf	STATUS,RP0
	clrf	0x32
	call	L_0F40
	bcf	PCLATH,4
	bsf	PCLATH,3
	call	L_0FB1
L_0B02:
	bsf	STATUS,RP0
L_0B03:
	movf	0x3D,W
	bcf	STATUS,RP0
	movwf	0x69
	bsf	STATUS,RP0
	movf	0x62,W
	movwf	0x70
	movf	0x63,W
	movwf	0x71
	movf	0x64,W
	movwf	0x72
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_06C0
	bcf	PCLATH,4
	bsf	PCLATH,3
	movf	0x71,W
	subwf	0x48,W
	btfss	STATUS,Z
	goto	L_0B18
	movf	0x70,W
	subwf	0x47,W
L_0B18:
	btfsc	STATUS,C
	goto	L_0B1C
	movlw	0x03		;b'0000 0011',' ',.03
	goto	L_0B30
L_0B1C:
	movf	0x62,W
	movwf	0x70
	movf	0x63,W
	movwf	0x71
	movf	0x64,W
	movwf	0x72
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_06C0
	bcf	PCLATH,4
	bsf	PCLATH,3
	movf	0x71,W
	subwf	0x4C,W
	btfss	STATUS,Z
	goto	L_0B2D
	movf	0x70,W
	subwf	0x4B,W
L_0B2D:
	btfsc	STATUS,C
	goto	L_0B32
	movlw	0x02		;b'0000 0010',' ',.02
L_0B30:
	movwf	0x3D
	goto	L_0B50
L_0B32:
	movf	0x62,W
	movwf	0x70
	movf	0x63,W
	movwf	0x71
	movf	0x64,W
	movwf	0x72
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_06C0
	bcf	PCLATH,4
	bsf	PCLATH,3
	movf	0x71,W
	subwf	0x4A,W
	btfss	STATUS,Z
	goto	L_0B43
	movf	0x70,W
	subwf	0x49,W
L_0B43:
	clrf	0x3D
	btfsc	STATUS,C
	goto	L_0B48
	incf	0x3D,F
	goto	L_0B50
L_0B48:
	clrf	0x20
	incf	0x20,F
	bcf	STATUS,RP0
	movf	0x32,W
	xorlw	0x08		;b'0000 1000',' ',.08
	btfss	STATUS,Z
	goto	L_0B51
	bsf	STATUS,RP0
L_0B50:
	clrf	0x20
L_0B51:
	bcf	STATUS,RP0
	movf	0x32,F
	btfsc	STATUS,Z
	goto	L_0B7B
	movf	0x69,W
	bsf	STATUS,RP0
	xorwf	0x3D,W
	btfss	STATUS,Z
	goto	L_0B5D
	movf	0x3D,F
	btfss	STATUS,Z
	goto	L_0B63
L_0B5D:
	bcf	STATUS,RP0
	movf	0x32,W
	xorlw	0x08		;b'0000 1000',' ',.08
	btfsc	STATUS,Z
	goto	L_0B63
	call	L_09F5
L_0B63:
	movlw	0x08		;b'0000 1000',' ',.08
	bcf	STATUS,RP0
	subwf	0x32,W
	btfsc	STATUS,C
	goto	L_0B7B
	movlw	0x37		;b'0011 0111','7',.55
	subwf	0x26,W
	btfsc	STATUS,C
	goto	L_0B70
	clrf	0x32
	incf	0x32,F
	call	L_09F5
	goto	L_0B7B
L_0B70:
	movlw	0xE2		;b'1110 0010','â',.226
	subwf	0x26,W
	btfss	STATUS,C
	goto	L_0B7B
	clrf	0x32
	clrf	CCPR1L
	bsf	STATUS,RP0
	clrf	0x4F
	clrf	0x50
	call	L_0AA9
	goto	L_0BE1
L_0B7B:
	bsf	STATUS,RP0
	movf	0x31,F
	btfss	STATUS,Z
	goto	L_0BE1
	goto	L_0BC5
L_0B80:
	clrf	0x15
	bcf	TRISD,5
	goto	L_0BE1
L_0B83:
	movlw	0x0C		;b'0000 1100',' ',.12
	movwf	0x17
	movlw	0x04		;b'0000 0100',' ',.04
	movwf	PR2
	movlw	0x20		;b'0010 0000',' ',.32
	goto	L_0BBB
L_0B89:
	movlw	0x0C		;b'0000 1100',' ',.12
	movwf	0x17
	movlw	0x04		;b'0000 0100',' ',.04
	movwf	PR2
	movlw	0x2B		;b'0010 1011','+',.43
	goto	L_0BBB
L_0B8F:
	movlw	0x0C		;b'0000 1100',' ',.12
	movwf	0x17
	movlw	0x04		;b'0000 0100',' ',.04
	movwf	PR2
	movlw	0x3A		;b'0011 1010',':',.58
	goto	L_0BBB
L_0B95:
	movlw	0x0C		;b'0000 1100',' ',.12
	movwf	0x17
	movlw	0x04		;b'0000 0100',' ',.04
	movwf	PR2
	movlw	0x57		;b'0101 0111','W',.87
	goto	L_0BBB
L_0B9B:
	movlw	0x0C		;b'0000 1100',' ',.12
	movwf	0x17
	movlw	0x04		;b'0000 0100',' ',.04
	movwf	PR2
	movlw	0x73		;b'0111 0011','s',.115
	goto	L_0BBB
L_0BA1:
	movlw	0x0C		;b'0000 1100',' ',.12
	movwf	0x17
	movlw	0x04		;b'0000 0100',' ',.04
	movwf	PR2
	movlw	0xAA		;b'1010 1010','ª',.170
	goto	L_0BBB
L_0BA7:
	movlw	0x0C		;b'0000 1100',' ',.12
	movwf	0x17
	movlw	0x04		;b'0000 0100',' ',.04
	movwf	PR2
	bsf	STATUS,RP0
	movf	0x29,F
	btfsc	STATUS,Z
	goto	L_0BB7
	movlw	0xC5		;b'1100 0101','Å',.197
	bcf	STATUS,RP0
	subwf	0x22,W
	bsf	STATUS,RP0
	btfss	STATUS,C
	goto	L_0BB9
	decf	0x35,F
	goto	L_0BB9
L_0BB7:
	movlw	0xCD		;b'1100 1101','Í',.205
	movwf	0x35
L_0BB9:
	movf	0x35,W
	bcf	STATUS,RP0
L_0BBB:
	movwf	CCPR1L
	bsf	PORTD,5
	bsf	PORTD,3
	goto	L_0BE1
L_0BBF:
	clrf	CCP1CON
	clrf	T2CON
	clrf	CCPR1L
	bcf	PORTD,5
	bcf	PORTD,3
	goto	L_0BE1
L_0BC5:
	bcf	STATUS,RP0
	movf	0x32,W
	btfsc	STATUS,Z
	goto	L_0B80
	xorlw	0x01		;b'0000 0001',' ',.01
	btfsc	STATUS,Z
	goto	L_0B83
	xorlw	0x03		;b'0000 0011',' ',.03
	btfsc	STATUS,Z
	goto	L_0B89
	xorlw	0x01		;b'0000 0001',' ',.01
	btfsc	STATUS,Z
	goto	L_0B8F
	xorlw	0x07		;b'0000 0111',' ',.07
	btfsc	STATUS,Z
	goto	L_0B95
	xorlw	0x01		;b'0000 0001',' ',.01
	btfsc	STATUS,Z
	goto	L_0B9B
	xorlw	0x03		;b'0000 0011',' ',.03
	btfsc	STATUS,Z
	goto	L_0BA1
	xorlw	0x01		;b'0000 0001',' ',.01
	btfsc	STATUS,Z
	goto	L_0BA7
	xorlw	0x0F		;b'0000 1111',' ',.15
	btfsc	STATUS,Z
	goto	L_0BBF
L_0BE1:
	bcf	STATUS,RP0
	return
L_0BE3:
	clrf	STATUS
	movf	0x32,W
	xorlw	0x08		;b'0000 1000',' ',.08
	btfss	STATUS,Z
	goto	L_0C3B
	bsf	STATUS,RP0
	movf	0x23,F
	btfsc	STATUS,Z
	goto	L_0BF7
	movf	0x24,F
	btfss	STATUS,Z
	goto	L_0C3B
	movlw	0xFF		;b'1111 1111','ÿ',.255
	movwf	0x4F
	clrf	0x50
	call	L_0AA9
	bsf	STATUS,RP0
	clrf	0x24
	incf	0x24,F
	goto	L_0C3B
L_0BF7:
	movf	0x46,F
	btfsc	STATUS,Z
	goto	L_0C3B
	goto	L_0C0F
L_0BFB:
	clrf	0x4F
	incf	0x4F,F
	goto	L_0C0C
L_0BFE:
	movlw	0x03		;b'0000 0011',' ',.03
	goto	L_0C09
L_0C00:
	movlw	0x07		;b'0000 0111',' ',.07
	goto	L_0C09
L_0C02:
	movlw	0x0F		;b'0000 1111',' ',.15
	goto	L_0C09
L_0C04:
	movlw	0x1F		;b'0001 1111','',.31
	goto	L_0C09
L_0C06:
	movlw	0x3F		;b'0011 1111','?',.63
	goto	L_0C09
L_0C08:
	movlw	0x7F		;b'0111 1111','',.127
L_0C09:
	movwf	0x4F
	goto	L_0C0C
L_0C0B:
	clrf	0x4F
L_0C0C:
	clrf	0x50
	clrf	0x46
	goto	L_0C28
L_0C0F:
	movf	0x3C,W
	btfsc	STATUS,Z
	goto	L_0BFB
	xorlw	0x01		;b'0000 0001',' ',.01
	btfsc	STATUS,Z
	goto	L_0BFE
	xorlw	0x03		;b'0000 0011',' ',.03
	btfsc	STATUS,Z
	goto	L_0C00
	xorlw	0x01		;b'0000 0001',' ',.01
	btfsc	STATUS,Z
	goto	L_0C02
	xorlw	0x07		;b'0000 0111',' ',.07
	btfsc	STATUS,Z
	goto	L_0C04
	xorlw	0x01		;b'0000 0001',' ',.01
	btfsc	STATUS,Z
	goto	L_0C06
	xorlw	0x03		;b'0000 0011',' ',.03
	btfsc	STATUS,Z
	goto	L_0C08
	xorlw	0x01		;b'0000 0001',' ',.01
	btfsc	STATUS,Z
	goto	L_0C0B
	nop
L_0C28:
	movf	0x3D,W
	xorlw	0x02		;b'0000 0010',' ',.02
	btfss	STATUS,Z
	goto	L_0C30
	movlw	0x80		;b'1000 0000','€',.128
	iorwf	0x4F,F
	movlw	0x01		;b'0000 0001',' ',.01
	iorwf	0x50,F
L_0C30:
	decfsz	0x3D,W
	goto	L_0C33
	bsf	0x50,0
L_0C33:
	movf	0x3D,W
	xorlw	0x03		;b'0000 0011',' ',.03
	btfsc	STATUS,Z
	bsf	0x4F,7
	movf	0x3D,F
	btfsc	STATUS,Z
	bsf	0x50,0
	call	L_0AA9
L_0C3B:
	bcf	STATUS,RP0
	return
	clrf	STATUS
	clrf	CCPR1L
	clrf	T2CON
	bcf	PORTD,3
	nop
	bcf	PORTD,2
	bcf	PORTD,5
	bsf	STATUS,RP0
	bsf	TRISC,2
	bcf	STATUS,RP0
	clrf	0x32
	bsf	STATUS,RP0
	clrf	0x4F
	clrf	0x50
	call	L_0AA9
	call	L_08F1
	bcf	INTCON,GIE
	bcf	INTCON,RBIF
	bsf	STATUS,RP0
	clrf	0x16
	call	L_08F1
	call	L_08F1
	call	L_08F1
	call	L_08F1
	call	L_08F1
	call	L_08F1
L_0C57:
	nop
	goto	L_0C57
L_0C59:
	movlw	0x7F		;b'0111 1111','',.127
	bsf	STATUS,RP0
	bcf	STATUS,RP1
	movwf	0x4F
	clrf	0x50
	call	L_0AA9
	movlw	0x50		;b'0101 0000','P',.80
	movwf	0x15
	bsf	TRISD,5
	bsf	TRISD,3
	return
L_0C64:
	clrf	STATUS
	movf	0x31,F
	bsf	STATUS,RP0
	btfsc	STATUS,Z
	goto	L_0C6B
	clrf	0x3A
	goto	L_0CAD
L_0C6B:
	movf	0x3A,F
	bcf	STATUS,RP0
	btfsc	STATUS,Z
	return
	bcf	PORTD,2
	goto	L_0C79
L_0C71:
	call	L_0C59
	bcf	PCLATH,4
	bsf	PCLATH,3
	goto	L_0CAD
L_0C75:
	call	L_0CAF
	bcf	PCLATH,4
	bsf	PCLATH,3
	goto	L_0CAD
L_0C79:
	bsf	STATUS,RP0
	movf	0x3B,W
	movwf	0x70
	addlw	0xDE		;b'1101 1110','Ş',.222
	btfsc	STATUS,C
	goto	L_0CAD
	addlw	0x22		;b'0010 0010','"',.34
	btfss	STATUS,C
	goto	L_0CAD
	movlw	0x00		;b'0000 0000',' ',.00
	subwf	0x70,F
	movlw	0x0C		;b'0000 1100',' ',.12
	movwf	PCLATH
	movlw	0x8B		;b'1000 1011','‹',.139
	addwf	0x70,W
	btfsc	STATUS,C
	incf	PCLATH,F
	movwf	PCL
	goto	L_0C71
	goto	L_0C75
	goto	L_0C71
	goto	L_0C75
	goto	L_0C71
	goto	L_0C75
	goto	L_0C75
	goto	L_0C75
	goto	L_0C71
	goto	L_0C71
	goto	L_0C71
	goto	L_0C75
	goto	L_0C71
	goto	L_0C71
	goto	L_0C71
	goto	L_0C75
	goto	L_0C71
	goto	L_0C71
	goto	L_0C71
	goto	L_0C75
	goto	L_0C75
	goto	L_0C75
	goto	L_0C71
	goto	L_0C75
	goto	L_0C71
	goto	L_0C75
	goto	L_0C71
	goto	L_0C75
	goto	L_0C75
	goto	L_0C75
	goto	L_0C75
	goto	L_0C75
	goto	L_0C75
	goto	L_0C75
L_0CAD:
	bcf	STATUS,RP0
	return
L_0CAF:
	bsf	STATUS,RP0
	bcf	STATUS,RP1
	clrf	0x4F
	clrf	0x50
	call	L_0AA9
	clrf	0x15
	bcf	TRISD,5
	bcf	TRISD,3
	return
L_0CB8:
	clrf	STATUS
	movf	0x2D,W
	bsf	STATUS,RP1
	movwf	EECON2
	bcf	STATUS,RP1
	movf	0x2E,W
	bsf	STATUS,RP1
	movwf	EECON1
	bsf	STATUS,RP0
	bsf	EECON1,WREN
	bcf	INTCON,GIE
	movlw	0x55		;b'0101 0101','U',.85
	movwf	EECON2
	movlw	0xAA		;b'1010 1010','ª',.170
	movwf	EECON2
	bsf	EECON1,WR
	goto	L_0CCA
L_0CC9:
	clrwdt
L_0CCA:
	btfsc	EECON1,WR
	goto	L_0CC9
	bcf	EECON1,WREN
	bsf	INTCON,GIE
	clrf	STATUS
	return
L_0CD0:
	movlw	0x0A		;b'0000 1010',' ',.10
	clrf	STATUS
	movwf	0x6B
	goto	L_0CD5
L_0CD4:
	nop
L_0CD5:
	decfsz	0x6B,F
	goto	L_0CD4
	return
L_0CD8:
	clrf	STATUS
	bsf	0x09,2
	bsf	0x05,1
	movlw	0x20		;b'0010 0000',' ',.32
	bsf	STATUS,RP0
	bsf	STATUS,RP1
	movwf	0x09
	call	L_0CD0
	call	L_0CD0
	call	L_0CD0
	call	L_0CD0
	call	L_0CD0
	call	L_0CD0
	call	L_0CD0
	call	L_0CD0
	clrf	0x69
	clrf	0x6A
	clrf	0x38
	clrf	0x39
	movlw	0x8B		;b'1000 1011','‹',.139
	movwf	0x1F
	call	L_0CD0
	call	L_0CD0
L_0CEF:
	clrwdt
	movlw	0x03		;b'0000 0011',' ',.03
	iorwf	0x1F,F
	call	L_0CD0
L_0CF3:
	btfss	0x1F,1
	goto	L_0CF7
	nop
	goto	L_0CF3
L_0CF7:
	movf	0x1E,W
	addwf	0x38,F
	btfsc	STATUS,C
	incf	0x39,F
	incf	0x69,F
	btfsc	STATUS,Z
	incf	0x6A,F
	movlw	0x00		;b'0000 0000',' ',.00
	subwf	0x6A,W
	movlw	0x05		;b'0000 0101',' ',.05
	btfsc	STATUS,Z
	subwf	0x69,W
	btfss	STATUS,C
	goto	L_0CEF
	movf	0x1E,W
	movwf	0x22
	movlw	0xC5		;b'1100 0101','Å',.197
	subwf	0x22,W
	btfss	STATUS,C
	goto	L_0D0E
	bsf	STATUS,RP0
	clrf	0x29
	incf	0x29,F
L_0D0E:
	bcf	STATUS,RP0
	clrf	0x69
	clrf	0x6A
	clrf	0x38
	clrf	0x39
	movlw	0x8F		;b'1000 1111','',.143
	movwf	0x1F
	bsf	0x05,4
	call	L_0CD0
	call	L_0CD0
L_0D18:
	clrwdt
	movlw	0x03		;b'0000 0011',' ',.03
	iorwf	0x1F,F
	call	L_0CD0
L_0D1C:
	btfss	0x1F,1
	goto	L_0D20
	nop
	goto	L_0D1C
L_0D20:
	movf	0x1E,W
	addwf	0x38,F
	btfsc	STATUS,C
	incf	0x39,F
	incf	0x69,F
	btfsc	STATUS,Z
	incf	0x6A,F
	movlw	0x00		;b'0000 0000',' ',.00
	subwf	0x6A,W
	movlw	0x05		;b'0000 0101',' ',.05
	btfsc	STATUS,Z
	subwf	0x69,W
	btfss	STATUS,C
	goto	L_0D18
	movf	0x1E,W
	movwf	0x21
	clrf	0x69
	clrf	0x6A
	clrf	0x38
	clrf	0x39
	movlw	0x93		;b'1001 0011','“',.147
	movwf	0x1F
	call	L_0CD0
	call	L_0CD0
L_0D38:
	clrwdt
	movlw	0x03		;b'0000 0011',' ',.03
	iorwf	0x1F,F
	call	L_0CD0
L_0D3C:
	btfss	0x1F,1
	goto	L_0D40
	nop
	goto	L_0D3C
L_0D40:
	movf	0x1E,W
	addwf	0x38,F
	btfsc	STATUS,C
	incf	0x39,F
	incf	0x69,F
	btfsc	STATUS,Z
	incf	0x6A,F
	movlw	0x00		;b'0000 0000',' ',.00
	subwf	0x6A,W
	movlw	0x05		;b'0000 0101',' ',.05
	btfsc	STATUS,Z
	subwf	0x69,W
	btfss	STATUS,C
	goto	L_0D38
	movf	0x39,W
	movwf	0x71
	movf	0x38,W
	movwf	0x70
	bcf	STATUS,C
	rrf	0x71,F
	rrf	0x70,F
	bcf	STATUS,C
	rrf	0x71,F
	rrf	0x70,F
	movf	0x70,W
	movwf	0x27
	movf	0x1E,W
	movwf	0x27
	bcf	0x05,4
	movlw	0x91		;b'1001 0001','‘',.145
	subwf	0x27,W
	btfsc	STATUS,C
	goto	L_0D63
	clrf	0x2C
	incf	0x2C,F
L_0D63:
	clrf	0x69
	clrf	0x6A
	clrf	0x38
	clrf	0x39
	movlw	0xB7		;b'1011 0111','·',.183
	movwf	0x1F
	call	L_0CD0
	call	L_0CD0
L_0D6B:
	clrwdt
	movlw	0x03		;b'0000 0011',' ',.03
	iorwf	0x1F,F
	call	L_0CD0
L_0D6F:
	btfss	0x1F,1
	goto	L_0D73
	nop
	goto	L_0D6F
L_0D73:
	movf	0x1E,W
	addwf	0x38,F
	btfsc	STATUS,C
	incf	0x39,F
	incf	0x69,F
	btfsc	STATUS,Z
	incf	0x6A,F
	movlw	0x00		;b'0000 0000',' ',.00
	subwf	0x6A,W
	movlw	0x05		;b'0000 0101',' ',.05
	btfsc	STATUS,Z
	subwf	0x69,W
	btfss	STATUS,C
	goto	L_0D6B
	movf	0x1E,W
	movwf	0x20
	bsf	STATUS,RP0
	movf	0x31,F
	btfsc	STATUS,Z
	goto	L_0D89
	bcf	STATUS,RP0
	goto	L_0D8E
L_0D89:
	movlw	0x37		;b'0011 0111','7',.55
	bcf	STATUS,RP0
	subwf	0x26,W
	btfsc	STATUS,C
	goto	L_0D90
L_0D8E:
	bcf	0x08,7
	goto	L_0DB2
L_0D90:
	movlw	0x97		;b'1001 0111','—',.151
	subwf	0x20,W
	btfss	STATUS,C
	goto	L_0DAC
	bsf	0x08,7
	bsf	STATUS,RP0
	clrf	0x26
	incf	0x26,F
	movlw	0x08		;b'0000 1000',' ',.08
	bcf	STATUS,RP0
	movwf	0x32
	clrf	0x2C
	bsf	STATUS,RP0
	movf	0x2A,F
	btfss	STATUS,Z
	goto	L_0DB2
	clrf	0x2A
	incf	0x2A,F
	movlw	0x04		;b'0000 0100',' ',.04
	movwf	0x43
	clrf	0x3C
	movlw	0x08		;b'0000 1000',' ',.08
	bcf	STATUS,RP0
	movwf	0x2D
	movlw	0xFF		;b'1111 1111','ÿ',.255
	movwf	0x2E
	call	L_0CB8
	goto	L_0DB2
L_0DAC:
	bcf	0x08,7
	bsf	STATUS,RP0
	clrf	0x26
	clrf	0x27
	clrf	0x23
	clrf	0x2A
L_0DB2:
	bcf	STATUS,RP0
	clrf	0x69
	clrf	0x6A
	clrf	0x38
	clrf	0x39
	movlw	0x9B		;b'1001 1011','›',.155
	movwf	0x1F
	call	L_0CD0
	call	L_0CD0
	call	L_0CD0
	call	L_0CD0
	call	L_0CD0
	call	L_0CD0
L_0DBF:
	clrwdt
	movlw	0x03		;b'0000 0011',' ',.03
	iorwf	0x1F,F
	call	L_0CD0
L_0DC3:
	btfss	0x1F,1
	goto	L_0DC7
	nop
	goto	L_0DC3
L_0DC7:
	movf	0x1E,W
	addwf	0x38,F
	btfsc	STATUS,C
	incf	0x39,F
	incf	0x69,F
	btfsc	STATUS,Z
	incf	0x6A,F
	movlw	0x01		;b'0000 0001',' ',.01
	subwf	0x6A,W
	movlw	0x00		;b'0000 0000',' ',.00
	btfsc	STATUS,Z
	subwf	0x69,W
	btfss	STATUS,C
	goto	L_0DBF
	movf	0x39,W
	movwf	0x26
	movlw	0xE2		;b'1110 0010','â',.226
	subwf	0x26,W
	btfss	STATUS,C
	goto	L_0DE0
	clrf	0x32
	bsf	STATUS,RP0
	clrf	0x4F
	clrf	0x50
	call	L_0AA9
L_0DE0:
	bcf	0x09,2
	movf	0x26,W
	movwf	0x70
	clrf	0x71
	movf	0x71,W
	xorlw	0x80		;b'1000 0000','€',.128
	sublw	0x80		;b'1000 0000','€',.128
	btfss	STATUS,Z
	goto	L_0DEB
	movf	0x70,W
	sublw	0x12		;b'0001 0010','',.18
L_0DEB:
	movlw	0x00		;b'0000 0000',' ',.00
	btfss	STATUS,C
	movlw	0x01		;b'0000 0001',' ',.01
	movwf	0x70
	clrf	0x71
	movf	0x71,W
	xorlw	0x80		;b'1000 0000','€',.128
	movwf	0x72
	movlw	0x80		;b'1000 0000','€',.128
	subwf	0x72,W
	movlw	0xA4		;b'1010 0100','¤',.164
	btfsc	STATUS,Z
	subwf	0x70,W
	btfsc	STATUS,C
	goto	L_0E05
	movlw	0x08		;b'0000 1000',' ',.08
	movwf	PCLATH
	bcf	STATUS,RP0
	bcf	STATUS,RP1
	movf	0x26,W
	addlw	0xEE		;b'1110 1110','î',.238
	call	L_0800
	bcf	PCLATH,4
	bsf	PCLATH,3
	bsf	STATUS,RP0
	movwf	0x40
L_0E05:
	bsf	STATUS,RP0
	bsf	STATUS,RP1
	clrf	0x09
	clrf	STATUS
	return
L_0E0A:
	clrwdt
	movlw	0x70		;b'0111 0000','p',.112
	bsf	STATUS,RP0
	bcf	STATUS,RP1
	movwf	0x0F
	clrf	INTCON
	clrf	PIE1
	clrf	PIE2
	bcf	STATUS,RP0
	clrf	PIR1
	clrf	PIR2
	movlw	0x06		;b'0000 0110',' ',.06
	bsf	STATUS,RP1
	movwf	0x05
	bsf	STATUS,RP0
	bcf	STATUS,RP1
	bsf	PCON,NOT_POR
	bsf	PCON,NOT_BOR
	movlw	0x2C		;b'0010 1100',',',.44
	movwf	TRISA
	movlw	0x3F		;b'0011 1111','?',.63
	movwf	TRISB
	movlw	0x82		;b'1000 0010','‚',.130
	movwf	TRISC
	clrf	TRISD
	movlw	0x03		;b'0000 0011',' ',.03
	movwf	TRISE
	bcf	STATUS,RP0
	clrf	PORTA
	movlw	0x28		;b'0010 1000','(',.40
	movwf	PORTB
	clrf	PORTC
	movlw	0x01		;b'0000 0001',' ',.01
	movwf	PORTD
	clrf	PORTE
	movlw	0x06		;b'0000 0110',' ',.06
	bsf	STATUS,RP0
	movwf	0x15
	bcf	STATUS,RP0
	clrf	ADCON0
	bsf	STATUS,RP0
	clrf	ADCON1
	bcf	STATUS,RP0
	clrf	CCP1CON
	clrf	CCP2CON
	clrf	CCPR1L
	bsf	STATUS,RP0
	clrf	0x1B
	bcf	STATUS,RP0
	clrf	TMR0
	clrf	TMR1L
	clrf	TMR1H
	clrf	TMR2
	movlw	0x07		;b'0000 0111',' ',.07
	bsf	STATUS,RP0
	movwf	OPTION_REG
	movlw	0x0E		;b'0000 1110',' ',.14
	bcf	STATUS,RP0
	movwf	T1CON
	movlw	0xFF		;b'1111 1111','ÿ',.255
	bsf	STATUS,RP0
	movwf	PR2
	bcf	STATUS,RP0
	clrf	T2CON
	clrf	RCSTA
	bsf	STATUS,RP0
	clrf	TXSTA
	clrf	SPBRG
	bcf	STATUS,RP0
	bcf	RCSTA,CREN
	clrf	RCREG
	bsf	INTCON,PEIE
	bsf	STATUS,RP0
	bcf	PIE1,RCIE
	movlw	0x5C		;b'0101 1100','\',.92
	bsf	STATUS,RP1
	movwf	0x08
	clrf	0x09
	bcf	STATUS,RP0
	clrf	0x07
	clrf	0x08
	clrf	0x09
	movlw	0x06		;b'0000 0110',' ',.06
	bsf	STATUS,RP0
	bcf	STATUS,RP1
	movwf	0x16
	movlw	0xE0		;b'1110 0000','à',.224
	movwf	INTCON
	movlw	0x21		;b'0010 0001','!',.33
	movwf	PIE1
	movlw	0x80		;b'1000 0000','€',.128
	bcf	STATUS,RP0
	movwf	TMR1L
	clrf	TMR1H
	clrwdt
	return
L_0E6A:
	call	L_0E0A
	bsf	PORTD,6
	call	L_0CD8
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_0257
	bcf	PCLATH,4
	bsf	PCLATH,3
	bsf	T1CON,TMR1ON
	movf	0x2C,F
	btfsc	STATUS,Z
	goto	L_0E7B
	bsf	STATUS,RP0
	clrf	0x4F
	clrf	0x50
	call	L_0AA9
	goto	L_0E7C
L_0E7B:
	call	L_09F5
L_0E7C:
	movlw	0xC8		;b'1100 1000','È',.200
	movwf	0x27
L_0E7E:
	clrwdt
	bsf	STATUS,RP0
	incf	0x32,F
	bcf	STATUS,RP0
	btfsc	PORTB,4
	goto	L_0E8B
	clrf	CCPR1L
	bcf	PORTD,2
	bcf	PORTD,3
	clrf	0x32
	call	L_0FF1
	bcf	PCLATH,4
	bsf	PCLATH,3
L_0E8B:
	movf	0x36,F
	btfss	STATUS,Z
	goto	L_0E97
	call	L_0A1F
	bcf	PCLATH,4
	bsf	PCLATH,3
	bsf	STATUS,RP0
	movf	0x39,F
	btfss	STATUS,Z
	goto	L_0EB0
	call	L_0AC3
	call	L_0C64
L_0E97:
	call	L_0BE3
	bcf	PCLATH,4
	bsf	PCLATH,3
	call	L_0CD8
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_038C
	bcf	PCLATH,4
	bsf	PCLATH,3
	call	L_08E0
L_0EA1:
	bsf	STATUS,RP0
	movf	0x31,F
	btfsc	STATUS,Z
	goto	L_0EAC
	clrwdt
	bcf	STATUS,RP0
	bcf	PORTD,7
	call	L_0902
	bcf	PCLATH,4
	bsf	PCLATH,3
	goto	L_0EA1
L_0EAC:
	bcf	STATUS,RP0
	movf	0x32,F
	btfss	STATUS,Z
	goto	L_0F3E
L_0EB0:
	movlw	0xE2		;b'1110 0010','â',.226
	bcf	STATUS,RP0
	subwf	0x26,W
	btfss	STATUS,C
	goto	L_0EB8
	clrf	0x32
	bsf	STATUS,RP0
	goto	L_0EBD
L_0EB8:
	movf	0x2C,F
	btfss	STATUS,Z
	goto	L_0ED2
	call	L_09F5
	goto	L_0ED2
L_0EBD:
	clrf	0x4F
	clrf	0x50
	call	L_0AA9
	goto	L_0ED2
L_0EC1:
	bcf	STATUS,RP0
	bsf	PORTD,6
	nop
	nop
	nop
	movf	PORTB,W
	bsf	STATUS,RP0
	movwf	0x2C
	bcf	INTCON,RBIF
	call	L_08F1
	btfsc	TRISB,5
	goto	L_0EF0
	movf	0x2C,F
	btfss	STATUS,Z
	goto	L_0ED2
	btfsc	TRISE,0
	goto	L_0EF0
L_0ED2:
	bcf	INTCON,GIE
	bcf	ADCON1,PCFG0
	bcf	TRISA,1
	bcf	TRISD,2
	bcf	TRISD,3
	movf	TRISB,W
	bsf	STATUS,RP0
	movwf	0x2C
	bcf	INTCON,RBIF
	movlw	0x26		;b'0010 0110','&',.38
	movwf	0x16
	bcf	INTCON,RBIF
	bsf	INTCON,RBIE
	sleep
	nop
	movf	0x28,F
	btfss	STATUS,Z
	goto	L_0EBD
	btfsc	INTCON,RBIF
	goto	L_0EC1
	bcf	STATUS,RP0
	btfss	PIR1,TMR1IF
	goto	L_0ED2
	clrwdt
	clrf	0x36
	incf	0x36,F
	movf	0x32,W
	xorlw	0x08		;b'0000 1000',' ',.08
	btfsc	STATUS,Z
	clrf	0x36
L_0EF0:
	bcf	INTCON,RBIE
	bsf	STATUS,RP0
	bcf	TRISC,2
	bcf	STATUS,RP0
	bsf	ADCON0,ADON
	call	L_0CD8
	bcf	PCLATH,4
	bsf	PCLATH,3
	movlw	0xE2		;b'1110 0010','â',.226
	subwf	0x26,W
	btfss	STATUS,C
	goto	L_0F02
	clrf	0x32
	bsf	STATUS,RP0
	clrf	0x4F
	clrf	0x50
	call	L_0AA9
	goto	L_0EB0
L_0F02:
	movlw	0x32		;b'0011 0010','2',.50
	bsf	STATUS,RP0
	movwf	0x2D
	bcf	STATUS,RP0
	btfss	PORTB,2
	goto	L_0F0A
	btfsc	PORTB,1
	goto	L_0F38
L_0F0A:
	btfss	PORTE,0
	goto	L_0ED2
	movf	0x2C,F
	btfss	STATUS,Z
	goto	L_0ED2
	bcf	PORTD,2
	bsf	PORTD,3
	clrf	0x35
	movlw	0x04		;b'0000 0100',' ',.04
	movwf	0x32
	call	L_09F5
	movlw	0x57		;b'0101 0111','W',.87
	movwf	CCPR1L
	movlw	0x0C		;b'0000 1100',' ',.12
	movwf	CCP1CON
	movlw	0x04		;b'0000 0100',' ',.04
	movwf	T2CON
	bsf	PORTD,5
	clrf	0x36
	call	L_08F1
	goto	L_0F26
L_0F1F:
	clrwdt
	nop
	call	L_08F1
	btfsc	PORTB,1
	btfss	PORTB,2
	goto	L_0F26
	goto	L_0F29
L_0F26:
	bsf	STATUS,RP0
	decfsz	0x2D,F
	goto	L_0F1F
L_0F29:
	bcf	STATUS,RP0
	btfsc	PORTB,2
	goto	L_0F38
	movf	0x31,F
	btfss	STATUS,Z
	goto	L_0F38
	bsf	STATUS,RP0
	clrf	0x3A
	incf	0x3A,F
	bcf	STATUS,RP0
	bsf	PORTD,3
	bsf	STATUS,RP0
	clrf	0x3B
	call	L_08F1
	call	L_08F1
L_0F38:
	clrf	0x3A
	clrf	0x3B
	bsf	STATUS,RP0
	clrf	0x39
	clrf	0x16
	bsf	INTCON,GIE
L_0F3E:
	nop
	goto	L_0E7E
L_0F40:
	bsf	STATUS,RP0
	bcf	STATUS,RP1
	movf	0x62,W
	movwf	0x70
	movf	0x63,W
	movwf	0x71
	movf	0x64,W
	movwf	0x72
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_06C0
	bcf	PCLATH,4
	bsf	PCLATH,3
	movf	0x70,W
	bcf	STATUS,RP0
	movwf	0x6B
	movf	0x71,W
	movwf	0x6C
	movf	0x6B,W
	movwf	0x2E
	clrf	0x2D
	call	L_0CB8
	movf	0x6C,W
	movwf	0x2E
	clrf	0x2D
	incf	0x2D,F
	call	L_0CB8
	bsf	STATUS,RP0
	movf	0x5C,W
	movwf	0x70
	movf	0x5D,W
	movwf	0x71
	movf	0x5E,W
	movwf	0x72
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_06C0
	bcf	PCLATH,4
	bsf	PCLATH,3
	movf	0x70,W
	bcf	STATUS,RP0
	movwf	0x6B
	movf	0x71,W
	movwf	0x6C
	movf	0x6B,W
	movwf	0x2E
	movlw	0x02		;b'0000 0010',' ',.02
	movwf	0x2D
	call	L_0CB8
	movf	0x6C,W
	movwf	0x2E
	movlw	0x03		;b'0000 0011',' ',.03
	movwf	0x2D
	call	L_0CB8
	bsf	STATUS,RP0
	movf	0x5F,W
	movwf	0x70
	movf	0x60,W
	movwf	0x71
	movf	0x61,W
	movwf	0x72
	bcf	PCLATH,4
	bcf	PCLATH,3
	call	L_06C0
	bcf	PCLATH,4
	bsf	PCLATH,3
	movf	0x70,W
	bcf	STATUS,RP0
	movwf	0x6B
	movf	0x71,W
	movwf	0x6C
	movf	0x6B,W
	movwf	0x2E
	movlw	0x04		;b'0000 0100',' ',.04
	movwf	0x2D
	call	L_0CB8
	movf	0x6C,W
	movwf	0x2E
	movlw	0x05		;b'0000 0101',' ',.05
	movwf	0x2D
	goto	L_0CB8
L_0F91:
	clrf	STATUS
	clrf	CCPR1L
	clrf	T2CON
	bcf	PORTD,2
	bcf	PORTD,5
	bcf	PORTD,3
	nop
	bsf	STATUS,RP0
	bsf	TRISC,2
	call	L_0F40
	bcf	PCLATH,4
	bsf	PCLATH,3
	clrf	0x32
	bsf	STATUS,RP0
	clrf	0x20
	call	L_09F5
	bsf	STATUS,RP0
	clrf	0x29
	call	L_08F1
	goto	L_0FA7
L_0FA5:
	nop
	clrwdt
L_0FA7:
	btfsc	TRISB,1
	btfss	TRISB,2
	goto	L_0FA5
	call	L_08F1
	call	L_08F1
	call	L_08F1
	call	L_08F1
	nop
	nop
	return
L_0FB1:
	clrf	STATUS
	clrf	0x15
	clrf	PR2
	bcf	TRISD,2
	bcf	TRISD,5
	bcf	TRISD,3
	nop
	bsf	STATUS,RP0
	bsf	TRISC,2
	call	L_0F40
	bcf	PCLATH,4
	bsf	PCLATH,3
	clrf	0x32
	bsf	STATUS,RP0
	clrf	0x20
	clrf	0x4F
	clrf	0x50
	call	L_0AA9
	bsf	STATUS,RP0
	clrf	0x29
	call	L_08F1
	goto	L_0FC9
L_0FC7:
	nop
	clrwdt
L_0FC9:
	btfsc	TRISB,1
	btfss	TRISB,2
	goto	L_0FC7
	call	L_08F1
	call	L_08F1
	call	L_08F1
	call	L_08F1
	movlw	0x07		;b'0000 0111',' ',.07
	movwf	0x6A
	goto	L_0FE2
L_0FD3:
	bsf	STATUS,RP0
	clrf	0x4F
	movlw	0x01		;b'0000 0001',' ',.01
	movwf	0x50
	call	L_0AA9
	call	L_0972
	bcf	PCLATH,4
	bsf	PCLATH,3
	bsf	STATUS,RP0
	clrf	0x4F
	clrf	0x50
	call	L_0AA9
	call	L_0972
	bcf	PCLATH,4
	bsf	PCLATH,3
L_0FE2:
	decfsz	0x6A,F
	goto	L_0FD3
	clrf	0x2E
	movlw	0x08		;b'0000 1000',' ',.08
	movwf	0x2D
	call	L_0CB8
	bcf	INTCON,GIE
	bcf	INTCON,RBIF
	bsf	STATUS,RP0
	clrf	0x16
	bcf	STATUS,RP0
	bsf	STATUS,RP1
	bsf	0x05,0
L_0FEF:
	nop
	goto	L_0FEF
L_0FF1:
	bsf	STATUS,RP0
	bcf	STATUS,RP1
	movf	0x31,F
	bcf	STATUS,RP0
	btfss	STATUS,Z
	return
	clrf	0x2E
	movlw	0x07		;b'0000 0111',' ',.07
	movwf	0x2D
	call	L_0CB8
	bsf	STATUS,RP0
	clrf	0x31
	incf	0x31,F
	bcf	STATUS,RP0
	return
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255
	addlw	0xFF		;b'1111 1111','ÿ',.255

	END