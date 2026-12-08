; Date: 2004-1029
;------- Project 'LED_3x2' -------
; Status: initial

#define CLOCK	D'4000000'
#define	PIC16F870	1
#define DEBUG	0


			TITLE	"PROJECT"

			LIST P=16F870
#include <p16f870.inc>        ; processor specific variable definitions
	__CONFIG _CP_OFF & _XT_OSC & _WDT_OFF & _DEBUG_OFF & _WRT_ENABLE_OFF & _CPD_OFF & _LVP_OFF & _BODEN_ON & _PWRTE_ON

#include		"ram.asm"
#include		"pins.asm"
#include		"const.asm"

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
; turn LEDs off
			CALL	SelectNone
; initialize
			CALL	InitSelectButton
			CALL	InitSetButton
; 
			CALL	LED_Init
; set initial screen '---','---'
			CALL	GetSym_Minus
			MOVWF	LED_Digit0
			MOVWF	LED_Digit1
			MOVWF	LED_Digit2
			MOVWF	LED_Digit3
			MOVWF	LED_Digit4
			MOVWF	LED_Digit5

			CALL	EnableInterrupts
;--------------------------------------------------------------------
MainCycle:
			BCF	Flag,_ADC_Start		; start ADC process
MainCycle01:
			CLRWDT
			CALL	CheckSelectButton
;			CALL	CheckSetButton
			BTFSC	SelectButtonFlags,_ButtonCurrentlyPressed
			CALL	ConfigurationMode

			CALL	GetADC_A0
			BTFSS	Flag,_ADC_Done
			GOTO	MainCycle01
; check overflow condition
			BTFSS	Flag,_ADC_Overflow
			GOTO	MainCycle02
; Display 'uuu'
			CALL	GetSym_U
			MOVWF	LED_Digit0
			MOVWF	LED_Digit1
			MOVWF	LED_Digit2
			GOTO	MainCycle
MainCycle02:
#if 0
			CLRWDT
			CALL	CheckSelectButton
;			CALL	CheckSetButton
			BTFSC	SelectButtonFlags,_ButtonCurrentlyPressed
			CALL	ConfigurationMode
#endif			
			GOTO	MainCycle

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

			MOVLW	1	;D'16'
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
#if 1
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
; got Result
#if 0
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
			GOTO	OutOfRangeError01
#endif
; divide by D'256'
			MOVF	Product+2,w
			MOVWF	ResultH
			MOVF	Product+1,w
			MOVWF	ResultL
; DC
; divide by 4
			BCF	STATUS,C
			RRF	ResultH,f
			RRF	ResultL,f
			BCF	STATUS,C
			RRF	ResultH,f
			RRF	ResultL,f

			RETURN
;--------------------------------------------------------------------
OutOfRangeError01:
			MOVLW	_OutOfRangeError01
			GOTO	CriticalError

;--------------------------------------------------------------------
ConfigurationMode:
; set initial screen to '---','   '
			MOVLW	_MinusSign
			CALL	GetLED_Digit
			MOVWF	LED_Digit0
			MOVWF	LED_Digit1
			MOVWF	LED_Digit2
			MOVLW	_SpaceSign
			CALL	GetLED_Digit
			MOVWF	LED_Digit3
			MOVWF	LED_Digit4
			MOVWF	LED_Digit5
; wait till button released
ConfigMode01:
			CLRWDT
			CALL	CheckSelectButton
			BTFSC	SelectButtonFlags,_ButtonCurrentlyPressed
			GOTO	ConfigMode01	; pressed
; released
			MOVLW	0x00
			MOVWF	EnterDigit0
			MOVWF	EnterDigit1
			MOVWF	EnterDigit2

			CALL	ReloadLED_Digits
; Modify digit 2
			CALL	UpdateLED_FlagsInit
			MOVLW	(1<<_DisableSeg2)
			MOVWF	LED_FlagsMask
		BCF	Flag,_SetButtonFirstEntry
