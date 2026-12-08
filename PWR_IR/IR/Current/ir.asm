; Date: 2005-May-02 Rev. A
; <PWR_IR Project - IR (MASTER) PART>
;--------- Project '7-channel IR controlled power regulator' ---------
; 
; Status: looks OK

; Schematics: N/A

; PIC16F628

#define PIC16F628	1

; not fully implemented
#define COMMON_ANODE	1

#define COMMON_ANODE_ACTIVE_LEVEL	0
; 0 if pnp transistors used
; 1 in my test schematics (direct connection to PIC pins)

#define T_TX_INVERTED	0

#define CLOCK	D'8000000'
#define DEBUG	0

;			TITLE	""

			LIST P=16F628
#include <p16f628.inc>        ; processor specific variable definitions
	__CONFIG _CP_ALL & _WDT_ON & _BODEN_ON & _PWRTE_ON & _HS_OSC & _MCLRE_OFF & _LVP_OFF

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
			CALL	DisplayOff
			CALL	StartupDelay
			CALL	VerifyEE_Data

		CALL	ReadModeFromEE
		MOVLW	0x09+1
		SUBWF	CurrentMode,w
		BTFSS	STATUS,C
		GOTO	StartOK	 ; CurrentMode< D'10'
; Invalid value -reset to defaults
		MOVLW	0x01
		MOVWF	CurrentMode
		CALL	WriteModeToEE
		MOVLW	0x00
		CALL	WriteStatusToEE

StartOK:		
		CALL	ReadModeFromEE

		CALL	LoadDataFromEE
		CALL	ReadStatusFromEE
		IORLW	0x00
		BTFSC	STATUS,Z
		GOTO	StartOff
; update outputs
			CALL	DisplayOff
			CALL	SetScreen4Mode
			CALL	LoadDataFromEE

		CALL	SendPowerData
		CALL	Delay50ms
			CALL	SendPowerData
		GOTO	StartNxt
StartOff:
			CALL	DisplayOff
			CALL	SetScreenOff
			CALL	LoadDataFromEE
		GOTO	StartNxt
StartNxt:
;			CALL	EnableInterrupts

			MOVLW	_InitState
			CALL	SetState
;--------------------------------------------------------------------
MainCycle:
			CLRWDT
			CALL	Branch
			GOTO	MainCycle

;--------------------------------------------------------------------
; Fixed Timing: 16 cycles (including CALL)
Branch:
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
_InitState		EQU	0x00
			GOTO	InitState		; 0
_WaitSelectionState	EQU	0x01
			GOTO	WaitSelectionState	; 1
_ProgramModeState	EQU	0x02
			GOTO	ProgramModeState	; 2
BranchTable1_End	EQU	$
_NumberOfStates		EQU	BranchTable1_End-Branch_Table1
BranchError:		
; System error
			MOVLW	_BranchError	; error code
			GOTO	CriticalError
;--------------------------------------------------------------------
SetState:
			MOVWF	State
			RETURN

;--------------------------------------------------------------------
InitState:
#if !DEBUG
;;			CALL	LoadDataFromEE
#endif
;;			CALL	SetScreenOff
;;			CALL	SetZeroPower

			MOVLW	_WaitSelectionState
			CALL	SetState
;			GOTO	InitStateRet
InitStateRet:
			CALL	ClearInterruptCondition
			RETURN

;--------------------------------------------------------------------
WaitSelectionState:
			BTFSS 	Flag,_IntComplete
			GOTO	WaitSelectionState01
#if 0
; test IR reception
		MOVF	IR_Data,w
		CALL	SetScreenHex
		GOTO	WaitSelectionState01R
#endif
; check for _Power
			MOVLW	_Power
			SUBWF	IR_Data,w
			BTFSC	STATUS,Z
			GOTO	WaitSelectionState01a
; check for _P_Mode
			MOVLW	_P_Mode
			SUBWF	IR_Data,w
			BTFSC	STATUS,Z
			GOTO	WaitSelectionState01b
