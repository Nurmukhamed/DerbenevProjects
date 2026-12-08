; Date: 2005-0212
;------- Project 'PBX2NK main part' -------
; Status: initial
; Schema: N/A yet

#define CLOCK	D'7372800'
#define	PIC18F252	1

#define HW_RX_INTERRUPT	1
#define HW_TX_INTERRUPT	0

#define SIEMENS_C55	0
#define NOKIA_3100	1
#define NOKIA_2280	2

#define ME_TYPE NOKIA_2280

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
;	__CONFIG	_CONFIG5H, _CPB_OFF_5H & _CPD_OFF_5H
	__CONFIG	_CONFIG5H, _CPB_ON_5H & _CPD_ON_5H
	__CONFIG	_CONFIG6L, _WRT0_OFF_6L & _WRT1_OFF_6L & _WRT2_OFF_6L & _WRT3_OFF_6L 

	__CONFIG	_CONFIG6H, _WRTC_OFF_6H & _WRTB_OFF_6H & _WRTD_OFF_6H
;	__CONFIG	_CONFIG6H, _WRTC_ON_6H & _WRTB_OFF_6H & _WRTD_OFF_6H
; Configuration registers (300000-3000FFh) write protected
; This bit is read only, and cannot be changed in User mode.

	__CONFIG	_CONFIG7L, _EBTR0_ON_7L & _EBTR1_OFF_7L & _EBTR2_OFF_7L & _EBTR3_OFF_7L

;	__CONFIG	_CONFIG7H, _EBTRB_OFF_7H
	__CONFIG	_CONFIG7H, _EBTRB_ON_7H
; Boot Block (000000-0001FFh) protected from Table Reads executed in other blocks

;--------------------------------------------------------------------

			ORG	0000h
			GOTO	StartBoot

#INCLUDE		"ram.asm"
#INCLUDE		"pins.asm"
#INCLUDE		"const.asm"

;--------------------------------------------------------------------
; High priority interrupt vector
; This code will start executing when a high priority interrupt occurs or
; when any interrupt occurs if interrupt priorities are not enabled.

			ORG	0x0008

			GOTO	Start_0x0500+_NEXT_CMD
;			bra	HighInt		; go to high priority interrupt routine

;--------------------------------------------------------------------
; Low priority interrupt vector and routine
; This code will start executing when a low priority interrupt occurs.
; This code can be removed if low priority interrupts are not used.

			ORG	0x0018
			GOTO	Start_0x0500+_NEXT_CMD*2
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
StartBoot:
#if DEBUG
; $$$ DELETEME
	CALL	ME_KeyboardInit
		MOVLW	_ME_Button1
		CALL	ME_KeyboardDial
	BRA	$
		GOTO	Start
#endif
#include		"bootldr.asm"
			GOTO	Start_0x0500
			FILL	(RESET), (Start_0x0500-$)
;--------------------------------------------------------------------
; Bootloader:
			ORG	0x0500
Start_0x0500:
			GOTO	Start		; start
			GOTO	IntHandle	; IntHandleHigh
			GOTO	IntHandleLow	; not used - should never occur

;--------------------------------------------------------------------
; Main program
Start:
#if DEBUG
	CALL	GetNextFindData
	GOTO	Start
#endif
			MOVLB	0x00
			CLRWDT
			CALL	PowerOnInit
; initialize hardware
			CALL	RingDisable
			CALL	BridgeDisconnect
			CALL	InitHW_SerialTX_RX
			CALL	ME_KeyboardInit
; wait
			CALL	PowerupDelay
#if DEBUG
			CALL	InitHW_SerialTX_RX
			CALL	InitSerial
			CALL	FBUS_VarInit
;	CALL	SendCommandToGetStatus
;		CALL	SendCheckHW_SW_Command
			MOVLW	0x02
			CALL	SendCommandNN
	BRA	$
#endif
#if 0

			CALL	InitHW_SerialTX_RX
			CALL	InitSerial
			CALL	FBUS_VarInit

	MOVLW	0x41
	MOVWF	FBUS_PacketNumber
;	CALL	SendCommand03

;	CALL	SendNetworkStatusCommand

	CALL	ParseME_ResponseInit
;	BRA	xxy
	MOVLW	0x1E
	CALL	ParseME_Response
	BNZ	xx0
	MOVLW	0x10
	CALL	ParseME_Response
	BNZ	xx0
	MOVLW	0x00
	CALL	ParseME_Response
	BNZ	xx0
	MOVLW	0x01
	CALL	ParseME_Response
	BNZ	xx0
	MOVLW	0x00
	CALL	ParseME_Response
	BNZ	xx0
	MOVLW	0x08
	CALL	ParseME_Response
	BNZ	xx0
	MOVLW	0x01
	CALL	ParseME_Response
	BNZ	xx0
	MOVLW	0x50
	CALL	ParseME_Response
	BNZ	xx0
	MOVLW	0x00
	CALL	ParseME_Response
	BNZ	xx0
	MOVLW	0x0C
	CALL	ParseME_Response
	BNZ	xx0
	MOVLW	0x01
	CALL	ParseME_Response
	BNZ	xx0
	MOVLW	0x00
	CALL	ParseME_Response
	BNZ	xx0
	MOVLW	0x01
	CALL	ParseME_Response
	BNZ	xx0
	MOVLW	0x40
	CALL	ParseME_Response
	BNZ	xx0
	MOVLW	0x1F
	CALL	ParseME_Response
	BNZ	xx0
	MOVLW	0x05
	CALL	ParseME_Response
;	BNZ	xx0

	CALL	DecodeME_Answer
	sleep

	MOVLW	0x01
	CALL	ParseME_Response
	BNZ	xx0
	MOVLW	0x81
	CALL	ParseME_Response
	BNZ	xx0
	MOVLW	0x00
	CALL	ParseME_Response
	BNZ	xx0
	MOVLW	0x00
	CALL	ParseME_Response
	BNZ	xx0
	MOVLW	0x00
	CALL	ParseME_Response
	BNZ	xx0
	MOVLW	0x00
	CALL	ParseME_Response
	BNZ	xx0
	MOVLW	0x01
	CALL	ParseME_Response
	BNZ	xx0
	MOVLW	0x47
	CALL	ParseME_Response
	BNZ	xx0
	MOVLW	0x1F
	CALL	ParseME_Response
	BNZ	xx0
	MOVLW	0x7A
	CALL	ParseME_Response
	BNZ	xx0
	bra	loop
xx0:
		MOVLW	0x7F
		SUBWF	PMR_CmdType,w
		BTFSS	STATUS,Z
		CALL	SendConfirmationToME
loop:
	bra	loop
; #############
	CALL	ParseME_ResponseInit
	MOVLW	0x55
	CALL	ParseME_Response
	MOVLW	0x55
	CALL	ParseME_Response
	MOVLW	0x55
	CALL	ParseME_Response
	MOVLW	0x55
	CALL	ParseME_Response
xxy:
	MOVLW	0x1E
	CALL	ParseME_Response
	MOVLW	0x10
	CALL	ParseME_Response
	MOVLW	0x00
	CALL	ParseME_Response
	MOVLW	0xD2
	CALL	ParseME_Response
	MOVLW	0x00
	CALL	ParseME_Response
	MOVLW	0x2B
	CALL	ParseME_Response
	MOVLW	0x01
	CALL	ParseME_Response
	MOVLW	0x00
	CALL	ParseME_Response
	MOVLW	0x00
	CALL	ParseME_Response
	MOVLW	0x03
	CALL	ParseME_Response
	MOVLW	0x56
	CALL	ParseME_Response
	MOVLW	0x20
	CALL	ParseME_Response
	MOVLW	0x30
	CALL	ParseME_Response
	MOVLW	0x35
	CALL	ParseME_Response
	MOVLW	0x2E
	CALL	ParseME_Response
	MOVLW	0x30
	CALL	ParseME_Response
	MOVLW	0x32
	CALL	ParseME_Response
	MOVLW	0x20
	CALL	ParseME_Response
	MOVLW	0x20
	CALL	ParseME_Response
	MOVLW	0x20
	CALL	ParseME_Response
	MOVLW	0x20
	CALL	ParseME_Response
	MOVLW	0x20
	CALL	ParseME_Response
	MOVLW	0x0A
	CALL	ParseME_Response
	MOVLW	0x31
	CALL	ParseME_Response
	MOVLW	0x34
	CALL	ParseME_Response
	MOVLW	0x2D
	CALL	ParseME_Response
	MOVLW	0x30
	CALL	ParseME_Response
	MOVLW	0x31
	CALL	ParseME_Response
	MOVLW	0x2D
	CALL	ParseME_Response
	MOVLW	0x30
	CALL	ParseME_Response
	MOVLW	0x34
	CALL	ParseME_Response
	MOVLW	0x0A
	CALL	ParseME_Response
	MOVLW	0x52
	CALL	ParseME_Response
	MOVLW	0x48
	CALL	ParseME_Response
	MOVLW	0x2D
	CALL	ParseME_Response
	MOVLW	0x31
	CALL	ParseME_Response
	MOVLW	0x39
	CALL	ParseME_Response
	MOVLW	0x0A
	CALL	ParseME_Response
	MOVLW	0x28
	CALL	ParseME_Response
	MOVLW	0x63
	CALL	ParseME_Response
	MOVLW	0x29
	CALL	ParseME_Response
	MOVLW	0x20
	CALL	ParseME_Response
	MOVLW	0x4E
	CALL	ParseME_Response
	MOVLW	0x4D
	CALL	ParseME_Response
	MOVLW	0x50
	CALL	ParseME_Response
	MOVLW	0x2E
	CALL	ParseME_Response
	MOVLW	0x00
	CALL	ParseME_Response
	MOVLW	0x01
	CALL	ParseME_Response
	MOVLW	0x40
	CALL	ParseME_Response
	MOVLW	0x00
	CALL	ParseME_Response
	MOVLW	0x6B
	CALL	ParseME_Response
	MOVLW	0xAA
	CALL	ParseME_Response

	MOVLW	0x1E
	CALL	ParseME_Response
#endif
WarmStart:
			CALL	RingDisable
			CALL	BridgeDisconnect
			CALL	DetectTerminalActivityInit

			CALL	InitHW_SerialTX_RX
			CALL	InitSerial
			CALL	FBUS_VarInit
;--------------------------------------------------------------------
			CALL	ProcessME_Init
			CALL	ProcessUserLED_Init

		MOVLW	_USER_LED_Ready
		MOVWF	USER_LED_State
;--------------------------------------------------------------------
			CALL	EnableInterrupts
#if 0
TestLoop:
	CLRWDT
	MOVLW	0x55
	CALL	HW_SerialSendByteW
	MOVLW	0xAA
	CALL	HW_SerialSendByteW
	MOVLW	0x00
	CALL	HW_SerialSendByteW
	MOVLW	0xFF
	CALL	HW_SerialSendByteW
	BRA	TestLoop
#endif
;--------------------------------------------------------------------
; Main loop is here:
MainLoop:
			CLRWDT
			CALL	ProcessME
			CALL	DetectTerminalActivity	; 16
			BTFSC	STATUS,Z
			GOTO	TerminalMenu

;			CALL	ProcessUserLED

			BRA	MainLoop

;--------------------------------------------------------------------
; in: ME_Data
DecodeME_Answer:
;
			LFSR	FSR1,ME_Data
;			MOVF	POSTINC1,w	; dummy read
			CALL	DecodeME_VerifyIncomingCall
			BTFSS	STATUS,Z
			CALL	ActLEDon

			LFSR	FSR1,ME_Data
;			MOVF	POSTINC1,w	; dummy read
			CALL	DecodeME_VerifyTerminatedCall
			BTFSS	STATUS,Z
			CALL	ActLEDoff
;
DecodeME_AnswerRet:
			RETURN
DecodeME_AnswerError:
			MOVLW	_DecodeME_AnswerError
			GOTO	CriticalErrorReboot
;--------------------------------------------------------------------
; out: zero flag is clear if "Incoming call"
DecodeME_VerifyIncomingCall:
			MOVLW	0x01
			SUBWF	POSTINC1,w
			BNZ	DecodeME_VerifyIncomingCallNA
			MOVLW	0x50
			SUBWF	POSTINC1,w
			BNZ	DecodeME_VerifyIncomingCallNA
			MOVLW	0x00
			SUBWF	POSTINC1,w
			BNZ	DecodeME_VerifyIncomingCallNA
			MOVLW	0x0C
			SUBWF	POSTINC1,w
			BNZ	DecodeME_VerifyIncomingCallNA
			MOVLW	0x01
			SUBWF	POSTINC1,w
			BNZ	DecodeME_VerifyIncomingCallNA
			MOVLW	0x00
			SUBWF	POSTINC1,w
			BNZ	DecodeME_VerifyIncomingCallNA
			MOVLW	0x01
			SUBWF	POSTINC1,w
			BNZ	DecodeME_VerifyIncomingCallNA
; "Incoming call"
			BCF	STATUS,Z
			RETLW	0xFF
; "Incoming call" not detected
DecodeME_VerifyIncomingCallNA:
			BSF	STATUS,Z
			RETLW	0x00
;--------------------------------------------------------------------
; out: zero flag is clear if "Incoming call"
DecodeME_VerifyTerminatedCall:
			MOVLW	0x01
			SUBWF	POSTINC1,w
			BNZ	DecodeME_VerifyTerminatedCallNA
			MOVLW	0x50
			SUBWF	POSTINC1,w
			BNZ	DecodeME_VerifyTerminatedCallNA
			MOVLW	0x00
			SUBWF	POSTINC1,w
			BNZ	DecodeME_VerifyTerminatedCallNA
			MOVLW	0x0C
			SUBWF	POSTINC1,w
			BNZ	DecodeME_VerifyTerminatedCallNA
			MOVLW	0x00
			SUBWF	POSTINC1,w
			BNZ	DecodeME_VerifyTerminatedCallNA
			MOVLW	0x00
			SUBWF	POSTINC1,w
			BNZ	DecodeME_VerifyTerminatedCallNA
			MOVLW	0x01
			SUBWF	POSTINC1,w
			BNZ	DecodeME_VerifyTerminatedCallNA
; "Terminated call"
			BCF	STATUS,Z
			RETLW	0xFF
; "Incoming call" not detected
DecodeME_VerifyTerminatedCallNA:
			BSF	STATUS,Z
			RETLW	0x00

;--------------------------------------------------------------------
ProcessME_Init:
			CALL	RingVoltageDisable
			CALL	RingDisable
			GOTO	ME_InitState
;--------------------------------------------------------------------
; ME process
ProcessME:
				MOVLW	_NumberOfME_ProcessStates
				SUBWF	ME_ProcessState,w			; W:=State-nn
				BTFSC	STATUS,C
				GOTO	ME_BranchError		; C=0 if (-)
				MOVF	ME_ProcessState,w
				MOVWF	ProcessME_OffsetL
				CLRF	ProcessME_OffsetH
#if _NEXT_CMD==4
; multiply by 4
				BCF	STATUS,C
				RLCF	ProcessME_OffsetL,f
				RLCF	ProcessME_OffsetH,f
				RLCF	ProcessME_OffsetL,f
				RLCF	ProcessME_OffsetH,f
#else
		ERROR
#endif
				MOVLW	LOW ME_BranchTable		;
				ADDWF	ProcessME_OffsetL,f		;
				MOVLW	HIGH ME_BranchTable
				ADDWFC	ProcessME_OffsetH,w
				MOVWF	PCLATH
				MOVF	ProcessME_OffsetL,w		
				MOVWF	PCL			; load computed offset in PCL
ME_BranchTable:
_ME_InitState			EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_InitState
_ME_CheckHW_01			EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_CheckHW_01
_ME_CheckHW_02			EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_CheckHW_02
_ME_CheckHW_02r			EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_CheckHW_02r
_ME_CheckHW_02a			EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_CheckHW_02a
_ME_EnableStatusMessages01	EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_EnableStatusMessages01
_ME_EnableStatusMessages02	EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_EnableStatusMessages02
_ME_GetIMEI_01			EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_GetIMEI_01
_ME_GetIMEI_02			EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_GetIMEI_02
_ME_WaitForCalls01		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_WaitForCalls01
_ME_WaitForCalls02		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_WaitForCalls02
_ME_WaitForCalls03		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_WaitForCalls03
_ME_WaitForCalls04		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_WaitForCalls04
_ME_WaitForFirstDigit01		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_WaitForFirstDigit01
_ME_WaitForFirstDigit02		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_WaitForFirstDigit02
_ME_GetNumber01			EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_GetNumber01
_ME_GetNumber02			EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_GetNumber02
_ME_GenBusyTone01		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_GenBusyTone01
_ME_GenBusyTone02		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_GenBusyTone02
_ME_DialTest01s			EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_DialTest01s
_ME_DialTest02s			EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_DialTest02s
_ME_DialoutPart1_01		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_DialoutPart1_01
_ME_DialoutPart1_02		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_DialoutPart1_02
_ME_DialoutPart2_01		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_DialoutPart2_01
_ME_DialoutPart2_02		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_DialoutPart2_02
_ME_DialoutPart3_01		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_DialoutPart3_01
_ME_DialoutPart3_02		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_DialoutPart3_02
_ME_HaltState			EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_HaltState
_ME_OH_Verify01			EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_OH_Verify01
_ME_OH_Verify02			EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_OH_Verify02
_ME_HUP_Verify01		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_HUP_Verify01
_ME_HUP_Verify02		EQU	($-ME_BranchTable)/_NEXT_CMD
				GOTO	ME_HUP_Verify02
ME_BranchTable_End		EQU	$
_NumberOfME_ProcessStates	EQU	(ME_BranchTable_End-ME_BranchTable)/_NEXT_CMD
ME_BranchError:		
; System error
			MOVLW	_ME_BranchError	; error code
			GOTO	CriticalErrorReboot

;--------------------------------------------------------------------
SetME_ProcessState:
			MOVWF	ME_ProcessState
			RETURN

;--------------------------------------------------------------------
ME_InitState:
; 
;			MOVLW	_NoME_Response
;			MOVWF	ME_LED_State
		CALL	ActLEDoff
		CALL	ME_LEDoff

		CALL	SendCommandFindInit
		MOVLW	_ME_EnableStatusMessages01
;			MOVLW	_ME_CheckHW_01
;			MOVLW	_ME_GetIMEI_01
;		MOVLW	_ME_DialoutPart1_01
;		MOVLW	_ME_DialoutPart3_01
			GOTO	SetME_ProcessState
;--------------------------------------------------------------------
ME_DialTest01s:
			CALL	ME_SetWaitDataTimeoutShort
;			CALL	ME_SetWaitDataTimeout
;			CALL	ME_SetWaitIdleTimeout
			CALL	ME_ClearElapsedTime
;		CALL	SendGetIMEI_Command

			CALL	DialTest01
;			CALL	SendEnableNotifications
;			CALL	ReleaseCall
;			CALL	SendCommandToGetStatus
;			CALL	SendEnableStatusMessagesCommand
			BNZ	ME_DialTest01s_Err

			BCF	ME_Flags,_ResponseReceived
			BCF	ME_Flags,_GotAckFromME
			CALL	ParseME_ResponseInit
			MOVLW	_ME_DialTest02s
			GOTO	SetME_ProcessState
ME_DialTest01s_Err:
;	MOVLW	0x04
;	CALL	T_SendChar
; go there anyway
; change state
			MOVLW	_ME_DialTest02s
			GOTO	SetME_ProcessState
;--------------------------------------------------------------------
ME_DialTest02s:
; Wait for the command to complete
; send/receive
			CALL	RX_TX

			CALL	RX_QueueStatus
			BZ	ME_DialTest02st		; empty queue
; we have data received
			BSF	ME_Flags,_ResponseReceived
			CALL	GetByteFromRX_Queue
;		CALL	PutByteToTTX_Queue
			CALL	ParseME_Response
			BZ	ME_DialTest02sC
; we have finished data packet from ME now
; check if we have an "ACK" packet from ME
		MOVLW	0x7F
		SUBWF	PMR_CmdType,w
		BNZ	ME_DialTest02sB
; "ACK" packet
		CALL	GetNextFBUS_PacketNumber
;		INCF	FBUS_PacketNumber,f
			BSF	ME_Flags,_GotAckFromME
ME_DialTest02sD:
		CALL	ME_ClearElapsedTime
		GOTO	ME_DialTest02s_Ret
ME_DialTest02sB:		
; packet is not 'ACK' packet from ME
; decode packet data here
		CALL	DecodeME_Answer
;	CALL	DisableInterrupts
;	CALL	PrintConfirmationPacket
		MOVF	TX_ByteCounterH,f
		BNZ	ME_DialTest02sE
; if TX queue is long enough, do not send any extra commands to ME

		CALL	SendConfirmationToME
ME_DialTest02sE:
		BRA	ME_DialTest02sD
ME_DialTest02sC:
ME_DialTest02st:
			CALL	ME_IncTime_TimeoutCheck
			BNZ	ME_DialTest02s_Ret	; continue to wait
; timeout
			CALL	ME_SetWaitDataTimeout01
			CALL	ME_ClearElapsedTime
; change state
		MOVLW	_ME_DialTest01s
			GOTO	SetME_ProcessState
ME_DialTest02s_Ret:
			RETURN
;--------------------------------------------------------------------
ME_DialoutPart1_01:
			CALL	ME_SetWaitDataTimeoutShort
;			CALL	ME_SetWaitDataTimeout
;			CALL	ME_SetWaitIdleTimeout
			CALL	ME_ClearElapsedTime

			CALL	DialoutPart1_Test
			BNZ	ME_DialoutPart1_01_Err

			BCF	ME_Flags,_ResponseReceived
			BCF	ME_Flags,_GotAckFromME
			CALL	ParseME_ResponseInit
			MOVLW	_ME_DialoutPart1_02
			GOTO	SetME_ProcessState
