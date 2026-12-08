; Date: 2003-1203
;------- Project 'Customized Voltmeter' -------
; Status: initial

#define CLOCK	D'1000000'
#define	PIC16F819	1
#define DEBUG	0


				TITLE	"PROJECT"
				LIST P=16F819
#include <p16f819.inc>        ; processor specific variable definitions
	__CONFIG _CP_ALL & _MCLR_OFF & _PWRTE_ON & _WDT_ON & _INTRC_IO & _DEBUG_OFF & _WRT_ENABLE_OFF & _CPD_OFF & _LVP_OFF & _BODEN_OFF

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
#include	"bin2bcd.asm"
#include	"led7seg.asm"
#include	"refresh.asm"
;--------------------------------------------------------------------
Start:
				CALL	PowerOnInit
; Read MaxVoltage setting

_MaxVoltageSetting	EQU	D'500'
		MOVLW	LOW	_MaxVoltageSetting
		MOVWF	MaxVoltageL
		MOVLW	HIGH	_MaxVoltageSetting
		MOVWF	MaxVoltageH

#if 0
	CLRF	PORTA
	CLRF	PORTB
aaa:
	clrwdt
	goto	aaa
	MOVLW	0x00
	CALL	GetLED_Digit
	MOVWF	Digit0
	MOVLW	0x01
	CALL	GetLED_Digit
	MOVWF	Digit1
	MOVLW	0x02
	CALL	GetLED_Digit
	MOVWF	Digit2
Start1:
	CLRWDT
	CALL	LED_Refresh
	GOTO	Start1
#endif
;--------------------------------------------------------------------
MainCycle:
		BCF	Flag,_ADC_Start		; start ADC process
MainCycle01:
		CLRWDT
		CALL	LED_Refresh

		CALL	GetADC_A0
		BTFSS	Flag,_ADC_Done
		GOTO	MainCycle01
#if 0
; TEST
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
#endif
			CALL	GetADC_Data

			BSF	Flag,_DirectCurrent

			CALL	CalculateResult
			MOVF	ResultL,w
			MOVWF	BinL
			MOVF	ResultH,w
			MOVWF	BinH
			CALL	BIN2BCD
; check result validity
			MOVF	bcd1,w
			BTFSS	STATUS,Z
			GOTO	CriticalError
			SWAPF	bcd2,w
			ANDLW	0x0F
			BTFSS	STATUS,Z
			GOTO	CriticalError
; display result
#if 1
			MOVF	bcd2,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit2
			SWAPF	bcd3,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit1
			MOVF	bcd3,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit0
#endif
#if 0
; Display ADC (hex)
			MOVF	ADC_DataH,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit2
			SWAPF	ADC_DataL,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit1
			MOVF	ADC_DataL,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit0
#endif
			GOTO	MainCycle
;--------------------------------------------------------------------
; out: zero flag is set if data
GetADC_Data:
			RETURN
;--------------------------------------------------------------------
GetADC_A0_Init:
			BCF	Flag,_ADC_Start
			BCF	Flag,_ADC_Init
			BCF	Flag,_ADC_Done
			MOVLW	HIGH	_ADC_Timeout
			MOVWF	ADC_CounterH
			MOVLW	LOW	_ADC_Timeout
			MOVWF	ADC_CounterL
			RETURN

;--------------------------------------------------------------------
_ADC_Timeout		EQU	0xFFFF
; out: ADC_DataH, ADC_DataL
; in/out: Flag,_ADC_Start
; out: Flag,_ADC_Done
GetADC_A0:
		BTFSS	Flag,_ADC_Start
		GOTO	GetADC_A0_Inactive
; ADC is active
		BTFSC	Flag,_ADC_Done
		GOTO	GetADC_A0_Ret		; already finished

		BTFSC	Flag,_ADC_Init
		GOTO	GetADC_A0_01
		BSF	Flag,_ADC_Init

			BCF	PIR1,ADIF
; select RA0/AN0 input
			MOVLW	(1<<ADON)|(1<<ADCS1)	; OSC/32 - ok
			MOVWF	ADCON0
			GOTO	$+1
			BSF	ADCON0,GO

		BCF	Flag,_ADC_Done
			GOTO	GetADC_A0_Ret
;
GetADC_A0_01:
			BTFSS	ADCON0,NOT_DONE
			GOTO	GetADC_A0_02

			DECF	ADC_CounterL,f
			INCF	ADC_CounterL,w
			BTFSC	STATUS,Z
			DECF	ADC_CounterL,f
			MOVF	ADC_CounterL,w
			IORWF	ADC_CounterH,w
			BTFSC	STATUS,Z
			GOTO	ADC_TimeoutError
			GOTO	GetADC_A0_Ret
GetADC_A0_Inactive:
			BSF	Flag,_ADC_Start
			BCF	Flag,_ADC_Init
			BCF	Flag,_ADC_Done
			MOVLW	HIGH	_ADC_Timeout
			MOVWF	ADC_CounterH
			MOVLW	LOW	_ADC_Timeout
			MOVWF	ADC_CounterL

			GOTO	GetADC_A0_Ret
GetADC_A0_02:
; get result
			MOVF	ADRESH,w
			MOVWF	ADC_DataH
			BSF	STATUS,RP0
			MOVF	ADRESL & 0x7F,w
			BCF	STATUS,RP0
			MOVWF	ADC_DataL
		BSF	Flag,_ADC_Done
			GOTO	GetADC_A0_Ret
GetADC_A0_Ret:
			RETURN
ADC_TimeoutError:
			GOTO	CriticalError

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
#include	"mul16x16.asm"

;--------------------------------------------------------------------
IntHandle:
				CLRF	INTCON
				RETFIE

;--------------------------------------------------------------------
UpdatePortA:
			MOVF	RAMportA,w
			MOVWF	PORTA
			RETURN
;--------------------------------------------------------------------
UpdatePortB:
			MOVF	RAMportB,w
			MOVWF	PORTB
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
				MOVLW	(1<<ADFM)|(1<<PCFG2)|(1<<PCFG0)
				MOVWF	ADCON1	& 0x7F

; Set frequency to 4MHz
#if CLOCK==D'1000000'
				BCF	OSCCON & 0x7F,IRCF0
				BCF	OSCCON & 0x7F,IRCF1
				BSF	OSCCON & 0x7F,IRCF2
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
