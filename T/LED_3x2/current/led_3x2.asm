; Date: 2004-1030
;------- Project 'LED_3x2' -------
; Status: looks OK

#define CLOCK	D'4000000'
#define	PIC16F870	1
#define DEBUG	0


			TITLE	"PROJECT"

			LIST P=16F870
#include <p16f870.inc>        ; processor specific variable definitions
	__CONFIG _CP_ALL & _XT_OSC & _WDT_OFF & _DEBUG_OFF & _WRT_ENABLE_OFF & _CPD_OFF & _LVP_OFF & _BODEN_ON & _PWRTE_ON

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
			CALL	StartupDelay
;--------------------------------------------------------------------
; turn LEDs off
			CALL	SelectNone
; initialize
			CALL	InitSelectButton
			CALL	InitSetButton

			CALL	ReadConfigFromEE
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
			CALL	StartupDelay

			CALL	EnableInterrupts

;--------------------------------------------------------------------
MainCycle:
; select analog source 0
			CALL	GetADC_A0_Init
;			BCF	Flag,_ADC_Start		; start ADC process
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
; Display '---'
			CALL	GetSym_Minus
			MOVWF	LED_Digit0
			MOVWF	LED_Digit1
			MOVWF	LED_Digit2
			GOTO	MainCycle
MainCycle02:
			CALL	CalculateResultV
			MOVF	ResultL,w
			MOVWF	BinL
			MOVF	ResultH,w
			MOVWF	BinH
			CALL	BIN2BCD
; check result validity
			MOVF	bcd1,w
			BTFSS	STATUS,Z
			GOTO	OutOfRangeError02
			SWAPF	bcd2,w
			ANDLW	0x0F
			BTFSS	STATUS,Z
			GOTO	OutOfRangeError03
#if 1
; display result
			MOVF	bcd2,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	TempDigit2
			SWAPF	bcd3,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	TempDigit1
			MOVF	bcd3,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	TempDigit0
			CALL	SetDecimalPointL
			CALL	RemoveLeadingZeroesL
; copy result to screen area
			BCF	INTCON,GIE		; Disable interrupts
			MOVF	TempDigit0,W
			MOVWF	LED_Digit0
			MOVF	TempDigit1,W
			MOVWF	LED_Digit1
			MOVF	TempDigit2,W
			MOVWF	LED_Digit2
			BSF	INTCON,GIE		; Enable interrupts
#else
; Display ADC (hex)
			MOVF	ADC_ResultH,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	LED_Digit2
			SWAPF	ADC_DataL,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	LED_Digit1
			MOVF	ADC_ResultL,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	LED_Digit0
#endif
; select analog source 1
			CALL	GetADC_A1_Init
MainCycle01B:
			CLRWDT
			CALL	CheckSelectButton
;			CALL	CheckSetButton
			BTFSC	SelectButtonFlags,_ButtonCurrentlyPressed
			CALL	ConfigurationMode

			CALL	GetADC_A1
			BTFSS	Flag,_ADC_Done
			GOTO	MainCycle01B
; check overflow condition
			BTFSS	Flag,_ADC_Overflow
			GOTO	MainCycle02B
; Display '---'
			CALL	GetSym_Minus
			MOVWF	LED_Digit3
			MOVWF	LED_Digit4
			MOVWF	LED_Digit5
			GOTO	MainCycle
MainCycle02B:
			CALL	CalculateResultC
			MOVF	ResultL,w
			MOVWF	BinL
			MOVF	ResultH,w
			MOVWF	BinH
			CALL	BIN2BCD
; check result validity
			MOVF	bcd1,w
			BTFSS	STATUS,Z
			GOTO	OutOfRangeError02
			SWAPF	bcd2,w
			ANDLW	0x0F
			BTFSS	STATUS,Z
			GOTO	OutOfRangeError03
#if 1
; display result
			MOVF	bcd2,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	TempDigit2
			SWAPF	bcd3,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	TempDigit1
			MOVF	bcd3,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	TempDigit0
			CALL	SetDecimalPointH
			CALL	RemoveLeadingZeroesH
; copy result to screen area
			BCF	INTCON,GIE		; Disable interrupts
			MOVF	TempDigit0,W
			MOVWF	LED_Digit3
			MOVF	TempDigit1,W
			MOVWF	LED_Digit4
			MOVF	TempDigit2,W
			MOVWF	LED_Digit5
			BSF	INTCON,GIE		; Enable interrupts
#else
; Display ADC (hex)
			MOVF	ADC_ResultH,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	LED_Digit5
			SWAPF	ADC_DataL,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	LED_Digit4
			MOVF	ADC_ResultL,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	LED_Digit3
#endif

#if 0
			CLRWDT
			CALL	CheckSelectButton
