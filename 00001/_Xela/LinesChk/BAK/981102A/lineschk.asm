;--------------------------------------------------------
;Date: 02-Nov-1998 18:00 Rev. A
;----- Project 'Telephone lines state check device' -----
; F=8MHz
; Description:
;  This device is designed to help troubleshoout telephone lines
; LED is Green - line is free (high voltage)
; LED is yellow - line is busy (or talk) 
; LED is yellow (flashing) - too long talk
; LED is red -line is disconnected (zero voltage)
;

	TITLE	"Project 'Telephone lines state check device'"
	LIST P=16F84

	INCLUDE	"PicReg.equ"
 	INCLUDE	"Ram.asm"
	INCLUDE	"Pins.asm"
	INCLUDE "Const.asm"

_ResetVector	set	00h
_IntVector	set	04h
TRUE	equ	1
FALSE	equ	0

DEBUG_MODE	set	FALSE
	ORG	_ResetVector

	GOTO	Start

	ORG	_IntVector
;	goto    Interrupt


;--------------------- Main program ---------------------------------
Start:
		CALL	PowerOnInit
		CALL	SetInitialState

		CALL	SetMainCycleTimeout
		CALL	ClearElapsedTime
		CLRF	ActiveChannel
		CLRF	FlashCounter
		CLRF	MainState
MainCycle:
 if !(DEBUG_MODE)
;	CALL	Delay250mks
 endif

		CLRF	Channel
MainCycle1:
		MOVLW	_CheckValue1
		MOVWF	IntegrityCheckValue
		INCF	FlashCounter,f
		BCF	Flag,_ThisIsActiveChannel
		MOVF	ActiveChannel,w
		SUBWF	Channel,w
		BTFSC	STATUS,Z
		BSF	Flag,_ThisIsActiveChannel
		
		BTFSS	Flag,_ThisIsActiveChannel
		GOTO	Next

		MOVF	MainState,w
		SUBLW	0		; ready
		BTFSS	STATUS,Z
		GOTO	CHK0
; TURN RELAY ON
		CALL	TurnRelayOn
		BCF	Flag,_LineConnected
		MOVLW	.1
		MOVWF	MainState
		GOTO	Next
CHK0:
		MOVF	MainState,w
		SUBLW	1		; relay is ON
		BTFSS	STATUS,Z
		GOTO	CHK1
; RELAY IS ON
		CALL	IncElapsedTime
		CALL	TimeoutCheck
		IORLW	0
		BTFSS	STATUS,Z
		GOTO	Next
		CALL	ClearElapsedTime		
;------- Relay is on, line is connected --------
		BSF	Flag,_LineConnected
		GOTO	Next
CHK1:
		MOVF	MainState,w
		SUBLW	2		; relay is OFF
		BTFSS	STATUS,Z
		GOTO	CHK2
; RELAY IS OFF
		CALL	IncElapsedTime
		CALL	TimeoutCheck
		IORLW	0
		BTFSS	STATUS,Z
		GOTO	Next
		CALL	ClearElapsedTime		
;------- Relay is off, line is disconnected --------
		BCF	Flag,_LineConnected
		CLRF	MainState
		GOTO	Next
CHK2:
		
Next:
;###########################################

		CALL	CopyChanRAM2Wrk
		
		BTFSS	Flag,_ThisIsActiveChannel
		GOTO	SkipBranch
		MOVF	MainState,w
		SUBLW	.1		; relay is on
		BTFSS	STATUS,Z
		GOTO	CHKA1		; next check
		BTFSS	Flag,_LineConnected
		GOTO	SkipBranch

		CALL	Branch				;-------- MAIN PROCEDURE ---------
		CALL	CheckForErrors	

		CALL	TurnRelayOff
		MOVLW	.2		; relay is off
		MOVWF	MainState
		CALL	ClearElapsedTime
		INCF	ActiveChannel,f
		MOVF	ActiveChannel,w
		SUBLW	_NumberOfChannels-1
		BTFSS	STATUS,C
		CLRF	ActiveChannel
		GOTO	SkipBranch
CHKA1:
SkipBranch:
		CALL	CopyWrk2ChanRAM

		SWAPF	CurrentLineStateBuf,w
		ANDLW	0Fh
		MOVWF	CurrentChannelState
;###########################################
	MOVLW	.1
	BTFSS	Flag,_EnableAlarm
	CALL	DelayNms
	BTFSC	Flag,_EnableAlarm
	CALL	Beep

	CALL	DisplayLineState

	MOVF	IntegrityCheckValue,w
	SUBLW	_CheckValue1
	BTFSS	STATUS,Z
	GOTO	IntegrityError

	INCF	Channel,f
	MOVF	Channel,w
	SUBLW	_NumberOfChannels-1
	BTFSC	STATUS,C
	GOTO	MainCycle1
	GOTO	MainCycle

IntegrityError:
		MOVLW	_IntegrityError
		GOTO	CriticalError

;------------------------------------------------------------------
CheckForErrors:
		SWAPF	CurrentLineStateBuf,w
		ANDLW	0FH
		MOVWF	temp12
		SUBLW	_TooLongTalkState
		BTFSS	STATUS,Z
		GOTO	CFE1
; Error condition _TooLongTalkState
		CALL	ErrorStateProc
		GOTO	CFEret
CFE1:
		MOVF	temp12,w
		SUBLW	_DisconnectedState
		BTFSS	STATUS,Z
		GOTO	CFE2
; Error condition _DisconnectedState
		CALL	ErrorStateProc
		GOTO	CFEret
CFE2:
		CALL	SetOkState
CFEret:
		CALL	GetButtonState
		IORLW	0
		BTFSC	STATUS,Z
		GOTO	CFE0
; if button pressed - reset all alarms
		BCF	Flag,_EnableAlarm
		MOVF	CurrentErrorState+1,w
		MOVWF	CorrectedErrorState+1
		MOVF	CurrentErrorState,w
		MOVWF	CorrectedErrorState
;		GOTO	CFEret
CFE0:
		RETURN

