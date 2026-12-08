; Date: 2003-0403a
; <TERMMT01 Project>

; Status: somewhat functional

; actual resonator is '4194304'
#define CLOCK D'9216000'	; for RS232

			TITLE	"Project"

			LIST P=16F870
#include <p16f870.inc>        ; processor specific variable definitions
	__CONFIG _CP_ALL & _HS_OSC & _WDT_ON & _DEBUG_OFF & _WRT_ENABLE_OFF & _CPD_OFF & _LVP_OFF & _BODEN_ON & _PWRTE_ON

			INCLUDE	"const.asm"
			INCLUDE	"ram.asm"
			INCLUDE	"pins.asm"

			ORG	0x0000
Boot:
			CLRF    PCLATH		; ensure page bits are cleared
			GOTO	Start		; 0000

;--------------------------------------------------------------------
; interrupt vector
			ORG	0x0004
			CLRF	INTCON
			RETFIE
#include "rs232sw1.asm"
;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit
			CALL	Init
			CALL	DisableOut0
			CALL	DisableOut1

			CALL	SelectNone
			MOVLW	_MinusSign
			CALL	GetLED_Digit
			CALL	FillScreen
;			CALL	PowerupDelay

		CALL	SendSerialData
			CALL	ReadRangesFromEE
			CALL	InitSerial
; Main Cycle
MainProcess:
			CLRWDT
			CALL	GetADC_Data	; 16 samples
;			CALL	GetADC_A0	; single sample

		CALL	EE_TableDecoding
		CALL	DisplayTableResult

		CALL	SendSerialData

		CALL	VerifyLevelsT
		CALL	RemoveLeadingZeroes2

;			CALL	DisplayHexResult
;			CALL	BIN2BCD
;			CALL	RemoveLeadingZeroes
;			CALL	VerifyLevels
			CALL	Delay
			BTFSC	ButtonState,_Button0
			CALL	ProcessLowLevel
			BTFSC	ButtonState,_Button1
			CALL	ProcessHighLevel

			GOTO	MainProcess

;--------------------------------------------------------------------
; in: ADC_DataH,ADC_DataL
SendSerialData:
			MOVLW	'#'
			CALL	T_SendChar
;		CALL	RS232_Delay2
			MOVF	ADC_DataH,w
			CALL	T_SendChar
;		CALL	RS232_Delay2
			MOVF	ADC_DataL,w
			CALL	T_SendChar
;		CALL	RS232_Delay2
; send checksum
			MOVLW	0x55
			XORWF	ADC_DataH,w
			XORWF	ADC_DataL,w
			CALL	T_SendChar
;		CALL	RS232_Delay2
			RETURN

;--------------------------------------------------------------------
; Read HighLevelH, HighLevelL
; Read LowLevelH, LowLevelL
ReadRangesFromEE:
; read values from EEPROM
		MOVLW	_EE_LowLevelAddr
		MOVWF	EE_Address
		CALL	EE_Read
		MOVWF	LowLevelL
		INCF	EE_Address,f
		CALL	EE_Read
		MOVWF	LowLevelH
; Check LowLevel
; compare with _MaxLowLevel
		MOVLW	HIGH	_MaxLowLevel
		SUBWF	LowLevelH,w
		BTFSS	STATUS,Z
		GOTO	VerifyLow02nz
; lower bytes
		MOVLW	LOW	_MaxLowLevel
		SUBWF	LowLevelL,w
VerifyLow02nz:
		BTFSS	STATUS,C
		GOTO	VerifyLow02ex
; LowLevel>maximum
		MOVLW	HIGH	_MaxLowLevel
		MOVWF	LowLevelH
		MOVLW	LOW	_MaxLowLevel
		MOVWF	LowLevelL
VerifyLow02ex:

; Read HighLevel
		MOVLW	_EE_HighLevelAddr
		MOVWF	EE_Address
		CALL	EE_Read
		MOVWF	HighLevelL
		INCF	EE_Address,f
		CALL	EE_Read
		MOVWF	HighLevelH
; check range
; compare with _MaxHighLevel
		MOVLW	HIGH	_MaxHighLevel
		SUBWF	HighLevelH,w
		BTFSS	STATUS,Z
		GOTO	VerifyHigh02nz
; lower bytes
		MOVLW	LOW	_MaxHighLevel
		SUBWF	HighLevelL,w
VerifyHigh02nz:
		BTFSS	STATUS,C
		GOTO	VerifyHigh02ex
; LowLevel>maximum
		MOVLW	HIGH	_MaxHighLevel
		MOVWF	HighLevelH
		MOVLW	LOW	_MaxHighLevel
		MOVWF	HighLevelL
VerifyHigh02ex:
			RETURN

;--------------------------------------------------------------------
; in: ADC_DataH, ADC_DataL
; out: Flag,_ResultIsInRange
; out: Flag,_ADC_Overflow
DisplayTableResult:
			BCF	Flag,_ResultIsInRange
; verify for maximum ADC value
_MaxADC			EQU	0x3FF
			MOVLW	HIGH	_MaxADC
			SUBWF	ADC_DataH,w
			BTFSS	STATUS,Z
			GOTO	DisplayTableResult00
			MOVLW	LOW	_MaxADC
			SUBWF	ADC_DataL,w
			BTFSS	STATUS,Z
			GOTO	DisplayTableResult00
; maximum reached - overflow condition
			BSF	Flag,_ADC_Overflow
			GOTO	DisplayTableResultRet
DisplayTableResult00:
			BCF	Flag,_ADC_Overflow

			MOVLW	_O_Sign
			CALL	GetLED_Digit
			MOVWF	Digit0

			MOVF	ADC_DataL,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit1
			SWAPF	ADC_DataL,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit2

			MOVF	ADC_DataH,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit3

			SWAPF	ADC_DataH,w
			ANDLW	0x0F
			BTFSS	STATUS,Z
			GOTO	DisplayTableResult01
; data valid (active interval)
			BSF	Flag,_ResultIsInRange
			RETURN
;--------------------------------------------------------------------
DisplayTableResult01:
; check for 'FFFE' - DISPLAY '---'
; check for 'FFFF' - DISPLAY 'оеп' (Overflow)
; otherwise (>0xxx) error
			MOVF	ADC_DataH,w
			SUBLW	0xFF
			BTFSS	STATUS,Z
			GOTO	DisplayTableResultErr
DisplayTableResult02:
			MOVF	ADC_DataL,w
			SUBLW	0xFF
			BTFSS	STATUS,Z
			GOTO	DisplayTableResult03

 			CALL	GetSym_Space
			MOVWF	Digit0
 			CALL	GetSym_P_R
			MOVWF	Digit3
			MOVLW	0x0E
			CALL	GetLED_Digit
			MOVWF	Digit2
 			CALL	GetSym_P
			MOVWF	Digit1
; result is out of range
			BSF	Flag,_ResultIsInRange
			GOTO	DisplayTableResultRet
DisplayTableResult03:
			MOVF	ADC_DataL,w
			SUBLW	0xFE
			BTFSS	STATUS,Z
			GOTO	DisplayTableResult04
 			CALL	GetSym_Space
			MOVWF	Digit0
			MOVLW	_MinusSign
 			CALL	GetLED_Digit
			MOVWF	Digit3
			MOVWF	Digit2
			MOVWF	Digit1
			GOTO	DisplayTableResultRet
DisplayTableResultRet:
			RETURN
