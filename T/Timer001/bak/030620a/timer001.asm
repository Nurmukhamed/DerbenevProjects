; Date: 2003-0620
;------- Project 'TIMER001' -------
; Status: initial

#define CLOCK	D'7372800'
#define	PIC16F819	1
#define DEBUG	0


				TITLE	"PROJECT"
				LIST P=16F819
#include <p16f819.inc>        ; processor specific variable definitions
	__CONFIG _CP_OFF & _MCLR_OFF & _PWRTE_ON & _WDT_ON & _HS_OSC & _DEBUG_OFF & _WRT_ENABLE_OFF & _CPD_OFF & _LVP_OFF & _BODEN_ON
;	__CONFIG _CP_ALL & _WDT_ON & _BODEN_OFF & _PWRTE_ON & _LP_OSC & _MCLRE_ON & _LVP_OFF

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
#if 0
; test
		MOVLW	0x00
aaa:
		CLRWDT
		CALL	DecBCD
		goto	aaa
#endif

				CALL	SetInitState
;--------------------------------------------------------------------
#if CLOCK!=D'7372800'
	ERROR	"Unsupported clock speed"
#else
; 1 program loop should be 4096 cycles (1/256th of a second)
; in Countdown mode
#endif
MainCycle:
				CLRWDT
				CALL	Branch
				GOTO	MainCycle

;--------------------------------------------------------------------
; Fixed Timing: 14 cycles (Not incl. CALL)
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
_CountdownState			EQU	0x02
				GOTO	CountdownState		; 2
_AutoStop			EQU	0x03
				GOTO	AutoStopState		; 3
_ManualStop			EQU	0x04
				GOTO	ManualStopState		; 4
BranchTable1_End		EQU	$
_NumberOfStates			EQU	BranchTable1_End-Branch_Table1
BranchError:		
; System error
				MOVLW	_BranchError	; error code
				GOTO	CriticalError

;--------------------------------------------------------------------
SetInitState:
				MOVLW	_InitState
;--------------------------------------------------------------------
SetState:
				MOVWF	State
				RETURN
;--------------------------------------------------------------------
InitState:
				MOVLW	_DefaultMinutesValue
				MOVWF	MinutesValue
;
				CALL	InitButton0
; change state
				MOVLW	_WaitStartState
				CALL	SetState
				RETURN
;--------------------------------------------------------------------
WaitStartState:
				MOVF	MinutesValue,w
				CALL	SetScreenHex

		CALL	HW_ButtonCheck
		ANDLW	(1<<_StartButton)
		BCF	Digit0,_NotSegH
		BTFSS	STATUS,Z
		BSF	Digit0,_NotSegH

				CALL	LED_Refresh	; 50
;
; wait for button 0 to be pressed
#if 0
				CALL	CheckButton0
				BTFSS	Button0_Flags,_ButtonPressed
				GOTO	WaitStartState01
#endif
; change state
;				MOVLW	_CountdownState
;				CALL	SetState
;				GOTO	WaitStartStateRet
WaitStartState01:
; continue
				GOTO	WaitStartStateRet
WaitStartStateRet:
				RETURN
;--------------------------------------------------------------------
CountdownState:
				CALL	GetSym_Minus
				MOVWF	Digit1
				MOVWF	Digit0
				CLRWDT
				CALL	LED_Refresh	; 50
				RETURN
;--------------------------------------------------------------------
AutoStopState:
				CALL	LED_Refresh	; 50
				RETURN
;--------------------------------------------------------------------
ManualStopState:
				CALL	LED_Refresh	; 50
				RETURN

;--------------------------------------------------------------------
#include	"bcd_msc.asm"

;--------------------------------------------------------------------
#include	"butt_one.asm"

;--------------------------------------------------------------------
IntHandle:
				CLRF	INTCON
				RETFIE

;--------------------------------------------------------------------
ResetTime:
				CLRF	BCD_Minutes
				CLRF	BCD_Seconds
				CLRF	BCD_SecondsH
				RETURN

;--------------------------------------------------------------------
; in: W: value
; out: Digit1 (High), Digit0 (Low)
SetScreenHex:
				MOVWF	HexValue
				SWAPF	HexValue,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	Digit1
				MOVF	HexValue,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	Digit0
				MOVF	HexValue,w	; restore w
				RETURN

