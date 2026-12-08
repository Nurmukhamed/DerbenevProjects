; Date: 23-Nov-2001 Rev. A
; <PWR_IR Project - IR (MASTER) PART>
;--------- Project '7-channel IR controlled power regulator' ---------
; 
; Status: begin to update

; Schematics: N/A

; PIC16C622A (final version) or PIC16F877 (test version)

#define PIC16C622A	0
#define PIC16F877	1

; not fully implemented
#define COMMON_ANODE	1

#define COMMON_ANODE_ACTIVE_LEVEL	1
; 0 if pnp transistors used
; 1 in my test schematics (direct connection to PIC pins)

#define T_TX_INVERTED	0

#define CLOCK	D'8000000'
#define DEBUG	0

;			TITLE	""
#if PIC16C622A
			LIST P=16C622A
#include <p16c622a.inc>        ; processor specific variable definitions
	__CONFIG   _CP_OFF & _WDT_ON & _PWRTE_ON & _HS_OSC & _BODEN_OFF
#endif
#if PIC16F877
#include <p16F877.inc>        ; processor specific variable definitions
	 __CONFIG   _CP_ALL & _WDT_ON & _BODEN_ON & _PWRTE_ON & _HS_OSC & _WRT_ENABLE_ON & _LVP_OFF & _DEBUG_OFF & _CPD_OFF
		TITLE	"Project 'IR GRABBER AND SENDER'"
		LIST P=16F877
#endif

			INCLUDE	"Ram.asm"
			INCLUDE	"Pins.asm"
			INCLUDE "Const.asm"

			ORG	0000h
			CLRF    PCLATH		; ensure page bits are cleared
			GOTO	Start		; 0001
			NOP			; 0002
			NOP			; 0003
			GOTO	IntHandle	; 0004

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit
#if 0
_TestData	EQU	0x127
	
	MOVLW	HIGH	_TestData
	MOVWF	IR_LengthCounterH
	MOVLW	LOW	_TestData
	MOVWF	IR_LengthCounterL
	BSF	Flag,_LowLevel
	MOVLW	_WaitForStartL
	MOVWF	State
		CALL	ProcessIR_Data
		GOTO	$

#endif

			CALL	StartupDelay

			CALL	VerifyEE_Data
Start01:

#if !DEBUG
			CALL	LoadDataFromEE
#endif
			CALL	SetScreenOff
			CALL	SetZeroPower
			CALL	DisableInterrupts
;--------------------------------------------------------------------
MainLoop:
			CLRF	RX_CharsCount
			CALL	GetIR_DataW
;;	CALL	SetScreenHex
			CALL	Selection
			GOTO	MainLoop

;--------------------------------------------------------------------
Selection:
			MOVLW	_Power
			SUBWF	IR_KeyCode,w
			BTFSC	STATUS,Z
			GOTO	PowerKey

; check for '1'..'9' range
			MOVLW	'1'
			SUBWF	IR_KeyCode,w
			BTFSS	STATUS,C
			GOTO	Selection01
			MOVLW	'1'+_NumberOfModes
			SUBWF	IR_KeyCode,w
			BTFSC	STATUS,C
			GOTO	Selection01
; switch directly to required mode
			MOVLW	'0'
			SUBWF	IR_KeyCode,w
			MOVWF	CurrentMode
			CALL	DisplayOff
			CALL	SetScreen4Mode
			CALL	LoadDataFromEE
			BSF	Flag,_PowerIsOn
			CALL	SendPowerData
			GOTO	SelectionRet
; check next buttons
Selection01:			

; check power flag
; no other buttons active in OFF state
			BTFSS	Flag,_PowerIsOn
			GOTO	SelectionRet
; check the ChannelUp
			MOVLW	_ChannelUp
			SUBWF	IR_KeyCode,w
			BTFSC	STATUS,Z
			GOTO	ChannelUpKey
			
; check the ChannelDown
			MOVLW	_ChannelDown
			SUBWF	IR_KeyCode,w
			BTFSC	STATUS,Z
			GOTO	ChannelDownKey

; check the P_Mode
			MOVLW	_P_Mode
			SUBWF	IR_KeyCode,w
			BTFSC	STATUS,Z
			GOTO	P_Mode

#if 0
; this might me useful for testing
			MOVF	IR_KeyCode,w
			CALL	SetScreenHex
#endif
SelectionRet:
			RETURN
		
;--------------------------------------------------------------------
P_Mode:
			CALL	SetScreenOff
			CALL	SetScreen4Program
P_Mode01:
			CALL	GetProgrammingData
			BTFSS	STATUS,Z
			GOTO	P_Mode01

			CALL	DisplayOff
			CALL	SetScreen4Mode
			CALL	LoadDataFromEE
			CALL	SendPowerData
			RETURN

;--------------------------------------------------------------------
; out: zero flag is set if finished
GetProgrammingData:
			CLRF	RX_CharsCount
			CALL	GetIR_DataW
; entering light source number
; check for first '0'
			MOVLW	'0'
			SUBWF	IR_KeyCode,w
			BTFSS	STATUS,Z
			GOTO	GetProgrammingDataZ
; 
			CLRF	Source
		MOVF	Source,w
		CALL	SetScreenDec

			CLRF	RX_CharsCount
			CALL	GetIR_DataW
; check for second '1'..'7' (number of light sorce)
			MOVLW	'1'
			SUBWF	IR_KeyCode,w
			BTFSS	STATUS,C
			GOTO	GetProgrammingDataZ
			MOVLW	'7'+1
			SUBWF	IR_KeyCode,w
			BTFSC	STATUS,C
			GOTO	GetProgrammingDataZ
; channel number verified ok - remember it
			MOVLW	'0'
			SUBWF	IR_KeyCode,w
			MOVWF	Source
; get channel data (power level)
		MOVF	Source,w
		CALL	SetScreenDec

			CLRF	RX_CharsCount
			CALL	GetIR_DataW
; check for first '0'..'9'
			MOVLW	'0'
			SUBWF	IR_KeyCode,w
			BTFSS	STATUS,C
			GOTO	GetProgrammingDataZ
			MOVLW	'9'+1
			SUBWF	IR_KeyCode,w
			BTFSC	STATUS,C
			GOTO	GetProgrammingDataZ
; first digit of power level verified ok - remember it
			MOVLW	'0'
			SUBWF	IR_KeyCode,w
			MOVWF	Power

		MOVF	Power,w
		CALL	SetScreenDec
			CLRF	RX_CharsCount
			CALL	GetIR_DataW
; check for second '0'..'9'
			MOVLW	'0'
			SUBWF	IR_KeyCode,w
			BTFSS	STATUS,C
			GOTO	GetProgrammingDataZ
			MOVLW	'9'+1
			SUBWF	IR_KeyCode,w
			BTFSC	STATUS,C
			GOTO	GetProgrammingDataZ
; second digit of power level verified ok - remember it
; PowerLevel*=10
; (2*2*n+n)*2
			MOVF	Power,w
			MOVWF	temp
			ADDWF	Power,f
			MOVF	Power,w
			ADDWF	Power,f
			MOVF	temp,w
			ADDWF	Power,f
			MOVF	Power,w
			ADDWF	Power,f		; Result to here

			MOVLW	'0'
			SUBWF	IR_KeyCode,w
			ADDWF	Power,f		; final result is here

		MOVF	Power,w
		CALL	SetScreenDec

; write data to eeprom
			DECF	CurrentMode,w
			MOVWF	EE_StartAddr
			ADDWF	EE_StartAddr,w
			MOVWF	EE_StartAddr	; *2
			ADDWF	EE_StartAddr,w
			MOVWF	EE_StartAddr	; *4
			ADDWF	EE_StartAddr,w
			MOVWF	EE_StartAddr	; *8

; calculate relative address
			DECF	Source,w
			ADDWF	EE_StartAddr,w
			MOVWF	EE_AddressL

			MOVF	Power,w
			MOVWF	EE_DataL
			CALL	WriteByteToEE

; refresh power outputs
			CALL	DisplayOff
			CALL	Delay10ms

			CALL	LoadDataFromEE
			CALL	SendPowerData

; continue to program next
			GOTO	GetProgrammingData
GetProgrammingDataZ:
			ANDLW	0x00	; set zero flag
			RETURN

;--------------------------------------------------------------------
ChannelUpKey:
			INCF	CurrentMode,f
			MOVLW	_NumberOfModes+1
			SUBWF	CurrentMode,w
			BTFSS	STATUS,C
			GOTO	ChannelUpKeyOk
			MOVLW	0x1		; first mode or _NumberOfModes
			MOVWF	CurrentMode
ChannelUpKeyOk:
			CALL	DisplayOff
			CALL	SetScreen4Mode
			CALL	LoadDataFromEE
			CALL	SendPowerData
			RETURN
