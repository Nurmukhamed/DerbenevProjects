; Date: 2002-1206
;------- Project 'EXP' -------
; Status: initial

#define CLOCK	D'4000000'
#define DEBUG	0
#define PIC16F870	1

			TITLE	"PROJECT"
			LIST P=16F870
#include <p16F870.inc>        ; processor specific variable definitions
	__CONFIG _CP_ALL & _XT_OSC & _WDT_OFF & _DEBUG_OFF & _WRT_ENABLE_OFF & _CPD_OFF & _LVP_OFF & _BODEN_OFF & _PWRTE_ON

			INCLUDE	"ram.asm"
			INCLUDE	"pins.asm"
			INCLUDE "const.asm"

			ORG	0000h

			GOTO	Start		; 0000
			NOP			; 0001
			NOP			; 0002
			NOP			; 0003
			GOTO	IntHandle	; 0004

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit
;			CALL	DisableOut
		MOVLW	_InitState
		CALL	SetState
#if 1
	CALL	EnableOut
;aa0:
;	CLRWDT
;	CALL	Branch
;	GOTO	aa0

	CALL	ResetTime
	CALL	SetScreen
aaa:
	CLRWDT
	CALL	RefreshScreen
;	goto	aaa

;	CALL	DecTime

		CALL	HW_ButtonCheck
		MOVWF	temp
		BTFSS	temp,_PlusButton
		BSF	Digit0,7
		BTFSC	temp,_PlusButton
		BCF	Digit0,7

		BTFSS	temp,_StartButton
		BSF	Digit2,7
		BTFSC	temp,_StartButton
		BCF	Digit2,7
	goto	aaa
#endif
				CLRF	CycleCounter
#if CLOCK!=D'4000000'
	ERROR	"Different clock speed"
#endif
;--------------------------------------------------------------------
; this cycle should be 1000mks=0.001sec in RunningState
MainCycle:
				CLRWDT
				CALL	Branch		; 217 in RunningState
				CALL	RefreshScreen	; 56

;<< Timing: 191
				INCF	CycleCounter,f
				MOVLW	D'10'		; resolution is 0.01sec =0.001*1-
				SUBWF	CycleCounter,w
				BTFSS	STATUS,Z
				GOTO	MainCycle00
				CLRF	CycleCounter
; Check if Running
				MOVLW	_RunningState
				SUBWF	State,w
				BTFSS	STATUS,Z
				GOTO	MainCycle01
				NOP
				CALL	DecTime			; 178
				GOTO	MainCycle02
MainCycle00:
				NOP
				GOTO	$+1
				GOTO	$+1
MainCycle01:
				CALL	NoDecTime		; 178
				GOTO	MainCycle02
MainCycle02:
;>>

			CALL	Delay533
				GOTO	MainCycle

;--------------------------------------------------------------------
; 533
Delay533:
				MOVLW	D'52'
				MOVWF	DelayVal01
DelayNN_01:
				GOTO	$+1
				GOTO	$+1
				GOTO	$+1
				NOP
				DECFSZ	DelayVal01,f
				GOTO	DelayNN_01
				NOP

				GOTO	$+1
				GOTO	$+1
				GOTO	$+1
				NOP

				RETURN

;--------------------------------------------------------------------
; Fixed Timing: 17 cycles (including CALL)
Branch:
				MOVLW	_NumberOfStates
				SUBWF	State,w			; W:=State-nn
				BTFSC	STATUS,C
				GOTO	BranchError		; C=0 if (-)
				MOVF	State,w
				MOVWF	Offset

				MOVLW	LOW Branch_Table1		;
				ADDWF	Offset,f		; Offset is [00..10h]
				MOVLW	HIGH Branch_Table1
				BTFSC	STATUS,C
				ADDLW	1
				MOVWF	PCLATH
				MOVF	Offset,w		
				MOVWF	PCL			; load computed offset in PCL
Branch_Table1:
_InitState			EQU	0x00
				GOTO	InitState		; 0
_WaitStartState			EQU	0x01
				GOTO	WaitStartState		; 1
_RunningState			EQU	0x02
				GOTO	RunningState		; 2
_StoppedState			EQU	0x03
				GOTO	StoppedState		; 3