;--------------------------------------------------------------------
CriticalError:
				MOVWF	ErrorCode

				SWAPF	ErrorCode,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	Digit0
				MOVF	ErrorCode,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	Digit1
CriticalError01:
				CLRWDT
				CALL	LED_Refresh
				GOTO	CriticalError01

;--------------------------------------------------------------------
#include	"led7seg.asm"
;--------------------------------------------------------------------
;#include	"refresh.asm"
;--------------------------------------------------------------------
;LED_RefreshSample:
;			CALL	LED_Refresh
;			GOTO	LED_RefreshSample

;--------------------------------------------------------------------
; Used memory:
; RefreshCounter

;--------------------------------------------------------------------
_MaxRefreshValue		EQU	0x1	; 0,1
; initialize counter
				CLRF	RefreshCounter
;--------------------------------------------------------------------
; Timing: 50
LED_Refresh:
				INCF	RefreshCounter,w
				SUBLW	_MaxRefreshValue
				BTFSS	STATUS,C
				MOVLW	_MaxRefreshValue
				SUBLW	_MaxRefreshValue
				MOVWF	RefreshCounter

				ADDLW	LOW RefreshTable
				MOVWF	Offset
				MOVLW	HIGH RefreshTable
				BTFSC	STATUS,C
				ADDLW	1
				MOVWF	PCLATH
				MOVF	Offset,w		
				MOVWF	PCL			; load computed offset in PCL
;--------------------------------------------------------------------
RefreshTable:
; deselect all
				GOTO	Refresh0
				GOTO	Refresh1
RefreshTableEnd:
;--------------------------------------------------------------------
Refresh0:
; deselect all
				MOVLW	(1<<_NotSelect0)|(1<<_NotSelect1)
				IORWF	RAMportA,f
				CALL	UpdatePortA
; update digit
				MOVF	Digit0,w
				MOVWF	RAMportB
				CALL	UpdatePortB
; select
				BCF	RAMportA,_NotSelect0
				CALL	UpdatePortA
				RETURN
;--------------------------------------------------------------------
Refresh1:
; deselect all
				MOVLW	(1<<_NotSelect0)|(1<<_NotSelect1)
				IORWF	RAMportA,f
				CALL	UpdatePortA
; update digit
				MOVF	Digit1,w
				MOVWF	RAMportB
				CALL	UpdatePortB
; select
				BCF	RAMportA,_NotSelect1
				CALL	UpdatePortA
				RETURN

;--------------------------------------------------------------------
; Timing: 8
UpdatePortA:
				MOVWF	RAMportAtemp
				MOVF	RAMportA,w
				MOVWF	PORTA
				MOVF	RAMportAtemp,w
				RETURN
;--------------------------------------------------------------------
; Timing: 8
UpdatePortB:
				MOVWF	RAMportBtemp
				MOVF	RAMportB,w
				MOVWF	PORTB
				MOVF	RAMportBtemp,w
				RETURN
;--------------------------------------------------------------------
PowerOnInit:
; init ports
				MOVLW	(1<<_NotSelect0)|(1<<_NotSelect1)
				MOVWF	RAMportA
				MOVWF	PORTA
				MOVLW	(1<<_NotSegA)|(1<<_NotSegB)|(1<<_NotSegC)|(1<<_NotSegD)|(1<<_NotSegE)|(1<<_NotSegF)|(1<<_NotSegG)|(1<<_NotSegH)
				MOVWF	RAMportB
				MOVWF	PORTB
; Set Bank 0 (00h-7fh)
				BCF	STATUS,RP1
				BCF	STATUS,RP0
#if PIC16F819
; Set PORTA to digital operations
				BSF	STATUS,RP0
				MOVLW	(1<<ADFM)|(1<<PCFG2)|(1<<PCFG1)
				MOVWF	ADCON1	& 0x7F
				BCF	STATUS,RP0
#endif
; Set Bank 1 (80h -ffh)
				BSF	STATUS,RP0
				MOVLW	_Init_A
				MOVWF	PORTA	; TRISA		; Set data direction for PORTA
				MOVLW	_Init_B
				MOVWF	PORTB	; TRISB		; Set data direction for PORTB
				BCF	STATUS,RP0
				RETURN
;--------------------------------------------------------------------

				END
