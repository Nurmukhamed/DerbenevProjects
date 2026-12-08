; Date: 2004-0707
;------- Project 'LNCHK02' -------
; Status: initial

#define CLOCK	D'11059200'	; 11.0592MHz
#define	PIC18F252	1

#define HW_RX_INTERRUPT	1
#define HW_TX_INTERRUPT	0
#define	CD_TEST	0	; 1 in ONLY FOR TESTING

#if PIC18F252
#define _NEXT_CMD	4	; length of GOTO instruction for PIC18
#define _NEXT_CMD_REL	2	; length of BRA instruction for PIC18
#else
;#define _NEXT_CMD	1	; length of GOTO instruction for PIC16
#endif

#define DEBUG	0

			TITLE	"PROJECT"

			LIST P=18F252

#include <p18f252.inc>        ; processor specific variable definitions

;__CONFIG	_CONFIG1H, _OSCS_OFF_1H & _RCIO_OSC_1H

	__CONFIG	_CONFIG1H, _OSCS_OFF_1H & _HS_OSC_1H

;__CONFIG	_CONFIG2L, _BOR_ON_2L & _BORV_20_2L & _PWRT_OFF_2L
	__CONFIG	_CONFIG2L, _BOR_ON_2L & _BORV_27_2L & _PWRT_OFF_2L
	__CONFIG	_CONFIG2H, _WDT_ON_2H & _WDTPS_128_2H
;	__CONFIG	_CONFIG2H, _WDT_OFF_2H & _WDTPS_128_2H
; enable PWM on RB3
	__CONFIG	_CONFIG3H, _CCP2MX_OFF_3H
	__CONFIG	_CONFIG4L, _STVR_ON_4L & _LVP_OFF_4L & _DEBUG_OFF_4L
	__CONFIG	_CONFIG5L, _CP0_ON_5L & _CP1_ON_5L & _CP2_ON_5L & _CP3_ON_5L
	__CONFIG	_CONFIG5H, _CPB_OFF_5H & _CPD_OFF_5H
;	__CONFIG	_CONFIG5H, _CPB_ON_5H & _CPD_OFF_5H
	__CONFIG	_CONFIG6L, _WRT0_OFF_6L & _WRT1_OFF_6L & _WRT2_OFF_6L & _WRT3_OFF_6L 

	__CONFIG	_CONFIG6H, _WRTC_OFF_6H & _WRTB_OFF_6H & _WRTD_OFF_6H
;	__CONFIG	_CONFIG6H, _WRTC_ON_6H & _WRTB_OFF_6H & _WRTD_OFF_6H
; Configuration registers (300000-3000FFh) write protected
; This bit is read only, and cannot be changed in User mode.

	__CONFIG	_CONFIG7L, _EBTR0_ON_7L & _EBTR1_OFF_7L & _EBTR2_OFF_7L & _EBTR3_OFF_7L

;	__CONFIG	_CONFIG7H, _EBTRB_OFF_7H
	__CONFIG	_CONFIG7H, _EBTRB_ON_7H
; Boot Block (000000-0001FFh) protected from Table Reads executed in other blocks

			ORG	0000h

			GOTO	Start		; 0000

#INCLUDE		"ram.asm"
#INCLUDE		"pins.asm"
#INCLUDE		"const.asm"

;--------------------------------------------------------------------
; High priority interrupt vector
; This code will start executing when a high priority interrupt occurs or
; when any interrupt occurs if interrupt priorities are not enabled.

			ORG	0x0008

			GOTO	IntHandle	; IntHandleHigh
;			bra	HighInt		; go to high priority interrupt routine

;--------------------------------------------------------------------
; Low priority interrupt vector and routine
; This code will start executing when a low priority interrupt occurs.
; This code can be removed if low priority interrupts are not used.

			ORG	0x0018
		RESET
;			GOTO	Start_0x0500+_NEXT_CMD*2
;--------------------------------------------------------------------
IntHandle:
; the following three lines needed when used priority interrupts
			MOVFF	STATUS,Int_KeepSTATUS	; save STATUS register
			MOVFF	WREG,Int_KeepWREG	; save working register
			MOVFF	BSR,Int_KeepBSR		; save BSR register

			MOVFF	PCLATU,Int_KeepPCLATU
			MOVFF	PCLATH,Int_KeepPCLATH

			MOVFF	FSR2H,Int_KeepFSR2H	; save FSR2
			MOVFF	FSR2L,Int_KeepFSR2L	;

			CLRF	PCLATU

; select RAM bank 0 for handling routines
			MOVLB	0x00

IntHandle01:
; check if we have RX interrupts enabled
			BTFSC	PIE1,RCIE
			GOTO	RX_IntHandle
IntHandle01C:
;IntHandle02:
;			GOTO	TX_IntHandle
;IntHandle02C:
; Restore registers
			MOVFF	Int_KeepFSR2L,FSR2L	; restore FSR
			MOVFF	Int_KeepFSR2H,FSR2H

			MOVFF	Int_KeepPCLATH,PCLATH
			MOVFF	Int_KeepPCLATU,PCLATU

			MOVFF	Int_KeepBSR,BSR		; restore BSR register
			MOVFF	Int_KeepWREG,WREG	; restore working register
			MOVFF	Int_KeepSTATUS,STATUS	; restore STATUS register
			RETFIE
;--------------------------------------------------------------------
#if 0
IntHandleLow:
; Variable definitions
; These variables are only needed if low priority interrupts are used. 
; More variables may be needed to store other special function registers used
; in the interrupt routines.
		CBLOCK	0x080
		WREG_TEMP	;variable used for context saving 
		STATUS_TEMP	;variable used for context saving
		BSR_TEMP	;variable used for context saving
		ENDC

		CBLOCK	0x000
		EXAMPLE		;example of a variable in access RAM
		ENDC
#endif

;--------------------------------------------------------------------
#include	"ser_hw02.asm"

;--------------------------------------------------------------------
Start:
#if 0
	CALL	SensorProcessInit
a0:
	CALL	SensorProcess
	goto	a0
	MOVLW	0xF0
	MOVWF	SensorProcessFlags
aa: clrwdt
	CALL	DecSP_Counter
	goto	aa
#endif
			MOVLB	0x00
			CLRWDT
			CALL	PowerOnInit

			CALL	RelayOff
			CALL	InitHW_SerialTX_RX

			CALL	StartupLED_Flash
; initialize
			MOVLW	_USER_LED_Ready
			MOVWF	USER_LED_State
			ADDLW	0x01
			MOVWF	USER_LED_StatePrev
			CALL	SensorProcessInit
			CALL	ModemProcessInit
			CALL	ResetSensorChangesFlags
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

		CLRF	SensorNumber
			CALL	EnableInterrupts
			CALL	ProcessUserLED_Init
;--------------------------------------------------------------------
MainCycle:
			CLRWDT
			CALL	ProcessUserLED
#if 1
			INCF	SensorNumber,f
			MOVLW	D'64'
			SUBWF	SensorNumber,w
			BTFSC	STATUS,Z
			CLRF	SensorNumber

			MOVF	SensorNumber,f
			BTFSC	STATUS,Z
			CALL	SensorProcess

			CALL	ModemProcess
#endif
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
ProcessUserLED_Init:
			CALL	UpdateUSER_LED_Init
			RETURN
;--------------------------------------------------------------------
UpdateUSER_LED_Init:
			MOVLW	_USER_LED_Ready
			MOVWF	USER_LED_State
			RCALL	SetUSER_LED_OnTimeout
			RCALL	ClearUSER_LED_ElapsedTime
			RETURN
;--------------------------------------------------------------------
ProcessUserLED:
			GOTO	UpdateUSER_LED
;			RETURN