DisplayTableResult04:
DisplayTableResultErr:
			GOTO	TableError

;--------------------------------------------------------------------
ProcessLowLevel:
; display '-Y1-'
			CALL	SelectNone
			MOVLW	_MinusSign
			CALL	GetLED_Digit
			MOVWF	Digit3
			MOVWF	Digit0
			CALL	GetSym_Y
			MOVWF	Digit2
			MOVLW	0x01
			CALL	GetLED_Digit
			MOVWF	Digit1
			CALL	DelayNoKey0
			CALL	InitButton0
			BSF	Flag,_Button0_Flag
			BSF	Flag,_Direction
ProcessLowLevelCycle:
			CALL	DisplayLowValue
			CALL	CheckButton0
			CALL	RefreshScreen
			CALL	HW_ButtonCheck
			BTFSS	Button0_Flags,_ButtonCurrentlyPressed
			GOTO	ProcessLowLevelCycle01
; button 0 is pressed
			BTFSC	Flag,_Button0_Flag
			GOTO	ProcessLowLevelCycle01a
; change direction
			MOVLW	(1<<_Direction)
			XORWF	Flag,f
			BSF	Flag,_Button0_Flag
ProcessLowLevelCycle01a:
; check button 0 timeout
			BTFSS	Button0_Flags,_ButtonTimeout
			GOTO	ProcessLowLevelCycle02
; button 0 timeout occured - update values
			CLRF	Button0_CounterH
			CLRF	Button0_CounterL
			BCF	Button0_Flags,_ButtonTimeout
; increment/decrement LowLevel depending on direction
			BTFSS	Flag,_Direction
			GOTO	ProcessLowLevelCycle01b
; increment LowLevel
		INCF	LowLevelL,f
		BTFSC	STATUS,Z
		INCF	LowLevelH,f
; compare with _MaxLowLevel
		MOVLW	HIGH	_MaxLowLevel
		SUBWF	LowLevelH,w
		BTFSS	STATUS,Z
		GOTO	ProcessLowLevelCycle02nz
; lower bytes
		MOVLW	LOW	_MaxLowLevel
		SUBWF	LowLevelL,w
ProcessLowLevelCycle02nz:
		BTFSS	STATUS,C
		GOTO	ProcessLowLevelCycle02ex
; LowLevel>maximum
		MOVLW	HIGH	_MaxLowLevel
		MOVWF	LowLevelH
		MOVLW	LOW	_MaxLowLevel
		MOVWF	LowLevelL
ProcessLowLevelCycle02ex:
			GOTO	ProcessLowLevelCycle02
; decrement LowLevel
ProcessLowLevelCycle01b:
		DECF	LowLevelL,f
		MOVLW	0xFF
		SUBWF	LowLevelL,w
		BTFSS	STATUS,Z
		GOTO	ProcessLowLevelCycle01c
		DECF	LowLevelH,f
		MOVLW	0xFF
		SUBWF	LowLevelH,w
		BTFSS	STATUS,Z
		GOTO	ProcessLowLevelCycle01c
		MOVLW	0x00
		MOVWF	LowLevelH
		MOVWF	LowLevelL
ProcessLowLevelCycle01c:
			GOTO	ProcessLowLevelCycle02

; button 0 is not pressed
ProcessLowLevelCycle01:
			BCF	Flag,_Button0_Flag

ProcessLowLevelCycle02:
#if 0
		BTFSS	Flag,_Direction
		CALL	EnableOut0
		BTFSC	Flag,_Direction
		CALL	DisableOut0
#endif

			BTFSC	ButtonState,_Button1
			GOTO	ProcessLowLevelExit
			GOTO	ProcessLowLevelCycle
ProcessLowLevelExit:
; wait for button 1 to release
			CALL	RefreshScreen
			CALL	HW_ButtonCheck
			BTFSC	ButtonState,_Button1
			GOTO	ProcessLowLevelExit
; write modified value to internal EEPROM
		CALL	SelectNone
		MOVLW	_EE_LowLevelAddr
		MOVWF	EE_Address
		MOVF	LowLevelL,w
		MOVWF	EE_Data
		CALL	EE_Write
		INCF	EE_Address,f
		MOVF	LowLevelH,w
		MOVWF	EE_Data
		CALL	EE_Write
ProcessLowLevelRet:
			RETURN

;--------------------------------------------------------------------
_DelayConst2		EQU	0x8000
DelayNoKey0:
			MOVLW	HIGH	_DelayConst2
			MOVWF	DelayValH
			MOVLW	LOW	_DelayConst2
			MOVWF	DelayValL
DelayNoKey0_01:
			CALL	RefreshScreen
			CALL	HW_ButtonCheck
			ANDLW	(1<<_Button0)
			BTFSC	STATUS,Z
			GOTO	DelayNoKey0_Ret	; button released

			DECF	DelayValL,f
			MOVLW	0xFF
			SUBWF	DelayValL,w
			BTFSS	STATUS,Z
			GOTO	DelayNoKey0_01
			DECF	DelayValH,f
			MOVLW	0xFF
			SUBWF	DelayValH,w
			BTFSS	STATUS,Z
			GOTO	DelayNoKey0_01
DelayNoKey0_Ret:
			RETURN

;--------------------------------------------------------------------
ProcessHighLevel:
; display '-Y2-'
			CALL	SelectNone
			MOVLW	_MinusSign
			CALL	GetLED_Digit
			MOVWF	Digit3
			MOVWF	Digit0
			CALL	GetSym_Y
			MOVWF	Digit2
			MOVLW	0x02
			CALL	GetLED_Digit
			MOVWF	Digit1
			CALL	DelayNoKey1
			CALL	InitButton1
			BSF	Flag,_Button1_Flag
			BSF	Flag,_Direction
ProcessHighLevelCycle:
			CALL	DisplayHighValue
			CALL	CheckButton1
			CALL	RefreshScreen
			CALL	HW_ButtonCheck
			BTFSS	Button1_Flags,_ButtonCurrentlyPressed
			GOTO	ProcessHighLevelCycle01
; button 1 is pressed
			BTFSC	Flag,_Button1_Flag
			GOTO	ProcessHighLevelCycle01a
; change direction
			MOVLW	(1<<_Direction)
			XORWF	Flag,f
			BSF	Flag,_Button1_Flag
ProcessHighLevelCycle01a:
; check button 1 timeout
			BTFSS	Button1_Flags,_ButtonTimeout
			GOTO	ProcessHighLevelCycle02
; button 0 timeout occured - update values
			CLRF	Button1_CounterH
			CLRF	Button1_CounterL
			BCF	Button1_Flags,_ButtonTimeout
; increment/decrement LowLevel depending on direction
			BTFSS	Flag,_Direction
			GOTO	ProcessHighLevelCycle01b
; increment HighLevel
		INCF	HighLevelL,f
		BTFSC	STATUS,Z
		INCF	HighLevelH,f
; compare with _MaxHighLevel
		MOVLW	HIGH	_MaxHighLevel
		SUBWF	HighLevelH,w
		BTFSS	STATUS,Z
		GOTO	ProcessHighLevelCycle02nz
; lower bytes
		MOVLW	LOW	_MaxHighLevel
		SUBWF	HighLevelL,w
ProcessHighLevelCycle02nz:
		BTFSS	STATUS,C
		GOTO	ProcessHighLevelCycle02ex
