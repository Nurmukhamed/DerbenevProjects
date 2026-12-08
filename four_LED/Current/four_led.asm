; Date: 27-May-2000 Rev. A
;
;------------------- Project 'Four LEDs' ---------------

; Generates PWM Flash sequence
; Status: OK
;
; F=4 MHz
; 1 command=1 mks or 2 mks

TRUE	equ	1
FALSE	equ	0

#define DEBUG	FALSE


		TITLE	"Project"

		LIST P=16F84
#include <p16f84.inc>        ; processor specific variable definitions
	__CONFIG   _CP_OFF & _WDT_OFF & _PWRTE_ON & _XT_OSC

		INCLUDE	"Ram.asm"
		INCLUDE	"Pins.asm"
		INCLUDE "Const.asm"


		ORG	0000h

		GOTO	Start		; 0000
		NOP			; 0002
		NOP			; 0002
		NOP			; 0003
		GOTO	Interrupt	; 0004
;--------------------------------------------------------------------
Interrupt:
		CLRF	INTCON
		RETFIE

;--------------------------------------------------------------------
Init:
; Initialize variables
		CLRF	State
		MOVLW	0x01
		MOVWF	StartPoint
		RETURN

;--------------------------------------------------------------------
PowerOnInit:
; Set Page 0
;		BCF	STATUS,RP0	; this seems to be unnecessary

; Set Bank 1 (80h -ffh)
		BSF	STATUS,RP0
		MOVLW	_Init_A
		MOVWF	PORTA		; Set data direction for PORTA
		MOVLW	_Init_B
		MOVWF	PORTB		; Set data direction for PORTB
		BCF	STATUS,RP0
; set prescaler to WDT, set 1:128 prescaler rate
; 
		CLRWDT
		CLRF	TMR0
		MOVLW	B'1000000'|(1<<PSA)+(1<<PS0)+(1<<PS1)+(1<<PS2)
		MOVLW	OPTION_REG
		CLRF	PORTA		; 
		CLRF	PORTB		; turn off everything
		CLRF	RAMportA
		RETURN

;--------------------------------------------------------------------
Start:
		CALL	PowerOnInit

;--------------------------------------------------------------------
; Main Cycle
Begin:
		CALL	Init

Begin0:
		CLRWDT

		CALL	SetTimeout01
		CALL	Process

		GOTO	Begin0


;--------------------------------------------------------------------
SetTimeout01:
		MOVLW	_CountValueG_01
		MOVWF	TimeoutG
		MOVLW	_CountValueH_01
		MOVWF	TimeoutH
		MOVLW	_CountValueL_01
		MOVWF	TimeoutL
		RETURN

;--------------------------------------------------------------------
SetDelayValue01:
		MOVLW	.20
		MOVWF	DelayValue
		RETURN

;--------------------------------------------------------------------
Delay:
#if DEBUG
		RETURN
#endif
; Delay nn*100ms
		MOVF	DelayValue,w
		MOVWF	DelayVal
DelayS1:
; Delay100ms
;		MOVLW	.100
;		MOVWF	DelayInt
DelayS2:
		MOVLW	.1
		MOVWF	temp
Delay100ms01:
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		NOP
		DECFSZ	temp,f
		GOTO	Delay100ms01	; 10mks for one cycle

;		DECFSZ	DelayInt,f
;		GOTO	DelayS2

		DECFSZ	DelayVal,f
		GOTO	DelayS1

		RETURN

;--------------------------------------------------------------------
LEDstop:
		MOVLW	_MaxNumberOfStates+1	;number of states
		SUBWF	State,w			;W:=State-nn
		BTFSC	STATUS,C
		GOTO	LEDstopError		;C=0 if (-)
		MOVF	State,w
		MOVWF	Offset

 		MOVLW	LOW LEDstopTable	;
		ADDWF	Offset,1		; Offset is [00..10h]
		MOVLW	HIGH LEDstopTable
		BTFSC	STATUS,C
		ADDLW	1
		MOVWF	PCLATH
		MOVF	Offset,w		
		MOVWF	PCL			; load computed offset in PCL
;--------------------------------------------------------------------
LEDstart:
		MOVLW	_MaxNumberOfStates+1	;number of states
		SUBWF	State,w			;W:=State-nn
		BTFSC	STATUS,C
		GOTO	LEDstartError		;C=0 if (-)
		MOVF	State,w
		MOVWF	Offset

 		MOVLW	LOW LEDstartTable	;
		ADDWF	Offset,1		; Offset is [00..10h]
		MOVLW	HIGH LEDstartTable
		BTFSC	STATUS,C
		ADDLW	1
		MOVWF	PCLATH
		MOVF	Offset,w		
		MOVWF	PCL			; load computed offset in PCL
LEDstartError:
LEDstopError:
;		GOTO	CriticalError

LEDstartTable:
		GOTO	LEDstart00
		GOTO	LEDstart01
		GOTO	LEDstart02
		GOTO	LEDstart03

LEDstart00:
		MOVLW	0x01<<_RedLED
		MOVWF	PORTA
		RETURN
LEDstart01:
		MOVLW	0x01<<_GreenLED
		MOVWF	PORTA
		RETURN
LEDstart02:
		MOVLW	0x01<<_AmberLED
		MOVWF	PORTA
		RETURN
LEDstart03:
		MOVLW	0x01<<_BlueLED
		MOVWF	PORTA
		RETURN

;--------------------------------------------------------------------
LEDstopTable:

LEDstop00:
		GOTO	LEDstart01
LEDstop01:
		GOTO	LEDstart02
LEDstop02:
		GOTO	LEDstart03
LEDstop03:
		GOTO	LEDstart00

;--------------------------------------------------------------------
LEDoff:
		CLRF	PORTA
		RETURN

;--------------------------------------------------------------------
Process:
; update ports

; calculate stop point
		MOVF	StartPoint,w
		SUBLW	_OnOffRange
		MOVWF	StopPoint

; update LED's
		CALL	LEDstart
		MOVF	StopPoint,w
		MOVWF	DelayValue
		CALL	Delay

		CALL	LEDstop
		MOVF	StartPoint,w
		MOVWF	DelayValue
		CALL	Delay
;#if !DEBUG
		CALL	IncElapsedTime
		CALL	TimeoutCheck
		BTFSS	STATUS,Z
		GOTO	Process02

; increment pulse width
		INCF	StartPoint,f
		MOVLW	_OnOffRange
		SUBWF	StartPoint,w
		BTFSS	STATUS,C
		GOTO	Process01
; data is out of range
		MOVLW	0x01
		MOVWF	StartPoint	; temporarily
		CALL	ClearElapsedTime
; go to the next state
_MaxNumberOfStates	EQU	4
		INCF	State,f
		MOVLW	_MaxNumberOfStates
		SUBWF	State,w
		BTFSS	STATUS,C
		GOTO	Process01
		CLRF	State		; if State>max

; data is in range
Process01:

Process02:

;#endif
		CALL	LEDoff		; turn everything off
		GOTO	Process

		RETURN

;------------------ Clear Elapsed Time --------------------------
ClearElapsedTime:
		CLRF	ElapsedTimeL
		CLRF	ElapsedTimeH
		CLRF	ElapsedTimeG
		RETURN

;------------------ Increment Elapsed Time --------------------------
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
		ANDLW	0
; Timeout has been reached
		RETURN

TE_Exit:
		MOVLW	1
		IORLW	0			; Timeout hasn't been reached
		RETURN


;--------------------------------------------------------------------
		END

