; Date: 2003-0704
;------- Project '' -------
; Status: 

#define CLOCK	D'4000000'
#define	PIC16F819	1
#define DEBUG	0

			TITLE	"PROJECT"
			LIST P=16F819
#include <p16f819.inc>        ; processor specific variable definitions
	__CONFIG _CP_ALL & _MCLR_OFF & _PWRTE_ON & _WDT_ON & _XT_OSC & _DEBUG_OFF & _WRT_ENABLE_OFF & _CPD_OFF & _LVP_OFF & _BODEN_ON

			INCLUDE	"ram.asm"
			INCLUDE	"pins.asm"
			INCLUDE "const.asm"

			ORG	0000h

			GOTO	Start		; 0000
			NOP			; 0001
			NOP			; 0002
			NOP			; 0003
			GOTO	IntHandle	; 0004

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit

;--------------------------------------------------------------------
MainCycle:
			CALL	Init
Begin0:
			CLRWDT
; set initial values
; page 1 of 3
; 00
		MOVLW	0xFE
		MOVWF	WrkR0
		MOVLW	0xFF
		MOVWF	WrkR1
		MOVWF	WrkR2
		MOVWF	WrkR3
		MOVWF	WrkR4
		MOVWF	WrkR5
		CALL	Proc05
; 01
		MOVLW	0xFC
		MOVWF	WrkR0
		CALL	Proc05
; 02
		MOVLW	0xF8
		MOVWF	WrkR0
		CALL	Proc05
; 03
		MOVLW	0xF0
		MOVWF	WrkR0
		CALL	Proc03
; 04
		MOVLW	0xE0
		MOVWF	WrkR0
		CALL	Proc03
; 05
		MOVLW	0xC0
		MOVWF	WrkR0
		CALL	Proc03
; 06
		MOVLW	0x80
		MOVWF	WrkR0
		CALL	Proc03
; 07
		MOVLW	0x00
		MOVWF	WrkR0
		CALL	Proc03
; 08
		MOVLW	0xFE
		MOVWF	WrkR1
		CALL	Proc03
; 09
		CALL	Proc10
; 10
		MOVLW	0xFC
		MOVWF	WrkR1
		CALL	Proc05
; 11
		MOVLW	0xF8
		MOVWF	WrkR1
		CALL	Proc05
; 12
		MOVLW	0xF0
		MOVWF	WrkR1
		CALL	Proc02
; 13
		MOVLW	0xE0
		MOVWF	WrkR1
		CALL	Proc02
; 14
		MOVLW	0xC0
		MOVWF	WrkR1
		CALL	Proc02
; 15
		MOVLW	0x80
		MOVWF	WrkR1
		CALL	Proc02
; 16
		CALL	Proc50
; 17
		MOVLW	0xBF
		MOVWF	WrkR2
		CALL	Proc02
; 18
		MOVLW	0x1F
		MOVWF	WrkR2
		CALL	Proc02
; 19
		MOVLW	0x0F
		MOVWF	WrkR2
		MOVLW	0xFE
		MOVWF	WrkR3
		CALL	Proc02
; 20
		MOVLW	0x07
		MOVWF	WrkR2
		MOVLW	0xFC
		MOVWF	WrkR3
		CALL	Proc02
; 21
		MOVLW	0x03
		MOVWF	WrkR2
		MOVLW	0xF8
		MOVWF	WrkR3
		CALL	Proc02
; 22
		MOVLW	0x01
		MOVWF	WrkR2
		MOVLW	0xF0
		MOVWF	WrkR3
		CALL	Proc02
; 23
		MOVLW	0x00
		MOVWF	WrkR2
		MOVLW	0xE0
		MOVWF	WrkR3
		CALL	Proc02
; 24
		MOVLW	0x00
		MOVWF	WrkR1
		MOVLW	0xC0
		MOVWF	WrkR3
		CALL	Proc02
; 25
		CALL	Proc50
; 26
		MOVLW	0x80
		MOVWF	WrkR1
		MOVLW	0x24
		MOVWF	WrkR2
		MOVLW	0xC9
		MOVWF	WrkR3
		CALL	Proc02
; 27
		MOVLW	0x6D
		MOVWF	WrkR2
		MOVLW	0xDB
		MOVWF	WrkR3
		CALL	Proc02