BranchTable1_End		EQU	$
_NumberOfStates			EQU	BranchTable1_End-Branch_Table1
BranchError:		
; System error
				MOVLW	_BranchError	; error code
				GOTO	CriticalError
;--------------------------------------------------------------------
SetState:
				MOVWF	State
				RETURN

;--------------------------------------------------------------------
InitState:
; reset time
				CALL	ResetTime
; reset button flags
				BCF	ButtonFlags,_StartButtonPressed
				BCF	ButtonFlags,_PlusButtonPressed
				BCF	ButtonFlags,_MinusButtonPressed

				CLRF	FuncValueH
				CLRF	FuncValueL
				BCF	Flag,_FuncResult

; change state
				MOVLW	_WaitStartState
				CALL	SetState
				RETURN

;--------------------------------------------------------------------
WaitStartState:
				CALL	SetScreen

				CALL	HW_ButtonCheck
				MOVWF	temp
				BTFSS	temp,_StartButton
				GOTO	WaitStartState01
;
				BSF	ButtonFlags,_StartButtonPressed
				MOVLW	_RunningState
				CALL	SetState
				GOTO	WaitStartStateRet
WaitStartState01:
				GOTO	WaitStartStateRet
WaitStartStateRet:
				RETURN

;--------------------------------------------------------------------
RunningState:
				RETURN

;--------------------------------------------------------------------
StoppedState:
				RETURN

;--------------------------------------------------------------------
Delay11:			GOTO	$+1
Delay09:			NOP
				GOTO	$+1
Delay06:			GOTO	$+1
Delay04:			RETURN

;--------------------------------------------------------------------
; Timing: 127 (incl.CALL)
SetScreen:
				MOVF	BCD_SecondsL,w
				ANDLW	0x0F
				CALL	LED_DisplayDigit
				MOVWF	Digit0

				SWAPF	BCD_SecondsL,w
				ANDLW	0x0F
				CALL	LED_DisplayDigit
				MOVWF	Digit1

				MOVF	BCD_SecondsH,w
				ANDLW	0x0F
				CALL	LED_DisplayDigit
				MOVWF	Digit2

				SWAPF	BCD_SecondsH,w
				ANDLW	0x0F
				CALL	LED_DisplayDigit
				MOVWF	Digit3
				RETURN

;--------------------------------------------------------------------
ResetTime:
				MOVLW	0x00
				MOVWF	BCD_SecondsL
				MOVWF	BCD_SecondsH
				RETURN

;--------------------------------------------------------------------
; Timing: 178 (Including CALL)
NoIncTime:
				MOVLW	D'17'
				MOVWF	DelayVal02
NoIncTime01:
				GOTO	$+1
				GOTO	$+1
				GOTO	$+1
				NOP
				DECFSZ	DelayVal02,f
				GOTO	NoIncTime01
				NOP
				GOTO	$+1
				RETURN

;--------------------------------------------------------------------
; Timing: 178 (Including CALL)
IncTime:
; increment SecondsL
				MOVF	BCD_SecondsL,w
				CALL	IncBCD			; 36
				MOVWF	BCD_SecondsL
				MOVLW	0x00	; 
				SUBWF	BCD_SecondsL,w
				BTFSS	STATUS,Z
				GOTO	IncTimeRet
; increment SecondsH
				MOVF	BCD_SecondsH,w
				CALL	IncBCD			; 36
				MOVWF	BCD_SecondsH
;				MOVLW	0x60	; 
;				SUBWF	BCD_Minutes,w
;				BTFSS	STATUS,Z
;				GOTO	IncTimeRet
; increment Hours
				GOTO	IncTimeRet
IncTimeRet:
				RETURN
;--------------------------------------------------------------------
; increment W as BCD value
; Timing: 36 (including CALL)
IncBCD:
				MOVWF	temp
; check range
; L
				MOVLW	0x0F
				ANDWF	temp,w
				SUBLW	0x09
				BTFSS	STATUS,C
				GOTO	BCD_RangeError
; check H
				SWAPF	temp,w
				ANDLW	0x0F
				SUBLW	0x09
				BTFSS	STATUS,C
				GOTO	BCD_RangeError
; valid range (0..9)
				INCF	temp,f
				MOVLW	0x0F
				ANDWF	temp,w
				SUBLW	0x0A
				BTFSS	STATUS,Z
				GOTO	IncBCD_01
