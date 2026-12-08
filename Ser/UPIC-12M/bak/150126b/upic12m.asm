; Date: 2015-0126
;------- Project 'Ser\UPIC12M' -------
; Status: Initial

#define CLOCK	D'8000000'
#define	PIC18F252	1
#define DEBUG	0


			TITLE	"PROJECT"
			LIST P=18F252

#include <p18f252.inc>        ; processor specific variable definitions
#define _NEXT_CMD       4       ; length of GOTO instruction for PIC18
#define _NEXT_CMD_REL   2       ; length of BRA instruction for PIC18

                CONFIG  OSC=HS
                CONFIG  PWRT=OFF
;                CONFIG  BOR=OFF
                CONFIG  BOR=ON
                CONFIG  BORV=20
		CONFIG	CCP2MUX = OFF

                CONFIG  WDT=ON
		CONFIG	WDTPS=128

		CONFIG	STVR=ON

                CONFIG  LVP=OFF

                CONFIG  CP0=OFF
                CONFIG  CP1=OFF
                CONFIG  CP2=OFF
                CONFIG  CP3=OFF
                CONFIG  CPB=OFF
		CONFIG	CPD=OFF

                CONFIG  WRT0=OFF
                CONFIG  WRT1=OFF
                CONFIG  WRT2=OFF
                CONFIG  WRT3=OFF
                CONFIG  WRTB=OFF
                CONFIG  WRTC=OFF
                CONFIG  WRTD=OFF

			INCLUDE	"ram.asm"
			INCLUDE	"pins.asm"
			INCLUDE "const.asm"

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
;--------------------------------------------------------------------

			ORG	0000h

			GOTO	Start		; 0000

;--------------------------------------------------------------------
; High priority interrupt vector
; This code will start executing when a high priority interrupt occurs or
; when any interrupt occurs if interrupt priorities are not enabled.

		ORG	0x0008

		bra	HighInt		;go to high priority interrupt routine

;--------------------------------------------------------------------
; Low priority interrupt vector and routine
; This code will start executing when a low priority interrupt occurs.
; This code can be removed if low priority interrupts are not used.

		ORG	0x0018

		movff	STATUS,STATUS_TEMP	;save STATUS register
		movff	WREG,WREG_TEMP		;save working register
		movff	BSR,BSR_TEMP		;save BSR register

;	*** low priority interrupt code goes here ***


		movff	BSR_TEMP,BSR		;restore BSR register
		movff	WREG_TEMP,WREG		;restore working register
		movff	STATUS_TEMP,STATUS	;restore STATUS register
		retfie

;--------------------------------------------------------------------
; High priority interrupt routine
; The high priority interrupt code is placed here to avoid conflicting with
; the low priority interrupt vector.

HighInt:

;	*** high priority interrupt code goes here ***


		retfie	FAST

;--------------------------------------------------------------------
; Main program
Start:
			CALL	PowerOnInit
			CALL	ProcessActLED_Init
			CALL	LED_RefreshInit
			CALL	SetActLED_Ready
			CALL	MainProcessInit
			CALL	InitBTN_Button

; TEST
	MOVLW	0x00
	CALL	GetLED_Digit
	MOVWF	LED_Digit0
	MOVLW	0x01
	CALL	GetLED_Digit
	MOVWF	LED_Digit1
	MOVLW	0x02
	CALL	GetLED_Digit
	MOVWF	LED_Digit2
	MOVLW	0x03
	CALL	GetLED_Digit
	MOVWF	LED_Digit3
	MOVLW	0x04
	CALL	GetLED_Digit
	MOVWF	LED_Digit4

	
	MOVLW	_TestError
	GOTO	CriticalErrorReboot

;--------------------------------------------------------------------
MainCycle:
			CLRWDT
			CALL	ProcessActLED
			CALL	LED_Refresh
			CALL	MainProcess
			GOTO	MainCycle

;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
CriticalErrorReboot:
			MOVWF	ErrorCode

			CALL	StopTMR0

			MOVLW	_MinusSign
			CALL	GetLED_Digit
			MOVWF	LED_Digit0
			MOVWF	LED_Digit1

			MOVLW	0x0E
			CALL	GetLED_Digit
			MOVWF	LED_Digit4

			SWAPF	ErrorCode,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	LED_Digit3
			MOVF	ErrorCode,w
			ANDLW	0x0F		
			CALL	GetLED_Digit
			MOVWF	LED_Digit2