;------------------------------------------------------------------
ErrorStateProc:
		MOVF	Channel,w
		ANDLW	B'11111000'
		BTFSC	STATUS,Z
		GOTO	ThisIsCH0_7
		SUBLW	B'00001000'
		BTFSC	STATUS,Z
		GOTO	ThisIsCH7_11
		GOTO	ChannelIsOutOfRangeError
ThisIsCH0_7:
		MOVF	Channel,w
		ANDLW	B'00000111'
		MOVWF	Offset
		CALL	GetBitMask
		XORLW	0FFH
		MOVWF	temp12
		IORWF	CurrentErrorState+1,f	; set error bit
		MOVF	temp12,w
		ANDWF	CorrectedErrorState+1,w	; check Corrected error state
		BTFSS	STATUS,Z
		GOTO	ESPret
; set Alarm flag
		BSF	Flag,_EnableAlarm
		GOTO	ESPret
ThisIsCH7_11:
		MOVF	Channel,w
		ANDLW	B'00000111'
		MOVWF	Offset
		CALL	GetBitMask
		XORLW	0FFH
		MOVWF	temp12
		IORWF	CurrentErrorState+0,f	; set error bit
		MOVF	temp12,w
		ANDWF	CorrectedErrorState+0,w	; check Corrected error state
		BTFSS	STATUS,Z
		GOTO	ESPret
; set Alarm flag
		BSF	Flag,_EnableAlarm
		GOTO	ESPret
ESPret:		
		RETURN

;------------------------------------------------------------------
SetOkState:
		MOVF	Channel,w
		ANDLW	B'11111000'
		BTFSC	STATUS,Z
		GOTO	ThisIsCH0_7ok
		SUBLW	B'00001000'
		BTFSC	STATUS,Z
		GOTO	ThisIsCH7_11ok
		GOTO	ChannelIsOutOfRangeError
ThisIsCH0_7ok:
		MOVF	Channel,w
		ANDLW	B'00000111'
		MOVWF	Offset
		CALL	GetBitMask
		ANDWF	CurrentErrorState+1,f	; Clear error bit
		ANDWF	CorrectedErrorState+1,f	; and mark this error corrected
		GOTO	SetOkret
; set Alarm flag
		BSF	Flag,_EnableAlarm
		GOTO	SetOkret
ThisIsCH7_11ok:
		MOVF	Channel,w
		ANDLW	B'00000111'
		MOVWF	Offset
		CALL	GetBitMask
		ANDWF	CurrentErrorState+0,f	; Clear error bit
		ANDWF	CorrectedErrorState+0,f	; and mark this error corrected
;		GOTO	SetOkret
SetOkret:		
; Check if there are at least one uncorrected error then set alarm flag
		BCF	Flag,_EnableAlarm

		MOVF	CorrectedErrorState+1,w
		XORLW	0ffh
		ANDWF	CurrentErrorState+1,w
		BTFSC	STATUS,Z
		GOTO	SetOkRet1
; Error
		BCF	Flag,_EnableAlarm
		GOTO	SetOkRet2		
SetOkRet1:
		MOVF	CorrectedErrorState+0,w
		XORLW	0ffh
		ANDLW	B'00000111'
		ANDWF	CurrentErrorState+0,w
		BTFSC	STATUS,Z
		GOTO	SetOkRet2
; Error
		BCF	Flag,_EnableAlarm
;		GOTO	SetOkRet2		
SetOkRet2:
		RETURN

;------------------------------------------------------------------
; in: CurrentChannelState
DisplayLineState:
	MOVF	CurrentChannelState,w
	SUBLW	_LineIsFreeState
	BTFSS	STATUS,Z
	GOTO	MC1
; Line is free
	CALL	RedLEDoff
	CALL	GreenLEDon
	GOTO	MCE
MC1:
	MOVF	CurrentChannelState,w
	SUBLW	_TalkState
	BTFSS	STATUS,Z
	GOTO	MC2
; Line is busy (talking)
	CALL	RedLEDon
	CALL	GreenLEDon
	GOTO	MCE
MC2:
	MOVF	CurrentChannelState,w
	SUBLW	_DisconnectedState
	BTFSS	STATUS,Z
	GOTO	MC3
; Line is disconnected
	CALL	RedLEDon
	CALL	GreenLEDoff
	GOTO	MCE
MC3:
	MOVF	CurrentChannelState,w
	SUBLW	_TooLongTalkState
	BTFSS	STATUS,Z
	GOTO	MC4
; Too long talk
;	BTFSS	FlashCounter,6
;	CALL	GreenLEDon
;	BTFSC	FlashCounter,6
;	CALL	GreenLEDoff
;	CALL	RedLEDon
	BTFSS	FlashCounter,6
	CALL	GreenLEDon
	BTFSS	FlashCounter,6
	CALL	RedLEDon
	BTFSC	FlashCounter,6
	CALL	GreenLEDoff
	BTFSC	FlashCounter,6
	CALL	RedLEDoff
	GOTO	MCE
MC4:
	MOVF	CurrentChannelState,w
	SUBLW	_InitState
	BTFSS	STATUS,Z
	GOTO	MC5
; Too long talk
	CALL	RedLEDoff
	CALL	GreenLEDoff
	GOTO	MCE
MC5:
	MOVLW	_StateError
	GOTO	CriticalError
MCE:
		RETURN

;-------------- Branch - go to specified state ---------------------
Branch:
		SWAPF	CurrentLineStateBuf,w
		ANDLW	0Fh
		MOVWF	Offset
		MOVLW	_MaxNumberOfStates+1	;number of states
		SUBWF	Offset,w			;W:=State-nn
		BTFSC	STATUS,C
		GOTO	BranchError		;C=0 if (-)

		MOVLW	LOW Branch_Table1	;
		ADDWF	Offset,f		; Offset
		MOVLW	HIGH Branch_Table1
		BTFSC	STATUS,C
		ADDLW	1
		MOVWF	PCLATH
		MOVF	Offset,w		
		MOVWF	PCL			; load computed offset in PCL
BranchError:
		MOVLW	_StateError
		GOTO	CriticalError