ConfigModeMD_L01:
			CLRWDT
			CALL	CheckSelectButton
			CALL	CheckSetButton
			BTFSC	SelectButtonFlags,_ButtonCurrentlyPressed
			GOTO	ConfigModeMD_L01Fin0	;  pressed

			BTFSS	SetButtonFlags,_ButtonCurrentlyPressed
			GOTO	ConfigModeMD_L01A
; button pressed, check first entry flag
		BTFSC	Flag,_SetButtonFirstEntry
		GOTO	ConfigModeMD_L01B		; already done
; set flag
			BSF	Flag,_SetButtonFirstEntry
; inc value
			MOVF	EnterDigit2,w
			CALL	IncDigit
			MOVWF	EnterDigit2
; update digit
		CALL	GetLED_Digit
		MOVWF	LED_Digit2

		GOTO	ConfigModeMD_L01B
ConfigModeMD_L01A:
		BCF	Flag,_SetButtonFirstEntry
ConfigModeMD_L01B:
			CALL	UpdateLED_Flags
			GOTO	ConfigModeMD_L01
ConfigModeMD_L01Fin0:
; re-enable selected digit
			BCF	LED_Flags,_DisableSeg2
; wait for the button to be released
ConfigModeMD_L01Fin:
			CLRWDT
; clear screen
;			CALL	GetSym_Space
;			MOVWF	LED_Digit2
;			MOVWF	LED_Digit1
;			MOVWF	LED_Digit0

			CALL	CheckSelectButton
;			CALL	CheckSetButton
			BTFSC	SelectButtonFlags,_ButtonCurrentlyPressed
			GOTO	ConfigModeMD_L01Fin	; pressed
; restore screen
			CALL	ReloadLED_Digits
; Modify digit 1
			CALL	UpdateLED_FlagsInit
			MOVLW	(1<<_DisableSeg1)
			MOVWF	LED_FlagsMask
		BCF	Flag,_SetButtonFirstEntry
ConfigModeMD_L02:
			CLRWDT
			CALL	CheckSelectButton
			CALL	CheckSetButton
			BTFSC	SelectButtonFlags,_ButtonCurrentlyPressed
			GOTO	ConfigModeMD_L02Fin0	;  pressed

			BTFSS	SetButtonFlags,_ButtonCurrentlyPressed
			GOTO	ConfigModeMD_L02A
; button pressed, check first entry flag
		BTFSC	Flag,_SetButtonFirstEntry
		GOTO	ConfigModeMD_L02B		; already done
; set flag
			BSF	Flag,_SetButtonFirstEntry
; inc value
			MOVF	EnterDigit1,w
			CALL	IncDigit
			MOVWF	EnterDigit1
; update digit
		CALL	GetLED_Digit
		MOVWF	LED_Digit1

		GOTO	ConfigModeMD_L02B
ConfigModeMD_L02A:
		BCF	Flag,_SetButtonFirstEntry
ConfigModeMD_L02B:
			CALL	UpdateLED_Flags
			GOTO	ConfigModeMD_L02
; wait for the button to be released
ConfigModeMD_L02Fin0:
; re-enable selected digit
			BCF	LED_Flags,_DisableSeg1
ConfigModeMD_L02Fin:
			CLRWDT
; clear screen
;			CALL	GetSym_Space
;			MOVWF	LED_Digit2
;			MOVWF	LED_Digit1
;			MOVWF	LED_Digit0

			CALL	CheckSelectButton
;			CALL	CheckSetButton
			BTFSC	SelectButtonFlags,_ButtonCurrentlyPressed
			GOTO	ConfigModeMD_L02Fin	; pressed
; restore screen
			CALL	ReloadLED_Digits
; Modify digit 0
			CALL	UpdateLED_FlagsInit
			MOVLW	(1<<_DisableSeg0)
			MOVWF	LED_FlagsMask
		BCF	Flag,_SetButtonFirstEntry
ConfigModeMD_L03:
			CLRWDT
			CALL	CheckSelectButton
			CALL	CheckSetButton
			BTFSC	SelectButtonFlags,_ButtonCurrentlyPressed
			GOTO	ConfigModeMD_L03Fin0	;  pressed

			BTFSS	SetButtonFlags,_ButtonCurrentlyPressed
			GOTO	ConfigModeMD_L03A
