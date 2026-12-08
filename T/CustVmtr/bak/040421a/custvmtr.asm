; Date: 2004-0421
;------- Project 'Customized Voltmeter' -------
; Status: looks OK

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
#include	"eeprom.asm"

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit
#if 0
; DEBUG
	CALL	CalculatePeakInit
	MOVLW	0x01
	MOVWF	ADC_ResultH
	MOVLW	0x00
	MOVWF	ADC_ResultL
aaa:
	CALL	CalculatePeak
	GOTO	aaa
#endif
; turn LEDs off
			CALL	SelectNone
; initialize
			CALL	InitModeButton
			CALL	InitSettingButton
			CALL	EnableInterrupts
; set initial screen '---'
			CALL	GetSym_Minus
			MOVWF	Digit0
			MOVWF	Digit1
			MOVWF	Digit2

			CALL	Delay100ms
;
			CALL	ReadConfigFromEE

; check buttons
ChkConfigMode:
			MOVLW	(1<<_ModeButton)|(1<<_SettingButton)
			ANDWF	ButtonState,w
			SUBLW	(1<<_ModeButton)|(1<<_SettingButton)
			BTFSC	STATUS,Z
			GOTO	ConfigMode
MainCycleInit:
			CALL	GetADC_A0_Init
			CALL	CalculatePeakInit
			GOTO	MainCycle
;--------------------------------------------------------------------
CalculatePeakInit:
			MOVLW	0x4
			MOVWF	MaxCounterH
			MOVLW	0xFF
			MOVWF	MaxCounterL
;
			CLRF	MaxADC_DataH
			CLRF	MaxADC_DataL
			RETURN
;--------------------------------------------------------------------
; in: ADC_ResultH, ADC_ResultL
; out: zero flag is set if finished
; out: MaxADC_DataH, MaxADC_DataL transferred to ADC_ResultH, ADC_ResultL if finished
CalculatePeak:
; if ADC_Data>max then max=ADC_Data
; Compare higher bytes
;			MOVF	ADC_DataH,w
			MOVF	ADC_ResultH,w
			SUBWF	MaxADC_DataH,w
			BTFSS	STATUS,Z
			GOTO	CalculatePeak01_NZ
; Compare lower bytes
;			MOVF	ADC_DataL,w
			MOVF	ADC_ResultL,w
			SUBWF	MaxADC_DataL,w
CalculatePeak01_NZ:
			BTFSS	STATUS,C
			GOTO	CalculatePeak02		; MaxADC_Data<Result
; MaxADC_Data>=Result
			GOTO	CalculatePeak03
CalculatePeak02:
;			MOVF	ADC_DataH,w
			MOVF	ADC_ResultH,w
			MOVWF	MaxADC_DataH
;			MOVF	ADC_DataL,w
			MOVF	ADC_ResultL,w
			MOVWF	MaxADC_DataL
CalculatePeak03:
			DECF	MaxCounterL,f
			INCF	MaxCounterL,w
			BTFSS	STATUS,Z
			GOTO	CalculatePeakNone
			DECF	MaxCounterH,f
			INCF	MaxCounterH,w
			BTFSS	STATUS,Z
			GOTO	CalculatePeakNone
; transfer result
#if 1
			MOVF	MaxADC_DataH,w
			MOVWF	ADC_ResultH
			MOVF	MaxADC_DataL,w
			MOVWF	ADC_ResultL
#endif
;CalculatePeakOk:
			BSF	STATUS,Z
			RETLW	0x00
CalculatePeakNone:
	MOVLW	D'0'
	MOVWF	ADC_ResultH
	MOVLW	D'1'
	MOVWF	ADC_ResultL
			BCF	STATUS,Z
			RETLW	0xFF
;--------------------------------------------------------------------
MainCycle:
			BCF	Flag,_ADC_Start		; start ADC process
MainCycle01:
			CLRWDT
			CALL	CheckModeButton
			CALL	CheckSettingButton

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
			CALL	CalculatePeak
			BTFSS	STATUS,Z
			GOTO	MainCycle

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
			CALL	SetDecimalPoint
			CALL	RemoveLeadingZeroes
