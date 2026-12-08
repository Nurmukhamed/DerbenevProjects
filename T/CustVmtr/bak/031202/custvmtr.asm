; Date: 2003-1203
;------- Project 'Customized Voltmeter' -------
; Status: initial

#define CLOCK	D'4000000'
#define	PIC16F819	1
#define DEBUG	0


				TITLE	"PROJECT"
				LIST P=16F819
#include <p16f819.inc>        ; processor specific variable definitions
	__CONFIG _CP_ALL & _MCLR_OFF & _PWRTE_ON & _WDT_ON & _INTRC_IO & _DEBUG_OFF & _WRT_ENABLE_OFF & _CPD_OFF & _LVP_OFF & _BODEN_ON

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
_TestData1	EQU	D'500'
		MOVLW	HIGH	_TestData1
		MOVWF	MaxVoltageH
		MOVLW	LOW	_TestData1
		MOVWF	MaxVoltageL
;
_TestData2	EQU	D'200'
		MOVLW	HIGH	_TestData2
		MOVWF	ADC_DataH
		MOVLW	LOW	_TestData2
		MOVWF	ADC_DataL

		BCF	Flag,_DirectCurrent
			CALL	CalculateResult

			CLRWDT
			GOTO	MainCycle
;--------------------------------------------------------------------
; in: ADC_ValueH, ADC_ValueL
; in: MaxVoltageH, MaxVoltageL
; in: Flag,_DirectCurrent
; out: ResultH, ResultL
CalculateResult:
			MOVF	ADC_DataL,w
			MOVWF	Multiplier+0
			MOVF	ADC_DataH,w
			MOVWF	Multiplier+1

			MOVF	MaxVoltageL,w
			MOVWF	Multiplicand+0
			MOVF	MaxVoltageH,w
			MOVWF	Multiplicand+1

			CALL	Mul16x16
#if 1
; range check
			MOVF	Product+3,f
			BTFSS	STATUS,Z
			GOTO	CriticalError
#endif
; divide by D'256'
			MOVF	Product+2,w
			MOVWF	ResultH
			MOVF	Product+1,w
			MOVWF	ResultL
; check AC/DC mode
			BTFSS	Flag,_DirectCurrent
			GOTO	CalculateResultAC
; DC
; divide by 4
			BCF	STATUS,C
			RRF	ResultH,f
			RRF	ResultL,f
			BCF	STATUS,C
			RRF	ResultH,f
			RRF	ResultL,f

			GOTO	CalculateResultRet
CalculateResultAC:
; multiply by D'125'
_Const125		EQU	D'125'
			MOVF	ResultL,w
			MOVWF	Multiplier+0
			MOVF	ResultH,w
			MOVWF	Multiplier+1

			MOVLW	LOW	_Const125
			MOVWF	Multiplicand+0
			MOVLW	HIGH	_Const125
			MOVWF	Multiplicand+1

			CALL	Mul16x16

			MOVF	Product+0,w
			MOVWF	DividendL
			MOVF	Product+1,w
			MOVWF	DividendH
			MOVF	Product+2,w
			MOVWF	DividendG
_Const1414		EQU	D'1414'
			MOVLW	LOW	_Const1414
			MOVWF	DivisorL
			MOVLW	HIGH	_Const1414
			MOVWF	DivisorH
; Divide by D'1414' (2^0.5)
			CALL	FXD2416U
			MOVF	DividendG,w
			BTFSS	STATUS,Z
			GOTO	CriticalError
			MOVF	DividendH,w
			MOVWF	ResultH
			MOVF	DividendL,w
			MOVWF	ResultL
			GOTO	CalculateResultRet
CalculateResultRet:
			RETURN

;--------------------------------------------------------------------
CriticalError:
		GOTO	Start

#include	"div.asm"

;--------------------------------------------------------------------
; Multiply 16x16=32 (by Myke Predko)
; in: Multiplicand(2 bytes), Multiplier(2 bytes)
; out: Product(4 bytes)
; used memory: Mul_Temp(4 bytes)
Mul16x16:
		clrf	Product+0	;  "Product" will be the
		clrf	Product+1	;   Result of the Operation
		clrf	Product+2
		clrf	Product+3
		movf	Multiplicand,w	;  "Mul_Temp" is a 
		movwf	Mul_Temp	;   32 Bit Value to 
		movf	Multiplicand+1,w	;   allow the Multiplicand
		movwf	Mul_Temp+1	;   to be shifted a full 
		clrf	Mul_Temp+2	;   16 times without bits 
		clrf	Mul_Temp+3	;   being lost

		movlw	D'16'	;  Operating on 16 Bits
		movwf	BitCount
Mul16x16_Loop:                            ;  Loop Here for Each Bit
		rrf	Multiplier+1,f	;  Shift the Multiplier down
		rrf	Multiplier+0,f	;   by one
		btfss	STATUS,C	;  If the bit is set, add 
		goto	Mul16x16_Skip	;   the Multiplicand to the Product
		movf	Mul_Temp,W	;  Add the First (LS) Byte
		addwf	Product,f
		movf	Mul_Temp+1,w	;  Add the Second Byte
		btfsc	STATUS,C	;   Skip If Carry Set
		incfsz	Mul_Temp+1,w
		addwf	Product+1,f
		movf	Mul_Temp+2,w	;  Add the Third and Fourth Bytes
		btfsc	STATUS,C            
		incfsz	Mul_Temp+2,w
		addwf	Product+2,f
		movf	Mul_Temp+3,w       
		btfsc	STATUS,C             
		incfsz	Mul_Temp+3,w
		addwf	Product+3,f
Mul16x16_Skip:
;  Shift up Multiplicand and
		bcf	STATUS,C	;   Loop Around
		rlf	Mul_Temp+0,f
		rlf	Mul_Temp+1,f
		rlf	Mul_Temp+2,f
		rlf	Mul_Temp+3,f
		decfsz	BitCount,f
		goto 	Mul16x16_Loop
		RETURN

;--------------------------------------------------------------------
IntHandle:
				CLRF	INTCON
				RETFIE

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

; Set frequency to 4MHz
#if CLOCK==D'4000000'
				BCF	OSCCON & 0x7F,IRCF0
				BCF	OSCCON & 0x7F,IRCF1
				BCF	OSCCON & 0x7F,IRCF2
#else
	ERROR	"Unsupported clock"
#endif

				MOVLW	0x00
; 0x00 - center frequency
				MOVWF	OSCTUNE	& 0x7F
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