; button pressed, check first entry flag
		BTFSC	Flag,_SetButtonFirstEntry
		GOTO	ConfigModeMD_L03B		; already done
; set flag
			BSF	Flag,_SetButtonFirstEntry
; inc value
			MOVF	EnterDigit0,w
			CALL	IncDigit
			MOVWF	EnterDigit0
; update digit
		CALL	GetLED_Digit
		MOVWF	LED_Digit0

		GOTO	ConfigModeMD_L03B
ConfigModeMD_L03A:
		BCF	Flag,_SetButtonFirstEntry
ConfigModeMD_L03B:
			CALL	UpdateLED_Flags
			GOTO	ConfigModeMD_L03
; wait for the button to be released
ConfigModeMD_L03Fin0:
; re-enable selected digit
			BCF	LED_Flags,_DisableSeg0
ConfigModeMD_L03Fin:
			CLRWDT
; clear screen
;			CALL	GetSym_Space
;			MOVWF	LED_Digit2
;			MOVWF	LED_Digit1
;			MOVWF	LED_Digit0

			CALL	CheckSelectButton
;			CALL	CheckSetButton
			BTFSC	SelectButtonFlags,_ButtonCurrentlyPressed
			GOTO	ConfigModeMD_L03Fin	; pressed
; restore screen
			CALL	ReloadLED_Digits
; ###
; set decimal point position
; clear screen
			CALL	GetSym_Space
			MOVWF	LED_Digit2
			MOVWF	LED_Digit1
			MOVWF	LED_Digit0
; restore screen
;			CALL	ReloadLED_Digits
; Set initial decimal point position
			MOVLW	0x01
			MOVWF	DecimalPointL

			CALL	UpdateLED_FlagsInit

		CALL	SetDecimalPointRealScreenL
;			MOVLW	(1<<_DisableSeg2)
;			MOVWF	LED_FlagsMask

		BCF	Flag,_SetButtonFirstEntry
ConfigModeMD_L04:
			CLRWDT
			CALL	CheckSelectButton
			CALL	CheckSetButton
			BTFSC	SelectButtonFlags,_ButtonCurrentlyPressed
			GOTO	ConfigModeMD_L04Fin0	;  pressed

			BTFSS	SetButtonFlags,_ButtonCurrentlyPressed
			GOTO	ConfigModeMD_L04A
; button pressed, check first entry flag
		BTFSC	Flag,_SetButtonFirstEntry
		GOTO	ConfigModeMD_L04B		; already done
; set flag
			BSF	Flag,_SetButtonFirstEntry
; inc value
;			MOVF	EnterDigit0,w
;			CALL	IncDigit
;			MOVWF	EnterDigit0
; set next decimal point position
; increment byte. if >max then clear
		INCF	DecimalPointL,f
		MOVF	DecimalPointL,w
		SUBLW	_MaxDecimalPoint
		BTFSS	STATUS,C
		CLRF	DecimalPointL
; update digit
;		CALL	GetLED_Digit
;		MOVWF	LED_Digit0
		CALL	SetDecimalPointRealScreenL
		GOTO	ConfigModeMD_L04B
ConfigModeMD_L04A:
		BCF	Flag,_SetButtonFirstEntry
ConfigModeMD_L04B:
			CALL	UpdateLED_Flags
			GOTO	ConfigModeMD_L04
; wait for the button to be released
ConfigModeMD_L04Fin0:
; re-enable selected digits
			BCF	LED_Flags,_DisableSeg0
			BCF	LED_Flags,_DisableSeg1
			BCF	LED_Flags,_DisableSeg2
ConfigModeMD_L04Fin:
			CLRWDT
; restore screen
			CALL	ReloadLED_Digits
; clear screen
;			CALL	GetSym_Space
;			MOVWF	LED_Digit2
;			MOVWF	LED_Digit1
;			MOVWF	LED_Digit0

			CALL	CheckSelectButton