; copy result to screen area
			BCF	INTCON,GIE		; Disable interrupts
			MOVF	TempDigit0,W
			MOVWF	Digit0
			MOVF	TempDigit1,W
			MOVWF	Digit1
			MOVF	TempDigit2,W
			MOVWF	Digit2
			BSF	INTCON,GIE		; Enable interrupts
#else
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
			CALL	CalculatePeakInit
			GOTO	MainCycle
;--------------------------------------------------------------------
; Replaces '0' by ' ' from left to right before digit with decimal point
; Mod: TempDigit0, TempDigit1, TempDigit2
RemoveLeadingZeroes:
			MOVLW	0x03
			SUBWF	DecimalPoint,w
			BTFSC	STATUS,Z
			GOTO	RemoveLeadingZeroesRet
; prepare '0' char
			MOVLW	0x00
			CALL	GetLED_Digit
			MOVWF	ZeroChar

			MOVLW	0x02
			SUBWF	DecimalPoint,w
			BTFSS	STATUS,Z
			GOTO	RemoveLeadingZeroes01
		
; check if '0' and replace to ' ' if so
			MOVF	ZeroChar,w
			SUBWF	TempDigit2,w
			CALL	GetSym_Space
			BTFSC	STATUS,Z
			MOVWF	TempDigit2
			GOTO	RemoveLeadingZeroesRet
RemoveLeadingZeroes01:
			MOVF	DecimalPoint,f
			BTFSC	STATUS,Z
			GOTO	RemoveLeadingZeroes01a
			MOVLW	0x01
			SUBWF	DecimalPoint,w
			BTFSS	STATUS,Z
			GOTO	RemoveLeadingZeroes02
RemoveLeadingZeroes01a:
; check if '0' and replace to ' ' if so
			MOVF	ZeroChar,w
			SUBWF	TempDigit2,w
			CALL	GetSym_Space
			BTFSS	STATUS,Z
			GOTO	RemoveLeadingZeroesRet
			MOVWF	TempDigit2

			MOVF	ZeroChar,w
			SUBWF	TempDigit1,w
			CALL	GetSym_Space
			BTFSS	STATUS,Z
			GOTO	RemoveLeadingZeroesRet
			MOVWF	TempDigit1
;			GOTO	RemoveLeadingZeroesRet
RemoveLeadingZeroes02:

			GOTO	RemoveLeadingZeroesRet
RemoveLeadingZeroesRet:
			RETURN
;--------------------------------------------------------------------
; Reads configuration data fro internal EEPROM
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
; Read decimal point position
			MOVLW	_iEE_DecimalPoint
			MOVWF	EE_Address
			CALL	EE_Read
			MOVWF	DecimalPoint
; Read AC/DC flag
			MOVLW	_iEE_ModeSetting
			MOVWF	EE_Address
			CALL	EE_Read
			ANDLW	0x01
			BCF	Flag,_DirectCurrent
			BTFSS	STATUS,Z
			BSF	Flag,_DirectCurrent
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

; Set no decimal point
			MOVLW	_iEE_DecimalPoint
			MOVWF	EE_Address
			MOVLW	0x00
			MOVWF	EE_Data
			CALL	EE_Write

; Set 'DC' mode (bit 0=1)
			MOVLW	_iEE_ModeSetting
			MOVWF	EE_Address
			MOVLW	0xFF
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
ConfigMode:
; set initial screen to 'CF '
			MOVLW	0x0C
			CALL	GetLED_Digit
			MOVWF	Digit2
			MOVLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit1
			CALL	GetSym_Space
			MOVWF	Digit0
; wait till buttons released
ConfigMode01:
			CLRWDT
			MOVLW	(1<<_ModeButton)|(1<<_SettingButton)
			ANDWF	ButtonState,w
			BTFSC	STATUS,Z
			GOTO	ConfigModeVS_00
			GOTO	ConfigMode01
;--------------------------------------------------------------------
; Voltage Setting (MaxVoltage)
ConfigModeVS_00:
; Read Voltage Setting
			CALL	InitModeButton
			CALL	InitSettingButton
			BSF	Flag,_SettingButtonFlag
			BSF	Flag,_Direction
