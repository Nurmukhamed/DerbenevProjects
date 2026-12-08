;Date: 06-Jan-1999 16:00 Rev. A
;----- Project 'PIC 16F84 Programmer' -----
;
; F=
; Notes:

_ClkIn          equ     .8000000         ; Input Clock Frequency is 8 Mhz
_BaudRate       set     .2400            ; Baud Rate (bits per second) is
; .2400 is maximum for .3580000Hz resonator

	TITLE	"PIC 16F84 Programmer"
	LIST P=16F84

	INCLUDE	"PicReg.equ"
 	INCLUDE	"Ram.asm"
	INCLUDE	"Pins.asm"
	INCLUDE "Const.asm"

_ResetVector	set	00h
_IntVector	set	04h

TRUE	equ	1
FALSE	equ	0

DEBUG_MODE	set	TRUE
	ORG	_ResetVector
	CALL	PowerOnInit
	CALL	InitSerialPort
	GOTO	Start

	ORG	_IntVector
	goto    Interrupt

;--------------------- Main program ---------------------------------
Start:
;--------- Debug -------------------
; if (DEBUG_MODE)
; call aa
MainCycle:
	CALL	GetCommand		; get command from PC
	CALL	DoCommand

	GOTO	MainCycle

;-------------- Get a command from PC ---------------
GetCommand:
	CLRF	RxCounter
	MOVLW	DataBuf
	MOVWF	FSR	
	BTFSC	Flag,_AdvancedMode
	GOTO	WaitForCurrentByte
; ClearBuffer:
ClrBuf:
	CLRF	INDF0
	INCF	FSR,f
	MOVLW	DataBuf+_DataBufLength
	SUBWF	FSR,w
	BTFSS	STATUS,C
	GOTO	ClrBuf	

	MOVLW	DataBuf
	MOVWF	FSR	

WaitForCurrentByte:
	CALL	WaitForChar
	BTFSC	_FrameErr
	GOTO	RxError
	MOVWF	INDF0
	BTFSC	Flag,_AdvancedMode
	GOTO	ParseCommand
	
	INCF	RxCounter,w
	SUBLW	_DataBufLength		;.6
	BTFSC	STATUS,C
	GOTO	GC1
	GOTO	CommandBufOverflowError
GC1:
	INCF	RxCounter,f
	MOVLW	_CR
	SUBWF	INDF0,w		; is this CR symbol?
	BTFSS	STATUS,Z
	GOTO	GC2
	GOTO	ParseCommand
GC2:
	INCF	FSR,f
	GOTO	WaitForCurrentByte
RxError:
	CALL	RedLEDon
	CALL	Delay10ms
	CALL	RedLEDoff
	GOTO	WaitForCurrentByte

;---------------------------------------------------------------------------
ParseCommand:
		MOVLW	DataBuf+0
		MOVWF	FSR
		BTFSC	Flag,_AdvancedMode
		GOTO	ParseAdvancedCommands
		MOVLW	'A'
		SUBWF	INDF0,w
		BTFSS	STATUS,Z
		GOTO	Parse1
		MOVLW	_SetAdvancedMode
		GOTO	ParseRet
Parse1:
		MOVLW	'E'
		SUBWF	INDF0,w
		BTFSC	STATUS,Z
		GOTO	DoCom_E
		MOVLW	'V'
		SUBWF	INDF0,w
		BTFSC	STATUS,Z
		GOTO	DoCom_V
		MOVLW	'R'
		SUBWF	INDF0,w
		BTFSC	STATUS,Z
		GOTO	DoCom_R
		MOVLW	'P'
		SUBWF	INDF0,w
		BTFSC	STATUS,Z
		GOTO	DoCom_P
		GOTO	ParseError

ParseRet:
		MOVWF	CommandCode		
		RETURN
DoCom_E:
		INCF	FSR,f
		MOVLW	'0'
		SUBWF	INDF0,w
		BTFSS	STATUS,Z
		GOTO	DoC_E1
		MOVLW	_EchoOff
		GOTO	ParseRet
DoC_E1:
		MOVLW	'1'
		SUBWF	INDF0,w
		BTFSS	STATUS,Z
		GOTO	DoC_E2
		MOVLW	_EchoOn
		GOTO	ParseRet
DoC_E2:
		GOTO	ParseError
DoCom_V:
		MOVLW	_DisplayVersionInfo
		GOTO	ParseRet
DoCom_R:
		INCF	FSR,f
		MOVLW	'D'
		SUBWF	INDF0,w
		BTFSS	STATUS,Z
		GOTO	DoC_R1
		MOVLW	_ReadDataArea
		GOTO	ParseRet
DoC_R1:
		MOVLW	'P'
		SUBWF	INDF0,w
		BTFSS	STATUS,Z
		GOTO	DoC_R2
		MOVLW	_ReadProgArea
		GOTO	ParseRet
DoC_R2:
		MOVLW	'F'
		SUBWF	INDF0,w
		BTFSS	STATUS,Z
		GOTO	DoC_R3
		MOVLW	_ReadFusesArea
		GOTO	ParseRet
DoC_R3:
		MOVLW	'M'
		SUBWF	INDF0,w
		BTFSS	STATUS,Z
		GOTO	DoC_R4
		MOVLW	_RemoveProtection
		GOTO	ParseRet
DoC_R4:
		GOTO	ParseError
ParseError:	
		CALL	SendParseError
		GOTO	GetCommand
DoCom_P:
		INCF	FSR,f
		MOVLW	'D'
		SUBWF	INDF0,w
		BTFSS	STATUS,Z
		GOTO	DoC_P1
		MOVLW	_ProgramDataArea
		GOTO	ParseRet
DoC_P1:
		MOVLW	'C'
		SUBWF	INDF0,w
		BTFSS	STATUS,Z
		GOTO	DoC_P2
		MOVLW	_ProgramProgArea
		GOTO	ParseRet
DoC_P2:
		MOVLW	'F'
		SUBWF	INDF0,w
		BTFSS	STATUS,Z
		GOTO	DoC_P3
		MOVLW	_ProgramFusesArea
		GOTO	ParseRet
DoC_P3:
		GOTO	ParseError

ParseAdvancedCommands:
 IF 0
;-----------------------------------------------
		MOVLW	'A'
		SUBWF	INDF0,w
		BTFSS	STATUS,Z
		GOTO	Pa1
		MOVLW	_SetA
		GOTO	ParseRet
Pa1:		
		MOVLW	'a'
		SUBWF	INDF0,w
		BTFSS	STATUS,Z
		GOTO	Pa2
		MOVLW	_ResetA
		GOTO	ParseRet
Pa2:		
		MOVLW	'B'
		SUBWF	INDF0,w
		BTFSS	STATUS,Z
		GOTO	Pa3
		MOVLW	_SetB
		GOTO	ParseRet
Pa3:		
		MOVLW	'b'
		SUBWF	INDF0,w
		BTFSS	STATUS,Z
		GOTO	Pa4
		MOVLW	_ResetB
		GOTO	ParseRet
Pa4:		
		MOVLW	'C'
		SUBWF	INDF0,w
		BTFSS	STATUS,Z
		GOTO	Pa5
		MOVLW	_SetC
		GOTO	ParseRet
Pa5:		
		MOVLW	'c'
		SUBWF	INDF0,w
		BTFSS	STATUS,Z
		GOTO	Pa6
		MOVLW	_ResetC
		GOTO	ParseRet
Pa6:
		MOVLW	'D'
		SUBWF	INDF0,w
		BTFSS	STATUS,Z
		GOTO	Pa7
		MOVLW	_SetD
		GOTO	ParseRet
Pa7:		
		MOVLW	'd'
		SUBWF	INDF0,w
		BTFSS	STATUS,Z
		GOTO	Pa8
		MOVLW	_ResetD
		GOTO	ParseRet
Pa8:		
		MOVLW	'E'
		SUBWF	INDF0,w
		BTFSS	STATUS,Z
		GOTO	Pa9
		MOVLW	_SetE
		GOTO	ParseRet