;			CALL	CheckSetButton
			BTFSC	SelectButtonFlags,_ButtonCurrentlyPressed
			CALL	ConfigurationMode
#endif			
			GOTO	MainCycle

;--------------------------------------------------------------------
GetADC_A0_Init:
; select RA0/AN0 input
#if CLOCK>=D'5000000'
	ERROR	"Clock Frequency is too high for ADC"
#endif
			MOVLW	(1<<ADON)|(1<<ADCS1)	; OSC/8
			MOVWF	ADCON0
GetADC_A0_Init01:
			BCF	Flag,_ADC_Start
			BCF	Flag,_ADC_Init
			BCF	Flag,_ADC_Done
			MOVLW	HIGH	_ADC_Timeout
			MOVWF	ADC_CounterH
			MOVLW	LOW	_ADC_Timeout
			MOVWF	ADC_CounterL
			RETURN

;--------------------------------------------------------------------
; Replaces '0' by ' ' from left to right before digit with decimal point
; in: DecimalPointL
; Mod: TempDigit0, TempDigit1, TempDigit2
RemoveLeadingZeroesL:
			MOVLW	0x03
			SUBWF	DecimalPointL,w
			BTFSC	STATUS,Z
			GOTO	RemoveLeadingZeroesRetL
; prepare '0' char
			MOVLW	0x00
			CALL	GetLED_Digit
			MOVWF	ZeroChar

			MOVLW	0x02
			SUBWF	DecimalPointL,w
			BTFSS	STATUS,Z
			GOTO	RemoveLeadingZeroes01L
		
; check if '0' and replace to ' ' if so
			MOVF	ZeroChar,w
			SUBWF	TempDigit2,w
			CALL	GetSym_Space
			BTFSC	STATUS,Z
			MOVWF	TempDigit2
			GOTO	RemoveLeadingZeroesRetL
RemoveLeadingZeroes01L:
			MOVF	DecimalPointL,f
			BTFSC	STATUS,Z
			GOTO	RemoveLeadingZeroes01aL
			MOVLW	0x01
			SUBWF	DecimalPointL,w
			BTFSS	STATUS,Z
			GOTO	RemoveLeadingZeroes02L
RemoveLeadingZeroes01aL:
; check if '0' and replace to ' ' if so
			MOVF	ZeroChar,w
			SUBWF	TempDigit2,w
			CALL	GetSym_Space
			BTFSS	STATUS,Z
			GOTO	RemoveLeadingZeroesRetL
			MOVWF	TempDigit2

			MOVF	ZeroChar,w
			SUBWF	TempDigit1,w
			CALL	GetSym_Space
			BTFSS	STATUS,Z
			GOTO	RemoveLeadingZeroesRetL
			MOVWF	TempDigit1
;			GOTO	RemoveLeadingZeroesRetL
RemoveLeadingZeroes02L:

			GOTO	RemoveLeadingZeroesRetL
RemoveLeadingZeroesRetL:
			RETURN

;--------------------------------------------------------------------
; Replaces '0' by ' ' from left to right before digit with decimal point
; in: DecimalPointH
; Mod: TempDigit0, TempDigit1, TempDigit2
RemoveLeadingZeroesH:
			MOVLW	0x03
			SUBWF	DecimalPointH,w
			BTFSC	STATUS,Z
			GOTO	RemoveLeadingZeroesRetH
; prepare '0' char
			MOVLW	0x00
			CALL	GetLED_Digit
			MOVWF	ZeroChar

			MOVLW	0x02
			SUBWF	DecimalPointH,w
			BTFSS	STATUS,Z
			GOTO	RemoveLeadingZeroes01H
		
; check if '0' and replace to ' ' if so
			MOVF	ZeroChar,w
			SUBWF	TempDigit2,w
			CALL	GetSym_Space
			BTFSC	STATUS,Z
			MOVWF	TempDigit2
			GOTO	RemoveLeadingZeroesRetH
RemoveLeadingZeroes01H:
			MOVF	DecimalPointH,f
			BTFSC	STATUS,Z
			GOTO	RemoveLeadingZeroes01aH
			MOVLW	0x01
			SUBWF	DecimalPointH,w
			BTFSS	STATUS,Z
			GOTO	RemoveLeadingZeroes02H
RemoveLeadingZeroes01aH:
; check if '0' and replace to ' ' if so
			MOVF	ZeroChar,w
			SUBWF	TempDigit2,w
			CALL	GetSym_Space
			BTFSS	STATUS,Z
			GOTO	RemoveLeadingZeroesRetH
			MOVWF	TempDigit2

			MOVF	ZeroChar,w
			SUBWF	TempDigit1,w
			CALL	GetSym_Space
			BTFSS	STATUS,Z
			GOTO	RemoveLeadingZeroesRetH
			MOVWF	TempDigit1
