; Date: 2005-0508a
;------- Project 'FAN speed controller' -------
; Status: initial

#define CLOCK	D'4000000'
#define	PIC12F675	1
#define DEBUG	0


			TITLE	"PROJECT"
			LIST P=12F675
#include <p12f675.inc>        ; processor specific variable definitions
	__CONFIG  _CP_ON & _WDT_ON & _BODEN_ON & _PWRTE_ON & _INTRC_OSC_NOCLKOUT & _MCLRE_OFF

#include		"ram.asm"
#include		"pins.asm"
#include		 "const.asm"

			ORG	0000h

			GOTO	Start		; 0000
			NOP			; 0001
			NOP			; 0002
			NOP			; 0003
			GOTO	IntHandle	; 0004

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit
#if 0
; DEBUG
; in: ADC_ResultH, ADC_ResultL
_Value	EQU	D'381'
	MOVLW	HIGH	_Value
	MOVWF	ADC_ResultH
	MOVLW	LOW	_Value
	MOVWF	ADC_ResultL
	CALL	GetBCD_Temperature
	GOTO	$
#endif
;--------------------------------------------------------------------
			CALL	SetOverheatLED
; Start FAN at full speed for 3 seconds
			CALL	SetPWM_Output
			CALL	Delay1s
			CALL	ClearOverheatLED
			CALL	Delay1s
			CALL	Delay1s

			CALL	SW_PWM_Init
			CALL	ADC_Init
			CALL	GetADC_A0_Init
;--------------------------------------------------------------------
MainCycle:
			CLRWDT
			CALL	DoPWM
;			GOTO	MainCycle

			CALL	GetADC_A0
			BTFSS	Flag,_ADC_Done
			GOTO	MainCycle01		; not done
; check overflow condition
			BTFSS	Flag,_ADC_Overflow
			GOTO	MainCycle02n
; overflow
			CALL	SetPWM_Output
			CALL	SetOverheatLED
			CALL	GetADC_A0_Init
			GOTO	MainCycle01
MainCycle02n:
; got ADC result here
;	CALL	SetOverheatLED
			CALL	GetBCD_Temperature
			MOVWF	temp
;	CALL	ClearOverheatLED
;	MOVLW	D'20'+d'55'
			MOVWF	temp
			MOVLW	D'30'+D'55'
			SUBWF	temp,w
			BTFSS	STATUS,C
			GOTO	MainCycle02a
			MOVLW	D'50'+D'55'
			SUBWF	temp,w
			BTFSS	STATUS,C
			GOTO	MainCycle02b
			MOVLW	D'60'+D'55'
			SUBWF	temp,w
			BTFSS	STATUS,C
			GOTO	MainCycle02c
			MOVLW	D'90'+D'55'
			SUBWF	temp,w
			BTFSS	STATUS,C
			GOTO	MainCycle02d
; 
			GOTO	MainCycle02d
MainCycle02:
			GOTO	MainCycle01
MainCycle02a:
			MOVLW	D'13'
			MOVWF	PWM_Value
			GOTO	MainCycle01c
MainCycle02b:
			MOVLW	D'20'
			MOVWF	PWM_Value
			GOTO	MainCycle01c
MainCycle02c:
			MOVLW	D'30'
			MOVWF	PWM_Value
			GOTO	MainCycle01c
MainCycle02d:
			MOVLW	D'90'
			MOVWF	PWM_Value
			CALL	SetOverheatLED
			CALL	GetADC_A0_Init
			GOTO	MainCycle01
MainCycle01c:
			CALL	ClearOverheatLED
			CALL	GetADC_A0_Init
MainCycle01:
			GOTO	MainCycle

;--------------------------------------------------------------------
SetOverheatLED:
			BSF	RAM_GPIO,_OverheatOut
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
			RETURN
;--------------------------------------------------------------------
ClearOverheatLED:
			BCF	RAM_GPIO,_OverheatOut
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
			RETURN