Pa9:
		MOVLW	'e'
		SUBWF	INDF0,w
		BTFSS	STATUS,Z
		GOTO	Pa10
		MOVLW	_ResetE
		GOTO	ParseRet
Pa10:
		MOVLW	'R'
		SUBWF	INDF0,w
		BTFSS	STATUS,Z
		GOTO	Pa11
		MOVLW	_SetReadMode
		GOTO	ParseRet
Pa11:		
		MOVLW	'W'
		SUBWF	INDF0,w
		BTFSS	STATUS,Z
		GOTO	Pa12
		MOVLW	_SetWriteMode
		GOTO	ParseRet
Pa12:		
		MOVLW	'G'
		SUBWF	INDF0,w
		BTFSS	STATUS,Z
		GOTO	Pa13
		MOVLW	_ReadPin
		GOTO	ParseRet
Pa13:
;-----------------------------------------------
 ENDIF
		MOVLW	_QuitAdvancedMode
		GOTO	ParseRet
;		GOTO	ParseError
;----------------------------------------------------------------
DoCommand:
		GOTO	Branch
;-------------- Branch - go to specified state ---------------------
Branch:
		MOVLW	_MaxNumberOfStates+1	;number of states
		SUBWF	CommandCode,w			;W:=State-nn
		BTFSC	STATUS,C
		GOTO	CriticalError		;C=0 if (-)
		MOVF	CommandCode,w
		MOVWF	Offset

		MOVLW	LOW Branch_Table1	;
		ADDWF	Offset,f		; Offset is [00..10h]
		MOVLW	HIGH Branch_Table1
		BTFSC	STATUS,C
		ADDLW	1
		MOVWF	PCLATH
		MOVF	Offset,w		
		MOVWF	PCL			; load computed offset in PCL
Branch_Table1:

_EchoOff		EQU	0
			GOTO	EchoOff			;0
_EchoOn			EQU	1
			GOTO	EchoOn			;1
_ReadProgArea		EQU	2
			GOTO	ReadProgArea		;2
_ReadDataArea		EQU	3
			GOTO	ReadDataArea		;3
_ReadFusesArea		EQU	4
			GOTO	ReadFusesArea		;4
_SetAdvancedMode	EQU	5
			GOTO	SetAdvancedMode		;5
_ProgramProgArea	EQU	6
			GOTO	ProgramProgArea		;6
_ProgramDataArea	EQU	7
			GOTO	ProgramDataArea		;7
_ProgramFusesArea	EQU	8
			GOTO	ProgramFusesArea	;8
_RemoveProtection	EQU	9
			GOTO	RemoveProtection	;9
_DisplayVersionInfo	EQU	.10
			GOTO	DisplayVersionInfo	;10
_SetA			EQU	.11
			GOTO	SetA			;11
_ResetA			EQU	.12
			GOTO	ResetA			;12
_SetB			EQU	.13
			GOTO	SetB			;13
_ResetB			EQU	.14
			GOTO	ResetB			;14
_SetC			EQU	.15
			GOTO	Set_C			;15
_ResetC			EQU	.16
			GOTO	ResetC			;16
_SetD			EQU	.17
			GOTO	ResetD			;18
_ResetD			EQU	.18
			GOTO	ResetD			;
_SetE			EQU	.19
			GOTO	SetA			;
_ResetE			EQU	.20
			GOTO	ResetA			;
_SetReadMode		EQU	.21
			GOTO	SetReadMode		;
_SetWriteMode		EQU	.22
			GOTO	SetWriteMode		;
_ReadPin		EQU	.23
			GOTO	ReadPin			;
_QuitAdvancedMode	EQU	.24
			GOTO	QuitAdvancedMode	;

_MaxNumberOfStates	EQU	.24
;----------------------------------------------------------------
EchoOff:
		BCF	Flag,_Echo
		CALL	SendOK
		RETURN

;----------------------------------------------------------------
EchoOn:
		BSF	Flag,_Echo
		CALL	SendOK
		RETURN

;----------------------------------------------------------------
ReadProgArea:
		CALL	RedLEDon
		CALL	GreenLEDon
		
;----- Read program code area -----
		CALL	SetProgramMode

; send data counter value
		MOVLW	LOW _ProgramDataRange
		CALL	RS232_PutChar1
		MOVLW	HIGH _ProgramDataRange
		CALL	RS232_PutChar1

		CALL	ClearCheckSum
		CALL	ClearAddressCounter
ReadProgAreaCycle:
;------------
		CALL	ReadDataFromProgramMemory

		CALL	SendDataToPC
		CALL	CheckSumAdd

		CALL	IncAddress
		CALL	IncAddressCounter

		MOVF	AddressCounterH,w
		SUBLW	(HIGH _ProgramDataRange)-1
		BTFSC	STATUS,C
		GOTO	ReadProgAreaCycle
		
		CALL	FinishProgramMode

		CALL	RedLEDoff
		CALL	GreenLEDoff

		CALL	SendChecksumToPC
		CALL	SendOK
		RETURN

;----------------------------------------------------------------
ReadDataArea:
		CALL	RedLEDon
		CALL	GreenLEDon
		
;----- Read data area -----
		CALL	SetProgramMode
		CALL	SetMemAddr		

; send data counter value
		MOVLW	LOW _MemoryDataRange
		CALL	RS232_PutChar1
		MOVLW	HIGH _MemoryDataRange
		CALL	RS232_PutChar1

		CALL	ClearCheckSum

		CALL	ClearAddressCounter
ReadDataAreaCycle:
		CALL	ReadDataFromDataMemory
		
		CALL	CheckSumAdd

		CLRF	ReadDataH
; only 8 bits are valid
		CALL	SendDataToPC

		CALL	IncAddress
		CALL	IncAddressCounter

		MOVF	AddressCounterL,w
		SUBLW	(LOW _MemoryDataRange)-1
		BTFSC	STATUS,C
		GOTO	ReadDataAreaCycle

;-------------------------
		CALL	FinishProgramMode
		CALL	RedLEDoff
		CALL	GreenLEDoff

		CALL	SendChecksumToPC
		CALL	SendOK
		RETURN

;----------------------------------------------------------------
ReadFusesArea:
		CALL	RedLEDon
		CALL	GreenLEDon

		CALL	ClearCheckSum
		CALL	SetProgramMode
; Read Configuration Words
		MOVLW	.0
		MOVWF	DataH
		MOVLW	.0
		MOVWF	DataL
		CALL	LoadConfiguration	; sets the address 2000h
; increment to the address 2007H
		CALL	IncAddress	; 1
		CALL	IncAddress	; 2
		CALL	IncAddress	; 3
		CALL	IncAddress	; 4
		CALL	IncAddress	; 5
		CALL	IncAddress	; 6
		CALL	IncAddress	; 7

		CALL	ReadDataFromProgramMemory

		CALL	CheckSumAdd

		CALL	SendDataToPC

		CALL	FinishProgramMode

		CALL	RedLEDoff
		CALL	GreenLEDoff

		CALL	SendChecksumToPC
		GOTO	SendOK

;-------------------------------------------------------
ClearCheckSum:
		CLRF	CheckSumH
		CLRF	CheckSumL
		RETURN

;--- CheckSum:=CheckSum+ReadData
CheckSumAdd:
		MOVF	ReadDataL,w	; Checksum calculations
		ADDWF	CheckSumL,f
		BTFSC	STATUS,C
		INCF	CheckSumH,f
		MOVF	ReadDataH,w
		ADDWF	CheckSumH,f
		RETURN

SendDataToPC:
		MOVF	ReadDataL,w
		CALL	RS232_PutChar1
		MOVF	ReadDataH,w
		CALL	RS232_PutChar1
		RETURN

SendChecksumToPC:
		MOVF	CheckSumL,w
		CALL	RS232_PutChar1
		MOVF	CheckSumH,w
		GOTO	RS232_PutChar1

ClearAddressCounter:
		CLRF	AddressCounterH
		CLRF	AddressCounterL
		RETURN
IncAddressCounter:
		INCF	AddressCounterL,f
		BTFSC	STATUS,Z
		INCF	AddressCounterH,f

		RETURN

