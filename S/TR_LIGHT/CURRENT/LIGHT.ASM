
; Date: 02-MAy-1999 21:00 Rev. A
;------------------- Project 'TRAFFIC LIGHTS' --------------------
; F=32768Hz
; RC=On, WDT=OFF
fuses
		TITLE	"Project 'TRAFFIC LIGHTS'"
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

Start:
		CALL	PowerOnInit
		MOVLW	_Init
		CALL	SetState
Begin:
		CALL	Branch
		GOTO	Begin

Delay:
		MOVWF	DelayTemp
		MOVLW	.220
		MoVWF	DelayValue
Dly:		DECF	DelayValue,f
		BTFSS	STATUS,Z
		GOTO	Dly
		MOVF	DelayTemp,w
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
		INCF	Port_B,f
		GOTO	CriticalError
Branch_Table1:

_Init			EQU	0
			GOTO	Init			;0
_StateR			EQU	1
			GOTO	StateR
_StateY			EQU	2
			GOTO	StateY
_StateG			EQU	3
			GOTO	StateG
_StateG1		EQU	4
			GOTO	StateG1
_StateG2		EQU	5
			GOTO	StateG2
_StateG3		EQU	6
			GOTO	StateG3
_StateG4		EQU	7
			GOTO	StateG4
_StateY1		EQU	8
			GOTO	StateY1
_MaxNumberOfStates	EQU	9

;Set the state specified in W register
SetState:
		MOVWF	State
		RETURN

;--------------------------------------------------------------------
Init:
		CALL	SetInterruptValues
		CALL	EnableInterrupts
		CALL	ClearElapsedTime
		CALL	SetStateRTimeout
		MOVLW	_StateR
		CALL	SetState
		RETURN

;--------------------------------------------------------------------
StateR:
  MOVLW	B'00000001'
  MOVWF	Port_B
		BTFSS	Flag,_Timeout
		GOTO	StateRRet
; Go to the next state
		CALL	SetStateGTimeout		
		MOVLW	_StateG
		CALL	SetState
		CALL	ClearElapsedTime
		BCF	Flag,_Timeout
StateRRet:
		RETURN
		

;--------------------------------------------------------------------
StateY:
  MOVLW	B'00000010'
  MOVWF	Port_B
		BTFSS	Flag,_Timeout
		GOTO	StateYRet
; Go to the next state
		CALL	SetStateGTimeout		
		MOVLW	_StateG
		CALL	SetState
		CALL	ClearElapsedTime
		BCF	Flag,_Timeout
StateYRet:
		RETURN
		

;--------------------------------------------------------------------
StateG:
  MOVLW	B'00000100'
  MOVWF	Port_B
		BTFSS	Flag,_Timeout
		GOTO	StateGRet
; Go to the next state
		CALL	SetStateG1Timeout		
		MOVLW	_StateG1
		CALL	SetState
		CALL	ClearElapsedTime
		BCF	Flag,_Timeout
StateGRet:
		RETURN
		
;--------------------------------------------------------------------
StateG1:
  MOVLW	B'00000000'
  MOVWF	Port_B
		BTFSS	Flag,_Timeout
		GOTO	StateG1Ret
; Go to the next state
		CALL	SetStateG2Timeout		
		MOVLW	_StateG2
		CALL	SetState
		CALL	ClearElapsedTime
		BCF	Flag,_Timeout
StateG1Ret:
		RETURN
		
;--------------------------------------------------------------------
StateG2:
  MOVLW	B'00000100'
  MOVWF	Port_B
		BTFSS	Flag,_Timeout
		GOTO	StateG2Ret
; Go to the next state
		CALL	SetStateG3Timeout		
		MOVLW	_StateG3
		CALL	SetState
		CALL	ClearElapsedTime
		BCF	Flag,_Timeout
StateG2Ret:
		RETURN
		
;--------------------------------------------------------------------
StateG3:
  MOVLW	B'00000000'
  MOVWF	Port_B
		BTFSS	Flag,_Timeout
		GOTO	StateG3Ret
; Go to the next state
		CALL	SetStateG4Timeout		
		MOVLW	_StateG4
		CALL	SetState
		CALL	ClearElapsedTime
		BCF	Flag,_Timeout
StateG3Ret:
		RETURN
		
;--------------------------------------------------------------------
StateG4:
  MOVLW	B'00000100'
  MOVWF	Port_B
		BTFSS	Flag,_Timeout
		GOTO	StateG4Ret
; Go to the next state
		CALL	SetStateY1Timeout		
		MOVLW	_StateY1
		CALL	SetState
		CALL	ClearElapsedTime
		BCF	Flag,_Timeout
StateG4Ret:
		RETURN
		
;--------------------------------------------------------------------
StateY1:
  MOVLW	B'00000010'
  MOVWF	Port_B
		BTFSS	Flag,_Timeout
		GOTO	StateY1Ret
; Go to the next state
		CALL	SetStateRTimeout		
		MOVLW	_StateR
		CALL	SetState
		CALL	ClearElapsedTime
		BCF	Flag,_Timeout
StateY1Ret:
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

;-------------------------- Set timeout --------------------------
SetStateRTimeout:
		MOVLW	_StateR_TimeoutG
		MOVWF	TimeoutG
		MOVLW	_StateR_TimeoutH
		MOVWF	TimeoutH
		MOVLW	_StateR_TimeoutL
		MOVWF	TimeoutL
		RETURN