;			GOTO	RemoveLeadingZeroesRetH
RemoveLeadingZeroes02H:
			GOTO	RemoveLeadingZeroesRetH
RemoveLeadingZeroesRetH:
			RETURN
;--------------------------------------------------------------------
GetADC_A1_Init:
; select RA1/AN1 input
			MOVLW	(1<<ADON)|(1<<ADCS1)|(1<<CHS0)	; OSC/8
			MOVWF	ADCON0
			GOTO	GetADC_A0_Init01
;--------------------------------------------------------------------
GetADC_A1:
			GOTO	GetADC_A0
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
; in: ADC_ResultH, ADC_ResultL
; in: MaxVoltageH, MaxVoltageL
; out: ResultH, ResultL
CalculateResultV:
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
; in: ADC_ResultH, ADC_ResultL
; in: MaxCurrentH, MaxCurrentL
; out: ResultH, ResultL
CalculateResultC:
			MOVF	ADC_ResultL,w
			MOVWF	Multiplier+0
			MOVF	ADC_ResultH,w
			MOVWF	Multiplier+1

			MOVF	MaxCurrentL,w
			MOVWF	Multiplicand+0
			MOVF	MaxCurrentH,w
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
OutOfRangeError02:
			MOVLW	_OutOfRangeError02
			GOTO	CriticalError
;--------------------------------------------------------------------
OutOfRangeError03:
			MOVLW	_OutOfRangeError03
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
; read values from EEPROM
			CALL	ReadConfigFromEE
			MOVF	MaxVoltageL,w
			MOVWF	BinL
			MOVF	MaxVoltageH,w
			MOVWF	BinH

			CALL	BIN2BCD
; result is here
			MOVF	bcd2,w
			ANDLW	0x0F
			MOVWF	EnterDigit2
			SWAPF	bcd3,w
			ANDLW	0x0F
			MOVWF	EnterDigit1
			MOVF	bcd3,w
			ANDLW	0x0F
			MOVWF	EnterDigit0

;			MOVLW	0x00
;			MOVWF	EnterDigit0
;			MOVWF	EnterDigit1
;			MOVWF	EnterDigit2

			CALL	ReloadLED_DigitsL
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
			CALL	ReloadLED_DigitsL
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
			CALL	ReloadLED_DigitsL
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
			CALL	ReloadLED_DigitsL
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

; set initial screen to '   ','---'
			MOVLW	_MinusSign
			CALL	GetLED_Digit
			MOVWF	LED_Digit3
			MOVWF	LED_Digit4
			MOVWF	LED_Digit5
			MOVLW	_SpaceSign
			CALL	GetLED_Digit
			MOVWF	LED_Digit0
			MOVWF	LED_Digit1
			MOVWF	LED_Digit2

ConfigModeMD_L04Fin:
			CLRWDT
; restore screen
			CALL	ReloadLED_DigitsL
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
			CALL	ReloadLED_DigitsL
;--------------------------------------------------------------------
; SET SECOND DISPLAY
			MOVF	MaxCurrentL,w
			MOVWF	BinL
			MOVF	MaxCurrentH,w
			MOVWF	BinH
			CALL	BIN2BCD
; result is here
			MOVF	bcd2,w
			ANDLW	0x0F
			MOVWF	EnterDigit5
			SWAPF	bcd3,w
			ANDLW	0x0F
			MOVWF	EnterDigit4
			MOVF	bcd3,w
			ANDLW	0x0F
			MOVWF	EnterDigit3

;			MOVLW	0x00
;			MOVWF	EnterDigit3
;			MOVWF	EnterDigit4
;			MOVWF	EnterDigit5

			CALL	ReloadLED_DigitsH
; Modify digit 5
			CALL	UpdateLED_FlagsInit
			MOVLW	(1<<_DisableSeg5)
			MOVWF	LED_FlagsMask
		BCF	Flag,_SetButtonFirstEntry
ConfigModeMD_L05:
			CLRWDT
			CALL	CheckSelectButton
			CALL	CheckSetButton
			BTFSC	SelectButtonFlags,_ButtonCurrentlyPressed
			GOTO	ConfigModeMD_L05Fin0	;  pressed

			BTFSS	SetButtonFlags,_ButtonCurrentlyPressed
			GOTO	ConfigModeMD_L05A
; button pressed, check first entry flag
		BTFSC	Flag,_SetButtonFirstEntry
		GOTO	ConfigModeMD_L05B		; already done
; set flag
			BSF	Flag,_SetButtonFirstEntry
; inc value
			MOVF	EnterDigit5,w
			CALL	IncDigit
			MOVWF	EnterDigit5