;--------------------------------------------------------------------
; Sets timing value depending on USER_LED_State
SetUSER_LED_OffTimeout:
; check USER_LED_State range
			MOVLW	_MaxUSER_LED_State
			SUBWF	USER_LED_State,w
			BTFSC	STATUS,C
			GOTO	SetUSER_LED_OnTimeout_Err	; CommandNumber>=

			MOVLW	HIGH	USER_LED_OFF_Table
			MOVWF	TBLPTRH
			MOVLW	LOW	USER_LED_OFF_Table
			MOVWF	TBLPTRL
			BRA	SetUSER_LED_OnTimeout01
;--------------------------------------------------------------------
; Sets timing value depending on ME_LED_State
SetUSER_LED_OnTimeout:
; check ME_LED_State range
			MOVLW	_MaxUSER_LED_State
			SUBWF	USER_LED_State,w
			BTFSC	STATUS,C
			GOTO	SetUSER_LED_OnTimeout_Err	; CommandNumber>=

			MOVLW	HIGH	USER_LED_ON_Table
			MOVWF	TBLPTRH
			MOVLW	LOW	USER_LED_ON_Table
			MOVWF	TBLPTRL
SetUSER_LED_OnTimeout01:
; *4 (ME_LED_ON_TableSize)
			MOVF	USER_LED_State,w
		ADDWF	USER_LED_State,w
		ADDWF	USER_LED_State,w
		ADDWF	USER_LED_State,w
			ADDWF	TBLPTRL,f
			BTFSC	STATUS,C
			INCF	TBLPTRH,f

; test - get table data
			TBLRD	*+		; get low byte of address from program memory
			MOVF	TABLAT,w
			MOVWF	USER_LED_TimeoutL

			TBLRD	*+		; get low byte of address from program memory
			MOVF	TABLAT,w
			MOVWF	USER_LED_TimeoutH

			TBLRD	*+		; get low byte of address from program memory
			MOVF	TABLAT,w
			MOVWF	USER_LED_TimeoutG
			RETURN
SetUSER_LED_OnTimeout_Err:
		MOVLW	_USER_LED_StateOutOfRangeError
		CALL	CriticalErrorReboot
			RETURN
;--------------------------------------------------------------------
_UserLED_Unit100ms	EQU	0x00E8*4
USER_LED_ON_Table:
; 0
			DB	0x01,0x00
			DB	0x00,0x00
; 1
			DW	D'1'*_UserLED_Unit100ms
			DB	0x00,0x00
; 2
			DW	D'10'*_UserLED_Unit100ms
			DB	0x00,0x00
; 3
			DW	D'25'*_UserLED_Unit100ms
			DB	0x00,0x00
; 4
			DW	D'5'*_UserLED_Unit100ms
			DB	0x00,0x00
; 5
			DW	D'2'*_UserLED_Unit100ms
			DB	0x00,0x00
; 6
			DW	D'1'*_UserLED_Unit100ms
			DB	0x00,0x00
;--------------------------------------------------------------------
USER_LED_OFF_Table:
; 0
			DB	0xFF,0xFF
			DB	0xFF,0x00
; 1
			DW	D'50'*_UserLED_Unit100ms
			DB	0x00,0x00
; 2
			DW	D'1'*_UserLED_Unit100ms
			DB	0x00,0x00
; 3
			DW	D'25'*_UserLED_Unit100ms
			DB	0x00,0x00
; 4
			DW	D'5'*_UserLED_Unit100ms
			DB	0x00,0x00
; 5
			DW	D'2'*_UserLED_Unit100ms
			DB	0x00,0x00
; 6
			DW	D'1'*_UserLED_Unit100ms
			DB	0x00,0x00
			
;--------------------------------------------------------------------
UpdateUSER_LED:
			MOVF	USER_LED_StatePrev,w
			SUBWF	USER_LED_State,w
			BTFSS	STATUS,Z
			GOTO	UpdateUSER_LED_01

			CALL	IncUSER_LED_ElapsedTime
			CALL	USER_LED_TimeoutCheck
			BTFSC	STATUS,Z
			BRA	ToggleUSER_LED_T
			RETURN
; force immediate update on status change
UpdateUSER_LED_01:
			MOVFF	USER_LED_State,USER_LED_StatePrev
;--------------------------------------------------------------------
ToggleUSER_LED_T:
			CALL	ClearUSER_LED_ElapsedTime
			BTG	LATA,_ActLED

			BTFSS	LATA,_ActLED
			CALL	SetUSER_LED_OffTimeout
			BTFSC	LATA,_ActLED
			CALL	SetUSER_LED_OnTimeout
			RETURN

;--------------------------------------------------------------------
; Timing: 7 (including CALL)
ClearUSER_LED_ElapsedTime:
			CLRF	USER_LED_ElapsedTimeG
			CLRF	USER_LED_ElapsedTimeH
			CLRF	USER_LED_ElapsedTimeL
			RETURN

;--------------------------------------------------------------------
; Timing: 9 commands (incl. CALL)
IncUSER_LED_ElapsedTime:
			INCFSZ	USER_LED_ElapsedTimeL,f
			GOTO	UserLED_IE0
			INCFSZ	USER_LED_ElapsedTimeH,f
			GOTO	IncUserLED_ElapsedTimeRet
			INCF	USER_LED_ElapsedTimeG,f
			RETURN
UserLED_IE0:
			GOTO	IncUserLED_ElapsedTimeRet
IncUserLED_ElapsedTimeRet:
			RETURN
;--------------------------------------------------------------------
; Fixed timing: 15 cycles (incl. CALL)
USER_LED_TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare highest bytes
			MOVF	USER_LED_TimeoutG,w		;
			SUBWF	USER_LED_ElapsedTimeG,w		; W:=ElapsedTimeG-nn
			BNZ	UserLED_TE_TimeoutG		; ElapsedTimeH>SpecifiedTimeH
; Compare higher bytes
			MOVF	USER_LED_TimeoutH,w		;
			SUBWF	USER_LED_ElapsedTimeH,w		; W:=ElapsedTimeH-nn
			BNZ	UserLED_TE_TimeoutL
; Compare lower bytes
			MOVF	USER_LED_TimeoutL,W		;
			SUBWF	USER_LED_ElapsedTimeL,w		;W:=ElapsedTimeL-nn
			BNC	UserLED_TE_Exit
			NOP
; If ElapsedTime>Timeout Value then we're here
UserLED_Timeout:
			BSF	STATUS,Z
			RETLW	0x00		; Timeout has been reached
UserLED_TE_TimeoutG:
			BRA	UserLED_TE_TimeoutG1
UserLED_TE_TimeoutG1:
			NOP
UserLED_TE_TimeoutL:
			NOP
			BNC	UserLED_TE_Exit
			NOP
			BSF	STATUS,Z
			RETLW	0x00		; Timeout has been reached
UserLED_TE_Exit:
			BCF	STATUS,Z	; Timeout hasn't been reached
			RETLW	0x01
;--------------------------------------------------------------------
EnableInterrupts:
			BSF	INTCON,PEIE	; enable peripheral interrupts
			BSF	INTCON,GIEH
			RETURN

;--------------------------------------------------------------------
SendOk:
		MOVLW	CR
		CALL	PutByteToTX_Queue	;
		MOVLW	LF
		CALL	PutByteToTX_Queue	;
		MOVLW	'O'
		CALL	PutByteToTX_Queue	;
		MOVLW	'K'
		CALL	PutByteToTX_Queue	;
		MOVLW	CR
		CALL	PutByteToTX_Queue	;
		MOVLW	LF
		CALL	PutByteToTX_Queue	;
			RETURN
;--------------------------------------------------------------------
ModemProcess:
			MOVLW	_NumberOfModemProcessStates
			SUBWF	ModemProcessState,w			; W:=State-nn
			BTFSC	STATUS,C
			GOTO	ModemProcessBranchError		; C=0 if (-)
			MOVF	ModemProcessState,w
			MOVWF	OffsetL
			CLRF	OffsetH
