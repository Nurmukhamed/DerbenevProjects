; Date: 2004-0705
;------- Project 'LNCHK02' -------
; Status: initial

#define CLOCK	D'11059200'	; 11.0592MHz
#define	PIC16F870	1
#define DEBUG	0
#define NO_MODEM	1	; for testing on a PC terminal (without a modem)
#define HW_RX_INTERRUPT	0
#define HW_TX_INTERRUPT	0

			TITLE	"PROJECT"

			LIST P=16F870
#include <p16f870.inc>        ; processor specific variable definitions
	__CONFIG _CP_ALL & _HS_OSC & _WDT_ON & _DEBUG_OFF & _WRT_ENABLE_OFF & _CPD_OFF & _LVP_OFF & _BODEN_ON & _PWRTE_ON

#include		"ram.asm"
#include		"pins.asm"
#include		"const.asm"

			ORG	0000h

			GOTO	Start		; 0000
			NOP			; 0001
			NOP			; 0002
			NOP			; 0003
			GOTO	IntHandle	; 0004

;	ORG	0x0004		; place code at interrupt vector
IntHandle:
; Saving PIC16 context

	movwf	WREG_TEMP	; save WREG
	movf	STATUS,W	; store STATUS in WREG
	clrf	STATUS		; change to file register bank0
	movwf	STATUS_TEMP	; save STATUS value
	movf	PCLATH,W	; store PCLATH in WREG
	movwf	PCLATH_TEMP	; save PCLATH value
	clrf	PCLATH		; change to program memory page0
;
	clrf	STATUS 		; select bank 0
	btfsc	PIR1,RCIF	; test RCIF receive interrupt
	bsf	STATUS,RP0	; change to bank1 if RCIF set
	btfsc	PIE1,RCIE 	; test RCIE only if RCIF set
	call	RX_IntHandle	;GetRXData	; if RCIF and RCIE set, do receive
IntHandle01C:
;	clrf	STATUS		; select bank 0
;	btfsc	PIR1,TXIF	; test for TXIF transmit interrupt
;	bsf	STATUS,RP0	; change to bank1 if TXIF set
;	btfsc	PIE1,TXIE	; test TXIE only if TXIF set
;	call	PutTXData	; if TXIF and TXIE set, do transmit

; Restore PIC16 context
	clrf	STATUS		; select bank 0
	movf	PCLATH_TEMP,W	; store saved PCLATH value in WREG
	movwf	PCLATH		; restore PCLATH
	movf	STATUS_TEMP,W	; store saved STATUS value in WREG
	movwf	STATUS		; restore STATUS
	swapf	WREG_TEMP,F	; prepare WREG to be restored
	swapf	WREG_TEMP,W	; restore WREG keeping STATUS bits
	retfie			; return from interrupt

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit
			CALL	RelayOff
			CALL	InitHW_SerialTX_RX

;			CALL	StartupLED_Flash
; initialize
			MOVLW	_ActLED_Ready
			MOVWF	ActLED_State
			ADDLW	0x01
			MOVWF	ActLED_StatePrev
			CALL	SensorProcessInit
			CALL	ModemProcessInit
; enable interrupts
			BSF	INTCON,GIE
			BSF	INTCON,PEIE