CriticalErrorRebootLoop:
			CALL	CheckBTN_Button
			BTFSC	BTN_ButtonFlags,_ButtonCurrentlyPressed
			BRA	CriticalErrorRebootRet
			CALL	ProcessActLED
			CALL	LED_Refresh
			BRA	CriticalErrorRebootLoop

CriticalErrorRebootRet:
			RESET

;--------------------------------------------------------------------
MainProcessInit:
				MOVLW	_MainInitState
				GOTO	SetMainProcessState

;--------------------------------------------------------------------
MainProcess:
                                MOVLW   _NumberOfMainProcessStates
                                SUBWF   MainProcessState,w                       ; W:=State-nn
                                BTFSC   STATUS,C
                                GOTO    MainProcessBranchError          ; C=0 if (-)
                                MOVF    MainProcessState,w
                                MOVWF   MainProcessOffsetL
                                CLRF    MainProcessOffsetH
#if _NEXT_CMD==4
; multiply by 4
                                BCF     STATUS,C
                                RLCF    MainProcessOffsetL,f
                                RLCF    MainProcessOffsetH,f
                                RLCF    MainProcessOffsetL,f
                                RLCF    MainProcessOffsetH,f
#else
                ERROR
#endif
                                MOVLW   LOW MainProcessBranchTable		;
                                ADDWF   MainProcessOffsetL,f       		;
                                MOVLW   HIGH MainProcessBranchTable
                                ADDWFC  MainProcessOffsetH,w
                                MOVWF   PCLATH
                                MOVF    MainProcessOffsetL,w             
                                MOVWF   PCL                     ; load computed offset in PCL
MainProcessBranchTable:
_MainInitState                  EQU     ($-MainProcessBranchTable)/_NEXT_CMD	; 0
                                GOTO    MainInitState                            
_MainResetByButtonState	        EQU     ($-MainProcessBranchTable)/_NEXT_CMD	; 1
                                GOTO    MainResetByButtonState
_MainCheckDirectionState        EQU     ($-MainProcessBranchTable)/_NEXT_CMD	; 1
                                GOTO    MainCheckDirectionState                 
_MainDirectionLeftState		EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 2
				GOTO	MainDirectionLeftState
_MainDirectionRightState	EQU	($-MainProcessBranchTable)/_NEXT_CMD	; 3
				GOTO	MainDirectionLeftState
MainProcessBranchTableEnd       EQU     $
_NumberOfMainProcessStates      EQU     (MainProcessBranchTableEnd-MainProcessBranchTable)/_NEXT_CMD
MainProcessBranchError:         
; System error
	                        MOVLW   _MainProcessBranchError ; error code
	                        GOTO    CriticalErrorReboot
;--------------------------------------------------------------------
SetMainProcessState:
	                        MOVWF   MainProcessState
	                        RETURN

;--------------------------------------------------------------------
MainInitState:
				CALL	InitTMR0
				CALL	ResetTMR0
				CALL	ClearPulseCounter

				CALL	ResetCounterValue
;		CALL	DisplayTMR0
		CALL	DisplayPulseCounterHex

				MOVLW	_MainCheckDirectionState
				CALL	SetMainProcessState
				RETURN
;--------------------------------------------------------------------
MainResetByButtonStateInit:
				MOVLW	_MainResetByButtonState
				CALL	SetMainProcessState
				RETURN

;--------------------------------------------------------------------
MainResetByButtonState:

				CALL	ResetCounterValue
				CALL	ResetTMR0
				CALL	ClearPulseCounter

;		CALL	DisplayTMR0
		CALL	DisplayPulseCounterHex


				CALL	CheckBTN_Button
				BTFSC	BTN_ButtonFlags,_ButtonCurrentlyPressed
				BRA	MainResetByButtonStateRet

				MOVLW	_MainCheckDirectionState
				CALL	SetMainProcessState
MainResetByButtonStateRet:
				RETURN

;--------------------------------------------------------------------
MainCheckDirectionState:
				CALL	CheckDirection
				MOVLW	_MainDirectionLeftState
				BTFSS	STATUS,Z
				MOVLW	_MainDirectionRightState
				CALL	SetMainProcessState                                                                             

				RETURN

;--------------------------------------------------------------------
MainDirectionLeftState:
				CALL	CheckBTN_Button
				BTFSC	BTN_ButtonFlags,_ButtonCurrentlyPressed
				GOTO	MainResetByButtonStateInit