; update digit
		CALL	GetLED_Digit
		MOVWF	LED_Digit5

		GOTO	ConfigModeMD_L05B
ConfigModeMD_L05A:
		BCF	Flag,_SetButtonFirstEntry
ConfigModeMD_L05B:
			CALL	UpdateLED_Flags
			GOTO	ConfigModeMD_L05
ConfigModeMD_L05Fin0:
; re-enable selected digit
			BCF	LED_Flags,_DisableSeg5
; wait for the button to be released
ConfigModeMD_L05Fin:
			CLRWDT
; clear screen
;			CALL	GetSym_Space
;			MOVWF	LED_Digit5
;			MOVWF	LED_Digit4
;			MOVWF	LED_Digit3

			CALL	CheckSelectButton
;			CALL	CheckSetButton
			BTFSC	SelectButtonFlags,_ButtonCurrentlyPressed
			GOTO	ConfigModeMD_L05Fin	; pressed
; restore screen
			CALL	ReloadLED_DigitsH
; Modify digit 4
			CALL	UpdateLED_FlagsInit
			MOVLW	(1<<_DisableSeg4)
			MOVWF	LED_FlagsMask
		BCF	Flag,_SetButtonFirstEntry
ConfigModeMD_L06:
			CLRWDT
			CALL	CheckSelectButton
			CALL	CheckSetButton
			BTFSC	SelectButtonFlags,_ButtonCurrentlyPressed
			GOTO	ConfigModeMD_L06Fin0	;  pressed

			BTFSS	SetButtonFlags,_ButtonCurrentlyPressed
			GOTO	ConfigModeMD_L06A
; button pressed, check first entry flag
		BTFSC	Flag,_SetButtonFirstEntry
		GOTO	ConfigModeMD_L06B		; already done
; set flag
			BSF	Flag,_SetButtonFirstEntry
; inc value
			MOVF	EnterDigit4,w
			CALL	IncDigit
			MOVWF	EnterDigit4
; update digit
		CALL	GetLED_Digit
		MOVWF	LED_Digit4

		GOTO	ConfigModeMD_L06B
ConfigModeMD_L06A:
		BCF	Flag,_SetButtonFirstEntry
ConfigModeMD_L06B:
			CALL	UpdateLED_Flags
			GOTO	ConfigModeMD_L06
; wait for the button to be released
ConfigModeMD_L06Fin0:
; re-enable selected digit
			BCF	LED_Flags,_DisableSeg4
ConfigModeMD_L06Fin:
			CLRWDT
; clear screen
;			CALL	GetSym_Space
;			MOVWF	LED_Digit5
;			MOVWF	LED_Digit4
;			MOVWF	LED_Digit3

			CALL	CheckSelectButton
;			CALL	CheckSetButton
			BTFSC	SelectButtonFlags,_ButtonCurrentlyPressed
			GOTO	ConfigModeMD_L06Fin	; pressed
; restore screen
			CALL	ReloadLED_DigitsH
; Modify digit 3
			CALL	UpdateLED_FlagsInit
			MOVLW	(1<<_DisableSeg3)
			MOVWF	LED_FlagsMask
		BCF	Flag,_SetButtonFirstEntry
ConfigModeMD_L07:
			CLRWDT
			CALL	CheckSelectButton
			CALL	CheckSetButton
			BTFSC	SelectButtonFlags,_ButtonCurrentlyPressed
			GOTO	ConfigModeMD_L07Fin0	;  pressed

			BTFSS	SetButtonFlags,_ButtonCurrentlyPressed
			GOTO	ConfigModeMD_L07A
; button pressed, check first entry flag
		BTFSC	Flag,_SetButtonFirstEntry
		GOTO	ConfigModeMD_L07B		; already done
; set flag
			BSF	Flag,_SetButtonFirstEntry
; inc value
			MOVF	EnterDigit3,w
			CALL	IncDigit
			MOVWF	EnterDigit3
; update digit
		CALL	GetLED_Digit
		MOVWF	LED_Digit3

		GOTO	ConfigModeMD_L07B
ConfigModeMD_L07A:
		BCF	Flag,_SetButtonFirstEntry
ConfigModeMD_L07B:
			CALL	UpdateLED_Flags
			GOTO	ConfigModeMD_L07
; wait for the button to be released
ConfigModeMD_L07Fin0:
; re-enable selected digit
			BCF	LED_Flags,_DisableSeg3
ConfigModeMD_L07Fin:
			CLRWDT
; clear screen
;			CALL	GetSym_Space
;			MOVWF	LED_Digit5
;			MOVWF	LED_Digit4
;			MOVWF	LED_Digit3

			CALL	CheckSelectButton