; HighLevel>maximum
		MOVLW	HIGH	_MaxHighLevel
		MOVWF	HighLevelH
		MOVLW	LOW	_MaxHighLevel
		MOVWF	HighLevelL
ProcessHighLevelCycle02ex:
			GOTO	ProcessHighLevelCycle02
; decrement HighLevel
ProcessHighLevelCycle01b:
		DECF	HighLevelL,f
		MOVLW	0xFF
		SUBWF	HighLevelL,w
		BTFSS	STATUS,Z
		GOTO	ProcessHighLevelCycle01c
		DECF	HighLevelH,f
		MOVLW	0xFF
		SUBWF	HighLevelH,w
		BTFSS	STATUS,Z
		GOTO	ProcessHighLevelCycle01c
		MOVLW	0x00
		MOVWF	HighLevelH
		MOVWF	HighLevelL
ProcessHighLevelCycle01c:
			GOTO	ProcessHighLevelCycle02

; button 1 is not pressed
ProcessHighLevelCycle01:
			BCF	Flag,_Button1_Flag

ProcessHighLevelCycle02:
#if 0
		BTFSS	Flag,_Direction
		CALL	EnableOut1
		BTFSC	Flag,_Direction
		CALL	DisableOut1
#endif

			BTFSC	ButtonState,_Button0
			GOTO	ProcessHighLevelExit
			GOTO	ProcessHighLevelCycle
ProcessHighLevelExit:
; wait for button 0 to release
			CALL	RefreshScreen
			CALL	HW_ButtonCheck
			BTFSC	ButtonState,_Button0
			GOTO	ProcessHighLevelExit
; write modified value to internal EEPROM
		CALL	SelectNone
		MOVLW	_EE_HighLevelAddr
		MOVWF	EE_Address
		MOVF	HighLevelL,w
		MOVWF	EE_Data
		CALL	EE_Write
		INCF	EE_Address,f
		MOVF	HighLevelH,w
		MOVWF	EE_Data
		CALL	EE_Write
ProcessHighLevelRet:
			RETURN

;--------------------------------------------------------------------
DelayNoKey1:
			MOVLW	HIGH	_DelayConst2
			MOVWF	DelayValH
			MOVLW	LOW	_DelayConst2
			MOVWF	DelayValL
DelayNoKey1_01:
			CALL	RefreshScreen
			CALL	HW_ButtonCheck
			ANDLW	(1<<_Button1)
			BTFSC	STATUS,Z
			GOTO	DelayNoKey1_Ret	; button released

			DECF	DelayValL,f
			MOVLW	0xFF
			SUBWF	DelayValL,w
			BTFSS	STATUS,Z
			GOTO	DelayNoKey1_01
			DECF	DelayValH,f
			MOVLW	0xFF
			SUBWF	DelayValH,w
			BTFSS	STATUS,Z
			GOTO	DelayNoKey1_01
DelayNoKey1_Ret:
			RETURN

;--------------------------------------------------------------------
DisplayLowValue:
			MOVF	LowLevelH,w
			MOVWF	ADC_DataH
			MOVF	LowLevelL,w
			MOVWF	ADC_DataL
			GOTO	DisplayValue01
;--------------------------------------------------------------------
DisplayHighValue:
			MOVF	HighLevelH,w
			MOVWF	ADC_DataH
			MOVF	HighLevelL,w
			MOVWF	ADC_DataL
DisplayValue01:
			CALL	BIN2BCD
			CALL	RemoveLeadingZeroes
			RETURN

;--------------------------------------------------------------------
; Update LEDs according to value
; in: ADC_DataH, ADC_DataL
; in: LowLevelH, LowLevelL, HighLevelH, HighLevelL
; LED0 is on if current>=low
; LED2 is on if current>=high
VerifyLevels:
; Compare higher bytes
			MOVF	LowLevelH,W
			SUBWF	ADC_DataH,w
			BTFSS	STATUS,Z
			GOTO	Cmpr_notzL
; Compare lower bytes
			MOVF	LowLevelL,W
			SUBWF	ADC_DataL,w
Cmpr_notzL:
			BTFSS	STATUS,C
			GOTO	TE_ExitL
; If current>low Value then we're here
			CALL	EnableOut0
			GOTO	TE_Exit01
TE_ExitL:
			CALL	DisableOut0
;			GOTO	TE_Exit01
TE_Exit01:
; Compare higher bytes
			MOVF	HighLevelH,W
			SUBWF	ADC_DataH,w
			BTFSS	STATUS,Z
			GOTO	Cmpr_notzH
; Compare lower bytes
			MOVF	HighLevelL,W
			SUBWF	ADC_DataL,w
Cmpr_notzH:
			BTFSS	STATUS,C
			GOTO	TE_ExitH
; If current>low Value then we're here
			CALL	EnableOut1
			GOTO	TE_Exit02
TE_ExitH:
			CALL	DisableOut1
;			GOTO	TE_Exit02
TE_Exit02:
			RETURN

;--------------------------------------------------------------------
; Update LEDs according to value
; in: TableTemperatureH, TableTemperatureHL
; in: LowLevelH, LowLevelL, HighLevelH, HighLevelL
; in: Flag,_ResultIsInRange
; LED0 is on if current>=low T
; LED2 is on if current>=high T
VerifyLevelsT:
			BTFSS	Flag,_ADC_Overflow
			GOTO	VerifyLevelsT01a
; Disable outputs on invalid result
			CALL	EnableOut0
			CALL	EnableOut1
			GOTO	VerifyLevelsT_Ret
VerifyLevelsT01a:
			BTFSC	Flag,_ResultIsInRange
			GOTO	VerifyLevelsT01
; Disable outputs on invalid result
			CALL	DisableOut0
			CALL	DisableOut1
			GOTO	VerifyLevelsT_Ret
VerifyLevelsT01:

; Compare higher bytes
			MOVF	LowLevelH,W
			SUBWF	TableTemperatureH,w
			BTFSS	STATUS,Z
			GOTO	Cmpr_notzLT
; Compare lower bytes
			MOVF	LowLevelL,W
			SUBWF	TableTemperatureL,w
Cmpr_notzLT:
			BTFSS	STATUS,C
			GOTO	TE_ExitLT
; If current>low Value then we're here
			CALL	EnableOut0
			GOTO	TE_Exit01T
TE_ExitLT:
			CALL	DisableOut0
;			GOTO	TE_Exit01T
TE_Exit01T:
; Compare higher bytes
			MOVF	HighLevelH,W
			SUBWF	TableTemperatureH,w
			BTFSS	STATUS,Z
			GOTO	Cmpr_notzHT
; Compare lower bytes
			MOVF	HighLevelL,W
			SUBWF	TableTemperatureL,w
Cmpr_notzHT:
			BTFSS	STATUS,C
			GOTO	TE_ExitHT
; If current>low Value then we're here
			CALL	EnableOut1
			GOTO	TE_Exit02T
TE_ExitHT:
			CALL	DisableOut1
;			GOTO	TE_Exit02T
TE_Exit02T:
VerifyLevelsT_Ret:
			RETURN

;--------------------------------------------------------------------
; in: ADC_DataH, ADC_DataL
; out: ADC_DataH, ADC_DataL (BCD from EEPROM)
; out: TableTemperatureH, TableTemperatureL (binary)
EE_TableDecoding:
; $$$ check data range here
			MOVF	ADC_DataH,w
			MOVWF	EE_AddressH
			MOVF	ADC_DataL,w
			MOVWF	EE_AddressL