;--------------------------------------------------------------------
ChannelDownKey:
			DECFSZ	CurrentMode,f
			GOTO	ChannelDownKeyOk
			MOVLW	_NumberOfModes	; last mode or 0x01			; first mode
			MOVWF	CurrentMode
ChannelDownKeyOk:
			CALL	DisplayOff
			CALL	SetScreen4Mode
			CALL	LoadDataFromEE
			CALL	SendPowerData
			RETURN

;--------------------------------------------------------------------
SetZeroPower:
			CLRF	PowerLevel0
			CLRF	PowerLevel1
			CLRF	PowerLevel2
			CLRF	PowerLevel3
			CLRF	PowerLevel4
			CLRF	PowerLevel5
			CLRF	PowerLevel6
			GOTO	SendPowerData

;--------------------------------------------------------------------
PowerKey:
			MOVLW	(1<<_PowerIsOn)
			XORWF	Flag,f
			BTFSC	Flag,_PowerIsOn
			GOTO	PowerKey01
			CALL	DisplayOff
			CALL	SetZeroPower
			GOTO	SetScreenOff
PowerKey01:
; set current mode
; check CurrentMode validity
			MOVLW	0x1
			SUBWF	CurrentMode,w
			BTFSS	STATUS,C
			GOTO	ModeIsOutOfRangeError
			MOVLW	_NumberOfModes+1
			SUBWF	CurrentMode,w
			BTFSC	STATUS,C
			GOTO	ModeIsOutOfRangeError

			CALL	DisplayOff
			CALL	SetScreen4Mode
			CALL	LoadDataFromEE
			CALL	SendPowerData
			RETURN
		
;--------------------------------------------------------------------
GetIR_DataW:
			CLRF	RX_CharsCount
			CALL	GetIR_Data
			BTFSC	STATUS,Z
			GOTO	GetIR_DataW
; valid key
			RETURN
;--------------------------------------------------------------------
#if 0
test:
		MOVLW	0x00
		MOVWF	PowerLevel0
		MOVLW	'1'
		MOVWF	PowerLevel1
		MOVLW	'2'
		MOVWF	PowerLevel2
		MOVLW	'3'
		MOVWF	PowerLevel3
		MOVLW	'4'
		MOVWF	PowerLevel4
		MOVLW	'5'
		MOVWF	PowerLevel5
		MOVLW	'6'
		MOVWF	PowerLevel6
test1:
		CALL	SendPowerData
		INCF	PowerLevel0,f
		MOVF	PowerLevel0,w
		CALL	SetScreenHex

	CALL	ClearElapsedTime
	CALL	SetTestTimeout
test02:
		CLRWDT
		CALL	UpdateScreen
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSC	STATUS,Z
			GOTO	test1	; if timeout
		goto test02
			RETURN
#endif
;--------------------------------------------------------------------
; startup delay 500ms
StartupDelay:
			MOVLW	D'50'
			MOVWF	Offset
StartupDelay01:
			CALL	Delay10ms
			DECFSZ	Offset,f
			GOTO	StartupDelay01
			RETURN

;--------------------------------------------------------------------
SendPowerData:

			MOVF	PowerLevel0,w
			CALL	SendChar
			MOVF	PowerLevel1,w
			CALL	SendChar
			MOVF	PowerLevel2,w
			CALL	SendChar
			MOVF	PowerLevel3,w
			CALL	SendChar
			MOVF	PowerLevel4,w
			CALL	SendChar
			MOVF	PowerLevel5,w
			CALL	SendChar
			MOVF	PowerLevel6,w
			CALL	SendChar

			RETURN

;--------------------------------------------------------------------
IntHandle:
; Disable Interrupts
			BCF	INTCON,GIE	; Disable all interrupts

; Keep WREG and STATUS register
			MOVWF	KeepW
			MOVF	STATUS,w
			MOVWF	KeepSTATUS

			CALL	GetIR_Data
; set interrupt complete flag
			BSF 	Flag,_IntComplete
; clear all interrupt flags
			CLRF	INTCON
; restore registers
			MOVF	KeepSTATUS,w
			MOVWF	STATUS
			SWAPF	KeepW,f		; restore WREG
			SWAPF	KeepW,w
			RETFIE

;--------------------------------------------------------------------
GetIR_DataRet:
; process final data

			MOVLW	0x1			; expected characters in RX buffer
			SUBWF	RX_CharsCount,w
			BTFSS	STATUS,Z
			GOTO	GetIR_DataRet01
			MOVF	IR_KeyCode,w
			GOTO	GetIR_DataRetFin
GetIR_DataRet01:
			ANDLW	0x00	; no data detected
GetIR_DataRetFin:
			RETURN

;--------------------------------------------------------------------
VarInit:
; initialize variables
			MOVLW	_WaitForStartL
			MOVWF	State

#if _IR_DataBufferLength==4
			CLRF	IR_DataBuffer+0
			CLRF	IR_DataBuffer+1
			CLRF	IR_DataBuffer+2
			CLRF	IR_DataBuffer+3
#else
			ERROR	"Need corrections"
#endif

			RETURN

;--------------------------------------------------------------------
; Designed for IR Remote from SAMSUNG TV CK-5314M
; IR data contain 32 bits of data
; Out: W=valid key code (Z=0)
;      W=0 (Z=1) if no valid IR code detected
GetIR_Data:
			CALL	VarInit
			CALL	SetWaitIR_Timeout
			CALL	ClearElapsedTime

; waiting for the first IR pulse
WaitFirstPulse:
			CLRWDT

			CALL	UpdateScreen
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSC	STATUS,Z
			GOTO	GetIR_DataRet	; if timeout

			CALL	DisplayOff

			BTFSC	PORTA,_IR_Data
			GOTO	WaitFirstPulse

			BSF	Flag,_LowLevel
			GOTO	CountLowLevel

; This is level 1
;----------------- HIGH LEVEL ---------------
CountHighLevel0a:
			CLRWDT
			NOP
			GOTO	$+1
			GOTO	CountHighLevel0
CountHighLevel:
; $$$
; initialize counter
			MOVLW	.1	; initial value
			MOVWF	IR_LengthCounterL
			CLRF	IR_LengthCounterH
CountHighLevel0:
; one internal cycle is 30
; increment counter
			INCFSZ	IR_LengthCounterL,f
			GOTO	CountHighLevel1
			INCF	IR_LengthCounterH,f
CountHighLevel1:
; check data for maximum allowable value
			CALL	CounterCheck	; 14 CLK
			IORLW	0
			BTFSS	STATUS,Z	; overflow if Z
			GOTO	CountHighLevel2
; Too long high-level pulse, it means the end of IR packet
			GOTO	GetIR_Data

CountHighLevel2:
; check if pulse is finished
			BTFSC	PORTA,_IR_Data
			GOTO	CountHighLevel0a
; got low level - high-level pulse is finished
; insert data process routine here
			CALL	ProcessIR_Data
			BSF	Flag,_LowLevel
			GOTO	CountLowLevel

CountLowLevel0a:
			CLRWDT
			NOP
			GOTO	$+1
			GOTO	CountLowLevel0

;----------------- LOWER LEVEL ---------------
CountLowLevel:
; $$$
; initialize counter
			MOVLW	.1	; initial value
			MOVWF	IR_LengthCounterL
			CLRF	IR_LengthCounterH
CountLowLevel0:
			INCFSZ	IR_LengthCounterL,f
			GOTO	CountLowLevel1
			INCF	IR_LengthCounterH,f
CountLowLevel1:
; check for maximum allowable value
			CALL	CounterCheck	; 14 CLK
			IORLW	0
			BTFSS	STATUS,Z	; overflow if Z
			GOTO	CountLowLevel2
; Too long low-level pulse, wait until it ends
WaitEndOfLowPulse:
			BTFSS	PORTA,_IR_Data
			GOTO	WaitEndOfLowPulse

; overflow condition
; try from the beginning
			GOTO	GetIR_Data
CountLowLevel2:
; check if low level is finished
			BTFSS	PORTA,_IR_Data
			GOTO	CountLowLevel0a
; got high level - low-level pulse is finished
; install process of data here
			CALL	ProcessIR_Data

			BCF	Flag,_LowLevel
			GOTO	CountHighLevel

;--------------------------------------------------------------------
ProcessIR_Data:
			MOVLW	_NumberOfStates
			SUBWF	State,w			; W:=State-nn
			BTFSC	STATUS,C
			GOTO	BranchError		; C=0 if (-)
			MOVF	State,w
			MOVWF	Offset

			MOVLW	LOW Branch_Table1		;
			ADDWF	Offset,f		; Offset is [00..10h]
			MOVLW	HIGH Branch_Table1
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	Offset,w		
			MOVWF	PCL			; load computed offset in PCL