ConfigModeVS_Cycle:
; Display Voltage Setting Value
			CALL	DisplayVoltageSetting
			CALL	CheckSettingButton
			CALL	CheckModeButton

			BTFSS	SettingButtonFlags,_ButtonCurrentlyPressed
			GOTO	ConfigModeVS_01
; button 0 is pressed
			BTFSC	Flag,_SettingButtonFlag
			GOTO	ConfigModeVS_01a
; change direction
			MOVLW	(1<<_Direction)
			XORWF	Flag,f
			BSF	Flag,_SettingButtonFlag
ConfigModeVS_01a:
; check button 0 timeout
			BTFSS	SettingButtonFlags,_ButtonTimeout
			GOTO	ConfigModeVS_02
; button 0 timeout occured - update values
			CLRF	SettingButtonCounterH
			CLRF	SettingButtonCounterL
			BCF	SettingButtonFlags,_ButtonTimeout
; increment/decrement LowLevel depending on direction
			BTFSS	Flag,_Direction
			GOTO	ConfigModeVS_01b
; increment LowLevel
		INCF	MaxVoltageL,f
		BTFSC	STATUS,Z
		INCF	MaxVoltageH,f
; compare with _MaxLowLevel
		MOVLW	HIGH	_MaxVoltage
		SUBWF	MaxVoltageH,w
		BTFSS	STATUS,Z
		GOTO	ConfigModeVS_02nz
; lower bytes
		MOVLW	LOW	_MaxVoltage
		SUBWF	MaxVoltageL,w
ConfigModeVS_02nz:
		BTFSS	STATUS,C
		GOTO	ConfigModeVS_02ex
; LowLevel>maximum
		MOVLW	HIGH	_MaxVoltage
		MOVWF	MaxVoltageH
		MOVLW	LOW	_MaxVoltage
		MOVWF	MaxVoltageL
ConfigModeVS_02ex:
			GOTO	ConfigModeVS_02
; decrement LowLevel
ConfigModeVS_01b:
		DECF	MaxVoltageL,f
		INCF	MaxVoltageL,w
		BTFSS	STATUS,Z
		GOTO	ConfigModeVS_01c
		DECF	MaxVoltageH,f
		INCF	MaxVoltageH,w
		BTFSS	STATUS,Z
		GOTO	ConfigModeVS_01c
		MOVLW	0x00
		MOVWF	MaxVoltageH
		MOVWF	MaxVoltageL
ConfigModeVS_01c:
			GOTO	ConfigModeVS_02
; button 0 is not pressed
ConfigModeVS_01:
			BCF	Flag,_SettingButtonFlag

ConfigModeVS_02:
			BTFSC	ModeButtonFlags,_ButtonCurrentlyPressed
			GOTO	ConfigModeVS_Exit

			CLRWDT
			GOTO	ConfigModeVS_Cycle
ConfigModeVS_Exit:
			CLRWDT
			CALL	CheckModeButton
			BTFSC	ModeButtonFlags,_ButtonCurrentlyPressed
			GOTO	ConfigModeVS_Exit
;--------------------------------------------------------------------
; Decimal point Setting
ConfigModePS_00:
			CALL	InitModeButton
			CALL	InitSettingButton
			BCF	Flag,_SettingButtonFlag
; clear screen
			CALL	GetSym_Space
			MOVWF	Digit2
			MOVWF	Digit1
			MOVWF	Digit0
			CALL	SetDecimalPointRealScreen
ConfigModePS_Loop:
			CALL	CheckSettingButton
			CALL	CheckModeButton

			BTFSS	Flag,_SettingButtonFlag
			GOTO	ConfigModePS_02
; Check button to be released
			BTFSS	SettingButtonFlags,_ButtonCurrentlyPressed
			BCF	Flag,_SettingButtonFlag
			GOTO	ConfigModePS_03
; Check if button pressed
ConfigModePS_02:
			BTFSS	SettingButtonFlags,_ButtonCurrentlyPressed
			GOTO	ConfigModePS_03
; set next decimal point position
; increment byte. if >max then clear
		INCF	DecimalPoint,f
		MOVF	DecimalPoint,w
		SUBLW	_MaxDecimalPoint
		BTFSS	STATUS,C
		CLRF	DecimalPoint
			BSF	Flag,_SettingButtonFlag
			CALL	SetDecimalPointRealScreen