;----------------------------------------------------------------
SetAdvancedMode:
		BSF	Flag,_AdvancedMode
		RETURN

;----------------------------------------------------------------
SetMemAddr:
		CALL	LoadConfiguration	; sets the address 2000h
		CLRF	Offset
IncA:
		CALL	IncAddress
		DECFSZ	Offset,f
		GOTO	IncA
		RETURN
;----------------------------------------------------------------
ProgramProgArea:
		BCF	Flag,_ProgramDataAreaFlag
ProgramRoutine:
		CALL	RedLEDon
		CALL	GreenLEDoff

		CALL	SetProgramMode
		
		BTFSS	Flag,_ProgramDataAreaFlag
		GOTO	ProgProgArea0
		CALL	SetMemAddr
ProgProgArea0:
		CALL	SendCheckByteOk
		CALL	WaitForChar
		BTFSS	_FrameErr
		GOTO	ProgProgrArea1
		CALL	CommunicationError
		GOTO	ErrorWhileProgramming
ProgProgrArea1:
		MOVWF	AddressCounterL

		CALL	WaitForChar
		BTFSS	_FrameErr
		GOTO	ProgProgrArea2
		CALL	CommunicationError
		GOTO	ErrorWhileProgramming
ProgProgrArea2:
		MOVWF	AddressCounterH
		GOTO	ProgramProgAreaCycle1
ProgramProgAreaCycle:
; send CheckByte to PC
		CALL	SendCheckByteOk		; Programming successful
ProgramProgAreaCycle1:
		CALL	WaitForChar
		BTFSS	_FrameErr
		GOTO	ProgProgrArea3
		CALL	CommunicationError
		GOTO	ErrorWhileProgramming
ProgProgrArea3:
		MOVWF	DataL
		CALL	WaitForChar
		BTFSS	_FrameErr
		GOTO	ProgProgrArea4
		CALL	CommunicationError
		GOTO	ErrorWhileProgramming
ProgProgrArea4:
		MOVWF	DataH
		BTFSC	Flag,_ProgramDataAreaFlag
		CLRF	DataH

		BTFSS	Flag,_ProgramDataAreaFlag
		CALL	LoadDataForProgramMemory
		BTFSC	Flag,_ProgramDataAreaFlag
		CALL	LoadDataForDataMemory

		CALL	BeginProgramming	
		CALL	Delay10ms

;------------
		BTFSS	Flag,_ProgramDataAreaFlag
		CALL	ReadDataFromProgramMemory
		BTFSC	Flag,_ProgramDataAreaFlag
		CALL	ReadDataFromDataMemory

		BTFSC	Flag,_ProgramDataAreaFlag
		CLRF	ReadDataH

		MOVF	ReadDataH,w
		SUBWF	DataH,w
		BTFSS	STATUS,Z
		GOTO	ProgFailed
		MOVF	ReadDataL,w
		SUBWF	DataL,w
		BTFSS	STATUS,Z
		GOTO	ProgFailed

		CALL	IncAddress

		DECFSZ	AddressCounterL,f
PrgNext:
		GOTO	ProgramProgAreaCycle
		MOVF	AddressCounterH,f
		BTFSC	STATUS,Z
		GOTO	ProgrammingFinished
		DECF	AddressCounterH,f
		GOTO	PrgNext

ProgrammingFinished:
		CALL	FinishProgramMode
		CALL	RedLEDoff
		CALL	SendOK
		RETURN
ProgFailed:
; send CheckByte to PC
		CALL	SendCheckByteError		; Programming failed
		CALL	CannotProgramError
		GOTO	ErrorWhileProgramming
ErrorWhileProgramming:
		CALL	FinishProgramMode
		CALL	RedLEDon
		RETURN

;----------------------------------------------------------------
ProgramDataArea:
		CALL	BulkEraseDataMemory
		BSF	Flag,_ProgramDataAreaFlag
		GOTO	ProgramRoutine

;----------------------------------------------------------------
ProgramFusesArea:
		CALL	RedLEDon
		CALL	GreenLEDoff

		CALL	SetProgramMode
		CALL	LoadConfiguration	; sets the address 2000h

;ProgFusesArea0:
		CALL	SendCheckByteOk
		CALL	WaitForChar
		BTFSS	_FrameErr
		GOTO	ProgFusesArea1
		CALL	CommunicationError
		GOTO	ErrorWhileProgramming
ProgFusesArea1:
		MOVWF	AddressCounterL

		CALL	WaitForChar
		BTFSS	_FrameErr
		GOTO	ProgFusesArea2
		CALL	CommunicationError
		GOTO	ErrorWhileProgramming
ProgFusesArea2:
		MOVWF	AddressCounterH

		CALL	WaitForChar
		BTFSS	_FrameErr
		GOTO	ProgFusesArea3
		CALL	CommunicationError
		GOTO	ErrorWhileProgramming
ProgFusesArea3:
		MOVWF	ProgFlagsL

		CALL	WaitForChar
		BTFSS	_FrameErr
		GOTO	ProgFusesArea4
		CALL	CommunicationError
		GOTO	ErrorWhileProgramming
ProgFusesArea4:
		MOVWF	ProgFlagsH
		GOTO	ProgramFusesAreaCycle1
ProgramFusesAreaCycle:
; send CheckByte to PC
		CALL	SendCheckByteOk		; Programming successful
ProgramFusesAreaCycle1:
		CALL	WaitForChar
		BTFSS	_FrameErr
		GOTO	ProgFusesArea5
		CALL	CommunicationError
		GOTO	ErrorWhileProgramming
ProgFusesArea5:
		MOVWF	DataL
		CALL	WaitForChar
		BTFSS	_FrameErr
		GOTO	ProgFusesArea6
		CALL	CommunicationError
		GOTO	ErrorWhileProgramming
ProgFusesArea6:
		MOVWF	DataH
		MOVF	AddressCounterL,w
		SUBLW	.4			;	check for ID locations
		BTFSS	STATUS,C
		GOTO	SkipIDlocations
; Programming ID locations
; 11 1111 1000 bbbb is recommended value
		MOVLW	0FFh
		MOVWF	DataH
		MOVLW	00Fh
		ANDWF	DataL,f
		MOVLW	80h
		IORWF	DataL,f
		

SkipIDlocations:
		BTFSS	ProgFlagsL,0			; check bit 0
		GOTO	SkipThisCell
		CALL	LoadDataForProgramMemory
		CALL	BeginProgramming	
		CALL	Delay10ms
		CALL	ReadDataFromProgramMemory
		MOVF	ReadDataH,w
		SUBWF	DataH,w
		BTFSS	STATUS,Z
		GOTO	ProgFailed
		MOVF	ReadDataL,w
		SUBWF	DataL,w
		BTFSS	STATUS,Z
		GOTO	ProgFailed
SkipThisCell:
;------------
		CALL	IncAddress

		DECFSZ	AddressCounterL,f
PrgFusesNext:
		GOTO	ProgramFusesAreaCycle
		MOVF	AddressCounterH,f
		BTFSC	STATUS,Z
		GOTO	ProgrammingFusesFinished
		DECF	AddressCounterH,f
		GOTO	PrgFusesNext
	GOTO	ProgrammingFinished
ProgrammingFusesFinished:
		CALL	FinishProgramMode
		CALL	RedLEDoff
		CALL	SendOK
		RETURN
;ProgFailed:
; send CheckByte to PC
;		MOVLW	_CheckByteError		; Programming failed
;		CALL	RS232_PutChar1
;		CALL	CannotProgramError
;		GOTO	ErrorWhileProgramming
;ErrorWhileProgramming:
;		CALL	FinishProgramMode
;		CALL	RedLEDon
;		RETURN

;----------------------------------------------------------------
RemoveProtection:
		CALL	DoRemoveProtection
		CALL	SendOK
		RETURN

;----------------------------------------------------------------
SetA:
		BSF	Port_B,_Vss
		RETURN
;----------------------------------------------------------------
ResetA:
		BCF	Port_B,_Vss
		RETURN