; check for _ChannelUp
			MOVLW	_ChannelUp
			SUBWF	IR_Data,w
			BTFSC	STATUS,Z
			GOTO	WaitSelectionState01c
; check for _ChannelDown
			MOVLW	_ChannelDown
			SUBWF	IR_Data,w
			BTFSC	STATUS,Z
			GOTO	WaitSelectionState01d
; check for '1'..'9' range
			MOVLW	'1'
			SUBWF	IR_Data,w
			BTFSS	STATUS,C
			GOTO	WaitSelectionState01x
			MOVLW	'1'+_NumberOfModes
			SUBWF	IR_Data,w
			BTFSC	STATUS,C
			GOTO	WaitSelectionState01x
; switch directly to required mode
			MOVLW	'0'
			SUBWF	IR_Data,w
			MOVWF	CurrentMode
			CALL	DisplayOff
			CALL	SetScreen4Mode
			CALL	LoadDataFromEE
			CALL	SendPowerData
		MOVLW	0x01
		CALL	WriteStatusToEE
; update EEPROM
		CALL	WriteModeToEE
			GOTO	WaitSelectionState01R
; check next buttons
WaitSelectionState01x:
			GOTO	WaitSelectionState01R
WaitSelectionState01a:
; change power flag
		CALL	ReadStatusFromEE
		IORLW	0x00
		BTFSC	STATUS,Z
		GOTO	WaitSelectionState01aa
; power is ON>OFF
			CALL	DisplayOff
			CALL	SetZeroPower
			CALL	SetScreenOff
; update EEPROM
		CALL	WriteModeToEE
		MOVLW	0x00
		CALL	WriteStatusToEE
			GOTO	WaitSelectionState01R
WaitSelectionState01aa:
; update current status (OFF>ON)
		MOVLW	0x01
		CALL	WriteStatusToEE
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
; update EEPROM
		CALL	WriteModeToEE
			GOTO	WaitSelectionState01R
WaitSelectionState01b:
			MOVLW	_ProgramModeState
			CALL	SetState
			GOTO	WaitSelectionState01R
WaitSelectionState01c:
			CALL	ChannelUpKey
			GOTO	WaitSelectionState01R
WaitSelectionState01d:
			CALL	ChannelDownKey
			GOTO	WaitSelectionState01R
WaitSelectionState01R:
			CALL	ClearInterruptCondition
			GOTO	WaitSelectionStateRet
WaitSelectionState01:
			CALL	RefreshScreen
WaitSelectionStateRet:
			RETURN

;--------------------------------------------------------------------
; in: W
WriteStatusToEE:
		MOVWF	EE_DataL
		MOVLW	_EE_OnOffStatus
		MOVWF	EE_AddressL
		CALL	WriteByteToEE
		RETURN
;--------------------------------------------------------------------
; in: W
ReadStatusFromEE:
		MOVLW	_EE_OnOffStatus
		MOVWF	EE_AddressL
		CALL	ReadByteFromEE
		MOVF	EE_DataL,w
		RETURN

;--------------------------------------------------------------------
; in: CurrentMode
WriteModeToEE:
		MOVLW	_EE_CurrentMode
		MOVWF	EE_AddressL
		MOVF	CurrentMode,w
		MOVWF	EE_DataL
		CALL	WriteByteToEE
			RETURN

;--------------------------------------------------------------------
ReadModeFromEE:
		MOVLW	_EE_CurrentMode
		MOVWF	EE_AddressL
		CALL	ReadByteFromEE
		MOVF	EE_DataL,w
		MOVWF	CurrentMode
		RETURN

;--------------------------------------------------------------------
ProgramModeState:
			CALL	SetScreenOff
			CALL	SetScreen4Program
ProgramModeState01:
; enter light source number
			BTFSS 	Flag,_IntComplete
			GOTO	ProgramModeState01N