; 28
		MOVLW	0x00
		MOVWF	WrkR1
		MOVLW	0xDB
		MOVWF	WrkR2
		MOVLW	0xF6
		MOVWF	WrkR3
		CALL	Proc02
; 29
		MOVLW	0x80
		MOVWF	WrkR1
		MOVLW	0xB6
		MOVWF	WrkR2
		MOVLW	0xED
		MOVWF	WrkR3
		CALL	Proc02
; 30
		MOVLW	0x6D
		MOVWF	WrkR2
		MOVLW	0xDB
		MOVWF	WrkR3
		CALL	Proc02
; 31
		MOVLW	0x00
		MOVWF	WrkR1
		MOVLW	0xDB
		MOVWF	WrkR2
		MOVLW	0xF6
		MOVWF	WrkR3
		CALL	Proc02
; 32
		MOVLW	0x80
		MOVWF	WrkR1
		MOVLW	0xB6
		MOVWF	WrkR2
		MOVLW	0xED
		MOVWF	WrkR3
		CALL	Proc02
; 33
		MOVLW	0x6D
		MOVWF	WrkR2
		MOVLW	0xDB
		MOVWF	WrkR3
		CALL	Proc02
; 34
		MOVLW	0x00
		MOVWF	WrkR1
		MOVLW	0xDB
		MOVWF	WrkR2
		MOVLW	0xF6
		MOVWF	WrkR3
		CALL	Proc02
; 35
		MOVLW	0x80
		MOVWF	WrkR1
		MOVLW	0xB6
		MOVWF	WrkR2
		MOVLW	0xED
		MOVWF	WrkR3
		CALL	Proc02
; 36
		MOVLW	0x6D
		MOVWF	WrkR2
		MOVLW	0xDB
		MOVWF	WrkR3
		CALL	Proc02
; 37
		MOVLW	0x00
		MOVWF	WrkR1
		MOVLW	0xDB
		MOVWF	WrkR2
		MOVLW	0xF6
		MOVWF	WrkR3
		CALL	Proc02
; 38
		MOVLW	0x80
		MOVWF	WrkR1
		MOVLW	0xB6
		MOVWF	WrkR2
		MOVLW	0xED
		MOVWF	WrkR3
		CALL	Proc02
; 39
		MOVLW	0x6D
		MOVWF	WrkR2
		MOVLW	0xDB
		MOVWF	WrkR3
		CALL	Proc02
; 40
		MOVLW	0x00
		MOVWF	WrkR1
		MOVLW	0xDB
		MOVWF	WrkR2
		MOVLW	0xF6
		MOVWF	WrkR3
		CALL	Proc02
; 41
		MOVLW	0x80
		MOVWF	WrkR1
		MOVLW	0xB6
		MOVWF	WrkR2
		MOVLW	0xED
		MOVWF	WrkR3
		CALL	Proc02
; 42
		MOVLW	0x6D
		MOVWF	WrkR2
		MOVLW	0xDB
		MOVWF	WrkR3
		CALL	Proc02
; page 2 of 3
; 43
		MOVLW	0x00
		MOVWF	WrkR1
		MOVLW	0xDB
		MOVWF	WrkR2
		MOVLW	0xF6
		MOVWF	WrkR3
		CALL	Proc02
; 44
		MOVLW	0x80
		MOVWF	WrkR1
		MOVLW	0xB6
		MOVWF	WrkR2
		MOVLW	0xED
		MOVWF	WrkR3
		CALL	Proc02
; 45
		MOVLW	0x6D
		MOVWF	WrkR2
		MOVLW	0xDB
		MOVWF	WrkR3
		CALL	Proc02
; 46
		MOVLW	0x00
		MOVWF	WrkR1
		MOVLW	0xDB
		MOVWF	WrkR2
		MOVLW	0xF6
		MOVWF	WrkR3
		CALL	Proc02
; 47
		MOVLW	0x80
		MOVWF	WrkR1
		MOVLW	0xB6
		MOVWF	WrkR2
		MOVLW	0xED
		MOVWF	WrkR3
		CALL	Proc02
; 48
		MOVLW	0x6D
		MOVWF	WrkR2
		MOVLW	0xDB
		MOVWF	WrkR3
		CALL	Proc02