#if 0
; TEST
		MOVLW	'1'
		CALL	PutByteToRX_Queue	;
		MOVLW	'2'
		CALL	PutByteToRX_Queue	;
		MOVLW	'3'
		CALL	PutByteToRX_Queue	;
		MOVLW	'4'
		CALL	PutByteToRX_Queue	;
		MOVLW	'5'
		CALL	PutByteToRX_Queue	;
		MOVLW	'6'
		CALL	PutByteToRX_Queue	;
		MOVLW	'7'
		CALL	PutByteToRX_Queue	;
		MOVLW	'8'
		CALL	PutByteToRX_Queue	;
		MOVLW	'9'
		CALL	PutByteToRX_Queue	;
		MOVLW	'A'
		CALL	PutByteToRX_Queue	;
		MOVLW	'B'
		CALL	PutByteToRX_Queue	;
		MOVLW	'C'
		CALL	PutByteToRX_Queue	;
		MOVLW	'D'
		CALL	PutByteToRX_Queue	;
		MOVLW	'E'
		CALL	PutByteToRX_Queue	;
		MOVLW	'F'
		CALL	PutByteToRX_Queue	;
		MOVLW	'0'
		CALL	PutByteToRX_Queue	;
		MOVLW	'+'
		CALL	PutByteToRX_Queue	;
		MOVLW	'-'
		CALL	PutByteToRX_Queue	;
		MOVLW	'a'
		CALL	PutByteToRX_Queue	;
		MOVLW	's'
		CALL	PutByteToRX_Queue	;
		MOVLW	'd'
		CALL	PutByteToRX_Queue	;
		MOVLW	'f'
		CALL	PutByteToRX_Queue	;
		GOTO	$
#endif

;--------------------------------------------------------------------
MainCycle:
			CLRWDT
			CALL	ActLED_Process
			CALL	SensorProcess
			CALL	ModemProcess
;		CALL	SerialTest
#if 0
	CALL	ReadSensorState
	BTFSS	STATUS,Z
	CALL	RelayOn
	CALL	ReadSensorState
	BTFSC	STATUS,Z
	CALL	RelayOff
#endif
			GOTO	MainCycle
;--------------------------------------------------------------------
ModemProcess:
			MOVLW	_NumberOfModemProcessStates
			SUBWF	ModemProcessState,w			; W:=State-nn
			BTFSC	STATUS,C
			GOTO	ModemProcessBranchError		; C=0 if (-)
			MOVF	ModemProcessState,w
			MOVWF	OffsetL

			MOVLW	LOW	ModemProcessBranchTable		;
			ADDWF	OffsetL,f
			MOVLW	HIGH	ModemProcessBranchTable
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	OffsetL,w		
			MOVWF	PCL			; load computed offset in PCL
ModemProcessBranchTable:
_MP_Init		EQU	$-ModemProcessBranchTable
			GOTO	ModemProcessInit
_MP_WaitCD		EQU	$-ModemProcessBranchTable
			GOTO	MP_WaitCD
ModemProcessBranchTableEnd	EQU	$
_NumberOfModemProcessStates	EQU	ModemProcessBranchTableEnd-ModemProcessBranchTable
;--------------------------------------------------------------------
ModemProcessBranchError:
			MOVLW	_MP_BranchError
			GOTO	CriticalError
;--------------------------------------------------------------------
ModemProcessInit:
			MOVLW	_MP_WaitCD
			MOVWF	ModemProcessState
			RETURN
;--------------------------------------------------------------------
MP_WaitCD:
			CALL	RX_TX
			CALL	RX_QueueStatus
			BTFSC	STATUS,Z
			GOTO	MP_WaitCD_02t		; empty queue
; we have data received
			CALL	GetByteFromRX_Queue
			CALL	PutByteToTX_Queue
MP_WaitCD_02t:
#if 1
		CALL	CheckSensorStateChanges
		BTFSC	STATUS,Z
		GOTO	MP_WaitCD_03
		CALL	SendChangeMessage
		CALL	ResetSensorChangesFlags
MP_WaitCD_03:
#endif
			RETURN
;--------------------------------------------------------------------
SerialTest:
			CALL	HW_SerialCheckTX_Status
			BTFSS	STATUS,Z
			GOTO	SerialTestRet

			CALL	RX_QueueStatus
			BTFSC	STATUS,Z
			GOTO	SerialTest_Empty		; empty queue
; we have data received
			CALL	GetByteFromRX_Queue
		 	MOVWF	temp
		CALL	PutByteToTX_Queue
		BTFSC	STATUS,Z
		GOTO	SerialTest_Error