; check for '1'..'7' (number of light sources)
			MOVLW	'1'
			SUBWF	IR_Data,w
			BTFSS	STATUS,C
			GOTO	ProgramModeStateFin
			MOVLW	'7'+1
			SUBWF	IR_Data,w
			BTFSC	STATUS,C
			GOTO	ProgramModeStateFin
; channel number verified ok - remember it
			MOVLW	'0'
			SUBWF	IR_Data,w
			MOVWF	Source
; get channel data (power level)
			MOVF	Source,w
		ANDLW	0x0F
		CALL	GetLED_Digit
		MOVWF	LED_DataH
; clear right symbol
		MOVLW	_SpaceSign
		CALL	GetLED_Digit
		MOVWF	LED_DataL

			CALL	ClearInterruptCondition
			GOTO	ProgramModeState02
ProgramModeState01R:
			CALL	ClearInterruptCondition
			GOTO	ProgramModeState01N
ProgramModeState01N:
			CLRWDT
			CALL	RefreshScreen
			GOTO	ProgramModeState01
ProgramModeState02:
; enter power value (first digit)
			BTFSS 	Flag,_IntComplete
			GOTO	ProgramModeState02N
; check for '0'..'9'
			MOVLW	'0'
			SUBWF	IR_Data,w
			BTFSS	STATUS,C
			GOTO	ProgramModeStateFin
			MOVLW	'9'+1
			SUBWF	IR_Data,w
			BTFSC	STATUS,C
			GOTO	ProgramModeStateFin
; first digit of power level verified ok - remember it
			MOVLW	'0'
			SUBWF	IR_Data,w
			MOVWF	Power
#if 0
; display first entered digit
		MOVLW	0x0F
		ANDWF	Power,w
		CALL	GetLED_Digit
		MOVWF	LED_DataH
; clear right symbol
		MOVLW	_SpaceSign
		CALL	GetLED_Digit
		MOVWF	LED_DataL
#endif
			CALL	ClearInterruptCondition
			GOTO	ProgramModeState03
ProgramModeState02R:
			CALL	ClearInterruptCondition
			GOTO	ProgramModeState02N
ProgramModeState02N:
			CLRWDT
			CALL	RefreshScreen
			GOTO	ProgramModeState02
ProgramModeState03:
; enter power value (second digit)
			BTFSS 	Flag,_IntComplete
			GOTO	ProgramModeState03N
; check for '0'..'9'
			MOVLW	'0'
			SUBWF	IR_Data,w
			BTFSS	STATUS,C
			GOTO	ProgramModeStateFin
			MOVLW	'9'+1
			SUBWF	IR_Data,w
			BTFSC	STATUS,C
			GOTO	ProgramModeStateFin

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
			SUBWF	IR_Data,w
			ADDWF	Power,f		; final result is here

		MOVF	Power,w
		CALL	SetScreenDec

; write data to eeprom
			MOVF	CurrentMode,w	; DECF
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
;			CALL	Delay10ms

			CALL	LoadDataFromEE
			CALL	SendPowerData

; continue to program next
			CALL	ClearInterruptCondition
			GOTO	ProgramModeState01
ProgramModeState03R:
			CALL	ClearInterruptCondition
			GOTO	ProgramModeState03N
ProgramModeState03N:
			CLRWDT
			CALL	RefreshScreen
			GOTO	ProgramModeState03
ProgramModeStateFin:
			CALL	ClearInterruptCondition
ProgramModeStateExit:
			MOVLW	_WaitSelectionState
			CALL	SetState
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
		CALL	RefreshScreen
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
; startup delay 100ms
Delay50ms:
			MOVLW	D'5'
			MOVWF	Offset
Delay100ms01:
			CALL	Delay10ms
			DECFSZ	Offset,f
			GOTO	Delay100ms01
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
; Keep WREG and STATUS register
			MOVWF	KeepW
			SWAPF	STATUS,w
			CLRF	STATUS
			MOVWF	KeepSTATUS