Branch_Table1:

_InitState		EQU	0
			GOTO	InitLineState		;0
_LineIsFreeState	EQU	1
			GOTO	LineIsFreeState		;1
_TalkState		EQU	2
			GOTO	TalkState		;2
_TooLongTalkState	EQU	3
			GOTO	TooLongTalkState	;3
_DisconnectedState	EQU	4
			GOTO	DisconnectedState	;4
_MaxNumberOfStates	EQU	5
;Set the state specified in W register
SetState:
		MOVWF	Offset
		MOVLW	0Fh
		ANDWF	CurrentLineStateBuf,f
		SWAPF	Offset,w
		ANDLW	0F0h
		IORWF	CurrentLineStateBuf,f
		RETURN
CriticalError:
		MOVWF	ErrorCode
		CALL	PowerOnInit
		MOVF	ErrorCode,w
		MOVWF	RAM_RG1
		CLRF	RAM_RG2
CriticalError1:
		CALL	GetButtonState
		IORLW	0
		BTFSC	STATUS,Z
		CALL	Beep

		CALL	Delay200ms
		MOVLW	0ffh
		XORWF	RAM_RG3,f
		CALL	UpdateRG3
		MOVLW	0f0h
		XORWF	RAM_RG2,f
		CALL	UpdateRG2
		GOTO	CriticalError1

;--------------- Initialize all channels -----------------
SetInitialState:
		CLRF	Channel
SetInitState0:
		CALL	InitLine
		INCF	Channel,f
		MOVLW	_NumberOfChannels
		SUBWF	Channel,w
		BTFSS	STATUS,C
		GOTO	SetInitState0
		CLRF	Channel
		RETURN
		
;-------------Initialize Data For Selected Line-----------------
InitLine:
		CALL	CheckChannelRange
		MOVLW	_InitState
		CALL	SetState
		CALL	ClearTalkTimeCounter
		CALL	CopyWrk2ChanRAM
		RETURN

;----------------------------------------------------------------
ClearTalkTimeCounter:
		MOVLW	0F0h
		ANDWF	CurrentLineStateBuf+0,f
		CLRF	CurrentLineStateBuf+1
		BCF	Flag,_TalkTimeCounterOverflow
;		BCF	Flag,_TalkTimeTimeout
		RETURN

;--------------------------------------------------------------
IncTalkTimeCounter:
		INCFSZ	CurrentLineStateBuf+1,f
		GOTO	ITC0
		MOVF	CurrentLineStateBuf+0,w
		ANDLW	0Fh
		ADDLW	.1
		ANDLW	0F0h
		BTFSC	STATUS,Z
		GOTO	ITC1
; talk time counter overflow
		BSF	Flag,_TalkTimeCounterOverflow
		MOVLW	_TalkTimeOverflow
		GOTO	CriticalError
ITC1:
		INCF	CurrentLineStateBuf+0,f
ITC0:
;---------------------Talk Time Timeout Check --------------------------
;Compare higher bytes
		MOVF	CurrentLineStateBuf+0,w		;
		ANDLW	0Fh
		SUBLW	_TalkTimeoutH			;
		BTFSS	STATUS,Z
		GOTO	TCmpr_notz
;Compare lower bytes
		MOVF	CurrentLineStateBuf+1,w		;
		SUBLW	_TalkTimeoutL			;
TCmpr_notz:
		BTFSC	STATUS,C		;C=0 of (-)
		GOTO	TTE_Exit
;If ElapsedTime>Timeout Value then we're here

; Decrement TalkTime
		DECF	CurrentLineStateBuf+1,f
		MOVF	CurrentLineStateBuf+1,w
		SUBLW	0ffh
		BTFSS	STATUS,Z
		GOTO	TTE_CC
		MOVF	CurrentLineStateBuf+0,w
		ANDLW	0Fh
		ADDLW	0ffh	; -1
		ANDLW	0Fh
		BCF	CurrentLineStateBuf+0,0
		BCF	CurrentLineStateBuf+0,1
		BCF	CurrentLineStateBuf+0,2
		BCF	CurrentLineStateBuf+0,3
		IORWF	CurrentLineStateBuf+0,f
TTE_CC:
		BSF	Flag,_TalkTimeTimeout
		RETLW	0			; Timeout has been reached
TTE_Exit:
		BCF	Flag,_TalkTimeTimeout
		RETLW	1			; Timeout hasn't been reached
		

;----------------------------------------------------------------
CopyWrk2ChanRAM:
		MOVLW	LineStateBuf
		ADDWF	Channel,w
		ADDWF	Channel,w
		MOVWF	FSR
		MOVF	CurrentLineStateBuf,w
		MOVWF	INDF
		INCF	FSR,f
		MOVF	CurrentLineStateBuf+1,w
		MOVWF	INDF
		RETURN

;----------------------------------------------------------------
CopyChanRAM2Wrk:
		MOVLW	LineStateBuf
		ADDWF	Channel,w
		ADDWF	Channel,w
		MOVWF	FSR
		MOVF	INDF,w
		MOVWF	CurrentLineStateBuf+0
		INCF	FSR,f
		MOVF	INDF,w
		MOVWF	CurrentLineStateBuf+1
		RETURN

;-------------Init Line State-----------------
InitLineState:
		CALL	InitLine

		CALL	GetLineStatus
		MOVWF	CurrentChannelState

		MOVF	CurrentChannelState,w
		SUBLW	_Free
		BTFSS	STATUS,Z
		GOTO	ILS1
; Line is free
		MOVLW	_LineIsFreeState
		CALL	SetState
		GOTO	ILSReturn
ILS1:
		MOVF	CurrentChannelState,w
		SUBLW	_Talk
		BTFSS	STATUS,Z
		GOTO	ILS2
; Line is busy (talking)
		MOVLW	_TalkState
		CALL	SetState
		CALL	ClearTalkTimeCounter
		GOTO	ILSReturn
ILS2:
		MOVF	CurrentChannelState,w
		SUBLW	_LineDisconnected
		BTFSS	STATUS,Z
		GOTO	ILS3