;			CALL	CheckSetButton
			BTFSC	SelectButtonFlags,_ButtonCurrentlyPressed
			GOTO	ConfigModeMD_L07Fin	; pressed
; restore screen
			CALL	ReloadLED_DigitsH
; ###
; set decimal point position
; clear screen
			CALL	GetSym_Space
			MOVWF	LED_Digit5
			MOVWF	LED_Digit4
			MOVWF	LED_Digit3
; restore screen
;			CALL	ReloadLED_DigitsH
; Set initial decimal point position
			MOVLW	0x01
			MOVWF	DecimalPointH

			CALL	UpdateLED_FlagsInit

		CALL	SetDecimalPointRealScreenH
;			MOVLW	(1<<_DisableSeg5)
;			MOVWF	LED_FlagsMask

		BCF	Flag,_SetButtonFirstEntry
ConfigModeMD_L08:
			CLRWDT
			CALL	CheckSelectButton
			CALL	CheckSetButton
			BTFSC	SelectButtonFlags,_ButtonCurrentlyPressed
			GOTO	ConfigModeMD_L08Fin0	;  pressed

			BTFSS	SetButtonFlags,_ButtonCurrentlyPressed
			GOTO	ConfigModeMD_L08A
; button pressed, check first entry flag
		BTFSC	Flag,_SetButtonFirstEntry
		GOTO	ConfigModeMD_L08B		; already done
; set flag
			BSF	Flag,_SetButtonFirstEntry
; set next decimal point position
; increment byte. if >max then clear
		INCF	DecimalPointH,f
		MOVF	DecimalPointH,w
		SUBLW	_MaxDecimalPoint
		BTFSS	STATUS,C
		CLRF	DecimalPointH
; update position
		CALL	SetDecimalPointRealScreenH
		GOTO	ConfigModeMD_L08B
ConfigModeMD_L08A:
		BCF	Flag,_SetButtonFirstEntry
ConfigModeMD_L08B:
			CALL	UpdateLED_Flags
			GOTO	ConfigModeMD_L08
; wait for the button to be released
ConfigModeMD_L08Fin0:
; re-enable selected digits
			BCF	LED_Flags,_DisableSeg3
			BCF	LED_Flags,_DisableSeg4
			BCF	LED_Flags,_DisableSeg5
ConfigModeMD_L08Fin:
			CLRWDT
; restore screen
			CALL	ReloadLED_DigitsH
; clear screen
;			CALL	GetSym_Space
;			MOVWF	LED_Digit2
;			MOVWF	LED_Digit1
;			MOVWF	LED_Digit0

			CALL	CheckSelectButton
;			CALL	CheckSetButton
			BTFSC	SelectButtonFlags,_ButtonCurrentlyPressed
			GOTO	ConfigModeMD_L08Fin	; pressed
; restore screen
			CALL	ReloadLED_DigitsH
; WRITE MODIFIED CONFIGURATION DATA TO EEPROM
; EnterDigit0,1,2 > VoltageSetting
			MOVF	EnterDigit2,w
			MOVWF	BCD_H
			MOVF	EnterDigit1,w
			MOVWF	BCD_L
			SWAPF	BCD_L,f
			MOVF	EnterDigit0,w
			IORWF	BCD_L,f
			CALL	BCD2BIN
;
			MOVF	BinH,w
			MOVWF	EE_Data
; Write 
			MOVLW	_iEE_VoltageSettingH
			MOVWF	EE_Address
			CALL	EE_Write
;
			MOVF	BinL,w
			MOVWF	EE_Data
; Write
			MOVLW	_iEE_VoltageSettingL
			MOVWF	EE_Address
			CALL	EE_Write

; EnterDigit3,4,5 > CurrentSetting
			MOVF	EnterDigit5,w
			MOVWF	BCD_H
			MOVF	EnterDigit4,w
			MOVWF	BCD_L
			SWAPF	BCD_L,f
			MOVF	EnterDigit3,w
			IORWF	BCD_L,f
			CALL	BCD2BIN
;
			MOVF	BinH,w
			MOVWF	EE_Data
; Write 
			MOVLW	_iEE_CurrentSettingH
			MOVWF	EE_Address
			CALL	EE_Write
;
			MOVF	BinL,w
			MOVWF	EE_Data
; Write
			MOVLW	_iEE_CurrentSettingL
			MOVWF	EE_Address
			CALL	EE_Write


; Write DecimalPointL
			MOVF	DecimalPointL,w
			MOVWF	EE_Data
			MOVLW	_iEE_DecimalPointL
			MOVWF	EE_Address
			CALL	EE_Write
; Write DecimalPointH
			MOVF	DecimalPointH,w
			MOVWF	EE_Data
			MOVLW	_iEE_DecimalPointH
			MOVWF	EE_Address
			CALL	EE_Write