Branch_Table1:
_WaitForStartL		EQU	0x00
			GOTO	WaitForStartL_State		; 1
_WaitForStartH_SAMSUNG	EQU	0x01
			GOTO	WaitForStartH_SAMSUNG_State		; 2
_WaitForStartH_UK103P	EQU	0x02
			GOTO	WaitForStartH_UK103P_State		; 3
_GetCurrentBitSAMSUNG	EQU	0x03
			GOTO	GetCurrentBitSAMSUNG_State		; 4
_GetCurrentBitUK103P	EQU	0x04
			GOTO	GetCurrentBitUK103P_State		; 5
BranchTable1_End	EQU	$
_NumberOfStates		EQU	BranchTable1_End-Branch_Table1
BranchError:		
; System error
			GOTO	CriticalError

;--------------------------------------------------------------------
WaitForStartL_State:
; try to detect start pulse of SAMSUMG remote control unit
			BTFSS	Flag,_LowLevel
			GOTO	WaitForStartL_StateRet
; check for valid range of start pulse
			MOVLW	HIGH	_StartPulseLengthL0
			MOVWF	CompareDataH
			MOVLW	LOW	_StartPulseLengthL0
			MOVWF	CompareDataL
			CALL	CheckIR_Range
			BTFSS	STATUS,Z
			GOTO	WaitForStartL_StateU01		; wrong length

			MOVLW	HIGH	_StartPulseLengthL1
			MOVWF	CompareDataH
			MOVLW	LOW	_StartPulseLengthL1
			MOVWF	CompareDataL
			CALL	CheckIR_Range
			BTFSC	STATUS,Z
			GOTO	WaitForStartL_StateRetEr	; wrong length
; tested ok so far
; 013A sample here
			MOVLW	_WaitForStartH_SAMSUNG
			MOVWF	State
WaitForStartL_StateRet:
			RETURN
WaitForStartL_StateRetEr:
			GOTO	VarInit

WaitForStartL_StateU01:
; try to detect starting pulse of UK 103 remote control unit
; check for valid range of start pulse
			MOVLW	HIGH	_StartPulseLengthL0a
			MOVWF	CompareDataH
			MOVLW	LOW	_StartPulseLengthL0a
			MOVWF	CompareDataL
			CALL	CheckIR_Range
			BTFSS	STATUS,Z
			GOTO	WaitForStartL_StateRetEr	; wrong length

			MOVLW	HIGH	_StartPulseLengthL1a
			MOVWF	CompareDataH
			MOVLW	LOW	_StartPulseLengthL1a
			MOVWF	CompareDataL
			CALL	CheckIR_Range
			BTFSC	STATUS,Z
			GOTO	WaitForStartL_StateRetEr	; wrong length
; 
; change state
			MOVLW	_WaitForStartH_UK103P
			MOVWF	State

			GOTO	WaitForStartL_StateRet

;--------------------------------------------------------------------
WaitForStartH_SAMSUNG_State:
			BTFSC	Flag,_LowLevel
			GOTO	WaitForStartH_SAMSUNG_StateRet
WaitForStartH_SAMSUNG_State01:
; check for valid range of start pulse
			MOVLW	HIGH	_StartPulseLengthH0
			MOVWF	CompareDataH
			MOVLW	LOW	_StartPulseLengthH0
			MOVWF	CompareDataL
			CALL	CheckIR_Range
			BTFSS	STATUS,Z
			GOTO	WaitForStartH_SAMSUNG_StateRetEr	; wrong length

			MOVLW	HIGH	_StartPulseLengthH1
			MOVWF	CompareDataH
			MOVLW	LOW	_StartPulseLengthH1
			MOVWF	CompareDataL
			CALL	CheckIR_Range
			BTFSC	STATUS,Z
			GOTO	WaitForStartH_SAMSUNG_StateRetEr	; wrong length
;
; 011A sample here
			MOVLW	_GetCurrentBitSAMSUNG
			MOVWF	State
			CLRF	IR_BitCounter
			MOVLW	0x80
			MOVWF	IR_BitMask
WaitForStartH_SAMSUNG_StateRet:
			RETURN
WaitForStartH_SAMSUNG_StateRetEr:
			GOTO	VarInit

;--------------------------------------------------------------------
WaitForStartH_UK103P_State:
			BTFSC	Flag,_LowLevel
			GOTO	WaitForStartH_UK103P_StateRet
WaitForStartH_UK103P_State01:
; check for valid range of start pulse
			MOVLW	HIGH	_DataPulseLengthH0a
			MOVWF	CompareDataH
			MOVLW	LOW	_DataPulseLengthH0a
			MOVWF	CompareDataL
			CALL	CheckIR_Range
			BTFSS	STATUS,Z
			GOTO	WaitForStartH_UK103P_StateRetEr	; wrong length

			MOVLW	HIGH	_DataPulseLengthH1a
			MOVWF	CompareDataH
			MOVLW	LOW	_DataPulseLengthH1a
			MOVWF	CompareDataL
			CALL	CheckIR_Range
			BTFSC	STATUS,Z
			GOTO	WaitForStartH_UK103P_StateRetEr	; wrong length
;
			MOVLW	_GetCurrentBitUK103P
			MOVWF	State
#if 1
			MOVLW	0x6
			MOVWF	IR_BitCounter
			MOVLW	0x02
			MOVWF	IR_BitMask
#else
			CLRF	IR_BitCounter
			MOVLW	0x80
			MOVWF	IR_BitMask
#endif

WaitForStartH_UK103P_StateRet:
			RETURN
WaitForStartH_UK103P_StateRetEr:
			GOTO	VarInit

;--------------------------------------------------------------------
GetCurrentBitSAMSUNG_State:
			BTFSS	Flag,_LowLevel
			GOTO	GetCurrentBitSAMSUNG_StateHigh
; process SAMSUNG codes
; 0034h sample here
; check for valid range of data pulse (low level)
			MOVLW	HIGH	_DataPulseLengthL0
			MOVWF	CompareDataH
			MOVLW	LOW	_DataPulseLengthL0
			MOVWF	CompareDataL
			CALL	CheckIR_Range
			BTFSS	STATUS,Z
			GOTO	GetCurrentBitSAMSUNG_StateRetEr	; wrong length

			MOVLW	HIGH	_DataPulseLengthL1
			MOVWF	CompareDataH
			MOVLW	LOW	_DataPulseLengthL1
			MOVWF	CompareDataL
			CALL	CheckIR_Range
			BTFSC	STATUS,Z
			GOTO	GetCurrentBitSAMSUNG_StateRetEr	; wrong length
; tested ok so far
GetCurrentBitSAMSUNG_StateRet:
			RETURN
GetCurrentBitSAMSUNG_StateRetEr:
			GOTO	VarInit
GetCurrentBitSAMSUNG_StateHigh:
; check for valid range of data pulse (high level)
; check for 2 possible valid ranges
			MOVLW	HIGH	_DataPulseLengthH0
			MOVWF	CompareDataH
			MOVLW	LOW	_DataPulseLengthH0
			MOVWF	CompareDataL
			CALL	CheckIR_Range
			BTFSS	STATUS,Z
			GOTO	GetCurrentBitSAMSUNG_StateHigh01	; try the other possiblity

			MOVLW	HIGH	_DataPulseLengthH1
			MOVWF	CompareDataH
			MOVLW	LOW	_DataPulseLengthH1
			MOVWF	CompareDataL
			CALL	CheckIR_Range
			BTFSC	STATUS,Z
			GOTO	GetCurrentBitSAMSUNG_StateRetEr	; wrong length
; length is ok - current bit is 1
; calculate address in buffer
			RRF	IR_BitCounter,w
			MOVWF	temp
			RRF	temp,f
			RRF	temp,f
			MOVLW	0x03
			ANDWF	temp,w
			ADDLW	IR_DataBuffer
			MOVWF	FSR
; update current bit
			MOVF	IR_BitMask,w
			IORWF	INDF,f
; 
GetCurrentBitSAMSUNG_StateHigh00:
			BCF	STATUS,C
			BTFSC	IR_BitMask,0
			BSF	STATUS,C
			RRF	IR_BitMask,f

			INCF	IR_BitCounter,f
			MOVLW	D'32'			; IR packet length in bits
			SUBWF	IR_BitCounter,w
			BTFSC	STATUS,Z
			GOTO	ValidateDataSAMSUNG
			GOTO	GetCurrentBitSAMSUNG_StateRet