; Line is disconnected
		MOVLW	_DisconnectedState
		CALL	SetState
		GOTO	ILSReturn
ILS3:
		MOVLW	_GetLineStatusError
		GOTO	CriticalError
ILSReturn:
		RETURN

;-------------LineIsFree State-----------------
LineIsFreeState:
		CALL	GetLineStatus
		MOVWF	CurrentChannelState

		MOVF	CurrentChannelState,w
		SUBLW	_Free
		BTFSS	STATUS,Z
		GOTO	LIF1
; Line is free
		GOTO	LIFReturn
LIF1:
		MOVF	CurrentChannelState,w
		SUBLW	_Talk
		BTFSS	STATUS,Z
		GOTO	LIF2
; Line is busy (talking)
		MOVLW	_TalkState
		CALL	SetState
		CALL	ClearTalkTimeCounter
		GOTO	LIFReturn
LIF2:
		MOVF	CurrentChannelState,w
		SUBLW	_LineDisconnected
		BTFSS	STATUS,Z
		GOTO	LIF3
; Line is disconnected
		MOVLW	_DisconnectedState
		CALL	SetState
		GOTO	LIFReturn
LIF3:
		MOVLW	_GetLineStatusError
		GOTO	CriticalError
LIFReturn:
		RETURN

;-------------Talk State-----------------
TalkState:
		CALL	GetLineStatus
		MOVWF	CurrentChannelState

		MOVF	CurrentChannelState,w
		SUBLW	_Free
		BTFSS	STATUS,Z
		GOTO	TS1
; Line is free
		MOVLW	_LineIsFreeState
		CALL	SetState
		GOTO	TSReturn
TS1:
		MOVF	CurrentChannelState,w
		SUBLW	_Talk
		BTFSS	STATUS,Z
		GOTO	TS2
; Line is busy (talking)
		CALL	IncTalkTimeCounter
		BTFSS	Flag,_TalkTimeTimeout
		GOTO	TSReturn
; too long talk
		MOVLW	_TooLongTalkState
		CALL	SetState
		GOTO	TSReturn
TS2:
		MOVF	CurrentChannelState,w
		SUBLW	_LineDisconnected
		BTFSS	STATUS,Z
		GOTO	TS3
; Line is disconnected
		MOVLW	_DisconnectedState
		CALL	SetState
		GOTO	TSReturn
TS3:
		MOVLW	_GetLineStatusError
		GOTO	CriticalError
TSReturn:
		RETURN

;-------------TooLongTalk State-----------------
TooLongTalkState:
		CALL	GetLineStatus
		MOVWF	CurrentChannelState

		MOVF	CurrentChannelState,w
		SUBLW	_Free
		BTFSS	STATUS,Z
		GOTO	TLTS1
; Line is free
		MOVLW	_LineIsFreeState
		CALL	SetState
		GOTO	TLTSReturn
TLTS1:
		MOVF	CurrentChannelState,w
		SUBLW	_Talk
		BTFSS	STATUS,Z
		GOTO	TLTS2
; Line is busy (talking)
		GOTO	TLTSReturn
TLTS2:
		MOVF	CurrentChannelState,w
		SUBLW	_LineDisconnected
		BTFSS	STATUS,Z
		GOTO	TLTS3
; Line is disconnected
		MOVLW	_DisconnectedState
		CALL	SetState
		GOTO	TLTSReturn
TLTS3:
		MOVLW	0ffh
		GOTO	CriticalError
TLTSReturn:
		RETURN

;-------------Disconnected State-----------------
DisconnectedState:
		CALL	GetLineStatus
		MOVWF	CurrentChannelState

		MOVF	CurrentChannelState,w
		SUBLW	_Free
		BTFSS	STATUS,Z
		GOTO	DS1
; Line is free
		MOVLW	_LineIsFreeState
		CALL	SetState
		GOTO	DSReturn
DS1:
		MOVF	CurrentChannelState,w
		SUBLW	_Talk
		BTFSS	STATUS,Z
		GOTO	DS2
; Line is busy (talking)
		MOVLW	_TalkState
		CALL	SetState
		CALL	ClearTalkTimeCounter
		GOTO	DSReturn
DS2:
		MOVF	CurrentChannelState,w
		SUBLW	_LineDisconnected
		BTFSS	STATUS,Z
		GOTO	DS3
; Line is disconnected
		GOTO	DSReturn
DS3:
		MOVLW	0ffh
		GOTO	CriticalError
DSReturn:
		RETURN

;----------------- Initialization on power-on -------------------
PowerOnInit:
;Set Bank 0 (00h-7fh)
		BCF	STATUS,RP1
		BCF	STATUS,RP0

;Set Bank 1 (80h -ffh)
		BSF	STATUS,RP0
		MOVLW	_Init_A
		MOVWF	TRISA		;Set data direction for Port_A
		MOVLW	_Init_B0
		MOVWF	TRISB		;Set data direction for Port_B
		BCF	STATUS,RP0
		CLRF	RAMportA
		CLRF	RAMportB
		CLRF	RAM_RG1
		CLRF	RAM_RG2
		CLRF	RAM_RG3
		BSF	RAMportB,_TX	; init TX
		CALL	UpdatePortA
		CALL	UpdatePortB
		CALL	DisableRelays
		BCF	Flag,_EnableAlarm
		RETURN

;----------------------------------------------------------------------
GetLineStatus:
		CLRF	ResultCode
		MOVF	RAMportA,w
		ANDLW	B'11111000'
;		IORLW	B'00000000'	; select '50V+ input' on Mux
		MOVWF	Port_A
		BTFSC	Port_B,_MX_State
		BSF	ResultCode,0			;ThisIs50Vplus

		MOVF	RAMportA,w
		ANDLW	B'11111000'
		IORLW	B'00000010'	; select '5V+ input' on Mux
		MOVWF	Port_A
		BTFSC	Port_B,_MX_State
		BSF	ResultCode,1			;ThisIs5Vplus

		MOVF	ResultCode,w
		SUBLW	00h
		BTFSS	STATUS,Z
		GOTO	GetLineStatus1