#if _NEXT_CMD==4
; multiply by 4
				BCF	STATUS,C
				RLCF	OffsetL,f
				RLCF	OffsetH,f
				RLCF	OffsetL,f
				RLCF	OffsetH,f
#else
		ERROR
#endif
				MOVLW	LOW ModemProcessBranchTable	;
				ADDWF	OffsetL,f		;
				MOVLW	HIGH ModemProcessBranchTable
				ADDWFC	OffsetH,w
				MOVWF	PCLATH
				MOVF	OffsetL,w		
				MOVWF	PCL			; load computed offset in PCL
ModemProcessBranchTable:
_MP_Init		EQU	($-ModemProcessBranchTable)/_NEXT_CMD
			GOTO	ModemProcessInit
_MP_ModemInit01		EQU	($-ModemProcessBranchTable)/_NEXT_CMD
			GOTO	MP_ModemInit01
_MP_ModemInit02		EQU	($-ModemProcessBranchTable)/_NEXT_CMD
			GOTO	MP_ModemInit02
_MP_WaitCD		EQU	($-ModemProcessBranchTable)/_NEXT_CMD
			GOTO	MP_WaitCD
_MP_CD_Active		EQU	($-ModemProcessBranchTable)/_NEXT_CMD
			GOTO	MP_CD_Active
_MP_VerifyPassword01	EQU	($-ModemProcessBranchTable)/_NEXT_CMD
			GOTO	MP_VerifyPassword01
_MP_VerifyPassword02	EQU	($-ModemProcessBranchTable)/_NEXT_CMD
			GOTO	MP_VerifyPassword02
_MP_ModemCheck01	EQU	($-ModemProcessBranchTable)/_NEXT_CMD
			GOTO	MP_ModemCheck01
_MP_ModemCheck02	EQU	($-ModemProcessBranchTable)/_NEXT_CMD
			GOTO	MP_ModemCheck02
_MP_ModemDial01		EQU	($-ModemProcessBranchTable)/_NEXT_CMD
			GOTO	MP_ModemDial01
_MP_ModemDial02		EQU	($-ModemProcessBranchTable)/_NEXT_CMD
			GOTO	MP_ModemDial02
_MP_ExpectConnect01	EQU	($-ModemProcessBranchTable)/_NEXT_CMD
			GOTO	MP_ExpectConnect01
_MP_ExpectConnect02	EQU	($-ModemProcessBranchTable)/_NEXT_CMD
			GOTO	MP_ExpectConnect02
_MP_SendSensorStatus	EQU	($-ModemProcessBranchTable)/_NEXT_CMD
			GOTO	MP_SendSensorStatus
_MP_ResetDTR_01		EQU	($-ModemProcessBranchTable)/_NEXT_CMD
			GOTO	MP_ResetDTR_01
_MP_ResetDTR_02		EQU	($-ModemProcessBranchTable)/_NEXT_CMD
			GOTO	MP_ResetDTR_02
_ME_PauseState01		EQU	($-ModemProcessBranchTable)/_NEXT_CMD
				GOTO	ME_PauseState01				; 
_ME_PauseState02		EQU	($-ModemProcessBranchTable)/_NEXT_CMD
				GOTO	ME_PauseState02				; 
ModemProcessBranchTableEnd	EQU	$
_NumberOfModemProcessStates	EQU	(ModemProcessBranchTableEnd-ModemProcessBranchTable)/_NEXT_CMD
;--------------------------------------------------------------------
ModemProcessBranchError:
			MOVLW	_MP_BranchError
			GOTO	CriticalError
;--------------------------------------------------------------------
; in: W: ME_State to go after "pause" (idle loops)
ME_PauseStateInit:
			MOVFF	WREG,ME_PauseStateToKeep
			MOVLW	_ME_PauseState01
			CALL	SetME_ProcessState
; do not log process change
;			MOVFF	ME_ProcessState,ME_ProcessStatePrev
			RETURN
;--------------------------------------------------------------------
ME_PauseState01:
			CALL	ME_SetME_IntercommandTimeout
			CALL	ME_ClearElapsedTime

			MOVLW	_ME_PauseState02
			CALL	SetME_ProcessState
; do not log process change
;			MOVFF	MP_ProcessState,MP_ProcessStatePrev
			RETURN
;--------------------------------------------------------------------
ME_PauseState02:
			CALL	RX_TX
			CALL	RX_QueueStatus
			BZ	ME_PauseState02t		; empty queue
; we have data received
			CALL	GetByteFromRX_Queue
;		CALL	QT_SendCharME_Resp
ME_PauseState02t:
			CALL	ME_IncTime_TimeoutCheck
			BNZ	ME_PauseState02_Ret	; continue to wait
; timeout
; change to the next state
			MOVFF	ME_PauseStateToKeep,WREG
			CALL	SetME_ProcessState
; do not log process change
;			MOVFF	ME_ProcessState,ME_ProcessStatePrev
ME_PauseState02_Ret:
			RETURN
;--------------------------------------------------------------------
SetME_ProcessState:
			MOVWF	ModemProcessState
			RETURN
;--------------------------------------------------------------------
ModemProcessInit:
			CALL	ActivateDTR
			MOVLW	_MP_ModemInit01
			MOVWF	ModemProcessState
			CALL	ParseModemAnswerInit
			RETURN
;--------------------------------------------------------------------
MP_ModemInit01:
; Check if ME is available
; send "ATS0=1" command
		MOVLW	CR
		CALL	PutByteToTX_Queue	;
		MOVLW	'a'
		CALL	PutByteToTX_Queue	;
		MOVLW	't'
		CALL	PutByteToTX_Queue	;
		MOVLW	's'
		CALL	PutByteToTX_Queue	;
		MOVLW	'0'
		CALL	PutByteToTX_Queue	;
		MOVLW	'='
		CALL	PutByteToTX_Queue	;
		MOVLW	'1'
		CALL	PutByteToTX_Queue	;
		MOVLW	CR
		CALL	PutByteToTX_Queue	;

			CALL	ME_SetWaitDataTimeout
			CALL	ME_ClearElapsedTime

			CALL	ExpectOK_Init
			BCF	Flag,_ResponseReceived
			BCF	Flag,_Passed
; change state
			MOVLW	_MP_ModemInit02
			MOVWF	ModemProcessState
			RETURN
;--------------------------------------------------------------------
MP_ModemInit02:
; Wait for the command to complete
; send/receive
			CALL	RX_TX
			CALL	RX_QueueStatus
			BZ	MP_ModemInit02t		; empty queue
; we have data received
			BSF	Flag,_ResponseReceived
			CALL	GetByteFromRX_Queue
;		CALL	QT_SendCharME_Resp
			CALL	ExpectOK
			BZ	MP_ModemInit02_OK
MP_ModemInit02t:
			CALL	ME_IncTime_TimeoutCheck
			BNZ	MP_ModemInit02_Ret	; continue to wait
; timeout
; check if we have received something
			BTFSS	Flag,_ResponseReceived
			BRA	MP_ModemInit02_Nothing
;			BTFSS	Flag,_Passed
;			BRA	MP_ModemInit02_Err
MP_ModemInit02_OK:
; OK received
			CALL	ME_SetWaitDataTimeout
			CALL	ME_ClearElapsedTime
		MOVLW	_USER_LED_Ready
		MOVWF	USER_LED_State
; change state
			MOVLW	_MP_WaitCD
			GOTO	ME_PauseStateInit	; pause (idle loops), then specified state
;			GOTO	SetME_ProcessState
MP_ModemInit02_Err:
; ME Response is not 'OK'
MP_ModemInit02_Nothing:
; go there anyway
		GOTO	MP_ModemInit02_OK