GetCurrentBitSAMSUNG_StateHigh01:
			MOVLW	HIGH	_DataPulseLengthL0
			MOVWF	CompareDataH
			MOVLW	LOW	_DataPulseLengthL0
			MOVWF	CompareDataL
			CALL	CheckIR_Range
			BTFSS	STATUS,Z
			GOTO	GetCurrentBitSAMSUNG_StateRetEr	; wrong length

			MOVLW	HIGH	_DataPulseLengthL1
			MOVWF	CompareDataH
			MOVLW	LOW	_DataPulseLengthL1
			MOVWF	CompareDataL
			CALL	CheckIR_Range
			BTFSC	STATUS,Z
			GOTO	GetCurrentBitSAMSUNG_StateRetEr	; wrong length
; length is ok - current bit is 0
			GOTO	GetCurrentBitSAMSUNG_StateHigh00

;--------------------------------------------------------------------
GetCurrentBitUK103P_State:
			BTFSS	Flag,_LowLevel
			GOTO	GetCurrentBitUK103P_StateHigh
; process UK103P codes
; check for valid range of data pulse (low level)
			MOVLW	HIGH	_StartPulseLengthL0a
			MOVWF	CompareDataH
			MOVLW	LOW	_StartPulseLengthL0a
			MOVWF	CompareDataL
			CALL	CheckIR_Range
			BTFSS	STATUS,Z
			GOTO	GetCurrentBitUK103P_StateRetEr	; wrong length

			MOVLW	HIGH	_StartPulseLengthL1a
			MOVWF	CompareDataH
			MOVLW	LOW	_StartPulseLengthL1a
			MOVWF	CompareDataL
			CALL	CheckIR_Range
			BTFSC	STATUS,Z
			GOTO	GetCurrentBitUK103P_StateRetEr	; wrong length
; tested ok so far
GetCurrentBitUK103P_StateRet:
			RETURN
GetCurrentBitUK103P_StateRetEr:
			GOTO	VarInit
GetCurrentBitUK103P_StateHigh:
; check for valid range of data pulse (high level)
; check for 2 possible valid ranges
			MOVLW	HIGH	_DataPulseLengthH0a
			MOVWF	CompareDataH
			MOVLW	LOW	_DataPulseLengthH0a
			MOVWF	CompareDataL
			CALL	CheckIR_Range
			BTFSS	STATUS,Z
			GOTO	GetCurrentBitUK103P_StateHigh01	; try the other possiblity

			MOVLW	HIGH	_DataPulseLengthH1a
			MOVWF	CompareDataH
			MOVLW	LOW	_DataPulseLengthH1a
			MOVWF	CompareDataL
			CALL	CheckIR_Range
			BTFSC	STATUS,Z
			GOTO	GetCurrentBitUK103P_StateRetEr	; wrong length
; length is ok - current bit is 1
; calculate address in buffer
			RRF	IR_BitCounter,w
			MOVWF	temp
			RRF	temp,f
			RRF	temp,f
			MOVLW	0x03
			ANDWF	temp,w
			ADDLW	IR_DataBuffer
			MOVWF	FSR
; update current bit
			MOVF	IR_BitMask,w
			IORWF	INDF,f
; 
GetCurrentBitUK103P_StateHigh00:
			BCF	STATUS,C
			BTFSC	IR_BitMask,0
			BSF	STATUS,C
			RRF	IR_BitMask,f

			INCF	IR_BitCounter,f
			MOVLW	0x6+D'10'			; IR packet length in bits, addind initial bit position
			SUBWF	IR_BitCounter,w
			BTFSC	STATUS,Z
			GOTO	ValidateDataUK103P
			GOTO	GetCurrentBitUK103P_StateRet
GetCurrentBitUK103P_StateHigh01:
			MOVLW	HIGH	_DataPulseLengthL0a
			MOVWF	CompareDataH
			MOVLW	LOW	_DataPulseLengthL0a
			MOVWF	CompareDataL
			CALL	CheckIR_Range
			BTFSS	STATUS,Z
			GOTO	GetCurrentBitUK103P_StateRetEr	; wrong length

			MOVLW	HIGH	_DataPulseLengthL1a
			MOVWF	CompareDataH
			MOVLW	LOW	_DataPulseLengthL1a
			MOVWF	CompareDataL
			CALL	CheckIR_Range
			BTFSC	STATUS,Z
			GOTO	GetCurrentBitUK103P_StateRetEr	; wrong length
; length is ok - current bit is 0
			GOTO	GetCurrentBitUK103P_StateHigh00

;--------------------------------------------------------------------
IR_toDigitSAMSUNG:
; verify first 2 bytes
			MOVLW	HIGH	_KeyPrefix
			SUBWF	IR_DataBuffer+0,w
			BTFSS	STATUS,Z
			GOTO	IR_toDigitErr
			MOVLW	LOW	_KeyPrefix
			SUBWF	IR_DataBuffer+1,w
			BTFSS	STATUS,Z
			GOTO	IR_toDigitErr
; verify second 2 bytes
			MOVLW	HIGH	_Key1
			SUBWF	IR_DataBuffer+2,w
			BTFSS	STATUS,Z
			GOTO	IR_toDigit01
			MOVLW	LOW	_Key1
			SUBWF	IR_DataBuffer+3,w
			BTFSC	STATUS,Z
			RETLW	'1'
IR_toDigit01:
			MOVLW	HIGH	_Key2
			SUBWF	IR_DataBuffer+2,w
			BTFSS	STATUS,Z
			GOTO	IR_toDigit02
			MOVLW	LOW	_Key2
			SUBWF	IR_DataBuffer+3,w
			BTFSC	STATUS,Z
			RETLW	'2'
IR_toDigit02:
			MOVLW	HIGH	_Key3
			SUBWF	IR_DataBuffer+2,w
			BTFSS	STATUS,Z
			GOTO	IR_toDigit03
			MOVLW	LOW	_Key3
			SUBWF	IR_DataBuffer+3,w
			BTFSC	STATUS,Z
			RETLW	'3'
IR_toDigit03:
			MOVLW	HIGH	_Key4
			SUBWF	IR_DataBuffer+2,w
			BTFSS	STATUS,Z
			GOTO	IR_toDigit04
			MOVLW	LOW	_Key4
			SUBWF	IR_DataBuffer+3,w
			BTFSC	STATUS,Z
			RETLW	'4'
IR_toDigit04:
			MOVLW	HIGH	_Key5
			SUBWF	IR_DataBuffer+2,w
			BTFSS	STATUS,Z
			GOTO	IR_toDigit05
			MOVLW	LOW	_Key5
			SUBWF	IR_DataBuffer+3,w
			BTFSC	STATUS,Z
			RETLW	'5'
IR_toDigit05:
			MOVLW	HIGH	_Key6
			SUBWF	IR_DataBuffer+2,w
			BTFSS	STATUS,Z
			GOTO	IR_toDigit06
			MOVLW	LOW	_Key6
			SUBWF	IR_DataBuffer+3,w
			BTFSC	STATUS,Z
			RETLW	'6'
IR_toDigit06:
			MOVLW	HIGH	_Key7
			SUBWF	IR_DataBuffer+2,w
			BTFSS	STATUS,Z
			GOTO	IR_toDigit07
			MOVLW	LOW	_Key7
			SUBWF	IR_DataBuffer+3,w
			BTFSC	STATUS,Z
			RETLW	'7'
IR_toDigit07:
			MOVLW	HIGH	_Key8
			SUBWF	IR_DataBuffer+2,w
			BTFSS	STATUS,Z
			GOTO	IR_toDigit08
			MOVLW	LOW	_Key8
			SUBWF	IR_DataBuffer+3,w
			BTFSC	STATUS,Z
			RETLW	'8'
IR_toDigit08:
			MOVLW	HIGH	_Key9
			SUBWF	IR_DataBuffer+2,w
			BTFSS	STATUS,Z
			GOTO	IR_toDigit09
			MOVLW	LOW	_Key9
			SUBWF	IR_DataBuffer+3,w
			BTFSC	STATUS,Z
			RETLW	'9'
IR_toDigit09:
			MOVLW	HIGH	_Key0
			SUBWF	IR_DataBuffer+2,w
			BTFSS	STATUS,Z
			GOTO	IR_toDigit10
			MOVLW	LOW	_Key0
			SUBWF	IR_DataBuffer+3,w
			BTFSC	STATUS,Z
			RETLW	'0'
IR_toDigit10:
			MOVLW	HIGH	_PowerKey
			SUBWF	IR_DataBuffer+2,w
			BTFSS	STATUS,Z
			GOTO	IR_toDigit11
			MOVLW	LOW	_PowerKey
			SUBWF	IR_DataBuffer+3,w
			BTFSC	STATUS,Z
			RETLW	_Power