; Line is Disconnected - Low voltage ( < 5 Volts)
		MOVLW	_LineDisconnected
		MOVWF	ResultCode
		GOTO	GetLineStatusRet
GetLineStatus1:
		MOVF	ResultCode,w
		SUBLW	B'00000010'
		BTFSS	STATUS,Z
		GOTO	GetLineStatus2
; Line is busy (talk in process) - Low voltage ( >5 Volts AND < 50 Volts)
		MOVLW	_Talk
		MOVWF	ResultCode
		GOTO	GetLineStatusRet
GetLineStatus2:
		MOVF	ResultCode,w
		SUBLW	B'00000011'
		BTFSS	STATUS,Z
		GOTO	GetLineStatus3
; Line is free ( > 50 Volts)
		MOVLW	_Free
		MOVWF	ResultCode
		GOTO	GetLineStatusRet
GetLineStatus3:
		MOVLW	_HardwareError
		MOVWF	ResultCode
		GOTO	GetLineStatusRet

GetLineStatusRet:
		MOVF	RAMportA,w	; restore Port_A state
		MOVWF	Port_A		
		MOVF	ResultCode,w
		RETURN

;----------------------------------------------------------------------
TurnRelayOn:
		MOVF	ActiveChannel,w
		SUBLW	_NumberOfChannels-1
		BTFSS	STATUS,C
		GOTO	ChannelIsOutOfRangeError	; channel is out of range
		MOVLW	0F0h
		ANDWF	RAM_T,f
		MOVF	ActiveChannel,w
;		ANDLW	0fh
		IORWF	RAM_T,f
		CALL	UpdateT
		CALL	EnableRelays
		RETURN
ChannelIsOutOfRangeError:
		MOVLW	_OutOfRangeError
		GOTO	CriticalError

;----------- Check Channel Range --------------
CheckChannelRange:
		MOVF	Channel,w
		SUBLW	_NumberOfChannels-1
		BTFSS	STATUS,C
		GOTO	ChannelIsOutOfRangeError	; channel is out of range
		RETURN

;----------------------------------------------------------------------
TurnRelayOff:
		CALL	DisableRelays
		RETURN

;----------------------------------------------------------------------
;GreenLEDtoggle:
;		BTFSS	RAMportB,_GreenLEDon
;		GOTO	GreenLEDset
;		CALL	GreenLEDoff
;		GOTO	GLT1
;GreenLEDset:
;		CALL	GreenLEDon
;GLT1:
;		RETURN

;------------------- set Green LED to OFF (for specified channel) ---------------
GreenLEDoff:
		BCF	Flag,_GreenLEDon
		GOTO	UpdateGreenLED

;------------------- set Green LED to ON (for specified channel) ---------------
GreenLEDon:
		BSF	Flag,_GreenLEDon
UpdateGreenLED:
		MOVF	Channel,w
		ANDLW	B'11111000'
		BTFSC	STATUS,Z
		GOTO	ThisIsRG1
		SUBLW	B'00001000'
		BTFSC	STATUS,Z
		GOTO	ThisIsRG2

		GOTO	ChannelIsOutOfRangeError
ThisIsRG1:
		MOVF	Channel,w
		ANDLW	B'00000111'
		MOVWF	Offset
		CALL	GetBitMask
		BTFSS	Flag,_GreenLEDon
		GOTO	Label1
		XORLW	0ffh
		IORWF	RAM_RG1,f
		GOTO	Label2
Label1:
		ANDWF	RAM_RG1,f
;		GOTO	Label2
Label2:
		CALL	UpdateRG1
		GOTO	GreenLEDonRet
ThisIsRG2:
		MOVF	Channel,w
		ANDLW	B'00000111'
		MOVWF	Offset
		SUBLW	.4
		BTFSS	STATUS,C
		GOTO	ChannelIsOutOfRangeError
		MOVF	Offset,w
		CALL	GetBitMask
		BTFSS	Flag,_GreenLEDon
		GOTO	Label1a
		XORLW	0ffh
		IORWF	RAM_RG2,f
		GOTO	Label2a
Label1a:
		ANDWF	RAM_RG2,f
;		GOTO	Label2a
Label2a:
		CALL	UpdateRG2
		GOTO	GreenLEDonRet
GreenLEDonRet:
		RETURN

;------------------- set Red LED to OFF (for specified channel) ---------------
RedLEDoff:
		MOVF	RAMportA,w
		MOVWF	KeepPA
		BCF	Flag,_RedLEDon
		GOTO	UpdateRedLED

;------------------- set Red LED to ON (for specified channel) ---------------
RedLEDon:
		BSF	Flag,_RedLEDon
UpdateRedLED:
		MOVF	Channel,w
		ANDLW	B'11111000'
		BTFSC	STATUS,Z
		GOTO	ThisIsRG3
		SUBLW	B'00001000'
		BTFSC	STATUS,Z
		GOTO	ThisIsRG2a

		GOTO	ChannelIsOutOfRangeError
ThisIsRG3:
		MOVF	Channel,w
		ANDLW	B'00000111'
		MOVWF	Offset
		CALL	GetBitMask
		BTFSS	Flag,_RedLEDon
		GOTO	Label1r
		XORLW	0ffh
		IORWF	RAM_RG3,f
		GOTO	Label2r
Label1r:
		ANDWF	RAM_RG3,f
;		GOTO	Label2r
Label2r:
		CALL	UpdateRG3
		GOTO	RedLEDonRet
ThisIsRG2a:
		MOVF	Channel,w
		ANDLW	B'00000111'
		ADDLW	.4
		MOVWF	Offset
		SUBLW	_NumberOfChannels-.4
		BTFSS	STATUS,C
		GOTO	ChannelIsOutOfRangeError
		MOVF	Offset,w
		CALL	GetBitMask
		BTFSS	Flag,_RedLEDon
		GOTO	Label1ar
		XORLW	0ffh
		IORWF	RAM_RG2,f
		GOTO	Label2ar