;			GOTO	NoME_Response
MP_ModemInit02_Ret:
			RETURN
;--------------------------------------------------------------------
MP_WaitCD:
		CALL	ActivateDTR

			CALL	RX_TX
			CALL	RX_QueueStatus
			BTFSC	STATUS,Z
			GOTO	MP_WaitCD_02t		; empty queue
; we have data received
			CALL	GetByteFromRX_Queue
;			CALL	PutByteToTX_Queue
MP_WaitCD_02t:

			CALL	ReadCD_State
			BTFSS	STATUS,Z
			GOTO	MP_WaitCD_01
; CD is not active, wait for line sensor changes
#if 1
		CALL	CheckSensorStateChanges
		BTFSC	STATUS,Z
		GOTO	MP_WaitCD_03
; sensor changes detected, initialize dialup process
		MOVLW	_MP_ModemCheck01
			MOVWF	ModemProcessState

		MOVLW	_USER_LED_Activated
		MOVWF	USER_LED_State

			GOTO	MP_WaitCD_Ret
MP_WaitCD_03:
#endif
			GOTO	MP_WaitCD_Ret
; CD is active, change state
MP_WaitCD_01:
		MOVLW	_USER_LED_Alarm
		MOVWF	USER_LED_State
			MOVLW	_MP_CD_Active
			MOVWF	ModemProcessState
;			GOTO	MP_WaitCD_Ret
MP_WaitCD_Ret:
			RETURN
;--------------------------------------------------------------------
MP_CD_Active:
			CALL	ReadCD_State
			BTFSS	STATUS,Z
			GOTO	MP_CD_Active01
; CD is not active, wait for line sensor changes
		MOVLW	_USER_LED_Ready
		MOVWF	USER_LED_State
			MOVLW	_MP_ModemInit01	;_MP_WaitCD
			MOVWF	ModemProcessState
			GOTO	MP_CD_ActiveRet
MP_CD_Active01:
			CALL	RX_TX
			CALL	RX_QueueStatus
			BTFSC	STATUS,Z
			GOTO	MP_CD_Active02t		; empty queue
; we have data received
			CALL	GetByteFromRX_Queue
;			CALL	PutByteToTX_Queue
			CALL	ParseModemAnswerOn
			CALL	ParseModemAnswerOff
			CALL	ParseModemAnswerSh
MP_CD_Active02t:
#if 1
		CALL	CheckSensorStateChanges
		BTFSC	STATUS,Z
		GOTO	MP_CD_Active03
		CALL	SendChangeMessage
		CALL	ResetSensorChangesFlags
MP_CD_Active03:
#endif
MP_CD_ActiveRet:
			RETURN
;--------------------------------------------------------------------
MP_VerifyPassword01:
		MOVLW	CR
		CALL	PutByteToTX_Queue	;
		MOVLW	LF
		CALL	PutByteToTX_Queue	;
		MOVLW	'P'
		CALL	PutByteToTX_Queue	;
		MOVLW	'a'
		CALL	PutByteToTX_Queue	;
		MOVLW	's'
		CALL	PutByteToTX_Queue	;
		MOVLW	's'
		CALL	PutByteToTX_Queue	;
		MOVLW	'w'
		CALL	PutByteToTX_Queue	;
		MOVLW	'o'
		CALL	PutByteToTX_Queue	;
		MOVLW	'r'
		CALL	PutByteToTX_Queue	;
		MOVLW	'd'
		CALL	PutByteToTX_Queue	;
		MOVLW	':'
		CALL	PutByteToTX_Queue	;

			MOVLW	_MP_VerifyPassword02
			MOVWF	ModemProcessState
			RETURN
;--------------------------------------------------------------------
MP_VerifyPassword02:
			RETURN
;--------------------------------------------------------------------
MP_ModemCheck01:

			CALL	ReadCD_State
			BTFSC	STATUS,Z
			GOTO	MP_ModemCheck00
; CD is active
		MOVLW	_USER_LED_Alarm
		MOVWF	USER_LED_State
			MOVLW	_MP_CD_Active
			MOVWF	ModemProcessState
			RETURN
MP_ModemCheck00:
; Check if ME is available
; send "ATZ" command
		MOVLW	CR
		CALL	PutByteToTX_Queue	;
		MOVLW	'a'
		CALL	PutByteToTX_Queue	;
		MOVLW	't'
		CALL	PutByteToTX_Queue	;
		MOVLW	'z'
		CALL	PutByteToTX_Queue	;
		MOVLW	CR
		CALL	PutByteToTX_Queue	;

			CALL	ME_SetWaitDataTimeout
			CALL	ME_ClearElapsedTime

			CALL	ExpectOK_Init
			BCF	Flag,_ResponseReceived
			BCF	Flag,_Passed
; change state
			MOVLW	_MP_ModemCheck02
			MOVWF	ModemProcessState
			RETURN
ME_CheckIfAvail01_Err:
;			MOVLW	_Me_Error02A
;			CALL	CriticalError
;			MOVLW	_ME_CheckIfAvail01
;			GOTO	SetME_ProcessState
			RETURN

		CALL	ClearElapsedTime
		CALL	SetNumberTimeout
		CALL	ParseModemAnswerOkInit
	BCF	Flag,_OK
			MOVLW	_MP_ModemCheck02
			MOVWF	ModemProcessState
			RETURN
;--------------------------------------------------------------------
MP_ModemCheck02:
; Wait for the command to complete
; send/receive
			CALL	RX_TX
			CALL	RX_QueueStatus
			BZ	ME_CheckIfAvail02t		; empty queue
; we have data received
			BSF	Flag,_ResponseReceived
			CALL	GetByteFromRX_Queue
;		CALL	QT_SendCharME_Resp
			CALL	ExpectOK
			BZ	ME_CheckIfAvail02_OK
ME_CheckIfAvail02t:
			CALL	ME_IncTime_TimeoutCheck
			BNZ	ME_CheckIfAvail02_Ret	; continue to wait
; timeout
; check if we have received something
			BTFSS	Flag,_ResponseReceived
			BRA	ME_CheckIfAvail02_Nothing
;			BTFSS	Flag,_Passed
;			BRA	ME_CheckIfAvail02_Err
ME_CheckIfAvail02_OK:
; OK received
			CALL	ME_SetWaitDataTimeout
			CALL	ME_ClearElapsedTime
		MOVLW	_USER_LED_Armed
		MOVWF	USER_LED_State
; change state
			MOVLW	_MP_ModemDial01
			GOTO	ME_PauseStateInit	; pause (idle loops), then specified state
;			GOTO	SetME_ProcessState
ME_CheckIfAvail02_Err:
; ME Response is not 'OK'
ME_CheckIfAvail02_Nothing:
;			GOTO	NoME_Response
ME_CheckIfAvail02_Ret:
			RETURN

;--------------------------------------------------------------------
MP_ModemDial01:

		CALL	ClearElapsedTime
		CALL	SetNumberTimeout
		MOVLW	'a'
		CALL	PutByteToTX_Queue	;
		MOVLW	't'
		CALL	PutByteToTX_Queue	;
		MOVLW	'd'
		CALL	PutByteToTX_Queue	;
		MOVLW	't'
		CALL	PutByteToTX_Queue	;
		MOVLW	'2'
		CALL	PutByteToTX_Queue	;
		MOVLW	'0'
		CALL	PutByteToTX_Queue	;
		MOVLW	'4'
		CALL	PutByteToTX_Queue	;
		MOVLW	CR
		CALL	PutByteToTX_Queue	;
;		CALL	ParseModemAnswerOkInit
; $$$
			MOVLW	_MP_ModemDial02
			GOTO	SetME_ProcessState