SerialTest_Empty:
			GOTO	SerialTestRet
SerialTest_Error:
SerialTestRet:
			RETURN
;--------------------------------------------------------------------
; out: zero flag is set if no sensor level changes
CheckSensorStateChanges:
		BTFSC	Flag,_LowToHigh
		GOTO	CheckSensorStateChangesYes
		BTFSC	Flag,_HighToLow
		GOTO	CheckSensorStateChangesYes
; no changes
			BSF	STATUS,Z
			RETLW	0x00
CheckSensorStateChangesYes:
			BCF	STATUS,Z
			RETLW	0xFF
;--------------------------------------------------------------------
ResetSensorChangesFlags:
; reset flags
		BCF	Flag,_LowToHigh
		BCF	Flag,_HighToLow
			RETURN
;--------------------------------------------------------------------
SendChangeMessage:
			MOVLW	SensorData
			MOVWF	FSR
; reset flags
		BTFSS	Flag,_LowToHigh
		GOTO	SendChangeMessage01
		BTFSS	Flag,_HighToLow
		GOTO	SendChangeMessage01
; both flags are set
		MOVLW	CR
		CALL	PutByteToTX_Queue
		MOVLW	LF
		CALL	PutByteToTX_Queue
		MOVLW	'L'
		CALL	PutByteToTX_Queue
		MOVLW	'o'
		CALL	PutByteToTX_Queue
		MOVLW	'o'
		CALL	PutByteToTX_Queue
		MOVLW	'p'
		CALL	PutByteToTX_Queue
		MOVLW	'1'
		CALL	PutByteToTX_Queue
		MOVLW	' '
		CALL	PutByteToTX_Queue
		MOVLW	'C'
		CALL	PutByteToTX_Queue
		MOVLW	'h'
		CALL	PutByteToTX_Queue
		MOVLW	'a'
		CALL	PutByteToTX_Queue
		MOVLW	'n'
		CALL	PutByteToTX_Queue
		MOVLW	'g'
		CALL	PutByteToTX_Queue
		MOVLW	'e'
		CALL	PutByteToTX_Queue
		MOVLW	CR
		CALL	PutByteToTX_Queue
		MOVLW	LF
		CALL	PutByteToTX_Queue

			GOTO	SendChangeMessageRet
SendChangeMessage01:
		BTFSS	Flag,_HighToLow
		GOTO	SendChangeMessage02
		BTFSC	Flag,_LowToHigh
		GOTO	SendChangeMessage02
; High to Low
		MOVLW	CR
		CALL	PutByteToTX_Queue
		MOVLW	LF
		CALL	PutByteToTX_Queue
		MOVLW	'L'
		CALL	PutByteToTX_Queue
		MOVLW	'o'
		CALL	PutByteToTX_Queue
		MOVLW	'o'
		CALL	PutByteToTX_Queue
		MOVLW	'p'
		CALL	PutByteToTX_Queue
		MOVLW	'1'
		CALL	PutByteToTX_Queue
		MOVLW	' '
		CALL	PutByteToTX_Queue
		MOVLW	'H'
		CALL	PutByteToTX_Queue
		MOVLW	'>'
		CALL	PutByteToTX_Queue
		MOVLW	'L'
		CALL	PutByteToTX_Queue
		MOVLW	CR
		CALL	PutByteToTX_Queue
		MOVLW	LF
		CALL	PutByteToTX_Queue
		GOTO	SendChangeMessageRet
SendChangeMessage02:
		BTFSC	Flag,_HighToLow
		GOTO	SendChangeMessageRet
		BTFSS	Flag,_LowToHigh
		GOTO	SendChangeMessageRet