Label1ar:
		ANDWF	RAM_RG2,f
;		GOTO	Label2ar
Label2ar:
		CALL	UpdateRG2
		GOTO	RedLEDonRet
RedLEDonRet:
		RETURN

;-----------------------------------------------------------------------------
GetBitMask:	;Get single bit mask according to bit number
		MOVWF	Offset

		MOVLW	07h+1
		SUBWF	Offset,w			;W:=State-nn
		BTFSC	STATUS,C
		GOTO	BitError		;C=0 if (-)

		MOVLW	LOW Bit_Table1		;
		ADDWF	Offset,f		; Offset is [00..07h]
		MOVLW	HIGH Bit_Table1
		BTFSC	STATUS,C
		ADDLW	1
		MOVWF	PCLATH
		MOVF	Offset,W
		MOVWF	PCL		; load computed offset in PCL
Bit_Table1:

		RETLW	B'11111110'		;0
		RETLW	B'11111101'		;1
		RETLW	B'11111011'		;2
		RETLW	B'11110111'		;3
		RETLW	B'11101111'		;4
		RETLW	B'11011111'		;5
		RETLW	B'10111111'		;6
		RETLW	B'01111111'		;7
BitError:	RETLW	B'11111111'		;Error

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

;--------------- Get Button State -----------------
GetButtonState:
 if (DEBUG_MODE)
	RETURN
 endif
		BTFSS	Port_B,_ButtonState
		GOTO	IfPressed
;Not pressed
		RETLW	0
IfPressed:
		RETLW	1

KeepAB:
		MOVF	RAMportA,w
		MOVWF	KeepPA
		MOVF	RAMportB,w
		MOVWF	KeepPB
		RETURN
RestoreAB:
		MOVF	KeepPA,w
		MOVWF	RAMportA
		MOVWF	Port_A
		MOVF	KeepPB,w
		MOVWF	RAMportB
		MOVWF	Port_B
		RETURN

UpdateRG1:
		CALL	KeepAB
;----------Update RG1----------
; D7..D4 for RG1

		MOVLW	0F0h
		ANDWF	RAMportA,f

		SWAPF	RAM_RG1,w
		ANDLW	0fh
		IORWF	RAMportA,f
		MOVF	RAMportA,w
		MOVWF	Port_A

		MOVLW	0F0h
		IORWF	RAMportB,f
		MOVF	RAMportB,w
		MOVWF	Port_B
		MOVLW	8fh
		ANDWF	RAMportB,f
;		BSF	RAMportB,_EnableRelays	; deactivate 'Enable Relays' output
;		MOVLW	B'000000000'	; select T sync
;		IORWF	RAMportB,f
		MOVF	RAMportB,w
		MOVWF	Port_B
		MOVLW	0F0h
		IORWF	RAMportB,f
		MOVF	RAMportB,w
		MOVWF	Port_B
		
; D3..D0 for RG1
		MOVLW	0F0h
		ANDWF	RAMportA,f

		MOVF	RAM_RG1,w
		ANDLW	0fh
		IORWF	RAMportA,f
		MOVF	RAMportA,w
		MOVWF	Port_A

		MOVLW	0F0h
		IORWF	RAMportB,f
		MOVWF	Port_B
		MOVLW	8fh
		ANDWF	RAMportB,f
;		BSF	RAMportB,_EnableRelays	; deactivate 'Enable Relays' output
		MOVLW	B'00010000'	; select RG1 sync
		IORWF	RAMportB,f
		MOVF	RAMportB,w
		MOVWF	Port_B
		MOVLW	0F0h
		IORWF	RAMportB,f
		MOVF	RAMportB,w
		MOVWF	Port_B
		CALL	RestoreAB
		CALL	UpdateT
		RETURN

UpdateRG2:
		CALL	KeepAB
;----------Update RG2----------
; D7..D4 for RG2
		MOVLW	0F0h
		ANDWF	RAMportA,f

		SWAPF	RAM_RG2,w
		ANDLW	0fh
		IORWF	RAMportA,f
		MOVF	RAMportA,w
		MOVWF	Port_A

		MOVLW	0F0h
		IORWF	RAMportB,f
		MOVWF	Port_B
		MOVLW	8fh
		ANDWF	RAMportB,f
;		BSF	RAMportB,_EnableRelays	; deactivate 'Enable Relays' output
;		MOVLW	B'000000000'	; select T sync
;		IORWF	RAMportB,f
		MOVF	RAMportB,w
		MOVWF	Port_B
		MOVLW	0F0h
		IORWF	RAMportB,f
		MOVF	RAMportB,w
		MOVWF	Port_B
		
; D3..D0 for RG2
		MOVLW	0F0h
		ANDWF	RAMportA,f

		MOVF	RAM_RG2,w
		ANDLW	0fh
		IORWF	RAMportA,f
		MOVF	RAMportA,w
		MOVWF	Port_A

		MOVLW	0F0h
		IORWF	RAMportB,f
		MOVWF	Port_B
		MOVLW	8fh
		ANDWF	RAMportB,f
;		BSF	RAMportB,_EnableRelays	; deactivate 'Enable Relays' output
		MOVLW	b'00100000'	; select RG2 sync
		IORWF	RAMportB,f
		MOVF	RAMportB,w
		MOVWF	Port_B
		MOVLW	0F0h
		IORWF	RAMportB,f
		MOVF	RAMportB,w
		MOVWF	Port_B
		CALL	RestoreAB
		CALL	UpdateT
		RETURN

UpdateRG3:
		CALL	KeepAB
;----------Update RG3----------
; D7..D4 for RG3
		MOVLW	0F0h
		ANDWF	RAMportA,f

		SWAPF	RAM_RG3,w
		ANDLW	0fh
		IORWF	RAMportA,f
		MOVF	RAMportA,w
		MOVWF	Port_A

		MOVLW	0F0h
		IORWF	RAMportB,f
		MOVWF	Port_B
		MOVLW	8fh
		ANDWF	RAMportB,f