;--------------------------------------------------------------------
SetPWM_Output:
			BSF	RAM_GPIO,_PWM_Out
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
			RETURN
;--------------------------------------------------------------------
SW_PWM_Init:
; clear PWM output
			BCF	RAM_GPIO,_PWM_Out
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
; initialize PWM variables
			MOVLW	D'100'
			MOVWF	PWM_Period
			MOVLW	D'15'
			MOVWF	PWM_Value
			CLRF	PWM_Counter
			RETURN
;--------------------------------------------------------------------
DoPWM:
; range check
; if PWM_Value>PWM_Period then PWM_Value=PWM_Period
			MOVF	PWM_Value,w
			SUBWF	PWM_Period,w
			BTFSC	STATUS,C
			GOTO	DoPWM_01
; 
			MOVF	PWM_Period,w
			MOVWF	PWM_Value
DoPWM_01:
			MOVF	PWM_Value,w
			SUBWF	PWM_Counter,w
;			BTFSS	STATUS,C
;			GOTO	DoPWM_02
; clear PWM output
			BCF	RAM_GPIO,_PWM_Out
			BTFSS	STATUS,C
			BSF	RAM_GPIO,_PWM_Out
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
;DoPWM_02:
; inc PWM counter
			INCF	PWM_Counter,f
; check for last value
			MOVF	PWM_Period,w
			SUBWF	PWM_Counter,w
			BTFSS	STATUS,C
			GOTO	DoPWM_03
; finished
; clear PWM output
			BCF	RAM_GPIO,_PWM_Out
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
; clear counter
			CLRF	PWM_Counter
DoPWM_03:
			RETURN

;--------------------------------------------------------------------
ADC_Init:
; right-justified result, Vref
			MOVLW	(1<<ADFM)|(1<<VCFG)
			MOVWF	ADCON0
; enable ADC
			BSF	ADCON0,ADON

			BSF	STATUS,RP0	; set page 1
			CLRF	ANSEL
; set ADC frequency
			BSF	ANSEL,ADCS0

; enable analog pins
			BSF	ANSEL,ANS0	; T_ADC
			BSF	ANSEL,ANS1	; Vref
			BSF	ANSEL,ANS2	; FAN_VoltageADC
			BCF	STATUS,RP0	; set page 0


			RETURN
;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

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

			MOVLW	0x00	;D'1' or D'16' or D'256'(0x00)
			MOVWF	ADC_SamplesCounter
			BCF	PIR1,ADIF
		BSF	STATUS,RP0
		BCF	PIE1 & 0x7F,ADIE
		BCF	STATUS,RP0
			BCF	Flag,_ADC_Done
			BSF	ADCON0,GO
			GOTO	GetADC_A0_Ret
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
			CLRF	ADC_ResultH
			CLRF	ADC_ResultL
			GOTO	GetADC_A0_Ret
GetADC_A0_02:
; get result
;;		BCF	INTCON,GIE
			MOVF	ADRESH,w
			MOVWF	ADC_DataH
			BSF	STATUS,RP0
			MOVF	ADRESL & 0x7F,w
			BCF	STATUS,RP0
			MOVWF	ADC_DataL
;;		BSF	INTCON,GIE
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
; got Result
#if 0
; (div 1)
			MOVF	ADC_SumL,w
			MOVWF	ADC_ResultL
			MOVF	ADC_SumH,w
			MOVWF	ADC_ResultH
#endif
#if 0
; (div 16)
			CLRF	ADC_ResultL
			CLRF	ADC_ResultH
			SWAPF	ADC_SumL,w
			ANDLW	0x0F
			IORWF	ADC_ResultL,f
			SWAPF	ADC_SumH,w
			ANDLW	0xF0
			IORWF	ADC_ResultL,f
			SWAPF	ADC_SumH,w
			ANDLW	0x0F
			IORWF	ADC_ResultH,f
			SWAPF	ADC_SumG,w
			ANDLW	0xF0
			IORWF	ADC_ResultH,f