;			CALL	CheckSetButton
			BTFSC	SelectButtonFlags,_ButtonCurrentlyPressed
			GOTO	ConfigModeMD_L04Fin	; pressed
; restore screen
			CALL	ReloadLED_Digits


			RETURN

;--------------------------------------------------------------------
; in: EnterDigit2, EnterDigit1, EnterDigit0
ReloadLED_Digits:
			MOVF	EnterDigit0,w
		CALL	GetLED_Digit
		MOVWF	LED_Digit0
			MOVF	EnterDigit1,w
		CALL	GetLED_Digit
		MOVWF	LED_Digit1
			MOVF	EnterDigit2,w
		CALL	GetLED_Digit
		MOVWF	LED_Digit2
			RETURN
;--------------------------------------------------------------------
UpdateLED_FlagsInit:
			MOVLW	HIGH	_LED_FlashConst
			MOVWF	LED_FlashCounterH
			MOVLW	LOW	_LED_FlashConst
			MOVWF	LED_FlashCounterL
			RETURN
;--------------------------------------------------------------------
; in: LED_FlagsMask, FlashCounter
UpdateLED_Flags:
			DECF	LED_FlashCounterL,f
			INCF	LED_FlashCounterL,w
			BTFSS	STATUS,Z
			GOTO	UpdateLED_FlagsRet
			DECF	LED_FlashCounterH,f
			INCF	LED_FlashCounterH,w
			BTFSS	STATUS,Z
			GOTO	UpdateLED_FlagsRet
; flash selected digit
			MOVF	LED_FlagsMask,w
			XORWF	LED_Flags,f
; re-initialize FlashCounter
			CALL	UpdateLED_FlagsInit
UpdateLED_FlagsRet:
			RETURN
;--------------------------------------------------------------------
; increment binary (0x09 overflows to 0x00)
; in: W - valid input range: 0x00..0x09
IncDigit:
			MOVWF	temp
			MOVLW	0x09+1
			SUBWF	temp,w
			BTFSC	STATUS,C
			GOTO	DigitOutOfRangeError
			INCF	temp,f
			MOVLW	0x0A
			SUBWF	temp,w
			BTFSC	STATUS,Z
			MOVWF	temp	; 0x00 in this case
			MOVF	temp,w
			RETURN
			
;--------------------------------------------------------------------
DigitOutOfRangeError:
			MOVLW	_DigitOutOfRangeError
			GOTO	CriticalError

;--------------------------------------------------------------------
; Sets Decimal Point On screen depending on DecimalPoint
; 0x00=off, 0x01=0, 0x02=1, 0x03=2
; in: DecimalPointL
; in/out: LED_Digit0, LED_Digit1, LED_Digit2
SetDecimalPointRealScreenL:
			MOVLW	0x00
			SUBWF	DecimalPointL,w
			BTFSS	STATUS,Z
			GOTO	SetDecimalPointRS_01
			BSF	LED_Digit0,_NotSegH
			BSF	LED_Digit1,_NotSegH
			BSF	LED_Digit2,_NotSegH
		MOVLW	0x00
		MOVWF	LED_FlagsMask
			GOTO	SetDecimalPointRS_Ret
SetDecimalPointRS_01:
			MOVLW	0x01
			SUBWF	DecimalPointL,w
			BTFSS	STATUS,Z
			GOTO	SetDecimalPointRS_02
			BCF	LED_Digit0,_NotSegH
			BSF	LED_Digit1,_NotSegH
			BSF	LED_Digit2,_NotSegH
		MOVLW	(1<<_DisableSeg0)
		MOVWF	LED_FlagsMask
			GOTO	SetDecimalPointRS_Ret
SetDecimalPointRS_02:
			MOVLW	0x02
			SUBWF	DecimalPointL,w
			BTFSS	STATUS,Z
			GOTO	SetDecimalPointRS_03
			BSF	LED_Digit0,_NotSegH
			BCF	LED_Digit1,_NotSegH
			BSF	LED_Digit2,_NotSegH
		MOVLW	(1<<_DisableSeg1)
		MOVWF	LED_FlagsMask
			GOTO	SetDecimalPointRS_Ret