; Address*2
			BCF	STATUS,C
			RLF	EE_AddressL,f
			RLF	EE_AddressH,f

		CALL	SelectNone
			CALL	ReadByteFromEE
			MOVWF	ADC_DataL
			INCF	EE_AddressL,f
;		CALL	SelectNone
			CALL	ReadByteFromEE
			MOVWF	ADC_DataH
; convert BCD to binary
			MOVLW	0x00
			MOVWF	TableTemperatureH
			MOVWF	TableTemperatureL
			CALL	TT_MultiplyBy10
; Add Nxxx
			SWAPF	ADC_DataH,w
			ANDLW	0x0F
			BCF	STATUS,C
			ADDWF	TableTemperatureL,f
			BTFSC	STATUS,C
			INCF	TableTemperatureH,f

			CALL	TT_MultiplyBy10
; Add xNxx
			MOVF	ADC_DataH,w
			ANDLW	0x0F
			BCF	STATUS,C
			ADDWF	TableTemperatureL,f
			BTFSC	STATUS,C
			INCF	TableTemperatureH,f

			CALL	TT_MultiplyBy10
; Add xxNx
			SWAPF	ADC_DataL,w
			ANDLW	0x0F
			BCF	STATUS,C
			ADDWF	TableTemperatureL,f
			BTFSC	STATUS,C
			INCF	TableTemperatureH,f

			CALL	TT_MultiplyBy10
; Add xxxN
			MOVF	ADC_DataL,w
			ANDLW	0x0F
			BCF	STATUS,C
			ADDWF	TableTemperatureL,f
			BTFSC	STATUS,C
			INCF	TableTemperatureH,f

			RETURN
;--------------------------------------------------------------------
TT_MultiplyBy10:
			MOVF	TableTemperatureH,w
			MOVWF	TempH
			MOVF	TableTemperatureL,w
			MOVWF	TempL
;*10 = (x*2*2+x)*2
			BCF	STATUS,C
			RLF	TableTemperatureL,f
			RLF	TableTemperatureH,f
			BCF	STATUS,C
			RLF	TableTemperatureL,f
			RLF	TableTemperatureH,f
			BCF	STATUS,C
			MOVF	TempL,w
			ADDWF	TableTemperatureL,f
			BTFSC	STATUS,C
			INCF	TableTemperatureH,f
			BCF	STATUS,C
			MOVF	TempH,w
			ADDWF	TableTemperatureH,f
			BCF	STATUS,C
			RLF	TableTemperatureL,f
			RLF	TableTemperatureH,f
			RETURN

;--------------------------------------------------------------------
PowerupDelay:
			MOVLW	D'2'
			MOVWF	DelayValP
PowerupDelay01:
			CALL	Delay
			DECFSZ	DelayValP,f
			GOTO	PowerupDelay01
			RETURN

;--------------------------------------------------------------------
_DelayConst1		EQU	0x1800
Delay:
			MOVLW	HIGH	_DelayConst1
			MOVWF	DelayValH
			MOVLW	LOW	_DelayConst1
			MOVWF	DelayValL
Delay_01:
			CALL	RefreshScreen
			CALL	HW_ButtonCheck
			ANDLW	(1<<_Button0)|(1<<_Button1)
			BTFSS	STATUS,Z
			GOTO	DelayRet	; any button is pressed

			DECF	DelayValL,f
			MOVLW	0xFF
			SUBWF	DelayValL,w
			BTFSS	STATUS,Z
			GOTO	Delay_01
			DECF	DelayValH,f
			MOVLW	0xFF
			SUBWF	DelayValH,w
			BTFSS	STATUS,Z
			GOTO	Delay_01
DelayRet:
			RETURN

;--------------------------------------------------------------------
; in: ADC_DataH, ADC_DataL
DisplayHexResult:
			SWAPF	ADC_DataH,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit3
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
			RETURN

;--------------------------------------------------------------------
GetADC_Data:
			CLRF	ADC_DataH_temp
			CLRF	ADC_DataL_temp
			MOVLW	D'16'
			MOVWF	SampleCounter
GetADC_Data01:
			CALL	GetADC_A0
			MOVF	ADC_DataL,w
			ADDWF	ADC_DataL_temp,f
			BTFSC	STATUS,C
			INCF	ADC_DataH_temp,f
			MOVF	ADC_DataH,w
			ADDWF	ADC_DataH_temp,f

			DECFSZ	SampleCounter,f
			GOTO	GetADC_Data01
#if _NumberOfSamples==D'16'
; result is /16
			SWAPF	ADC_DataL_temp,w
			ANDLW	0x0F
			MOVWF	ADC_DataL
			SWAPF	ADC_DataH_temp,w
			ANDLW	0xF0
			IORWF	ADC_DataL,f
;
			SWAPF	ADC_DataH_temp,w
			ANDLW	0x0F
			MOVWF	ADC_DataH_temp
#else
	ERROR	"Unsupported value"
#endif
			RETURN

;--------------------------------------------------------------------
_ADC_Timeout		EQU	0xFFFF
; out: ADC_DataH, ADC_DataL
GetADC_A0:
			BCF	PIR1,ADIF
;			MOVLW	(1<<ADON)		; OSC/2 - does not work correctly
;			MOVLW	(1<<ADON)|(1<<ADCS1)|(1<<ADCS0)	; RC - works ok
;			MOVLW	(1<<ADON)|(1<<ADCS1)	; OSC/32 - ok
			MOVLW	(1<<ADON)|(1<<ADCS0)	; OSC/8 - ok
			MOVWF	ADCON0
			GOTO	$+1
			BSF	ADCON0,GO
;
			MOVLW	HIGH	_ADC_Timeout
			MOVWF	ADC_CounterH
			MOVLW	LOW	_ADC_Timeout
			MOVWF	ADC_CounterL
GetADC_A0_01:
			BTFSS	ADCON0,NOT_DONE
			GOTO	GetADC_A0_02
	CALL	RefreshScreen
			DECF	ADC_CounterL,f
			MOVLW	0xFF
			SUBWF	ADC_CounterL,w
			BTFSC	STATUS,Z
			DECF	ADC_CounterL,f
			MOVF	ADC_CounterL,w
			IORWF	ADC_CounterH,w
			BTFSC	STATUS,Z
			GOTO	ADC_TimeoutError
			GOTO	GetADC_A0_01
GetADC_A0_02:
; get result
			MOVF	ADRESH,w
			MOVWF	ADC_DataH
			BSF	STATUS,RP0
			MOVF	ADRESL &0x7F,w
			BCF	STATUS,RP0
			MOVWF	ADC_DataL
			RETURN

;--------------------------------------------------------------------
TableError:
			MOVLW	_IncorrectTableDataError
			GOTO	CriticalError
;--------------------------------------------------------------------
BIN2BCD_Error:
			MOVLW	_Bin2BCD_OverflowError
			GOTO	CriticalError
;--------------------------------------------------------------------
ADC_TimeoutError:
			MOVLW	_ADC_TimeoutError
			GOTO	CriticalError

;--------------------------------------------------------------------
; Binary to BCD converter
; in: ADC_DataH, ADC_DataL
; out: Digit3, Digit2, Digit1, Digit0