;----------------------------------------------------------------
SetB:
		BSF	Port_B,_Vdd
		RETURN
;----------------------------------------------------------------
ResetB:
		BCF	Port_B,_Vdd
		RETURN
;----------------------------------------------------------------
Set_C:
		BCF	Port_B,_ProgVoltage 	; Active is LOW level
		RETURN
;----------------------------------------------------------------
ResetC:
		BSF	Port_B,_ProgVoltage	; Active is LOW level
		RETURN
;----------------------------------------------------------------
SetD:
		BSF	Port_B,_ProgrData
		RETURN
;----------------------------------------------------------------
ResetD:
		BCF	Port_B,_ProgrData
		RETURN
;----------------------------------------------------------------
SetE:
		BSF	Port_B,_ProgrClock
		RETURN
;----------------------------------------------------------------
ResetE:
		BCF	Port_B,_ProgrClock
		RETURN
;----------------------------------------------------------------
SetReadMode:				; for Reading from PIC
;		BSF	STATUS,RP0
;		BSF	TRISB,_ProgrData
;		BCF	STATUS,RP0
		RETURN
;----------------------------------------------------------------
SetWriteMode:				; for writing to PIC
;		BSF	STATUS,RP0
;		BCF	TRISB,_ProgrData
;		BCF	STATUS,RP0
		RETURN
;----------------------------------------------------------------
ReadPin:
;		CLRW
;		BTFSC	Port_B,_ProgrData
;		IORLW	1
;		CALL	RS232_PutChar1
		RETURN
;----------------------------------------------------------------
QuitAdvancedMode:
		BCF	Flag,_AdvancedMode
		RETURN

;----------------------------------------------------------------
DisplayVersionInfo:
		MOVLW	'v'
		CALL	RS232_PutChar1
		MOVLW	'1'
		CALL	RS232_PutChar1
		MOVLW	'.'
		CALL	RS232_PutChar1
		MOVLW	'0'
		CALL	RS232_PutChar1
		MOVLW	'0'
		CALL	RS232_PutChar1
		MOVLW	'/'
		CALL	RS232_PutChar1
		MOVLW	'1'
		CALL	RS232_PutChar1
		MOVLW	'9'
		CALL	RS232_PutChar1
		MOVLW	'9'
		CALL	RS232_PutChar1
		MOVLW	'8'
		CALL	RS232_PutChar1
		RETURN

;----------------------------------------------------------------
GetByteFromPC:
	MOVLW	DataBuf
	MOVWF	FSR
GetByte0:
	CALL	WaitForChar
	BTFSS	_FrameErr
	GOTO	GetData2
	BSF	Flag,_RxError
	CALL	GetDataRxError
	GOTO	GetByte0
GetData2:
	MOVF	RxReg,w
	MOVWF	INDF0		; Current received byte
	RETURN

;WrongDataError:
;	MOVLW	_WrongDataError
;	GOTO	SendError

GetDataRxError:
	MOVLW	_GetDataRxError
	GOTO	SendError

CommunicationError:
	MOVLW	_CommunicationError
	GOTO	SendError

;CheckSumError:
;	MOVLW	_CheckSumError
;	GOTO	SendError

;AddressError:
;	MOVLW	_AddressError
;	GOTO	SendError

CannotProgramError:
	MOVLW	_CannotProgramError
	GOTO	SendError

CommandBufOverflowError:
	MOVLW	_CommandBufOverflowError
	GOTO	SendError

SendCriticalError:
	MOVLW	_CriticalError
	GOTO	SendError

SendParseError:
	MOVLW	_ParseError
	GOTO	SendError
	
;----------------------------------------------------------------
SendError:
		MOVWF	ErrorCode
		MOVLW	'E'
		CALL	RS232_PutChar1
		MOVLW	'r'
		CALL	RS232_PutChar1
		MOVLW	'r'
;		CALL	RS232_PutChar1
;		MOVLW	'o'
;		CALL	RS232_PutChar1
;		MOVLW	'r'
;		CALL	RS232_PutChar1
		MOVLW	' '
		CALL	RS232_PutChar1
		MOVF	ErrorCode,w
		ADDLW	'0'
		CALL	RS232_PutChar1
;		MOVLW	_CR
;		CALL	RS232_PutChar1
		RETURN

;----------------------------------------------------------------
SendOK:
		MOVLW	'O'
		CALL	RS232_PutChar1
		MOVLW	'k'
		CALL	RS232_PutChar1
;		MOVLW	_CR
;		CALL	RS232_PutChar1
		RETURN

;----------------------------------------------------------------
DoRemoveProtection:	; Remove code protection (all information is erased!)
	CALL	SetProgramMode
		MOVLW	0FFH
		MOVWF	DataH
		MOVLW	0FFh	; code protect bit	(10h?)
		MOVWF	DataL
		CALL	LoadConfiguration	; sets the address 2000h
; increment to the address 2007H
		CALL	IncAddress	; 1
		CALL	IncAddress	; 2
		CALL	IncAddress	; 3
		CALL	IncAddress	; 4
		CALL	IncAddress	; 5
		CALL	IncAddress	; 6
		CALL	IncAddress	; 7
		MOVLW	B'00000001'
		MOVWF	CommandWord
		CALL	SendCommand2PIC
		MOVLW	B'00000111'
		MOVWF	CommandWord
		CALL	SendCommand2PIC
		CALL	BeginProgramming
		CALL	Delay10ms
		MOVLW	B'00000001'
		MOVWF	CommandWord
		CALL	SendCommand2PIC
		MOVLW	B'00000111'
		MOVWF	CommandWord
		CALL	SendCommand2PIC
; place verification procedure here ..
	CALL	FinishProgramMode
		RETURN

;----------------------------------------------------------------
LoadConfiguration:
		MOVLW	B'00000000'
		GOTO	LoadData1
;----------------------------------------------------------------
LoadDataForDataMemory:
		MOVLW	B'00000011'
		GOTO	LoadData1

;----------------------------------------------------------------
LoadDataForProgramMemory:
		MOVLW	B'00000010'
LoadData1:
		MOVWF	CommandWord
		CALL	SendCommand2PIC
		CALL	SendData2PIC
		RETURN
;----------------------------------------------------------------
ReadDataFromProgramMemory:
		MOVLW	B'00000100'
		GOTO	SendCommand
;----------------------------------------------------------------
ReadDataFromDataMemory:
		MOVLW	B'00000101'
SendCommand:
		MOVWF	CommandWord
		CALL	SendCommand2PIC
		CALL	ReadDataFromPIC
		RETURN

;----------------------------------------------------------------
BeginProgramming:
		MOVLW	B'00001000'
SendCommand1:
		MOVWF	CommandWord
		GOTO	SendCommand2PIC
;		RETURN

;----------------------------------------------------------------
IncAddress:
		MOVLW	B'00000110'
		GOTO	SendCommand1

;----------------------------------------------------------------
BulkEraseDataMemory:
		CALL	SetProgramMode
		MOVLW	0FFh
		MOVWF	DataH
		MOVWF	DataL
		CALL	LoadDataForDataMemory
		MOVLW	B'00001011'
		CALL	SendCommand1
		CALL	BeginProgramming	
		CALL	Delay10ms
		CALL	FinishProgramMode
		RETURN

;----------------------------------------------------------------
SetProgramMode:
		BSF	RAMportB,_ProgVoltage	; Active LOW
		CALL	UpdatePortB
		BSF	RAMportB,_Vss
		CALL	UpdatePortB
		BSF	RAMportB,_Vdd
		CALL	UpdatePortB
		BCF	RAMportB,_ProgrClock
		CALL	UpdatePortB
		BCF	RAMportB,_ProgrData
		CALL	UpdatePortB
		BCF	RAMportB,_ProgVoltage	; set programming voltage (Active LOW)
		CALL	UpdatePortB
		RETURN