#endif
#if 1
; (div 256)
			MOVF	ADC_SumH,w
			MOVWF	ADC_ResultL
			MOVF	ADC_SumG,w
			MOVWF	ADC_ResultH
#endif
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
GetADC_A0_Init:
; right-justified result, Vref
			MOVLW	(1<<ADFM)|(1<<VCFG)
			MOVWF	ADCON0
; enable ADC
			BSF	ADCON0,ADON

			BSF	STATUS,RP0	; set page 1
			CLRF	ANSEL
; set ADC frequency
			BSF	ANSEL,ADCS0
			BSF	ANSEL,ANS0	; T_ADC
			BSF	ANSEL,ANS1	; Vref
			BSF	ANSEL,ANS2	; FAN_VoltageADC
			BCF	STATUS,RP0	; set page 0
; select RA0/AN0 input
#if CLOCK>D'4000000'
	ERROR	"Clock Frequency is too high for ADC"
#endif
			BCF	Flag,_ADC_Start
			BCF	Flag,_ADC_Init
			BCF	Flag,_ADC_Done
			MOVLW	HIGH	_ADC_Timeout
			MOVWF	ADC_CounterH
			MOVLW	LOW	_ADC_Timeout
			MOVWF	ADC_CounterL
			RETURN

;--------------------------------------------------------------------
#include	"delays.asm"

;--------------------------------------------------------------------
CriticalError:
CriticalErrorLoop:
			CLRWDT
			BSF	RAM_GPIO,_OverheatOut
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
			CALL	Delay100ms
			BCF	RAM_GPIO,_OverheatOut
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
			CALL	Delay100ms
			GOTO	CriticalErrorLoop
			
;--------------------------------------------------------------------
PowerOnInit:
#if PIC12F675
			MOVLW	0x00
			MOVWF	RAM_GPIO
			MOVWF	GPIO

; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0

			MOVLW	_Init_GPIO
			MOVWF	GPIO	;TRISIO		; Set data direction for GPIO
			BCF	STATUS,RP0
; set interrupt values
			BCF	INTCON,GIE
			CLRWDT
			BSF	STATUS,RP0
			MOVLW	(1<<NOT_GPPU)|(1<<PSA)|(1<<PS2)|(1<<PS1)|(1<<PS0)|(1<<T0SE)
			MOVWF	OPTION_REG & 0x7F	; OPTION_REG
			BCF	STATUS,RP0
			RETURN
#endif

;--------------------------------------------------------------------
; in: ADC_ResultH, ADC_ResultL
GetBCD_Temperature:
; check ADC range validity
_ADC_TempMin			EQU	D'381'-1
				MOVLW	HIGH	_ADC_TempMin
				SUBWF	ADC_ResultH,w
				BTFSS	STATUS,Z
				GOTO	BATTERY_CalculateDataC01
				MOVLW	LOW	_ADC_TempMin
				SUBWF	ADC_ResultL,w
BATTERY_CalculateDataC01:
				BTFSS	STATUS,C
				RETLW	d'205'	; error
; ADC-=_ADC_TempMin
				MOVLW	HIGH	_ADC_TempMin
				SUBWF	ADC_ResultH,f
				MOVLW	LOW	_ADC_TempMin
				SUBWF	ADC_ResultL,f
				BTFSS	STATUS,C
				DECF	ADC_ResultH,f

; get result from table
			MOVLW	HIGH	ADC_TempBCD_DataTable
			ADDWF	ADC_ResultH,w
			MOVWF	PCLATH
			MOVLW	LOW	ADC_TempBCD_DataTable
			ADDWF	ADC_ResultL,w
			MOVWF	temp
			BTFSC	STATUS,C
			INCF	PCLATH,f
			MOVF	temp,w
			MOVWF	PCL

;--------------------------------------------------------------------
ADC_TempBCD_DataTable:
#include	"kty81_220.asm"

;--------------------------------------------------------------------

			END
