; Date: 2003-1206
;------- Project 'Customized Voltmeter' -------
; Status: initial

#define CLOCK	D'1000000'
#define	PIC16F819	1
#define DEBUG	0


				TITLE	"PROJECT"
				LIST P=16F819
#include <p16f819.inc>        ; processor specific variable definitions
	__CONFIG _CP_ALL & _MCLR_OFF & _PWRTE_ON & _WDT_OFF & _INTRC_IO & _DEBUG_OFF & _WRT_ENABLE_OFF & _CPD_OFF & _LVP_OFF & _BODEN_OFF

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
#include	"buttons.asm"
#include	"refresh.asm"

;--------------------------------------------------------------------
Start:
				CALL	PowerOnInit
; turn LEDs off
				CALL	SelectNone
; Read MaxVoltage setting

_MaxVoltageSetting	EQU	D'500'
		MOVLW	LOW	_MaxVoltageSetting
		MOVWF	MaxVoltageL
		MOVLW	HIGH	_MaxVoltageSetting
		MOVWF	MaxVoltageH
#if 0
; test
; in: ADC_ResultH, ADC_ResultL
; in: MaxVoltageH, MaxVoltageL
; in: Flag,_DirectCurrent
; out: ResultH, ResultL
_ADC_Test	EQU	D'1023'
		MOVLW	HIGH	_ADC_Test
		MOVWF	ADC_ResultH
		MOVLW	LOW	_ADC_Test
		MOVWF	ADC_ResultL
		BSF	Flag,_DirectCurrent

		CALL	CalculateResult
			MOVF	ResultL,w
			MOVWF	BinL
			MOVF	ResultH,w
			MOVWF	BinH
			CALL	BIN2BCD


#endif
; initialize
		CALL	InitButton0
		CALL	InitButton1
		CALL	EnableInterrupts
; set initial screen '---'
		CALL	GetSym_Minus
		MOVWF	Digit0
		MOVWF	Digit1
		MOVWF	Digit2

		CALL	Delay100ms
; check buttons
ChkConfigMode:
		MOVLW	(1<<_Button0)|(1<<_Button1)
		ANDWF	ButtonState,w
		SUBLW	(1<<_Button0)|(1<<_Button1)
		BTFSC	STATUS,Z
		GOTO	ConfigMode
#if 0
; 
	SWAPF	ButtonState,w
	ANDLW	0x0F
	CALL	GetLED_Digit
	MOVWF	Digit1
	MOVF	ButtonState,w
	ANDLW	0x0F
	CALL	GetLED_Digit
	MOVWF	Digit0
		GOTO	ChkConfigMode
#endif
		CALL	GetADC_A0_Init

;--------------------------------------------------------------------
MainCycle:
		BCF	Flag,_ADC_Start		; start ADC process
MainCycle01:
		CLRWDT
		CALL	CheckButton0
		CALL	CheckButton1

		CALL	GetADC_A0
		BTFSS	Flag,_ADC_Done
		GOTO	MainCycle01
; check overflow condition
		BTFSS	Flag,_ADC_Overflow
		GOTO	MainCycle02
; Display 'uuu'
		CALL	GetSym_U
		MOVWF	Digit0
		MOVWF	Digit1
		MOVWF	Digit2
		GOTO	MainCycle
MainCycle02:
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
		MOVWF	ADC_ResultH
		MOVLW	LOW	_TestData2
		MOVWF	ADC_ResultL
#endif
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
			GOTO	OutOfRangeError1
			SWAPF	bcd2,w
			ANDLW	0x0F
			BTFSS	STATUS,Z
			GOTO	OutOfRangeError2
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
			MOVF	ADC_ResultH,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit2
			SWAPF	ADC_DataL,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit1
			MOVF	ADC_ResultL,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit0
#endif
			GOTO	MainCycle
;--------------------------------------------------------------------
ConfigMode:
; set initial screen '000'
		MOVLW	0x0A
		CALL	GetLED_Digit
		MOVWF	Digit0
		MOVWF	Digit1
		MOVWF	Digit2
ConfigMode01:
		CLRWDT
		GOTO	ConfigMode01
;--------------------------------------------------------------------
StartupDelay:
			CALL	Delay1s
			RETURN
;--------------------------------------------------------------------
GetADC_A0_Init:
; select RA0/AN0 input
			MOVLW	(1<<ADON)|(1<<ADCS1)	; OSC/32 - ok
			MOVWF	ADCON0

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
_ADC_MaxValue		EQU	0x03FF
; out: ADC_ResultH, ADC_ResultL
; in/out: Flag,_ADC_Start
; out: Flag,_ADC_Done
; out: Flag,_ADC_Overflow
GetADC_A0:
		BCF	Flag,_ADC_Overflow

		BTFSS	Flag,_ADC_Start
		GOTO	GetADC_A0_Inactive
; ADC is active
		BTFSC	Flag,_ADC_Done
		GOTO	GetADC_A0_Ret		; already finished

		BTFSC	Flag,_ADC_Init
		GOTO	GetADC_A0_01
; init
		BSF	Flag,_ADC_Init
			CLRF	ADC_SumG
			CLRF	ADC_SumH
			CLRF	ADC_SumL

			CLRF	ADC_SamplesCounter
		BCF	PIR1,ADIF
	BSF	STATUS,RP0
		BCF	PIE1 & 0x7F,ADIE
	BCF	STATUS,RP0
			GOTO	$+1
		BCF	Flag,_ADC_Done
			BSF	ADCON0,GO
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
	BCF	INTCON,GIE
			MOVF	ADRESH,w
			MOVWF	ADC_DataH
			BSF	STATUS,RP0
			MOVF	ADRESL & 0x7F,w
			BCF	STATUS,RP0
			MOVWF	ADC_DataL
		BSF	INTCON,GIE