;		BSF	RAMportB,_EnableRelays	; deactivate 'Enable Relays' output
;		MOVLW	B'000000000'	; select T sync
;		IORWF	RAMportB,f
		MOVF	RAMportB,w
		MOVWF	Port_B
		MOVLW	0F0h
		IORWF	RAMportB,f
		MOVF	RAMportB,w
		MOVWF	Port_B
		
; D3..D0 for RG3
		MOVLW	0F0h
		ANDWF	RAMportA,f

		MOVF	RAM_RG3,w
		ANDLW	0fh
		IORWF	RAMportA,f
		MOVF	RAMportA,w
		MOVWF	Port_A

		MOVLW	0F0h
		IORWF	RAMportB,f
		MOVWF	Port_B
		MOVLW	8fh
		ANDWF	RAMportB,f
;		BSF	RAMportB,_EnableRelays	; deactivate 'Enable Relays' output
		MOVLW	b'00110000'	; select RG3 sync
		IORWF	RAMportB,f
		MOVF	RAMportB,w
		MOVWF	Port_B
		MOVLW	0F0h
		IORWF	RAMportB,f
		MOVF	RAMportB,w
		MOVWF	Port_B
		CALL	RestoreAB
		CALL	UpdateT
		RETURN

UpdateT:
		CALL	KeepAB
; update T (trigger latch)
		MOVLW	0F0h
		ANDWF	RAMportA,f
		MOVF	RAM_T,w
		ANDLW	0fh
		IORWF	RAMportA,f
		MOVF	RAMportA,w
		MOVWF	Port_A

		MOVLW	0F0h
		IORWF	RAMportB,f
		MOVWF	Port_B
		MOVLW	8fh
		ANDWF	RAMportB,f
		BSF	RAMportB,_EnableRelays	; deactivate 'Enable Relays' output
;		MOVLW	B'000000000'	; select T sync
;		IORWF	RAMportB,f
		MOVF	RAMportB,w
		MOVWF	Port_B
		MOVLW	0F0h
		IORWF	RAMportB,f
		MOVF	RAMportB,w
		MOVWF	Port_B

		CALL	RestoreAB
		RETURN

;------------ Enable Deciphers for relays -------------
EnableRelays:
		BCF	RAMportB,_EnableRelays
		CALL	UpdatePortB
		RETURN

;------------ Disable Deciphers for relays -------------
DisableRelays:
		BSF	RAMportB,_EnableRelays
		CALL	UpdatePortB
		RETURN

;-----------------------------------------------------------------------------
Delay200ms:
 if (DEBUG_MODE)
	RETURN
 endif
	MOVLW	.200
	MOVWF	Offset
Dl200ms:
	CALL	Delay1ms
	DECFSZ	Offset,f
	GOTO	Dl200ms
	RETURN

;-----------------------------------------------------------------------------
DelayNms:
 if (DEBUG_MODE)
	RETURN
 endif
	MOVWF	Offset
DlNms:
	CALL	Delay1ms
	DECFSZ	Offset,f
	GOTO	DlNms
	RETURN

;-----------------------------------------------------------------------------
Delay1ms:
 if (DEBUG_MODE)
	RETURN
 endif
	CALL	Delay250mks
	CALL	Delay250mks
	CALL	Delay250mks
	CALL	Delay250mks
	RETURN

;-----------------------------------------------------------------------------
Delay100mks:
 if (DEBUG_MODE)
	RETURN
 endif
	CALL	Delay10mks
	CALL	Delay10mks
	CALL	Delay10mks
	CALL	Delay10mks
	CALL	Delay10mks

	CALL	Delay10mks
	CALL	Delay10mks
	CALL	Delay10mks
	CALL	Delay10mks
	CALL	Delay10mks
	RETURN

;-----------------------------------------------------------------------------
Delay250mks:
 if (DEBUG_MODE)
	RETURN
 endif
	CALL	Delay10mks
	CALL	Delay10mks
	CALL	Delay10mks
	CALL	Delay10mks
	CALL	Delay10mks

	CALL	Delay10mks
	CALL	Delay10mks
	CALL	Delay10mks
	CALL	Delay10mks
	CALL	Delay10mks

	CALL	Delay10mks
	CALL	Delay10mks
	CALL	Delay10mks
	CALL	Delay10mks
	CALL	Delay10mks

	CALL	Delay10mks
	CALL	Delay10mks
	CALL	Delay10mks
	CALL	Delay10mks
	CALL	Delay10mks

	CALL	Delay10mks
	CALL	Delay10mks
	CALL	Delay10mks
	CALL	Delay10mks
	CALL	Delay10mks
	RETURN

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

;------------------ Clear Elapsed Time ---------------------
ClearElapsedTime:
		CLRF	ElapsedTimeL
		CLRF	ElapsedTimeH
		CLRF	ElapsedTimeG
		RETURN

;------------------ Increment Elapsed Time ---------------------
IncElapsedTime:
		INCFSZ	ElapsedTimeL,f
		GOTO	IE0
		INCFSZ	ElapsedTimeH,f
		GOTO	IE0
		INCF	ElapsedTimeG,f
IE0:
		RETURN

;--------------------- Timeout Check --------------------------
TimeoutCheck:
;Compare ElapsedTime And specified Time
;Compare highest bytes
		MOVF	TimeoutG,W		;
		SUBWF	ElapsedTimeG,w		;W:=ElapsedTimeG-nn
		BTFSS	STATUS,Z
		GOTO	Cmpr_notz
;Compare higher bytes
		MOVF	TimeoutH,W		;
		SUBWF	ElapsedTimeH,w		;W:=ElapsedTimeH-nn
		BTFSS	STATUS,Z
		GOTO	Cmpr_notz
;Compare lower bytes
		MOVF	TimeoutL,W		;
		SUBWF	ElapsedTimeL,w		;W:=ElapsedTimeL-nn
Cmpr_notz:
		BTFSS	STATUS,C		;C=0 of (-) ElapsedTimeL<SpecifiedTimeL
		GOTO	TE_Exit
;If ElapsedTime>Timeout Value then we're here
Timeout:
		RETLW	0			; Timeout has been reached