SetDecimalPointRS_03:
			MOVLW	0x03
			SUBWF	DecimalPointL,w
			BTFSS	STATUS,Z
			GOTO	SetDecimalPointRS_04
			BSF	LED_Digit0,_NotSegH
			BSF	LED_Digit1,_NotSegH
			BCF	LED_Digit2,_NotSegH
		MOVLW	(1<<_DisableSeg2)
		MOVWF	LED_FlagsMask
			GOTO	SetDecimalPointRS_Ret
SetDecimalPointRS_04:
;			GOTO	SetDecimalPointRS_Ret
SetDecimalPointRS_Ret:
			RETURN

;--------------------------------------------------------------------
#include	"bin2bcd.asm"
#include	"led7seg.asm"
#include	"refresh.asm"
#include	"eeprom.asm"

;--------------------------------------------------------------------
#include	"mul16x16.asm"
;--------------------------------------------------------------------
#include	"butt_one.asm"
;--------------------------------------------------------------------
LED_Init:
; enable LEDs
			MOVLW	((1<<_DisableSeg0)|(1<<_DisableSeg1)|(1<<_DisableSeg2)|(1<<_DisableSeg3)|(1<<_DisableSeg4)|(1<<_DisableSeg5))^0xFF
			ANDWF	LED_Flags,f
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
			BCF	INTCON,T0IF
			BSF	INTCON,T0IE
			BSF	INTCON,GIE
			RETURN
;--------------------------------------------------------------------
IntHandle:
; keep registers
			MOVWF	IntKeepW
			SWAPF	STATUS,W
			CLRF	STATUS		;bank 0, regardless of current bank, Clears IRP,RP1,RP0
			MOVWF	IntKeepStatus
			MOVF	PCLATH,w
			MOVWF	IntKeepPCLATH
			MOVF	FSR,w
			MOVWF	IntKeepFSR
; ISR itself

			BTFSS	INTCON,T0IF
			GOTO	IntHandle01
; 
			CALL	LED_Refresh
			BCF	INTCON,T0IF
IntHandle01:
			CLRF	INTCON
			BSF	INTCON,T0IE
; restore registers
			MOVF	IntKeepFSR,w
			MOVWF	FSR
			MOVF	IntKeepPCLATH,w
			MOVWF	PCLATH
			SWAPF	IntKeepStatus,w
			MOVWF	STATUS
			SWAPF	IntKeepW,f
			SWAPF	IntKeepW,w
			RETFIE

;--------------------------------------------------------------------
CriticalError:
			MOVWF	ErrorCode
			MOVLW	0x0E		; 'E'
			CALL	GetLED_Digit
			MOVWF	LED_Digit5
; display error code
			SWAPF	ErrorCode,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	LED_Digit4
			MOVF	ErrorCode,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	LED_Digit3
; 
			CALL	GetSym_Space	; '  '
			MOVWF	LED_Digit2
			MOVWF	LED_Digit1
			MOVWF	LED_Digit0
CriticalErrorLoop:
			CLRWDT
			CALL	LED_Refresh
			GOTO	CriticalErrorLoop
;--------------------------------------------------------------------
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
			MOVWF	ADCON1 & 0x7F

; initialize ports
			MOVLW	_Init_A
			MOVWF	PORTA	; TRISA		; Set data direction for PORTA
			MOVLW	_Init_B
			MOVWF	PORTB	; TRISB		; Set data direction for PORTB
			MOVLW	_Init_C
			MOVWF	PORTC	; TRISC		; Set data direction for PORTC
			BCF	STATUS,RP0

			MOVLW	0x00
			MOVWF	RAMportA
			MOVWF	PORTA

			MOVLW	0x00
			MOVWF	RAMportB
			MOVWF	PORTB

			MOVLW	0x00
			MOVWF	RAMportC
			MOVWF	PORTC
; initialize variables

			RETURN

;--------------------------------------------------------------------
			END