IR_toDigit11:
			MOVLW	HIGH	_MuteKey
			SUBWF	IR_DataBuffer+2,w
			BTFSS	STATUS,Z
			GOTO	IR_toDigit12
			MOVLW	LOW	_MuteKey
			SUBWF	IR_DataBuffer+3,w
			BTFSC	STATUS,Z
			RETLW	_Mute
IR_toDigit12:
			MOVLW	HIGH	_VolumeUpKey
			SUBWF	IR_DataBuffer+2,w
			BTFSS	STATUS,Z
			GOTO	IR_toDigit13
			MOVLW	LOW	_VolumeUpKey
			SUBWF	IR_DataBuffer+3,w
			BTFSC	STATUS,Z
			RETLW	_VolumeUp
IR_toDigit13:
			MOVLW	HIGH	_ChannelUpKey
			SUBWF	IR_DataBuffer+2,w
			BTFSS	STATUS,Z
			GOTO	IR_toDigit14
			MOVLW	LOW	_ChannelUpKey
			SUBWF	IR_DataBuffer+3,w
			BTFSC	STATUS,Z
			RETLW	_ChannelUp
IR_toDigit14:
			MOVLW	HIGH	_VolumeDownKey
			SUBWF	IR_DataBuffer+2,w
			BTFSS	STATUS,Z
			GOTO	IR_toDigit15
			MOVLW	LOW	_VolumeDownKey
			SUBWF	IR_DataBuffer+3,w
			BTFSC	STATUS,Z
			RETLW	_VolumeDown
IR_toDigit15:
			MOVLW	HIGH	_ChannelDownKey
			SUBWF	IR_DataBuffer+2,w
			BTFSS	STATUS,Z
			GOTO	IR_toDigit16
			MOVLW	LOW	_ChannelDownKey
			SUBWF	IR_DataBuffer+3,w
			BTFSC	STATUS,Z
			RETLW	_ChannelDown
IR_toDigit16:
			MOVLW	HIGH	_ChannelPlus10_Key
			SUBWF	IR_DataBuffer+2,w
			BTFSS	STATUS,Z
			GOTO	IR_toDigit17
			MOVLW	LOW	_ChannelPlus10_Key
			SUBWF	IR_DataBuffer+3,w
			BTFSC	STATUS,Z
			RETLW	_ChannelPlus10
IR_toDigit17:
			MOVLW	HIGH	_RecallKey
			SUBWF	IR_DataBuffer+2,w
			BTFSS	STATUS,Z
			GOTO	IR_toDigit18
			MOVLW	LOW	_RecallKey
			SUBWF	IR_DataBuffer+3,w
			BTFSC	STATUS,Z
			RETLW	_Recall
IR_toDigit18:
			MOVLW	HIGH	_P_ModeKey
			SUBWF	IR_DataBuffer+2,w
			BTFSS	STATUS,Z
			GOTO	IR_toDigit19
			MOVLW	LOW	_P_ModeKey
			SUBWF	IR_DataBuffer+3,w
			BTFSC	STATUS,Z
			RETLW	_P_Mode
IR_toDigit19:
			MOVLW	HIGH	_ModeDownKey
			SUBWF	IR_DataBuffer+2,w
			BTFSS	STATUS,Z
			GOTO	IR_toDigit20
			MOVLW	LOW	_ModeDownKey
			SUBWF	IR_DataBuffer+3,w
			BTFSC	STATUS,Z
			RETLW	_ModeDown
IR_toDigit20:
			MOVLW	HIGH	_ModeUpKey
			SUBWF	IR_DataBuffer+2,w
			BTFSS	STATUS,Z
			GOTO	IR_toDigit21
			MOVLW	LOW	_ModeUpKey
			SUBWF	IR_DataBuffer+3,w
			BTFSC	STATUS,Z
			RETLW	_ModeUp
IR_toDigit21:
			MOVLW	HIGH	_StdKey
			SUBWF	IR_DataBuffer+2,w
			BTFSS	STATUS,Z
			GOTO	IR_toDigit22
			MOVLW	LOW	_StdKey
			SUBWF	IR_DataBuffer+3,w
			BTFSC	STATUS,Z
			RETLW	_Std
IR_toDigit22:
			MOVLW	HIGH	_SleepKey
			SUBWF	IR_DataBuffer+2,w
			BTFSS	STATUS,Z
			GOTO	IR_toDigit23
			MOVLW	LOW	_SleepKey
			SUBWF	IR_DataBuffer+3,w
			BTFSC	STATUS,Z
			RETLW	_Sleep
IR_toDigit23:
			MOVLW	HIGH	_TV_VideoKey
			SUBWF	IR_DataBuffer+2,w
			BTFSS	STATUS,Z
			GOTO	IR_toDigitErr
			MOVLW	LOW	_TV_VideoKey
			SUBWF	IR_DataBuffer+3,w
			BTFSC	STATUS,Z
			RETLW	_TV_Video
IR_toDigitErr:
			RETLW	0xFF

;--------------------------------------------------------------------
IR_toDigitUK103P:
			MOVLW	0x01
			ANDWF	IR_DataBuffer+0,w
			SUBLW	0x01
			BTFSS	STATUS,Z
			GOTO	IR_toDigitUK103P_Err

			MOVLW	_UK_PowerKey
			SUBWF	IR_DataBuffer+1,w
			BTFSS	STATUS,Z
			GOTO	IR_toDigitUK103P_01
			RETLW	_Power
IR_toDigitUK103P_01:
			MOVLW	_UK_MuteKey
			SUBWF	IR_DataBuffer+1,w
			BTFSS	STATUS,Z
			GOTO	IR_toDigitUK103P_02
			RETLW	_Mute
IR_toDigitUK103P_02:
			MOVLW	_UK_ChannelUpKey
			SUBWF	IR_DataBuffer+1,w
			BTFSS	STATUS,Z
			GOTO	IR_toDigitUK103P_03
			RETLW	_ChannelUp
IR_toDigitUK103P_03:
			MOVLW	_UK_ChannelDownKey
			SUBWF	IR_DataBuffer+1,w
			BTFSS	STATUS,Z
			GOTO	IR_toDigitUK103P_04
			RETLW	_ChannelDown
IR_toDigitUK103P_04:
			MOVLW	_UK_VolumeUpKey
			SUBWF	IR_DataBuffer+1,w
			BTFSS	STATUS,Z
			GOTO	IR_toDigitUK103P_05
			RETLW	_VolumeUp
IR_toDigitUK103P_05:
			MOVLW	_UK_VolumeDownKey
			SUBWF	IR_DataBuffer+1,w
			BTFSS	STATUS,Z
			GOTO	IR_toDigitUK103P_06
			RETLW	_VolumeDown
IR_toDigitUK103P_06:

IR_toDigitUK103P_Err:
			RETLW	0xFF

;--------------------------------------------------------------------
ValidateDataSAMSUNG:
			CALL	IR_toDigitSAMSUNG
			MOVWF	IR_KeyCode
			SUBLW	0xFF
			BTFSC	STATUS,Z
			GOTO	ValidateDataErr		; it's not one of valid buttons
; 
			MOVF	RX_CharsCount,w
			BTFSS	STATUS,Z
			GOTO	ValidateData01
; First character 
			INCF	RX_CharsCount,f
			MOVF	IR_KeyCode,w
			GOTO	ValidateDataRet

ValidateData01:
; got extra characters - ignore them
ValidateData02:
			MOVLW	0xFF	; invalid value
			MOVWF	RX_CharsCount
			GOTO	ValidateDataErr

ValidateDataRet:
; $$$
ValidateDataErr:
			MOVLW	_WaitForStartL
			MOVWF	State
			RETURN

;--------------------------------------------------------------------
ValidateDataUK103P:
; wait for IR to stop
			CALL	SetClearIR_Timeout
			CALL	ClearElapsedTime
; waiting for clear state
WC1:
			CLRWDT
			BTFSS	PORTA,_IR_Data
			CALL	ClearElapsedTime

			CALL	UpdateScreen
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSC	STATUS,Z
			GOTO	WC1_R	; if timeout
			GOTO	WC1
WC1_R:
			CALL	DisplayOff

;	MOVF	IR_DataBuffer+1,w
;	CALL	SetScreenHex
;	MOVLW	0xFF
			CALL	IR_toDigitUK103P
			MOVWF	IR_KeyCode
			SUBLW	0xFF
			BTFSC	STATUS,Z
			GOTO	ValidateDataUK103P_Err		; it's not one of valid buttons
; 
			MOVF	RX_CharsCount,w
			BTFSS	STATUS,Z
			GOTO	ValidateDataUK103P_01
; First character 
			INCF	RX_CharsCount,f
			MOVF	IR_KeyCode,w
			GOTO	ValidateDataUK103P_Ret
