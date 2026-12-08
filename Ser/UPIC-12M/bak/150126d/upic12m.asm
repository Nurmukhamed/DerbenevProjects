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

                CONFIG  OSC=HSPLL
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
#if 1
; the following three lines needed when used priority interrupts
			MOVFF	STATUS,Int_KeepSTATUS	; save STATUS register
			MOVFF	WREG,Int_KeepWREG	; save working register
			MOVFF	BSR,Int_KeepBSR		; save BSR register

			MOVFF	PCLATU,Int_KeepPCLATU
			MOVFF	PCLATH,Int_KeepPCLATH

;			MOVFF	FSR2H,Int_KeepFSR2H	; save FSR2
;			MOVFF	FSR2L,Int_KeepFSR2L	;

			CLRF	PCLATU

; select RAM bank 0 for handling routines
			MOVLB	0x00

; check if have TMR0 overflow interrupt enabled
			BTFSS	INTCON,TMR0IE
			BRA	IntHandle01
; check if have TMR0 overflow interrupt
			BTFSS	INTCON,TMR0IF
			BRA	IntHandle01
; TMR0 overflow

; clear TMR0 event
			BCF	INTCON,TMR0IF

; prereload TMR0 with 0xFFFF
			MOVLW	0xFF
			MOVWF	TMR0H
			MOVWF	TMR0L

			BTFSS	PORTA,_PA_DIRECTION
			BRA	IntDecCounter
; inc 
			INCF	PulseCounterValueL,f
			BTFSC	STATUS,Z
			INCF	PulseCounterValueH,f
			BRA	HiInt01
IntDecCounter:
			DECF	PulseCounterValueL,f
			INCF	PulseCounterValueL,w
			BTFSC	STATUS,Z
			DECF	PulseCounterValueH,f
			
HiInt01:
IntHandle01:
; Restore registers
;			MOVFF	Int_KeepFSR2L,FSR2L	; restore FSR
;			MOVFF	Int_KeepFSR2H,FSR2H

			MOVFF	Int_KeepPCLATH,PCLATH
			MOVFF	Int_KeepPCLATU,PCLATU

			MOVFF	Int_KeepBSR,BSR		; restore BSR register
			MOVFF	Int_KeepWREG,WREG	; restore working register
			MOVFF	Int_KeepSTATUS,STATUS	; restore STATUS register
#endif
			RETFIE

#if 0
; ADD: Result=A+B
	MOVF	B_H,w		; Process the High Byte
 	ADDWF	A_H,w		;
	MOVWF	ResultH		; Store the Result
	MOVF	B_L,w		; Process the Low Byte
	ADDWF	A_L,w		;
	MOVWF	ResultL
	BTFSC	STATUS,C	;
	INCF	ResultH,f	; Increment the High Byte
#endif

;--------------------------------------------------------------------
#define	_CalibrationValue	0x378D
; unit+=CalibrationValue, Increment ValueH,L on overflow
IncrementUnit:
			MOVF	CalibrationValueH,w		; Process the High Byte
		 	ADDWF	UnitCounterH,w		;
			MOVWF	UnitCounterH		; Store the Result
		BTFSC	STATUS,C	;
		CALL	IncrementValue
			MOVF	CalibrationValueL,w		; Process the Low Byte
			ADDWF	UnitCounterL,w		;
			MOVWF	UnitCounterL
			BTFSC	STATUS,C	;
			INCF	UnitCounterH,f	; Increment the High Byte
			
			RETURN
#if 0
; SUB: Result=A-B
	MOVF	B_H,w		; Process the High Byte
 	SUBWF	A_H,w		;
	MOVWF	ResultH		; Store the Result
	MOVF	B_L,w		; Process the Low Byte
	SUBWF	A_L,w		;
	MOVWF	ResultL
	BTFSS	STATUS,C	;
	DECF	ResultH,f	; Decrement the High Byte
#endif