ME_DialoutPart1_01_Err:
;	MOVLW	0x04
;	CALL	T_SendChar
; go there anyway
; change state
			MOVLW	_ME_DialoutPart1_02
			GOTO	SetME_ProcessState
			RETURN
;--------------------------------------------------------------------
ME_DialoutPart1_02:
; Wait for the command to complete
; send/receive
			CALL	RX_TX

			CALL	RX_QueueStatus
			BZ	ME_DialoutPart1_02t		; empty queue
; we have data received
			BSF	ME_Flags,_ResponseReceived
			CALL	GetByteFromRX_Queue
;		CALL	PutByteToTTX_Queue
			CALL	ParseME_Response
			BZ	ME_DialoutPart1_02C
; we have finished data packet from ME now
; check if we have an "ACK" packet from ME
		MOVLW	0x7F
		SUBWF	PMR_CmdType,w
		BNZ	ME_DialoutPart1_02B
; "ACK" packet
		CALL	GetNextFBUS_PacketNumber
;		INCF	FBUS_PacketNumber,f
			BSF	ME_Flags,_GotAckFromME
ME_DialoutPart1_02D:
		CALL	ME_ClearElapsedTime
		GOTO	ME_DialoutPart1_02_Ret
ME_DialoutPart1_02B:		
; packet is not 'ACK' packet from ME
; decode packet data here
		CALL	DecodeME_Answer
;	CALL	DisableInterrupts
;	CALL	PrintConfirmationPacket
		MOVF	TX_ByteCounterH,f
		BNZ	ME_DialoutPart1_02E
; if TX queue is long enough, do not send any extra commands to ME

		CALL	SendConfirmationToME
ME_DialoutPart1_02E:
		BRA	ME_DialoutPart1_02D
ME_DialoutPart1_02C:
ME_DialoutPart1_02t:
			CALL	ME_IncTime_TimeoutCheck
			BNZ	ME_DialoutPart1_02_Ret	; continue to wait
; timeout
;			CALL	ME_SetWaitDataTimeout
;			CALL	ME_ClearElapsedTime
; change state
		MOVLW	_ME_DialoutPart2_01
			GOTO	SetME_ProcessState
ME_DialoutPart1_02_Ret:
			RETURN
;--------------------------------------------------------------------
ME_DialoutPart2_01:
			CALL	ME_SetWaitDataTimeoutShort
;			CALL	ME_SetWaitDataTimeout
;			CALL	ME_SetWaitIdleTimeout
			CALL	ME_ClearElapsedTime

;			CALL	DialoutPart1_Test
;			BNZ	ME_DialoutPart1_01_Err

			BCF	ME_Flags,_ResponseReceived
			BCF	ME_Flags,_GotAckFromME
			CALL	ParseME_ResponseInit
			MOVLW	_ME_DialoutPart2_02
			GOTO	SetME_ProcessState
ME_DialoutPart2_01_Err:
;	MOVLW	0x04
;	CALL	T_SendChar
; go there anyway
; change state
			MOVLW	_ME_DialoutPart2_02
			GOTO	SetME_ProcessState
			RETURN
;--------------------------------------------------------------------
ME_DialoutPart2_02:
; Wait for the command to complete
; send/receive
			CALL	RX_TX

			CALL	RX_QueueStatus
			BZ	ME_DialoutPart2_02t		; empty queue
; we have data received
			BSF	ME_Flags,_ResponseReceived
			CALL	GetByteFromRX_Queue
;		CALL	PutByteToTTX_Queue
			CALL	ParseME_Response
			BZ	ME_DialoutPart2_02C
; we have finished data packet from ME now
; check if we have an "ACK" packet from ME
		MOVLW	0x7F
		SUBWF	PMR_CmdType,w
		BNZ	ME_DialoutPart2_02B
; "ACK" packet
		CALL	GetNextFBUS_PacketNumber
;		INCF	FBUS_PacketNumber,f
			BSF	ME_Flags,_GotAckFromME
ME_DialoutPart2_02D:
		CALL	ME_ClearElapsedTime
		GOTO	ME_DialoutPart2_02_Ret
ME_DialoutPart2_02B:		
; packet is not 'ACK' packet from ME
; decode packet data here
		CALL	DecodeME_Answer
;	CALL	DisableInterrupts
;	CALL	PrintConfirmationPacket
		MOVF	TX_ByteCounterH,f
		BNZ	ME_DialoutPart2_02E
; if TX queue is long enough, do not send any extra commands to ME

		CALL	SendConfirmationToME
ME_DialoutPart2_02E:
		BRA	ME_DialoutPart2_02D
ME_DialoutPart2_02C:
ME_DialoutPart2_02t:
			CALL	ME_IncTime_TimeoutCheck
			BNZ	ME_DialoutPart2_02_Ret	; continue to wait
; timeout
			CALL	ME_SetWaitDataTimeout
			CALL	ME_ClearElapsedTime
; change state
		MOVLW	_ME_DialoutPart3_01
			GOTO	SetME_ProcessState
ME_DialoutPart2_02_Ret:
			RETURN
;--------------------------------------------------------------------
ME_DialoutPart3_01:
			CALL	ME_SetWaitDataTimeoutShort
;			CALL	ME_SetWaitDataTimeout
;			CALL	ME_SetWaitIdleTimeout
			CALL	ME_ClearElapsedTime

			CALL	DialoutPart2_Test
			BNZ	ME_DialoutPart3_01_Err

			BCF	ME_Flags,_ResponseReceived
			BCF	ME_Flags,_GotAckFromME
			CALL	ParseME_ResponseInit
			MOVLW	_ME_DialoutPart3_02
			GOTO	SetME_ProcessState
ME_DialoutPart3_01_Err:
;	MOVLW	0x04
;	CALL	T_SendChar
; go there anyway
; change state
			MOVLW	_ME_DialoutPart3_02
			GOTO	SetME_ProcessState
			RETURN
;--------------------------------------------------------------------
ME_DialoutPart3_02:
; Wait for the command to complete
; send/receive
			CALL	RX_TX

			CALL	RX_QueueStatus
			BZ	ME_DialoutPart3_02t		; empty queue
; we have data received
			BSF	ME_Flags,_ResponseReceived
			CALL	GetByteFromRX_Queue
;		CALL	PutByteToTTX_Queue
			CALL	ParseME_Response
			BZ	ME_DialoutPart3_02C
; we have finished data packet from ME now
; check if we have an "ACK" packet from ME
		MOVLW	0x7F
		SUBWF	PMR_CmdType,w
		BNZ	ME_DialoutPart3_02B
; "ACK" packet
		CALL	GetNextFBUS_PacketNumber
;		INCF	FBUS_PacketNumber,f
			BSF	ME_Flags,_GotAckFromME
ME_DialoutPart3_02D:
		CALL	ME_ClearElapsedTime
		GOTO	ME_DialoutPart3_02_Ret
ME_DialoutPart3_02B:		
; packet is not 'ACK' packet from ME
; decode packet data here
		CALL	DecodeME_Answer
;	CALL	DisableInterrupts
;	CALL	PrintConfirmationPacket
		MOVF	TX_ByteCounterH,f
		BNZ	ME_DialoutPart3_02E
; if TX queue is long enough, do not send any extra commands to ME

		CALL	SendConfirmationToME
ME_DialoutPart3_02E:
		BRA	ME_DialoutPart3_02D
ME_DialoutPart3_02C:
ME_DialoutPart3_02t:
			CALL	ME_IncTime_TimeoutCheck
			BNZ	ME_DialoutPart3_02_Ret	; continue to wait
; timeout
			CALL	ME_SetWaitDataTimeout
			CALL	ME_ClearElapsedTime
; change state
		MOVLW	_ME_HaltState
			GOTO	SetME_ProcessState
ME_DialoutPart3_02_Ret:
			RETURN

;--------------------------------------------------------------------
ME_HaltState:
			RETURN

;--------------------------------------------------------------------
ME_GetIMEI_01:
;			CALL	ME_SetWaitDataTimeoutShort
;			CALL	ME_SetWaitDataTimeout
			CALL	ME_SetWaitIdleTimeout
			CALL	ME_ClearElapsedTime
		CALL	SendGetIMEI_Command

;			CALL	DialTest01
;			CALL	SendEnableNotifications
;			CALL	ReleaseCall
;			CALL	SendCommandToGetStatus
;			CALL	SendEnableStatusMessagesCommand
;			BNZ	ME_GetIMEI_01_Err

			BCF	ME_Flags,_ResponseReceived
			BCF	ME_Flags,_GotAckFromME
			CALL	ParseME_ResponseInit
			MOVLW	_ME_GetIMEI_02
			GOTO	SetME_ProcessState
ME_GetIMEI_01_Err:
;	MOVLW	0x04
;	CALL	T_SendChar
; go there anyway
; change state
			MOVLW	_ME_GetIMEI_02
			GOTO	SetME_ProcessState
;--------------------------------------------------------------------
ME_GetIMEI_02:
; Wait for the command to complete
; send/receive
			CALL	RX_TX

			CALL	RX_QueueStatus
			BZ	ME_GetIMEI_02t		; empty queue
; we have data received
			BSF	ME_Flags,_ResponseReceived
			CALL	GetByteFromRX_Queue
;		CALL	PutByteToTTX_Queue
			CALL	ParseME_Response
			BZ	ME_GetIMEI_02C
; we have finished data packet from ME now
; check if we have an "ACK" packet from ME
		MOVLW	0x7F
		SUBWF	PMR_CmdType,w
		BNZ	ME_GetIMEI_02B
; "ACK" packet
		CALL	GetNextFBUS_PacketNumber
;		INCF	FBUS_PacketNumber,f
			BSF	ME_Flags,_GotAckFromME
ME_GetIMEI_02D:
		CALL	ME_ClearElapsedTime
		GOTO	ME_GetIMEI_02_Ret
ME_GetIMEI_02B:		
; packet is not 'ACK' packet from ME
; decode packet data here
		CALL	DecodeME_Answer
;	CALL	DisableInterrupts
;	CALL	PrintConfirmationPacket
		MOVF	TX_ByteCounterH,f
		BNZ	ME_GetIMEI_02E
; if TX queue is long enough, do not send any extra commands to ME

		CALL	SendConfirmationToME
ME_GetIMEI_02E:
		BRA	ME_GetIMEI_02D
ME_GetIMEI_02C:
ME_GetIMEI_02t:
			CALL	ME_IncTime_TimeoutCheck
			BNZ	ME_GetIMEI_02_Ret	; continue to wait
; timeout
			CALL	ME_SetWaitDataTimeout01
			CALL	ME_ClearElapsedTime
;		CALL	ActLEDoff
;		CALL	ME_LEDoff
; change state
		MOVLW	_ME_GetIMEI_01
;			MOVLW	_ME_EnableStatusMessages01		; _ME_CheckHW_02a
			GOTO	SetME_ProcessState
ME_GetIMEI_02_Ret:
			RETURN
;--------------------------------------------------------------------
ME_EnableStatusMessages01:
			CALL	ME_SetWaitDataTimeoutShort
;			CALL	ME_SetWaitDataTimeout
;			CALL	ME_SetWaitIdleTimeout
			CALL	ME_ClearElapsedTime
;			CALL	SendGetIMEI_Command
;			CALL	SendEnableNotifications
;		MOVLW	d'10'
;		CALL	SendCommandNN
#if 1
			CALL	SendCommandFind
			CALL	GetNextFindData

#endif
;			BNZ	ME_EnableStatusMessages01_Err

			BCF	ME_Flags,_ResponseReceived
			BCF	ME_Flags,_GotAckFromME
			CALL	ParseME_ResponseInit
			MOVLW	_ME_EnableStatusMessages02
			GOTO	SetME_ProcessState
ME_EnableStatusMessages01_Err:
;	MOVLW	0x04
;	CALL	T_SendChar
; go there anyway
; change state
			MOVLW	_ME_EnableStatusMessages02
			GOTO	SetME_ProcessState
;--------------------------------------------------------------------
ME_EnableStatusMessages02:
; Wait for the command to complete
; send/receive
			CALL	RX_TX

			CALL	RX_QueueStatus
			BZ	ME_EnableStatusMessages02t		; empty queue
; we have data received
			BSF	ME_Flags,_ResponseReceived
			CALL	GetByteFromRX_Queue
;		CALL	PutByteToTTX_Queue
			CALL	ParseME_Response
			BZ	ME_EnableStatusMessages02C
; we have finished data packet from ME now
; check if we have an "ACK" packet from ME
		MOVLW	0x7F
		SUBWF	PMR_CmdType,w
		BNZ	ME_EnableStatusMessages02B
; "ACK" packet
		CALL	GetNextFBUS_PacketNumber
;		INCF	FBUS_PacketNumber,f
			BSF	ME_Flags,_GotAckFromME
ME_EnableStatusMessages02D:
		CALL	ME_ClearElapsedTime
		GOTO	ME_EnableStatusMessages02_Ret
ME_EnableStatusMessages02B:		
; packet is not 'ACK' packet from ME
; decode packet data here
		CALL	DecodeME_Answer
;	CALL	DisableInterrupts
;	CALL	PrintConfirmationPacket
		MOVF	TX_ByteCounterH,f
		BNZ	ME_EnableStatusMessages02E
; if TX queue is long enough, do not send any extra commands to ME

		CALL	SendConfirmationToME
ME_EnableStatusMessages02E:
		BRA	ME_EnableStatusMessages02D
ME_EnableStatusMessages02C:
ME_EnableStatusMessages02t:
			CALL	ME_IncTime_TimeoutCheck
			BNZ	ME_EnableStatusMessages02_Ret	; continue to wait
; timeout
			CALL	ME_SetWaitDataTimeout01
			CALL	ME_ClearElapsedTime
;		CALL	ActLEDoff
;		CALL	ME_LEDoff
; change state
;			MOVLW	_ME_GetIMEI_01
			MOVLW	_ME_EnableStatusMessages01		; _ME_CheckHW_02a
			GOTO	SetME_ProcessState
ME_EnableStatusMessages02_Ret:
			RETURN
;--------------------------------------------------------------------
; increment packet number, if it is currently 0xFF then roll over to 0x01
GetNextFBUS_PacketNumber:
			INCF	FBUS_PacketNumber,f
			MOVLW	0x80
			SUBWF	FBUS_PacketNumber,w
			MOVLW	0x01
			BTFSC	STATUS,Z
			MOVWF	FBUS_PacketNumber
			RETURN

;--------------------------------------------------------------------
ME_CheckHW_01:
			CALL	ME_SetWaitDataTimeout
			CALL	ME_ClearElapsedTime

; Check if ME is available
; send init? command
		CALL	SendCheckHW_SW_Command
;		CALL	SendInitCommand
;		CALL	SendMakeCallCommand
;		CALL	SendStatusCommand
			BNZ	ME_CheckHW_01_Err


			BCF	ME_Flags,_ResponseReceived
			BCF	ME_Flags,_GotAckFromME

;		CALL	ActLEDon
;		CALL	ME_LEDoff

;		BCF	PMR_Flag,_FirstEntry
		CALL	ParseME_ResponseInit
; change state
			MOVLW	_ME_CheckHW_02
			GOTO	SetME_ProcessState
ME_CheckHW_01_Err:
	MOVLW	0x04
	CALL	T_SendChar
;			MOVLW	_Me_Error02A
;			CALL	CriticalError
			MOVLW	_ME_CheckHW_02
			GOTO	SetME_ProcessState
;--------------------------------------------------------------------
ME_CheckHW_02:
;	MOVLW	_ME_CheckHW_02
;	CALL	T_SendChar
; Wait for the command to complete
; send/receive
			CALL	RX_TX

			CALL	RX_QueueStatus
			BZ	ME_CheckHW_02t		; empty queue
; we have data received
			BSF	ME_Flags,_ResponseReceived
			CALL	GetByteFromRX_Queue
;		CALL	PutByteToTTX_Queue
			CALL	ParseME_Response
			BZ	ME_CheckHW_02C
;		BTFSC	PMR_Flag,_FirstEntry
;		BRA	ME_CheckHW_02C
; set flag
;		BSF	PMR_Flag,_FirstEntry
; check if we have an "ACK" packet from ME
		MOVLW	0x7F
		SUBWF	PMR_CmdType,w
		BNZ	ME_CheckHW_02B
; "ACK" packet
		CALL	GetNextFBUS_PacketNumber
;		INCF	FBUS_PacketNumber,f
			BSF	ME_Flags,_GotAckFromME
		BRA	ME_CheckHW_02D
ME_CheckHW_02B:		
; packet is not 'ACK' packet from ME
; decode packet data here
		CALL	DecodeME_Answer
;	CALL	DisableInterrupts
;	CALL	PrintConfirmationPacket
		MOVF	TX_ByteCounterH,f
		BNZ	ME_CheckHW_02E
; if TX queue is long enough, do not send any extra commands to ME

		CALL	SendConfirmationToME
ME_CheckHW_02D:
		MOVF	TX_ByteCounterH,f
		BNZ	ME_CheckHW_02E
; if TX queue is long enough, do not send any extra commands to ME
; add next command to run
		MOVLW	0x05		; get IMEI
		CALL	SendCommandNN
;			INCF	FBUS_PacketNumber,f
		BRA	ME_CheckHW_02F
;
ME_CheckHW_02E:
#if 0
	CALL	DisableInterrupts
	MOVLW	'!'
	CALL	T_SendChar
	MOVLW	'*'
	CALL	T_SendChar
#endif
; 
ME_CheckHW_02F:
		CALL	ME_ClearElapsedTime
; Packet from ME not verified for integrity
ME_CheckHW_02C:

;		CALL	QT_SendCharME_Resp
ME_CheckHW_02t:
			CALL	ME_IncTime_TimeoutCheck
			BNZ	ME_CheckHW_02_Ret	; continue to wait
; timeout
			CALL	ME_SetWaitDataTimeout01
			CALL	ME_ClearElapsedTime
;		CALL	ActLEDoff
;		CALL	ME_LEDoff
; change state
			MOVLW	_ME_CheckHW_02r		; _ME_CheckHW_02a
			GOTO	SetME_ProcessState
ME_CheckHW_02_Err:
; 
ME_CheckHW_02_Nothing:
;		CALL	ME_LEDon

			MOVLW	_ME_CheckHW_01
			GOTO	SetME_ProcessState
;			GOTO	NoME_Response
ME_CheckHW_02_Ret:
			RETURN

;--------------------------------------------------------------------
ME_CheckHW_02r:
			MOVLW	_ME_CheckHW_01
			GOTO	SetME_ProcessState
			CALL	ME_SetWaitDataTimeout01
			CALL	ME_ClearElapsedTime
ME_CheckHW_02r_Ret:
			RETURN

;--------------------------------------------------------------------
ME_CheckHW_02a:
;	MOVLW	_ME_CheckHW_02a
;	CALL	T_SendChar
; send data from RX buffer to terminal (for testing only)
; sends current char to terminal from TTX_Buffer
;
			CALL	RX_TX
			CALL	RX_QueueStatus
			BZ	ME_CheckHW_02at		; empty queue
; we have data received
			BSF	ME_Flags,_ResponseReceived
			CALL	GetByteFromRX_Queue
		CALL	PutByteToTTX_Queue
ME_CheckHW_02at:
			CALL	TTX_SendProcess
			CALL	TTX_QueueStatus
			BZ	ME_CheckHW_02a01	; TTX_NothingToSend

			BRA	ME_CheckHW_02a_Ret
ME_CheckHW_02a01:
			CALL	ME_IncTime_TimeoutCheck
			BNZ	ME_CheckHW_02_Ret	; continue to wait
; timeout
;		CALL	ME_LEDon
			MOVLW	_ME_CheckHW_01
;			MOVLW	_ME_WaitForCalls01
			GOTO	SetME_ProcessState
ME_CheckHW_02a_Ret:
			RETURN

;--------------------------------------------------------------------
ME_WaitForCalls01:
;	MOVLW	_ME_WaitForCalls01
;	CALL	T_SendChar
			CALL	RingVoltageDisable
			CALL	RingDisable
			CALL	BridgeConnectPlus
;			MOVLW	_ME_WaitForCalls02
;			GOTO	SetME_ProcessState

			CALL	ME_SetWaitDataTimeoutWFC1
			CALL	ME_ClearElapsedTime
; send "Network Status"(?) command
		CALL	SendCheckHW_SW_Command
;		CALL	SendNetworkStatusCommand
			BNZ	ME_WaitForCalls01_Err

		CALL	ActLEDon
		CALL	ME_LEDon

		BCF	PMR_Flag,_FirstEntry
		CALL	ParseME_ResponseInit
; change state
			MOVLW	_ME_WaitForCalls03
			GOTO	SetME_ProcessState
ME_WaitForCalls01_Err:
		MOVLW	_Me_Error02A
		CALL	CriticalErrorReboot
		RETURN
;--------------------------------------------------------------------
ME_WaitForCalls02:
		RETURN
;--------------------------------------------------------------------
ME_WaitForCalls03:
; Wait for the command to complete
; send/receive
			CALL	RX_TX

			CALL	RX_QueueStatus
			BZ	ME_WaitForCalls03t		; empty queue
; we have data received
			BSF	ME_Flags,_ResponseReceived
			CALL	GetByteFromRX_Queue
		CALL	PutByteToTTX_Queue
			CALL	ParseME_Response
			BZ	ME_WaitForCalls03C
		BTFSC	PMR_Flag,_FirstEntry
		BRA	ME_WaitForCalls03C
		BSF	PMR_Flag,_FirstEntry
; send confirmation if received packet is not 'ACK' packet from ME
		MOVLW	0x7F
		SUBWF	PMR_CmdType,w
		BTFSC	STATUS,Z
		BRA	ME_WaitForCalls03C	; skip