; Out: ones - bcd3 (low nibble)
;  tens - bcd3 (high nibble)
;  hundreds - bcd2 (low nibble)
;  thousands - bcd2 (high nibble)
;  tens thousand - bcd1 (low nibble)
; used RAM locations: bin1, bin2, bcd1, bcd2, bcd3, temp
; Thanks due to the author (not known)

BIN2BCD:
			movlw .16 
			movwf temp
			clrf bcd1
			clrf bcd2
			clrf bcd3
			GOTO	BIN2BCD_Start
adjdec:
			movlw 0x33
			addwf bcd1,f
			addwf bcd2,f
			addwf bcd3,f

			movlw 0x03
			btfss bcd1,3
			subwf bcd1,f
			btfss bcd2,3
			subwf bcd2,f
			btfss bcd3,3
			subwf bcd3,f

			movlw 0x30
			btfss bcd1,7
			subwf bcd1,f
			btfss bcd2,7
			subwf bcd2,f
			btfss bcd3,7
			subwf bcd3,f

BIN2BCD_Start:
			rlf ADC_DataL,f
			rlf ADC_DataH,f
			rlf bcd3,f
			rlf bcd2,f
			rlf bcd1,f
			decfsz temp,f
			goto adjdec

; we have BCD result in bcd1, bcd2, bcd3

			MOVF	bcd1,f
			BTFSS	STATUS,Z
			GOTO	BIN2BCD_Error
; prepare result screen
			MOVF	bcd3,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit0

			SWAPF	bcd3,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit1

			MOVF	bcd2,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit2

			SWAPF	bcd2,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit3
			RETURN

;--------------------------------------------------------------------
RemoveLeadingZeroes:
			MOVLW	0x0
			CALL	GetLED_Digit
			MOVWF	TempChar
			MOVLW	_SpaceSign
			CALL	GetLED_Digit
			MOVWF	TempChar1

			MOVF	TempChar,w
			SUBWF	Digit3,w
			BTFSS	STATUS,Z
			GOTO	RemoveLeadingZero03
			MOVF	TempChar1,w
			MOVWF	Digit3
			MOVF	TempChar,w
			SUBWF	Digit2,w
			BTFSS	STATUS,Z
			GOTO	RemoveLeadingZero03
			MOVF	TempChar1,w
			MOVWF	Digit2
			MOVF	TempChar,w
			SUBWF	Digit1,w
			BTFSS	STATUS,Z
			GOTO	RemoveLeadingZero03
			MOVF	TempChar1,w
			MOVWF	Digit1
RemoveLeadingZero03:
			RETURN

;--------------------------------------------------------------------
; remove up to two possible leading '0'
RemoveLeadingZeroes2:
			MOVLW	0x0
			CALL	GetLED_Digit
			MOVWF	TempChar
			MOVLW	_SpaceSign
			CALL	GetLED_Digit
			MOVWF	TempChar1

			MOVF	TempChar,w
			SUBWF	Digit3,w
			BTFSS	STATUS,Z
			GOTO	RemoveLeadingZero2_03
			MOVF	TempChar1,w
			MOVWF	Digit3
			MOVF	TempChar,w
			SUBWF	Digit2,w
			BTFSS	STATUS,Z
			GOTO	RemoveLeadingZero2_03
			MOVF	TempChar1,w
			MOVWF	Digit2
RemoveLeadingZero2_03:
			RETURN

;--------------------------------------------------------------------
CriticalError:
			CALL	DisableOut0
			CALL	DisableOut1
; 
			MOVWF	ErrorCode
			MOVLW	0x0E
			CALL	GetLED_Digit
			MOVWF	Digit3
			CALL	GetSym_r
			MOVWF	Digit2
; display error code (hex)
			SWAPF	ErrorCode,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit1
			MOVF	ErrorCode,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit0			
CriticalError01:
			CLRWDT
			CALL	RefreshScreen
			GOTO	CriticalError01

;--------------------------------------------------------------------
RefreshScreen:
			CLRWDT
			INCF	RefreshCounter,f
			MOVLW	D'4'	; number of digits
			SUBWF	RefreshCounter,w
			BTFSC	STATUS,Z
			CLRF	RefreshCounter

			MOVF	RefreshCounter,w
			MOVWF	Offset
			SUBLW	D'4'
			BTFSS	STATUS,C
			GOTO	SelectNone
			MOVLW	LOW Select_Table1		;
			ADDWF	Offset,f		; Offset is [00..10h]
			MOVLW	HIGH Select_Table1
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	Offset,w		
			MOVWF	PCL			; load computed offset in PCL
Select_Table1:
			GOTO	Refresh0
			GOTO	Refresh1
			GOTO	Refresh2
			GOTO	Refresh3
Refresh0:
			CALL	SelectNone
			GOTO	$+1
			MOVF	Digit0,w
			MOVWF	PORTC
			CALL	Select0
			RETURN
Refresh1:
			CALL	SelectNone
			GOTO	$+1
			MOVF	Digit1,w
			MOVWF	PORTC
			CALL	Select1
			RETURN
Refresh2:
			CALL	SelectNone
			GOTO	$+1
			MOVF	Digit2,w
			MOVWF	PORTC
			CALL	Select2
			RETURN
Refresh3:
			CALL	SelectNone
			GOTO	$+1
			MOVF	Digit3,w
			MOVWF	PORTC
			CALL	Select3
			RETURN

;--------------------------------------------------------------------
SelectNone:
			MOVLW	(1<<_NotSelect0)|(1<<_NotSelect1)|(1<<_NotSelect2)|(1<<_NotSelect3)
			IORWF	RAMportB,f
			GOTO	UpdatePortB
Select0:
			MOVLW	(1<<_NotSelect1)|(1<<_NotSelect2)|(1<<_NotSelect3)
			IORWF	RAMportB,f
			BCF	RAMportB,_NotSelect0
			GOTO	UpdatePortB
Select1:
			MOVLW	(1<<_NotSelect0)|(1<<_NotSelect2)|(1<<_NotSelect3)
			IORWF	RAMportB,f
			BCF	RAMportB,_NotSelect1
			GOTO	UpdatePortB
Select2:
			MOVLW	(1<<_NotSelect0)|(1<<_NotSelect1)|(1<<_NotSelect3)
			IORWF	RAMportB,f
			BCF	RAMportB,_NotSelect2
			GOTO	UpdatePortB
Select3:
			MOVLW	(1<<_NotSelect0)|(1<<_NotSelect1)|(1<<_NotSelect2)
			IORWF	RAMportB,f
			BCF	RAMportB,_NotSelect3
			GOTO	UpdatePortB

;--------------------------------------------------------------------
FillScreen:
			MOVWF	Digit3
			MOVWF	Digit2
			MOVWF	Digit1
			MOVWF	Digit0
			RETURN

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
GetSym_Degree:		RETLW	B'01100011'^0xFF		; 'o' (upper)	12
			RETLW	B'00111110'^0xFF		; 'U'	13 Out of Range
LED_Table1_end:
_SpaceSign		EQU	10h			; ' '
_MinusSign		EQU	11h			; '-'
_O_Sign			EQU	12h			; 'o'
_U_Sign			EQU	13h			; 'U'

GetSym_L:		RETLW	B'00111000'^0xFF		; L
GetSym_n:		RETLW	B'01010100'^0xFF		; n
GetSym_c:		RETLW	B'01011000'^0xFF		; c
GetSym_P:		RETLW	B'01110011'^0xFF		; 'P'
GetSym_H:		RETLW	B'01110110'^0xFF		; 'H'
GetSym_r:		RETLW	B'01010000'^0xFF		; 'r'
GetSym_I:		RETLW	B'00110000'^0xFF		; 'I'
GetSym_Y:		RETLW	B'01101110'^0xFF		; 'Y'
GetSym_P_R:		RETLW	B'00110111'^0xFF		; 'о'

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
PowerOnInit:
; disable interrupts
			CLRF	INTCON

; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
; set operating mode for PORTA
;			MOVLW	(1<<PCFG2)|(1<<PCFG1)	; digital operations
; 
			MOVLW	(1<<ADFM)|(1<<PCFG0)|(1<<PCFG0)|(1<<PCFG2)|(1<<PCFG3)	; (1<<ADFM)|(1<<PCFG2)
;			MOVLW	(1<<ADFM)|(1<<PCFG2)
			MOVWF	ADCON1 & 0x7F
; Set Bank 0 (80h -ffh)
;;			BCF	STATUS,RP0
;;			BSF	STATUS,RP0	; select bank 1

			MOVLW	_Init_A
			MOVWF	PORTA		; TRISA
			MOVLW	_Init_B1
			MOVWF	PORTB		; TRISB
			MOVLW	_Init_C
			MOVWF	PORTC		; TRISC
			BCF	STATUS,RP0	; select bank 0
			RETURN

;--------------------------------------------------------------------
EnableOut0:
			BSF	RAMportB,_Out0
			GOTO	UpdatePortB
;--------------------------------------------------------------------
EnableOut1:
			BSF	RAMportB,_Out1
			GOTO	UpdatePortB

;--------------------------------------------------------------------
DisableOut0:
			BCF	RAMportB,_Out0
			GOTO	UpdatePortB
;--------------------------------------------------------------------
DisableOut1:
			BCF	RAMportB,_Out1
			GOTO	UpdatePortB
;--------------------------------------------------------------------

Init:
			MOVLW	0x00
			MOVWF	RAMportA
			MOVWF	PORTA

			MOVLW	(1<<ADON)
			MOVWF	ADCON0

			MOVLW	0x00^0xFF
			MOVWF	RAMportC
			MOVWF	PORTC
; initialize variables and ports
			CALL	UpdatePortA
			RETURN

#if CLOCK >D'9216000'
	ERROR	"Not supported clock"
#endif

#define EEPROM_24LC16	1
;--------------------------------------------------------------------
; 24LC16 command set:
_EE_WRITE		EQU	B'10100000'
_EE_READ		EQU	B'10100001'

; 8192bits/8=1024bytes
;_EE_MaxAddress	EQU	0xFF	; length in bytes
_EE_MaxAddress	EQU	0x3FF	; actually used only 8 bytes

;--------------------------------------------------------------------
SetDataDirPICtoEE:
; set data bit for OUT (from the PIC)
			BSF	STATUS,RP0	; select bank 1
			BCF	PORTB,_EE_SDA
			BCF	STATUS,RP0	; select bank 0
			RETURN

;--------------------------------------------------------------------
SetDataDirEEtoPIC:
; set data bit for IN (from the EE)
			BSF	STATUS,RP0	; select bank 1
			BSF	PORTB,_EE_SDA
			BCF	STATUS,RP0	; select bank 0
			RETURN

;--------------------------------------------------------------------
; Generate START bit
EE_Start:
			CALL	SetDataDirPICtoEE
			CALL	EE_SetData
			CALL	EE_ResetClock

			CALL	EE_SetClock
			CALL	EE_ResetData		; data line goes low
							; during high clock
			CALL	EE_Delay
			CALL	EE_ResetClock

			RETURN

;--------------------------------------------------------------------
; Generate STOP bit
EE_Stop:
			CALL	SetDataDirPICtoEE
			CALL	EE_ResetData
			CALL	EE_SetClock
			CALL	EE_SetData		; data line goes high
							; during high clock
			CALL	EE_Delay
			CALL	EE_ResetClock

			RETURN
;--------------------------------------------------------------------
EE_Delay:
#if CLOCK>D'9216000'
	ERROR	"Unsupported Clock value"
#endif
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			RETURN

;--------------------------------------------------------------------
; in: EE_AddressL, EE_AddressH
; out: EE_DataL
ReadByteFromEE:
			CALL	EE_Start	; start bit

		MOVF	EE_AddressH,w
		ADDWF	EE_AddressH,w
#if EEPROM_24LC16
			ANDLW	0x07<<1
#else
	ERROR	"Not supported"
#endif
			IORLW	_EE_WRITE	; "DUMMY WRITE"
			CALL	SendEE_Command

			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError

; send 8-bit (8 bits are valid) of address
			MOVF	EE_AddressL,w
			CALL	SendEE_Command
			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError

			CALL	EE_Start	; start bit

		MOVF	EE_AddressH,w
		ADDWF	EE_AddressH,w
#if EEPROM_24LC16
			ANDLW	0x07<<1
#else
	ERROR	"Not supported"
#endif
		IORLW	_EE_READ	; READ
			CALL	SendEE_Command

			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError

			CALL	SetDataDirEEtoPIC
			CALL	GetEE_Data8
			CALL	CheckEE_Ack	; there's no ACK this time
			CALL	EE_Stop		; stop bit
			MOVF	EE_DataL,w
			RETURN

;--------------------------------------------------------------------
; in: EE_AddressL, EE_AddressH
;     EE_DataL
WriteByteToEE:
			CALL	EE_Start	; start bit

		MOVF	EE_AddressH,w
		ADDWF	EE_AddressH,w
#if EEPROM_24LC16
		ANDLW	0x07<<1
#else
	ERROR	"Not supported"
#endif
		IORLW	_EE_WRITE	; write
			CALL	SendEE_Command

			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError

; send 8-bit (8 bits are valid) of address
			MOVF	EE_AddressL,w
			CALL	SendEE_Command
			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError

;			CALL	EE_Start	; start bit

; send data
			MOVF	EE_DataL,w
			CALL	SendEE_Command

			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError

			CALL	SetDataDirEEtoPIC
			CALL	EE_Stop		; stop bit
#if 1
; Polling procedure to check if WRITE command is finished
; polling for a low ACK bit
			MOVLW	D'40'
			MOVWF	PollCounter
Polling:
			CALL	EE_Start	; start bit

			MOVF	EE_AddressH,w
			ADDWF	EE_AddressH,w
#if EEPROM_24LC16
			ANDLW	0x07<<1
#else
	ERROR	"Not supported"
#endif
			IORLW	_EE_WRITE	; "DUMMY WRITE"
			CALL	SendEE_Command

			CALL	CheckEE_Ack
			BTFSC	STATUS,Z
			GOTO	PollingOk

			DECFSZ	PollCounter,f
			GOTO	Polling
			GOTO	EE_PollingError
PollingOk:
; Testing shows that PollCounter value is D'37' here

#endif
			MOVF	EE_DataL,w
			RETURN

;--------------------------------------------------------------------
EE_PollingError:
			MOVLW	_EE_PollingError
			GOTO	CriticalError
;--------------------------------------------------------------------
EE_NoAckError:
			MOVLW	_EE_NoAckError
			GOTO	CriticalError

;--------------------------------------------------------------------
; out: zero flag is set if OK
CheckEE_Ack:
			BCF	Flag,_Success
			CALL	SetDataDirEEtoPIC
			CALL	EE_SetData

			CALL	EE_SetClock
			BTFSS	PORTB,_EE_SDA
			BSF	Flag,_Success
			CALL	EE_ResetClock
			CALL	SetDataDirPICtoEE
			BTFSC	Flag,_Success
			GOTO	ReturnZero
