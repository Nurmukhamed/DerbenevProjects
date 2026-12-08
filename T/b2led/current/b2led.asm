; Date: 27-Mar-2003 Rev. A
; Status: initial

; F=??? (RC oscillator)

			TITLE	"Project"
			LIST P=16F870
#include <p16F870.inc>        ; processor specific variable definitions
	__CONFIG _CP_ALL & _RC_OSC & _WDT_ON & _DEBUG_OFF & _WRT_ENABLE_OFF & _CPD_OFF & _LVP_OFF & _BODEN_ON & _PWRTE_ON

			INCLUDE	"const.asm"
			INCLUDE	"ram.asm"
			INCLUDE	"pins.asm"

			ORG	0x0000

			CLRF    PCLATH		; ensure page bits are cleared
			GOTO	Start		; 0000

			ORG	0x0004
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit

Begin:
			CLRWDT
			CALL	UpdateData
			GOTO	Begin

;--------------------------------------------------------------------
UpdateData:
			MOVF	PORTB,w
			ANDLW	(1<<_D0)|(1<<_D1)|(1<<_D2)|(1<<_D3)|(1<<_D4)|(1<<_D5)
			MOVWF	InputData
			CALL	Bin2BCD
			MOVWF	TempData
; 
			SWAPF	TempData,w
			ANDLW	0x0F
			BTFSC	STATUS,Z	; replace '0'
			MOVLW	_SpaceSign	; by ' ' in left position
			CALL	GetLED_Digit
			MOVWF	LED_Data1

			MOVF	TempData,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	LED_Data0
; update LEDs
			INCF	LED_RefreshCounter,f
			BTFSS	LED_RefreshCounter,0
			GOTO	Update1
; update 0
; select none
			BSF	RAMportB,_NotSelect0
			BSF	RAMportB,_NotSelect1
			CALL	UpdatePortB
; 0
			MOVF	LED_Data0,w
			MOVWF	PORTC
; select 0
			BCF	RAMportB,_NotSelect0
			CALL	UpdatePortB
			GOTO	UpdateNxt
Update1:
; update 1
; select none
			BSF	RAMportB,_NotSelect0
			BSF	RAMportB,_NotSelect1
			CALL	UpdatePortB
; 1
			MOVF	LED_Data1,w
			MOVWF	PORTC
			BCF	RAMportB,_NotSelect1
			CALL	UpdatePortB
; select 1
UpdateNxt:
			RETURN

;--------------------------------------------------------------------
;----------- Update PORTA based on memory mirror cell ---------------
; Timing: 8
UpdatePortA:
			MOVWF	temp
			MOVF	RAMportA,w
			MOVWF	PORTA
			MOVF	temp,w
			RETURN

;--------------------------------------------------------------------
;----------- Update PORTB based on memory mirror cell ---------------
UpdatePortB:
			MOVWF	temp
			MOVF	RAMportB,w
			MOVWF	PORTB
			MOVF	temp,w
			RETURN

;--------------------------------------------------------------------
;----------- Update PORTC based on memory mirror cell ---------------
UpdatePortC:
			MOVWF	temp
			MOVF	RAMportC,w
			MOVWF	PORTC
			MOVF	temp,w
			RETURN

;--------------------------------------------------------------------
;---------------------- Bin to BCD Conversion -----------------------
; Timing: 13 (incl. CALL)
Bin2BCD:
#if 1
		MOVWF	BCD_temp
; Range check
		MOVLW	Bin2BCD_TableEnd-Bin2BCD_Table-1
		SUBWF	BCD_temp,w		; check for range
		BTFSC	STATUS,C

		GOTO	Bin2BCD_Error		;C=0 if (-)
		MOVF	BCD_temp,w
Bin2BCD_Ok1:
		MOVWF	Offset
		GOTO	Bin2BCD_Lookup

Bin2BCD_Error:	MOVLW	Bin2BCD_TableEnd-Bin2BCD_Table-1	; last value from table
		GOTO	Bin2BCD_Ok1

Bin2BCD_Lookup:
		MOVLW	LOW Bin2BCD_Table	;
		ADDWF	Offset,f		; Offset is [00..10h]
		MOVLW	HIGH Bin2BCD_Table
		BTFSC	STATUS,C
		ADDLW	0x01
		MOVWF	PCLATH

		MOVF	Offset,w
#if (Bin2BCD_Table>>8)!=(Bin2BCD_TableEnd>>8)
	Error "Segment Error"
#endif
		MOVWF	PCL			; load computed offset in PCL
#endif

; get the next nearest address 0xNN00
		ORG	(((($>>8)&0xFF)+1)<<8)