;	CALL	DisableInterrupts
;	CALL	PrintConfirmationPacket
		CALL	SendConfirmationToME
;		MOVF	PMR_FBUS_PacketNumber,w
;		MOVWF	FBUS_PacketNumber
#if 0
	CALL	DisableInterrupts
	MOVLW	'!'
	CALL	T_SendChar
	MOVLW	'*'
	CALL	T_SendChar
#endif
; 
ME_WaitForCalls03C:
;		CALL	QT_SendCharME_Resp
ME_WaitForCalls03t:
; Check line status
			CALL	GetLineState
			BNZ	ME_WaitForCalls03_01
; Off-hook
			MOVLW	_ME_WaitForCalls03
			MOVWF	ME_StateBack
			MOVLW	_ME_WaitForFirstDigit01
			MOVWF	ME_StateNext
			MOVLW	_ME_OH_Verify01
			GOTO	SetME_ProcessState
ME_WaitForCalls03_01:

			CALL	ME_IncTime_TimeoutCheck
			BNZ	ME_WaitForCalls03_Ret	; continue to wait
; timeout
; check if we have received something
			BTFSS	ME_Flags,_ResponseReceived
			BRA	ME_WaitForCalls03_Nothing
			BTFSS	Flag,_Passed
			BRA	ME_WaitForCalls03_Err
ME_WaitForCalls03_OK:
;		MOVLW	'*'
;		CALL	T_SendChar
; OK received
			CALL	ME_SetWaitDataTimeoutWFC2
			CALL	ME_ClearElapsedTime
		CALL	ActLEDoff
		CALL	ME_LEDoff
; change state
			MOVLW	_ME_WaitForCalls04
			GOTO	SetME_ProcessState
ME_WaitForCalls03_Err:
; 
ME_WaitForCalls03_Nothing:
		CALL	ActLEDoff
		CALL	ME_LEDoff

; retry process if no reply from ME $$$
			CALL	ME_SetWaitDataTimeout
			CALL	ME_ClearElapsedTime

			MOVLW	_ME_WaitForCalls04
			GOTO	SetME_ProcessState
ME_WaitForCalls03_Ret:
			RETURN

;--------------------------------------------------------------------
ME_WaitForCalls04:
; send data from RX buffer to terminal (for testing only)
; sends current char to terminal from TTX_Buffer
;
			CALL	RX_TX
			CALL	RX_QueueStatus
			BZ	ME_WaitForCalls04t		; empty queue
; we have data received
			BSF	ME_Flags,_ResponseReceived
			CALL	GetByteFromRX_Queue
		CALL	PutByteToTTX_Queue
ME_WaitForCalls04t:
			CALL	TTX_SendProcess
			CALL	TTX_QueueStatus
			BZ	ME_WaitForCalls04_01	; TTX_NothingToSend

			BRA	ME_WaitForCalls04_Ret
ME_WaitForCalls04_01:
			CALL	ME_IncTime_TimeoutCheck
			BNZ	ME_WaitForCalls04_Ret	; continue to wait
; timeout
;			MOVLW	_ME_CheckHW_01		; $$$ modify
#if 0
; deleteme
			CALL	ME_SetWaitDataTimeout
			CALL	ME_ClearElapsedTime

		CALL	ActLEDon
		CALL	ME_LEDoff
; change state
			MOVLW	_ME_DialTest02
			GOTO	SetME_ProcessState
#endif
		CALL	ActLEDon
		CALL	ME_LEDoff
			MOVLW	_ME_WaitForCalls01
			GOTO	SetME_ProcessState
ME_WaitForCalls04_Ret:
			RETURN
;--------------------------------------------------------------------
ME_WaitForFirstDigit01:
;	MOVLW	_ME_WaitForFirstDigit01
;	CALL	T_SendChar
			CALL	ME_DialtoneGenTimeout
			CALL	ME_ClearElapsedTime
			MOVLW	_ME_WaitForFirstDigit02
			GOTO	SetME_ProcessState

;--------------------------------------------------------------------
ME_WaitForFirstDigit02:
			CLRWDT
			CALL	ME_IncTime_TimeoutCheck	; 9+15
			BNZ	ME_WaitForFirstDigit02_00
; dialtone timeout
			MOVLW	_ME_GenBusyTone01
			GOTO	SetME_ProcessState
;			BRA	ME_WaitForFirstDigit02_Ret
ME_WaitForFirstDigit02_00:
			CALL	CheckDTMF_Presense	; 7
			BZ	ME_WaitForFirstDigit02_01
; DTMF tone detected
; initialize variables and place first digit to buffer
			CALL	GetDTMF_w
			MOVWF	temp
#if 1
; for testing only - remove later
; check for '*'
			SUBLW	0x0B	; '*'
			BNZ	ME_WaitForFirstDigit02_T
#if 1
; single block
			MOVLW	D'1'			; 3
			MOVWF	DialoutRetryCounter
			MOVLW	_ME_DialoutPart1_01
			GOTO	SetME_ProcessState
#endif
ME_WaitForFirstDigit02_T:
#endif
			MOVLW	D'1'
			MOVWF	DialoutNumberLength

			LFSR	FSR1,DialoutNumberBuffer
			MOVF	temp,w
			MOVWF	POSTINC1
			CLRF	POSTINC1	; zero-term
		CALL	ME_SetNumberTimeout
		CALL	ME_ClearElapsedTime
			MOVLW	_ME_GetNumber01
			GOTO	SetME_ProcessState
;			BRA	ME_WaitForFirstDigit02_Ret
ME_WaitForFirstDigit02_01:
			CALL	DialtoneGenDelay2120
; dialtone generation
			BTG	LATC,_TONE_GEN
; Check line status
			CALL	GetLineState		; 7
			BZ	ME_WaitForFirstDigit02_02
; On-hook
			MOVLW	_ME_WaitForCalls01
			MOVWF	ME_StateNext
			MOVLW	_ME_WaitForFirstDigit02
			MOVWF	ME_StateBack
			MOVLW	_ME_HUP_Verify01
			GOTO	SetME_ProcessState
ME_WaitForFirstDigit02_02:
; loop here to allow precise dialtone frequency (!)
			BRA	ME_WaitForFirstDigit02
ME_WaitForFirstDigit02_Ret:
			RETURN

;--------------------------------------------------------------------
DialtoneGenDelay2120:
			MOVLW	D'212'
			MOVWF	DialtoneDelayVal
DialtoneGenDelay01:
			CLRWDT
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			DECFSZ	DialtoneDelayVal,f
			BRA	DialtoneGenDelay01
			NOP
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			RETURN

;--------------------------------------------------------------------
ME_GetNumber01:
			MOVLW	_ME_GetNumber02
			GOTO	SetME_ProcessState
;			RETURN

;--------------------------------------------------------------------
ME_GetNumber02:
; check DTMF presense
			CALL	CheckDTMF_Presense
			BTFSC	STATUS,Z
			BRA	ME_GetNumber02_01
; DTMF tone detected
; read DTMF digit
			CALL	GetDTMF_w
		MOVWF	temp
#if 0
; ignore '*'
		MOVLW	0x0B	; '*'
		SUBWF	temp,w
		BTFSC	STATUS,Z
		GOTO	MP_GetExtensionNumber01		; ignore '*'
		MOVF	temp,w
#endif
; place digit to number buffer
			CALL	PlaceDigitToNumberBuffer
			BTFSC	STATUS,Z
			BRA	ME_GetNumber02_Err
; current digit placed to memory
; check for '#'
			SUBLW	0x0C	;'#'
			BTFSS	STATUS,Z
			GOTO	ME_GetNumber02_00a
; finish dialing
; terminate buffer properly (replace '#' by 0x00)
			MOVF	DialoutNumberLength,f
			BTFSC	STATUS,Z
			GOTO	ME_GetNumber02_Err
			DECF	DialoutNumberLength,f
		MOVLW	0x00
		CALL	PlaceDigitToNumberBuffer

			GOTO	ME_GetNumber02_02
ME_GetNumber02_00a:
#if 0
; verify if we have exact number of digits as specified by DigitsCounter
			MOVF	DigitsCounter,w
			SUBWF	DialoutNumberLength,w
			BTFSS	STATUS,Z
#endif
			GOTO	ME_GetNumber02_01
;; we have exactly 'n' digits
;		MOVLW	'='
;		CALL	T_SendCharW
; change state
ME_GetNumber02_00:
#if 1
; Print number (for testing only)
		MOVLW	'>'
		CALL	T_SendChar

		LFSR	FSR1,DialoutNumberBuffer
ME_GetNumber02st:
		MOVF	POSTINC1,w
		BZ	ME_GetNumber02fin
		CALL	ConvertDialDigitToChar
		BZ	ME_GetNumber02fin	; error
		CALL	T_SendChar
		BRA	ME_GetNumber02st
ME_GetNumber02fin:
#endif
			MOVLW	_ME_DialoutPart1_01
			GOTO	SetME_ProcessState
			GOTO	ME_GetNumber02_Ret
ME_GetNumber02_01:
			CALL	ME_IncTime_TimeoutCheck
			BNZ	ME_GetNumber02_Ret
; time finished
ME_GetNumber02_02:
; check number validity
; DialoutNumberLength>0
			MOVF	DialoutNumberLength,f
;;			BTFSC	STATUS,Z
;;			GOTO	PlayGreetingMessageInit1	; empty number ;MP_GetExtensionNumberErr
; number is OK
			GOTO	ME_GetNumber02_00
ME_GetNumber02_Ret:
ME_GetNumber02_Err:
			RETURN

;--------------------------------------------------------------------
; in: DigitsCounter
; in: W: DTMF digit
; out: zero flag is set if error
; mod: FSR1
PlaceDigitToNumberBuffer:
			MOVWF	temp
; check range
			MOVLW	_DialoutNumberBufferLength
			SUBWF	DialoutNumberLength,w
			BC	PlaceDigitToNumberBufferErr

			LFSR	FSR1,DialoutNumberBuffer
			MOVF	DialoutNumberLength,w
			ADDWF	FSR1L,f
			MOVLW	0x00
			ADDWFC	FSR1H,f
; place digit
			MOVF	temp,w
			MOVWF	POSTINC1
			CLRF	INDF1		; zero-terminate
; inc DigitsCounter
			INCF	DialoutNumberLength,f
; restore digit
			MOVF	temp,w
			BCF	STATUS,Z
			RETURN
PlaceDigitToNumberBufferErr:
			MOVF	temp,w
			BSF	STATUS,Z
			RETURN

;--------------------------------------------------------------------
ME_GenBusyTone01:
			CALL	ActLEDon
			CALL	ME_LEDoff

			CALL	ME_BusyToneGenTimeout
			CALL	ME_ClearElapsedTime
;			MOVLW	D'120'
;			MOVWF	BusyToneLength
			BCF	Flag,_BusyTonePause
			MOVLW	_ME_GenBusyTone02
			GOTO	SetME_ProcessState
;			RETURN

;--------------------------------------------------------------------
ME_GenBusyTone02:
			CLRWDT
			CALL	ME_IncTime_TimeoutCheck	; 9+15
			BNZ	ME_GenBusyTone02_00
; timeout
;			CALL	ME_BusyToneGenTimeout
			CALL	ME_ClearElapsedTime
			CALL	ToggleActLED
			CALL	ToggleME_LED
			BTG	Flag,_BusyTonePause
ME_GenBusyTone02_00:
			CALL	DialtoneGenDelay2120
; dialtone generation
			BTFSS	Flag,_BusyTonePause
			BTG	LATC,_TONE_GEN
; Check line status
			CALL	GetLineState		; 7
			BZ	ME_GenBusyTone02_02
; On-hook
			MOVLW	_ME_WaitForCalls01
			MOVWF	ME_StateNext
			MOVLW	_ME_GenBusyTone02
			MOVWF	ME_StateBack
			MOVLW	_ME_HUP_Verify01
			GOTO	SetME_ProcessState
ME_GenBusyTone02_02:
; loop here to allow precise dialtone frequency (!)
			BRA	ME_GenBusyTone02
ME_GenBusyTone02_Ret:
			RETURN

;--------------------------------------------------------------------
; in: ME_StateNext -change state on success
; in: ME_StateBack -change state on failure
ME_OH_Verify01:
			CLRF	OH_DetCounter
			MOVLW	_ME_OH_Verify02
			GOTO	SetME_ProcessState
;			RETURN
;--------------------------------------------------------------------
ME_OH_Verify02:
			CALL	GetLineState
			BNZ	ME_OH_Verify02_01
; Off-hook
			INCF	OH_DetCounter,f
			BTFSC	STATUS,Z
			BRA	ME_OH_Verify02_OK
; wait further
			BRA	ME_OH_Verify02_Ret
; success
ME_OH_Verify02_OK:
	MOVF	ME_StateNext,w
	CALL	T_SendChar
			MOVF	ME_StateNext,w
			GOTO	SetME_ProcessState
; failure (high voltage detected)
ME_OH_Verify02_01:
	MOVF	ME_StateBack,w
	CALL	T_SendChar
			MOVF	ME_StateBack,w
			GOTO	SetME_ProcessState
ME_OH_Verify02_Ret:
			RETURN

;--------------------------------------------------------------------
; in: ME_StateNext -change state on success
; in: ME_StateBack -change state on failure
ME_HUP_Verify01:
			CLRF	OH_DetCounter
			MOVLW	_ME_HUP_Verify02
			GOTO	SetME_ProcessState
;			RETURN
;--------------------------------------------------------------------
ME_HUP_Verify02:
			CALL	GetLineState
			BZ	ME_HUP_Verify02_01
; On-hook
			INCF	OH_DetCounter,f
			BTFSC	STATUS,Z
			BRA	ME_HUP_Verify02_OK
; wait further
			BRA	ME_HUP_Verify02_Ret
; success
ME_HUP_Verify02_OK:
	MOVF	ME_StateNext,w
	CALL	T_SendChar
			MOVF	ME_StateNext,w
			GOTO	SetME_ProcessState
; failure (low voltage detected)
ME_HUP_Verify02_01:
	MOVF	ME_StateBack,w
	CALL	T_SendChar
			MOVF	ME_StateBack,w
			GOTO	SetME_ProcessState
ME_HUP_Verify02_Ret:
			RETURN

;--------------------------------------------------------------------
SendConfirmationToME:
			CALL	FBUS_ChecksumInit
			CALL	SendFBUS_Prefix

			MOVLW	0x7F		; 'ACK' command
			RCALL	FBUS_SendByteCS
			BNZ	SendConfirmationToME_Err
			MOVLW	0x00
			RCALL	FBUS_SendByteCS
			BNZ	SendConfirmationToME_Err

			MOVLW	0x02		; length
			RCALL	FBUS_SendByteCS
			BNZ	SendConfirmationToME_Err

; return original command code
			MOVF	PMR_CmdType,w
			RCALL	FBUS_SendByteCS
			BNZ	SendConfirmationToME_Err
; send sequence number
			MOVF	PMR_FBUS_PacketNumber,w
			RCALL	FBUS_SendByteCS
			BNZ	SendConfirmationToME_Err

			CALL	FBUS_SendChecksum
			BNZ	SendConfirmationToME_Err
; result is OK
			BSF	STATUS,Z
			RETLW	0x00
SendConfirmationToME_Err:
			BCF	STATUS,Z
			RETLW	0xFF
;--------------------------------------------------------------------
; for testing only
PrintConfirmationPacket:
		MOVLW	'<'
		CALL	T_SendChar
			CALL	FBUS_ChecksumInit
			CALL	PrintFBUS_Prefix

			MOVLW	0x7F		; 'ACK' command
			RCALL	T_SendCharCS
			MOVLW	0x00
			RCALL	T_SendCharCS

			MOVLW	0x02		; length
			RCALL	T_SendCharCS

			MOVF	PMR_CmdType,w
			RCALL	T_SendCharCS
; send sequence number
		MOVF	PMR_FBUS_PacketNumber,w
			RCALL	T_SendCharCS
			CALL	FBUS_PrintChecksum

		MOVLW	'>'
		CALL	T_SendChar
; result is OK
			BSF	STATUS,Z
			RETLW	0x00
PrintConfirmationPacketErr:
			BCF	STATUS,Z
			RETLW	0xFF

;--------------------------------------------------------------------
FBUS_PrintChecksum:
			MOVF	FBUS_ChecksumH,w
			CALL	T_SendChar
			MOVF	FBUS_ChecksumL,w
			CALL	T_SendChar
			RETLW	0x00

;--------------------------------------------------------------------
; for testing only
; sends FrameID (0x1E), Source (0x00==PC), Destination (0x10=ME)
PrintFBUS_Prefix:
			MOVLW	_FBUS_FrameID
			RCALL	T_SendCharCS
			MOVLW	_FBUS_ME_ID	; Destination
			RCALL	T_SendCharCS
			MOVLW	_FBUS_PC_ID	; Source
			RCALL	T_SendCharCS
			RETLW	0x00
;--------------------------------------------------------------------
T_SendCharCS:
; update checksum
			BTFSS	Flag,_LowOrHigh
			XORWF	FBUS_ChecksumH,f
			BTFSC	Flag,_LowOrHigh
			XORWF	FBUS_ChecksumL,f

			BTG	Flag,_LowOrHigh
			GOTO	T_SendChar
;--------------------------------------------------------------------
; out: zero flag is set if OK
SendInitCommand:
			CALL	Send200x55

			CALL	FBUS_ChecksumInit
			CALL	SendFBUS_Prefix
		MOVLW	0x01
			CALL	SendCommandToME
			BNZ	SendInitCommandErr
; send sequence number
			MOVF	FBUS_PacketNumber,w
			RCALL	FBUS_SendByteCS
; send 'padding byte' if needed
			MOVLW	0x00
			BTFSC	PacketLength,0
			RCALL	FBUS_SendByteCS	; PutByteToTX_Queue
			BNZ	SendInitCommandErr

			CALL	FBUS_SendChecksum
			BNZ	SendInitCommandErr
; result is OK
			BSF	STATUS,Z
			RETLW	0x00
SendInitCommandErr:
			BCF	STATUS,Z
			RETLW	0xFF

;--------------------------------------------------------------------
SendCommandToGetStatus:
			MOVLW	0x01		; command code
			CALL	SendCommandNN
			RETURN
;--------------------------------------------------------------------
DialTest01:
			MOVLW	0x07		; command code
			CALL	SendCommandNN
			RETURN
;--------------------------------------------------------------------
DialTest02:
			MOVLW	0x08		; command code
			CALL	SendCommandNN
			RETURN
;--------------------------------------------------------------------
; out: zero flag is set if OK
SendGetIMEI_Command:
			MOVLW	0x04		; get IMEI
			CALL	SendCommandNN
			RETURN
;--------------------------------------------------------------------
; out: zero flag is set if OK
SendCheckHW_SW_Command:
			MOVLW	0x01		; 
			CALL	SendCommandNN
			RETURN

;--------------------------------------------------------------------
ReleaseCall:
			MOVLW	0x05	; command code
			CALL	SendCommandNN
			RETURN

;--------------------------------------------------------------------
SendEnableNotifications:
			MOVLW	0x06	; command code
			CALL	SendCommandNN
			RETURN
;--------------------------------------------------------------------
; out: zero flag is set if OK
SendCommand02:
			CALL	Send200x55

			CALL	FBUS_ChecksumInit
			CALL	SendFBUS_Prefix
		MOVLW	0x02
			CALL	SendCommandToME
			BNZ	SendCommand03_Err
; send sequence number
			MOVF	FBUS_PacketNumber,w
			RCALL	FBUS_SendByteCS
			BNZ	SendCommand03_Err

; send 'padding byte' if needed
			MOVLW	0x00
			BTFSC	PacketLength,0
			RCALL	FBUS_SendByteCS	; PutByteToTX_Queue
			BNZ	SendCommand03_Err

			CALL	FBUS_SendChecksum
			BNZ	SendCommand03_Err
; result is OK
			BSF	STATUS,Z
			RETLW	0x00
SendCommand03_Err:
			BCF	STATUS,Z
			RETLW	0xFF

;--------------------------------------------------------------------
; out: zero flag is set if OK
SendCommandNN_P1:
			MOVWF	CommandCode
			CALL	Send200x55
			BRA	SendCommandNN_01
;--------------------------------------------------------------------
SendCommandFindInit:
			MOVLW	0x00
			MOVWF	DataByte01
			MOVLW	0x00
			MOVWF	DataByte02
			MOVWF	DataByte03
			MOVWF	DataByte04
			RETURN
;--------------------------------------------------------------------
GetNextFindData:
		INCF	DataByte01,f
		MOVLW	0x00
		SUBWF	DataByte01,w
		BNZ	GetNextFindDataRet
	RCALL	SendCommandFindInit
#if 0
		INCF	DataByte02,f
		BNZ	GetNextFindDataRet

		INCF	DataByte03,f
		BNZ	GetNextFindDataRet
		INCF	DataByte04,f
		BNZ	GetNextFindDataRet
#endif
		CALL	ActLEDon
		CALL	ME_LEDon
		CALL	InitSerial
HaltHere:
		CLRWDT
		GOTO	HaltHere
sss01:
GetNextFindDataRet:
			RETURN