; overflow
				MOVLW	0xF0
				ANDWF	temp,f
				MOVLW	0x10
				ADDWF	temp,f
; check
				SWAPF	temp,w
				ANDLW	0x0F
				SUBLW	0x0A
				BTFSS	STATUS,Z
				GOTO	IncBCD_02
; overflow
				MOVLW	0x0F
				ANDWF	temp,f
				GOTO	IncBCD_03
IncBCD_01:
				NOP
				GOTO	$+1
				GOTO	$+1
				GOTO	$+1
				GOTO	$+1
				GOTO	$+1
				GOTO	IncBCD_Ret
IncBCD_02:
				NOP
				GOTO	$+1
IncBCD_03:
				NOP
IncBCD_Ret:
				MOVF	temp,w
				RETURN

;--------------------------------------------------------------------
IntHandle:
				CLRF	INTCON
				RETFIE

;--------------------------------------------------------------------
; Timing: 56 (including CALL)
RefreshScreen:
			INCF	RefreshCounter,f
			MOVLW	D'4'	; number of digits
			SUBWF	RefreshCounter,w
			BTFSC	STATUS,Z
			CLRF	RefreshCounter

			MOVF	RefreshCounter,w
			MOVWF	Offset
			SUBLW	D'3'
			BTFSS	STATUS,C
			GOTO	SelectNone
			MOVLW	LOW Select_Table1		;
			ADDWF	Offset,f		; Offset is [00..10h]
			MOVLW	HIGH Select_Table1
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	Offset,w		
			MOVWF	PCL			; load computed offset in PCL
Select_Table1:
			GOTO	Refresh0
			GOTO	Refresh1
			GOTO	Refresh2
			GOTO	Refresh3
Refresh0:
			CALL	SelectNone
			MOVF	Digit0,w
			MOVWF	PORTB
			CALL	Select0
			RETURN
Refresh1:
			CALL	SelectNone
			MOVF	Digit1,w
			MOVWF	PORTB
			CALL	Select1
			RETURN
Refresh2:
			CALL	SelectNone
			MOVF	Digit2,w
			MOVWF	PORTB
			CALL	Select2
			RETURN
Refresh3:
			CALL	SelectNone
			MOVF	Digit3,w
			MOVWF	PORTB
			CALL	Select3
			RETURN

SelectNone:
			MOVLW	(1<<_NotSelect0)|(1<<_NotSelect1)|(1<<_NotSelect2)|(1<<_NotSelect3)
			IORWF	RAMportA,f
			CALL	UpdatePortA
			RETURN
Select0:
			MOVLW	(1<<_NotSelect1)|(1<<_NotSelect2)|(1<<_NotSelect3)
			IORWF	RAMportA,f
			BCF	RAMportA,_NotSelect0
			CALL	UpdatePortA
			RETURN
Select1:
			MOVLW	(1<<_NotSelect0)|(1<<_NotSelect2)|(1<<_NotSelect3)
			IORWF	RAMportA,f
			BCF	RAMportA,_NotSelect1
			CALL	UpdatePortA
			RETURN
Select2:
			MOVLW	(1<<_NotSelect0)|(1<<_NotSelect1)|(1<<_NotSelect3)
			IORWF	RAMportA,f
			BCF	RAMportA,_NotSelect2
			CALL	UpdatePortA
			RETURN
Select3:
			MOVLW	(1<<_NotSelect0)|(1<<_NotSelect1)|(1<<_NotSelect2)
			IORWF	RAMportA,f
			BCF	RAMportA,_NotSelect3
			CALL	UpdatePortA
			RETURN

;--------------------------------------------------------------------
DecTime:
				RETURN

;--------------------------------------------------------------------
NoDecTime:
				RETURN

;--------------------------------------------------------------------
EnableOut:
				BCF	RAMportA,_NotEnableOut
				RETURN

;--------------------------------------------------------------------
DisableOut:
				BSF	RAMportA,_NotEnableOut
				RETURN

;--------------------------------------------------------------------
BCD_RangeError:
				MOVLW	_BCD_RangeError
				GOTO	CriticalError
;--------------------------------------------------------------------
CriticalError:
				MOVWF	ErrorCode
				MOVLW	0x0E
				CALL	LED_DisplayDigit
				MOVWF	Digit3
				MOVLW	_SpaceSign
				CALL	LED_DisplayDigit
				MOVWF	Digit2