; Low to High
		MOVLW	CR
		CALL	PutByteToTX_Queue
		MOVLW	LF
		CALL	PutByteToTX_Queue
		MOVLW	'L'
		CALL	PutByteToTX_Queue
		MOVLW	'o'
		CALL	PutByteToTX_Queue
		MOVLW	'o'
		CALL	PutByteToTX_Queue
		MOVLW	'p'
		CALL	PutByteToTX_Queue
		MOVLW	'1'
		CALL	PutByteToTX_Queue
		MOVLW	' '
		CALL	PutByteToTX_Queue
		MOVLW	'L'
		CALL	PutByteToTX_Queue
		MOVLW	'>'
		CALL	PutByteToTX_Queue
		MOVLW	'H'
		CALL	PutByteToTX_Queue
		MOVLW	CR
		CALL	PutByteToTX_Queue
		MOVLW	LF
		CALL	PutByteToTX_Queue
		GOTO	SendChangeMessageRet
SendChangeMessageRet:
			RETURN

;--------------------------------------------------------------------
; initialize sensor data:
SensorProcessInit:
			MOVLW	SensorData
			MOVWF	FSR
; reset sensor state and flags
			CLRF	INDF
			RETURN

;--------------------------------------------------------------------
; mod: FSR
SensorProcess:
		MOVLW	SensorState0
		MOVWF	FSR
		MOVF	INDF,w

		MOVWF	SensorProcessState
		ANDLW	0x0F
		MOVWF	temp
			MOVLW	_NumberOfSensorProcessStates
			SUBWF	temp,w			; W:=State-nn
			BTFSC	STATUS,C
			GOTO	SensorProcessBranchError		; C=0 if (-)
			MOVF	temp,w
			MOVWF	OffsetL

			MOVLW	LOW	SensorProcessBranchTable		;
			ADDWF	OffsetL,f
			MOVLW	HIGH	SensorProcessBranchTable
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	OffsetL,w		
			MOVWF	PCL			; load computed offset in PCL
SensorProcessBranchTable:
_SP_Init		EQU	$-SensorProcessBranchTable
			GOTO	SP_Init
_SP_LowToHigh		EQU	$-SensorProcessBranchTable
			GOTO	SP_LowToHigh
_SP_HighToLow		EQU	$-SensorProcessBranchTable
			GOTO	SP_HighToLow
_SP_High		EQU	$-SensorProcessBranchTable
			GOTO	SP_High
_SP_Low			EQU	$-SensorProcessBranchTable
			GOTO	SP_Low
SensorProcessBranchTableEnd	EQU	$
_NumberOfSensorProcessStates	EQU	SensorProcessBranchTableEnd-SensorProcessBranchTable
SensorProcessBranchError:		
; System error
			MOVLW	_SP_BranchError	; error code
			GOTO	CriticalError
;--------------------------------------------------------------------
; updates SP state and flags
UpdateSP_State:
;			MOVLW	0xF0
;			ANDWF	INDF,f
		MOVLW	SensorState0
		MOVWF	FSR
			MOVF	SensorProcessState,w
;			ANDLW	0x0F
;			IORWF	INDF,f
	MOVWF	INDF
			RETURN
;--------------------------------------------------------------------
SetSP_Counter:
			MOVLW	(0x03 << 6)
			IORWF	SensorProcessFlags,f
			RETURN
;--------------------------------------------------------------------
; out: zero flag is set if 0x00
DecSP_Counter:
; check for zero, if = 0, do nothing
			MOVF	SensorProcessFlags,w
			MOVWF	temp
			RLF	temp,f
			RLF	temp,f
			MOVLW	0x03
			ANDWF	temp,w
			BTFSS	STATUS,Z
			GOTO	DecSP_Counter01
; do nothing
			BSF	STATUS,Z
			RETURN
DecSP_Counter01:
			ADDLW	0xFF	; +(-1)
			MOVWF	temp
			BCF	STATUS,C
			RRF	temp,f
			RRF	temp,f
			MOVLW	0x3F
			ANDWF	SensorProcessFlags,f
			MOVF	temp,w
			IORWF	SensorProcessFlags,f
			RETURN