;;			MOVF	PCLATH,w
;;			MOVWF	KeepPCLATH
;;			CLRF	PCLATH
; ISR begin
; Disable Interrupts
			BCF	INTCON,GIE	; Disable all interrupts

; turn off the LED
			MOVLW	(1<<_NotSelectSegH)|(1<<_NotSelectSegL)
			IORWF	RAMportA,f
			MOVF	RAMportA,w
			MOVWF	PORTA

			GOTO	GetByteFromMaster
GetByteFromMasterRetI:
			BTFSC	STATUS,Z
			MOVLW	0xFF		; timeout
			MOVWF	IR_Data

; set interrupt complete flag
			BSF 	Flag,_IntComplete
; clear all interrupt flags
			CLRF	INTCON
; restore registers
;;			MOVF	PCLATH,w
;;			MOVWF	PCLATH
			SWAPF	KeepSTATUS,w
			MOVWF	STATUS
			SWAPF	KeepW,f		; restore WREG
			SWAPF	KeepW,w
			RETFIE

;--------------------------------------------------------------------
EnableInterrupts:
; preload TMR0
			MOVLW	0xFF
			MOVWF	TMR0
; enable TMR0 interrupt overflow
			BSF	INTCON,T0IE
			BSF	INTCON,GIE
			RETURN

;--------------------------------------------------------------------
ClearInterruptCondition:
			BCF 	Flag,_IntComplete	; reset flag
			GOTO	EnableInterrupts


#if 1
;--------------------------------------------------------------------
; Get current byte from the serial port
; Z=1 if timeout
_Timeout		EQU	0x3020	; 50ms ? (appx) timeout
_TimeoutG		EQU	0x00	; 0
;--------------------------------------------------------------------
GetByteFromMaster:
; Set timeout value
			MOVLW	_TimeoutG
			MOVWF	TimeoutG
			MOVLW	HIGH	_Timeout
			MOVWF	TimeoutH
			MOVLW	LOW	_Timeout
			MOVWF	TimeoutL
GetByteFromME01:
			CLRWDT
			CALL	CheckRX_Status
			BTFSC	STATUS,Z
			GOTO	GetByteFromME02	; still no data from the master
			GOTO	GetByteFromME03
GetByteFromME02:
; Check timeout
			DECF	TimeoutL,f
			MOVLW	0xFF
			SUBWF	TimeoutL,w
			BTFSS	STATUS,Z
			GOTO	GetByteFromME01	; continue waiting
			DECF	TimeoutH,f
			MOVLW	0xFF
			SUBWF	TimeoutH,w
			BTFSS	STATUS,Z
			GOTO	GetByteFromME01	; continue waiting
			DECF	TimeoutG,f
			MOVLW	0xFF
			SUBWF	TimeoutG,w
			BTFSS	STATUS,Z
			GOTO	GetByteFromME01	; continue waiting
; timeout expired
			MOVLW	0x00
			BSF	STATUS,Z
			GOTO	GetByteFromMEFin
GetByteFromME03:
; get serial data
			GOTO	GetChar
GetChar_Ret:
			BCF	STATUS,Z
;			GOTO	GetByteFromMEFin
GetByteFromMEFin:
			GOTO	GetByteFromMasterRetI
;			RETURN

;--------------------------------------------------------------------
; get character from serial port (IR processed data)
; _IR pin on PORTA
GetChar:
; software implemented communication routines
; check RX line
			CALL	RS232_DelayInt	; RS232_Delay
			CLRF	RX_TempChar
; check RX line
; should be START pulse
			BTFSC	PORTA,_IR
			GOTO	RX_Error_
			CALL	RS232_Delay2R
; Get 8 bits
; 0
			BTFSC	PORTA,_IR
			BSF	RX_TempChar,0
			CALL	RS232_Delay2R
