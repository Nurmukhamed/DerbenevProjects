
; Date: 01-MAy-1999 21:00 Rev. A
;------------------- Project 'HEATER' --------------------
; F=floating
; RC=On, WDT=OFF

		TITLE	"Project 'HEATER'"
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

		MOVLW	B'11000100'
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

Start:
		CALL	PowerOnInit
		MOVLW	_Init
		CALL	SetState
		MOVLW	0
		MOVWF	Mode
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
		GOTO	CriticalError
Branch_Table1:

_Init			EQU	0
			GOTO	Init			;0
_HeaterOffState		EQU	1
			GOTO	HeaterOffState
_HeaterOnState		EQU	2
			GOTO	HeaterOnState

_MaxNumberOfStates	EQU	3
;Set the state specified in W register
SetState:
		MOVWF	State
		RETURN

;--------------------------------------------------------------------
Init:
		CALL	HeaterOff
		CALL	SetInterruptValues
		CALL	EnableInterrupts
		CALL	ClearElapsedTime
		CALL	SetOffTimeout

		MOVLW	_HeaterOffState
		CALL	SetState
		RETURN

;--------------------------------------------------------------------
HeaterOffState:
; movlw 1
; call LED_DisplayDigit
		CALL	HeaterOff
		BTFSS	Flag,_Timeout
		GOTO	HeaterOffRet
; Go to the next state
		CALL	ClearElapsedTime
		CALL	SetOnTimeout		
		MOVLW	_HeaterOnState
		CALL	SetState
		CALL	ClearElapsedTime
		CALL	SetOnTimeout		
		BCF	Flag,_Timeout
HeaterOffRet:
		CALL	Update
		RETURN
		

;--------------------------------------------------------------------
HeaterOnState:
; movlw 2
; call LED_DisplayDigit
		CALL	HeaterOn
		BTFSS	Flag,_Timeout
		GOTO	HeaterOffRet
; Go to the next state
		MOVLW	_HeaterOffState
		CALL	SetState
		CALL	ClearElapsedTime
		CALL	SetOffTimeout
		BCF	Flag,_Timeout
HeaterOnRet:
		CALL	Update
		RETURN
		
;--------------------------------------------------------------------
Update:
		CALL	ButtonCheck
		BTFSS	STATUS,Z
		GOTO	Update1
; not pressed - clear flag
		BCF	Flag,_ButtonPressed
		GOTO	UpdateRet
Update1:
; button pressed
		BTFSC	Flag,_ButtonPressed
		GOTO	UpdateRet
; First press detection
		CALL	NextMode
		BSF	Flag,_ButtonPressed
UpdateRet:
		MOVF	Mode,w
		CALL	LED_DisplayDigit
		RETURN
NextMode:
		INCF	Mode,w
		MOVWF	Mode
		SUBLW	.6		; Max. modes
		BTFSC	STATUS,C
		GOTO	NextModeRet
		MOVLW	.0
		MOVWF	Mode
NextModeRet:
		MOVF	State,w
		SUBLW	_HeaterOffState
		BTFSS	STATUS,Z
		GOTO	NextModeRet1
		CALL	SetOffTimeout
		GOTO	NextModeRet2
NextModeRet1:
		MOVF	State,w
		SUBLW	_HeaterOnState
		BTFSS	STATUS,Z
		GOTO	NextModeRet2
		CALL	SetOnTimeout
NextModeRet2:
		RETURN

;--------------------------------------------------------------------
SetOffTimeout:
		MOVF	Mode,w
		SUBLW	.1
		BTFSS	STATUS,Z
		GOTO	SkipSetOff1
		CALL	SetMode1_Off_Timeout
		GOTO	SetOffRet
SkipSetOff1:
		MOVF	Mode,w
		SUBLW	.2
		BTFSS	STATUS,Z
		GOTO	SkipSetOff2
		CALL	SetMode2_Off_Timeout
		GOTO	SetOffRet
SkipSetOff2:
		MOVF	Mode,w
		SUBLW	.3
		BTFSS	STATUS,Z
		GOTO	SkipSetOff3
		CALL	SetMode3_Off_Timeout
		GOTO	SetOffRet
SkipSetOff3:
		MOVF	Mode,w
		SUBLW	.4
		BTFSS	STATUS,Z
		GOTO	SkipSetOff4
		CALL	SetMode4_Off_Timeout
		GOTO	SetOffRet

SkipSetOff4:
		MOVF	Mode,w
		SUBLW	.5
		BTFSS	STATUS,Z
		GOTO	SkipSetOff5
		CALL	SetMode5_Off_Timeout
		GOTO	SetOffRet

SkipSetOff5:
		MOVF	Mode,w
		SUBLW	.6
		BTFSS	STATUS,Z
		GOTO	SkipSetOff7
		CALL	SetMode6_Off_Timeout
		GOTO	SetOffRet