;--------------------------------------------------------------------
SP_Init:
			CALL	ReadSensorState
			MOVLW	_SP_High
			BTFSC	STATUS,Z
			MOVLW	_SP_Low
			MOVWF	SensorProcessState
			GOTO	UpdateSP_State

;--------------------------------------------------------------------
SP_LowToHigh:
			CALL	ReadSensorState
			BTFSC	STATUS,Z
			GOTO	SP_LowToHigh02
; Sensor is HIGH
			CALL	DecSP_Counter
			BTFSS	STATUS,Z
			GOTO	SP_LowToHigh01
; transition to HIGH is successful
; set flag
			BSF	Flag,_LowToHigh
; change state
			MOVLW	_SP_High
			MOVWF	SensorProcessState
			GOTO	UpdateSP_State
SP_LowToHigh01:
; change state
			MOVLW	_SP_LowToHigh
			MOVWF	SensorProcessState
			GOTO	UpdateSP_State
; Sensor is LOW
SP_LowToHigh02:
; return back to Low state
			MOVLW	_SP_Low
			MOVWF	SensorProcessState
			GOTO	UpdateSP_State

;--------------------------------------------------------------------
SP_HighToLow:
			CALL	ReadSensorState
			BTFSS	STATUS,Z
			GOTO	SP_HighToLow02
; Sensor is LOW
			CALL	DecSP_Counter
			BTFSS	STATUS,Z
			GOTO	SP_HighToLow01
; transition to LOW is successful
; set flag
			BSF	Flag,_HighToLow
; change state
			MOVLW	_SP_Low
			MOVWF	SensorProcessState
			GOTO	UpdateSP_State
SP_HighToLow01:
; change state
			MOVLW	_SP_HighToLow
			MOVWF	SensorProcessState
			GOTO	UpdateSP_State
; Sensor is HIGH
SP_HighToLow02:
; return back to High state
			MOVLW	_SP_High
			MOVWF	SensorProcessState
			GOTO	UpdateSP_State

;--------------------------------------------------------------------
SP_Low:
	CALL	RelayOff
			CALL	ReadSensorState
			BTFSC	STATUS,Z
			GOTO	SP_Low01
; Sensor is HIGH
; change state
			MOVLW	_SP_LowToHigh
			MOVWF	SensorProcessState
			GOTO	UpdateSP_State
SP_Low01:
			GOTO	UpdateSP_State

;--------------------------------------------------------------------
SP_High:
	CALL	RelayOn
			CALL	ReadSensorState
			BTFSS	STATUS,Z
			GOTO	SP_High01
; Sensor is LOW
; change state
			MOVLW	_SP_HighToLow
			MOVWF	SensorProcessState
			GOTO	UpdateSP_State
SP_High01:
			GOTO	UpdateSP_State

;--------------------------------------------------------------------
CriticalError:
		MOVWF	ErrorCode
		MOVLW	'E'
		CALL	HW_SerialSendByteW
		MOVLW	'R'
		CALL	HW_SerialSendByteW
		MOVLW	'R'
		CALL	HW_SerialSendByteW
		MOVLW	'O'
		CALL	HW_SerialSendByteW
		MOVLW	'R'
		CALL	HW_SerialSendByteW
		MOVLW	':'
		CALL	HW_SerialSendByteW

		MOVF	ErrorCode,w
		CALL	DisplayHexValue
		MOVLW	CR
		CALL	HW_SerialSendByteW
		MOVLW	LF
		CALL	HW_SerialSendByteW

			CALL	ActLED_On
			CALL	Delay200ms
			CALL	ActLED_Off
			CALL	Delay200ms
			GOTO	CriticalError
;----------------- Display Hexadecimal Value (Byte) -----------------
DisplayHexValue:
			MOVWF	HexValue
			SWAPF	HexValue,w
; process higher 4 bits
			CALL	DisplayHex01
; Process lower 4 Bits
			MOVF	HexValue,w
			CALL	HW_SerialSendByteW
			MOVF	HexValue,w
			RETURN