;--------------------------------------------------------------------
_ME_IntercommandTimeout		EQU	D'4000'		;
_ME_IntercommandTimeoutG	EQU	D'0'
ME_SetME_IntercommandTimeout:
			MOVLW	_ME_IntercommandTimeoutG
			MOVWF	ME_TimeoutG
			MOVLW	HIGH	_ME_IntercommandTimeout
			MOVWF	ME_TimeoutH
			MOVLW	LOW	_ME_IntercommandTimeout
			MOVWF	ME_TimeoutL
			RETURN
;--------------------------------------------------------------------
_ME_ExpectConnectTimeout	EQU	D'4000'		;
_ME_ExpectConnectTimeoutG	EQU	D'10'
SetExpectConnectTimeout:
			MOVLW	_ME_ExpectConnectTimeoutG
			MOVWF	ME_TimeoutG
			MOVLW	HIGH	_ME_ExpectConnectTimeout
			MOVWF	ME_TimeoutH
			MOVLW	LOW	_ME_ExpectConnectTimeout
			MOVWF	ME_TimeoutL
			RETURN
;--------------------------------------------------------------------
_ME_DTR_ResetTimeout	EQU	D'8000'		;
_ME_DTR_ResetTimeoutG	EQU	D'0'
ME_DTR_ResetTimeout:
			MOVLW	_ME_DTR_ResetTimeoutG
			MOVWF	ME_TimeoutG
			MOVLW	HIGH	_ME_DTR_ResetTimeout
			MOVWF	ME_TimeoutH
			MOVLW	LOW	_ME_DTR_ResetTimeout
			MOVWF	ME_TimeoutL
			RETURN
;--------------------------------------------------------------------
MP_ModemDial02:
			CALL	RX_TX
			CALL	RX_QueueStatus
			BTFSC	STATUS,Z
			GOTO	MP_ModemDial02t		; empty queue
; we have data received
			CALL	GetByteFromRX_Queue
;			CALL	PutByteToTX_Queue
			CALL	ParseModemAnswerOk
	BTFSS	Flag,_OK
	GOTO	MP_ModemDial02t
; 'OK' response detected
;		MOVLW	_MP_ModemDial01
;		MOVWF	ModemProcessState
		GOTO	MP_ModemDial02_Ret
MP_ModemDial02t:
			CALL	ME_IncElapsedTime
			CALL	ME_TimeoutCheck
			BTFSS	STATUS,Z
			GOTO	MP_ModemDial02_Ret
; timeout
		MOVLW	_USER_LED_PreAlarm
		MOVWF	USER_LED_State
; change state
		MOVLW	_MP_ExpectConnect01
		MOVWF	ModemProcessState
MP_ModemDial02_Ret:
			RETURN
;--------------------------------------------------------------------
MP_ExpectConnect01:
		CALL	ME_ClearElapsedTime
		CALL	SetExpectConnectTimeout
		CALL	ExpectConnectInit

			MOVLW	_MP_ExpectConnect02
			GOTO	SetME_ProcessState
;--------------------------------------------------------------------
MP_ExpectConnect02:
; Wait for the command to complete
; send/receive
			CALL	RX_TX
			CALL	RX_QueueStatus
			BZ	MP_ExpectConnect02t		; empty queue
; we have data received
			BSF	Flag,_ResponseReceived
			CALL	GetByteFromRX_Queue
;		CALL	QT_SendCharME_Resp
			CALL	ExpectConnect
			BZ	MP_ExpectConnect02_OK
MP_ExpectConnect02t:
			CALL	ME_IncTime_TimeoutCheck
			BNZ	MP_ExpectConnect02_Ret	; continue to wait
; timeout
; check if we have received something
			BTFSS	Flag,_ResponseReceived
			BRA	MP_ExpectConnect02_Nothing
;			BTFSS	Flag,_Passed
;			BRA	MP_ExpectConnect02_Err
MP_ExpectConnect02_OK:
; CONNECT received
			CALL	ME_SetWaitDataTimeout
			CALL	ME_ClearElapsedTime
		MOVLW	_USER_LED_Alarm
		MOVWF	USER_LED_State
; change state
			MOVLW	_MP_SendSensorStatus
			GOTO	ME_PauseStateInit	; pause (idle loops), then specified state
;			GOTO	SetME_ProcessState
MP_ExpectConnect02_Err:
; ME Response is not 'CONNECT'
MP_ExpectConnect02_Nothing:
		MOVLW	_USER_LED_Off
		MOVWF	USER_LED_State
			MOVLW	_MP_ResetDTR_01
			GOTO	ME_PauseStateInit	; pause (idle loops), then specified state
MP_ExpectConnect02_Ret:
			RETURN
;--------------------------------------------------------------------
MP_SendSensorStatus:
#if 1
		CALL	CheckSensorStateChanges
		BTFSC	STATUS,Z
		GOTO	MP_SendSensorStatus01
		CALL	SendChangeMessage
		CALL	ResetSensorChangesFlags
MP_SendSensorStatus01:
#endif
		MOVLW	_USER_LED_Off
		MOVWF	USER_LED_State
			MOVLW	_MP_ResetDTR_01
			GOTO	ME_PauseStateInit	; pause (idle loops), then specified state
			RETURN
;--------------------------------------------------------------------
MP_ResetDTR_01:
		CALL	DeactivateDTR
			CALL	ME_DTR_ResetTimeout
			CALL	ME_ClearElapsedTime

			MOVLW	_MP_ResetDTR_02
			GOTO	ME_PauseStateInit	; pause (idle loops), then specified state
			RETURN
;--------------------------------------------------------------------
MP_ResetDTR_02:
; send/receive
			CALL	RX_TX
			CALL	RX_QueueStatus
			BZ	MP_ResetDTR_02t		; empty queue
; we have data received
			BSF	Flag,_ResponseReceived
			CALL	GetByteFromRX_Queue
;		CALL	QT_SendCharME_Resp
MP_ResetDTR_02t:
			CALL	ME_IncTime_TimeoutCheck
			BNZ	MP_ResetDTR_02_Ret	; continue to wait
; timeout
; check if we have received something
;			BTFSS	Flag,_ResponseReceived
;			BRA	MP_ResetDTR_02_Nothing
;			BTFSS	Flag,_Passed
;			BRA	MP_ResetDTR_02_Err
;MP_ResetDTR_02_OK:
; CONNECT received
;			CALL	ME_SetWaitDataTimeout
;			CALL	ME_ClearElapsedTime

		MOVLW	_USER_LED_Ready
		MOVWF	USER_LED_State
; change state
			MOVLW	_MP_ModemInit01	;_MP_WaitCD
			GOTO	ME_PauseStateInit	; pause (idle loops), then specified state
;MP_ResetDTR_02_Err:
; ME Response is not 'OK'
;MP_ResetDTR_02_Nothing:
;			GOTO	NoME_Response
MP_ResetDTR_02_Ret:
			RETURN
;--------------------------------------------------------------------
ParseModemAnswerInit:
			CLRF	ParseAnswerOnCounter
			CLRF	ParseAnswerOffCounter
			CLRF	ParseAnswerShCounter
			RETURN
;--------------------------------------------------------------------
ParseModemAnswerOkInit:
			CLRF	ParseAnswerOkCounter
			RETURN
;--------------------------------------------------------------------
; out: Flag,_OK (set only)
ParseModemAnswerOk:
		MOVWF	KeepW
		MOVLW	0x00
		SUBWF	ParseAnswerOkCounter,w
		BTFSS	STATUS,Z
		GOTO	ParseModemAnswerOk_01
; 0
		MOVLW	'O'
		SUBWF	KeepW,w
		BTFSS	STATUS,Z
		GOTO	ParseModemAnswerOkReset
		INCF	ParseAnswerOkCounter,f
		GOTO	ParseModemAnswerOkRet
ParseModemAnswerOk_01:
		MOVLW	0x01
		SUBWF	ParseAnswerOkCounter,w
		BTFSS	STATUS,Z
		GOTO	ParseModemAnswerOk_02