;--------------------------------------------------------------------
;SendCommandFind:
			MOVWF	CommandCode
			CALL	Send200x55
		MOVLW	0xC1
		CALL	FBUS_SendByte

			CALL	FBUS_ChecksumInit
			CALL	SendFBUS_Prefix
		MOVLW	0x01	; Cmd
			CALL	FBUS_SendByteCS
		MOVLW	0x00
			CALL	FBUS_SendByteCS
		MOVLW	0x12	; length
			CALL	FBUS_SendByteCS
		MOVLW	0x00	;
			CALL	FBUS_SendByteCS
		MOVLW	0x01	;
			CALL	FBUS_SendByteCS

		MOVLW	0x7C	;
			CALL	FBUS_SendByteCS
		MOVLW	0x01	;
			CALL	FBUS_SendByteCS

		MOVLW	'8'	;
			CALL	FBUS_SendByteCS
		MOVLW	'3'	;
			CALL	FBUS_SendByteCS
		MOVLW	'3'	;
			CALL	FBUS_SendByteCS
		MOVLW	'3'	;
			CALL	FBUS_SendByteCS
		MOVLW	'2'	;
			CALL	FBUS_SendByteCS
		MOVLW	'1'	;
			CALL	FBUS_SendByteCS
		MOVLW	'1'	;
			CALL	FBUS_SendByteCS
		MOVLW	'4'	;
			CALL	FBUS_SendByteCS
		MOVLW	'4'	;
			CALL	FBUS_SendByteCS
		MOVLW	'5'	;
			CALL	FBUS_SendByteCS
		MOVLW	'6'	;
			CALL	FBUS_SendByteCS
		MOVLW	0x00	;
			CALL	FBUS_SendByteCS
; tail byte
		MOVLW	0x01	;
			CALL	FBUS_SendByteCS
; send sequence number
			MOVF	FBUS_PacketNumber,w
			CALL	FBUS_SendByteCS

; send 'padding byte' if needed
			MOVLW	0x00
			BTFSC	BlockLength,0
			CALL	FBUS_SendByteCS	; PutByteToTX_Queue

			CALL	FBUS_SendChecksum
			RETURN
;--------------------------------------------------------------------
SendCommandFind:
			MOVWF	CommandCode
			CALL	Send004x55
;		MOVLW	0xC1
;		CALL	FBUS_SendByte

			CALL	FBUS_ChecksumInit
			CALL	SendFBUS_Prefix
		MOVLW	0x01	; Cmd
			CALL	FBUS_SendByteCS
		MOVLW	0x00
			CALL	FBUS_SendByteCS
		MOVLW	0x21	; length +NumberLength
			CALL	FBUS_SendByteCS

		MOVLW	0x00
			CALL	FBUS_SendByteCS
		MOVLW	0x01	
			CALL	FBUS_SendByteCS

		MOVLW	0x00
			CALL	FBUS_SendByteCS
		MOVLW	0x01	; Subcmd ???
			CALL	FBUS_SendByteCS

;				MOVLW	0x05
;					CALL	FBUS_SendByteCS
				MOVLW	0x05
					CALL	FBUS_SendByteCS
				MOVLW	0x05
					CALL	FBUS_SendByteCS

;		MOVF	DataByte01,w
#if 1
		MOVLW	0x0B
			CALL	FBUS_SendByteCS

		MOVLW	0x00
			CALL	FBUS_SendByteCS
		MOVLW	'8'
			CALL	FBUS_SendByteCS
		MOVLW	0x00
			CALL	FBUS_SendByteCS
		MOVLW	'3'
			CALL	FBUS_SendByteCS
		MOVLW	0x00
			CALL	FBUS_SendByteCS
		MOVLW	'3'
			CALL	FBUS_SendByteCS
		MOVLW	0x00
			CALL	FBUS_SendByteCS
		MOVLW	'3'
			CALL	FBUS_SendByteCS
		MOVLW	0x00
			CALL	FBUS_SendByteCS
		MOVLW	'2'
			CALL	FBUS_SendByteCS
		MOVLW	0x00
			CALL	FBUS_SendByteCS
		MOVLW	'1'
			CALL	FBUS_SendByteCS
		MOVLW	0x00
			CALL	FBUS_SendByteCS
		MOVLW	'1'
			CALL	FBUS_SendByteCS
		MOVLW	0x00
			CALL	FBUS_SendByteCS
		MOVLW	'4'
			CALL	FBUS_SendByteCS
		MOVLW	0x00
			CALL	FBUS_SendByteCS
		MOVLW	'4'
			CALL	FBUS_SendByteCS
		MOVLW	0x00
			CALL	FBUS_SendByteCS
		MOVLW	'5'
			CALL	FBUS_SendByteCS
		MOVLW	0x00
			CALL	FBUS_SendByteCS
		MOVLW	'6'
			CALL	FBUS_SendByteCS
		MOVLW	0x05
			CALL	FBUS_SendByteCS
#endif

		MOVLW	0x05
;		MOVF	DataByte01,w
			CALL	FBUS_SendByteCS
; tail byte
		MOVLW	0x01
			CALL	FBUS_SendByteCS
; send sequence number
			MOVF	FBUS_PacketNumber,w
			CALL	FBUS_SendByteCS

; send 'padding byte' if needed
			MOVLW	0x00
			BTFSC	BlockLength,0
			CALL	FBUS_SendByteCS	; PutByteToTX_Queue

			CALL	FBUS_SendChecksum
			RETURN

;--------------------------------------------------------------------
; out: zero flag is set if OK
SendCommandNN:
			MOVWF	CommandCode
			CALL	Send200x55

; ??? strange byte, however it is used in Oxygen Phone Manager 2
; ME response is MUCH better
		MOVLW	0xC1
		CALL	FBUS_SendByte
		BNZ	SendCommandNN_Err
SendCommandNN_01:
			CALL	FBUS_ChecksumInit
			CALL	SendFBUS_Prefix
		MOVF	CommandCode,w
			CALL	SendCommandToME
			BNZ	SendCommandNN_Err
; send sequence number
			MOVF	FBUS_PacketNumber,w
			RCALL	FBUS_SendByteCS
			BNZ	SendCommandNN_Err

; send 'padding byte' if needed
			MOVLW	0x00
			BTFSC	BlockLength,0
			RCALL	FBUS_SendByteCS	; PutByteToTX_Queue
			BNZ	SendCommandNN_Err

			CALL	FBUS_SendChecksum
			BNZ	SendCommandNN_Err
; result is OK
			BSF	STATUS,Z
			RETLW	0x00
SendCommandNN_Err:
			BCF	STATUS,Z
			RETLW	0xFF

;--------------------------------------------------------------------
; out: zero flag is set if OK
; in: DialoutNumberBuffer (zero-terminated string)
; mod: FSR0
SendMakeCallCommandTest:
; Calculate Number Length
			LFSR	FSR0,DialoutNumberBuffer
			CLRF	DialoutNumberLength
			MOVF	INDF0,w
;			CALL	VerifyDialChar
;			BZ	SendMakeCallCommandTestErr	; unsupported character

; send sync(? - no idea how to call it properly) string
			CALL	Send200x55

			CALL	FBUS_ChecksumInit
			CALL	SendFBUS_Prefix
; Send 0x01 (make call)
		MOVLW	0x01
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandTestErr
		MOVLW	0x00
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandTestErr
; length
		MOVLW	D'29'
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandTestErr
		MOVLW	0x00
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandTestErr
		MOVLW	0x01
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandTestErr
		MOVLW	0x00
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandTestErr
		MOVLW	0x01
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandTestErr
; number length ???
		MOVLW	0x07
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandTestErr
; send number to dial
		MOVLW	0x00
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandTestErr
		MOVLW	'5'
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandTestErr
		MOVLW	0x00
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandTestErr
		MOVLW	'5'
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandTestErr
		MOVLW	0x00
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandTestErr
		MOVLW	'5'
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandTestErr
		MOVLW	0x00
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandTestErr
		MOVLW	'8'
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandTestErr
		MOVLW	0x00
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandTestErr
		MOVLW	'5'
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandTestErr
		MOVLW	0x00
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandTestErr
		MOVLW	'6'
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandTestErr
		MOVLW	0x00
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandTestErr
		MOVLW	'4'
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandTestErr

; send "block" (voice call) ???:
		MOVLW	0x05		; Voice call
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandTestErr
		MOVLW	0x01
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandTestErr
		MOVLW	0x05
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandTestErr
		MOVLW	0x00
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandTestErr
		MOVLW	0x02
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandTestErr
		MOVLW	0x00
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandTestErr
		MOVLW	0x00
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandTestErr
		MOVLW	0x01
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandTestErr
		MOVLW	0x01
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandTestErr
		MOVLW	0x44				; 0x40 ? 0x45 ? some kind of checksum???
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandTestErr

; send sequence number
			MOVF	FBUS_PacketNumber,w
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandTestErr
			CALL	FBUS_SendChecksum
			BNZ	SendMakeCallCommandTestErr
; result is OK
			BSF	STATUS,Z
			RETLW	0x00
SendMakeCallCommandTestErr:
			BCF	STATUS,Z
			RETLW	0xFF

;--------------------------------------------------------------------
; out: zero flag is set if OK
; in: DialoutNumber (zero-terminated string)
SendMakeCallCommand:
			CALL	Send200x55

			CALL	FBUS_ChecksumInit
			CALL	SendFBUS_Prefix
; Send 0x01 (make call)
		MOVLW	0x01
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandErr
		MOVLW	0x00
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandErr
; length
		MOVLW	D'23'
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandErr
		MOVLW	0x00
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandErr
		MOVLW	0x01
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandErr
		MOVLW	0x00
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandErr
		MOVLW	0x01
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandErr
; number length ???
		MOVLW	0x07
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandErr
; send number to dial
		MOVLW	0x00
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandErr
		MOVLW	'7'
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandErr
		MOVLW	0x00
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandErr
		MOVLW	'0'
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandErr
		MOVLW	0x00
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandErr
		MOVLW	'7'
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandErr
		MOVLW	0x00
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandErr
		MOVLW	'0'
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandErr

; send "block" (voice call) ???:
		MOVLW	0x05
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandErr
		MOVLW	0x01
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandErr
		MOVLW	0x05
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandErr
		MOVLW	0x00
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandErr
		MOVLW	0x02
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandErr
		MOVLW	0x00
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandErr
		MOVLW	0x00
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandErr
		MOVLW	0x01
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandErr
		MOVLW	0x01
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandErr
		MOVLW	0x44
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandErr

; send sequence number
			MOVF	FBUS_PacketNumber,w
			RCALL	FBUS_SendByteCS
			BNZ	SendMakeCallCommandErr
			CALL	FBUS_SendChecksum
			BNZ	SendMakeCallCommandErr
; result is OK
			BSF	STATUS,Z
			RETLW	0x00
SendMakeCallCommandErr:
			BCF	STATUS,Z
			RETLW	0xFF

;--------------------------------------------------------------------
Send004x55:
			MOVLW	D'4'
			MOVWF	Counter0x55
			BRA	Send200x55_01
;--------------------------------------------------------------------
Send200x55:
			MOVLW	D'200'
			MOVWF	Counter0x55
Send200x55_01:
			MOVLW	0x55
			RCALL	FBUS_SendByte
			BNZ	Send200x55_Err
			DECFSZ	Counter0x55,f
			BRA	Send200x55_01
; OK
			BSF	STATUS,Z
			RETLW	0x00
Send200x55_Err:
			BCF	STATUS,Z
			RETLW	0xFF
;--------------------------------------------------------------------
; sends FrameID (0x1E), Source (0x00==PC), Destination (0x10=ME)
; out: zero flag is set if OK
SendFBUS_Prefix:
			MOVLW	_FBUS_FrameID
			RCALL	FBUS_SendByteCS
			BNZ	FBUS_SendPrefixErr
			MOVLW	_FBUS_ME_ID	; Destination
			RCALL	FBUS_SendByteCS
			BNZ	FBUS_SendPrefixErr
			MOVLW	_FBUS_PC_ID	; Source
			RCALL	FBUS_SendByteCS
			BNZ	FBUS_SendPrefixErr
FBUS_SendPrefixOk:
			BSF	STATUS,Z
			RETLW	0x00
FBUS_SendPrefixErr:
			BCF	STATUS,Z
			RETLW	0xFF
;--------------------------------------------------------------------
; sends PacketNumber, ChecksumH, ChecksumL; increments FBUS_PacketNumber if success
; out: zero flag is set if OK
SendFBUS_Tail:
			MOVF	FBUS_PacketNumber,w
			RCALL	FBUS_SendByteCS
			BNZ	FBUS_SendPrefixErr
; send checksum
			MOVF	FBUS_ChecksumH,w
			RCALL	FBUS_SendByteCS
			BNZ	FBUS_SendPrefixErr
			MOVF	FBUS_ChecksumH,w
			RCALL	FBUS_SendByteCS
			BNZ	FBUS_SendPrefixErr
SendFBUS_TailOk:
		CALL	GetNextFBUS_PacketNumber
;			INCF	FBUS_PacketNumber,f
			BSF	STATUS,Z
			RETLW	0x00
SendFBUS_TailErr:
			BCF	STATUS,Z
			RETLW	0xFF
;--------------------------------------------------------------------
; out: zero flag is set if OK
; send byte and updates checksum
FBUS_SendChecksum:
			MOVF	FBUS_ChecksumH,w
			RCALL	FBUS_SendByte
			BNZ	FBUS_SendChecksumErr
			MOVF	FBUS_ChecksumL,w
			RCALL	FBUS_SendByte
			BNZ	FBUS_SendChecksumErr
FBUS_SendChecksumOk:
			BSF	STATUS,Z
			RETLW	0x00
FBUS_SendChecksumErr:
			BCF	STATUS,Z
			RETLW	0xFF
			
;--------------------------------------------------------------------
; out: zero flag is set if OK
; send byte and updates checksum
FBUS_SendByteCS:
; update checksum
			BTFSS	Flag,_LowOrHigh
			XORWF	FBUS_ChecksumH,f
			BTFSC	Flag,_LowOrHigh
			XORWF	FBUS_ChecksumL,f

			BTG	Flag,_LowOrHigh
;--------------------------------------------------------------------
; does not update checksum
FBUS_SendByte:
#if DEBUG
;		BRA	FBUS_SendByteOk
#endif
			CALL	PutByteToTX_Queue
			BNZ	FBUS_SendByteErr
			INCF	BlockLength,f
FBUS_SendByteOk:
			BSF	STATUS,Z
			RETLW	0x00
FBUS_SendByteErr:
			BCF	STATUS,Z
			RETLW	0xFF
;--------------------------------------------------------------------
FBUS_VarInit:
			MOVLW	0x01
			MOVWF	FBUS_PacketNumber
FBUS_ChecksumInit:
			CLRF	BlockLength
			CLRF	FBUS_ChecksumH
			CLRF	FBUS_ChecksumL
			BCF	Flag,_LowOrHigh
			RETURN

;--------------------------------------------------------------------
; critical error that makes no sense to continue operations
CriticalErrorReboot:
; set RAM bank0
			MOVLB	0x00
			MOVWF	ErrorCode
			CALL	DisableInterrupts
; log error number to terminal
			RCALL	CriticalError

; dump RAM to terminal
			CALL	DisableInterrupts
;			RCALL	RAM_Dump
; flash all LEDs
			MOVLW	D'50'
			MOVWF	ByteCounter
CriticalErrorReboot01:
			RCALL	ActLEDoff
			RCALL	ME_LEDoff
			RCALL	Delay200ms
			RCALL	ActLEDon
			RCALL	ME_LEDon
			RCALL	Delay200ms
			DECFSZ	ByteCounter,f
			BRA	CriticalErrorReboot01

			CALL	PowerOnInit
			GOTO	WarmStart
;			RESET
;			GOTO	0x0000	; StartBoot

;--------------------------------------------------------------------
; puts (adds) command to TX queue buffer
; in: W: Command number (in the following table)
; out: zero flag is set if OK
; out: PacketLength
_PacketLengthPosition	EQU	D'2'+1
SendCommandToME:
			MOVWF	CommandNumber

			CLRF	PacketLength
; check command number range
			MOVLW	_MaxCommandNumber
			SUBWF	CommandNumber,w
			BC	SendCommandToME_Err	; CommandNumber>=

			MOVLW	HIGH	ME_CMD_Table
			MOVWF	TBLPTRH
			MOVLW	LOW	ME_CMD_Table
			MOVWF	TBLPTRL
; *2 (ME_CMD_TableSize)
			MOVF	CommandNumber,w
			ADDWF	TBLPTRL,f
			BTFSC	STATUS,C
			INCF	TBLPTRH,f
			MOVF	CommandNumber,w
			ADDWF	TBLPTRL,f
			BTFSC	STATUS,C
			INCF	TBLPTRH,f
; *2 (ME_CMD_TableSize)
			MOVF	CommandNumber,w
			ADDWF	TBLPTRL,f
			BTFSC	STATUS,C
			INCF	TBLPTRH,f
			MOVF	CommandNumber,w
			ADDWF	TBLPTRL,f
			BTFSC	STATUS,C
			INCF	TBLPTRH,f

			TBLRD	*+		; get low byte of address from program memory
			MOVF	TABLAT,w
			MOVWF	StringAddressL
			TBLRD	*+		; get low byte of address from program memory
			MOVF	TABLAT,w
			MOVWF	StringAddressH

			TBLRD	*+		; get low byte of address from program memory
			MOVF	TABLAT,w
			MOVWF	CommandDataLengthL
			TBLRD	*+		; get low byte of address from program memory
			MOVF	TABLAT,w
			MOVWF	CommandDataLengthH

; set pointer to desired data
			MOVF	StringAddressH,w
			MOVWF	TBLPTRH
			MOVF	StringAddressL,w
			MOVWF	TBLPTRL
; test - get table data
			RCALL	CheckCommandDataLength
			BZ	SendCommandToME_Err	; data length is 0x0000

			MOVLW	_PacketLengthPosition
			MOVWF	PacketLengthPosition
SendCommandToME_Nxt:
			TBLRD	*+		; get low byte of address from program memory
;			MOVF	TABLAT,w
; this is for selecting packet length position to get PacketLength from memory
			MOVF	PacketLengthPosition,w
			BZ	SendCommandToME_01
;
			DECF	PacketLengthPosition,f
			BNZ	SendCommandToME_01
; remember value
			MOVF	TABLAT,w
			MOVWF	PacketLength
SendCommandToME_01:
			MOVF	TABLAT,w
; process current char
			RCALL	FBUS_SendByteCS	; PutByteToTX_Queue
			BNZ	SendCommandToME_Err
			RCALL	DecCommandDataLength
			BZ	SendCommandToME_End
			BRA	SendCommandToME_Nxt
SendCommandToME_End:
; Result is OK
			BSF	STATUS,Z
			RETLW	0x00
SendCommandToME_RetErr:
			BCF	STATUS,Z
			RETLW	0xFF
SendCommandToME_Err:
			MOVLW	_SendError01
			RCALL	CriticalError
			BRA	SendCommandToME_RetErr
;--------------------------------------------------------------------
; out: zero flag
CheckCommandDataLength:
			MOVF	CommandDataLengthH,w
			IORWF	CommandDataLengthL,w
			RETURN
;--------------------------------------------------------------------
; out: zero flag
DecCommandDataLength:
			DECF	CommandDataLengthL,f
			INCF	CommandDataLengthL,w
			BTFSC	STATUS,Z
			DECF	CommandDataLengthH,f
			BRA	CheckCommandDataLength
;			RETURN

;--------------------------------------------------------------------
DialoutPart1_Test:
			MOVLW	D'9'	; command code
			CALL	SendCommandNN
			RETURN
;--------------------------------------------------------------------
DialoutPart2_Test:
			MOVLW	D'10'	; command code
			CALL	SendCommandNN
			RETURN

;--------------------------------------------------------------------
ME_CMD_Table:
; DW	StartAddress
; DW	DataLengthInBytes
			DW	ME_Cmd000
			DW	0x00	 	; in bytes
			DW	ME_Cmd001
			DW	(ME_Cmd002-ME_Cmd001) 	; in bytes
			DW	ME_Cmd002
			DW	(ME_Cmd003-ME_Cmd002)	; in bytes
			DW	ME_Cmd003
			DW	(ME_Cmd004-ME_Cmd003)-1 	; in bytes
			DW	ME_Cmd004
			DW	(ME_Cmd005-ME_Cmd004)
			DW	ME_Cmd005
			DW	(ME_Cmd006-ME_Cmd005) 	; in bytes
			DW	ME_Cmd006
			DW	(ME_Cmd007-ME_Cmd006)
			DW	ME_Cmd007
			DW	(ME_Cmd008-ME_Cmd007)
			DW	ME_Cmd008
			DW	(ME_Cmd009-ME_Cmd008)
			DW	ME_Cmd009
			DW	(ME_Cmd010-ME_Cmd009)
			DW	ME_Cmd010
			DW	(ME_Cmd011-ME_Cmd010)
_MaxCommandNumber	EQU	($-ME_CMD_Table)/2	; max allowed+1
;--------------------------------------------------------------------
; Program memory table data routines
; data format:
;			DB	cmd, 0x00
;			DB	Length,nn	; Length: Should be EVEN value (roundup), because packet size should be EVEN value

; init (?) command
ME_Cmd000:
; init (?) command
ME_Cmd001:
;0xD9: Requests during connection initialization (Nokia Connection Manager)
;FULL: 1E 00 10:D9 00 08 00 02 00 41 00 00 01 pn cs1 cs2
; ???
			DB	0xD9,0x00	; msg type, 0x00
			DB	0x08,0x00	; length, 0x00
			DB	0x02,0x00	;
			DB	0x41,0x00	;
			DB	0x00,0x01	; 
ME_Cmd002:
#if 1
; ??? try to dial
			DB	0x01,0x00	; msg type, 0x00
			DB	0x32,0x01	; length+data

			DB	0x49,0x00	; 
			DB	0x0E,0x01	; 
			DB	0x80,0x0B	; 

			DB	0x00,0x38	; 8
			DB	0x00,0x37	; 7
			DB	0x00,0x30	; 0
			DB	0x00,0x30	; 0
			DB	0x00,0x34	; 4
			DB	0x00,0x35	; 5
			DB	0x00,0x30	; 0
			DB	0x00,0x30	; 0
			DB	0x00,0x36	; 6
			DB	0x00,0x37	; 7
			DB	0x00,0x34	; 4
			DB	0x00,0x00	; 
			DB	0x00,0x00	; 
			DB	0x00,0x00	; 

			DB	0xF9,0x9C	; 
			DB	0x42,0x00	; 
			DB	0x06,0x20	; 
			DB	0xE4,0x00	; 
			DB	0x00,0x00	; 
			DB	0x09,0x00	; 
			DB	0x00,0x01	; 