;		CALL	DisplayTMR0
				CALL	CheckTMR0_Left
		CALL	DisplayPulseCounterHex
				CALL	CheckDirection
				BNZ	MainDirectionLeftStateE01
				BRA	MainDirectionLeftStateRet
MainDirectionLeftStateE01:
				MOVLW	_MainDirectionRightState
				CALL	SetMainProcessState
MainDirectionLeftStateRet:
				RETURN
;--------------------------------------------------------------------
MainDirectionRightState:
				CALL	CheckBTN_Button
				BTFSC	BTN_ButtonFlags,_ButtonCurrentlyPressed
				GOTO	MainResetByButtonStateInit

;		CALL	DisplayTMR0
		CALL	DisplayPulseCounterHex
				CALL	CheckDirection
				BZ	MainDirectionRightStateE01
				BRA	MainDirectionRightStateRet
MainDirectionRightStateE01:
				MOVLW	_MainDirectionLeftState
				CALL	SetMainProcessState
MainDirectionRightStateRet:
				RETURN

;--------------------------------------------------------------------
ResetCounterValue:
				CLRF	CounterValueH
				CLRF	CounterValueL
				RETURN

;--------------------------------------------------------------------
CheckTMR0_Left:
				MOVF	TMR0L,w
				MOVWF	TMR0_ValueL
				MOVF	TMR0H,w
				MOVWF	TMR0_ValueH
; range check
		MOVF	TMR0_ValueH,w
		BNZ	CheckTMR0_LeftErr
				BRA	CheckTMR0_LeftRet
CheckTMR0_LeftErr:
				MOVLW	_TMR0_OutOfRangeError
				GOTO 	CriticalErrorReboot

				BRA	CheckTMR0_LeftRet
CheckTMR0_LeftRet:
				RETURN

;--------------------------------------------------------------------
DisplayTMR0:
				MOVF	TMR0L,w
				MOVWF	CounterValueL
				MOVF	TMR0H,w
				MOVWF	CounterValueH
				GOTO	DisplayCounterHex

;--------------------------------------------------------------------
DisplayCounterHex:
				MOVF	CounterValueL,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	LED_Digit0

				SWAPF	CounterValueL,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	LED_Digit1

				MOVF	CounterValueH,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	LED_Digit2

				SWAPF	CounterValueH,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	LED_Digit3

				CALL	GetSym_H
				MOVWF	LED_Digit4

				RETURN
;--------------------------------------------------------------------
DisplayPulseCounterHex:
				MOVF	PulseCounterValueL,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	LED_Digit0

				SWAPF	PulseCounterValueL,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	LED_Digit1

				MOVF	PulseCounterValueH,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	LED_Digit2

				SWAPF	PulseCounterValueH,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	LED_Digit3

				CALL	GetSym_H
				MOVWF	LED_Digit4

				RETURN


;--------------------------------------------------------------------
; out: Z
CheckDirection:
				BSF	STATUS,Z
				BTFSC	PORTA,_PA_DIRECTION
				BCF	STATUS,Z
				RETURN

;--------------------------------------------------------------------
ClearPulseCounter:
				CLRF	PulseCounterValueH
				CLRF	PulseCounterValueL
				RETURN

;--------------------------------------------------------------------
ResetTMR0:
				CLRF	TMR0H	; first H, then L for WR
				CLRF	TMR0L
				RETURN

;--------------------------------------------------------------------
InitTMR0:
				MOVLW	(1<<T0CS)|(1<<PSA)
				MOVWF	T0CON
; enable TMR0
				BSF	T0CON,TMR0ON
				RETURN
;--------------------------------------------------------------------
StopTMR0:
				BCF	T0CON,TMR0ON
				RETURN

;--------------------------------------------------------------------
PowerOnInit:
				CLRF	LATA

				MOVLW	(1<<PCFG2)|(1<<PCFG1)|(1<<PCFG0)  ; dital i/o for all
				MOVWF	ADCON1

				MOVLW	_Init_A
				MOVWF	TRISA
; initialize PORTB
				MOVLW	_Init_B
				MOVWF	TRISB
; initialize PORTC
				MOVLW	_Init_C
				MOVWF	TRISC
; 
				CLRF	INTCON

				RETURN

;--------------------------------------------------------------------
#include "actled.asm"
#include "led7seg.asm"
#include "refresh.asm"
#include "but1p18.asm"

;--------------------------------------------------------------------
				END