; Display ErrorCode as hex
				SWAPF	ErrorCode,w
				ANDLW	0x0F
				CALL	LED_DisplayDigit
				MOVWF	Digit1
				MOVF	ErrorCode,w
				ANDLW	0x0F
				CALL	LED_DisplayDigit
				MOVWF	Digit0
CriticalError1:
				CLRWDT
				CALL	RefreshScreen
				GOTO	CriticalError1

;--------------------------------------------------------------------
LED_DisplayDigit:
			MOVWF	LED_Digit
			SUBLW	LED_Table1_end-LED_Table1-1
			BTFSS	STATUS,C
			GOTO	LEDerror		;C=0 if (-)
			MOVF	LED_Digit,w
LEDok1:
			MOVWF	Offset
			CALL	LED1
			RETURN	

LEDerror:		MOVLW	LED_Table1_end-LED_Table1-1 ;last value from table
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
#if 1
			RETLW	B'00111111'^0xFF		; 0	00
			RETLW	B'00000110'^0xFF		; 1	01
			RETLW	B'01011011'^0xFF		; 2	02
			RETLW	B'01001111'^0xFF		; 3	03
			RETLW	B'01100110'^0xFF		; 4	04
			RETLW	B'01101101'^0xFF		; 5	05
			RETLW	B'01111101'^0xFF		; 6	06
			RETLW	B'00100111'^0xFF		; 7	07
			RETLW	B'01111111'^0xFF		; 8	08
			RETLW	B'01101111'^0xFF		; 9	09
			RETLW	B'01110111'^0xFF		; A	0A
			RETLW	B'01111100'^0xFF		; b	0B
			RETLW	B'00111001'^0xFF		; C	0C
			RETLW	B'01011110'^0xFF		; d	0D
			RETLW	B'01111001'^0xFF		; e	0E
			RETLW	B'01110001'^0xFF		; f	0F
GetSym_Space:		RETLW	B'00000000'^0xFF		; ' '	10
GetSym_Minus:		RETLW	B'01000000'^0xFF		; '-'	11
			RETLW	B'01100011'^0xFF		; 'o' (upper)	12
			RETLW	B'00111110'^0xFF		; 'U'	13 Out of Range
#else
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
			RETLW	B'01100011'		; 'o' (upper)	12
			RETLW	B'00111110'		; 'U'	13 Out of Range
#endif
LED_Table1_end:
_SpaceSign		EQU	10h			; ' '
_MinusSign		EQU	11h			; '-'
_O_Sign			EQU	12h			; 'o'
_U_Sign			EQU	13h			; 'U'

;--------------------------------------------------------------------
; Timing: 7 (including CALL)
HW_ButtonCheck:
			MOVLW	0xFF
			XORWF	PORTC,w
			ANDLW	(1<<_PlusButton)|(1<<_MinusButton)|(1<<_StartButton)
; 1 if a button is pressed
			RETURN

;--------------------------------------------------------------------
UpdatePortA:
			MOVWF	RAMportAtemp
			MOVF	RAMportA,w
			MOVWF	PORTA
			MOVF	RAMportAtemp,w
			RETURN
;--------------------------------------------------------------------
UpdatePortB:
			MOVWF	RAMportBtemp
			MOVF	RAMportB,w
			MOVWF	PORTB
			MOVF	RAMportBtemp,w
			RETURN

;--------------------------------------------------------------------
PowerOnInit:

; Set Bank 0 (00h-7fh)
			BCF	STATUS,RP1
			BCF	STATUS,RP0
; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
; set operating mode for PORTA - digital operations
			MOVLW	(1<<PCFG2)|(1<<PCFG1)
			MOVWF	ADCON1
			MOVLW	_Init_A
			MOVWF	PORTA	; TRISA		; Set data direction for PORTA
			MOVLW	_Init_B
			MOVWF	PORTB	; TRISB		; Set data direction for PORTB
			MOVLW	_Init_C
			MOVWF	PORTC	; TRISC		; Set data direction for PORTC
			BCF	STATUS,RP0

			CLRF	RAMportA
			CLRF	RAMportB
			CLRF	RAMportC
			RETURN

;--------------------------------------------------------------------
			END
