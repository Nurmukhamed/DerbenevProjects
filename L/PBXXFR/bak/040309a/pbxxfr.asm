; Date: 2004-0309
;----------------------- Project 'PBXXFR' ---------------------------
; Status: initial

#define CLOCK	D'11059200'	; 11.0592MHz
; Fcmd=CLOCK/4=2764800
; Tcmd~=0.361689815mks

#define	PIC16F877	1

#define DEBUG	0


			TITLE	"PROJECT"

			LIST P=16F877
#include <p16f877.inc>        ; processor specific variable definitions
	__CONFIG _CP_OFF & _HS_OSC & _WDT_ON & _DEBUG_OFF & _WRT_ENABLE_OFF & _CPD_OFF & _LVP_OFF & _BODEN_ON & _PWRTE_ON

#include		"ram.asm"
#include		"pins.asm"
#include		"const.asm"

			ORG	0000h

			GOTO	Start		; 0000
			NOP			; 0001
			NOP			; 0002
			NOP			; 0003
			GOTO	IntHandle	; 0004

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit
#if 0
aaa:
	CLRWDT
	CALL	ActLED_ProcessInit
			MOVLW	_ActLED_Ready
			MOVWF	ActLED_State
			CALL	SetActLED_OffTimeout
	GOTO	aaa
#endif
		  	CALL	InitSerialTX
			CALL	InitSerialRX
			CALL	StartupLED_Flash
#if 0
; test
Loop00:
			MOVLW	'U'
	 		CALL	SendByte
Loop01:
			CALL	CheckTX_Status
			BTFSS	STATUS,Z
			GOTO	Loop01
; wait rx
LoopRX:
			CALL	CheckRX_Status
			BTFSS	STATUS,Z
			GOTO	LoopRX		; data not ready
			CALL	ReceiveByte
	 		CALL	SendByte

			GOTO	Loop01
#endif
; initialize processes
			CALL	ActLED_ProcessInit
		MOVLW	_ActLED_Ringing
		MOVWF	ActLED_State
;--------------------------------------------------------------------
MainCycle:
			CLRWDT
;			CALL	UserProcess
			CALL	ActLED_Process
			GOTO	MainCycle
;--------------------------------------------------------------------
UserProcess:
			RETURN

;--------------------------------------------------------------------
ActLED_ProcessInit:
			MOVLW	_ActLED_Off
			MOVWF	ActLED_State
			CALL	SetActLED_OffTimeout
			GOTO	ClearActLED_ElapsedTime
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
			XORWF	RAMportB,f
			CALL	UpdatePortB

			BTFSS	RAMportB,_ActLED
			CALL	SetActLED_OffTimeout
			BTFSC	RAMportB,_ActLED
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
			RETLW	0x10
			RETLW	0x00
			RETLW	0x00
;_ActLED_Ready		EQU	($-ActLED_OnTable)/3
			RETLW	0x80
			RETLW	0x00
			RETLW	0x00
;_ActLED_Ringing	EQU	($-ActLED_OffTable)/3
			RETLW	0xFF
			RETLW	0x09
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
#include	"s877hw.asm"
;--------------------------------------------------------------------
StartupLED_Flash:
			CALL	ActLED_On
			CALL	Delay200ms
			CALL	ActLED_Off
			CALL	Delay200ms
			RETURN
;--------------------------------------------------------------------
Delay200ms:
			MOVLW	D'40'
			MOVWF	DelayValueH
			GOTO	PowerupDelayLoop
;--------------------------------------------------------------------
; Delay 1 sec
PowerupDelay:
			MOVLW	D'200'
			MOVWF	DelayValueH
PowerupDelayLoop:
			CALL	Delay5ms
			DECFSZ	DelayValueH,f
			GOTO	PowerupDelayLoop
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
IntHandle:
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
ActLED_On:
			BSF	RAMportB,_ActLED
			MOVF	RAMportB,w
			MOVWF	PORTB
			RETURN
;--------------------------------------------------------------------
ActLED_Off:
			BCF	RAMportB,_ActLED
			MOVF	RAMportB,w
			MOVWF	PORTB
			RETURN

;--------------------------------------------------------------------
UpdatePortB:
			MOVF	RAMportB,w
			MOVWF	PORTB
			RETURN
;--------------------------------------------------------------------
PowerOnInit:
; disable interrupts
			CLRF	INTCON

; Set Bank 0 (00h-7fh)
			BCF	STATUS,RP1
			BCF	STATUS,RP0

			CLRF	PORTA
; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
; set operating mode for PORTA - digital operations
			MOVLW	(1<<PCFG2)|(1<<PCFG1)
			MOVWF	ADCON1 & 0x7F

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