;-------------------------- Set timeout --------------------------
SetStateYTimeout:
		MOVLW	_StateY_TimeoutG
		MOVWF	TimeoutG
		MOVLW	_StateY_TimeoutH
		MOVWF	TimeoutH
		MOVLW	_StateY_TimeoutL
		MOVWF	TimeoutL
		RETURN

;-------------------------- Set timeout --------------------------
SetStateGTimeout:
		MOVLW	_StateG_TimeoutG
		MOVWF	TimeoutG
		MOVLW	_StateG_TimeoutH
		MOVWF	TimeoutH
		MOVLW	_StateG_TimeoutL
		MOVWF	TimeoutL
		RETURN

;-------------------------- Set timeout --------------------------
SetStateG1Timeout:
		MOVLW	_StateG1_TimeoutG
		MOVWF	TimeoutG
		MOVLW	_StateG1_TimeoutH
		MOVWF	TimeoutH
		MOVLW	_StateG1_TimeoutL
		MOVWF	TimeoutL
		RETURN

;-------------------------- Set timeout --------------------------
SetStateG2Timeout:
		MOVLW	_StateG2_TimeoutG
		MOVWF	TimeoutG
		MOVLW	_StateG2_TimeoutH
		MOVWF	TimeoutH
		MOVLW	_StateG2_TimeoutL
		MOVWF	TimeoutL
		RETURN

;-------------------------- Set timeout --------------------------
SetStateG3Timeout:
		MOVLW	_StateG3_TimeoutG
		MOVWF	TimeoutG
		MOVLW	_StateG3_TimeoutH
		MOVWF	TimeoutH
		MOVLW	_StateG3_TimeoutL
		MOVWF	TimeoutL
		RETURN

;-------------------------- Set timeout --------------------------
SetStateG4Timeout:
		MOVLW	_StateG4_TimeoutG
		MOVWF	TimeoutG
		MOVLW	_StateG4_TimeoutH
		MOVWF	TimeoutH
		MOVLW	_StateG4_TimeoutL
		MOVWF	TimeoutL
		RETURN

;-------------------------- Set timeout --------------------------
SetStateY1Timeout:
		MOVLW	_StateY1_TimeoutG
		MOVWF	TimeoutG
		MOVLW	_StateY1_TimeoutH
		MOVWF	TimeoutH
		MOVLW	_StateY1_TimeoutL
		MOVWF	TimeoutL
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


;-------------- Interrupts Handle -------------------
IntHandle:
; Disable Interrupts
		BCF	INTCON,GIE	; Disable all interrupts

; Keep WREG and STATUS register
		MOVWF	KeepW
		MOVF	STATUS,w
		MOVWF	KeepSTATUS

		BTFSC	INTCON,RTI_Flag	;	1 if timer overflow
		CALL	HandleIntTimerOverflow

IntRet:
		MOVF	KeepSTATUS,w
		MOVWF	STATUS
		SWAPF	KeepW,f		; restore WREG
		SWAPF	KeepW,w
		RETFIE

HandleIntTimerOverflow:
;	movf	ElapsedTimeL,w
;	movwf	Port_B
		INCFSZ	ElapsedTimeL,f
		GOTO	HandleIntTimerOverflow0
		INCFSZ	ElapsedTimeH,f
		GOTO	HandleIntTimerOverflow0
		INCF	ElapsedTimeG,f
HandleIntTimerOverflow0:
		CALL	TimeoutCheck
		BTFSC	STATUS,Z
		BSF	Flag,_Timeout
; Clear timer interrupt flag
		BCF	INTCON,RTI_Flag
		RETURN
		
;------------------- Disable Interrupts -----------------------
DisableInterrupts:
		CLRF	INTCON
		MOVF	INTCON,f		; check for zero
		BTFSS	STATUS,Z
		GOTO	DisableInterrupts
		RETURN

SetInterruptValues:
		BCF	INTCON,GIE	;Disable interrupts
		CLRWDT
		BSF	STATUS,RP0	; Bank 1
; OPTION reg:
; bit 7 - PORTB Pull-up Enable bit (1 - pull-ups are disabled)
; bit 6 - INTEDG - Interrrupt Edge Select Bit
;  1 = Interrupt on rising edge of RB0/INT
;  0 = Interrupt on falling edge of RB0/INT
; bit 5 T0CS: TMR0 Clock Source Select bit
;  1 = Transition on RA4/T0CKI pin
;  0 = Internal Instruction cycle clock (CLKOUT)
; bits 0,1,2 - Set prescaler 1:2 for TMR0

; 1 interrupt occurs every 0.125 sec
		MOVLW	B'11000001'
;		IORWF	PrescalerValue,w
		MOVWF	OPTIONREG
		BCF	STATUS,RP0	; Bank 0
		BCF	INTCON,RTI_Flag	; Clear timer interrupt flag
		RETURN

EnableInterrupts:
; Set GIE - Global interrupt Enable bit
; Set T0IE - TMR0 overflow Interrupt Enable bit
		MOVLW	B'10100000'
		MOVWF	INTCON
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

		BCF	Flag,_Timeout
		RETURN

;++++++++++++++++++++++++++++++++++++++++++++++++++++++



		END