CheckEE_AckNone:
			BCF	STATUS,Z	; reset zero flag
			RETLW	0x01
;--------------------------------------------------------------------
ReturnZero:
			BSF	STATUS,Z
			RETLW	0x00
;--------------------------------------------------------------------
; in: W=command
; 8 bits are to be sent as:
; 7 6 5 4 3 2 1 0
SendEE_Command:
			MOVWF	EE_Command
			MOVLW	0x08
			MOVWF	ByteCounter
SendEE_Cmd01:
			BTFSS	EE_Command,7
			CALL	EE_ResetData
			BTFSC	EE_Command,7
			CALL	EE_SetData
			RLF	EE_Command,f
			CALL	EE_SetClock
			CALL	EE_ResetClock
			DECFSZ	ByteCounter,f
			GOTO	SendEE_Cmd01
			RETURN

;--------------------------------------------------------------------
; out: EE_DataL
GetEE_Data8:
			CALL	SetDataDirEEtoPIC
			CALL	EE_SetData
; get bits 0..7
			CLRF	EE_DataL
			MOVLW	0x08
			MOVWF	ByteCounter
GetEE_Data8a:
			BCF	STATUS,C
			RLF	EE_DataL,f

			CALL	EE_SetClock

			BTFSC	PORTB,_EE_SDA	; 
			BSF	EE_DataL,0

			CALL	EE_ResetClock

			DECFSZ	ByteCounter,f
			GOTO	GetEE_Data8a
			GOTO	SetDataDirPICtoEE

;--------------------------------------------------------------------
EE_SetData:
			BSF	RAMportB,_EE_SDA
			MOVF	RAMportB,w
			MOVWF	PORTB
			RETURN
;			GOTO	UpdatePortB
;--------------------------------------------------------------------
EE_ResetData:
			BCF	RAMportB,_EE_SDA
			MOVF	RAMportB,w
			MOVWF	PORTB
			RETURN
;			GOTO	UpdatePortB
;--------------------------------------------------------------------
EE_SetClock:
			BSF	RAMportB,_EE_SCL
			MOVF	RAMportB,w
			MOVWF	PORTB
;			CALL	UpdatePortB
			GOTO	EE_Delay

;--------------------------------------------------------------------
EE_ResetClock:
			BCF	RAMportB,_EE_SCL
			MOVF	RAMportB,w
			MOVWF	PORTB
;			CALL	UpdatePortB
			GOTO	EE_Delay

;--------------------------------------------------------------------
; Constants:
_JitterSuppressCount	SET	0x0008	; prevent false detection
_LongPressCount		SET	D'300'

; States:
_Wait			EQU	0x00
_JitterSuppress_P	EQU	0x01
_Pressed		EQU	0x02
_JitterSuppress_R	EQU	0x03
_Released		EQU	0x04

;--------------------------------------------------------------------
InitButton0:
			MOVLW	_Wait
			MOVWF	Button0_Stage
			CLRF	Button0_CounterH
			CLRF	Button0_CounterL
			RETURN

;--------------------------------------------------------------------
CheckButton0:
		MOVLW	Button0_Stage
		CALL	Preprocess
		MOVLW	1<<_Button0
		MOVWF	ButtonMask

		CALL	CheckButton

		MOVLW	Button0_Stage
		GOTO	Postprocess

;--------------------------------------------------------------------
InitButton1:
			MOVLW	_Wait
			MOVWF	Button1_Stage
			CLRF	Button1_CounterH
			CLRF	Button1_CounterL
			RETURN

;--------------------------------------------------------------------
CheckButton1:
		MOVLW	Button1_Stage
		CALL	Preprocess
		MOVLW	1<<_Button1
		MOVWF	ButtonMask

		CALL	CheckButton

		MOVLW	Button1_Stage
		GOTO	Postprocess

;--------------------------------------------------------------------
ClearButton0_Counter:
			CLRF	Button0_CounterH
			CLRF	Button0_CounterL
			RETURN

;--------------------------------------------------------------------
ClearButton1_Counter:
			CLRF	Button1_CounterH
			CLRF	Button1_CounterL
			RETURN

;--------------------------------------------------------------------
; copy RAM locations of the specified  button to work area
Preprocess:
		MOVWF	FSR	; got start address
		MOVF	INDF,w
		MOVWF	ButtonStage
		INCF	FSR,f
		MOVF	INDF,w
		MOVWF	ButtonCounterH
		INCF	FSR,f
		MOVF	INDF,w
		MOVWF	ButtonCounterL
		RETURN

;--------------------------------------------------------------------
; copy work area to RAM locations of the specified button
Postprocess:
		MOVWF	FSR	; got destination address
		MOVF	ButtonStage,w
		MOVWF	INDF
		INCF	FSR,f
		MOVF	ButtonCounterH,w
		MOVWF	INDF
		INCF	FSR,f
		MOVF	ButtonCounterL,w
		MOVWF	INDF
		RETURN

;--------------------------------------------------------------------
CheckButton:
		CALL	GetStage
		SUBLW	_Wait
		BTFSC	STATUS,Z
		GOTO	Wait

		CALL	GetStage
		SUBLW	_JitterSuppress_P
		BTFSC	STATUS,Z
		GOTO	JitterSuppress_P

		CALL	GetStage
		SUBLW	_Pressed
		BTFSC	STATUS,Z
		GOTO	Pressed

		CALL	GetStage
		SUBLW	_JitterSuppress_R
		BTFSC	STATUS,Z
		GOTO	JitterSuppress_R

		CALL	GetStage
		SUBLW	_Released
		BTFSC	STATUS,Z
		GOTO	Released

; this should not normally happen
#if 1
		MOVLW	_ButtonProcError
		GOTO	CriticalError
#else
		MOVLW	_Wait
		CALL	SetStage
		GOTO	Wait
#endif
;--------------------------------------------------------------------
GetStage:
		MOVF	ButtonStage,w
		ANDLW	0x0F
		RETURN
;--------------------------------------------------------------------
SetStage:
		BCF	ButtonStage,0
		BCF	ButtonStage,1
		BCF	ButtonStage,2
		BCF	ButtonStage,3
		ANDLW	0x0F
		IORWF	ButtonStage,f
		RETURN
;--------------------------------------------------------------------
Wait:
; initialize status flags
		BCF	ButtonFlags,_ButtonPressed
		BCF	ButtonFlags,_ButtonCurrentlyPressed
		BCF	ButtonFlags,_ButtonReleased
		BCF	ButtonFlags,_ButtonTimeout

		CALL	HW_ButtonCheck
		ANDWF	ButtonMask,w
		BTFSC	STATUS,Z
		GOTO	WaitRet		; not pressed
; pressed
		CALL	ClearButtonCount
		MOVLW	_JitterSuppress_P
		CALL	SetStage
WaitRet:
		RETURN

;--------------------------------------------------------------------
JitterSuppress_P:
		CALL	HW_ButtonCheck
		ANDWF	ButtonMask,w
		BTFSC	STATUS,Z
		GOTO	JitterSuppress_P01		; not pressed
; pressed
		CALL	IncButtonCount
		CALL	JitterSuppressCheck
		BTFSS	STATUS,Z
		GOTO	JitterSuppress_P_Ret		; Count did not reach its limit