;			DB	0x05,0x05	; 
;			DB	0x00,0x02	; 
;			DB	0x00,0x00	; 
;			DB	0x01,0x01	; 
;
;			DB	0x38,0x00	; 8
;			DB	0x37,0x00	; 7
;			DB	0x30,0x00	; 0
;			DB	0x30,0x00	; 0
;			DB	0x34,0x00	; 4
;			DB	0x35,0x00	; 5
;			DB	0x30,0x00	; 0
;			DB	0x30,0x00	; 0
;			DB	0x36,0x00	; 6
;			DB	0x37,0x00	; 7
;			DB	0x34,0x01	; 4

;			DB	0x05,0x00	; 
;			DB	0x02,0x00	; 
;			DB	0x00,0x00	; 
;			DB	0x01,0x01	; 

;			DB	0x01,0x0B	; 0x01, length

;			DB	0x38,0x37	; 8
;			DB	0x30,0x30	; 7
;			DB	0x34,0x35	; 0
;			DB	0x30,0x30	; 0
;			DB	0x36,0x37	; 4
;			DB	0x34,0x00	; 5
;			DB	0x01,0x00	; 

;			DB	0x01,0x00	; 
;			DB	0x01,0x38	; 
;			DB	0x37,0x30	; 8
;			DB	0x30,0x34	; 7
;			DB	0x35,0x30	; 0
;			DB	0x30,0x36	; 0
;			DB	0x37,0x34	; 4
;			DB	0x00,0x05	; 5
#endif
#if 0
; get date/time
; works (NK2280i)
			DB	0x19,0x00	; msg type, 0x00
			DB	0x08,0x00	; length+data
			DB	0x01,0x00	; 
			DB	0x0A,0x00	; 
			DB	0x00,0x01	;
#endif
#if 0
; ??? unknown command
; looks like valid response (NK2280i)
			DB	0x39,0x00	; msg type, 0x00
			DB	0x06,0x00	; length+data
			DB	0x01,0x00	; 
			DB	0x05,0x01	; 
#endif
#if 0
; get battery info?
; looks like valid response (NK2280i)
			DB	0x17,0x00	; msg type, 0x00
			DB	0x08,0x00	; length+data
			DB	0x01,0x00	; 
			DB	0x0A,0x02	; 
			DB	0x00,0x01	; 
#endif
#if 0
; get battery info?
; looks like valid response
			DB	0x17,0x00	; msg type, 0x00
			DB	0x08,0x00	; length+data
			DB	0x01,0x00	; 
			DB	0x0A,0x02	; 
			DB	0x00,0x01	; 
#endif
#if 0
; works somehow, ME hangs after a while
			DB	0x4B,0x00	; MsgType
			DB	0x02,0x01	; Length
#endif
#if 0
; works somehow, ME hangs after a while
			DB	0x01,0x00	; MsgType
			DB	0x02,0x01	; Length
#endif
#if 0
; works somehow
			DB	0x4A,0x00	; msg type, 0x00
			DB	0x03,0x00	; length+data
			DB	0x01,0x00	; 
#endif
#if 0
; does not work
			DB	0x04,0x00	; msg type, 0x00
			DB	0x05,0x00	; length+data
			DB	0x01,0x00	; --
			DB	0x01,0x00	; --
#endif
#if 0
; works somehow
			DB	0x4A,0x00	; msg type, 0x00
			DB	0x03,0x00	; length+data
			DB	0x01,0x00	; --
#endif
#if 0
; does not work
			DB	0x4B,0x00	; msg type, 0x00
			DB	0x03,0x00	; length+data
			DB	0x01,0x00	; --
#endif
#if 0
; not working
; -1
			DB	0x01,0x00	; msg type, 0x00
			DB	0x08,0x00	; length+data
			DB	0x01,0x00	;
			DB	0x0A,0x02	;
			DB	0x00,0x01	;
			DB	0x46,0x00	;
#endif
#if 0
; not working
; no ACK
; -1
			DB	0x01,0x00
			DB	0x06,0x00
			DB	0x01,0x00
			DB	0x20,0x01
			DB	0x46,0x00	; nn, --
#endif
#if 0
; not working
; ME Respods with an ACK packet for this command
; -1
			DB	0x01,0x00
			DB	0x07,0x00
			DB	0x01,0x00
			DB	0x00,0x00
			DB	0x00,0x00	; nn, --
#endif
#if 0
; not working
			DB	0x01,0x00	; msg type, 0x00
			DB	0x01,0x01	; length+data
#endif
#if 0
; not working
			DB	0x01,0x00	; msg type, 0x00
			DB	0x01,0x00	; length+data
#endif
#if 0
; ME Respods with an ACK packet for this command
; -1
			DB	0x01,0x00
			DB	0x07,0x00
			DB	0x01,0x00
			DB	0x20,0x01
			DB	0x46,0x00
#endif
#if 0
; $$$
; -1
			DB	0x01,0x00
			DB	0x03,0x00
			DB	0x01,0x00
#endif
ME_Cmd003:
; Network Status (???)
#if 0
; looks like it is not good for checking incoming call status
			DB	0x0A,0x00
			DB	0x06,0x00
			DB	0x01,0x00
			DB	0x81,0x01
#endif
#if 0
; -1
; looks like not working
			DB	0x01,0x00
			DB	0x02,0x00
			DB	0x20,0x00
#endif
#if 0
; -1
; looks like not working
			DB	0x04,0x00
			DB	0x02,0x00
			DB	0x01,0x00
#endif
#if 0
; get IMEI??
; not working as thought
			DB	0x1B,0x00
			DB	0x06,0x00
			DB	0x01,0x00
			DB	0x01,0x01
#endif
#if 1
; works
; look like this command tells ME to generate many status messages automatically
; -1
			DB	0x10,0x00
			DB	0x0D,0x00
			DB	0x01,0x00
			DB	0x10,0x06
			DB	0x01,0x02
			DB	0x0A,0x14
			DB	0x17,0x39
			DB	0x01,0x00
#endif
ME_Cmd004:
#if 1
#if ME_TYPE==NOKIA_2280
; Get IMEI
; NK3100: 1B 00 07 00 01 00 00 41 01 
; NK2280: 1B 00 07 00 01 00 00 44 01 pn cs1 cs2 (???)
; strangely does not work

			DB	0x1B,0x00	; msg type, 0x00
			DB	0x08,0x00	; length, 0x00
			DB	0x03,0x08	;
			DB	0x07,0x01	;
			DB	0xFF,0x01	; 

#if 0
; ME (NK2280i) responds with lots of info
			DB	0x1B,0x00	; msg type, 0x00
			DB	0x08,0x00	; length, 0x00
			DB	0x03,0x08	;
			DB	0x07,0x01	;
			DB	0xFF,0x01	; 
#endif

;			DB	0x1B,0x00	; msg type, 0x00
;			DB	0x0A,0x00	; length, 0x00
;			DB	0x03,0x09	;
;			DB	0x00,0x41	;
;			DB	0x00,0x00	; 
;			DB	0x00,0x01	; 
#endif
#endif
ME_Cmd005:
; Release a call (???)
; not working (NK3105)
			DB	0x01,0x00	; msg type, 0x00
			DB	0x0C,0x00	; length, 0x00
			DB	0x01,0x00	;
			DB	0x09,0x00	;
			DB	0x01,0x07	; 
			DB	0x04,0x02	; 
			DB	0x00,0x01	; 
ME_Cmd006:
; Enable notifications (works on NK3105)
; 1E 00 10:10 00 08 00 01 00 10 01 01 01 41 0E 49
			DB	0x10,0x00	; msg type, 0x00
			DB	0x08,0x00	; length, 0x00
			DB	0x01,0x00	;
			DB	0x10,0x01	;
			DB	0x01,0x01	; 
ME_Cmd007:
#if 1
; ??? try to dial
			DB	0x01,0x00	; msg type, 0x00
			DB	0x32,0x01	; length+data

			DB	0x49,0x00	; 
			DB	0x0E,0x01	; 
			DB	0x80,0x0B	; 

			DB	0x00,0x38	; 8
			DB	0x00,0x37	; 7
			DB	0x00,0x30	; 0
			DB	0x00,0x30	; 0
			DB	0x00,0x34	; 4
			DB	0x00,0x35	; 5
			DB	0x00,0x30	; 0
			DB	0x00,0x30	; 0
			DB	0x00,0x36	; 6
			DB	0x00,0x37	; 7
			DB	0x00,0x34	; 4
			DB	0x00,0x00	; 
			DB	0x00,0x00	; 
			DB	0x00,0x00	; 

			DB	0xF9,0x9C	; 
			DB	0x42,0x00	; 
			DB	0x06,0x20	; 
			DB	0xE4,0x00	; 
			DB	0x00,0x00	; 
			DB	0x09,0x00	; 
			DB	0x00,0x01	; 

;			DB	0x05,0x05	; 
;			DB	0x00,0x02	; 
;			DB	0x00,0x00	; 
;			DB	0x01,0x01	; 
;
;			DB	0x38,0x00	; 8
;			DB	0x37,0x00	; 7
;			DB	0x30,0x00	; 0
;			DB	0x30,0x00	; 0
;			DB	0x34,0x00	; 4
;			DB	0x35,0x00	; 5
;			DB	0x30,0x00	; 0
;			DB	0x30,0x00	; 0
;			DB	0x36,0x00	; 6
;			DB	0x37,0x00	; 7
;			DB	0x34,0x01	; 4

;			DB	0x05,0x00	; 
;			DB	0x02,0x00	; 
;			DB	0x00,0x00	; 
;			DB	0x01,0x01	; 

;			DB	0x01,0x0B	; 0x01, length

;			DB	0x38,0x37	; 8
;			DB	0x30,0x30	; 7
;			DB	0x34,0x35	; 0
;			DB	0x30,0x30	; 0
;			DB	0x36,0x37	; 4
;			DB	0x34,0x00	; 5
;			DB	0x01,0x00	; 

;			DB	0x01,0x00	; 
;			DB	0x01,0x38	; 
;			DB	0x37,0x30	; 8
;			DB	0x30,0x34	; 7
;			DB	0x35,0x30	; 0
;			DB	0x30,0x36	; 0
;			DB	0x37,0x34	; 4
;			DB	0x00,0x05	; 5
#endif
ME_Cmd008:
#if 1
; ??? try to dial
			DB	0x01,0x00	; msg type, 0x00
			DB	0x32,0x01	; length+data

			DB	0x49,0x00	; 
			DB	0x0E,0x01	; 
			DB	0x80,0x0B	; 

			DB	0x00,0x38	; 8
			DB	0x00,0x37	; 7
			DB	0x00,0x30	; 0
			DB	0x00,0x30	; 0
			DB	0x00,0x34	; 4
			DB	0x00,0x35	; 5
			DB	0x00,0x30	; 0
			DB	0x00,0x30	; 0
			DB	0x00,0x36	; 6
			DB	0x00,0x37	; 7
			DB	0x00,0x34	; 4
			DB	0x00,0x00	; 
			DB	0x00,0x00	; 
			DB	0x00,0x00	; 

			DB	0xF9,0x9C	; 
			DB	0x42,0x00	; 
			DB	0x06,0x20	; 
			DB	0xE4,0x00	; 
			DB	0x00,0x00	; 
			DB	0x09,0x00	; 
			DB	0x00,0x01	; 

;			DB	0x05,0x05	; 
;			DB	0x00,0x02	; 
;			DB	0x00,0x00	; 
;			DB	0x01,0x01	; 
;
;			DB	0x38,0x00	; 8
;			DB	0x37,0x00	; 7
;			DB	0x30,0x00	; 0
;			DB	0x30,0x00	; 0
;			DB	0x34,0x00	; 4
;			DB	0x35,0x00	; 5
;			DB	0x30,0x00	; 0
;			DB	0x30,0x00	; 0
;			DB	0x36,0x00	; 6
;			DB	0x37,0x00	; 7
;			DB	0x34,0x01	; 4

;			DB	0x05,0x00	; 
;			DB	0x02,0x00	; 
;			DB	0x00,0x00	; 
;			DB	0x01,0x01	; 

;			DB	0x01,0x0B	; 0x01, length

;			DB	0x38,0x37	; 8
;			DB	0x30,0x30	; 7
;			DB	0x34,0x35	; 0
;			DB	0x30,0x30	; 0
;			DB	0x36,0x37	; 4
;			DB	0x34,0x00	; 5
;			DB	0x01,0x00	; 

;			DB	0x01,0x00	; 
;			DB	0x01,0x38	; 
;			DB	0x37,0x30	; 8
;			DB	0x30,0x34	; 7
;			DB	0x35,0x30	; 0
;			DB	0x30,0x36	; 0
;			DB	0x37,0x34	; 4
;			DB	0x00,0x05	; 5
#endif
ME_Cmd009:
#define DCMD	0x61
#if 1
; dialout Part1 of 2
			DB	0x01,0x00	; msg type, 0x00
			DB	0x1E,0x00	; length+data

			DB	0x01,0x00	; 
			DB	0x61,0x0B	; 0x61, NumberLength

			DB	0x00,0x38	; 8
			DB	0x00,0x33	; 7
			DB	0x00,0x33	; 0
			DB	0x00,0x33	; 0
			DB	0x00,0x32	; 4
			DB	0x00,0x31	; 5
			DB	0x00,0x31	; 0
			DB	0x00,0x34	; 0
			DB	0x00,0x34	; 6
			DB	0x00,0x35	; 7
			DB	0x00,0x36	; 4

			DB	0x00,0x01	;
#endif
#if 0
; dialout Part1 of 2
			DB	0x01,0x00	; msg type, 0x00
			DB	0x24,0x00	; length+data

			DB	0x01,0x00	;
			DB	DCMD,0x0B	;

			DB	0x00,0x38	; 8
			DB	0x00,0x37	; 7
			DB	0x00,0x30	; 0
			DB	0x00,0x30	; 0
			DB	0x00,0x34	; 4
			DB	0x00,0x35	; 5
			DB	0x00,0x30	; 0
			DB	0x00,0x30	; 0
			DB	0x00,0x36	; 6
			DB	0x00,0x37	; 7
			DB	0x00,0x34	; 4

			DB	0x00,0x01	;
			DB	0x00,0x01	;
			DB	0x00,0x01	;
			DB	0x00,0x01	; 
#endif
ME_Cmd010:
#if 1
; 
; dialout Part2 of 2
			DB	0x01,0x00	; msg type, 0x00
			DB	0x1E,0x00	; length+data

			DB	0x01,0x00	; 
			DB	0x01,0x00	; 

			DB	0x0B,0x38	; 8
			DB	0x00,0x33	; 7
			DB	0x00,0x33	; 0
			DB	0x00,0x33	; 0
			DB	0x00,0x32	; 4
			DB	0x00,0x31	; 5
			DB	0x00,0x31	; 0
			DB	0x00,0x34	; 0
			DB	0x00,0x34	; 6
			DB	0x00,0x35	; 7
			DB	0x00,0x36	; 4

			DB	0x05,0x01	; 
;			DB	0x01,0x00	; --
#endif
#if 0
; dialout Part2 of 2
			DB	0x01,0x00	; msg type, 0x00
			DB	0x28,0x00	; length+data

			DB	0x01,0x00	; 
			DB	0x00,0x00	;
			DB	0x00,0x00	;
			DB	0x00,0x00	;
			DB	0x00,0x00	;
			DB	0x00,0x00	;
			DB	0x00,0x00	;

			DB	0x0B,0x00	;

			DB	0x38,0x00	; 8
			DB	0x33,0x00	; 3
			DB	0x33,0x00	; 3
			DB	0x33,0x00	; 3
			DB	0x32,0x00	; 2
			DB	0x32,0x00	; 1
			DB	0x32,0x00	; 1
			DB	0x34,0x00	; 4
			DB	0x34,0x00	; 4
			DB	0x35,0x00	; 5
			DB	0x36,0x01	; 6 ,0x01
#endif
ME_Cmd011:
;--------------------------------------------------------------------
ActLEDon:
			BSF	LATC,_ActLED
			RETURN
;--------------------------------------------------------------------
ActLEDoff:
			BCF	LATC,_ActLED
			RETURN
;--------------------------------------------------------------------
ToggleActLED:
			BTG	LATC,_ActLED
			RETURN
;--------------------------------------------------------------------
ToggleME_LED:
			BTG	LATC,_ME_LED
			RETURN
;--------------------------------------------------------------------
ME_LEDon:
			BSF	LATC,_ME_LED
			RETURN
;--------------------------------------------------------------------
ME_LEDoff:
			BCF	LATC,_ME_LED
			RETURN

;--------------------------------------------------------------------
Delay200ms:
			MOVLW	D'40'
			MOVWF	DelayValueH
			BRA	PowerupDelayLoop
;--------------------------------------------------------------------
; Delay 1 sec
PowerupDelay:
			MOVLW	D'200'
			MOVWF	DelayValueH
PowerupDelayLoop:
			RCALL	Delay5ms
			DECFSZ	DelayValueH,f
			BRA	PowerupDelayLoop
			RETURN
;--------------------------------------------------------------------
Delay5ms:
			BRA	Delay5ms_01
Delay5ms_01:
#if CLOCK==D'7372800'
; 9216 commands
			MOVLW	D'230'
			MOVWF	DelayValueL
			CLRWDT
Delay5msLoop:
			NOP
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			DECFSZ	DelayValueL,f
			BRA	Delay5msLoop		; *40

			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			BRA	$+_NEXT_CMD_REL
			CLRWDT
#else
	ERROR
#endif
			RETURN
;--------------------------------------------------------------------
DisableInterrupts:
			BCF	INTCON,PEIE	; disable peripheral interrupts
			BCF	INTCON,GIEH
			BTFSC	INTCON,GIEH
			BRA	DisableInterrupts
			RETURN
;--------------------------------------------------------------------
EnableInterrupts:
			BSF	INTCON,PEIE	; enable peripheral interrupts
			BSF	INTCON,GIEH
			RETURN

;--------------------------------------------------------------------
_ME_WaitIdleTimeout		EQU	0xA4F8	; 5, D'50000' - about 20 seconds
_ME_WaitIdleTimeoutG		EQU	0x08	; 0x08A4F8 - should be about 30 seconds
ME_SetWaitIdleTimeout:
				MOVLW	_ME_WaitIdleTimeoutG
				MOVWF	ME_TimeoutG
				MOVLW	HIGH	_ME_WaitIdleTimeout
				MOVWF	ME_TimeoutH
				MOVLW	LOW	_ME_WaitIdleTimeout
				MOVWF	ME_TimeoutL
				RETURN
;--------------------------------------------------------------------
ME_SetWaitDataTimeoutShort:
_ME_WaitDataTimeoutShort	EQU	0x49C4*2	; 1sec 0x49C4	; about 1 sec
_ME_WaitDataTimeoutShortG	EQU	D'0'		
				MOVLW	_ME_WaitDataTimeoutShortG
				MOVWF	ME_TimeoutG
				MOVLW	HIGH	_ME_WaitDataTimeoutShort
				MOVWF	ME_TimeoutH
				MOVLW	LOW	_ME_WaitDataTimeoutShort
				MOVWF	ME_TimeoutL
				RETURN
;--------------------------------------------------------------------
_ME_WaitDataTimeout		EQU	D'50000'	;
_ME_WaitDataTimeoutG		EQU	D'1'		
ME_SetWaitDataTimeout:
				MOVLW	_ME_WaitDataTimeoutG
				MOVWF	ME_TimeoutG
				MOVLW	HIGH	_ME_WaitDataTimeout
				MOVWF	ME_TimeoutH
				MOVLW	LOW	_ME_WaitDataTimeout
				MOVWF	ME_TimeoutL
				RETURN
;--------------------------------------------------------------------
_ME_WaitDataTimeout01		EQU	D'100'		;
_ME_WaitDataTimeoutG_01		EQU	D'0'
ME_SetWaitDataTimeout01:
				MOVLW	_ME_WaitDataTimeoutG_01
				MOVWF	ME_TimeoutG
				MOVLW	HIGH	_ME_WaitDataTimeout01
				MOVWF	ME_TimeoutH
				MOVLW	LOW	_ME_WaitDataTimeout01
				MOVWF	ME_TimeoutL
				RETURN
;--------------------------------------------------------------------
_ME_WaitDataTimeoutWFC1		EQU	D'40000'		;
_ME_WaitDataTimeoutWFC1_G	EQU	D'0'
ME_SetWaitDataTimeoutWFC1:
				MOVLW	_ME_WaitDataTimeoutWFC1_G
				MOVWF	ME_TimeoutG
				MOVLW	HIGH	_ME_WaitDataTimeoutWFC1
				MOVWF	ME_TimeoutH
				MOVLW	LOW	_ME_WaitDataTimeoutWFC1
				MOVWF	ME_TimeoutL
				RETURN
;--------------------------------------------------------------------
_ME_WaitDataTimeoutWFC2		EQU	D'65000'		;
_ME_WaitDataTimeoutWFC2_G	EQU	D'0'
ME_SetWaitDataTimeoutWFC2:
				MOVLW	_ME_WaitDataTimeoutWFC2_G
				MOVWF	ME_TimeoutG
				MOVLW	HIGH	_ME_WaitDataTimeoutWFC2
				MOVWF	ME_TimeoutH
				MOVLW	LOW	_ME_WaitDataTimeoutWFC2
				MOVWF	ME_TimeoutL
				RETURN