;----------------------------------------------------------------
FinishProgramMode:
		BSF	RAMportB,_ProgVoltage	; Active LOW
		CALL	UpdatePortB
		BCF	RAMportB,_ProgrData
		CALL	UpdatePortB
		BCF	RAMportB,_ProgrClock
		CALL	UpdatePortB
		BCF	RAMportB,_Vdd
		CALL	UpdatePortB
		BCF	RAMportB,_Vss
		CALL	UpdatePortB
		RETURN

;----------------------------------------------------------------
SendCommand2PIC:
; in: CommandWord (6 bits xxx543210)
		BSF	Port_B,_ProgrClock
		BCF	Port_B,_ProgrData
		BTFSC	CommandWord,0
		BSF	Port_B,_ProgrData
		BCF	Port_B,_ProgrClock	; latch bit 0 of command

		BSF	Port_B,_ProgrClock
		BCF	Port_B,_ProgrData
		BTFSC	CommandWord,1
		BSF	Port_B,_ProgrData
		BCF	Port_B,_ProgrClock	; latch bit 1 of command
		
		BSF	Port_B,_ProgrClock
		BCF	Port_B,_ProgrData
		BTFSC	CommandWord,2
		BSF	Port_B,_ProgrData
		BCF	Port_B,_ProgrClock	; latch bit 2 of command

		BSF	Port_B,_ProgrClock
		BCF	Port_B,_ProgrData
		BTFSC	CommandWord,3
		BSF	Port_B,_ProgrData
		BCF	Port_B,_ProgrClock	; latch bit 3 of command

		BSF	Port_B,_ProgrClock
		BCF	Port_B,_ProgrData
		BTFSC	CommandWord,4
		BSF	Port_B,_ProgrData
		BCF	Port_B,_ProgrClock	; latch bit 4 of command

		BSF	Port_B,_ProgrClock
		BCF	Port_B,_ProgrData
		BTFSC	CommandWord,5
		BSF	Port_B,_ProgrData
		BCF	Port_B,_ProgrClock	; latch bit 5 of command

		BCF	RAMportB,_ProgrClock
		CALL	UpdatePortB
		BCF	RAMportB,_ProgrData
		CALL	UpdatePortB
		RETURN

;----------------------------------------------------------------
SendData2PIC:
; in: DataH,DataL (14 bits of data)
		BSF	Port_B,_ProgrClock
		BCF	Port_B,_ProgrData
		BCF	Port_B,_ProgrClock	; latch 0

		MOVF	DataH,w
		MOVWF	DataTempH
		MOVF	DataL,w
		MOVWF	DataTempL

		MOVLW	.14
		MOVWF	BitCounter

SendData2PicCycle:
		BSF	Port_B,_ProgrClock

		BCF	Port_B,_ProgrData
		BTFSC	DataTempL,0
		BSF	Port_B,_ProgrData

		BCF	Port_B,_ProgrClock	; latch bit 0 of data

		BCF	STATUS,C		; clear carry
		RRF	DataTempH,f
		RRF	DataTempL,f

		DECFSZ	BitCounter,f
		GOTO	SendData2PicCycle
		
		BSF	Port_B,_ProgrClock
		BCF	Port_B,_ProgrData
		BCF	Port_B,_ProgrClock	; latch 0

		BCF	RAMportB,_ProgrClock
		CALL	UpdatePortB
		BCF	RAMportB,_ProgrData
		CALL	UpdatePortB
		RETURN
;----------------------------------------------------------------
ReadDataFromPIC:
; Out: ReadDataH,ReadDataL (14 bits of data)
		BSF	Port_B,_ProgrClock
		BCF	Port_B,_ProgrData
		BCF	Port_B,_ProgrClock	; latch 0

; Reprogram PIC for Input Data
		BSF	STATUS,RP0
;		MOVLW	_Init_B1
;		MOVWF	TRISB		;Set data direction for Port_B
		BSF	TRISB,_ProgrData
		BCF	STATUS,RP0

		CLRF	DataTempH
		CLRF	DataTempL

		MOVLW	.14
		MOVWF	BitCounter

ReadDataFromPicCycle:
		BCF	STATUS,C		; clear carry
		RRF	DataTempH,f
		RRF	DataTempL,f

		BSF	Port_B,_ProgrClock
		BTFSC	Port_B,_ProgrData
		BSF	DataTempH,5
		BCF	Port_B,_ProgrClock	; latch bit 0 of data


		DECFSZ	BitCounter,f
		GOTO	ReadDataFromPicCycle

; Reprogram PIC for Output Data
		BSF	STATUS,RP0
;		MOVLW	_Init_B0
;		MOVWF	TRISB		;Set data direction for Port_B
		BCF	TRISB,_ProgrData
		BCF	STATUS,RP0

		BSF	Port_B,_ProgrClock
		BCF	Port_B,_ProgrClock	; latch 0

		BCF	RAMportB,_ProgrClock
		CALL	UpdatePortB
		BCF	RAMportB,_ProgrData
		CALL	UpdatePortB

		MOVF	DataTempH,w
		MOVWF	ReadDataH
		MOVF	DataTempL,w
		MOVWF	ReadDataL
		RETURN

;----------------------------------------------------------------
CriticalError:
		CALL	PowerOnInit
		CALL	InitSerialPort
CriticalError1:
		CALL	RedLEDtoggle
		CALL	SendCriticalError
		GOTO	CriticalError1
;----------------- Initialization on power-on -------------------
PowerOnInit:
;Set Bank 0 (00h-7fh)
		BCF	STATUS,RP1
		BCF	STATUS,RP0

;Set Bank 1 (80h -ffh)
		BSF	Port_B,_ProgVoltage	; Active LOW
		BSF	STATUS,RP0
		MOVLW	_Init_A
		MOVWF	TRISA		;Set data direction for Port_A
		MOVLW	_Init_B0
		MOVWF	TRISB		;Set data direction for Port_B
		BCF	STATUS,RP0
		BSF	Port_B,_ProgVoltage	; Active LOW

		BSF	RAMportB,_ProgVoltage	; Active LOW
		BCF	RAMportB,_ProgrData
		BCF	RAMportB,_ProgrClock
		BCF	RAMportB,_Vdd
		BCF	RAMportB,_Vss
		CALL	UpdatePortB
		CLRF	Flag
		RETURN

;--------------------------------------------------------------------		
RedLEDon:
		BSF	RAMportB,_RedLEDon	; light red LED on
		CALL	UpdatePortB
		RETURN

;----------------------------------------------------------------------
RedLEDoff:
		BCF	RAMportB,_RedLEDon	; light red LED off
		CALL	UpdatePortB
		RETURN

;--------------------------------------------------------------------		
GreenLEDon:
		BSF	RAMportB,_GreenLEDon	; green LED on
		CALL	UpdatePortB
		RETURN

;----------------------------------------------------------------------
GreenLEDoff:
		BCF	RAMportB,_GreenLEDon	; green LED off
		CALL	UpdatePortB
		RETURN

;----------------------------------------------------------------------
GreenLEDtoggle:
		BTFSS	RAMportB,_GreenLEDon
		GOTO	GreenLEDset
		CALL	GreenLEDoff
		GOTO	GLT1
GreenLEDset:
		CALL	GreenLEDon
GLT1:
		RETURN

RedLEDtoggle:
		BTFSS	RAMportB,_RedLEDon
		GOTO	RedLEDset
		CALL	RedLEDoff
		GOTO	RLT1
RedLEDset:
		CALL	RedLEDon
RLT1:
		RETURN

;-------------- Update port A using memory mirror copy ------------
UpdatePortA:
		MOVWF	RAMportTemp
		MOVF	RAMportA,w
		MOVWF	Port_A
		MOVF	RAMportTemp,w
		RETURN

;-------------- Update port B using memory mirror copy ------------
UpdatePortB:
		MOVWF	RAMportTemp
		MOVF	RAMportB,w
		MOVWF	Port_B
		MOVF	RAMportTemp,w
		RETURN

;-----------------------------------------------------------------------------
Delay10ms:
	MOVLW	.200
	MOVWF	DelayValue
Dl1:	CALL	Delay50mks
	DECFSZ	DelayValue,f
	GOTO	Dl1
	RETURN

