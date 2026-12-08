; Date: 2012-1021
;------- Project 'PWM LED dimmer' -------
; Status: 

#define CLOCK   D'4000000'
#define PIC16F628A      1
#define DEBUG   0


                        TITLE   "PROJECT"
                        LIST P=16F628A
#include <p16f628a.inc>        ; processor specific variable definitions
        __CONFIG _CP_ON & _WDT_ON & _BODEN_OFF & _PWRTE_ON & _INTOSC_OSC_NOCLKOUT & _MCLRE_OFF & _LVP_OFF

                        INCLUDE "ram.asm"
                        INCLUDE "pins.asm"
                        INCLUDE "const.asm"

                        ORG     0000h

                        GOTO    Start           ; 0000
                        NOP                     ; 0001
                        NOP                     ; 0002
                        NOP                     ; 0003
                        GOTO    IntHandle       ; 0004

;--------------------------------------------------------------------
#include	"button.asm"
#include	"actled16.asm"
#include	"delays.asm"
#include	"timeout.asm"

;--------------------------------------------------------------------
Start:
                        CALL    PowerOnInit
			CALL	PWM_Init
			CALL	InitState

			CALL	ProcessActLED_Init
			CALL	SetActLED_Ready

; TEST
#if 0
TestLoop:
			CLRWDT
			CALL	CheckButton0
			BTFSS	Button0_Flags,_ButtonCurrentlyPressed
			CALL	DecPWM_Value
			BTFSC	Button0_Flags,_ButtonCurrentlyPressed
			CALL	IncPWM_Value
			CALL	Delay10ms
			GOTO	TestLoop
#endif


			GOTO	MainCycle

;--------------------------------------------------------------------
MainCycle:
                        CLRWDT
			CALL	Branch
			CALL	ProcessActLED
                        GOTO    MainCycle

;--------------------------------------------------------------------
IntHandle:
                        CLRF    INTCON
                        RETFIE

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
_InitState		EQU	($-Branch_Table1)	; 0x00
			GOTO	InitState
_OffState		EQU	($-Branch_Table1)	; 0x00
			GOTO	OffState
_StartingState		EQU	($-Branch_Table1)	; 0x01
			GOTO	StartingState
_StoppingState		EQU	($-Branch_Table1)	; 0x02
			GOTO	StoppingState
_OnState		EQU	($-Branch_Table1)	;
			GOTO	OnState
_PS_OnState		EQU	($-Branch_Table1)	;
			GOTO	PS_OnState
_PS_OffState		EQU	($-Branch_Table1)	;
			GOTO	PS_OffState
BranchTable1_End	EQU	$
_NumberOfStates		EQU	BranchTable1_End-Branch_Table1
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
			CALL	InitButton0
			CALL	SetActLED_Ready
			CALL	OffStateInit

			RETURN
;--------------------------------------------------------------------
OffStateInit:
			MOVLW	_OffState
			CALL	SetState
			RETURN

;--------------------------------------------------------------------
OffState:
			CALL	CheckButton0
			BTFSS	Button0_Flags,_ButtonCurrentlyPressed
			GOTO	OffState01
; switch ON, change state
			MOVLW	_PS_OnState
			CALL	SetState
			GOTO	OffStateRet
OffState01:

OffStateRet:

			RETURN
;--------------------------------------------------------------------
StartingState:
			CALL	CheckButton0
			BTFSS	Button0_Flags,_ButtonCurrentlyPressed
			GOTO	StartingState02	; button if OFF - stop
; switch ON, continue

			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z
			GOTO	StartingState01
; timeout
			CALL	ClearElapsedTime
; check if we completely turned ON output			
			CALL	IncPWM_Value
			MOVLW	0xFF
			SUBWF	PWM_Value,w
			BTFSS	STATUS,Z
			GOTO	StartingStateRet
; change state
			CALL	SetActLED_Active
			MOVLW	_OnState
			CALL	SetState
			GOTO	StartingStateRet
StartingState02:
			CALL	SetActiveIntervalTimeout
			CALL	ClearElapsedTime

			CALL	SetActLED_Processing
			MOVLW	_StoppingState
			CALL	SetState
			GOTO	StartingStateRet
StartingState01:
StartingStateRet:
			RETURN
;--------------------------------------------------------------------
StoppingState:
			CALL	CheckButton0
			BTFSC	Button0_Flags,_ButtonCurrentlyPressed
			GOTO	StoppingState02	; button if ON - start
; switch OFF, continue
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z
			GOTO	StoppingState01
; timeout
			CALL	ClearElapsedTime
; check if we completely turned OFF output			
			CALL	DecPWM_Value
			MOVLW	0x00
			SUBWF	PWM_Value,w
			BTFSS	STATUS,Z
			GOTO	StoppingStateRet
; change state
			CALL	SetActLED_Ready
			MOVLW	_PS_OffState
			CALL	SetState
			GOTO	StartingStateRet
StoppingState02:
			CALL	SetActiveIntervalTimeout
			CALL	ClearElapsedTime

			CALL	SetActLED_Processing
			MOVLW	_StartingState
			CALL	SetState
			GOTO	StartingStateRet
StoppingState01:
StoppingStateRet:
			RETURN
;--------------------------------------------------------------------
OnState:
			CALL	CheckButton0
			BTFSC	Button0_Flags,_ButtonCurrentlyPressed
			GOTO	OnState01