; 1
		MOVLW	'K'
		SUBWF	KeepW,w
		BTFSS	STATUS,Z
		GOTO	ParseModemAnswerOkReset
		INCF	ParseAnswerOkCounter,f
		GOTO	ParseModemAnswerOkRet
ParseModemAnswerOk_02:
		MOVLW	0x02
		SUBWF	ParseAnswerOkCounter,w
		BTFSS	STATUS,Z
		GOTO	ParseModemAnswerOk_03
; 2
		MOVLW	CR
		SUBWF	KeepW,w
		BTFSS	STATUS,Z
		GOTO	ParseModemAnswerOkReset
; successfully parsed
		BSF	Flag,_OK
		CALL	ParseModemAnswerOkReset
		GOTO	ParseModemAnswerOkRet
ParseModemAnswerOk_03:
ParseModemAnswerOkReset:
			CLRF	ParseAnswerOkCounter
ParseModemAnswerOkRet:
			MOVF	KeepW,w
			RETURN
;--------------------------------------------------------------------
ParseModemAnswerOn:
		MOVWF	KeepW
		MOVLW	0x00
		SUBWF	ParseAnswerOnCounter,w
		BTFSS	STATUS,Z
		GOTO	ParseModemAnswerOn_01
; 0
		MOVLW	'o'
		SUBWF	KeepW,w
		BTFSS	STATUS,Z
		GOTO	ParseModemAnswerOnReset
		INCF	ParseAnswerOnCounter,f
		GOTO	ParseModemAnswerOnRet
ParseModemAnswerOn_01:
		MOVLW	0x01
		SUBWF	ParseAnswerOnCounter,w
		BTFSS	STATUS,Z
		GOTO	ParseModemAnswerOn_02
; 1
		MOVLW	'n'
		SUBWF	KeepW,w
		BTFSS	STATUS,Z
		GOTO	ParseModemAnswerOnReset
		INCF	ParseAnswerOnCounter,f
		GOTO	ParseModemAnswerOnRet
ParseModemAnswerOn_02:
		MOVLW	0x02
		SUBWF	ParseAnswerOnCounter,w
		BTFSS	STATUS,Z
		GOTO	ParseModemAnswerOn_03
; 2
		MOVLW	CR
		SUBWF	KeepW,w
		BTFSS	STATUS,Z
		GOTO	ParseModemAnswerOnReset
; successfully parsed
		CALL	RelayOn
		CALL	SendOk
		CALL	ParseModemAnswerOnReset
		GOTO	ParseModemAnswerOnRet
ParseModemAnswerOn_03:
ParseModemAnswerOnReset:
			CLRF	ParseAnswerOnCounter
ParseModemAnswerOnRet:
			MOVF	KeepW,w
			RETURN
;--------------------------------------------------------------------
ParseModemAnswerOff:
		MOVWF	KeepW
		MOVLW	0x00
		SUBWF	ParseAnswerOffCounter,w
		BTFSS	STATUS,Z
		GOTO	ParseModemAnswerOff_01
; 0
		MOVLW	'o'
		SUBWF	KeepW,w
		BTFSS	STATUS,Z
		GOTO	ParseModemAnswerOffReset
		INCF	ParseAnswerOffCounter,f
		GOTO	ParseModemAnswerOffRet
ParseModemAnswerOff_01:
		MOVLW	0x01
		SUBWF	ParseAnswerOffCounter,w
		BTFSS	STATUS,Z
		GOTO	ParseModemAnswerOff_02
; 1
		MOVLW	'f'
		SUBWF	KeepW,w
		BTFSS	STATUS,Z
		GOTO	ParseModemAnswerOffReset
		INCF	ParseAnswerOffCounter,f
		GOTO	ParseModemAnswerOffRet
ParseModemAnswerOff_02:
		MOVLW	0x02
		SUBWF	ParseAnswerOffCounter,w
		BTFSS	STATUS,Z
		GOTO	ParseModemAnswerOff_03
; 1
		MOVLW	'f'
		SUBWF	KeepW,w
		BTFSS	STATUS,Z
		GOTO	ParseModemAnswerOffReset
		INCF	ParseAnswerOffCounter,f
		GOTO	ParseModemAnswerOffRet
ParseModemAnswerOff_03:
		MOVLW	0x03
		SUBWF	ParseAnswerOffCounter,w
		BTFSS	STATUS,Z
		GOTO	ParseModemAnswerOff_04
; 2
		MOVLW	CR
		SUBWF	KeepW,w
		BTFSS	STATUS,Z
		GOTO	ParseModemAnswerOffReset
; successfully parsed
		CALL	RelayOff
		CALL	SendOk
		CALL	ParseModemAnswerOffReset
		GOTO	ParseModemAnswerOffRet
ParseModemAnswerOff_04:
ParseModemAnswerOffReset:
			CLRF	ParseAnswerOffCounter
ParseModemAnswerOffRet:
			MOVF	KeepW,w
			RETURN
;--------------------------------------------------------------------
ParseModemAnswerSh:
		MOVWF	KeepW
		MOVLW	0x00
		SUBWF	ParseAnswerShCounter,w
		BTFSS	STATUS,Z
		GOTO	ParseModemAnswerSh_01
; 0
		MOVLW	's'
		SUBWF	KeepW,w
		BTFSS	STATUS,Z
		GOTO	ParseModemAnswerShReset
		INCF	ParseAnswerShCounter,f
		GOTO	ParseModemAnswerShRet
ParseModemAnswerSh_01:
		MOVLW	0x01
		SUBWF	ParseAnswerShCounter,w
		BTFSS	STATUS,Z
		GOTO	ParseModemAnswerSh_02
; 1
		MOVLW	'h'
		SUBWF	KeepW,w
		BTFSS	STATUS,Z
		GOTO	ParseModemAnswerShReset
		INCF	ParseAnswerShCounter,f
		GOTO	ParseModemAnswerShRet
ParseModemAnswerSh_02:
		MOVLW	0x02
		SUBWF	ParseAnswerShCounter,w
		BTFSS	STATUS,Z
		GOTO	ParseModemAnswerSh_03
; 2
		MOVLW	CR
		SUBWF	KeepW,w
		BTFSS	STATUS,Z
		GOTO	ParseModemAnswerShReset
; successfully parsed
; $$$ Send sensor flags

		MOVLW	CR
		CALL	PutByteToTX_Queue	;
		MOVLW	LF
		CALL	PutByteToTX_Queue	;
		MOVLW	'S'
		CALL	PutByteToTX_Queue	;
		MOVLW	'T'
		CALL	PutByteToTX_Queue	;
		MOVLW	'A'
		CALL	PutByteToTX_Queue	;
		MOVLW	'T'
		CALL	PutByteToTX_Queue	;
		MOVLW	'U'
		CALL	PutByteToTX_Queue	;
		MOVLW	'S'
		CALL	PutByteToTX_Queue	;
		MOVLW	':'
		CALL	PutByteToTX_Queue	;

		MOVLW	'-'
		BTFSC	PORTC,_SensorIn
		MOVLW	'+'
		CALL	PutByteToTX_Queue	;


		MOVLW	' '
		CALL	PutByteToTX_Queue	;
		MOVLW	'R'
		CALL	PutByteToTX_Queue	;
		MOVLW	':'
		CALL	PutByteToTX_Queue	;

		MOVLW	'-'
		BTFSC	RAMportC,_Relay
		MOVLW	'+'
		CALL	PutByteToTX_Queue	;

		CALL	SendOk
		CALL	ParseModemAnswerShReset
		GOTO	ParseModemAnswerShRet
ParseModemAnswerSh_03:
ParseModemAnswerShReset:
			CLRF	ParseAnswerShCounter