;-----------------------------------------------------------------------------
Delay50mks:
	CALL	Delay10mks
	CALL	Delay10mks
	CALL	Delay10mks
	CALL	Delay10mks
	CALL	Delay10mks
	RETURN

;-----------------------------------------------------------------------------
Delay10mks:
	NOP
	NOP
	NOP
	NOP

	NOP
	NOP
	NOP
	NOP

	NOP
	NOP
	NOP
	NOP

	NOP
	NOP
	NOP
	NOP

	NOP
	NOP
	NOP
	RETURN

;-----------------------------------------------------------------------------
; Serial data format:
;  01234567
; 0xxxxxxxx1
; 0-Start bit (log 0=+12V)
; 1-Stop bit (log 1=-12V)

;----------------------------- Serial port routines --------------------------
;- Derived from AN555 
;	TITLE           "RS232 Communications : Half Duplex : PIC16C8x"
;	SUBTITLE        "Software Implementation : Interrupt Driven"
;  Description :
;               Half Duplex RS-232 Mode Is implemented in Software.
;               Both Reception & Transmission are Interrupt driven
;               Only 1 peripheral (RTCC) used for both transmission & reception
;               RTCC is used for both timing generation (for bit transmission & bit polling)
;               and Start Bit Detection in reception mode.
;               This is explained in more detail in the Interrupt Subroutine.
;               Programmable Baud Rate (speed depnding on Input Clock Freq.), programmable
;               #of bits, Parity enable/disable, odd/even parity is implemented.
;                       Parity & Framing errors are detected on Reception
;
;                               RS-232 Parameters
;
;The RS-232 Parameters are defined as shown below:
;
;               _ClkIn          :       Input Clock Frequency of the processor
;                                       (NOTE : RC Clock Mode Is Not Suggested due to wide variations)
;               _BaudRate       :       Desired Baud Rate. Any valid value can be used.
;                                       The highest Baud Rate achievable depends on Input Clock Freq.
;                                       300 to 4800 Baud was tested using 4 Mhz Input Clock
;                                       300 to 19200 Baud was tested using 10 Mhz Input Clock
;                                       Higher rates can be obtained using higher Input Clock Frequencies.
;                                       Once the _BaudRate & _ClkIn are specified the program
;                                       automatically selectes all the appropiate timings
;               _DataBits       :       Can specify 1 to 8 Bits.
;               _StopBits       :       Limited to 1 Stop Bit. Must set it to 1.
;               _PARITY_ENABLE  :       Parity Enable Flag. Set it to TRUE or FALSE. If PARITY
;                                       is used, then set it to TRUE, else FALSE. See "_ODD_PARITY" flag
;                                       description below
;               _ODD_PARITY     :       Set it to TRUE or FALSE. If TRUE, then ODD PARITY is used, else
;                                       EVEN Parity Scheme is used.
;                                       This Flag is ignored if _PARITY_ENABLE is set to FALSE.
;                
;
;  Usage :
;               An example is given in the main program on how to Receive & Transmit Data
;               In the example, the processor waits until a command is received. The command is interpreted
;               as the A/D Channel Number of PIC16C71. Upon reception of a command, the desired A/D channel
;               is selected and after A/D conversion, the 8 Bit A/D data is transmitted back to the Host.
;
;                       The RS-232 Control/Status Reg's bits are explained below :
;
;       "SerialStatus"          : RS-232 Status/Control Register
;
;       Bit 0   :       _txmtProgress   (1 if transmission in progress, 0 if transmission is complete)
;                                       After a byte is transmitted by calling "PutChar" function, the
;                                       user's code can poll this bit to check if transmission is complete.
;                                       This bit is reset after the STOP bit has been transmitted
;       Bit 1   :       _txmtEnable     Set this bit to 1 on initialization to enable transmission.
;                                       This bit can be used to Abort a transmission while the transmitter
;                                       is in progress (i.e when _txmtProgress = 1)
;       Bit 2   :       _rcvProgress    Indicates that the receiver is in middle of reception.It is reset when
;                                       a byte is received.
;       Bit 3   :       _rcvOver        This bit indicates the completion of Reception of a Byte. The user's
;                                       code can poll this bit after calling "GetChar" function. Once "GetChar"
;                                       function is called, this bit is 1 and is set to 0 after reception of
;                                       a complete byte (parity bit if enabled & stop bit)
;       Bit 4   :       _ParityErr      A 1 indicates Parity Error on Reception (for both even & odd parity) 
;       Bit 5   :       _FrameErr       A 1 indicates Framing Error On Reception
;
;       Bit 6   :       _unused_        Unimplemented Bit
;
;       Bit 7   :       _parityBit      The 9 th bit of transmission or reception (status of PARITY bit
;                                       if parity is enabled)
;
;       To Transmit A Byte Of Data :
;                       1) Make sure _txmtProgress & _rcvOver bits are cleared
;                       2) Load TxReg with data to be transmitted
;                       3) CALL  PutChar function                   
;
;       To Receive A Byte Of Data :
;                       1) Make sure _txmtProgress & _rcvOver bits are cleared
;                       2) CALL GetChar function
;                       3) The received Byte is in TxReg after _rcvOver bit is cleared
;
;
;
;       Program:          RS232.ASM 
;       Revision Date:   
;	                  May 17,1994 Scott Fink    (Rev 2)
;	                        	Corrected 7 bit and parity operation, corrected stop bit generation, corrected
;                       		receive prescaler settings.  Protected against inadvertant WDT reset.
;                         1-16-97      Compatibility with MPASMWIN 1.40

;			July-26-1998	Deleted RTS/CTS functionality

;*********************************************************************************************************
;                               Setup RS-232 Parameters
;*********************************************************************************************************

_DataBits       set     .8               ; 8 bit data, can be 1 to 8
_StopBits       set     .1               ; 1 Stop Bit, 2 Stop Bits is not implemented

#define _PARITY_ENABLE  FALSE           ; NO Parity
#define _ODD_PARITY     FALSE           ; EVEN Parity, if Parity enabled

;*****************************************************************************************
;				RS-232 Header File
;   PIC16C6X/7X/8X
;*****************************************************************************************

_ClkOut		equ	(_ClkIn >> 2)		; Instruction Cycle Freq = CLKIN/4 
;

_CyclesPerBit	set	(_ClkOut/_BaudRate)
_tempCompute	set	(_CyclesPerBit >> 8)
;
;*****************************************************************************************
;		Auto Generation Of Prescaler & Rtcc Values
;   Computed during Assembly Time
;*****************************************************************************************

;  At first set Default values for RtccPrescale & RtccPreLoad
;
RtccPrescale	set	0
RtccPreLoad	set	_CyclesPerBit
UsePrescale	set	FALSE

 if (_tempCompute >= 1)
RtccPrescale	set	0
RtccPreLoad	set	(_CyclesPerBit >> 1)

UsePrescale	set	TRUE
 endif

 if (_tempCompute >= .2)
RtccPrescale	set	1
RtccPreLoad	set	(_CyclesPerBit >> 2)
 endif

 if (_tempCompute >= .4)
RtccPrescale	set	2
RtccPreLoad	set	(_CyclesPerBit >> 3)
 endif

 if (_tempCompute >= .8)
RtccPrescale	set	3
RtccPreLoad	set	(_CyclesPerBit >> 4)
 endif


 if (_tempCompute >= .16)
RtccPrescale	set	4
RtccPreLoad	set	(_CyclesPerBit >> 5)
 endif


 if (_tempCompute >= .32)
RtccPrescale	set	5
RtccPreLoad	set	(_CyclesPerBit >> 6)
 endif

 
 if (_tempCompute >= .64)
RtccPrescale	set	6
RtccPreLoad	set	(_CyclesPerBit >> 7)
 endif


 if   (_tempCompute >= .128)
RtccPrescale	set	7
RtccPreLoad	set	(_CyclesPerBit >> 8)
 endif

;
     if( (RtccPrescale == 0) && (RtccPreLoad < .60))
		messg	"Warning : Baud Rate May Be Too High For This Input Clock"
     endif