; switch OFF, change state
			CALL	SetActiveIntervalTimeout
			CALL	ClearElapsedTime

			CALL	SetActLED_Processing
			MOVLW	_StoppingState
			CALL	SetState
			GOTO	OnStateRet
OnState01:

OnStateRet:

			RETURN
;--------------------------------------------------------------------
PS_OnState:
			CALL	PS_On
; change state
			CALL	SetActLED_Processing

			CALL	SetActiveIntervalTimeout
			CALL	ClearElapsedTime

			MOVLW	_StartingState
			CALL	SetState

			RETURN
;--------------------------------------------------------------------
PS_OffState:
			CALL	PWM_Off
			CALL	PS_Off
; change state

			MOVLW	_OffState
			CALL	SetState
			RETURN

;--------------------------------------------------------------------
CriticalError:
			CALL	PWM_Off
			CALL	PS_Off

			MOVLW	D'30'
			MOVWF	ErrorLoopCounter
CriticalErrorLoop:
			CALL	Delay100ms
			CALL	SetActLED_OnNow


			CALL	Delay100ms
			CALL	SetActLED_OffNow

			DECFSZ	ErrorLoopCounter,f
			GOTO	CriticalErrorLoop

			CALL	SetActLED_OnNow
			CALL	Delay1s
; reboot
			GOTO	Start

;--------------------------------------------------------------------
LED_Off:
;			CALL	PWM_Off
			BCF	RAMportB,_PWM_OUT
			CALL	UpdatePortB
			RETURN
;--------------------------------------------------------------------
LED_On:
			BSF	RAMportB,_PWM_OUT
			CALL	UpdatePortB
			RETURN
;--------------------------------------------------------------------
UpdatePortB:
			MOVF	RAMportB,w
			MOVWF	PORTB
			RETURN

;--------------------------------------------------------------------
PS_On:
			MOVLW	(1<<_PS_On)
			IORWF	RAMportB,f
			CALL	UpdatePortB
			RETURN
;--------------------------------------------------------------------
PS_Off:
			MOVLW	(1<<_PS_On)^0xFF
			ANDWF	RAMportB,f
			CALL	UpdatePortB
			RETURN
			

;--------------------------------------------------------------------
PWM_Init:
; set PWM period
                        MOVLW   D'255'   ; D'50'~=19Khz, D'150' ~=6.5Khz, D'255' ~=3.8KHz
                        BSF     STATUS,RP0
                        MOVWF   PR2 & 0x7F
                        BCF     STATUS,RP0
; 
                        BCF     CCP1CON,CCP1X
                        BCF     CCP1CON,CCP1Y
; set PWM duty cycle
; set PWM duty cycle to 0x00
                        MOVLW   0x00		; PWM if OFF initially
			MOVWF	PWM_Value
                        MOVWF   CCPR1L
; set PORTB(PWM) to OUT
                        BSF     STATUS,RP0
                        BCF     PORTB,_PWM_OUT     ; TRISB
                        BCF     STATUS,RP0
; enable TMR2
                        MOVLW   (1<<TMR2ON)
                        MOVWF   T2CON
; Configure CCP module for PWM operations
                        BSF     CCP1CON,CCP1M3
                        BSF     CCP1CON,CCP1M2
                        BCF     CCP1CON,CCP1M1
                        BCF     CCP1CON,CCP1M0

                        RETURN

;--------------------------------------------------------------------
IncPWM_Value:
			INCF	PWM_Value,f
			BTFSC	STATUS,Z
			DECF	PWM_Value,f

UpdatePWM_Reg:
			MOVF	PWM_Value,w
                        MOVWF   CCPR1L
                        RETURN                        
;--------------------------------------------------------------------
DecPWM_Value:
			DECF	PWM_Value,f
			INCF	PWM_Value,w
			BTFSC	STATUS,Z
			INCF	PWM_Value,f
			GOTO	UpdatePWM_Reg

;--------------------------------------------------------------------
PWM_Off:
StopPWM:
; set PWM duty cycle to 0x00
                        MOVLW   0x00
			MOVWF	PWM_Value
			GOTO	UpdatePWM_Reg

;--------------------------------------------------------------------
PowerOnInit:
#if PIC16F628A
                                CLRF    PORTA
; turn off comparators
                                MOVLW   (1<<CM0)|(1<<CM1)|(1<<CM2)
                                MOVWF   CMCON
#endif
; select page 1
                        BSF     STATUS,RP0
			BSF	PCON,OSCF
                        BCF     STATUS,RP0

			BCF	T1CON,T1OSCEN	; Disable TMR1OSC
; Set Bank 0 (00h-7fh)
                        BCF     STATUS,RP1
                        BCF     STATUS,RP0
; Set Bank 1 (80h -ffh)
                        BSF     STATUS,RP0
                        MOVLW   _Init_A
                        MOVWF   PORTA   ; TRISA         ; Set data direction for PORTA
                        MOVLW   _Init_B
                        MOVWF   PORTB   ; TRISB         ; Set data direction for PORTB
                        BCF     STATUS,RP0

                        CLRF    PORTA           ;
                        CLRF    PORTB           ;
                        CLRF    RAMportA
                        CLRF    RAMportB
                        RETURN

                        END