; 1
			BTFSC	PORTA,_IR
			BSF	RX_TempChar,1
			CALL	RS232_Delay2R
; 2
			BTFSC	PORTA,_IR
			BSF	RX_TempChar,2
			CALL	RS232_Delay2R
; 3
			BTFSC	PORTA,_IR
			BSF	RX_TempChar,3
			CALL	RS232_Delay2R
; 4
			BTFSC	PORTA,_IR
			BSF	RX_TempChar,4
			CALL	RS232_Delay2R
; 5
			BTFSC	PORTA,_IR
			BSF	RX_TempChar,5
			CALL	RS232_Delay2R
; 6
			BTFSC	PORTA,_IR
			BSF	RX_TempChar,6
			CALL	RS232_Delay2R
; 7
			BTFSC	PORTA,_IR
			BSF	RX_TempChar,7
			CALL	RS232_Delay2R

#if 1
; Check Stop bit - should be always 1
			BTFSS	PORTA,_IR
			GOTO	RX_Error_
; do nothing
#endif
			MOVF	RX_TempChar,w
			GOTO	GetChar_Ret	; RETURN
RX_Error_:
			MOVLW	0x00
			GOTO	GetChar_Ret	; RETURN

;--------------------------------------------------------------------
CheckRX_Status:
; Zero flag is SET when data is NOT ready
; software implementation
; checks presense of START pulse in this case
			MOVWF	temp
			SWAPF	temp,f
			MOVLW	0x01
			BTFSC	PORTA,_IR
			MOVLW	0x00
			IORLW	0x00		; check for zero
			SWAPF	temp,w		; no flags affected
			RETURN

#endif
;--------------------------------------------------------------------
RS232_DelayInt:
; beginning delay
			MOVLW	D'05'
			MOVWF	temp
			GOTO	$+1
			GOTO	$+1
			NOP
			GOTO	RS232_Delay01

#if CLOCK==D'8000000'
; OK
#else
	Error "Different Clock Speed"
#endif
RS232_Delay:	; 114 commands here (incl. CALL)
;#if !DEBUG
; half period == 104 commands
			MOVLW	D'09'
			MOVWF	temp
RS232_Delay01:
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			NOP		; 1
			DECFSZ	temp,f	; 3
			GOTO	RS232_Delay01	;
			NOP		;

			GOTO	$+1
;#endif
			RETURN

;--------------------------------------------------------------------
RS232_Delay2R:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
;--------------------------------------------------------------------
RS232_Delay2:
; delay full period of required frequency
; for 9.216MHz resonator and 9600 bits/sec
; 1 command=.434027778 mks
; Period T=1000000/9600=104.166mks or 240 commands
#if CLOCK==D'8000000'
; OK
#else
	Error "Different Clock Speed"
#endif
;#if !DEBUG
; period == 208 commands ; 230-32 here (including CALL)
			MOVLW	.22-3
			MOVWF	temp
RS232_Delay2_01:
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			CLRWDT		; 1
			DECFSZ	temp,f	; 3
			GOTO	RS232_Delay2_01	;
			NOP		;

;-2			GOTO	$+1
			GOTO	$+1
;#endif
			RETURN

;--------------------------------------------------------------------
ModeIsOutOfRangeError:
			MOVLW	_ModeIsOutOfRangeError
			GOTO	CriticalError
;--------------------------------------------------------------------
EE_PollingError:
			MOVLW	_EE_PollingError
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
			MOVF	CurrentMode,w	; DECF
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
			CALL	ReadByteFromEE
			MOVF	EE_DataL,w
			MOVWF	PowerLevel2
; channel 3
			INCF	EE_AddressL,f
			CALL	ReadByteFromEE
			MOVF	EE_DataL,w
			MOVWF	PowerLevel3
; channel 4
			INCF	EE_AddressL,f
			CALL	ReadByteFromEE
			MOVF	EE_DataL,w
			MOVWF	PowerLevel4
