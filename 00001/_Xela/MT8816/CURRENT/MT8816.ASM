; Date: 30-May-1999 20:00 Rev. A
;------------------- Project 'Mitel MT8816 switching test' --------------------
; F=3.58Hz
;	__CONFIG   _CP_OFF & _WDT_OFF & _PWRTE_ON & _XT_OSC

		TITLE	"Project 'Mitel MT8816 switching test'"
		LIST P=16F84

		INCLUDE	"PicReg.equ"
		INCLUDE	"Ram.asm"
		INCLUDE	"Pins.asm"
		INCLUDE "Const.asm"

		ORG	0000h

		GOTO	Start		; 0000
		NOP			; 0001
		NOP			; 0002
		NOP			; 0003
		GOTO	IntHandle	; 0004
IntHandle:
		GOTO	Start

Start:
		CALL	PowerOnInit
		MOVLW	_Init
		CALL	SetState
Begin:
		CALL	Branch
		GOTO	Begin

;--------------------------------------------------------------------
ErrorDelay:
		MOVLW	.50
		MOVWF	ErrDelayH
ErrDelay1:
		MOVLW	.255
		MOVWF	ErrDelayL
ErrDelay2:
		DECFSZ	ErrDelayL,f
		GOTO	ErrDelay2

		DECFSZ	ErrDelayH,f
		GOTO	ErrDelay1
		RETURN

;--------------------------------------------------------------------
Delay:
		MOVWF	DelayTemp
		MOVLW	.220
		MOVWF	DelayValue
Dly:		
		DECF	DelayValue,f
		BTFSS	STATUS,Z
		GOTO	Dly
		MOVF	DelayTemp,w
		RETURN

;--------------------------------------------------------------------
RedLEDon:
		BSF	RAMportA,3
		CALL	UpdatePortA
		RETURN

;--------------------------------------------------------------------
RedLEDoff:
		BCF	RAMportA,3
		CALL	UpdatePortA
		RETURN

;--------------------------------------------------------------------
ButtonCheck:
		BTFSS	Port_A,4
		GOTO	Key1
		MOVLW	0
		GOTO	Key2
Key1:
		MOVLW	1
Key2:
		IORLW	0
		RETURN

;-------------- Branch - go to specified state ---------------------
Branch:
		MOVLW	_MaxNumberOfStates+1	;number of states
		SUBWF	State,w			;W:=State-nn
		BTFSC	STATUS,C
		GOTO	BranchError		;C=0 if (-)
		MOVF	State,w
		MOVWF	Offset

 		MOVLW	LOW Branch_Table1	;
		ADDWF	Offset,1		; Offset is [00..10h]
		MOVLW	HIGH Branch_Table1
		BTFSC	STATUS,C
		ADDLW	1
		MOVWF	PCLATH
		MOVF	Offset,w		
		MOVWF	PCL			; load computed offset in PCL
BranchError:
;		MOVLW	_StateError
CriticalError:
		CALL	RedLEDon
		CALL	ErrorDelay
		CALL	RedLEDoff
		CALL	ErrorDelay
		GOTO	CriticalError
Branch_Table1:

_Init			EQU	0
			GOTO	Init			;0
_ResetState		EQU	1
			GOTO	ResetState
_ConnectedState		EQU	2
			GOTO	ConnectedState
_DisconnectedState		EQU	3
			GOTO	DisconnectedState
_MaxNumberOfStates	EQU	.4

;Set the state specified in W register
SetState:
		MOVWF	State
		RETURN

;--------------------------------------------------------------------
Init:
		MOVLW	_ResetState
		CALL	SetState
		RETURN

;--------------------------------------------------------------------
ResetState:
		MOVLW	_DisconnectedState
		CALL	RedLEDoff
		CALL	SetState
		RETURN

;--------------------------------------------------------------------
ConnectedState:
		CALL	ButtonCheck
		BTFSS	STATUS,Z
		GOTO	ConnectedState1
; not pressed - clear flag
		BCF	Flag,_ButtonPressed
		GOTO	ConnectedStateRet
ConnectedState1:
; button pressed
		BTFSC	Flag,_ButtonPressed
		GOTO	ConnectedStateRet
; First press detection
		CALL	DisconnectLines
		MOVLW	_DisconnectedState
		CALL	SetState
		CALL	RedLEDoff
		BSF	Flag,_ButtonPressed
ConnectedStateRet:
		RETURN

;--------------------------------------------------------------------
DisconnectedState:
		CALL	ButtonCheck
		BTFSS	STATUS,Z
		GOTO	DisconnectedState1
; not pressed - clear flag
		BCF	Flag,_ButtonPressed
		GOTO	DisconnectedStateRet
DisconnectedState1:
; button pressed
		BTFSC	Flag,_ButtonPressed
		GOTO	DisconnectedStateRet
; First press detection
		CALL	ConnectLines
		MOVLW	_ConnectedState
		CALL	SetState
		CALL	RedLEDon
		BSF	Flag,_ButtonPressed
DisconnectedStateRet:
		RETURN
		
;--------------------------------------------------------------------
ConnectLines:
		CALL	SetData
		MOVLW	B'00010001'
		MOVWF	Port_B
		IORLW	80h
		MOVWF	Port_B	; set strobe
		ANDLW	7fh
		MOVWF	Port_B	; reset strobe
		RETURN

;--------------------------------------------------------------------
DisconnectLines:
		CALL	ClearData
		MOVLW	B'00010001'
		MOVWF	Port_B
		IORLW	80h
		MOVWF	Port_B	; set strobe
		ANDLW	7fh
		MOVWF	Port_B	; reset strobe
		RETURN

;--------------------------------------------------------------------
SetData:
		BSF	RAMportA,0
		CALL	UpdatePortA
		RETURN
;--------------------------------------------------------------------
ClearData:
		BCF	RAMportA,0
		CALL	UpdatePortA
		RETURN

;--------------------------------------------------------------------
;------- Update PortA based on memory mirror cell ------------
UpdatePortA:
		MOVWF	RAMportAtemp
		MOVF	RAMportA,w
		MOVWF	Port_A
		MOVF	RAMportAtemp,w
		RETURN

;------------------ Clear Elapsed Time --------------------------
ClearElapsedTime:
		CLRF	ElapsedTimeL
		CLRF	ElapsedTimeH
		CLRF	ElapsedTimeG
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
		ANDLW	0
		RETURN			; Timeout has been reached
TE_Exit:
		MOVLW	1
		IORLW	0			; Timeout hasn't been reached
		RETURN

;----------------- Initialization on power-on -------------------
PowerOnInit:
; Set Bank 0 (00h-7fh)
		BCF	STATUS,RP1
		BCF	STATUS,RP0

; Set Bank 1 (80h -ffh)
		BSF	STATUS,RP0
		MOVLW	_Init_A
		MOVWF	TRISA		;Set data direction for Port_A
		MOVLW	_Init_B
		MOVWF	TRISB		;Set data direction for Port_B
		BCF	STATUS,RP0
		CLRF	Port_A		; turn off everything
		CLRF	Port_B		;

		CLRF	ElapsedTimeL
		CLRF	ElapsedTimeH
		CLRF	ElapsedTimeG

		CLRF	RAMportA
;		CLRF	RAMportB

		RETURN

;--------------------------------------------------------------------

		END