;--------------------------------------------------------------------
Bin2BCD_Table:
		RETLW	0x00
		RETLW	0x01
		RETLW	0x02
		RETLW	0x03
		RETLW	0x04
		RETLW	0x05
		RETLW	0x06
		RETLW	0x07
		RETLW	0x08
		RETLW	0x09
		RETLW	0x10
		RETLW	0x11
		RETLW	0x12
		RETLW	0x13
		RETLW	0x14
		RETLW	0x15
		RETLW	0x16
		RETLW	0x17
		RETLW	0x18
		RETLW	0x19
		RETLW	0x20
		RETLW	0x21
		RETLW	0x22
		RETLW	0x23
		RETLW	0x24
		RETLW	0x25
		RETLW	0x26
		RETLW	0x27
		RETLW	0x28
		RETLW	0x29
		RETLW	0x30
		RETLW	0x31
		RETLW	0x32
		RETLW	0x33
		RETLW	0x34
		RETLW	0x35
		RETLW	0x36
		RETLW	0x37
		RETLW	0x38
		RETLW	0x39
		RETLW	0x40
		RETLW	0x41
		RETLW	0x42
		RETLW	0x43
		RETLW	0x44
		RETLW	0x45
		RETLW	0x46
		RETLW	0x47
		RETLW	0x48
		RETLW	0x49
		RETLW	0x50
		RETLW	0x51
		RETLW	0x52
		RETLW	0x53
		RETLW	0x54
		RETLW	0x55
		RETLW	0x56
		RETLW	0x57
		RETLW	0x58
		RETLW	0x59
		RETLW	0x60
		RETLW	0x61
		RETLW	0x62
		RETLW	0x63
		RETLW	0x64
		RETLW	0x65
		RETLW	0x66
		RETLW	0x67
		RETLW	0x68
		RETLW	0x69
		RETLW	0x70
		RETLW	0x71
		RETLW	0x72
		RETLW	0x73
		RETLW	0x74
		RETLW	0x75
		RETLW	0x76
		RETLW	0x77
		RETLW	0x78
		RETLW	0x79
		RETLW	0x80
		RETLW	0x81
		RETLW	0x82
		RETLW	0x83
		RETLW	0x84
		RETLW	0x85
		RETLW	0x86
		RETLW	0x87
		RETLW	0x88
		RETLW	0x89
		RETLW	0x90
		RETLW	0x91
		RETLW	0x92
		RETLW	0x93
		RETLW	0x94
		RETLW	0x95
		RETLW	0x96
		RETLW	0x97
		RETLW	0x98
		RETLW	0x99
Bin2BCD_TableEnd:

;--------------------------------------------------------------------
GetLED_Digit:
			MOVWF	LED_Digit
;			MOVF	LED_Digit,w		; check for range
			SUBLW	LED_Table1_end-LED_Table1-1
			BTFSS	STATUS,C
			GOTO	LEDerror		;C=0 if (-)
			MOVF	LED_Digit,w
LEDok1:
			MOVWF	Offset
			CALL	LED1
;			BTFSS	ElapsedTimeL,0
;			IORLW	80h		; Set segment H
;			MOVWF	_LED_Data
			RETURN	

LEDerror:		MOVLW	LED_Table1_end-LED_Table1-1 ;last value from table
			GOTO	LEDok1

LED1:
			MOVLW	LOW LED_Table1		;
			ADDWF	Offset,f		; Offset is [00..10h]
			MOVLW	HIGH LED_Table1
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	Offset,w		
			MOVWF	PCL			; load computed offset in PCL
LED_Table1:
			RETLW	B'00111111'^0xFF		; 0	00
			RETLW	B'00000110'^0xFF		; 1	01
			RETLW	B'01011011'^0xFF		; 2	02
			RETLW	B'01001111'^0xFF		; 3	03
			RETLW	B'01100110'^0xFF		; 4	04
			RETLW	B'01101101'^0xFF		; 5	05
			RETLW	B'01111101'^0xFF		; 6	06
			RETLW	B'00100111'^0xFF		; 7	07
			RETLW	B'01111111'^0xFF		; 8	08
			RETLW	B'01101111'^0xFF		; 9	09
GetSym_A:		RETLW	B'01110111'^0xFF		; A	0A
			RETLW	B'01111100'^0xFF		; b	0B
GetSym_C:		RETLW	B'00111001'^0xFF		; C	0C
GetSym_d:		RETLW	B'01011110'^0xFF		; d	0D
			RETLW	B'01111001'^0xFF		; e	0E
			RETLW	B'01110001'^0xFF		; f	0F
GetSym_Space:		RETLW	B'00000000'^0xFF		; ' '	10
GetSym_Minus:		RETLW	B'01000000'^0xFF		; '-'	11
			RETLW	B'01100011'^0xFF		; 'o' (upper)	12
			RETLW	B'00111000'^0xFF		; 'L'
			RETLW	B'00111110'^0xFF		; 'U'	 Out of Range
LED_Table1_end:
_SpaceSign		EQU	10h			; ' '
_MinusSign		EQU	11h			; '-'
_O_Sign			EQU	12h			; 'o'
_L_Sign			EQU	13h			; 'L'
_U_Sign			EQU	14h			; 'U'

GetSym_n:		RETLW	B'01010100'^0xFF		; n
GetSym_c:		RETLW	B'01011000'^0xFF		; c
GetSym_P:		RETLW	B'01110011'^0xFF		; 'P'

;------------------ Initialization on power-on ----------------------
PowerOnInit:
; disable interrupts
			CLRF	INTCON
; Set Bank 0 (00h-7fh)
			BCF	STATUS,RP1
			BCF	STATUS,RP0

; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
; set operating mode for PORTA - digital operations
			MOVLW	(1<<PCFG2)|(1<<PCFG1)
			MOVWF	ADCON1
			MOVLW	_Init_A
			MOVWF	PORTA	; TRISA		; Set data direction for PORTA
			MOVLW	_Init_B
			MOVWF	PORTB	; TRISB		; Set data direction for PORTB
			MOVLW	_Init_C
			MOVWF	PORTC	; TRISC		; Set data direction for PORTC
			BCF	STATUS,RP0

			MOVLW	(1<<_NotSelect0)|(1<<_NotSelect1)
			MOVWF	RAMportB
			MOVWF	PORTB
			CLRF	RAMportA
			MOVWF	PORTA
			MOVLW	(1<<_SegA)|(1<<_SegB)|(1<<_SegC)|(1<<_SegD)|(1<<_SegE)|(1<<_SegF)|(1<<_SegG)|(1<<_SegH)	; 
			MOVWF	RAMportC
			MOVWF	PORTC

; initialize variables
			RETURN

;--------------------------------------------------------------------

			END