TE_Exit:
		RETLW	1			; Timeout hasn't been reached
		RETURN

;---------------- Configuration procedure -----------------------------------
;Configuration:
;		CALL	Delay200ms
;		CALL	InitSerialPort
;		MOVLW	HIGH GreetingMessage
;		MOVWF	HighMessageAddr
;		MOVLW	LOW GreetingMessage
;		MOVWF	LowMessageAddr
;		CALL	SendMessage
		RETURN

;---------- Set Main Cycle Timeout -------------
SetMainCycleTimeout:
		MOVLW	_MainCycleTimeoutG
		MOVWF	TimeoutG
		MOVLW	_MainCycleTimeoutH
		MOVWF	TimeoutH
		MOVLW	_MainCycleTimeoutL
		MOVWF	TimeoutL
		RETURN

;---------------- Send Message procedure -----------------------------------
; in: HighMessageAddr, LowMessageAddr - message address
;  Message should consist of 'RETLW <char>' commands, followed by 'RETLW 0'
SendMessage:
;		CLRF	CharCounter		; Clear position
;DM1:
;		MOVF	CharCounter,w
;		MOVWF	Offset1
;		CALL	MsgTableLookup
;		IORLW	0
;		BTFSC	STATUS,Z
;		GOTO	RetDM
;		CALL	RS232_PutChar1
;		INCF	CharCounter,f
;		GOTO	DM1
RetDM:
		RETURN	
MsgTableLookup:
;		MOVF	LowMessageAddr,w	;
;		ADDWF	Offset1,f		; Offset is
;		MOVF	HighMessageAddr,w	;
;		BTFSC	STATUS,C
;		ADDLW	1
;		MOVWF	PCLATH
;		MOVF	Offset1,w		
;		MOVWF	PCL			; load computed offset in PCL

GreetingMessage:
;		RETLW	'P'
;		RETLW	'h'
;		RETLW	'o'
;		RETLW	'n'
;		RETLW	'e'
;		RETLW	' '
;		RETLW	'l'
;		RETLW	'i'
;		RETLW	'n'
;		RETLW	'e'
;		RETLW	's'
;		RETLW	' '
;		RETLW	's'
;		RETLW	't'
;		RETLW	'a'
;		RETLW	't'
;		RETLW	'e'
;		RETLW	' '
;		RETLW	'a'
;		RETLW	'n'
;		RETLW	'a'
;		RETLW	'l'
;		RETLW	'y'
;		RETLW	'z'
;		RETLW	'e'
;		RETLW	'r'
;		RETLW	' '
;		RETLW	'v'
;		RETLW	'1'
;		RETLW	'.'
;		RETLW	'0'
;		RETLW	'0'
;		RETLW	'('
;		RETLW	'9'
;		RETLW	'8'
;		RETLW	'1'
;		RETLW	'0'
;		RETLW	'1'
;		RETLW	'5'
;		RETLW	')'
;		RETLW	0dh
;		RETLW	0ah
		RETLW	00

;===============================================================================
;------------ Beep procedure ---------------
; Input paremeters: Freq, Length(2 bytes)
Beep:
 if (DEBUG_MODE)
	RETURN
 endif
		MOVWF	BeepTemp1
		MOVLW	.200
		MOVWF	Freq
		MOVLW	.2
		MOVWF	BeepLengthH
		MOVLW	.255
		MOVWF	BeepLengthL

		MOVF	RAMportB,w
		MOVWF	BeepTemp2

BeepCycleInt0:
		MOVF	Freq,w
		MOVWF	TempFreq
BeepCycleInt:
		DECFSZ	BeepLengthL,f
		GOTO	BC1
		DECFSZ	BeepLengthH,f
		GOTO	BC1
		GOTO	BC3
BC1:
		INCFSZ	TempFreq,f
		GOTO	BeepCycleInt
		MOVF	RAMportB,w
		XORLW	B'00000010'	; _Speaker
		MOVWF	RAMportB
		MOVWF	Port_B
		GOTO	BeepCycleInt0
BC3:
		MOVF	BeepTemp2,w
		MOVWF	RAMportB
		CALL	UpdatePortB
		MOVF	BeepTemp1,w
		RETURN

;$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$
		END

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

_ClkIn          equ     .8000000         ; Input Clock Frequency is 4 Mhz
_BaudRate       set     .2400            ; Baud Rate (bits per second) is
; .2400 is maximum for .3580000Hz resonator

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
;			Prescaler is assigned, depending on The INPUT CLOCK & the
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

RS232_PutChar1:
	MOVWF	temp12
	movwf   TxReg
	call    RS232_PutChar
	btfsc   _txmtProgress
	goto    $-1                     ; Loop Until Transmission Over, User Can Perform Other Jobs
	MOVF	temp12,w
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
;	bcf	STATUS,RP0
;	bsf	_rcvOver		; Enable Reception, this bit gets reset on Byte Rcv Complete

;	movlw	_DataBits+1
;	movwf	BitCount
;	movlw	1
;	movwf	ExtraBitCount	

;        clrf	RxReg
;	bcf	_FrameErr
;        bcf	_ParityErr	     ; Init Parity & Framing Errors
;	clrf	TMR0
;	clrwdt
;	bsf	STATUS,RP0
;	movlw	07h
;	movwf	OPTIONREG
;	bcf	STATUS,RP0
;	clrf	TMR0
;	bsf	STATUS,RP0
;	movlw	0Fh
;	movwf	OPTIONREG
;	clrwdt
;        movlw	_OPTION_SBIT	     ; Inc On Ext Clk Falling Edge
;	movwf	OPTIONREG		     ; Set Option Reg Located In Page 1
;	bcf	STATUS,RP0		     ; make sure to select Page 0
;	movlw	0xFF
;	movwf	TMR0		     ; A Start Bit will roll over RTCC & Gen INT
;	bcf	INTCON,RTI_Flag
;	bsf	INTCON,RTI_En		     ; Enable RTCC Interrupt
;	retfie			     ; Enable Global Interrupt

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