; Read new configuration
			CALL	ReadConfigFromEE

			RETURN

;--------------------------------------------------------------------
; in: EnterDigit2, EnterDigit1, EnterDigit0
ReloadLED_DigitsL:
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
; in: EnterDigit5, EnterDigit4, EnterDigit3
ReloadLED_DigitsH:
			MOVF	EnterDigit3,w
		CALL	GetLED_Digit
		MOVWF	LED_Digit3
			MOVF	EnterDigit4,w
		CALL	GetLED_Digit
		MOVWF	LED_Digit4
			MOVF	EnterDigit5,w
		CALL	GetLED_Digit
		MOVWF	LED_Digit5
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
; in: DecimalPointH
; in/out: TempDigit0, TempDigit1, TempDigit2
SetDecimalPointH:
			MOVLW	0x00
			SUBWF	DecimalPointH,w
			BTFSS	STATUS,Z
			GOTO	SetDecimalPoint01H
			BSF	TempDigit0,_NotSegH
			BSF	TempDigit1,_NotSegH
			BSF	TempDigit2,_NotSegH
			GOTO	SetDecimalPointRetH
SetDecimalPoint01H:
			MOVLW	0x01
			SUBWF	DecimalPointH,w
			BTFSS	STATUS,Z
			GOTO	SetDecimalPoint02H
			BCF	TempDigit0,_NotSegH
			BSF	TempDigit1,_NotSegH
			BSF	TempDigit2,_NotSegH
			GOTO	SetDecimalPointRetH
SetDecimalPoint02H:
			MOVLW	0x02
			SUBWF	DecimalPointH,w
			BTFSS	STATUS,Z
			GOTO	SetDecimalPoint03H
			BSF	TempDigit0,_NotSegH
			BCF	TempDigit1,_NotSegH
			BSF	TempDigit2,_NotSegH
			GOTO	SetDecimalPointRetH
SetDecimalPoint03H:
			MOVLW	0x03
			SUBWF	DecimalPointH,w
			BTFSS	STATUS,Z
			GOTO	SetDecimalPoint04H
			BSF	TempDigit0,_NotSegH
			BSF	TempDigit1,_NotSegH
			BCF	TempDigit2,_NotSegH
			GOTO	SetDecimalPointRetH
SetDecimalPoint04H:
			GOTO	SetDecimalPointRetH
SetDecimalPointRetH:
			RETURN
;--------------------------------------------------------------------
; Sets Decimal Point On screen depending on DecimalPoint
; in: DecimalPointL
; in/out: TempDigit0, TempDigit1, TempDigit2
SetDecimalPointL:
			MOVLW	0x00
			SUBWF	DecimalPointL,w
			BTFSS	STATUS,Z
			GOTO	SetDecimalPoint01L
			BSF	TempDigit0,_NotSegH
			BSF	TempDigit1,_NotSegH
			BSF	TempDigit2,_NotSegH
			GOTO	SetDecimalPointRetL
SetDecimalPoint01L:
			MOVLW	0x01
			SUBWF	DecimalPointL,w
			BTFSS	STATUS,Z
			GOTO	SetDecimalPoint02L
			BCF	TempDigit0,_NotSegH
			BSF	TempDigit1,_NotSegH
			BSF	TempDigit2,_NotSegH
			GOTO	SetDecimalPointRetL
SetDecimalPoint02L:
			MOVLW	0x02
			SUBWF	DecimalPointL,w
			BTFSS	STATUS,Z
			GOTO	SetDecimalPoint03L
			BSF	TempDigit0,_NotSegH
			BCF	TempDigit1,_NotSegH
			BSF	TempDigit2,_NotSegH
			GOTO	SetDecimalPointRetL
SetDecimalPoint03L:
			MOVLW	0x03
			SUBWF	DecimalPointL,w
			BTFSS	STATUS,Z
			GOTO	SetDecimalPoint04L
			BSF	TempDigit0,_NotSegH
			BSF	TempDigit1,_NotSegH
			BCF	TempDigit2,_NotSegH
			GOTO	SetDecimalPointRetL
SetDecimalPoint04L:
			GOTO	SetDecimalPointRetL
SetDecimalPointRetL:
			RETURN
;--------------------------------------------------------------------
; Sets Decimal Point On screen depending on DecimalPoint
; 0x00=off, 0x01=0, 0x02=1, 0x03=2
; in: DecimalPointL
; in/out: LED_Digit0, LED_Digit1, LED_Digit2
SetDecimalPointRealScreenL:
			MOVLW	0x00
			SUBWF	DecimalPointL,w
			BTFSS	STATUS,Z
			GOTO	SetDecimalPointRS_01L
			BSF	LED_Digit0,_NotSegH
			BSF	LED_Digit1,_NotSegH
			BSF	LED_Digit2,_NotSegH
		MOVLW	0x00
		MOVWF	LED_FlagsMask
			GOTO	SetDecimalPointRS_RetL