; channel 5
			INCF	EE_AddressL,f
			CALL	ReadByteFromEE
			MOVF	EE_DataL,w
			MOVWF	PowerLevel5
; channel 6
			INCF	EE_AddressL,f
			CALL	ReadByteFromEE
			MOVF	EE_DataL,w
			MOVWF	PowerLevel6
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
#if PIC16F628
; turn off comparators
			MOVLW	(1<<CM0)|(1<<CM1)|(1<<CM2)
			MOVWF	CMCON
#endif
			CLRF	RAMportA
			CLRF	RAMportB
			MOVLW	(1<<_NotSelectSegH)|(1<<_NotSelectSegL)
			IORWF	RAMportA,f

			MOVF	RAMportA,w
			MOVWF	PORTA		; turn off everything
			CLRF	PORTB		;

; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0

			MOVLW	_Init_A1
			MOVWF	PORTA	; TRISA		; Set data direction for PortA
			MOVLW	_Init_B
			MOVWF	PORTB	; TRISB		; Set data direction for PortB
			BCF	STATUS,RP0
; set interrupt values
			BCF	INTCON,GIE
			CLRWDT
			BSF	STATUS,RP0
; set TMR0 clock source to RA4/T0CKI, high-to-low transition
			MOVLW	(1<<NOT_RBPU)|(1<<PSA)|(1<<PS2)|(1<<PS1)|(1<<PS0)|(1<<T0CS)|(1<<T0SE)
			MOVWF	OPTION_REG
			BCF	STATUS,RP0

			MOVLW	LOW	_FlashCounter
			MOVWF	FlashCounterL
			MOVLW	HIGH	_FlashCounter
			MOVWF	FlashCounterH

; reset flag
			MOVLW	(1<<_PowerIsOn)^0xFF
			ANDWF	Flag,f
			RETURN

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
			CALL	RefreshScreen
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
#if 1
; Polling procedure to check if WRITE command is finished
; polling for a low ACK bit
			MOVLW	D'40'
			MOVWF	PollCounter
Polling:
			CALL	EE_Start	; start bit

			MOVLW	_EE_WRITE	; "DUMMY WRITE"
			CALL	SendEE_Command

			CALL	CheckEE_Ack
			BTFSC	STATUS,Z
			GOTO	PollingOk

			DECFSZ	PollCounter,f
			GOTO	Polling
			GOTO	EE_PollingError
PollingOk:
#endif
			MOVF	EE_DataL,w
			RETURN

;			GOTO	Delay10ms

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
RefreshScreen:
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
		GOTO	RefreshScreenRet
UpdateH:
		BSF	Flag,_SelectDigit
		MOVF	LED_DataH,w
		MOVWF	RAMportB
		CALL	UpdatePortB
		CALL	SelectSegH
RefreshScreenRet:		
		RETURN

;--------------------------------------------------------------------
DeselectSegH:
#if COMMON_ANODE_ACTIVE_LEVEL
			BCF	RAMportA,_NotSelectSegH
#else
			BSF	RAMportA,_NotSelectSegH
#endif
			GOTO	UpdatePortA
;--------------------------------------------------------------------
SelectSegH:
#if COMMON_ANODE_ACTIVE_LEVEL
			BSF	RAMportA,_NotSelectSegH
#else
			BCF	RAMportA,_NotSelectSegH
#endif
			GOTO	UpdatePortA

;--------------------------------------------------------------------
DeselectSegL:
#if COMMON_ANODE_ACTIVE_LEVEL
			BCF	RAMportA,_NotSelectSegL
#else
			BSF	RAMportA,_NotSelectSegL
#endif
			GOTO	UpdatePortA
;--------------------------------------------------------------------
SelectSegL:
#if COMMON_ANODE_ACTIVE_LEVEL
			BSF	RAMportA,_NotSelectSegL
#else
			BCF	RAMportA,_NotSelectSegL
#endif
			GOTO	UpdatePortA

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
; $$$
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