ParseModemAnswerShRet:
			MOVF	KeepW,w
			RETURN
;--------------------------------------------------------------------
_NumberTimeout	EQU	0xFFFF
SetNumberTimeout:
			CALL	ClearElapsedTime
			MOVLW	0x02
			MOVWF	TimeoutG
			MOVLW	HIGH	_NumberTimeout
			MOVWF	TimeoutH
			MOVLW	LOW	_NumberTimeout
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
			GOTO	IncElapsedTime01
			INCFSZ	ElapsedTimeH,f
			GOTO	IncElapsedTimeRet
			INCF	ElapsedTimeG,f
			RETURN
IncElapsedTime01:
			GOTO	IncElapsedTimeRet
IncElapsedTimeRet:
			RETURN

;--------------------------------------------------------------------
; Fixed timing: 18 cycles (incl. CALL)
TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare highest bytes
			MOVF	TimeoutG,w		;
			SUBWF	ElapsedTimeG,w		; W:=ElapsedTimeG-nn
			BTFSS	STATUS,Z
			GOTO	TE_TimeoutG		; ElapsedTimeH>SpecifiedTimeH
; Compare higher bytes
			MOVF	TimeoutH,w		;
			SUBWF	ElapsedTimeH,w		; W:=ElapsedTimeH-nn
			BTFSS	STATUS,Z
			GOTO	TE_TimeoutL
; Compare lower bytes
			MOVF	TimeoutL,W		;
			SUBWF	ElapsedTimeL,w		;W:=ElapsedTimeL-nn
			BTFSS	STATUS,C
			GOTO	TE_Exit
			NOP
; If ElapsedTime>Timeout Value then we're here
;Timeout:
			BSF	STATUS,Z
			RETLW	0x00		; Timeout has been reached
TE_TimeoutG:
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
TE_TimeoutL:
			NOP
			BTFSS	STATUS,C
			GOTO	TE_Exit
			NOP
			BSF	STATUS,Z
			RETLW	0x00		; Timeout has been reached
TE_Exit:
			BCF	STATUS,Z	; Timeout hasn't been reached
			RETLW	0xFF

;--------------------------------------------------------------------
_ME_WaitDataTimeout		EQU	D'15000'		;
_ME_WaitDataTimeoutG		EQU	D'0'
ME_SetWaitDataTimeout:
			MOVLW	_ME_WaitDataTimeoutG
			MOVWF	ME_TimeoutG
			MOVLW	HIGH	_ME_WaitDataTimeout
			MOVWF	ME_TimeoutH
			MOVLW	LOW	_ME_WaitDataTimeout
			MOVWF	ME_TimeoutL
			RETURN
;--------------------------------------------------------------------
; Timing: 7 (including CALL)
ME_ClearElapsedTime:
			CLRF	ME_ElapsedTimeG
			CLRF	ME_ElapsedTimeH
			CLRF	ME_ElapsedTimeL
			RETURN

;--------------------------------------------------------------------
; Timing: 9 commands (incl. CALL)
ME_IncElapsedTime:
			INCFSZ	ME_ElapsedTimeL,f
			BRA	ME_IE0
			INCFSZ	ME_ElapsedTimeH,f
			BRA	ME_IncElapsedTimeRet
			INCF	ME_ElapsedTimeG,f
			RETURN
ME_IE0:
			BRA	ME_IncElapsedTimeRet
ME_IncElapsedTimeRet:
			RETURN
;--------------------------------------------------------------------
ME_IncTime_TimeoutCheck:
			RCALL	ME_IncElapsedTime
;			BRA	ME_TimeoutCheck
;--------------------------------------------------------------------
; Fixed timing: 15 cycles (incl. CALL)
ME_TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare highest bytes
			MOVF	ME_TimeoutG,w		;
			SUBWF	ME_ElapsedTimeG,w		; W:=ElapsedTimeG-nn
			BNZ	ME_TE_TimeoutG		; ElapsedTimeH>SpecifiedTimeH
; Compare higher bytes
			MOVF	ME_TimeoutH,w		;
			SUBWF	ME_ElapsedTimeH,w		; W:=ElapsedTimeH-nn
			BNZ	ME_TE_TimeoutL
; Compare lower bytes
			MOVF	ME_TimeoutL,W		;
			SUBWF	ME_ElapsedTimeL,w		;W:=ElapsedTimeL-nn
			BNC	ME_TE_Exit
			NOP
; If ElapsedTime>Timeout Value then we're here
ME_Timeout:
			BSF	STATUS,Z
			RETLW	0x00		; Timeout has been reached
ME_TE_TimeoutG:
			BRA	ME_TE_TimeoutG1
ME_TE_TimeoutG1:
			NOP
ME_TE_TimeoutL:
			NOP
			BNC	ME_TE_Exit
			NOP
			BSF	STATUS,Z
			RETLW	0x00		; Timeout has been reached
ME_TE_Exit:
			BCF	STATUS,Z	; Timeout hasn't been reached
			RETLW	0x01

;--------------------------------------------------------------------
SerialTest:
		CALL	RX_TX

			CALL	HW_SerialCheckTX_Status
			BTFSS	STATUS,Z
			GOTO	SerialTestRet	; still transmitting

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
		MOVLW	'E'
		CALL	PutByteToTX_Queue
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
; reset sensor state and flags
			CLRF	SensorData
			GOTO	ResetSensorChangesFlags

;--------------------------------------------------------------------
; mod: FSR
SensorProcess:
		MOVF	SensorState0,w

		MOVWF	SensorProcessState
		ANDLW	0x0F
		MOVWF	temp
			MOVLW	_NumberOfSensorProcessStates
			SUBWF	temp,w			; W:=State-nn
			BTFSC	STATUS,C
			GOTO	SensorProcessBranchError		; C=0 if (-)
			MOVF	temp,w
			MOVWF	OffsetL
#if _NEXT_CMD==4
; multiply by 4
				BCF	STATUS,C
				RLCF	OffsetL,f
				RLCF	OffsetH,f
				RLCF	OffsetL,f
				RLCF	OffsetH,f
#else
		ERROR
#endif
			MOVLW	LOW	SensorProcessBranchTable		;
			ADDWF	OffsetL,f
			MOVLW	HIGH	SensorProcessBranchTable
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	OffsetL,w		
			MOVWF	PCL			; load computed offset in PCL
SensorProcessBranchTable:
_SP_Init		EQU	($-SensorProcessBranchTable)/_NEXT_CMD
			GOTO	SP_Init
_SP_LowToHigh		EQU	($-SensorProcessBranchTable)/_NEXT_CMD
			GOTO	SP_LowToHigh
_SP_HighToLow		EQU	($-SensorProcessBranchTable)/_NEXT_CMD
			GOTO	SP_HighToLow
_SP_High		EQU	($-SensorProcessBranchTable)/_NEXT_CMD
			GOTO	SP_High
_SP_Low			EQU	($-SensorProcessBranchTable)/_NEXT_CMD
			GOTO	SP_Low
SensorProcessBranchTableEnd	EQU	$
_NumberOfSensorProcessStates	EQU	(SensorProcessBranchTableEnd-SensorProcessBranchTable)/_NEXT_CMD
SensorProcessBranchError:		
; System error
			MOVLW	_SP_BranchError	; error code
			GOTO	CriticalError
;--------------------------------------------------------------------
; updates SP state and flags
UpdateSP_State:
			MOVF	SensorProcessState,w
	MOVWF	SensorState0
			RETURN
;--------------------------------------------------------------------
SetSP_Counter:
			MOVLW	(0x0F << 4)
			IORWF	SensorProcessFlags,f
			RETURN
;--------------------------------------------------------------------
; out: zero flag is set if 0x00
DecSP_Counter:
; check for zero, if = 0, do nothing
			MOVF	SensorProcessFlags,w
			MOVWF	temp
			SWAPF	temp,f
			MOVLW	0x0F
			ANDWF	temp,w
			BTFSS	STATUS,Z
			GOTO	DecSP_Counter01