; 49
		MOVLW	0x00
		MOVWF	WrkR1
		MOVLW	0xDB
		MOVWF	WrkR2
		MOVLW	0xF6
		MOVWF	WrkR3
		CALL	Proc02
; 50
		MOVLW	0x80
		MOVWF	WrkR1
		MOVLW	0xB6
		MOVWF	WrkR2
		MOVLW	0xED
		MOVWF	WrkR3
		CALL	Proc02
; 51
		MOVLW	0x24
		MOVWF	WrkR2
		MOVLW	0xC9
		MOVWF	WrkR3
		CALL	Proc02
; 52
		MOVLW	0x00
		MOVWF	WrkR1
		MOVLW	0x00
		MOVWF	WrkR2
		MOVLW	0xC0
		MOVWF	WrkR3
		CALL	Proc02
; 53
		CALL	Proc02
; 54
		CALL	Proc02
; 55
		MOVLW	0x80
		MOVWF	WrkR1
		CALL	Proc02
; 56
		MOVLW	0x01
		MOVWF	WrkR2
		CALL	Proc02
; 57
		MOVLW	0x03
		MOVWF	WrkR2
		CALL	Proc02
; 58
		MOVLW	0x07
		MOVWF	WrkR2
		CALL	Proc02
; 59
		MOVLW	0x0F
		MOVWF	WrkR2
		CALL	Proc02
; 60
		MOVLW	0x1F
		MOVWF	WrkR2
		CALL	Proc02
; 61
		MOVLW	0x3F
		MOVWF	WrkR2
		CALL	Proc02
; 62
		MOVLW	0x7F
		MOVWF	WrkR2
		CALL	Proc02
; 63
		MOVLW	0xFF
		MOVWF	WrkR2
		CALL	Proc02
; 64
		MOVLW	0xC1
		MOVWF	WrkR3
		CALL	Proc02
; 65
		MOVLW	0xC3
		MOVWF	WrkR3
		CALL	Proc02
; 66
		MOVLW	0xC7
		MOVWF	WrkR3
		CALL	Proc02
; 67
		MOVLW	0xCF
		MOVWF	WrkR3
		CALL	Proc02
; 68
		MOVLW	0xDF
		MOVWF	WrkR3
		CALL	Proc02
; 69
		MOVLW	0x08
		MOVWF	WrkR0
		MOVLW	0xFF
		MOVWF	WrkR3
		CALL	Proc03
; 70
		MOVLW	0x18
		MOVWF	WrkR0
		CALL	Proc03
; 71
		MOVLW	0x38
		MOVWF	WrkR0
		CALL	Proc03
; 72
		MOVLW	0x78
		MOVWF	WrkR0
		CALL	Proc03
; 73
		MOVLW	0xF8
		MOVWF	WrkR0
		CALL	Proc03
; 74
		MOVLW	0x81
		MOVWF	WrkR1
		CALL	Proc10
; 75
		MOVLW	0xF9
		MOVWF	WrkR0
		CALL	Proc01
; 76
		MOVLW	0xFA
		MOVWF	WrkR0
		CALL	Proc01
; 77
		MOVLW	0xFC
		MOVWF	WrkR0
		CALL	Proc01
; 78
		MOVLW	0xF8
		MOVWF	WrkR0
		MOVLW	0x83
		MOVWF	WrkR1
		CALL	Proc01
; 79
		MOVLW	0x85
		MOVWF	WrkR1
		CALL	Proc01
; 80
		MOVLW	0x89
		MOVWF	WrkR1
		CALL	Proc01
; 81
		MOVLW	0x91
		MOVWF	WrkR1
		CALL	Proc01
; 82
		MOVLW	0xA1
		MOVWF	WrkR1
		CALL	Proc01
; 83
		MOVLW	0xC1
		MOVWF	WrkR1
		CALL	Proc01
; 84
		MOVLW	0xF9
		MOVWF	WrkR0
		MOVLW	0x81
		MOVWF	WrkR1
		CALL	Proc01
; 85
		MOVLW	0xFA
		MOVWF	WrkR0
		CALL	Proc01
; page 3 of 3
; 86
		MOVLW	0xFC
		MOVWF	WrkR0
		CALL	Proc01
; 87
		MOVLW	0xF8
		MOVWF	WrkR0
		MOVLW	0x83
		MOVWF	WrkR1
		CALL	Proc01