;--------------------------------------------------------------------
_ME_DialtoneGenTimeout		EQU	D'425'*D'2'*D'15'	; =D'12750' for 15 seconds
_ME_DialtoneGenTimeoutG		EQU	D'0'
ME_DialtoneGenTimeout:
				MOVLW	_ME_DialtoneGenTimeoutG
				MOVWF	ME_TimeoutG
				MOVLW	HIGH	_ME_DialtoneGenTimeout
				MOVWF	ME_TimeoutH
				MOVLW	LOW	_ME_DialtoneGenTimeout
				MOVWF	ME_TimeoutL
				RETURN
;--------------------------------------------------------------------
ME_BusyToneGenTimeout:
_ME_BusyToneGenTimeout		EQU	D'425'/2
_ME_BusyToneGenTimeoutG		EQU	D'0'
ME_BusyToneGenTimeout:
				MOVLW	_ME_BusyToneGenTimeoutG
				MOVWF	ME_TimeoutG
				MOVLW	HIGH	_ME_BusyToneGenTimeout
				MOVWF	ME_TimeoutH
				MOVLW	LOW	_ME_BusyToneGenTimeout
				MOVWF	ME_TimeoutL
				RETURN
;--------------------------------------------------------------------
; $$$ adjust for appx. 5 seconds
_ME_SetNumberTimeout		EQU	0x0EE5
_ME_SetNumberTimeoutG		EQU	D'2'
ME_SetNumberTimeout:
				MOVLW	_ME_SetNumberTimeoutG
				MOVWF	ME_TimeoutG
				MOVLW	HIGH	_ME_SetNumberTimeout
				MOVWF	ME_TimeoutH
				MOVLW	LOW	_ME_SetNumberTimeout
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
#include "rs232sw.asm"
;--------------------------------------------------------------------
;----------------- Display Hexadecimal Value (Byte) -----------------
T_DisplayHexValue:
			MOVWF	HexValue
			SWAPF	HexValue,w
; process higher 4 bits
			RCALL	DisplayHex01T
; Process lower 4 Bits
			MOVF	HexValue,w
			RCALL	DisplayHex01T
			MOVF	HexValue,w
			RETURN

;--------------------------------------------------------------------
DisplayHex01T:
			ANDLW	0Fh
			SUBLW	.10-1
			BTFSC	STATUS,C
			BRA	NumberLT
; Letter (A..F)
			XORLW	0FFh
			ADDLW	'A'
			BRA	NumberL1T
NumberLT:
			ADDLW	0F6h	; =-10
			XORLW	0FFh
			ADDLW	'0'
NumberL1T:
			GOTO	T_SendChar
;--------------------------------------------------------------------
; in: TBLPTRH, TBLPTRL: Message address in program memory (zero-terminated string)
; mod: ByteCounter
T_DisplayMessage:
			MOVLW	0xFF
			MOVWF	ByteCounter
T_DisplayMessage01:
			TBLRD	*+
			MOVF	TABLAT,w
			BZ	T_DisplayMessageRet
			CLRWDT
			RCALL	T_SendChar
			DECF	ByteCounter,f
			BZ	T_DisplayMessageRetErr
			BRA	T_DisplayMessage01
T_DisplayMessageRet:
			RETURN
T_DisplayMessageRetErr:
			MOVLW	_NoEndOfDataDetected
			CALL	CriticalError
			BRA	T_DisplayMessageRet
;--------------------------------------------------------------------
T_DisplayCRLF:
			MOVLW	CR
			RCALL	T_SendChar
			MOVLW	LF
			BRA	T_SendChar

;--------------------------------------------------------------------
BridgeDisconnect:
			MOVF	LATB,W
			BSF	WREG,_BRIDGE_A
			BSF	WREG,_BRIDGE_B
			BCF	WREG,_BRIDGE_C
			BCF	WREG,_BRIDGE_D
			MOVWF	LATB
			RETURN
;--------------------------------------------------------------------
BridgeConnectPlus:
			MOVF	LATB,W
			BCF	WREG,_BRIDGE_A
			BSF	WREG,_BRIDGE_B
			BCF	WREG,_BRIDGE_C
			BSF	WREG,_BRIDGE_D
			MOVWF	LATB
			RETURN
;--------------------------------------------------------------------
BridgeConnectMinus:
			MOVF	LATB,W
			BSF	WREG,_BRIDGE_A
			BCF	WREG,_BRIDGE_B
			BSF	WREG,_BRIDGE_C
			BCF	WREG,_BRIDGE_D
			MOVWF	LATB
			RETURN
;--------------------------------------------------------------------
; in: W: Error code
CriticalError:
			MOVWF	ErrorCode

			CALL	RingDisable

;			RCALL	CheckDuplicateErrors
;			BZ	CriticalErrorRet
; log error to terminal
			CALL	T_DisplayCRLF
			MOVLW	HIGH	ErrorMessage
			MOVWF	TBLPTRH
			MOVLW	LOW	ErrorMessage
			MOVWF	TBLPTRL
			CALL	T_DisplayMessage
			MOVF	ErrorCode,w
			CALL	T_DisplayHexValue
			CALL	T_DisplayCRLF
CriticalErrorRet:
			RETURN
;--------------------------------------------------------------------
; update flag according to current port state
DetectTerminalActivityInit:
			BCF	TraceToTerminalFlag,_TRX_PortStatePrev
			BTFSC	PORTC,_TRX
			BSF	TraceToTerminalFlag,_TRX_PortStatePrev
			RETURN
;--------------------------------------------------------------------
; out: zero flag is set if data on serial port detected
; Timing: 16
DetectTerminalActivity:
; get current port state
			BCF	TraceToTerminalFlag,_TRX_PortState
			BTFSC	PORTC,_TRX
			BSF	TraceToTerminalFlag,_TRX_PortState
; compare with previous state
			MOVLW	0x00
			BTFSC	TraceToTerminalFlag,_TRX_PortState
			XORLW	0xFF
			BTFSC	TraceToTerminalFlag,_TRX_PortStatePrev
			XORLW	0xFF
			BTFSS	STATUS,Z
			BRA	TerminalActivityDetected
			NOP
			BCF	STATUS,Z
			RETLW	0xFF
TerminalActivityDetected:
			BSF	STATUS,Z
			RETLW	0x00

;--------------------------------------------------------------------
; activity on PC terminal detected
TerminalMenu:
			RCALL	DisableInterrupts
			CALL	ActLEDon
			CALL	ME_LEDoff
; Display welcome message
			MOVLW	HIGH	TerminalStartMessage
			MOVWF	TBLPTRH
			MOVLW	LOW	TerminalStartMessage
			MOVWF	TBLPTRL
			CALL	T_DisplayMessage
TerminalMenuLoop:
; Display prompt
			MOVLW	HIGH	TerminalPromptMessage
			MOVWF	TBLPTRH
			MOVLW	LOW	TerminalPromptMessage
			MOVWF	TBLPTRL
			CALL	T_DisplayMessage
			
			CALL	GetByteFromTerm
			BTFSC	STATUS,Z
			GOTO	TerminalActivityDetectedFinT
			MOVWF	TempChar
			SUBLW	ESC
			BTFSC	STATUS,Z
			GOTO	TerminalActivityDetectedFinESC
; 
			MOVF	TempChar,w
			SUBLW	'1'
			BTFSC	STATUS,Z
			CALL	RingTest

			MOVF	TempChar,w
			SUBLW	'2'
			BTFSC	STATUS,Z
			CALL	DTMF_DetTest

			MOVF	TempChar,w
			SUBLW	'3'
			BTFSC	STATUS,Z
			CALL	DialtoneGenTest

			MOVF	TempChar,w
			SUBLW	'4'
			BTFSC	STATUS,Z
			CALL	ME_InterfaceTest

			MOVF	TempChar,w
			SUBLW	'U'
			BTFSC	STATUS,Z
			CALL	ToggleActLED

			MOVF	TempChar,w
			SUBLW	'M'
			BTFSC	STATUS,Z
			CALL	ToggleME_LED

			MOVF	TempChar,w
			SUBLW	'Z'
			BTFSC	STATUS,Z
			CALL	BridgeDisconnect

			MOVF	TempChar,w
			SUBLW	'X'
			BTFSC	STATUS,Z
			CALL	BridgeConnectPlus

			MOVF	TempChar,w
			SUBLW	'C'
			BTFSC	STATUS,Z
			CALL	BridgeConnectMinus

			GOTO	TerminalMenuLoop
TerminalActivityDetectedFinESC:
TerminalActivityDetectedFinT:
TerminalMenuRet:
			CALL	DetectTerminalActivityInit
			RETURN

;--------------------------------------------------------------------
; 425Hz, T/2~=2168cmd
DialtoneGenTest:
			CALL	RingDisable
			CALL	BridgeConnectPlus
DialtoneGenTestLoop01:
			MOVLW	D'103'
			MOVWF	DelayValueL
DialtoneGenTestLoop02:
			CALL	DetectTerminalActivity	; 16
			BTFSC	STATUS,Z
			BRA	DialtoneGenTestFin
			DECFSZ	DelayValueL,f
			BRA	DialtoneGenTestLoop02
			CLRWDT
; toggle sound bit
			BTG	LATC,_TONE_GEN
			BRA	DialtoneGenTestLoop01
DialtoneGenTestFin:
			RETURN
;--------------------------------------------------------------------
DTMF_DetTest:
			CALL	BridgeConnectPlus
DTMF_DetTestLoop:
		CLRWDT
; exit on any key pressed
			CALL	DetectTerminalActivity
			BTFSC	STATUS,Z
			BRA	DTMF_DetTestFin
		CALL	CheckDTMF_PresenseL
		BTFSS	STATUS,Z
		BRA	DTMF_DetTestLoop
		CALL	GetDTMF_w
		CALL	ConvertDialDigitToChar
		CALL	T_SendChar
			BRA	DTMF_DetTestLoop
DTMF_DetTestFin:
			CALL	GetByteFromTerm
			RETURN

;--------------------------------------------------------------------
ME_InterfaceTest:
			CALL	ME_KeyboardInit
ME_InterfaceTestLoop:
			CALL	GetByteFromTerm
			BTFSC	STATUS,Z
			GOTO	ME_InterfaceTestRetTimeout
			MOVWF	TempChar
			SUBLW	ESC
			BTFSC	STATUS,Z
			GOTO	ME_InterfaceTestRet
		MOVLW	'0'
		SUBWF	TempChar,w
		BTFSS	STATUS,Z
		GOTO	ME_InterfaceTest01
		MOVLW	_ME_Button0
		GOTO	ME_InterfaceTestD
ME_InterfaceTest01:
		MOVLW	BS
		SUBWF	TempChar,w
		BTFSS	STATUS,Z
		GOTO	ME_InterfaceTest02
		MOVLW	_ME_ButtonRelease
		GOTO	ME_InterfaceTestD
ME_InterfaceTest02:
		MOVLW	'1'
		SUBWF	TempChar,w
		BTFSS	STATUS,Z
		GOTO	ME_InterfaceTest03
		MOVLW	_ME_Button1
		GOTO	ME_InterfaceTestD
ME_InterfaceTest03:
		MOVLW	' '
		SUBWF	TempChar,w
		BTFSS	STATUS,Z
		GOTO	ME_InterfaceTest04
		MOVLW	0x00
		GOTO	ME_InterfaceTestD
ME_InterfaceTest04:

		GOTO	ME_InterfaceTestNext
ME_InterfaceTestD:
		CALL	ME_KeyboardDial
; display response byte
		CALL	T_DisplayHexValue
		MOVLW	' '
		CALL	T_SendChar
			GOTO	ME_InterfaceTestNext
ME_InterfaceTestNext:
			GOTO	ME_InterfaceTestLoop
ME_InterfaceTestRetTimeout:
			GOTO	ME_InterfaceTestLoop
ME_InterfaceTestRet:
			CLRF	TempChar
			RETURN