ConfigModePS_03:
#if 0
		SWAPF	DecimalPoint,w
		ANDLW	0x0F
		CALL	GetLED_Digit
		MOVWF	Digit0
		MOVF	DecimalPoint,w
		ANDLW	0x0F
		CALL	GetLED_Digit
		MOVWF	Digit1
#endif
			BTFSC	ModeButtonFlags,_ButtonCurrentlyPressed
			GOTO	ConfigModePS_Exit

			CLRWDT
			GOTO	ConfigModePS_Loop
ConfigModePS_Exit:
			CLRWDT
			CALL	CheckModeButton
			BTFSC	ModeButtonFlags,_ButtonCurrentlyPressed
			GOTO	ConfigModePS_Exit
			GOTO	ConfigModeMS_00
;--------------------------------------------------------------------
; Sets Decimal Point On screen depending on DecimalPoint
; in: DecimalPoint
; in/out: TempDigit0, TempDigit1, TempDigit2
SetDecimalPoint:
			MOVLW	0x00
			SUBWF	DecimalPoint,w
			BTFSS	STATUS,Z
			GOTO	SetDecimalPoint01
			BSF	TempDigit0,_NotSegH
			BSF	TempDigit1,_NotSegH
			BSF	TempDigit2,_NotSegH
			GOTO	SetDecimalPointRet
SetDecimalPoint01:
			MOVLW	0x01
			SUBWF	DecimalPoint,w
			BTFSS	STATUS,Z
			GOTO	SetDecimalPoint02
			BCF	TempDigit0,_NotSegH
			BSF	TempDigit1,_NotSegH
			BSF	TempDigit2,_NotSegH
			GOTO	SetDecimalPointRet
SetDecimalPoint02:
			MOVLW	0x02
			SUBWF	DecimalPoint,w
			BTFSS	STATUS,Z
			GOTO	SetDecimalPoint03
			BSF	TempDigit0,_NotSegH
			BCF	TempDigit1,_NotSegH
			BSF	TempDigit2,_NotSegH
			GOTO	SetDecimalPointRet
SetDecimalPoint03:
			MOVLW	0x03
			SUBWF	DecimalPoint,w
			BTFSS	STATUS,Z
			GOTO	SetDecimalPoint04
			BSF	TempDigit0,_NotSegH
			BSF	TempDigit1,_NotSegH
			BCF	TempDigit2,_NotSegH
			GOTO	SetDecimalPointRet
SetDecimalPoint04:
			GOTO	SetDecimalPointRet
SetDecimalPointRet:
			RETURN
;--------------------------------------------------------------------
; Sets Decimal Point On screen depending on DecimalPoint
; in: DecimalPoint
; in/out: Digit0, Digit1, Digit2
SetDecimalPointRealScreen:
			MOVLW	0x00
			SUBWF	DecimalPoint,w
			BTFSS	STATUS,Z
			GOTO	SetDecimalPointRS_01
			BSF	Digit0,_NotSegH
			BSF	Digit1,_NotSegH
			BSF	Digit2,_NotSegH
			GOTO	SetDecimalPointRS_Ret
SetDecimalPointRS_01:
			MOVLW	0x01
			SUBWF	DecimalPoint,w
			BTFSS	STATUS,Z
			GOTO	SetDecimalPointRS_02
			BCF	Digit0,_NotSegH
			BSF	Digit1,_NotSegH
			BSF	Digit2,_NotSegH
			GOTO	SetDecimalPointRS_Ret
SetDecimalPointRS_02:
			MOVLW	0x02
			SUBWF	DecimalPoint,w
			BTFSS	STATUS,Z
			GOTO	SetDecimalPointRS_03
			BSF	Digit0,_NotSegH
			BCF	Digit1,_NotSegH
			BSF	Digit2,_NotSegH
			GOTO	SetDecimalPointRS_Ret
SetDecimalPointRS_03:
			MOVLW	0x03
			SUBWF	DecimalPoint,w
			BTFSS	STATUS,Z
			GOTO	SetDecimalPointRS_04
			BSF	Digit0,_NotSegH
			BSF	Digit1,_NotSegH
			BCF	Digit2,_NotSegH
			GOTO	SetDecimalPointRS_Ret