ValidateDataUK103P_01:
; got extra characters - ignore them
ValidateDataUK103P_02:
			MOVLW	0xFF	; invalid value
			MOVWF	RX_CharsCount
			GOTO	ValidateDataUK103P_Err

ValidateDataUK103P_Ret:
ValidateDataUK103P_Err:
			MOVLW	_WaitForStartL
			MOVWF	State
			RETURN

;--------------------------------------------------------------------
; 14 clocks (including call)
CounterCheck:
; Compare higher bytes
			MOVLW	HIGH _HighCountValue
			SUBWF	IR_LengthCounterH,w		;
			BTFSS	STATUS,Z
			GOTO	Cmpr_notz1
; Compare lower bytes
			NOP
			MOVLW	LOW _HighCountValue
			SUBWF	IR_LengthCounterL,w		;
Cmpr_notz:
			BTFSS	STATUS,C		;
			GOTO	CC_Exit
			NOP
; Counter is more or equal than max. value
			RETLW	0			;
CC_Exit:
			RETLW	1			;
Cmpr_notz1:
			GOTO	Cmpr_notz

;--------------------------------------------------------------------
_Test_Timeout		EQU	D'100'		;
_Test_TimeoutG		EQU	D'2'		; about 3 seconds
SetTestTimeout:
			MOVLW	_Test_TimeoutG
			MOVWF	TimeoutG
			MOVLW	HIGH	_Test_Timeout
			MOVWF	TimeoutH
			MOVLW	LOW	_Test_Timeout
			MOVWF	TimeoutL
			RETURN
;--------------------------------------------------------------------
_WaitIR_Timeout		EQU	D'1000'		;
_WaitIR_TimeoutG	EQU	D'0'		; about 3 seconds
SetWaitIR_Timeout:
			MOVLW	_WaitIR_TimeoutG
			MOVWF	TimeoutG
			MOVLW	HIGH	_WaitIR_Timeout
			MOVWF	TimeoutH
			MOVLW	LOW	_WaitIR_Timeout
			MOVWF	TimeoutL
			RETURN
;--------------------------------------------------------------------
_ClearIR_Timeout	EQU	D'5000'		;
_ClearIR_TimeoutG	EQU	D'0'		;
SetClearIR_Timeout:
			MOVLW	_ClearIR_TimeoutG
			MOVWF	TimeoutG
			MOVLW	HIGH	_ClearIR_Timeout
			MOVWF	TimeoutH
			MOVLW	LOW	_ClearIR_Timeout
			MOVWF	TimeoutL
			RETURN
;--------------------------------------------------------------------
; Timing: 7 (including CALL)
ClearElapsedTime:
			CLRF	ElapsedTimeG
			CLRF	ElapsedTimeH
			CLRF	ElapsedTimeL
			RETURN

;--------------------------------------------------------------------
; Timing: 9 commands (incl. CALL)
IncElapsedTime:
			INCFSZ	ElapsedTimeL,f
			GOTO	IE0
			INCFSZ	ElapsedTimeH,f
			GOTO	IncElapsedTimeRet
			INCF	ElapsedTimeG,f
			RETURN
IE0:
			GOTO	IncElapsedTimeRet
IncElapsedTimeRet:
			RETURN

;--------------------------------------------------------------------
; 
CheckIR_Range:
			MOVF	CompareDataH,w		;
			SUBWF	IR_LengthCounterH,w		; W:=ElapsedTimeH-nn
			BTFSS	STATUS,C
			GOTO	TE_Exit01		; C=0 if (-) ElapsedTimeH<SpecifiedTimeH
			BTFSS	STATUS,Z
			GOTO	Timeout		; ElapsedTimeH>SpecifiedTimeH
; Compare lower bytes
			MOVF	CompareDataL,W		;
			SUBWF	IR_LengthCounterL,w		;W:=ElapsedTimeL-nn
			BTFSS	STATUS,C		;C=0 of (-) ElapsedTimeL<SpecifiedTimeL
			GOTO	TE_Exit
			GOTO	Timeout

;--------------------------------------------------------------------
; Fixed timing: 25 cycles (incl. CALL)
TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare highest bytes
			MOVF	TimeoutG,w		;
			SUBWF	ElapsedTimeG,w		; W:=ElapsedTimeG-nn
			BTFSS	STATUS,C
			GOTO	TE_ExitG		; C=0 if (-) ElapsedTimeH<SpecifiedTimeH
			BTFSS	STATUS,Z
			GOTO	TE_TimeoutG		; ElapsedTimeH>SpecifiedTimeH
			NOP
; Compare higher bytes
; 18 cycles (incl. CALL)
;TimeoutCheck:
			MOVF	TimeoutH,w		;
			SUBWF	ElapsedTimeH,w		; W:=ElapsedTimeH-nn
			BTFSS	STATUS,C
			GOTO	TE_Exit01		; C=0 if (-) ElapsedTimeH<SpecifiedTimeH
			BTFSC	STATUS,Z
			GOTO	CompareL
			GOTO	Timeout01		; ElapsedTimeH>SpecifiedTimeH
Timeout01:
			GOTO	$+1
			GOTO	Timeout
TE_TimeoutG:
			GOTO	$+1
TE_ExitG:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			NOP
TE_Exit01:
			GOTO	$+1
			GOTO	$+1
			NOP
			GOTO	TE_Exit
CompareL:
; Compare lower bytes
			MOVF	TimeoutL,W		;
			SUBWF	ElapsedTimeL,w		;W:=ElapsedTimeL-nn
			BTFSS	STATUS,C		;C=0 of (-) ElapsedTimeL<SpecifiedTimeL
			GOTO	TE_Exit
			NOP
; If ElapsedTime>Timeout Value then we're here
Timeout:
			NOP
			ANDLW	0x00
			RETURN			; Timeout has been reached
TE_Exit:
			MOVLW	0x01
			IORLW	0x00		; Timeout hasn't been reached
			RETURN

;--------------------------------------------------------------------
ModeIsOutOfRangeError:
			MOVLW	_ModeIsOutOfRangeError
			GOTO	CriticalError
;--------------------------------------------------------------------
; Read data from EEPROM
; in: CurrentMode - valid range [1..9]
LoadDataFromEE:
; check CurrentMode validity
			MOVLW	0x1
			SUBWF	CurrentMode,w
			BTFSS	STATUS,C
			GOTO	ModeIsOutOfRangeError
			MOVLW	_NumberOfModes+1
			SUBWF	CurrentMode,w
			BTFSC	STATUS,C
			GOTO	ModeIsOutOfRangeError
; Calculate starting address of EEPROM
			DECF	CurrentMode,w
			MOVWF	EE_StartAddr
			ADDWF	EE_StartAddr,w
			MOVWF	EE_StartAddr	; *2
			ADDWF	EE_StartAddr,w
			MOVWF	EE_StartAddr	; *4
			ADDWF	EE_StartAddr,w
			MOVWF	EE_StartAddr	; *8

; channel 0
			MOVF	EE_StartAddr,w
			MOVWF	EE_AddressL

			CALL	ReadByteFromEE
			MOVF	EE_DataL,w
			MOVWF	PowerLevel0
; channel 1
			INCF	EE_AddressL,f
			CALL	ReadByteFromEE
			MOVF	EE_DataL,w
			MOVWF	PowerLevel1
; channel 2
			INCF	EE_AddressL,f
			MOVWF	EE_AddressL
			CALL	ReadByteFromEE
			MOVF	EE_DataL,w
			MOVWF	PowerLevel2
; channel 3
			INCF	EE_AddressL,f
			MOVWF	EE_AddressL
			CALL	ReadByteFromEE
			MOVF	EE_DataL,w
			MOVWF	PowerLevel3
; channel 4
			INCF	EE_AddressL,f
			MOVWF	EE_AddressL
			CALL	ReadByteFromEE
			MOVF	EE_DataL,w
			MOVWF	PowerLevel4
; channel 5
			INCF	EE_AddressL,f
			MOVWF	EE_AddressL
			CALL	ReadByteFromEE
			MOVF	EE_DataL,w
			MOVWF	PowerLevel5
; channel 6
			INCF	EE_AddressL,f
			MOVWF	EE_AddressL
			CALL	ReadByteFromEE
			MOVF	EE_DataL,w
			MOVWF	PowerLevel6
			RETURN

;--------------------------------------------------------------------
EnableInterrupts:
			MOVLW	(1<<GIE)|(1<<INTE)
			MOVWF	INTCON
			RETURN

;--------------------------------------------------------------------
DisableInterrupts:
			CLRF	INTCON
			MOVF	INTCON,f
			BTFSC	STATUS,Z
			GOTO	DisableInterrupts
			RETURN