; do nothing
			BSF	STATUS,Z
			RETURN
DecSP_Counter01:
			ADDLW	0xFF	; +(-1)
		ANDLW	0x0F
			MOVWF	temp
			BCF	STATUS,C
			SWAPF	temp,f
			MOVLW	0x0F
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
			CALL	SetSP_Counter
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
			CALL	SetSP_Counter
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
			CALL	SetSP_Counter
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
;	CALL	RelayOff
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
;	CALL	RelayOn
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
ExpectOK_Init:
			CLRF	ExpectOK_Pointer
			RETURN
;--------------------------------------------------------------------
; out: zero flag is set if '<CR><LF>OK<CR><LF>' detected
ExpectOK:
; keep WREG
			MOVFF	WREG,KeepW_01
		RCALL	ExpectOK_Sub
			MOVF	WREG,w	; update zero flag
			BZ	ExpectOK_RetZ	; success, already finished
; compare chars
			SUBWF	KeepW_01,w
			BZ	ExpectOK_CheckLastZ
; miscompare, try to verify as the first char
			CLRF	ExpectOK_Pointer
		RCALL	ExpectOK_Sub
			MOVF	WREG,w	; update zero flag
			BZ	ExpectOK_RetZ	; success, this was the last one == the first (empty table)
; compare first chars
			SUBWF	KeepW_01,w
			BZ	ExpectOK_CheckLastZ
			BRA	ExpectOK_RetNone
ExpectOK_CheckLastZ:
; check if this is the last character
			INCF	ExpectOK_Pointer,f
		RCALL	ExpectOK_Sub
			MOVF	WREG,w	; update zero flag
			BZ	ExpectOK_RetZ	; success, this was the last one
; continue with next
;			BRA	ExpectOK_RetNone
ExpectOK_RetNone:
			BCF	STATUS,Z
			BRA	ExpectOK_Ret
ExpectOK_RetZ:
			BSF	STATUS,Z
ExpectOK_Ret:
			MOVFF	KeepW_01,WREG
			RETURN
;--------------------------------------------------------------------
ExpectOK_Sub:
			MOVF	ExpectOK_Pointer,w
			MOVWF	OffsetL
			ADDWF	OffsetL,f
; check pointer range
			SUBLW	(ExpectOK_Branch_TableEnd-ExpectOK_Branch_Table)/_NEXT_CMD_REL
			BNC	ExpectOK_Error
			MOVLW	LOW	ExpectOK_Branch_Table	;
			ADDWF	OffsetL,f		;
			MOVLW	HIGH	ExpectOK_Branch_Table
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	OffsetL,w
			MOVWF	PCL			; load computed offset in PCL
ExpectOK_Branch_Table:
			RETLW	CR
			RETLW	LF
			RETLW	'O'
			RETLW	'K'
			RETLW	CR
			RETLW	LF
			RETLW	0x00
ExpectOK_Branch_TableEnd:
ExpectOK_Error:
			MOVLW	_ExpectOK_Error
			GOTO	CriticalErrorReboot
;--------------------------------------------------------------------
ExpectConnectInit:
			CLRF	ExpectConnectPointer
			RETURN
;--------------------------------------------------------------------
; out: zero flag is set if 'CONNECT' detected
ExpectConnect:
; keep WREG
			MOVFF	WREG,KeepW_01
		RCALL	ExpectConnect_Sub
			MOVF	WREG,w	; update zero flag
			BZ	ExpectConnect_RetZ	; success, already finished
; compare chars
			SUBWF	KeepW_01,w
			BZ	ExpectConnect_CheckLastZ
; miscompare, try to verify as the first char
			CLRF	ExpectConnectPointer
		RCALL	ExpectConnect_Sub
			MOVF	WREG,w	; update zero flag
			BZ	ExpectConnect_RetZ	; success, this was the last one == the first (empty table)
; compare first chars
			SUBWF	KeepW_01,w
			BZ	ExpectConnect_CheckLastZ
			BRA	ExpectConnect_RetNone
ExpectConnect_CheckLastZ:
; check if this is the last character
			INCF	ExpectConnectPointer,f
		RCALL	ExpectConnect_Sub
			MOVF	WREG,w	; update zero flag
			BZ	ExpectConnect_RetZ	; success, this was the last one
; continue with next
;			BRA	ExpectConnect_RetNone
ExpectConnect_RetNone:
			BCF	STATUS,Z
			BRA	ExpectConnect_Ret
ExpectConnect_RetZ:
			BSF	STATUS,Z
ExpectConnect_Ret:
			MOVFF	KeepW_01,WREG
			RETURN
;--------------------------------------------------------------------
ExpectConnect_Sub:
			MOVF	ExpectConnectPointer,w
			MOVWF	OffsetL
			ADDWF	OffsetL,f
; check pointer range
			SUBLW	(ExpectConnBranch_TableEnd-ExpectConnBranch_Table)/_NEXT_CMD_REL
			BNC	ExpectOK_Error
			MOVLW	LOW	ExpectConnBranch_Table	;
			ADDWF	OffsetL,f		;
			MOVLW	HIGH	ExpectConnBranch_Table
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	OffsetL,w
			MOVWF	PCL			; load computed offset in PCL
ExpectConnBranch_Table:
			RETLW	'C'
			RETLW	'O'
			RETLW	'N'
			RETLW	'N'
			RETLW	'E'
			RETLW	'C'
			RETLW	'T'
			RETLW	0x00
ExpectConnBranch_TableEnd:
ExpectConnect_Error:
			MOVLW	_ExpectConnect_Error
			GOTO	CriticalErrorReboot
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
CriticalErrorReboot:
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
		RESET

;----------------- Display Hexadecimal Value (Byte) -----------------
DisplayHexValue:
			MOVWF	HexValue
			SWAPF	HexValue,w
; process higher 4 bits
			CALL	DisplayHex01
; Process lower 4 Bits
			MOVF	HexValue,w
			CALL	DisplayHex01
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
			GOTO	$+_NEXT_CMD
			GOTO	$+_NEXT_CMD
			GOTO	$+_NEXT_CMD
			GOTO	$+_NEXT_CMD
			GOTO	$+_NEXT_CMD
			GOTO	$+_NEXT_CMD
			GOTO	$+_NEXT_CMD
			GOTO	$+_NEXT_CMD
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
ActivateDTR:
			BCF	RAMportC,_DTR_Out
			GOTO	UpdatePortC
;--------------------------------------------------------------------
DeactivateDTR:
			BSF	RAMportC,_DTR_Out
			GOTO	UpdatePortC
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
; out: zero flag is set if CD is not active
ReadCD_State:
			BSF	STATUS,Z
#if CD_TEST
; for testing only
			BTFSC	PORTC,_CD_In
#else
			BTFSS	PORTC,_CD_In
#endif
			BCF	STATUS,Z
			RETURN
;--------------------------------------------------------------------
PowerOnInit:
; disable interrupts
			CLRF	INTCON

; Set Bank 0 (00h-7fh)
;			BCF	STATUS,RP1
;			BCF	STATUS,RP0

; Set Bank 1 (80h -ffh)
;			BSF	STATUS,RP0
; set operating mode for PORTA - digital operations
			MOVLW	(1<<PCFG2)|(1<<PCFG1)
			MOVWF	ADCON1	;	& 0x7F

; initialize ports
			MOVLW	_Init_A
			MOVWF	TRISA		; Set data direction for PORTA
			MOVLW	_Init_B
			MOVWF	TRISB		; Set data direction for PORTB
			MOVLW	_Init_C
			MOVWF	TRISC		; Set data direction for PORTC
;			BCF	STATUS,RP0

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