#if 1
; add to sum
		MOVF	ADC_DataL,w
		ADDWF	ADC_SumL,f

		MOVF	ADC_DataH,w
		BTFSC	STATUS,C
		INCFSZ	ADC_DataH,w
		ADDWF	ADC_SumH,f

		MOVLW	0x01
		BTFSC	STATUS,C
		ADDWF	ADC_SumG,f

		DECF	ADC_SamplesCounter,f
		BTFSC	STATUS,Z
		GOTO	GetADC_A0_Fin

			BSF	ADCON0,GO
#endif
		GOTO	GetADC_A0_Ret
GetADC_A0_Fin:
		BSF	Flag,_ADC_Done
; got Result (div 256)
		MOVF	ADC_SumH,w
		MOVWF	ADC_ResultL
		MOVF	ADC_SumG,w
		MOVWF	ADC_ResultH
; check result
; Compare higher bytes
			MOVLW	HIGH	_ADC_MaxValue
			SUBWF	ADC_ResultH,w
			BTFSS	STATUS,Z
			GOTO	GetADC_A0_NZ
; Compare lower bytes
			MOVLW	LOW	_ADC_MaxValue
			SUBWF	ADC_ResultL,w
GetADC_A0_NZ:
			BTFSS	STATUS,C
			GOTO	GetADC_A0_Exit			; Result<max
; ADC overflow (max value)
			BSF	Flag,_ADC_Overflow
			GOTO	GetADC_A0_Ret
; ADC result is less than maximum
GetADC_A0_Exit:
			BCF	Flag,_ADC_Overflow
			GOTO	GetADC_A0_Ret
GetADC_A0_Ret:
			RETURN
ADC_TimeoutError:
			MOVLW	_ADC_TimeoutError
			GOTO	CriticalError

;--------------------------------------------------------------------
; in: ADC_ResultH, ADC_ResultL
; in: MaxVoltageH, MaxVoltageL
; in: Flag,_DirectCurrent
; out: ResultH, ResultL
CalculateResult:
			MOVF	ADC_ResultL,w
			MOVWF	Multiplier+0
			MOVF	ADC_ResultH,w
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
			GOTO	OutOfRangeError4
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
			GOTO	OutOfRangeError3
			MOVF	DividendH,w
			MOVWF	ResultH
			MOVF	DividendL,w
			MOVWF	ResultL
			GOTO	CalculateResultRet
CalculateResultRet:
			RETURN

;--------------------------------------------------------------------
OutOfRangeError1:
			MOVLW	_OutOfRangeError1
			GOTO	CriticalError
OutOfRangeError2:
			MOVLW	_OutOfRangeError2
			GOTO	CriticalError
OutOfRangeError3:
			MOVLW	_OutOfRangeError3
			GOTO	CriticalError
OutOfRangeError4:
			MOVLW	_OutOfRangeError4
			GOTO	CriticalError
;--------------------------------------------------------------------
CriticalError:
; prepare screen
			MOVWF	ErrorCodeHex
			MOVLW	0x0E
			CALL	GetLED_Digit
			MOVWF	Digit2
			SWAPF	ErrorCodeHex,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit1
			MOVF	ErrorCodeHex,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit0
CriticalError01:
			CLRWDT
;			CALL	LED_Refresh
			GOTO	CriticalError01

#include	"div.asm"
#include	"mul16x16.asm"

;--------------------------------------------------------------------
IntHandle:
; keep registers
		MOVWF	IntKeepW
		SWAPF	STATUS,W
		CLRF	STATUS		;bank 0, regardless of current bank, Clears IRP,RP1,RP0
		MOVWF	IntKeepStatus
		MOVF	PCLATH,w
		MOVWF	IntKeepPCLATH
; ISR itself

		BTFSS	INTCON,TMR0IF
		GOTO	IntHandle01
; 
		CALL	LED_Refresh
		BCF	INTCON,TMR0IF
IntHandle01:
		CLRF	INTCON
		BSF	INTCON,TMR0IE
; restore registers
		MOVF	IntKeepPCLATH,w
		MOVWF	PCLATH
		SWAPF	IntKeepStatus,w
		MOVWF	STATUS
		SWAPF	IntKeepW,f
		SWAPF	IntKeepW,w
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
EnableInterrupts:
				BSF	STATUS,RP0
			BCF	OPTION_REG & 0x7F,T0CS
			BCF	OPTION_REG & 0x7F,PS2
			BCF	OPTION_REG & 0x7F,PS1
			BCF	OPTION_REG & 0x7F,PS0
			BCF	OPTION_REG & 0x7F,PSA
				BCF	STATUS,RP0

			CLRF	TMR0
			NOP
			BCF	INTCON,TMR0IF
			BSF	INTCON,TMR0IE
			BSF	INTCON,GIE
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
				BSF	OSCCON & 0x7F,IRCF1	; c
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
; disable interrupts on ADC
		CLRF	PIE1 & 0x7F	; ADIE, SSPIE, CCP1IE, TMR2IE, TMR1IE
				BCF	STATUS,RP0

				RETURN
;--------------------------------------------------------------------
Delay1s:
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			RETURN

;--------------------------------------------------------------------
Delay100ms:
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			RETURN

;--------------------------------------------------------------------
Delay10ms:
			MOVLW	D'192'
			MOVWF	DelayVal01
Delay10ms01:
			MOVLW	D'11'
			MOVWF	DelayVal02
Delay10ms02:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			CLRWDT
			DECFSZ	DelayVal02,f
			GOTO	Delay10ms02
			NOP
			GOTO	$+1
			GOTO	$+1
			DECFSZ	DelayVal01,f
			GOTO	Delay10ms01
			RETURN
;--------------------------------------------------------------------

				END