;
; Compute RTCC & Presclaer Values For 1.5 Times the Baud Rate for Start Bit Detection
;

_SBitCycles	set	(_ClkOut/_BaudRate) + ((_ClkOut/2)/_BaudRate)
_tempCompute	set	(_SBitCycles >> 8)

_BIT1_INIT	set	08
SBitPrescale	set	0
SBitRtccLoad	set	_SBitCycles


 if (_tempCompute >= 1)
SBitPrescale	set	0
SBitRtccLoad	set	(_SBitCycles >> 1)
_BIT1_INIT	set	0
 endif

 if (_tempCompute >= 2)
SBitPrescale	set	1
SBitRtccLoad	set	(_SBitCycles >> 2)
 endif

 if (_tempCompute >= 4)
SBitPrescale	set	2
SBitRtccLoad	set	(_SBitCycles >> 3)
 endif

 if (_tempCompute >= 8)
SBitPrescale	set	3
SBitRtccLoad	set	(_SBitCycles >> 4)
 endif


 if (_tempCompute >= .16)
SBitPrescale	set	4
SBitRtccLoad	set	(_SBitCycles >> 5)
 endif


 if (_tempCompute >= .32)
SBitPrescale	set	5
SBitRtccLoad	set	(_SBitCycles >> 6)
 endif


 if (_tempCompute >= .64)
SBitPrescale	set	6
SBitRtccLoad	set	(_SBitCycles >> 7)
 endif


 if   (_tempCompute >= .128)
SBitPrescale	set	7
SBitRtccLoad	set	(_SBitCycles >> 8)
 endif

    

;
;*****************************************************************************************
;
#define	_Cycle_Offset1	.24			;account for interrupt latency, call time

LOAD_RTCC	MACRO	Mode, K, Prescale

    if(UsePrescale == 0 && Mode == 0)
	movlw	-K + _Cycle_Offset1
    else
	movlw	-K + (_Cycle_Offset1 >> (Prescale+1))  ; Re Load RTCC init value + INT Latency Offset
    endif
	movwf	TMR0		; Note that Prescaler is cleared when RTCC is written

		ENDM
;*****************************************************************************************

;***************************************************************************************************

_OPTION_SBIT	set	0x38		; Increment on Ext Clock (falling edge), for START Bit Detect

  if UsePrescale
_OPTION_INIT	set	0x00		; Prescaler is used depending on Input Clock & Baud Rate
  else
_OPTION_INIT	set	0x0F
  endif

;*********************************************************************************************************
;                               RS-232 Routines
;;*********************************************************************************************************
;                               Interrupt Service Routine
;
; Only RTCC Inturrupt Is used. RTCC Inturrupt is used as timing for Serial Port Receive & Transmit
; Since RS-232 is implemented only as a Half Duplex System, The RTCC is shared by both Receive &
; Transmit Modules.
;       Transmission :
;                       RTCC is setup for Internal Clock increments and interrupt is generated when
;                       RTCC overflows. Prescaler is assigned, depending on The INPUT CLOCK & the
;                       desired BAUD RATE.
;       Reception :
;                       When put in receive mode, RTCC is setup for external clock mode (FALLING EDGE)
;                       and preloaded with 0xFF. When a Falling Edge is detected on RTCC Pin, RTCC 
;                       rolls over and an Interrupt is generated (thus Start Bit Detect). Once the start
;                       bit is detected, RTCC is changed to INTERNAL CLOCK mode and RTCC is preloaded
;                       with a certain value for regular timing interrupts to Poll RTCC Pin (i.e RX pin). 
;
;*********************************************************************************************************

Interrupt:
	btfss   INTCON,RTI_Flag
	retfie                          ; other interrupt, simply return & enable GIE
;
; Save Status On INT : WREG & STATUS Regs
;
	movwf   SaveWReg
	swapf   STATUS,W               ; affects no STATUS bits : Only way OUT to save STATUS Reg ?????
	movwf   SaveStatus
;
	btfsc   _txmtProgress
	goto    _TxmtNextBit            ; Txmt Next Bit
	btfsc   _rcvProgress
	goto    _RcvNextBit             ; Receive Next Bit
	goto    _SBitDetected           ; Must be start Bit     
;
RestoreIntStatus:
	swapf   SaveStatus,W
	movwf   STATUS                 ; restore STATUS Reg
	swapf   SaveWReg, F             ; save WREG
	swapf   SaveWReg,W              ; restore WREG
	bcf     INTCON,RTI_Flag
	retfie
;
;*********************************************************************************************************
;  
;  
;
; Configure TX Pin as output, make sure TX Pin Comes up in high state on Reset
; Configure, RX_Pin (RTCC pin) as Input, which is used to poll data on reception
;
;  Program Memory :     9 locations
;  Cycles         :     10
;*********************************************************************************************************
						
InitSerialPort:
	clrf    SerialStatus
	return
;
;*********************************************************************************************************

;*********************************************************************************************************
;				PutChar Function
;
;	Function to transmit A Byte Of Data
;	Before calling this routine, load the Byte to be transmitted into TxReg
;	Make sure _txmtProgress & _rcvOver bits (in Status Reg) are cleared before
;	calling this routine
;
;  Program Memory :	6 locations (10 locations if PARITY is Used)
;  Cycles	  :	8 (13 if PARITY is Used)
;
;*********************************************************************************************************
RS232_PutChar:
	bsf	_txmtEnable			; enable transmission
	bsf	_txmtProgress

	movlw	_DataBits+1
	movwf	BitCount
	movlw	1
	movwf	ExtraBitCount	

	decf	BitCount,f

	call	_TxmtStartBit
	bsf	INTCON,RTI_En				; Enable RTCC Overflow INT
	retfie					; return with _GIE Bit Set

SendCheckByteError:
	MOVLW	_CheckByteError
	GOTO	RS232_PutChar1
SendCheckByteOk:
	MOVLW	_CheckByteOk
RS232_PutChar1:
	MOVWF	temp1
	movwf   TxReg
	call    RS232_PutChar
	btfsc   _txmtProgress
	goto    $-1                     ; Loop Until Transmission Over, User Can Perform Other Jobs
	MOVF	temp1,w
	RETURN
;
;*********************************************************************************************************
;			Internal Subroutine
; entered from Interrupt Service Routine when Start Bit Is detected.
;
;  Program Memory :   30 locations  (38 locations if PARITY is used)
;  Cycles	  :   15 Worst Case
;
;*********************************************************************************************************

_TxmtNextBit:
	bcf	STATUS,RP0
	LOAD_RTCC  0,RtccPreLoad, RtccPrescale	; Macro to reload RTCC

	movf	BitCount, F			;done with data xmission?
	btfsc	STATUS,Z
	goto	_ParityOrStop			;yes, do parity or stop bit

	decf	BitCount, F
	goto	_NextTxmtBit			;no, send another

_ParityOrStop:
	movf	ExtraBitCount,f			;check if sending stop bit
	btfsc	STATUS,Z
	goto	DoneTxmt
	decf 	ExtraBitCount,f

_StopBit:
	bsf	RAMportB,_TX				; STOP Bit is High
	CALL	UpdatePortB
	goto	RestoreIntStatus
;	goto	DoneTxmt

_NextTxmtBit:
	bsf	STATUS,C
	rrf	TxReg, F
	btfss	STATUS,C
        bcf	RAMportB,_TX
	CALL	UpdatePortB
	btfsc	STATUS,C
	bsf	RAMportB,_TX
	CALL	UpdatePortB

	btfss	_txmtEnable
	bsf	INTCON,RTI_En				; disable further interrupts, Transmission Aborted

	goto	RestoreIntStatus

DoneTxmt
	bsf	RAMportB,_TX				;STOP Bit is High
	CALL	UpdatePortB
	bcf	INTCON,RTI_En				;disable further interrupts
	bcf	_txmtProgress			;indicates end of xmission
	goto	RestoreIntStatus