;--------------------------------------------------------------------
; unit-=CalibrationValue, Increment ValueH,L on overflow
DecrementUnit:
; SUB: Result=A-B
			MOVF	CalibrationValueH,w		; Process the High Byte
		 	SUBWF	UnitCounterH,w		;
			MOVWF	UnitCounterH		; Store the Result
		BTFSS	STATUS,C	;
		CALL	DecrementValue

			MOVF	CalibrationValueL,w		; Process the Low Byte
			SUBWF	UnitCounterL,w		;
			MOVWF	UnitCounterL
			BTFSS	STATUS,C	;
			DECF	UnitCounterH,f	; Decrement the High Byte
			
			RETURN

;--------------------------------------------------------------------
IncrementValue:
			INCF	ValueL,f
			BTFSC	STATUS,Z
			INCF	ValueH,f
			RETURN

;--------------------------------------------------------------------
DecrementValue:
			DECF	ValueL,f
			INCF	ValueL,w
			BTFSC	STATUS,Z
			DECF	ValueH,f
			RETURN

;--------------------------------------------------------------------
InitUnitCounter:
; D'65536'/2
			MOVLW	0x80
			MOVWF	UnitCounterH
			MOVLW	0x00
			MOVWF	UnitCounterL
; CalibrationValue
			MOVLW	HIGH	_CalibrationValue
			MOVWF	CalibrationValueH
			MOVLW	LOW	_CalibrationValue
			MOVWF	CalibrationValueL
			RETURN

;--------------------------------------------------------------------
SetInterruptValues:
; prereload TMR0 with 0xFFFF
			MOVLW	0xFF
			MOVWF	TMR0H
			MOVWF	TMR0L
			
; clear TMR0 event
			BCF	INTCON,TMR0IF

			RETURN
;--------------------------------------------------------------------
EnableTMR0_Int:

			BSF	INTCON,TMR0IE
			BSF	INTCON,GIE
			RETURN
;--------------------------------------------------------------------
DisableTMR0_Int:

			BCF	INTCON,TMR0IE
			RETURN

;--------------------------------------------------------------------
; Main program
Start:
			CALL	PowerOnInit
			CALL	ProcessActLED_Init
			CALL	LED_RefreshInit
			CALL	SetActLED_Ready
			CALL	MainProcessInit
			CALL	InitBTN_Button

#if 0
	CALL	InitUnitCounter
Loop:
	CALL	IncrementUnit
;	CALL	DecrementUnit
	BRA	Loop
#endif

#if 0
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
#endif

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
_MainActiveState        	EQU     ($-MainProcessBranchTable)/_NEXT_CMD	; 1
                                GOTO    MainActiveState                 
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
				CALL	ClearPulseCounter

				CALL	SetInterruptValues
				CALL	EnableTMR0_Int
		CALL	DisplayResult

				MOVLW	_MainActiveState
				CALL	SetMainProcessState
				RETURN
;--------------------------------------------------------------------
MainResetByButtonStateInit:
				MOVLW	_MainResetByButtonState
				CALL	SetMainProcessState
				RETURN

;--------------------------------------------------------------------
MainResetByButtonState:

				CALL	ClearPulseCounter

		CALL	DisplayResult


				CALL	CheckBTN_Button
				BTFSC	BTN_ButtonFlags,_ButtonCurrentlyPressed
				BRA	MainResetByButtonStateRet

				MOVLW	_MainActiveState
				CALL	SetMainProcessState
MainResetByButtonStateRet:
				RETURN


;--------------------------------------------------------------------
MainActiveState:
				CALL	CheckBTN_Button
				BTFSC	BTN_ButtonFlags,_ButtonCurrentlyPressed
				GOTO	MainResetByButtonStateInit

		CALL	DisplayResult

				RETURN

;--------------------------------------------------------------------
; in: PulseCounterValueH,L
DisplayResult:
;				CALL	DisplayPulseCounterHex
				BCF	INTCON,GIE
				MOVFF	PulseCounterValueH,ValueH
				MOVFF	PulseCounterValueL,ValueL
				BSF	INTCON,GIE
; check sign
				BTFSS	ValueH,7
				BRA	DisplayResultPositive