; 
		CALL	ClearButtonCount
; change state
		MOVLW	_Pressed
		CALL	SetStage
		GOTO	JitterSuppress_P_Ret

JitterSuppress_P01:
		BTFSS	ButtonFlags,_ButtonReleased
		GOTO	JitterSuppress_P01a
; return to 'Released' state
		MOVLW	_Released
		CALL	SetStage
		GOTO	JitterSuppress_P_Ret
JitterSuppress_P01a:
; return to wait state
		MOVLW	_Wait
		CALL	SetStage

JitterSuppress_P_Ret:
		RETURN

;--------------------------------------------------------------------
; Check if ButtonCount>_JitterSuppressCount
JitterSuppressCheck:
; Compare higher bytes
		MOVLW	HIGH _JitterSuppressCount	;
		SUBWF	ButtonCounterH,w		;
		BTFSS	STATUS,Z
		GOTO	Jitter_notz
; Compare lower bytes
		MOVLW	LOW _JitterSuppressCount	;
		SUBWF	ButtonCounterL,w		;
Jitter_notz:
		BTFSS	STATUS,C		;
		GOTO	Jitter_Exit
; If ButtonCount>_JitterSuppressCount then we're here
		ANDLW	0
		RETURN			; Timeout has been reached
Jitter_Exit:
		MOVLW	1
		IORLW	0			; Timeout hasn't been reached
		RETURN

;--------------------------------------------------------------------
; Check if ButtonCount>_LongPressCount
LongPressCheck:
; Compare higher bytes
		MOVLW	HIGH _LongPressCount	;
		SUBWF	ButtonCounterH,w	;
		BTFSS	STATUS,Z
		GOTO	Check_notz
; Compare lower bytes
		MOVLW	LOW _LongPressCount	;
		SUBWF	ButtonCounterL,w	;
Check_notz:
		BTFSS	STATUS,C		;
		GOTO	Check_Exit
; If ButtonCount>_LongPressCount then we're here
		ANDLW	0
		RETURN			; Timeout has been reached
Check_Exit:
		MOVLW	1
		IORLW	0			; Timeout hasn't been reached
		RETURN

;--------------------------------------------------------------------
Pressed:
; update status flags
		BSF	ButtonFlags,_ButtonPressed
		BSF	ButtonFlags,_ButtonCurrentlyPressed
		BCF	ButtonFlags,_ButtonReleased

		CALL	HW_ButtonCheck
		ANDWF	ButtonMask,w
		BTFSC	STATUS,Z
		GOTO	Pressed01		; not pressed
; pressed
		CALL	IncButtonCount
		CALL	LongPressCheck
		BTFSS	STATUS,Z
		GOTO	PressedRet		; Count did not reach its limit

		BSF	ButtonFlags,_ButtonTimeout
		CALL	ClearButtonCount
		GOTO	PressedRet
Pressed01:
; change state
		MOVLW	_JitterSuppress_R
		CALL	SetStage
		CALL	ClearButtonCount
		GOTO	PressedRet
PressedRet:
		RETURN

;--------------------------------------------------------------------
JitterSuppress_R:
		CALL	HW_ButtonCheck
		ANDWF	ButtonMask,w
		BTFSC	STATUS,Z
		GOTO	JitterSuppress_R01		; not pressed
; pressed
; change state
		MOVLW	_Pressed
		CALL	SetStage
		CALL	ClearButtonCount
		GOTO	JitterSuppress_R_Ret
JitterSuppress_R01:
		CALL	IncButtonCount
		CALL	JitterSuppressCheck
		BTFSS	STATUS,Z
		GOTO	JitterSuppress_R_Ret	; Count did not reach its limit
; change state
		MOVLW	_Released
		CALL	SetStage
		CALL	ClearButtonCount
;		GOTO	JitterSuppress_R_Ret
JitterSuppress_R_Ret:
		RETURN

;--------------------------------------------------------------------
Released:
; update status flags
		BCF	ButtonFlags,_ButtonCurrentlyPressed
		BSF	ButtonFlags,_ButtonReleased
		BCF	ButtonFlags,_ButtonTimeout

		CALL	HW_ButtonCheck
		ANDWF	ButtonMask,w
		BTFSC	STATUS,Z
		GOTO	ReleasedRet		; not pressed
; pressed
; change state
		MOVLW	_JitterSuppress_P
		CALL	SetStage
		CALL	ClearButtonCount
ReleasedRet:
		RETURN

;--------------------------------------------------------------------
ClearButtonCount:
		CLRF	ButtonCounterL
		CLRF	ButtonCounterH
		RETURN

;--------------------------------------------------------------------
IncButtonCount:
		INCFSZ	ButtonCounterL,f
		GOTO	IncButtonCountRet
		INCF	ButtonCounterH,f
IncButtonCountRet:
		RETURN

;--------------------------------------------------------------------
HW_ButtonCheck:
; out: corresponding bit is set if button pressed
CheckButtons:
			MOVF	PORTA,w
			ANDLW	(1<<_Button0)|(1<<_Button1)
			XORLW	(1<<_Button0)|(1<<_Button1)
			MOVWF	ButtonState
			RETURN

;--------------------------------------------------------------------
; in: EE_Address, EE_Data
; for PIC16F870
EE_Write:
			BCF	STATUS,RP0
			MOVF	EE_Address,w
			BSF	STATUS,RP1	; bank 2
			MOVWF	EEADR & 0x7F
			BCF	STATUS,RP0
			BCF	STATUS,RP1	; bank 0
			MOVF	EE_Data,w
			BSF	STATUS,RP1	; bank2
			MOVWF	EEDATA & 0x7F
			BSF	STATUS,RP0	; bank 3
; write procedure
			BCF	EECON1 & 0x7F,EEPGD	; select data memory
			BSF	EECON1 & 0x7F,WREN	; enable write

;			BCF	INTCON,GIE	; disable int
			MOVLW	0x55
			MOVWF	EECON2 & 0x7F
			MOVLW	0xAA
			MOVWF	EECON2 & 0x7F
			BSF	EECON1 & 0x7F,WR
;			BSF	INTCON,GIE	; enable int

; wait for WRITE to complete
EE_WriteW:
			CLRWDT
			BTFSC	EECON1 & 0x7F,WR	; check if write complete
			GOTO	EE_WriteW
;			BTFSS	PIR2,EEIF
;			GOTO	EE_WriteW
; clear interrupt flag
			BCF	STATUS,RP1	; set bank 
			BCF	STATUS,RP0	; set bank 0
			BCF	PIR2,EEIF
			BSF	STATUS,RP1	; bank2
			BCF	EECON1 & 0x7F,WREN	; disable write
			BCF	STATUS,RP1	; bank0
			RETURN

;--------------------------------------------------------------------
EE_Read:
			MOVF	EE_Address,w
			BSF	STATUS,RP1
			BCF	STATUS,RP0	; bank 2
			MOVWF	EEADR & 0x7F
			BSF	STATUS,RP0	; bank 3
			BCF	EECON1 & 0x7F,EEPGD	; point to data memory
			BSF	EECON1 & 0x7F,RD
			BCF	STATUS,RP0	; bank 2
			MOVF	EEDATA & 0x7F,w
			BCF	STATUS,RP1	; bank 0
			MOVWF	EE_Data
			RETURN

;--------------------------------------------------------------------
			END