SkipSetOff7:
		CALL	SetMode0_Off_Timeout
SetOffRet:
		RETURN

;--------------------------------------------------------------------
SetOnTimeout:
		MOVF	Mode,w
		SUBLW	.1
		BTFSS	STATUS,Z
		GOTO	SkipSet1
		CALL	SetMode1_On_Timeout
		GOTO	SetOnRet
SkipSet1:
		MOVF	Mode,w
		SUBLW	.2
		BTFSS	STATUS,Z
		GOTO	SkipSet2
		CALL	SetMode2_On_Timeout
		GOTO	SetOnRet
SkipSet2:
		MOVF	Mode,w
		SUBLW	.3
		BTFSS	STATUS,Z
		GOTO	SkipSet3
		CALL	SetMode3_On_Timeout
		GOTO	SetOnRet
SkipSet3:
		MOVF	Mode,w
		SUBLW	.4
		BTFSS	STATUS,Z
		GOTO	SkipSet4
		CALL	SetMode4_On_Timeout
		GOTO	SetOnRet

SkipSet4:
		MOVF	Mode,w
		SUBLW	.5
		BTFSS	STATUS,Z
		GOTO	SkipSet5
		CALL	SetMode5_On_Timeout
		GOTO	SetOnRet

SkipSet5:
		MOVF	Mode,w
		SUBLW	.6
		BTFSS	STATUS,Z
		GOTO	SkipSet7
		CALL	SetMode6_On_Timeout
		GOTO	SetOnRet
SkipSet7:
		CALL	SetMode0_On_Timeout
SetOnRet:
		RETURN

;--------------------------------------------------------------------
HeaterOff:
		MOVLW	0
		MOVWF	Port_A
		RETURN

;--------------------------------------------------------------------
HeaterOn:
		MOVLW	1
		MOVWF	Port_A
		RETURN

;--------------------------------------------------------------------
LED_DisplayDigit:
		MOVWF	LED_Digit
;		MOVF	LED_Digit,w		; check for range
		SUBLW	LED_Table1_end-LED_Table1-1
		BTFSS	STATUS,C
		GOTO	LEDerror		;C=0 if (-)
		MOVF	LED_Digit,w
LEDok1:
		MOVWF	Offset
		CALL	LED1
		BTFSS	ElapsedTimeL,0
		IORLW	80h		; Set segment H
		MOVWF	_LED_Data
		RETURN	

LEDerror:	MOVLW	LED_Table1_end-LED_Table1-1 ;last value from table
		GOTO	LEDok1

LED1:
		MOVLW	LOW LED_Table1		;
		ADDWF	Offset,f		; Offset is [00..10h]
		MOVLW	HIGH LED_Table1
		BTFSC	STATUS,C
		ADDLW	1
		MOVWF	PCLATH
		MOVF	Offset,w		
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
		RETLW	B'01011100'		; 'o'	12
		RETLW	B'00111110'		; 'U'	13 Out of Range
LED_Table1_end:
_SpaceSign	EQU	10h			; ' '
_MinusSign	EQU	11h			; '-'
_O_Sign		EQU	12h			; 'o'
_U_Sign		EQU	13h			; 'U'

;--------------------------------------------------------------------------

;------- Update PortA based on memory mirror cell ------------
UpdatePortA:
		MOVWF	RAMportAtemp
		MOVF	RAMportA,w
		MOVWF	Port_A
		MOVF	RAMportAtemp,w
		RETURN

;---------------- Keyboard routine ---------------------
ButtonCheck:
		BTFSS	_KeyPort,_GetKey
		GOTO	Key1
;Key0
		MOVLW	0
;		BCF	MeasureFlag,_ButtonCurrentlyPressed
		GOTO	Key2
Key1:
		MOVLW	1
;		BSF	MeasureFlag,_ButtonCurrentlyPressed
;		BSF	MeasureFlag,_ButtonPressed		; should be reset manually
Key2:
		IORLW	0
		RETURN

;------------------ Clear Elapsed Time --------------------------
ClearElapsedTime:
		CLRF	ElapsedTimeL
		CLRF	ElapsedTimeH
		CLRF	ElapsedTimeG
		RETURN

;-------------------------- Set timeout --------------------------
SetMode0_On_Timeout:
		MOVLW	_Mode0_On_TimeoutG
		MOVWF	TimeoutG
		MOVLW	_Mode0_On_TimeoutH
		MOVWF	TimeoutH
		MOVLW	_Mode0_On_TimeoutL
		MOVWF	TimeoutL
		RETURN