;--------------------------------------------------------------------
;------- Update PortA based on memory mirror cell ------------
UpdatePortA:
			MOVWF	RAMportAtemp
			MOVF	RAMportA,w
			MOVWF	PORTA
			MOVF	RAMportAtemp,w
			RETURN

;--------------------------------------------------------------------
;------- Update PortB based on memory mirror cell ------------
UpdatePortB:
			MOVWF	RAMportBtemp
			MOVF	RAMportB,w
			MOVWF	PORTB
			MOVF	RAMportBtemp,w
			RETURN

;--------------------------------------------------------------------
PowerOnInit:
			CLRF	PORTA		; turn off everything
			CLRF	PORTB		;

#if PIC16C622A
; turn off comparators
			MOVLW	(1<<CM0)|(1<<CM1)|(1<<CM2)
			MOVWF	CMCON
#endif
#if PIC16F877
; configure AN0..AN7 for digital operation
			MOVLW	B'10000110'
			MOVWF	ADCON1
#endif

; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
#if PIC16F877
; configure AN0..AN7 for digital operation
			MOVLW	B'10000110'
			MOVWF	ADCON1
#endif
			MOVLW	_Init_A1
			MOVWF	PORTA	; TRISA		;Set data direction for Port_A
			MOVLW	_Init_B
			MOVWF	PORTB	; TRISB		;Set data direction for Port_B
			BCF	STATUS,RP0
			CLRF	RAMportA
			CLRF	RAMportA
; set interrupt values
			BCF	INTCON,GIE
			CLRWDT
			BSF	STATUS,RP0
; interrupt ob RB0 occurs on falling edge
			MOVLW	(1<<NOT_RBPU)|(1<<PSA)|(1<<PS2)|(1<<PS1)|(1<<PS0)|(1<<T0SE)
			MOVWF	OPTION_REG
			BCF	STATUS,RP0

			MOVLW	LOW	_FlashCounter
			MOVWF	FlashCounterL
			MOVLW	HIGH	_FlashCounter
			MOVWF	FlashCounterH

; reset flag
			MOVLW	(1<<_PowerIsOn)^0xFF
			ANDWF	Flag,f
; set default mode
			MOVLW	0x01
			MOVWF	CurrentMode

			RETURN

#if 1
;--------------------------------------------------------------------
ReturnZero:
			ANDLW	0x00	; set zero flag
			RETURN
			
;--------------------------------------------------------------------
ReturnOne:
			MOVLW	0x01
UpdateZeroFlag:
			IORLW	0x00
			RETURN

;--------------------------------------------------------------------
; 24LC02 command set:
_EE_WRITE		EQU	B'10100000'
_EE_READ		EQU	B'10100001'

; 2048bits/8=256bytes
;_EE_MaxAddress	EQU	0xFF	; length in bytes
_EE_MaxAddress	EQU	0x0F	; actually used only 8 bytes

;--------------------------------------------------------------------
; Read EEPROM Data and verify data integrity
; Read 16 bytes of data
VerifyEE_Data:
			CLRF	EE_AddressL
EE_ReadAllData01:
			CALL	ReadByteFromEE
; here are the data
			MOVF	EE_DataL,w
			MOVWF	PowerLevel
; verify data (read again and compare)
			CALL	ReadByteFromEE
			MOVF	EE_DataL,w
			SUBWF	PowerLevel,w
			BTFSS	STATUS,Z
			GOTO	ReadEE_AllDataErr
; data verified ok
; check for address
; compare lower bytes
			MOVLW	LOW	_EE_MaxAddress
			SUBWF	EE_AddressL,w
			BTFSS	STATUS,Z
			GOTO	EE_ReadAllData02
; maximum address has been reached
			GOTO	EE_ReadAllDataRet
; increment address
EE_ReadAllData02:
			INCF	EE_AddressL,f
			GOTO	EE_ReadAllData01	; continue to process next address
ReadEE_AllDataErr:
			MOVLW	_EEPROM_ReadError
			GOTO	CriticalError
EE_NoAckError:
			MOVLW	_EE_NoAckError
			GOTO	CriticalError
EE_ReadAllDataRet:
			RETURN

;--------------------------------------------------------------------
CriticalError:
			CALL	SetScreenHex
CriticalError00:
			CLRWDT
			CALL	UpdateScreen
; LED flashing
			DECFSZ	FlashCounterL,f
			MOVLW	0xFF
			SUBWF	FlashCounterL,w
			BTFSS	STATUS,Z
			GOTO	CriticalError01
			DECF	FlashCounterH,f
			MOVLW	0xFF
			SUBWF	FlashCounterH,w
			BTFSS	STATUS,Z
			GOTO	CriticalError02
; reload counter
			MOVLW	LOW	_ErrorFlashCounter
			MOVWF	FlashCounterL
			MOVLW	HIGH	_ErrorFlashCounter
			MOVWF	FlashCounterH
; update LED
; $$$
			GOTO	CriticalError03
CriticalError01:
			GOTO	$+1
			GOTO	$+1
			NOP
CriticalError02:
			NOP
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
CriticalError03:

			GOTO	CriticalError00

;--------------------------------------------------------------------
UpdateLED:
			RETURN

;--------------------------------------------------------------------
SetDataDirPICtoEE:
; set data bit for OUT (from the PIC)
			BSF	STATUS,RP0	; select bank 1
			MOVLW	_Init_A2
			MOVWF	PORTA		; TRISA
			BCF	STATUS,RP0	; select bank 0
			RETURN

;--------------------------------------------------------------------
SetDataDirEEtoPIC:
; set data bit for IN (from the EE)
			BSF	STATUS,RP0	; select bank 1
			MOVLW	_Init_A1
			MOVWF	PORTA		; TRISA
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
			RETURN

;--------------------------------------------------------------------
; in: EE_AddressL
; out: EE_DataL
ReadByteFromEE:
			CALL	EE_Start	; start bit

			MOVLW	_EE_WRITE	; "DUMMY WRITE"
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

			MOVLW	_EE_READ	; READ
			CALL	SendEE_Command

			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError

			CALL	SetDataDirEEtoPIC
			CALL	GetEE_Data8
			CALL	CheckEE_Ack	; there's no ACK this time
			CALL	EE_Stop		; stop bit
			RETURN

;--------------------------------------------------------------------
; in: EE_AddressL
;     EE_DataL
WriteByteToEE:
			CALL	EE_Start	; start bit

			MOVLW	_EE_WRITE	; "DUMMY WRITE"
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

			MOVF	EE_DataL,w
			CALL	SendEE_Command
			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError

			CALL	SetDataDirEEtoPIC
			CALL	EE_Stop		; stop bit
			GOTO	Delay10ms

;--------------------------------------------------------------------
Delay10ms:
			CALL	Delay1ms
			CALL	Delay1ms
			CALL	Delay1ms
			CALL	Delay1ms
			CALL	Delay1ms
			CALL	Delay1ms
			CALL	Delay1ms
			CALL	Delay1ms
			CALL	Delay1ms
			GOTO	Delay1ms

;--------------------------------------------------------------------
Delay1ms:
#if CLOCK==D'8000000'
; 2000 cycles
			MOVLW	D'199'
			MOVWF	DelayVal01
Delay1ms1:
			CLRWDT
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			DECFSZ	DelayVal01,f
			GOTO	Delay1ms1	; *10
			NOP

			GOTO	$+1
			GOTO	$+1
#else
	ERROR	"Need corrections"
#endif
			RETURN

;--------------------------------------------------------------------
; out: zero flag is set if OK
CheckEE_Ack:
			BCF	Flag,_Success
			CALL	SetDataDirEEtoPIC
			CALL	EE_SetData

			CALL	EE_SetClock
			BTFSS	PORTA,_EE_SDA
			BSF	Flag,_Success
			CALL	EE_ResetClock
			CALL	SetDataDirPICtoEE
			BTFSC	Flag,_Success
			GOTO	ReturnZero
CheckEE_AckNone:
			MOVLW	0x01	; reset zero flag
			GOTO	UpdateZeroFlag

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

			BTFSC	PORTA,_EE_SDA	; 
			BSF	EE_DataL,0

			CALL	EE_ResetClock

			DECFSZ	ByteCounter,f
			GOTO	GetEE_Data8a
			GOTO	SetDataDirPICtoEE

;--------------------------------------------------------------------
EE_SetData:
			BSF	RAMportA,_EE_SDA
			GOTO	UpdatePortA
;--------------------------------------------------------------------
EE_ResetData:
			BCF	RAMportA,_EE_SDA
			GOTO	UpdatePortA
;--------------------------------------------------------------------
EE_SetClock:
			BSF	RAMportA,_EE_SCL
			CALL	UpdatePortA
			GOTO	EE_Delay