SetDecimalPointRS_04:
;			GOTO	SetDecimalPointRS_Ret
SetDecimalPointRS_Ret:
			RETURN
;--------------------------------------------------------------------
; Mode (AC/DC) Setting
ConfigModeMS_00:
			CALL	InitModeButton
			CALL	InitSettingButton
			BCF	Flag,_SettingButtonFlag
			GOTO	ConfigModeMS_02e
ConfigModeMS_Loop:
			CALL	CheckSettingButton
			CALL	CheckModeButton
			BTFSS	Flag,_SettingButtonFlag
			GOTO	ConfigModeMS_02
; Check button to be released
			BTFSS	SettingButtonFlags,_ButtonCurrentlyPressed
			BCF	Flag,_SettingButtonFlag
			GOTO	ConfigModeMS_03
; Check if button pressed
ConfigModeMS_02:
			BTFSS	SettingButtonFlags,_ButtonCurrentlyPressed
			GOTO	ConfigModeMS_03
; change AC/DC mode
			MOVLW	(1<<_DirectCurrent)
			XORWF	Flag,f
			BSF	Flag,_SettingButtonFlag
ConfigModeMS_02e:
			BTFSC	Flag,_DirectCurrent
			GOTO	ConfigModeMS_02a
; set screen to 'AC '
			MOVLW	0x0A
			CALL	GetLED_Digit
			MOVWF	Digit2
			MOVLW	0x0C
			CALL	GetLED_Digit
			MOVWF	Digit1
			CALL	GetSym_Space
			MOVWF	Digit0
			GOTO	ConfigModeMS_03
ConfigModeMS_02a:
; set screen to ' DC'
			CALL	GetSym_Space
			MOVWF	Digit2
			MOVLW	0x0D
			CALL	GetLED_Digit
			MOVWF	Digit1
			MOVLW	0x0C
			CALL	GetLED_Digit
			MOVWF	Digit0
;			GOTO	ConfigModeMS_03
ConfigModeMS_03:
			BTFSC	ModeButtonFlags,_ButtonCurrentlyPressed
			GOTO	ConfigModeMS_Exit

			CLRWDT
			GOTO	ConfigModeMS_Loop
ConfigModeMS_Exit:
			CLRWDT
			CALL	CheckModeButton
			BTFSC	ModeButtonFlags,_ButtonCurrentlyPressed
			GOTO	ConfigModeMS_Exit
; write updated values to EEPROM
; write VoltageSetting
			MOVLW	_iEE_VoltageSettingH
			MOVWF	EE_Address
			MOVF	MaxVoltageH,w
			MOVWF	EE_Data
			CALL	EE_Write
			MOVLW	_iEE_VoltageSettingL
			MOVWF	EE_Address
			MOVF	MaxVoltageL,w
			MOVWF	EE_Data
			CALL	EE_Write
; write decimal point position
			MOVLW	_iEE_DecimalPoint
			MOVWF	EE_Address
			MOVF	DecimalPoint,w
			MOVWF	EE_Data
			CALL	EE_Write
; write AC/DC flag
			MOVLW	_iEE_ModeSetting
			MOVWF	EE_Address
			MOVLW	0x00
			BTFSC	Flag,_DirectCurrent
			MOVLW	0xFF
			MOVWF	EE_Data
			CALL	EE_Write

			GOTO	MainCycleInit		; exit configuration

;--------------------------------------------------------------------
; Displays MaxVoltageSetting
DisplayVoltageSetting:
			MOVF	MaxVoltageL,w
			MOVWF	BinL
			MOVF	MaxVoltageH,w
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
			RETURN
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
; reset maximum data value
			CLRF	MaxADC_DataH
			CLRF	MaxADC_DataL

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
; multiply by D'250'
_Const250		EQU	D'250'
			MOVF	ResultL,w
			MOVWF	Multiplier+0
			MOVF	ResultH,w
			MOVWF	Multiplier+1

			MOVLW	LOW	_Const250
			MOVWF	Multiplicand+0
			MOVLW	HIGH	_Const250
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