;--------------------------------------------------------------------
DisplayHex01:
			ANDLW	0Fh
			SUBLW	.10-1
			BTFSC	STATUS,C
			GOTO	NumberL
; Letter (A..F)
			XORLW	0FFh
			ADDLW	'A'
			GOTO	NumberL1
NumberL:
			ADDLW	0F6h	; =-10
			XORLW	0FFh
			ADDLW	'0'
NumberL1:
			GOTO	HW_SerialSendByteW

;--------------------------------------------------------------------
#include	"ser_hw01.asm"

;--------------------------------------------------------------------
ActLED_Process:
			MOVF	ActLED_StatePrev,w
			SUBWF	ActLED_State,w
			BTFSS	STATUS,Z
			GOTO	UpdateActLED_01

			CALL	IncActLED_ElapsedTime
			CALL	ActLED_TimeoutCheck
			BTFSC	STATUS,Z
			GOTO	ToggleActLED_T
			RETURN
; force immediate update on status change
UpdateActLED_01:
			MOVF	ActLED_State,w
			MOVWF	ActLED_StatePrev
;--------------------------------------------------------------------
ToggleActLED_T:
			CALL	ClearActLED_ElapsedTime
			MOVLW	(1<<_ActLED)
			XORWF	RAMportA,f
			CALL	UpdatePortA

			BTFSS	RAMportA,_ActLED
			CALL	SetActLED_OffTimeout
			BTFSC	RAMportA,_ActLED
			CALL	SetActLED_OnTimeout
			RETURN
;--------------------------------------------------------------------
; Sets timing value depending on ActLED_State
SetActLED_OffTimeout:
; check ActLED_State range
			MOVLW	_MaxActLED_State
; *3 (G,H,L)
			SUBWF	ActLED_State,w
			BTFSC	STATUS,C
			GOTO	SetActLED_OffTimeout_Err	; state>=max

			MOVF	ActLED_State,w
			MOVWF	OffsetL
			ADDWF	OffsetL,f
			ADDWF	OffsetL,f

			MOVF	OffsetL,w
			MOVWF	OffsetH
			CALL	SetActLED_OffTimeoutBR
			MOVWF	ActLED_TimeoutL
			INCF	OffsetL,f
			MOVF	OffsetL,w
			MOVWF	OffsetH
			CALL	SetActLED_OffTimeoutBR
			MOVWF	ActLED_TimeoutH
			INCF	OffsetL,f
			MOVF	OffsetL,w
			MOVWF	OffsetH
			CALL	SetActLED_OffTimeoutBR
			MOVWF	ActLED_TimeoutG
			RETURN
SetActLED_OffTimeoutBR:
			MOVLW	LOW	ActLED_OffTable		;
			ADDWF	OffsetH,f
			MOVLW	HIGH	ActLED_OffTable
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	OffsetH,w		
			MOVWF	PCL			; load computed offset in PCL
;--------------------------------------------------------------------
ActLED_OffTable:
_ActLED_Off		EQU	($-ActLED_OffTable)/3
			RETLW	0xFF
			RETLW	0xFF
			RETLW	0xFF
_ActLED_Ready		EQU	($-ActLED_OffTable)/3
			RETLW	0x00
			RETLW	0xFF
			RETLW	0x00
_ActLED_Ringing		EQU	($-ActLED_OffTable)/3
			RETLW	0xFF
			RETLW	0x09
			RETLW	0x00
_ActLED_On		EQU	($-ActLED_OffTable)/3
			RETLW	0x60
			RETLW	0x00
			RETLW	0x00
_ActLED_Play		EQU	($-ActLED_OffTable)/3
			RETLW	0xFF
			RETLW	0x20
			RETLW	0x00
_ActLED_NotConnected	EQU	($-ActLED_OffTable)/3
			RETLW	0x00
			RETLW	0xFF
			RETLW	0x00