;-------------------------- Set timeout --------------------------
SetMode0_Off_Timeout:
		MOVLW	_Mode0_Off_TimeoutG
		MOVWF	TimeoutG
		MOVLW	_Mode0_Off_TimeoutH
		MOVWF	TimeoutH
		MOVLW	_Mode0_Off_TimeoutL
		MOVWF	TimeoutL
		RETURN

;-------------------------- Set timeout --------------------------
SetMode1_On_Timeout:
		MOVLW	_Mode1_On_TimeoutG
		MOVWF	TimeoutG
		MOVLW	_Mode1_On_TimeoutH
		MOVWF	TimeoutH
		MOVLW	_Mode1_On_TimeoutL
		MOVWF	TimeoutL
		RETURN

;-------------------------- Set timeout --------------------------
SetMode1_Off_Timeout:
		MOVLW	_Mode1_Off_TimeoutG
		MOVWF	TimeoutG
		MOVLW	_Mode1_Off_TimeoutH
		MOVWF	TimeoutH
		MOVLW	_Mode1_Off_TimeoutL
		MOVWF	TimeoutL
		RETURN

;-------------------------- Set timeout --------------------------
SetMode2_On_Timeout:
		MOVLW	_Mode2_On_TimeoutG
		MOVWF	TimeoutG
		MOVLW	_Mode2_On_TimeoutH
		MOVWF	TimeoutH
		MOVLW	_Mode2_On_TimeoutL
		MOVWF	TimeoutL
		RETURN

;-------------------------- Set timeout --------------------------
SetMode2_Off_Timeout:
		MOVLW	_Mode2_Off_TimeoutG
		MOVWF	TimeoutG
		MOVLW	_Mode2_Off_TimeoutH
		MOVWF	TimeoutH
		MOVLW	_Mode2_Off_TimeoutL
		MOVWF	TimeoutL
		RETURN

;-------------------------- Set timeout --------------------------
SetMode3_On_Timeout:
		MOVLW	_Mode3_On_TimeoutG
		MOVWF	TimeoutG
		MOVLW	_Mode3_On_TimeoutH
		MOVWF	TimeoutH
		MOVLW	_Mode3_On_TimeoutL
		MOVWF	TimeoutL
		RETURN

;-------------------------- Set timeout --------------------------
SetMode3_Off_Timeout:
		MOVLW	_Mode3_Off_TimeoutG
		MOVWF	TimeoutG
		MOVLW	_Mode3_Off_TimeoutH
		MOVWF	TimeoutH
		MOVLW	_Mode3_Off_TimeoutL
		MOVWF	TimeoutL
		RETURN

;-------------------------- Set timeout --------------------------
SetMode4_On_Timeout:
		MOVLW	_Mode4_On_TimeoutG
		MOVWF	TimeoutG
		MOVLW	_Mode4_On_TimeoutH
		MOVWF	TimeoutH
		MOVLW	_Mode4_On_TimeoutL
		MOVWF	TimeoutL
		RETURN

;-------------------------- Set timeout --------------------------
SetMode4_Off_Timeout:
		MOVLW	_Mode4_Off_TimeoutG
		MOVWF	TimeoutG
		MOVLW	_Mode4_Off_TimeoutH
		MOVWF	TimeoutH
		MOVLW	_Mode4_Off_TimeoutL
		MOVWF	TimeoutL
		RETURN

;-------------------------- Set timeout --------------------------
SetMode5_On_Timeout:
		MOVLW	_Mode5_On_TimeoutG
		MOVWF	TimeoutG
		MOVLW	_Mode5_On_TimeoutH
		MOVWF	TimeoutH
		MOVLW	_Mode5_On_TimeoutL
		MOVWF	TimeoutL
		RETURN

;-------------------------- Set timeout --------------------------
SetMode5_Off_Timeout:
		MOVLW	_Mode5_Off_TimeoutG
		MOVWF	TimeoutG
		MOVLW	_Mode5_Off_TimeoutH
		MOVWF	TimeoutH
		MOVLW	_Mode5_Off_TimeoutL
		MOVWF	TimeoutL
		RETURN

;-------------------------- Set timeout --------------------------
SetMode6_On_Timeout:
		MOVLW	_Mode6_On_TimeoutG
		MOVWF	TimeoutG
		MOVLW	_Mode6_On_TimeoutH
		MOVWF	TimeoutH
		MOVLW	_Mode6_On_TimeoutL
		MOVWF	TimeoutL
		RETURN

;-------------------------- Set timeout --------------------------
SetMode6_Off_Timeout:
		MOVLW	_Mode6_Off_TimeoutG
		MOVWF	TimeoutG
		MOVLW	_Mode6_Off_TimeoutH
		MOVWF	TimeoutH
		MOVLW	_Mode6_Off_TimeoutL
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


;++++++++++++++++++++++++++++++++++++++++++++++++++++++



		END