; 88
		MOVLW	0x85
		MOVWF	WrkR1
		CALL	Proc01
; 89
		MOVLW	0x89
		MOVWF	WrkR1
		CALL	Proc01
; 90
		MOVLW	0x91
		MOVWF	WrkR1
		CALL	Proc01
; 91
		MOVLW	0xA1
		MOVWF	WrkR1
		CALL	Proc01
; 92
		MOVLW	0xC1
		MOVWF	WrkR1
		CALL	Proc01
; 93
		MOVLW	0xF9
		MOVWF	WrkR0
		MOVLW	0x81
		MOVWF	WrkR1
		CALL	Proc01
; 94
		MOVLW	0xFA
		MOVWF	WrkR0
		CALL	Proc01
; 95
		MOVLW	0xFC
		MOVWF	WrkR0
		CALL	Proc01
; 96
		MOVLW	0xF8
		MOVWF	WrkR0
		MOVLW	0x83
		MOVWF	WrkR1
		CALL	Proc01
; 97
		MOVLW	0x85
		MOVWF	WrkR1
		CALL	Proc01
; 98
		MOVLW	0x89
		MOVWF	WrkR1
		CALL	Proc01
; 99
		MOVLW	0x91
		MOVWF	WrkR1
		CALL	Proc01
; 100
		MOVLW	0xA1
		MOVWF	WrkR1
		CALL	Proc01
; 101
		MOVLW	0xC1
		MOVWF	WrkR1
		CALL	Proc01
; 102
		MOVLW	0xF9
		MOVWF	WrkR0
		MOVLW	0x81
		MOVWF	WrkR1
		CALL	Proc01
; 103
		MOVLW	0xFB
		MOVWF	WrkR0
		CALL	Proc01
; 104
		MOVLW	0xFF
		MOVWF	WrkR0
		CALL	Proc01
; 105
		MOVLW	0x83
		MOVWF	WrkR1
		CALL	Proc01
; 106
		MOVLW	0x87
		MOVWF	WrkR1
		CALL	Proc01
; 107
		MOVLW	0x8F
		MOVWF	WrkR1
		CALL	Proc01
; 108
		MOVLW	0x9F
		MOVWF	WrkR1
		CALL	Proc01
; 109
		MOVLW	0xBF
		MOVWF	WrkR1
		CALL	Proc01
; 110
		MOVLW	0xFF
		MOVWF	WrkR1
		CALL	Proc30

			GOTO	Begin0

;--------------------------------------------------------------------
Proc01:
		MOVLW	D'1'
		GOTO	Proc
Proc02:
		MOVLW	D'2'
		GOTO	Proc
Proc03:
		MOVLW	D'3'
		GOTO	Proc
Proc04:
		MOVLW	D'4'
		GOTO	Proc
Proc05:
		MOVLW	D'5'
		GOTO	Proc
Proc10:
		MOVLW	D'10'
		GOTO	Proc
Proc30:
		MOVLW	D'30'
		GOTO	Proc
Proc50:
		MOVLW	D'50'
		GOTO	Proc
;--------------------------------------------------------------------
; delay W*100 ms
Proc:
		MOVWF	DelayValue
		CALL	UpdateOutput
		CALL	Delay
		RETURN

;--------------------------------------------------------------------
UpdateOutput:
#if DEBUG
		RETURN
#endif
; 
		MOVLW	(1<<_EnableSelect)^0xFF
		MOVWF	PORTA		; deselect registers

; set data for reg0
		MOVF	WrkR0,w
	BTFSC	PORTA,_Inversion
	XORLW	0xFF
		MOVWF	PORTB
; enable register0
		MOVLW	0x00
		MOVWF	RAMportA
		MOVWF	PORTA
; select register0
		MOVLW	1<<_EnableSelect
		IORWF	RAMportA,w
		MOVWF	PORTA
		
; deselect registers
		MOVLW	(1<<_EnableSelect)^0xFF
		ANDWF	RAMportA,w
		MOVWF	PORTA

; set data for reg1
		MOVF	WrkR1,w
	BTFSC	PORTA,_Inversion
	XORLW	0xFF
		MOVWF	PORTB
; enable register1
		MOVLW	0x01
		MOVWF	RAMportA
		MOVWF	PORTA