_MaxActLED_State	EQU	($-ActLED_OffTable)/3


;--------------------------------------------------------------------
SetActLED_OffTimeout_Err:
; $$$ to do
			RETURN
;--------------------------------------------------------------------
; Sets timing value depending on ActLED_State
SetActLED_OnTimeout:
; check ActLED_State range
			MOVLW	_MaxActLED_State
; *3 (L,H,G)
			SUBWF	ActLED_State,w
			BTFSC	STATUS,C
			GOTO	SetActLED_OnTimeout_Err	; state>=max

			MOVF	ActLED_State,w
			MOVWF	OffsetL
			ADDWF	OffsetL,f
			ADDWF	OffsetL,f

			MOVF	OffsetL,w
			MOVWF	OffsetH
			CALL	SetActLED_OnTimeoutBR
			MOVWF	ActLED_TimeoutL
			INCF	OffsetL,f
			MOVF	OffsetL,w
			MOVWF	OffsetH
			CALL	SetActLED_OnTimeoutBR
			MOVWF	ActLED_TimeoutH
			INCF	OffsetL,f
			MOVF	OffsetL,w
			MOVWF	OffsetH
			CALL	SetActLED_OnTimeoutBR
			MOVWF	ActLED_TimeoutG
			RETURN
SetActLED_OnTimeoutBR:
			MOVLW	LOW	ActLED_OnTable		;
			ADDWF	OffsetH,f
			MOVLW	HIGH	ActLED_OnTable
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	OffsetH,w		
			MOVWF	PCL			; load computed offset in PCL
;--------------------------------------------------------------------
ActLED_OnTable:
;_ActLED_Off		EQU	($-ActLED_OnTable)/3
			RETLW	0xFF
			RETLW	0x03
			RETLW	0x00
;_ActLED_Ready		EQU	($-ActLED_OnTable)/3
			RETLW	0x80
			RETLW	0x00
			RETLW	0x00
;_ActLED_Ringing	EQU	($-ActLED_OnTable)/3
			RETLW	0xFF
			RETLW	0x09
			RETLW	0x00
;_ActLED_On		EQU	($-ActLED_OnTable)/3
			RETLW	0x00
			RETLW	0x3F
			RETLW	0x00
;_ActLED_Play		EQU	($-ActLED_OnTable)/3
			RETLW	0xFF
			RETLW	0x20
			RETLW	0x00
;_ActLED_NotConnected	EQU	($-ActLED_OnTable)/3
			RETLW	0xFF
			RETLW	0x1F
			RETLW	0x00

;--------------------------------------------------------------------
SetActLED_OnTimeout_Err:
; $$$ to do
			RETURN

;--------------------------------------------------------------------
; Timing: 7 (including CALL)
ClearActLED_ElapsedTime:
			CLRF	ActLED_ElapsedTimeG
			CLRF	ActLED_ElapsedTimeH
			CLRF	ActLED_ElapsedTimeL
			RETURN

;--------------------------------------------------------------------
; Timing: 9 commands (incl. CALL)
IncActLED_ElapsedTime:
			INCFSZ	ActLED_ElapsedTimeL,f
			GOTO	ActLED_IE0
			INCFSZ	ActLED_ElapsedTimeH,f
			GOTO	IncActLED_ElapsedTimeRet
			INCF	ActLED_ElapsedTimeG,f
			RETURN
ActLED_IE0:
			GOTO	IncActLED_ElapsedTimeRet
IncActLED_ElapsedTimeRet:
			RETURN

;--------------------------------------------------------------------
; Fixed timing: 18 cycles (incl. CALL)
ActLED_TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare highest bytes
			MOVF	ActLED_TimeoutG,w		;
			SUBWF	ActLED_ElapsedTimeG,w		; W:=ElapsedTimeG-nn
			BTFSS	STATUS,Z
			GOTO	ActLED_TE_TimeoutG		; ElapsedTimeH>SpecifiedTimeH