SetDecimalPointRS_01L:
			MOVLW	0x01
			SUBWF	DecimalPointL,w
			BTFSS	STATUS,Z
			GOTO	SetDecimalPointRS_02L
			BCF	LED_Digit0,_NotSegH
			BSF	LED_Digit1,_NotSegH
			BSF	LED_Digit2,_NotSegH
		MOVLW	(1<<_DisableSeg0)
		MOVWF	LED_FlagsMask
			GOTO	SetDecimalPointRS_RetL
SetDecimalPointRS_02L:
			MOVLW	0x02
			SUBWF	DecimalPointL,w
			BTFSS	STATUS,Z
			GOTO	SetDecimalPointRS_03L
			BSF	LED_Digit0,_NotSegH
			BCF	LED_Digit1,_NotSegH
			BSF	LED_Digit2,_NotSegH
		MOVLW	(1<<_DisableSeg1)
		MOVWF	LED_FlagsMask
			GOTO	SetDecimalPointRS_RetL
SetDecimalPointRS_03L:
			MOVLW	0x03
			SUBWF	DecimalPointL,w
			BTFSS	STATUS,Z
			GOTO	SetDecimalPointRS_04L
			BSF	LED_Digit0,_NotSegH
			BSF	LED_Digit1,_NotSegH
			BCF	LED_Digit2,_NotSegH
		MOVLW	(1<<_DisableSeg2)
		MOVWF	LED_FlagsMask
			GOTO	SetDecimalPointRS_RetL
SetDecimalPointRS_04L:
;			GOTO	SetDecimalPointRS_RetL
SetDecimalPointRS_RetL:
			RETURN

;--------------------------------------------------------------------
; Sets Decimal Point On screen depending on DecimalPoint
; 0x00=off, 0x01=0, 0x02=1, 0x03=2
; in: DecimalPointH
; in/out: LED_Digit3, LED_Digit4, LED_Digit5
SetDecimalPointRealScreenH:
			MOVLW	0x00
			SUBWF	DecimalPointH,w
			BTFSS	STATUS,Z
			GOTO	SetDecimalPointRS_01H
			BSF	LED_Digit3,_NotSegH
			BSF	LED_Digit4,_NotSegH
			BSF	LED_Digit5,_NotSegH
		MOVLW	0x00
		MOVWF	LED_FlagsMask
			GOTO	SetDecimalPointRS_RetH
SetDecimalPointRS_01H:
			MOVLW	0x01
			SUBWF	DecimalPointH,w
			BTFSS	STATUS,Z
			GOTO	SetDecimalPointRS_02H
			BCF	LED_Digit3,_NotSegH
			BSF	LED_Digit4,_NotSegH
			BSF	LED_Digit5,_NotSegH
		MOVLW	(1<<_DisableSeg3)
		MOVWF	LED_FlagsMask
			GOTO	SetDecimalPointRS_RetH
SetDecimalPointRS_02H:
			MOVLW	0x02
			SUBWF	DecimalPointH,w
			BTFSS	STATUS,Z
			GOTO	SetDecimalPointRS_03H
			BSF	LED_Digit3,_NotSegH
			BCF	LED_Digit4,_NotSegH
			BSF	LED_Digit5,_NotSegH
		MOVLW	(1<<_DisableSeg4)
		MOVWF	LED_FlagsMask
			GOTO	SetDecimalPointRS_RetH
SetDecimalPointRS_03H:
			MOVLW	0x03
			SUBWF	DecimalPointH,w
			BTFSS	STATUS,Z
			GOTO	SetDecimalPointRS_04H
			BSF	LED_Digit3,_NotSegH
			BSF	LED_Digit4,_NotSegH
			BCF	LED_Digit5,_NotSegH
		MOVLW	(1<<_DisableSeg5)
		MOVWF	LED_FlagsMask
			GOTO	SetDecimalPointRS_RetH
SetDecimalPointRS_04H:
;			GOTO	SetDecimalPointRS_RetH
SetDecimalPointRS_RetH:
			RETURN

;--------------------------------------------------------------------
; Reads configuration data from internal EEPROM
ReadConfigFromEE:
; verify chacksum
			MOVLW	_iEE_ChecksumH
			MOVWF	EE_Address
			CALL	EE_Read
			SUBLW	HIGH	_EE_Checksum
			BTFSS	STATUS,Z
			GOTO	ReadConfigFromEE_ChkErr