; select register1
		MOVLW	1<<_EnableSelect
		IORWF	RAMportA,w
		MOVWF	PORTA
; deselect registers
		MOVLW	(1<<_EnableSelect)^0xFF
		ANDWF	RAMportA,w
		MOVWF	PORTA

; set data for reg2
		MOVF	WrkR2,w
	BTFSC	PORTA,_Inversion
	XORLW	0xFF
		MOVWF	PORTB
; enable register2
		MOVLW	0x02
		MOVWF	RAMportA
		MOVWF	PORTA
; select register2
		MOVLW	1<<_EnableSelect
		IORWF	RAMportA,w
		MOVWF	PORTA
; deselect registers
		MOVLW	(1<<_EnableSelect)^0xFF
		ANDWF	RAMportA,w
		MOVWF	PORTA

; set data for reg3
		MOVF	WrkR3,w
	BTFSC	PORTA,_Inversion
	XORLW	0xFF
		MOVWF	PORTB
; enable register3
		MOVLW	0x03
		MOVWF	RAMportA
		MOVWF	PORTA
; select register3
		MOVLW	1<<_EnableSelect
		IORWF	RAMportA,w
		MOVWF	PORTA
; deselect registers
		MOVLW	(1<<_EnableSelect)^0xFF
		ANDWF	RAMportA,w
		MOVWF	PORTA

; set data for reg4
		MOVF	WrkR4,w
	BTFSC	PORTA,_Inversion
	XORLW	0xFF
		MOVWF	PORTB
; enable register4
		MOVLW	0x04
		MOVWF	RAMportA
		MOVWF	PORTA
; select register4
		MOVLW	1<<_EnableSelect
		IORWF	RAMportA,w
		MOVWF	PORTA
; deselect registers
		MOVLW	(1<<_EnableSelect)^0xFF
		ANDWF	RAMportA,w
		MOVWF	PORTA

; set data for reg5
		MOVF	WrkR5,w
	BTFSC	PORTA,_Inversion
	XORLW	0xFF
		MOVWF	PORTB
; enable register5
		MOVLW	0x05
		MOVWF	RAMportA
		MOVWF	PORTA
; select register5
		MOVLW	1<<_EnableSelect
		IORWF	RAMportA,w
		MOVWF	PORTA
; deselect registers
		MOVLW	(1<<_EnableSelect)^0xFF
		ANDWF	RAMportA,w
		MOVWF	PORTA

		RETURN

;--------------------------------------------------------------------
; initialize variables
Init:
		RETURN

;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
Delay:
#if CLOCK!=D'4000000'
	ERROR	"Unsupported clock value"
#endif
#if !DEBUG
; Delay nn*100ms
			MOVF	DelayValue,w
			MOVWF	DelayVal
DelayS1:
; Delay100ms
			MOVLW	.100
			MOVWF	DelayInt
DelayS2:
			MOVLW	.100
			MOVWF	Delay1
Delay100ms01:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			CLRWDT
			DECFSZ	Delay1,f
			GOTO	Delay100ms01	; 10cmd for one cycle

			DECFSZ	DelayInt,f
			GOTO	DelayS2

			DECFSZ	DelayVal,f
			GOTO	DelayS1
#else
			CLRWDT
#endif
			RETURN

;--------------------------------------------------------------------
PowerOnInit:
; init ports
;				CLRF	PORTA		;
;				CLRF	PORTB		;
;				CLRF	RAMportA
;				CLRF	RAMportB
; Set Bank 0 (00h-7fh)
				BCF	STATUS,RP1
				BCF	STATUS,RP0
#if PIC16F819
; Set PORTA to digital operations
				BSF	STATUS,RP0
				MOVLW	(1<<ADFM)|(1<<PCFG2)|(1<<PCFG1)
				MOVWF	ADCON1	& 0x7F
				BCF	STATUS,RP0
#endif
; Set Bank 1 (80h -ffh)
				BSF	STATUS,RP0
				MOVLW	_Init_A
				MOVWF	PORTA	; TRISA		; Set data direction for PORTA
				MOVLW	_Init_B
				MOVWF	PORTB	; TRISB		; Set data direction for PORTB
				BCF	STATUS,RP0
				RETURN
;--------------------------------------------------------------------

				END