;--------------------------------------------------------------------
EE_ResetClock:
			BCF	RAMportA,_EE_SCL
			CALL	UpdatePortA
			GOTO	EE_Delay

;--------------------------------------------------------------------
#endif

;--------------------------------------------------------------------
GetLED_Digit:
			MOVWF	LED_Digit
;			MOVF	LED_Digit,w		; check for range
			SUBLW	LED_Table1_end-LED_Table1-1
			BTFSS	STATUS,C
			GOTO	LEDerror		; C=0 if (-)
			MOVF	LED_Digit,w
LEDok1:
			MOVWF	Offset
#if COMMON_ANODE
			CALL	LED1
			XORLW	0xFF	
			RETURN
#else
			GOTO	LED1
#endif

LEDerror:		MOVLW	LED_Table1_end-LED_Table1-1 ; last value from table
			GOTO	LEDok1

LED1:
			MOVLW	LOW LED_Table1		;
			ADDWF	Offset,f		; Offset is [00..10h]
			MOVLW	HIGH LED_Table1
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	Offset,w		
LED2:
			MOVWF	PCL			; load computed offset in PCL
LED_Table1:
			RETLW	B'00111111'		; 0	00
			RETLW	B'00000110'		; 1	01
			RETLW	B'01011011'		; 2	02
			RETLW	B'01001111'		; 3	03
			RETLW	B'01100110'		; 4	04
			RETLW	B'01101101'		; 5	05
			RETLW	B'01111101'		; 6	06
			RETLW	B'00100111'		; 7	07
			RETLW	B'01111111'		; 8	08
			RETLW	B'01101111'		; 9	09
			RETLW	B'01110111'		; A	0A
			RETLW	B'01111100'		; b	0B
			RETLW	B'00111001'		; c	0C
			RETLW	B'01011110'		; d	0D
			RETLW	B'01111001'		; e	0E
			RETLW	B'01110001'		; f	0F
			RETLW	B'00000000'		; ' '	10
			RETLW	B'01000000'		; '-'	11
			RETLW	B'01100011'		; 'o' (upper)	12
			RETLW	B'01010100'		; 'n' (lower)	13
			RETLW	B'01110011'		; 'P'		14
			RETLW	B'00110111'		; 'Ï'		15
			RETLW	B'01110110'		; 'H'		16
			RETLW	B'00111110'		; 'U'	17 Out of Range
LED_Table1_end:
_SpaceSign		EQU	10h			; ' '
_MinusSign		EQU	11h			; '-'
_o_Sign			EQU	12h			; 'o'
_n_Sign			EQU	16h			; 'n'
_P_Sign			EQU	15h			; 'U'
_U_Sign			EQU	17h			; 'U'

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

;--------------------------------------------------------------------
SetScreenOff:
		MOVLW	_MinusSign
		CALL	GetLED_Digit
		MOVWF	LED_DataH
		MOVWF	LED_DataL
		RETURN

;--------------------------------------------------------------------
SetScreenDec:
		CALL	Bin2BCD
		MOVWF	BCD_Result
		SWAPF	BCD_Result,w
		ANDLW	0x0F
		CALL	GetLED_Digit
		MOVWF	LED_DataH

		MOVF	BCD_Result,w
		ANDLW	0x0F
		CALL	GetLED_Digit
		MOVWF	LED_DataL
SetScreenRet:		
		RETURN

;--------------------------------------------------------------------
SetScreen4Mode:
		MOVLW	_n_Sign
		CALL	GetLED_Digit
		MOVWF	LED_DataH

; $$$ place verification code here
		MOVF	CurrentMode,w
		ANDLW	0x0F
		CALL	GetLED_Digit
		MOVWF	LED_DataL
		RETURN

;--------------------------------------------------------------------
SetScreen4Program:
		MOVLW	_P_Sign
		CALL	GetLED_Digit
		MOVWF	LED_DataH

; $$$ place verification code here
		MOVF	CurrentMode,w
		ANDLW	0x0F
		CALL	GetLED_Digit
		MOVWF	LED_DataL
		RETURN

;--------------------------------------------------------------------
SetScreenHex:
		MOVWF	PowerLevel

		SWAPF	PowerLevel,w
		ANDLW	0x0F
		CALL	GetLED_Digit
		MOVWF	LED_DataH

		MOVF	PowerLevel,w
		ANDLW	0x0F
		CALL	GetLED_Digit
		MOVWF	LED_DataL
		RETURN

;--------------------------------------------------------------------
DisplayOff:
		CALL	DeselectSegH
		GOTO	DeselectSegL

;--------------------------------------------------------------------
UpdateScreen:
	CLRWDT
		CALL	DeselectSegH
		CALL	DeselectSegL
		BTFSS	Flag,_SelectDigit
		GOTO	UpdateH
; UpdateL:
		BCF	Flag,_SelectDigit
		MOVF	LED_DataL,w
		MOVWF	RAMportB
		CALL	UpdatePortB
		CALL	SelectSegL
		GOTO	UpdateScreenRet
UpdateH:
		BSF	Flag,_SelectDigit
		MOVF	LED_DataH,w
		MOVWF	RAMportB
		CALL	UpdatePortB
		CALL	SelectSegH
UpdateScreenRet:		
		RETURN

;--------------------------------------------------------------------
DeselectSegH:
#if COMMON_ANODE_ACTIVE_LEVEL
			BCF	RAMportA,_SelectSegH
#else
			BSF	RAMportA,_SelectSegH
#endif
			GOTO	UpdatePortA
;--------------------------------------------------------------------
SelectSegH:
#if COMMON_ANODE_ACTIVE_LEVEL
			BSF	RAMportA,_SelectSegH
#else
			BCF	RAMportA,_SelectSegH
#endif
			GOTO	UpdatePortA

;--------------------------------------------------------------------
DeselectSegL:
#if COMMON_ANODE_ACTIVE_LEVEL
			BCF	RAMportA,_SelectSegL
#else
			BSF	RAMportA,_SelectSegL
#endif
			GOTO	UpdatePortA
;--------------------------------------------------------------------
SelectSegL:
#if COMMON_ANODE_ACTIVE_LEVEL
			BSF	RAMportA,_SelectSegL
#else
			BCF	RAMportA,_SelectSegL
#endif
			GOTO	UpdatePortA

;--------------------------------------------------------------------
RS232_Delay2:
; delay full period of required frequency
; for 9.216MHz resonator and 9600 bits/sec
; 1 command=.434027778 mks
; Period T=1000000/9600=104.166mks
#if CLOCK==D'8000000'
; OK
#else
	Error "Different Clock Speed"
#endif
;#if !DEBUG
; period == 208 commands ; 230-32 here (including CALL)
			MOVLW	D'19'	; .22-3
			MOVWF	temp
RS232_Delay2_01:
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			NOP		; 1
			DECFSZ	temp,f	; 3
			GOTO	RS232_Delay2_01	;
			NOP		;

;-2			GOTO	$+1
			GOTO	$+1
;#endif
			RETURN

#if 1
;--------------------------------------------------------------------
; send char to serial port
SendChar:
; software implemented serial communications
			MOVWF	TempChar	; remember value
; assume that TX is 1 initially

; Send 'Start' bit
			ANDLW	0x00
			CALL	TX_Out_

			MOVLW	0x01
			ANDWF	TempChar,w
			CALL	TX_Out_
			MOVLW	0x02
			ANDWF	TempChar,w
			CALL	TX_Out_
			MOVLW	0x04
			ANDWF	TempChar,w
			CALL	TX_Out_
			MOVLW	0x08
			ANDWF	TempChar,w
			CALL	TX_Out_
			MOVLW	0x10
			ANDWF	TempChar,w
			CALL	TX_Out_
			MOVLW	0x20
			ANDWF	TempChar,w
			CALL	TX_Out_
			MOVLW	0x40
			ANDWF	TempChar,w
			CALL	TX_Out_
			MOVLW	0x80
			ANDWF	TempChar,w
			CALL	TX_Out_

; Send 'Stop' bit
			CLRW
			ADDLW	0x01
			CALL	TX_Out_
; set TX back to 1
			MOVF	TempChar,w
			RETURN

;--------------------------------------------------------------------
TX_Out_:
#if T_TX_INVERTED
			BTFSC	STATUS,Z		; *
#else
			BTFSS	STATUS,Z		; *
#endif
			GOTO	TX_OUT01_
			NOP
			BCF	RAMportB,_TX1
			MOVF	RAMportB,w
			MOVWF	PORTB
			GOTO	RS232_Delay2
TX_OUT01_:		
			BSF	RAMportB,_TX1
			MOVF	RAMportB,w
			MOVWF	PORTB
			GOTO	RS232_Delay2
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

			END