; checksum is OK, read parameters
ReadConfigFromEE_01:
; Read MaxVoltage
			MOVLW	_iEE_VoltageSettingH
			MOVWF	EE_Address
			CALL	EE_Read
			MOVWF	MaxVoltageH
			MOVLW	_iEE_VoltageSettingL
			MOVWF	EE_Address
			CALL	EE_Read
			MOVWF	MaxVoltageL
; Read MaxCurrent
			MOVLW	_iEE_CurrentSettingH
			MOVWF	EE_Address
			CALL	EE_Read
			MOVWF	MaxCurrentH
			MOVLW	_iEE_CurrentSettingL
			MOVWF	EE_Address
			CALL	EE_Read
			MOVWF	MaxCurrentL
; Read decimal point position L
			MOVLW	_iEE_DecimalPointL
			MOVWF	EE_Address
			CALL	EE_Read
			MOVWF	DecimalPointL
; Read decimal point position H
			MOVLW	_iEE_DecimalPointH
			MOVWF	EE_Address
			CALL	EE_Read
			MOVWF	DecimalPointH
			GOTO	ReadConfigFromEE_Ret

; Checksum Error - set default values
ReadConfigFromEE_ChkErr:
; Write Default MaxVoltage
			MOVLW	_iEE_VoltageSettingH
			MOVWF	EE_Address
			MOVLW	HIGH	_DefaultMaxVoltage
			MOVWF	EE_Data
			CALL	EE_Write

			MOVLW	_iEE_VoltageSettingL
			MOVWF	EE_Address
			MOVLW	LOW	_DefaultMaxVoltage
			MOVWF	EE_Data
			CALL	EE_Write

; Write Default MaxCurrent
			MOVLW	_iEE_CurrentSettingH
			MOVWF	EE_Address
			MOVLW	HIGH	_DefaultMaxCurrent
			MOVWF	EE_Data
			CALL	EE_Write

			MOVLW	_iEE_CurrentSettingL
			MOVWF	EE_Address
			MOVLW	LOW	_DefaultMaxCurrent
			MOVWF	EE_Data
			CALL	EE_Write

; Set no decimal point H
			MOVLW	_iEE_DecimalPointH
			MOVWF	EE_Address
			MOVLW	0x00
			MOVWF	EE_Data
			CALL	EE_Write

; Set no decimal point L
			MOVLW	_iEE_DecimalPointL
			MOVWF	EE_Address
			MOVLW	0x00
			MOVWF	EE_Data
			CALL	EE_Write

; write checksum
			MOVLW	_iEE_ChecksumH
			MOVWF	EE_Address
			MOVLW	HIGH	_EE_Checksum
			MOVWF	EE_Data
			CALL	EE_Write
			INCF	EE_Address,f
			MOVLW	_iEE_ChecksumL
			MOVWF	EE_Address
			MOVLW	LOW	_EE_Checksum
			MOVWF	EE_Data
			CALL	EE_Write
			GOTO	ReadConfigFromEE_01
ReadConfigFromEE_Ret:
			RETURN

;--------------------------------------------------------------------
#include	"bin2bcd.asm"
#include	"led7seg.asm"
#include	"refresh.asm"
#include	"eeprom.asm"
#include	"bcd2bin.asm"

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
; disable interrupts
			CLRF	INTCON
CriticalErrorLoop:
			CLRWDT
			CALL	LED_Refresh
			GOTO	CriticalErrorLoop
;--------------------------------------------------------------------
StartupDelay:
			MOVLW	0xFF
			MOVWF	DelayValueH
StartupDelay01:
			CLRWDT
			NOP
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			DECFSZ	DelayValueH,f
			GOTO	StartupDelay01
			RETURN
			
;--------------------------------------------------------------------
PowerOnInit:
; disable interrupts
			CLRF	INTCON

; Set Bank 0 (00h-7fh)
			BCF	STATUS,RP1
			BCF	STATUS,RP0

; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
; set operating mode for PORTA - analog operations
; AN0, AN1, Vref_Plus, Vref_Minus
			MOVLW	(1<<ADFM)|(1<<PCFG3)|(1<<PCFG2)|(1<<PCFG0)
			MOVWF	ADCON1 & 0x7F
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
; initialize ports
			BSF	STATUS,RP0
			MOVLW	_Init_A
			MOVWF	PORTA	; TRISA		; Set data direction for PORTA
			MOVLW	_Init_B
			MOVWF	PORTB	; TRISB		; Set data direction for PORTB
			MOVLW	_Init_C
			MOVWF	PORTC	; TRISC		; Set data direction for PORTC
			BCF	STATUS,RP0

; initialize variables

			RETURN

;--------------------------------------------------------------------
			END