; Compare higher bytes
			MOVF	ActLED_TimeoutH,w		;
			SUBWF	ActLED_ElapsedTimeH,w		; W:=ElapsedTimeH-nn
			BTFSS	STATUS,Z
			GOTO	ActLED_TE_TimeoutL
; Compare lower bytes
			MOVF	ActLED_TimeoutL,W		;
			SUBWF	ActLED_ElapsedTimeL,w		;W:=ElapsedTimeL-nn
			BTFSS	STATUS,C
			GOTO	ActLED_TE_Exit
			NOP
; If ElapsedTime>Timeout Value then we're here
;ActLED_Timeout:
			BSF	STATUS,Z
			RETLW	0x00		; Timeout has been reached
ActLED_TE_TimeoutG:
			GOTO	$+1
			GOTO	$+1
ActLED_TE_TimeoutL:
			NOP
			BTFSS	STATUS,C
			GOTO	ActLED_TE_Exit
			NOP
			BSF	STATUS,Z
			RETLW	0x00		; Timeout has been reached
ActLED_TE_Exit:
			BCF	STATUS,Z	; Timeout hasn't been reached
			RETLW	0xFF

;--------------------------------------------------------------------
StartupLED_Flash:
			CALL	ActLED_On
			CALL	Delay200ms
			CALL	Delay200ms
			CALL	Delay200ms
			CALL	ActLED_Off
			CALL	Delay200ms
			RETURN

;--------------------------------------------------------------------
Delay200ms:
#if DEBUG
	RETURN
#endif
			MOVLW	D'40'
			MOVWF	DelayValueH
DelayLoop:
			CALL	Delay5ms
			DECFSZ	DelayValueH,f
			GOTO	DelayLoop
			RETURN
;--------------------------------------------------------------------
; Delay 50 ms
Delay50ms:
			MOVLW	D'10'
			MOVWF	DelayValueH
Delay50msLoop:
			CALL	Delay5ms
			DECFSZ	DelayValueH,f
			GOTO	Delay50msLoop
			RETURN
;--------------------------------------------------------------------
Delay5ms:
#if DEBUG
	RETURN
#endif
			CALL	Delay1ms
			CALL	Delay1ms
			CALL	Delay1ms
			CALL	Delay1ms
;			GOTO	Delay1ms
Delay1ms:
Delay1ms_01:
#if CLOCK==D'11059200'
; 2764.8 commands
; 138*20=2760
			MOVLW	D'138'
			MOVWF	DelayValueL
			CLRWDT
Delay5msLoop:
			NOP
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			DECFSZ	DelayValueL,f
			GOTO	Delay5msLoop		; *20
#else
	ERROR "Unsupportrd clock"
#endif
			RETURN

;--------------------------------------------------------------------
ActLED_On:
			BSF	RAMportA,_ActLED
			GOTO	UpdatePortA

;--------------------------------------------------------------------
ActLED_Off:
			BCF	RAMportA,_ActLED
			GOTO	UpdatePortA

;--------------------------------------------------------------------
RelayOn:
			BSF	RAMportC,_Relay
			GOTO	UpdatePortC
;--------------------------------------------------------------------
RelayOff:
			BCF	RAMportC,_Relay
			GOTO	UpdatePortC

;--------------------------------------------------------------------
UpdatePortA:
			MOVF	RAMportA,w
			MOVWF	PORTA
			RETURN
;--------------------------------------------------------------------
UpdatePortC:
			MOVF	RAMportC,w
			MOVWF	PORTC
			RETURN

;--------------------------------------------------------------------
; out: zero flag is set if sensor=0
ReadSensorState:
			BSF	STATUS,Z
			BTFSC	PORTC,_SensorIn
			BCF	STATUS,Z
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
; set operating mode for PORTA - digital operations
			MOVLW	(1<<PCFG2)|(1<<PCFG1)
			MOVWF	ADCON1	& 0x7F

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