;
;*********************************************************************************************************
;			Internal Subroutine
; entered from Interrupt Service Routine when Start Bit Is detected.
;
;  Program Memory :	9 locations
;  Cycles	  :	10
;
;*********************************************************************************************************
_TxmtStartBit:
	bcf	STATUS,RP0
	clrf	TMR0
	clrwdt
	bsf	STATUS,RP0
	movlw	07h
	movwf	OPTIONREG
	bcf	STATUS,RP0
	clrf	TMR0
	bsf	STATUS,RP0
	movlw	0Fh
	movwf	OPTIONREG
	clrwdt
	movlw	(_OPTION_INIT | RtccPrescale)
	movwf	OPTIONREG				; Set Option Reg Located In Page 1
	bcf	STATUS,RP0				; make sure to select Page 0
	bcf	RAMportB,_TX				; Send Start Bit
	CALL	UpdatePortB
	movlw	-RtccPreLoad			; Prepare for Timing Interrupt
	movwf	TMR0
	bcf	INTCON,RTI_Flag
	return

;*****************************************************************************************
;			GetChar Function
;  Receives a Byte Of Data
;		When reception is complete, _rcvOver Bit is cleared
;		The received data is in RxReg
;
;  Program Memory :	15 locations (17 locations if PARITY is used)
;  Cycles	  :	16 (18 if PARITY is USED)
;
;*****************************************************************************************
GetChar:
	bcf	STATUS,RP0
	bsf	_rcvOver		; Enable Reception, this bit gets reset on Byte Rcv Complete

	movlw	_DataBits+1
	movwf	BitCount
	movlw	1
	movwf	ExtraBitCount	

        clrf	RxReg
	bcf	_FrameErr
        bcf	_ParityErr	     ; Init Parity & Framing Errors
	clrf	TMR0
	clrwdt
	bsf	STATUS,RP0
	movlw	07h
	movwf	OPTIONREG
	bcf	STATUS,RP0
	clrf	TMR0
	bsf	STATUS,RP0
	movlw	0Fh
	movwf	OPTIONREG
	clrwdt
        movlw	_OPTION_SBIT	     ; Inc On Ext Clk Falling Edge
	movwf	OPTIONREG		     ; Set Option Reg Located In Page 1
	bcf	STATUS,RP0		     ; make sure to select Page 0
	movlw	0xFF
	movwf	TMR0		     ; A Start Bit will roll over RTCC & Gen INT
	bcf	INTCON,RTI_Flag
	bsf	INTCON,RTI_En		     ; Enable RTCC Interrupt
	retfie			     ; Enable Global Interrupt

WaitForChar:
	CALL	SendEchoChar
 IF (DEBUG_MODE)
  MOVLW	55h
  MOVWF	RxReg
  BCF   _txmtProgress		;
  RETURN
 ENDIF	
		BCF	Flag,_RxError
	btfsc   _txmtProgress		;
	GOTO	$-1
	btfsc   _rcvOver                ; _rcvOver Gets Cleared when a Byte Is Received (in RxReg)
	GOTO	$-1
	call    GetChar                 ; wait for a byte reception
	btfsc   _rcvOver                ; _rcvOver Gets Cleared when a Byte Is Received (in RxReg)
	GOTO	$-1

	MOVF	RxReg,w
	MOVWF	LastReceivedChar
	BCF	Flag,_EchoSent
	RETURN
SendEchoChar:
	BTFSC	Flag,_EchoSent
	RETURN
	BSF	Flag,_EchoSent
	MOVWF	TempChar
	MOVF	LastReceivedChar,w
	BTFSC	Flag,_Echo
	CALL	RS232_PutChar1
	MOVF	TempChar,w
	RETURN

;*****************************************************************************************
;			Internal Subroutine
; entered from Interrupt Service Routine when Start Bit Is detected.
;
;  Program Memory :	14 locations
;  Cycles	  :	12 (worst case)
;
;*****************************************************************************************
_SBitDetected:
	bcf	STATUS,RP0
	btfsc	RX_Pin				; Make sure Start Bit Interrupt is not a Glitch
	goto	_FalseStartBit			; False Start Bit	
	bsf	_rcvProgress
	clrf	TMR0
	clrwdt
	bsf	STATUS,RP0
	movlw	07h
	movwf	OPTIONREG
	bcf	STATUS,RP0
	clrf	TMR0
	bsf	STATUS,RP0
	movlw	0Fh
	movwf	OPTIONREG
	clrwdt
	movlw	(_BIT1_INIT | SBitPrescale)	; Switch Back to INT Clock
	movwf	OPTIONREG				; Set Option Reg Located In Page 1
	bcf	STATUS,RP0				; make sure to select Page 0
	LOAD_RTCC  1,(SBitRtccLoad), SBitPrescale
	goto	RestoreIntStatus

_FalseStartBit:
	movlw	0xFF
        movwf	TMR0				; reload RTCC with 0xFF for start bit detection
	goto	RestoreIntStatus

;*****************************************************************************************
;			Internal Subroutine
; entered from Interrupt Service Routine when Start Bit Is detected.
;
;  Program Memory :	28 locations ( 43 locations with PARITY enabled)
;  Cycles	  :     24 Worst Case 
;
;*****************************************************************************************
_RcvNextBit:
	clrwdt
	bsf	STATUS,RP0
	movlw	07h
	movwf	OPTIONREG
	bcf	STATUS,RP0
	clrf	TMR0
	clrwdt
	bsf	STATUS,RP0
	movlw	07h
	movwf	OPTIONREG
	bcf	STATUS,RP0
	clrf	TMR0
	bsf	STATUS,RP0
	movlw	0Fh
	movwf	OPTIONREG
	clrwdt
	movlw	(_OPTION_INIT | RtccPrescale)	; Switch Back to INT Clock
	movwf	OPTIONREG				; Set Option Reg Located In Page 1

	bcf	STATUS,RP0
	movf	Port_A,W	; read RX pin immediately into WREG
	movwf	RxTemp
	LOAD_RTCC  0,RtccPreLoad, RtccPrescale	; Macro to reload RTCC
	movf	Port_A,W
	xorwf	RxTemp,W
	andlw	RX_MASK		; mask for only RX PIN (RA4)
	btfsc	STATUS,Z
	goto	_PinSampled	; both samples are same state
_SampleAgain:
	movf	Port_A,W
	movwf	RxTemp		; 2 out of 3 majority sampling done
_PinSampled:
	movf	BitCount,f
	btfsc	STATUS,Z
	goto	_RcvP_Or_S

	decfsz	BitCount, F
	goto	_NextRcvBit

_RcvP_Or_S:
_RcvStopBit:
	btfss	RX
	bsf	_FrameErr		; may be framing Error or Glitch        
	bcf	INTCON,RTI_En			; disable further interrupts
	bcf	_rcvProgress
	bcf	_rcvOver		; Byte Received, Can RCV/TXMT an other Byte

	goto	RestoreIntStatus

_NextRcvBit:
	bcf	STATUS,C
	btfsc	RX			; prepare bit for shift
	bsf	STATUS,C	
	rrf	RxReg, F		; shift in received data	
	goto	RestoreIntStatus

		END

;--------------------------------------------------------------------------------------
; END END END END END END END END END END END END END END END END END END END END END
;--------------------------------------------------------------------------------------

;----------------------------------------------------------------
Programming:
		CALL	RedLEDon
		CALL	GreenLEDoff

		CALL	SetProgramMode
		
		CLRF	AddressCounterH
		CLRF	AddressCounterL

		CALL	GetByteFromPC
		MOVWF	DataL
		CALL	GetByteFromPC
		MOVWF	DataH

		CALL	LoadDataForProgramMemory
		CALL	BeginProgramming	
		CALL	Delay10ms

;------------
		CALL	ReadDataFromProgramMemory
		MOVF	ReadDataH,w
		SUBWF	DataH,w
		BTFSS	STATUS,Z
		GOTO	CannotProgramError

		MOVF	ReadDataL,w
		SUBWF	DataL,w
		BTFSS	STATUS,Z
		GOTO	CannotProgramError
		
		CALL	IncAddress

		CALL	FinishProgramMode
		CALL	RedLEDoff
		CALL	SendOK
		RETURN