; Negative result
				MOVLW	0xFF
				XORWF	ValueH,f
				XORWF	ValueL,f
				INCF	ValueL,f
				BTFSC	STATUS,Z
				INCF	ValueH,f

#if 0
				MOVF	ValueL,w
				MOVWF	Multiplicand+0
				MOVF	ValueH,w
				MOVWF	Multiplicand+1

				MOVLW	D'44'			; calibration value
				MOVWF	Multiplier+0
				MOVLW	0x00
				MOVWF	Multiplier+1

				CALL	Mul16x16

				CALL	DisplayProductHex
#endif
				CALL	DisplayValueHex

				MOVLW	_MinusSign
				CALL	GetLED_Digit
				MOVWF	LED_Digit4

				BRA	DisplayResultRet
DisplayResultPositive:
				MOVLW	_SpaceSign
				CALL	GetLED_Digit
				MOVWF	LED_Digit4
				CALL	DisplayValueHex

				BRA	DisplayResultRet
DisplayResultRet:

				RETURN

;--------------------------------------------------------------------
DisplayProductHex:
				MOVF	Product+0,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	LED_Digit0

				SWAPF	Product+0,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	LED_Digit1

				MOVF	Product+1,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	LED_Digit2

				SWAPF	Product+1,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	LED_Digit3
				RETURN

;--------------------------------------------------------------------
; Multiply 16x16=32 (by Myke Predko)
; in: Multiplicand(2 bytes), Multiplier(2 bytes)
; out: Product(4 bytes)
; used memory: Mul_Temp(4 bytes),BitCount
Mul16x16:
		clrf	Product+0	;  "Product" will be the
		clrf	Product+1	;   Result of the Operation
		clrf	Product+2
		clrf	Product+3
		movf	Multiplicand,w	;  "Mul_Temp" is a 
		movwf	Mul_Temp	;   32 Bit Value to 
		movf	Multiplicand+1,w	;   allow the Multiplicand
		movwf	Mul_Temp+1	;   to be shifted a full 
		clrf	Mul_Temp+2	;   16 times without bits 
		clrf	Mul_Temp+3	;   being lost

		movlw	D'16'	;  Operating on 16 Bits
		movwf	BitCount
Mul16x16_Loop:                            ;  Loop Here for Each Bit
		rrcf	Multiplier+1,f	;  Shift the Multiplier down
		rrcf	Multiplier+0,f	;   by one
		btfss	STATUS,C	;  If the bit is set, add 
		goto	Mul16x16_Skip	;   the Multiplicand to the Product
		movf	Mul_Temp,W	;  Add the First (LS) Byte
		addwf	Product,f
		movf	Mul_Temp+1,w	;  Add the Second Byte
		btfsc	STATUS,C	;   Skip If Carry Set
		incfsz	Mul_Temp+1,w
		addwf	Product+1,f
		movf	Mul_Temp+2,w	;  Add the Third and Fourth Bytes
		btfsc	STATUS,C            
		incfsz	Mul_Temp+2,w
		addwf	Product+2,f
		movf	Mul_Temp+3,w       
		btfsc	STATUS,C             
		incfsz	Mul_Temp+3,w
		addwf	Product+3,f
Mul16x16_Skip:
;  Shift up Multiplicand and
		bcf	STATUS,C	;   Loop Around
		rlcf	Mul_Temp+0,f
		rlcf	Mul_Temp+1,f
		rlcf	Mul_Temp+2,f
		rlcf	Mul_Temp+3,f
		decfsz	BitCount,f
		goto 	Mul16x16_Loop
		RETURN

;--------------------------------------------------------------------
; in: ValueH,L
DisplayValueHex:
				MOVF	ValueL,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	LED_Digit0

				SWAPF	ValueL,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	LED_Digit1

				MOVF	ValueH,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	LED_Digit2

				SWAPF	ValueH,w
				ANDLW	0x0F
				CALL	GetLED_Digit
				MOVWF	LED_Digit3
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
				MOVLW	(1<<T0CS)|(1<<PSA)|(1<<T0SE)	; increment on HIGH-to-LOW 
;				MOVLW	(1<<T0CS)|(1<<PSA)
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