;--------------------------------------------------------------------
; in:	W=0x01..0x09, 0x0A (for'0'), 0x0B (for '*'), 0x0C (for ('#')
; out:	w='1'..'9','0'
;	w=0x00 (zero flag is set if out of range error)
; used RAM: temp
; Status: OK
ConvertDialDigitToChar:
			MOVWF	temp
; check for * and #
			MOVLW	0x0B
			SUBWF	temp,w
			BTFSC	STATUS,Z
			GOTO	ConvertDialDigitToCharOkB
			MOVLW	0x0C
			SUBWF	temp,w
			BTFSC	STATUS,Z
			GOTO	ConvertDialDigitToCharOkC
; range check
			SUBLW	0x01-1
			BTFSC	STATUS,C
			GOTO	ConvertDialDigitToCharErr

			MOVF	temp,w
			SUBLW	0x0A
			BTFSS	STATUS,C
			GOTO	ConvertDialDigitToCharErr
; range check completed OK
			MOVLW	0x0A		; replace zero (0xA) with 0x0
			SUBWF	temp,w
			BTFSC	STATUS,Z
			CLRF	temp		;
; convert digits of the number to chars
			MOVLW	'0'
			ADDWF	temp,w
			GOTO	ConvertDialDigitToCharRet
ConvertDialDigitToCharOkB:
			MOVLW	'*'
			GOTO	ConvertDialDigitToCharRet
ConvertDialDigitToCharOkC:
			MOVLW	'#'
			GOTO	ConvertDialDigitToCharRet
ConvertDialDigitToCharErr:
			BSF	STATUS,Z
			RETLW	0x00		; return 0x00
ConvertDialDigitToCharRet:
			BCF	STATUS,Z
			RETURN

;--------------------------------------------------------------------
; out: Zero flag is set if no DTMF tone detected
; Timing: 7
CheckDTMF_Presense:
			BSF	STATUS,Z
			BTFSC	PORTB,_DTMF_EST
			BCF	STATUS,Z
			RETURN
;--------------------------------------------------------------------
; out: zero flag is set if DTMF tone detected (for minimum required duration)
_DTMF_MinimumTimeout	EQU	D'2000'*D'7'/D'11'
CheckDTMF_PresenseL:
			MOVLW	HIGH	_DTMF_MinimumTimeout
			MOVWF	DropoutTimeH
			MOVLW	LOW	_DTMF_MinimumTimeout
			MOVWF	DropoutTimeL
CheckDTMF_Presense01:
			CLRWDT
			BTFSS	PORTB,_DTMF_EST
			GOTO	CheckDTMF_PresenseRetNone

			DECF	DropoutTimeL,f
			INCF	DropoutTimeL,w
			BTFSC	STATUS,Z
			DECF	DropoutTimeH,f
; check for 0xFFFF
			INCF	DropoutTimeL,w
			BTFSS	STATUS,Z
			GOTO	CheckDTMF_Presense01
			INCF	DropoutTimeH,w
			BTFSS	STATUS,Z
			GOTO	CheckDTMF_Presense01
; timeout
CheckDTMF_PresenseRetOk:
			BSF	STATUS,Z
			RETLW	0x00	; success
CheckDTMF_PresenseRetNone:
			BCF	STATUS,Z
			RETLW	0xFF	; not detected

;--------------------------------------------------------------------
; out: W=gigit ('1'=0x01,.. '9'=0x09,'0'=0x0A,'*'=0x0B, '#'=0x0C)
; wait until any key pressed
GetDTMF_w:
			CLRWDT
			BTFSS	PORTB,_DTMF_EST
			GOTO	GetDTMF_w		; nothing detected - wait
; current digit detected - remember it
; tone detected
			BCF	LATB,_DTMF_ACK

			MOVLW	0x04
			MOVWF	TempCount	; counter for 4 bits
			CLRF	CurrentDigit
			GOTO	GetDTMF_w00a
GetDTMF_w00:
			BCF	STATUS,C
			RRCF	CurrentDigit,f
GetDTMF_w00a:
			BSF	LATB,_DTMF_ACK
			BTFSC	PORTA,_DTMF_SD
			BSF	CurrentDigit,7
			BCF	LATB,_DTMF_ACK
			DECFSZ	TempCount,f
			GOTO	GetDTMF_w00
			SWAPF	CurrentDigit,f
; now we've got DTMF digit in CurrentDigit

; wait till current digit finished
; Loss of _StD should not be less than 40ms for proper interdigits interval
_DTMF_DropoutTimeout	EQU	D'3636'*2*D'7'/D'11'
GetDTMF_w01a:
			MOVLW	HIGH	_DTMF_DropoutTimeout
			MOVWF	DropoutTimeH
			MOVLW	LOW	_DTMF_DropoutTimeout
			MOVWF	DropoutTimeL
GetDTMF_w01:
			CLRWDT
			BTFSC	PORTB,_DTMF_EST
			GOTO	GetDTMF_w01a

			DECF	DropoutTimeL,f
			INCF	DropoutTimeL,w
			BTFSC	STATUS,Z
			DECF	DropoutTimeH,f
; check for 0xFFFF
			INCF	DropoutTimeL,w
			BTFSS	STATUS,Z
			GOTO	GetDTMF_w01
			INCF	DropoutTimeH,w
			BTFSS	STATUS,Z
			GOTO	GetDTMF_w01
; timeout
GetDTMF_w02:
; got required interval
			MOVF	CurrentDigit,w
; prepare for the next digit
; return current
			BCF	STATUS,Z
			RETURN

;--------------------------------------------------------------------
; forces high voltage (turns off current sensors)
RingEnable:
			BSF	LATC,_RingEnable
			RETURN
;--------------------------------------------------------------------
RingDisable:
			BCF	LATC,_RingEnable
			RETURN

;--------------------------------------------------------------------
RingVoltageEnable:
			BSF	LATA,_RingVoltageEnable
			RETURN
;--------------------------------------------------------------------
RingVoltageDisable:
			BCF	LATA,_RingVoltageEnable
			RETURN
;--------------------------------------------------------------------
; used by RingTest
LineCheck:
			RCALL	GetLineState
			BTFSC	STATUS,Z
			INCF	OH_DetCounter,f
			RETURN
;--------------------------------------------------------------------
RingTest:
		CALL	ME_LEDoff
			CALL	DetectTerminalActivityInit
RingTestLoop:
			CALL	RingEnable
			MOVLW	D'25'
			MOVWF	RingsCounter
			CLRF	OH_DetCounter
; Ring during 1sec (25 periods)
RingTestGen:
			CALL	BridgeConnectPlus
		CALL	ActLEDon
			CALL	Delay20ms
		RCALL	LineCheck
			CALL	BridgeDisconnect
			CALL	BridgeConnectMinus
		CALL	ActLEDoff
			CALL	Delay20ms
		RCALL	LineCheck
			CALL	BridgeDisconnect

			CALL	DetectTerminalActivity
			BTFSC	STATUS,Z
			BRA	RingTestExit
		MOVLW	D'2'
		SUBWF	OH_DetCounter,w
		BTFSC	STATUS,C
		BRA	RingTestExit
			DECFSZ	RingsCounter,f
			BRA	RingTestGen

			CALL	BridgeConnectPlus
			CALL	RingDisable
; Pause during 4sec (100 periods)
			CLRF	OH_DetCounter

			MOVLW	D'100'
			MOVWF	RingsCounter
RingTestWait:
			CALL	Delay20ms
		RCALL	LineCheck
			CALL	DetectTerminalActivity
			BTFSC	STATUS,Z
			BRA	RingTestExit
; $$$ check line state here
			CALL	Delay20ms
		RCALL	LineCheck
			CALL	DetectTerminalActivity
			BTFSC	STATUS,Z
			BRA	RingTestExit
		MOVLW	D'10'
		SUBWF	OH_DetCounter,w
		BTFSC	STATUS,C
		BRA	RingTestExit

			DECFSZ	RingsCounter,f
			BRA	RingTestWait

			BRA	RingTestLoop
RingTestExit:
			CALL	RingDisable
			RETURN
;--------------------------------------------------------------------
Delay20ms:
			CALL	Delay5ms
			CALL	Delay5ms
			CALL	Delay5ms
			GOTO	Delay5ms
			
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
;	CALL	UserLEDon

IntHandle01:
; check if we have RX interrupts enabled
			BTFSC	PIE1,RCIE
			GOTO	RX_IntHandle
IntHandle01C:
;IntHandle02:
;			GOTO	TX_IntHandle
;IntHandle02C:
;	CALL	UserLEDoff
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
PowerOnInit:
				MOVLB	0x00
				CLRF	INTCON
; reset control register
				BCF	RCON,IPEN	; Disable priority levels on interrupts (16CXXX Compatibility mode)

#if 0
; right justified result
; ADFM=1
; AN0 - analogue input, AN3=Vref+, AN2=Vref-, others are digital i/o
; PCFG3=1,PCFG2=1,PCFG1=1,PCFG0=1
				MOVLW	(1<<ADFM)|(1<<PCFG3)|(1<<PCFG2)|(1<<PCFG1)|(1<<PCFG0)
				MOVWF	ADCON1
#endif
#if 1
; all ports are digital
; PCFG3=0,PCFG2=1,PCFG1=1,PCFG0=x
				MOVLW	(1<<PCFG2)|(1<<PCFG1)
				MOVWF	ADCON1
#endif

; initialize PORTA
				CLRF	LATA
				MOVLW	_Init_A
				MOVWF	TRISA
; initialize PORTB
				CLRF	LATB
				MOVLW	_Init_B
				MOVWF	TRISB
; disable PWM1
				CLRF	CCP1CON
; initialize PORTC
				MOVLW	(1<<_FBUS_TX)|(1<<_FBUS_RX)
				MOVWF	LATC
				MOVLW	_Init_C
				MOVWF	TRISC

				RETURN
;--------------------------------------------------------------------
;#include		"ser_hw02.asm"
;--------------------------------------------------------------------
; Communication routines
#define HW_BAUD_RATE	D'115200'

; calculate SPBRG value = ((CLOCK/HW_BAUD_RATE)/16)-1
; considering BRGH=1

; 7372800/19200/16-1=23
; 7372800/115200/16-1=3
#define SPBRG_VALUE	D'3'

;--------------------------------------------------------------------
InitHW_SerialTX_RX:
; initialize SPBRG
		BSF	TXSTA,BRGH
		MOVLW	SPBRG_VALUE
		MOVWF	SPBRG
; enable async. serial port:
; RC7 as RX and RC6 as TX
		BCF	TXSTA,SYNC	; async. mode
		BCF	TRISC,6		; TRISCC6 must be cleared
		BSF	TRISC,7		; TRISC7 must be set
; disable address detection
		BCF	RCSTA,ADDEN
		BCF	RCSTA,RX9	; select 8-bit reception
; select 8-bit reception
		BCF	RCSTA,RX9
; set serial port enable bit (configures port bits as serial RX/TX)
		BSF	RCSTA,SPEN	

; if interrupts used
; set RCIE
#if HW_RX_INTERRUPT
; hardware interrupts
		BSF	PIE1,RCIE
		BSF	INTCON,PEIE
; set high priority
;		BSF	IPR1,RCIP
#else
		BCF	PIE1,RCIE
		BCF	INTCON,PEIE
#endif

; enable reception (Continuous Receive Enable bit)
		BSF	RCSTA,CREN	;

; init variables
		MOVLW	HIGH	TX_DataBuffer
		MOVWF	TX_DataPointerH
		MOVLW	LOW	TX_DataBuffer
		MOVWF	TX_DataPointerL
;
		CLRF	TX_ByteCounterH
		CLRF	TX_ByteCounterL

; init variables
		MOVLW	HIGH	RX_DataBuffer
		MOVWF	RX_DataPointerH
		MOVLW	LOW	RX_DataBuffer
		MOVWF	RX_DataPointerL
;
		CLRF	RX_ByteCounterH
		CLRF	RX_ByteCounterL
		BCF	Flag,_ME_RX_Performance

; if interrupts used
; set TXIE
#if HW_TX_INTERRUPT
; hardware interrupts
		BSF	PIE1,TXIE
		BSF	INTCON,PEIE
; set high priority
		BSF	IPR1,TXIP
#else
		BCF	PIE1,TXIE
#endif
; enable transmission
; set TXEN
		BSF	TXSTA,TXEN
		RETURN
;--------------------------------------------------------------------
DisableHW_RX_TX:
; clear serial port enable bit (configures port bits as serial RX/TX)
;		BCF	RCSTA,SPEN	

		BCF	INTCON,PEIE
#if HW_RX_INTERRUPT
; hardware interrupts
		BCF	PIE1,RCIE
; clear	PIR1,RCIF	; 1 = The USART receive buffer, RCREG, is full (cleared when RCREG is read)
		MOVF	RCREG,w
#endif
#if HW_TX_INTERRUPT
; hardware interrupts
		BCF	PIE1,TXIE
#endif
			RETURN
;--------------------------------------------------------------------
; used memory: ReceivedByte
; mod: Flag
; calls PutByteToRX_Queue if needed
RX_IntHandle:
#if HW_RX_INTERRUPT
; check if we have received something
		BTFSS	PIR1,RCIF	; 1 = The USART receive buffer, RCREG, is full (cleared when RCREG is read)
		BRA	iRX_DataNotReceived
; data received
		MOVF	RCSTA,w
		MOVWF	RX_ErrorCode
	MOVF	RCREG,w
		MOVWF	ReceivedByte
; check for errors and clear them
	BCF	Flag,_RX_Error
		MOVLW	(1<<FERR)|(1<<OERR)
		ANDWF	RX_ErrorCode,w
		BTFSS	STATUS,Z
		BCF	RCSTA,CREN
		BTFSS	STATUS,Z
		BSF	RCSTA,CREN
	BTFSS	STATUS,Z
	BSF	Flag,_RX_Error
; get received byte anyway
			MOVF	ReceivedByte,w
			RCALL	iPutByteToRX_Queue
			BZ	iRX_Overflow
		BTFSC	Flag,_RX_Error
		BRA	iRX_TX_Error
iRX_DataNotReceived:
; reset flag
		BCF	Flag,_ME_RX_Performance,ACCESS
			BSF	STATUS,Z
			MOVLW	0x00
			GOTO	IntHandle01C
iRX_Overflow:
		CLRF	INTCON
		MOVLW	_iRX_QueueOverflow
		GOTO	CriticalErrorReboot		;
			BRA	iRX_TX_Error
#endif
iRX_TX_Error:
			BCF	STATUS,Z
			MOVLW	0xFF
			GOTO	IntHandle01C
;--------------------------------------------------------------------
; sends/receives data
; should be called often enough if HW_RX_INTERRUPT not used
; out: zero flag is cleared if RX/TX buffer overflow (or error condition)
RX_TX:
#if 1
; send using no interrupts
; check if we have something to send
			CALL	TX_QueueStatus
			BZ	RX_TX_NothingToSend	; empty queue
; send current byte from TX_Queue if we can
			CALL	HW_SerialCheckTX_Status
			BNZ	RX_TX_01	; previous data in TXREG still not sent
; data sent
			CALL	GetByteFromTX_Queue
			BZ	RX_TX_00		; 
; empty queue
; should never happen
		MOVLW	_RX_TX_ShouldNeverHappenError
		GOTO	CriticalErrorReboot		;	CriticalErrorNQT
;			BRA	RX_TX_Error
RX_TX_00:
;		CALL	HW_SerialSendByte
;		MOVLW	_Trap01
;		GOTO	CriticalErrorReboot		;	CriticalErrorNQT
			MOVWF	TXREG
;			BRA	RX_TX_01
RX_TX_01:
RX_TX_NothingToSend:
#endif

#if !HW_RX_INTERRUPT
; software communication routine (no interrupts used)
; check if we have received something
		BTFSS	PIR1,RCIF	; 1 = The USART receive buffer, RCREG, is full (cleared when RCREG is read)
		BRA	RX_DataNotReceived
; data received
; check for possible data loss (insufficient software design)
		BTFSS	Flag,_ME_RX_Performance
		BRA	RX_TX_01ss
		MOVLW	_ME_RX_PossibleDataLoss
		CALL	CriticalError
RX_TX_01ss:
		BSF	Flag,_ME_RX_Performance

		MOVF	RCSTA,w
		MOVWF	RX_ErrorCode
;		CALL	HW_SerialReceiveByte
	MOVF	RCREG,w
		MOVWF	ReceivedByte
; check for errors and clear them
	BCF	Flag,_RX_Error
		MOVLW	(1<<FERR)|(1<<OERR)
		ANDWF	RX_ErrorCode,w
		BTFSS	STATUS,Z
		BCF	RCSTA,CREN
		BTFSS	STATUS,Z
		BSF	RCSTA,CREN
	BTFSS	STATUS,Z
	BSF	Flag,_RX_Error
; get received byte anyway
			MOVF	ReceivedByte,w
			RCALL	PutByteToRX_Queue	;
			BZ	RX_TX_Err01
		BTFSC	Flag,_RX_Error
		BRA	RX_TX_Error
RX_DataNotReceived:
; reset flag
		BCF	Flag,_ME_RX_Performance
#else
; nothing is done here - ISR is used for RX
#endif
; result is OK
			BSF	STATUS,Z
			RETLW	0x00
RX_TX_Error:
			BCF	STATUS,Z
			RETLW	0xFF

;--------------------------------------------------------------------
; in: W: byte to send
HW_SerialSendByte:
; load data to the TXREG to start transmission
			MOVWF	TXREG
			RETURN
#if 1
; for testing
;--------------------------------------------------------------------
; send data (waits until send operation finishes)
; in: data to send
HW_SerialSendByteW:
			MOVWF	KeepW_Send
			RCALL	HW_SerialSendByte
HW_SerialSendByteW_01:
			RCALL	HW_SerialCheckTX_Status
			BNZ	HW_SerialSendByteW_01
; data sent
			MOVF	KeepW_Send,w
			RETURN
#endif
;--------------------------------------------------------------------
; out: zero flag is set if data sent
HW_SerialCheckTX_Status:
; check if TX register is empty (data sent)
			BSF	STATUS,Z
; check Transmit Shift Register Status Bit (1 is TSR empty)
;			BTFSS	TXSTA,TRMT

			BTFSS	PIR1,TXIF	; 1 = The USART transmit buffer, TXREG, is empty (cleared when TXREG is written)
			BCF	STATUS,Z
			RETURN
#if 0
;--------------------------------------------------------------------
; out: zero flag is set if data can be sent (TSR is empty)
; out: W: {0,1}
HW_SerialCheckTSR_Status:
; check if TX register is empty (data sent)
			ANDLW	0x00
; check Transmit Shift Register Status Bit (1 is TSR empty)
			BTFSS	TXSTA,TRMT
			ADDLW	0x01
			RETURN
#endif
;--------------------------------------------------------------------
; should be called when data available (call HW_SerialCheckRX_Status)
; out: W: serial data
HW_SerialReceiveByte:
; read USART receive buffer
			MOVF	RCREG,w
			RETURN

;--------------------------------------------------------------------
; out: zero flag is set if queue is empty
TX_QueueStatus:
			MOVF	TX_ByteCounterH,w
			IORWF	TX_ByteCounterL,w
			RETURN

;--------------------------------------------------------------------
; in: W: data
; out: zero flag is cleared if error (queue overflow)
; mod: FSR2, temp
PutByteToTX_Queue:
; keep WREG
			MOVFF	WREG,QTX_KeepWREG
; check integrity
			RCALL	ChkTX_DataPointersIntegrity
; check if TX queue is full (Counter>=Length)
			MOVLW	HIGH	_TX_DataBufferLength
			SUBWF	TX_ByteCounterH,w
			BNZ	PutByteToTX_Queue01
			MOVLW	LOW	_TX_DataBufferLength
			SUBWF	TX_ByteCounterL,w
			BC	PutByteToTX_QueueFullErr		; queue is full
PutByteToTX_Queue01:

; we have free space in buffer
; calculate address of "last free" location
			MOVF	TX_DataPointerL,w
			ADDWF	TX_ByteCounterL,w
			MOVWF	FSR2L
			MOVF	TX_DataPointerH,w
			ADDWFC	TX_ByteCounterH,w
			MOVWF	FSR2H
; check if location exceeds right border then count from the beginning
			MOVF	FSR2H,w
			SUBLW	HIGH	TX_DataBufferEnd
			BNZ	PutByteToTX_Queue01a
			MOVF	FSR2L,w
			SUBLW	LOW	TX_DataBufferEnd
PutByteToTX_Queue01a:
			BC	PutByteToTX_Queue02	; no correction needed
; select desired position from the beginning
#if 1
			MOVLW	LOW	_TX_DataBufferLength
			SUBWF	FSR2L,f
			MOVLW	HIGH	_TX_DataBufferLength
			SUBWFB	FSR2H,f
#else
			MOVLW	HIGH	TX_DataBuffer
			MOVWF	FSR2H
			MOVLW	LOW	TX_DataBuffer
			MOVWF	FSR2L
#endif
PutByteToTX_Queue02:
; place data there
			MOVFF	QTX_KeepWREG,INDF2
; increment counter
			INCF	TX_ByteCounterL,f
			BTFSC	STATUS,Z
			INCF	TX_ByteCounterH,f
#if 0
; range check - looks like it is not needed
#endif
			BSF	STATUS,Z	; OK
			BRA	PutByteToTX_QueueRestW
PutByteToTX_QueueFullErr:
#if 1
; remove this later
		MOVLW	_TX_QueueOverflowError
		CALL	CriticalErrorReboot
#endif
; queue overflow error
			BCF	STATUS,Z
PutByteToTX_QueueRestW:
			MOVFF	QTX_KeepWREG,WREG
			RETURN
;--------------------------------------------------------------------
; out: Zero flag is set if error
ChkTX_DataPointersIntegrity:
; DataPointer should be within specified range from beginning to end address
			MOVLW	HIGH	TX_DataBuffer
			SUBWF	TX_DataPointerH,w
			BNZ	ChkTX_DataPointerValidity01
			MOVLW	LOW	TX_DataBuffer
			SUBWF	TX_DataPointerL,w
ChkTX_DataPointerValidity01:
			BNC	ChkTX_DataPointerValidityErr
;
			MOVF	TX_DataPointerH,w
			SUBLW	HIGH	TX_DataBufferEnd
			BNZ	ChkTX_DataPointerValidity02
			MOVF	TX_DataPointerL,w
			SUBLW	LOW	TX_DataBufferEnd
ChkTX_DataPointerValidity02:
			BNC	ChkTX_DataPointerValidityErr
; verify DataCounter
			MOVF	TX_ByteCounterH,w
			SUBLW	HIGH	_TX_DataBufferLength
			BNZ	ChkTX_DataPointerValidity03
			MOVF	TX_ByteCounterL,w
			SUBLW	LOW	_TX_DataBufferLength
ChkTX_DataPointerValidity03:
			BNC	ChkTX_DataPointerValidityErr
; verified OK
			BCF	STATUS,Z
			RETLW	0xFF
ChkTX_DataPointerValidityErr:
; Unexpected condition
		MOVLW	_TX_PTR_IntegrityError
		GOTO	CriticalErrorReboot
			BSF	STATUS,Z
			RETLW	0x00
;--------------------------------------------------------------------
; out: W: data
; out: zero flag is cleared if error (empty queue)
; mod: FSR2, TX_Temp
GetByteFromTX_Queue:
; check integrity
			RCALL	ChkTX_DataPointersIntegrity
; check if have something in the TX queue
			CALL	TX_QueueStatus
			BNZ	GetByteFromTX_Queue01
; error (empty queue)
;GetByteFromTX_QueueEmptyError:
			MOVLW	0x00
			BCF	STATUS,Z
			BRA	GetByteFromTX_QueueRet
GetByteFromTX_Queue01:

; get byte from current pointer and move pointer to the next location
			MOVFF	TX_DataPointerL,FSR2L
			MOVFF	TX_DataPointerH,FSR2H
			MOVFF	POSTINC2,TX_Temp
; check if location exceeds right border then count from the beginning
			MOVF	FSR2H,w
			SUBLW	HIGH	TX_DataBufferEnd
			BNZ	GetByteFromTX_Queue01a
			MOVF	FSR2L,w
			SUBLW	LOW	TX_DataBufferEnd
GetByteFromTX_Queue01a:
		BC	GetByteFromTX_Queue02	; no correction needed
; select desired position from the beginning
			MOVLW	HIGH	TX_DataBuffer
			MOVWF	FSR2H
			MOVLW	LOW	TX_DataBuffer
			MOVWF	FSR2L
GetByteFromTX_Queue02:
; update pointer
			MOVFF	FSR2L,TX_DataPointerL
			MOVFF	FSR2H,TX_DataPointerH
; decrement counter
			DECF	TX_ByteCounterL,f
			INFSNZ	TX_ByteCounterL,w
			DECF	TX_ByteCounterH,f
; get current char from the queue
			MOVFF	TX_Temp,WREG
			BSF	STATUS,Z
GetByteFromTX_QueueRet:
			RETURN

;--------------------------------------------------------------------
; out: zero flag is set if queue is empty
RX_QueueStatus:
			MOVF	RX_ByteCounterH,w
			IORWF	RX_ByteCounterL,w
			RETURN
;--------------------------------------------------------------------
; called from ISR
; in: W: data
; out: zero flag is set if error (queue overflow)
iPutByteToRX_Queue:
; keep WREG
			MOVFF	WREG,RXQ_Temp
; check integrity
			RCALL	ChkRX_DataPointersIntegrity
; check if RX queue is full (Counter==Length)
			MOVLW	HIGH	_RX_DataBufferLength
			SUBWF	RX_ByteCounterH,w
			BNZ	iPutByteToRX_Queue01
			MOVLW	LOW	_RX_DataBufferLength
			SUBWF	RX_ByteCounterL,w
			BZ	iPutByteToRX_QueueFullErr		; queue is full
iPutByteToRX_Queue01:
; we have free space in buffer
; calculate address of "last free" location
			MOVF	RX_DataPointerL,w
			ADDWF	RX_ByteCounterL,w
			MOVWF	FSR2L
			MOVF	RX_DataPointerH,w
			ADDWFC	RX_ByteCounterH,w
			MOVWF	FSR2H
; check if location exceeds right border then count from the beginning
			MOVF	FSR2H,w
			SUBLW	HIGH	RX_DataBufferEnd
			BNZ	iPutByteToRX_Queue01a
			MOVF	FSR2L,w
			SUBLW	LOW	RX_DataBufferEnd
iPutByteToRX_Queue01a:
			BC	iPutByteToRX_Queue02	; no correction needed
; select desired position from the beginning
			MOVLW	LOW	_RX_DataBufferLength
			SUBWF	FSR2L,f
			MOVLW	HIGH	_RX_DataBufferLength
			SUBWFB	FSR2H,f
iPutByteToRX_Queue02:
; place data there
			MOVFF	RXQ_Temp,INDF2
; increment counter
			INCF	RX_ByteCounterL,f
			BTFSC	STATUS,Z
			INCF	RX_ByteCounterH,f
; Result is OK
			BCF	STATUS,Z
			BRA	iPutByteToRX_QueueRestW
iPutByteToRX_QueueFullErr:
#if 1
; remove this later
	MOVLW	_RX_QueueOverflowError
	CALL	CriticalErrorReboot
#endif
; Queue overflow
			BSF	STATUS,Z
; Restore W
iPutByteToRX_QueueRestW:
			MOVFF	RXQ_Temp,WREG
			RETURN
#if 0
;--------------------------------------------------------------------
; in: W: data
; out: zero flag is set if error (queue overflow)
PutByteToRX_Queue:
; keep WREG
			MOVFF	WREG,RXQ_Temp
; check integrity
			RCALL	ChkRX_DataPointersIntegrity
; check if RX queue is full (Counter==Length)
			MOVLW	HIGH	_RX_DataBufferLength
			SUBWF	RX_ByteCounterH,w
			BNZ	PutByteToRX_Queue01
			MOVLW	LOW	_RX_DataBufferLength
			SUBWF	RX_ByteCounterL,w
			BZ	PutByteToRX_QueueFullErr		; queue is full
PutByteToRX_Queue01:

; we have free space in buffer
; calculate address of "last free" location
			MOVF	RX_DataPointerL,w
			ADDWF	RX_ByteCounterL,w
			MOVWF	FSR2L
			MOVF	RX_DataPointerH,w
			ADDWFC	RX_ByteCounterH,w
			MOVWF	FSR2H
; check if location exceeds right border then count from the beginning
			MOVF	FSR2H,w
			SUBLW	HIGH	RX_DataBufferEnd
			BNZ	PutByteToRX_Queue01a
			MOVF	FSR2L,w
			SUBLW	LOW	RX_DataBufferEnd
PutByteToRX_Queue01a:
			BC	PutByteToRX_Queue02	; no correction needed
; select desired position from the beginning
			MOVLW	LOW	_RX_DataBufferLength
			SUBWF	FSR2L,f
			MOVLW	HIGH	_RX_DataBufferLength
			SUBWFB	FSR2H,f
PutByteToRX_Queue02:
; place data there
			MOVFF	RXQ_Temp,INDF2
; increment counter
			INCF	RX_ByteCounterL,f
			BTFSC	STATUS,Z
			INCF	RX_ByteCounterH,f
; Result is OK
			BCF	STATUS,Z
			BRA	PutByteToRX_QueueRestW
PutByteToRX_QueueFullErr:
#if 1
; remove this later
	MOVLW	_RX_QueueOverflowError
	CALL	CriticalErrorReboot
#endif
; Queue overflow
			BSF	STATUS,Z
; Restore W
PutByteToRX_QueueRestW:
			MOVFF	RXQ_Temp,WREG
			RETURN
#endif
;--------------------------------------------------------------------
; out: Zero flag is set if error
; tested ok
ChkRX_DataPointersIntegrity:
; DataPointer should be within specified range from beginning to end address
		MOVLW	HIGH	RX_DataBuffer
		SUBWF	RX_DataPointerH,w
		BNZ	ChkRX_DataPointerValidity01
		MOVLW	LOW	RX_DataBuffer
		SUBWF	RX_DataPointerL,w
ChkRX_DataPointerValidity01:
		BNC	ChkRX_DataPointerValidityErr
;
		MOVF	RX_DataPointerH,w
		SUBLW	HIGH	RX_DataBufferEnd
		BNZ	ChkRX_DataPointerValidity02
		MOVF	RX_DataPointerL,w
		SUBLW	LOW	RX_DataBufferEnd
ChkRX_DataPointerValidity02:
		BNC	ChkRX_DataPointerValidityErr
; verify DataCounter
		MOVF	RX_ByteCounterH,w
		SUBLW	HIGH	_RX_DataBufferLength
		BNZ	ChkRX_DataPointerValidity03
		MOVF	RX_ByteCounterL,w
		SUBLW	LOW	_RX_DataBufferLength
ChkRX_DataPointerValidity03:
		BNC	ChkRX_DataPointerValidityErr
; verified OK
		BCF	STATUS,Z
		RETLW	0xFF
ChkRX_DataPointerValidityErr:
	MOVLW	_RX_PTR_IntegrityError
	GOTO	CriticalErrorReboot
;		BSF	STATUS,Z
;		RETLW	0x00
;--------------------------------------------------------------------
; out: W: data
; in/out: RX_DataPointerH, RX_DataPointerL, RX_ByteCounterH, RX_ByteCounterL
; out: zero flag is set if error (empty queue)
; mod: FSR
GetByteFromRX_Queue:
; check integrity
		RCALL	ChkRX_DataPointersIntegrity
; check if have something in the RX queue
		CALL	RX_QueueStatus
		BNZ	GetByteFromRX_Queue01
; error (empty queue)
;GetByteFromRX_QueueEmptyError:
		MOVLW	0x00
		BSF	STATUS,Z
		BRA	GetByteFromRX_QueueRet
GetByteFromRX_Queue01:

; get byte from current pointer and move pointer to the next location
		MOVF	RX_DataPointerL,w
		MOVWF	FSR2L
		MOVF	RX_DataPointerH,w
		MOVWF	FSR2H
		MOVF	POSTINC2,W
		MOVWF	temp
; check if location exceeds right border then count from the beginning
		MOVF	FSR2H,w
		SUBLW	HIGH	RX_DataBufferEnd
		BNZ	GetByteFromRX_Queue01a
		MOVF	FSR2L,w
		SUBLW	LOW	RX_DataBufferEnd
GetByteFromRX_Queue01a:
		BC	GetByteFromRX_Queue02	; no correction needed
; select desired position from the beginning
		MOVLW	HIGH	RX_DataBuffer
		MOVWF	FSR2H
		MOVLW	LOW	RX_DataBuffer
		MOVWF	FSR2L
GetByteFromRX_Queue02:
; update pointer
		MOVF	FSR2H,w
		MOVWF	RX_DataPointerH
		MOVF	FSR2L,w
		MOVWF	RX_DataPointerL
; decrement counter
		DECF	RX_ByteCounterL,f
		INFSNZ	RX_ByteCounterL,w
		DECF	RX_ByteCounterH,f
; get current char
		MOVF	temp,w
		BCF	STATUS,Z
GetByteFromRX_QueueRet:
		RETURN
;--------------------------------------------------------------------
; end of ser_hw02.asm

;--------------------------------------------------------------------
IntHandleLow:
			MOVLW	_UnexpectedInt0x18
			GOTO	CriticalErrorReboot

;--------------------------------------------------------------------
; High priority interrupt routine
; The high priority interrupt code is placed here to avoid conflicting with
; the low priority interrupt vector.

HighInt:

;	*** high priority interrupt code goes here ***

		RESET	;		GOTO	Start
;		RETFIE	FAST

;--------------------------------------------------------------------
; Checks line voltage (status)
; Z flag is set if low line voltage (when PBX connects to the line)
; Timing: 7 commands (including CALL)
GetLineState:
			BSF	STATUS,Z	; LOW voltage
			BTFSS	PORTB,_OH_DET
			BCF	STATUS,Z	; HIGH voltage
			RETURN

;--------------------------------------------------------------------
ProcessUserLED_Init:
;UpdateUSER_LED_Init:
			MOVLW	_USER_LED_Off
			MOVWF	USER_LED_State
			RCALL	SetUSER_LED_OnTimeout
			RCALL	ClearUSER_LED_ElapsedTime
			RETURN
;--------------------------------------------------------------------
ProcessUserLED:
;UpdateUSER_LED:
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
			BTG	LATC,_ActLED

			BTFSC	LATC,_ActLED
			CALL	SetUSER_LED_OnTimeout
			BTFSS	LATC,_ActLED
			CALL	SetUSER_LED_OffTimeout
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
_UserLED_Unit100ms	EQU	0x03E8
USER_LED_ON_Table:
; 0
			DB	0x01,0x00
			DB	0x00,0x00
; 1
			DW	D'1'*_UserLED_Unit100ms
			DB	0x00,0x00
; 2
			DW	D'5'*_UserLED_Unit100ms
			DB	0x00,0x00
; 3
			DW	D'30'*_UserLED_Unit100ms
			DB	0x00,0x00
; 4
			DW	D'10'*_UserLED_Unit100ms
			DB	0x00,0x00
; 5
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
			DW	D'5'*_UserLED_Unit100ms
			DB	0x00,0x00
; 3
			DW	D'30'*_UserLED_Unit100ms
			DB	0x00,0x00
; 4
			DW	D'10'*_UserLED_Unit100ms
			DB	0x00,0x00
; 5
			DW	D'1'*_UserLED_Unit100ms
			DB	0x00,0x00

;--------------------------------------------------------------------
ParseME_ResponseInit:
			MOVLW	_PMR_ParsePrefix
			MOVWF	PMR_State
			CLRF	PMR_CharOffset

			CLRF	PMR_FBUS_ChecksumH_C
			CLRF	PMR_FBUS_ChecksumL_C
			CLRF	PMR_Flag
			RETURN
;--------------------------------------------------------------------
; in: current char from RX buffer
; out: ME_Data
; out: PMR_DataLength
; out: zero flag is clear if OK (procedure initialized after that)
ParseME_Response:
; keep char
			MOVWF	PMR_TempChar
			CALL	PMR_UpdateChecksum
			RCALL	ParseME_ResponseBr
; verify result
			MOVLW	_PMR_Finished
			SUBWF	PMR_State,w
			BZ	ParseME_Response01
ParseME_ResponseNA:
; restore char
			MOVF	PMR_TempChar,w
; failure
			BSF	STATUS,Z
			RETURN
ParseME_Response01:
; verify results
;ParseME_ResponseOk:
			CALL	ParseME_ResponseInit
			MOVF	PMR_TempChar,w
; success
			BCF	STATUS,Z
			RETURN
;--------------------------------------------------------------------
ParseME_ResponseBr:
			MOVLW	_NumberOfPMR_ProcessStates
			SUBWF	PMR_State,w			; W:=State-nn
			BC	PMR_BranchError		; C=0 if (-)
			MOVF	PMR_State,w
#if _NEXT_CMD_REL==2
			ADDWF	PMR_State,w
#else
	ERROR
#endif
			MOVWF	PMR_Offset

			MOVLW	LOW PMR_Branch_Table	;
			ADDWF	PMR_Offset,f		;
			MOVLW	HIGH PMR_Branch_Table
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	PMR_Offset,w		
			MOVWF	PCL			; load computed offset in PCL
PMR_Branch_Table:
_PMR_ParsePrefix	EQU	($-PMR_Branch_Table)/_NEXT_CMD_REL
			BRA	PMR_ParsePrefix
_PMR_ParseCmdType	EQU	($-PMR_Branch_Table)/_NEXT_CMD_REL
			BRA	PMR_ParseCmdType
_PMR_ParseZero		EQU	($-PMR_Branch_Table)/_NEXT_CMD_REL
			BRA	PMR_ParseZero
_PMR_ParseLength	EQU	($-PMR_Branch_Table)/_NEXT_CMD_REL
			BRA	PMR_ParseLength
_PMR_ReadDataPacket	EQU	($-PMR_Branch_Table)/_NEXT_CMD_REL
			BRA	PMR_ReadDataPacket
_PMR_ReadPacketNumber	EQU	($-PMR_Branch_Table)/_NEXT_CMD_REL
			BRA	PMR_ReadPacketNumber
_PMR_ReadPaddingByte	EQU	($-PMR_Branch_Table)/_NEXT_CMD_REL
			BRA	PMR_ReadPaddingByte
_PMR_ReadChecksumH	EQU	($-PMR_Branch_Table)/_NEXT_CMD_REL
			BRA	PMR_ReadChecksumH
_PMR_ReadChecksumL	EQU	($-PMR_Branch_Table)/_NEXT_CMD_REL
			BRA	PMR_ReadChecksumL
_PMR_FinishedErr	EQU	($-PMR_Branch_Table)/_NEXT_CMD_REL
			BRA	PMR_FinishedErr
_PMR_Finished		EQU	($-PMR_Branch_Table)/_NEXT_CMD_REL
			BRA	PMR_Finished
PMR_BranchTableEnd	EQU	$
_NumberOfPMR_ProcessStates	EQU	(PMR_BranchTableEnd-PMR_Branch_Table)/_NEXT_CMD_REL
PMR_BranchError:		
; System error
			MOVLW	_PMR_BranchError	; error code
			GOTO	CriticalErrorReboot

;--------------------------------------------------------------------
; out: zero flag is set if OK
; send byte and updates checksum
PMR_UpdateChecksum:
; update checksum
			BTFSS	PMR_Flag,_LowOrHigh
			XORWF	PMR_FBUS_ChecksumH_C,f
			BTFSC	PMR_Flag,_LowOrHigh
			XORWF	PMR_FBUS_ChecksumL_C,f

			BTG	PMR_Flag,_LowOrHigh
			RETURN
;--------------------------------------------------------------------
PMR_ParsePrefix:
; verify current char
			RCALL	GetPMR_Char
			BNZ	PMR_ParsePrefixFinOk	; finished OK
; compare current
			SUBWF	PMR_TempChar,w
			BNZ	PMR_ParsePrefixFinErr
; current char verified OK, prepare to verify next one
PMR_ParsePrefixFinOk0:
			INCF	PMR_CharOffset,f
			BRA	PMR_ParsePrefixRet
PMR_ParsePrefixFinErr:
; try to verify as the first
			CLRF	PMR_CharOffset
			RCALL	GetPMR_Char
			SUBWF	PMR_TempChar,w
			BZ	PMR_ParsePrefixFinOk0
			BRA	PMR_ParsePrefixRet
PMR_ParsePrefixFinOk:
			CLRF	PMR_CmdType
			MOVLW	_PMR_ParseCmdType
			MOVWF	PMR_State
;			BRA	PMR_ParsePrefixRet
PMR_ParsePrefixRet:
			RETURN
;--------------------------------------------------------------------
; in: PMR_CharOffset
; out: W: expected char (depending on PMR_CharOffset)
; _FBUS_FrameID, _FBUS_PC_ID, _FBUS_ME_ID, cmd code (0xD2 - "HW and SW versions")
; out: zero flag is clear if last byte returned
GetPMR_Char:
			MOVF	PMR_CharOffset,w
			SUBLW	_GetPMR_DataLength	; 
			BNC	GetPMR_CharError
			MOVLW	HIGH	ME_GetPMR_CharTable
			MOVWF	TBLPTRH
			MOVLW	LOW	ME_GetPMR_CharTable
			ADDWF	PMR_CharOffset,w
			MOVWF	TBLPTRL
			BTFSC	STATUS,C
			INCF	TBLPTRH
			TBLRD	*
			MOVF	TABLAT,w
			MOVF	PMR_CharOffset,w
			SUBLW	_GetPMR_DataLength-1
			BNZ	GetPMR_CharRetZ
; last byte
			MOVF	TABLAT,w
			BCF	STATUS,Z
			RETURN
GetPMR_CharRetZ:
			MOVF	TABLAT,w
GetPMR_CharError:
			BSF	STATUS,Z
			RETURN
;--------------------------------------------------------------------
ME_GetPMR_CharTable:
			DB	_FBUS_FrameID,_FBUS_PC_ID
			DB	_FBUS_ME_ID,0x00
_GetPMR_DataLength	EQU	0x03

;--------------------------------------------------------------------
PMR_ParseCmdType:
			MOVF	PMR_TempChar,w
			BZ	PMR_ParseCmdTypeErr
			MOVWF	PMR_CmdType
			BRA	PMR_ParseCmdTypeFin
; parsing of current parameter finished
PMR_ParseCmdTypeFin:
			MOVLW	_PMR_ParseZero
			MOVWF	PMR_State
			BRA	PMR_ParseCmdTypeRet
; incorrect parameter value (0x00)
PMR_ParseCmdTypeErr:
			MOVLW	_PMR_FinishedErr
			MOVWF	PMR_State
			BRA	PMR_ParseCmdTypeRet
PMR_ParseCmdTypeRet:
			RETURN
;--------------------------------------------------------------------
PMR_ParseZero:
			MOVF	PMR_TempChar,w
			BZ	PMR_ParseZeroFin
			BRA	PMR_ParseZeroErr
; parsing of current parameter finished
PMR_ParseZeroFin:
			MOVLW	_PMR_ParseLength
			MOVWF	PMR_State
			BRA	PMR_ParseZeroRet
; incorrect parameter value (0x00)
PMR_ParseZeroErr:
			MOVLW	_PMR_FinishedErr
			MOVWF	PMR_State
			BRA	PMR_ParseZeroRet
PMR_ParseZeroRet:
			RETURN
;--------------------------------------------------------------------
PMR_ParseLength:
			MOVLW	0x02
			SUBWF	PMR_TempChar,w
			BC	PMR_ParseLengthFin
			BRA	PMR_ParseLengthErr
; parsing of current parameter finished
PMR_ParseLengthFin:
; remember result
			MOVF	PMR_TempChar,w
			MOVWF	PMR_DataLength

; check if 'padding byte' present
			BSF	PMR_Flag,_PaddingBytePresent
			BTFSS	PMR_DataLength,0
			BCF	PMR_Flag,_PaddingBytePresent

			MOVF	PMR_DataLength,w
			BTFSS	PMR_DataLength,0
			DECF	PMR_DataLength,w
			MOVWF	BlockSize
; continue with next field
			LFSR	FSR0,ME_Data
			MOVLW	_PMR_ReadDataPacket
			MOVWF	PMR_State
			BRA	PMR_ParseLengthRet
; incorrect parameter value (0x00)
PMR_ParseLengthErr:
			MOVLW	_PMR_FinishedErr
			MOVWF	PMR_State
;			BRA	PMR_ParseLengthRet
PMR_ParseLengthRet:
			RETURN

;--------------------------------------------------------------------
; Data packet includes packet number and padding byte (if available)
PMR_ReadDataPacket:
; check if Padding byte
			BTFSS	PMR_Flag,_PaddingBytePresent
			BRA	PMR_ReadDataPacket01	; skip
; padding byte present, which means packet number is before padding byte
			DECF	BlockSize,w
			BNZ	PMR_ReadDataPacket01	; not right position
; remember packet number
			MOVF	PMR_TempChar,w
			MOVWF	PMR_FBUS_PacketNumber
; continue normally
			BRA	PMR_ReadDataPacket01
PMR_ReadDataPacket01:
			MOVF	PMR_TempChar,w
			MOVWF	POSTINC0
			DECF	BlockSize,f
			BNZ	PMR_ReadDataPacketRet
; finished
			MOVLW	_PMR_ReadPaddingByte
			BTFSS	PMR_Flag,_PaddingBytePresent
			MOVLW	_PMR_ReadPacketNumber
			MOVWF	PMR_State
;			BRA	PMR_ReadDataPacketRet
PMR_ReadDataPacketRet:
			RETURN
;--------------------------------------------------------------------
PMR_ReadPacketNumber:
			MOVF	PMR_TempChar,w
			MOVWF	PMR_FBUS_PacketNumber
			MOVLW	_PMR_ReadChecksumH
			MOVWF	PMR_State
			RETURN
;--------------------------------------------------------------------
PMR_ReadPaddingByte:
			MOVF	PMR_TempChar,w
;			MOVWF	PMR_FBUS_PaddingByte
			MOVLW	_PMR_ReadChecksumH
			MOVWF	PMR_State
			RETURN
;--------------------------------------------------------------------
PMR_ReadChecksumH:
			MOVF	PMR_TempChar,w
			MOVWF	PMR_FBUS_ChecksumH
; Verify checksum
;			SUBWF	PMR_FBUS_ChecksumH_C,w
			MOVF	PMR_FBUS_ChecksumH_C,w
			BZ	PMR_ReadChecksumH_Ok
; Error
			MOVLW	_PMR_FinishedErr
			MOVWF	PMR_State
			BRA	PMR_ReadChecksumH_Ret
PMR_ReadChecksumH_Ok:
			MOVLW	_PMR_ReadChecksumL
			MOVWF	PMR_State
PMR_ReadChecksumH_Ret:
			RETURN
;--------------------------------------------------------------------
PMR_ReadChecksumL:
			MOVF	PMR_TempChar,w
			MOVWF	PMR_FBUS_ChecksumL
; Verify checksum
;			SUBWF	PMR_FBUS_ChecksumL_C,w
			MOVF	PMR_FBUS_ChecksumL_C,w
			BZ	PMR_ReadChecksumL_Ok

			MOVLW	_PMR_FinishedErr
			MOVWF	PMR_State
			BRA	PMR_ReadChecksumL_Ret
PMR_ReadChecksumL_Ok:
			MOVLW	_PMR_Finished
			MOVWF	PMR_State
PMR_ReadChecksumL_Ret:
			RETURN
;--------------------------------------------------------------------
PMR_Finished:
			RETURN
;--------------------------------------------------------------------
PMR_FinishedErr:
			RETURN
;--------------------------------------------------------------------
ME_KeyboardInit:
; reprogram port bits to output
			BCF	TRISA,_KDATA
			BCF	TRISA,_KCLOCK
; RESET ME board
			BCF	LATA,_KDATA
			BSF	LATA,_KCLOCK
#if !DEBUG
			CALL	Delay200ms
			CALL	Delay200ms
#endif
			BCF	LATA,_KCLOCK
			RETURN
;--------------------------------------------------------------------
; in: W: button code to dial
ME_KeyboardDial:
; keep value
			MOVWF	ME_KeyboardData01
; initialize
			BCF	LATA,_KCLOCK
			BCF	LATA,_KDATA
			CALL	ME_KeyboardDelayMin
; send first byte
			MOVLW	_SyncByte
			CALL	ME_KeyboardSendByte
; send second byte
			MOVF	ME_KeyboardData01,w
			CALL	ME_KeyboardSendByte
; read status
			CALL	ME_KeyboardReadByte
			RETURN
;--------------------------------------------------------------------
; out: W
ME_KeyboardReadByte:
			CLRF	ME_KeyboardData
			MOVLW	0x08
			MOVWF	ME_KeyboardCounter
; init
			BCF	LATA,_KCLOCK
; set data bit to INPUT
			BSF	TRISA,_KDATA

			CALL	ME_KeyboardDelayMin
ME_KeyboardReadByte01:
; set clock _|~
			BSF	LATA,_KCLOCK
			CALL	ME_KeyboardDelayMin
; reset clock ~|_
			BCF	LATA,_KCLOCK
			CALL	ME_KeyboardDelayMin
; Read data bit
			BTFSS	PORTA,_KDATA
			BCF	ME_KeyboardData,0
			BTFSC	PORTA,_KDATA
			BSF	ME_KeyboardData,0
; next bit
			DECF	ME_KeyboardCounter,f
			BTFSC	STATUS,Z
			GOTO	ME_KeyboardReadByte02
; 
			BCF	STATUS,C
			RLCF	ME_KeyboardData,f
			GOTO	ME_KeyboardReadByte01
ME_KeyboardReadByte02:
; set data bit back to output
			BCF	TRISA,_KDATA
			MOVF	ME_KeyboardData,w
			RETURN

;--------------------------------------------------------------------
; in: W: byte to send
; mod: ME_KeyboardData
ME_KeyboardSendByte:
			MOVWF	ME_KeyboardData
			MOVLW	0x08
			MOVWF	ME_KeyboardCounter
; set data bit to output
			BCF	TRISA,_KDATA
; init
			BCF	LATA,_KCLOCK
			BCF	LATA,_KDATA

			CALL	ME_KeyboardDelayMin
ME_KeyboardSendByte01:
; send data
			BTFSS	ME_KeyboardData,7
			BCF	LATA,_KDATA
			BTFSC	ME_KeyboardData,7
			BSF	LATA,_KDATA
			RLCF	ME_KeyboardData
; set clock _|~
			BSF	LATA,_KCLOCK
			CALL	ME_KeyboardDelayMin
; reset clock ~|_
			BCF	LATA,_KCLOCK
			CALL	ME_KeyboardDelayMin
; process next bit
			DECFSZ	ME_KeyboardCounter,f
			GOTO	ME_KeyboardSendByte01
; clear data bit
			BCF	LATA,_KDATA
			RETURN

;--------------------------------------------------------------------
; Delay
ME_KeyboardDelayMin:
			MOVLW	D'20'
			MOVWF	ME_KeyboardDelayValue
ME_KeyboardDelayMin01:
			CLRWDT
			NOP
			NOP
			NOP
			NOP
			NOP
			NOP
			DECFSZ	ME_KeyboardDelayValue,f
			BRA	ME_KeyboardDelayMin01		; *10
			RETURN
;--------------------------------------------------------------------
TerminalStartMessage:
			DB	CR,LF
			DB	'>',' '
			DB	'P','B'
			DB	'X','2'
			DB	'N','K'
			DB	' ','G'
			DB	'a','t'
			DB	'e','w'
			DB	'a','y'
			DB	' ','<'
			DB	CR,LF
#if 1
			DB	'1','-'
			DB	'r','i'
			DB	'n','g'
			DB	' ','t'
			DB	'e','s'
			DB	't',' '
			DB	CR,LF
			DB	'2','-'
			DB	'D','T'
			DB	'M','F'
			DB	' ','t'
			DB	'e','s'
			DB	't',' '
			DB	CR,LF
			DB	'3','-'
			DB	'D','i'
			DB	'a','l'
			DB	't','o'
			DB	'n','e'
			DB	' ','t'
			DB	'e','s'
			DB	't',' '
			DB	CR,LF
			DB	'4','-'
			DB	'M','E'
			DB	' ','i'
			DB	'n','t'
			DB	'e','r'
			DB	'f','a'
			DB	'c','e'
			DB	't','e'
			DB	's','t'
			DB	CR,LF
			DB	'E','S'
			DB	'C','-'
			DB	'E','x'
			DB	'i','t'
			DB	CR,LF
#endif
			DB	0x00,0x00
;--------------------------------------------------------------------
TerminalPromptMessage:
			DB	CR,LF
			DB	'>',' '
			DB	CR,LF
			DB	0x00,0x00

;--------------------------------------------------------------------
ErrorMessage:
			DB	'E','r'
			DB	'r','o'
			DB	'r',':'
			DB	0x00,0x00

;--------------------------------------------------------------------
			END

