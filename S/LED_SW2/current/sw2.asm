; Date: 2014-0624b
;------- Project 'LED_DIMM1' -------
; Status: Functional

#define CLOCK	D'4000000' ;
#define	PIC16F819	1
#define DEBUG	0


			TITLE	"PROJECT"
			LIST P=16F819
#include <p16f819.inc>        ; processor specific variable definitions
;	__CONFIG _CP_ALL & _WDT_ON & _BODEN_ON & _PWRTE_ON & _XT_OSC & _MCLR_OFF & _LVP_OFF & _CCP1_RB3
	__CONFIG _CP_OFF & _WDT_ON & _BODEN_ON & _PWRTE_ON & _INTRC_CLKOUT & _MCLR_OFF & _LVP_OFF & _CCP1_RB3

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
#include	"button.asm"
#include	"actled16.asm"
#include	"delays.asm"
#include	"timeout.asm"

;--------------------------------------------------------------------
Start:
                        CALL    PowerOnInit
;			CALL	PWM_Init
;			CALL	PWM_Off
			CALL	InitState

			CLRF	Brightness

			CALL	ProcessActLED_Init
			CALL	SetActLED_Ready

; TEST

;	MOVLW	0x05
;	CALL	Branch2
;			MOVLW	0x20
;			MOVWF	PWM_Value
;			GOTO	UpdatePWM_Reg
#if 0
TestLoop:
			CLRWDT

			CALL	CheckButtonMinus
			CALL	CheckButtonPlus
			BTFSS	ButtonMinus_Flags,_ButtonCurrentlyPressed
			CALL	DecPWM_Value
			BTFSC	ButtonPlus_Flags,_ButtonCurrentlyPressed
			CALL	IncPWM_Value
			CALL	Delay10ms
			GOTO	TestLoop
#endif


			GOTO	MainCycle

;--------------------------------------------------------------------
MainCycle:
                        CLRWDT
			BTFSS	PORTB,_PB_ButtonMinus
			CALL	ALL_LEDS_ON
			BTFSC	PORTB,_PB_ButtonMinus
			CALL	LEDS_FLASH

;			CALL	Branch
;			CALL	ProcessActLED
                        GOTO    MainCycle
;--------------------------------------------------------------------
ALL_LEDS_ON:
			CALL	OUT0_ON
			CALL	OUT1_ON
			RETURN
;--------------------------------------------------------------------
LEDS_FLASH:
;0
			CALL	OUT0_ON
			CALL	OUT1_OFF
			CALL	DelaySW
			CALL	OUT0_OFF
			CALL	OUT1_OFF
			CALL	DelaySW

			CALL	OUT0_ON
			CALL	OUT1_OFF
			CALL	DelaySW
			CALL	OUT0_OFF
			CALL	OUT1_OFF
			CALL	DelaySW

			CALL	OUT0_ON
			CALL	OUT1_OFF
			CALL	DelaySW
			CALL	OUT0_OFF
			CALL	OUT1_OFF
			CALL	DelaySW
;1

			CALL	OUT1_ON
			CALL	OUT0_OFF
			CALL	DelaySW
			CALL	OUT1_OFF
			CALL	OUT0_OFF
			CALL	DelaySW


			CALL	OUT1_ON
			CALL	OUT0_OFF
			CALL	DelaySW
			CALL	OUT1_OFF
			CALL	OUT0_OFF
			CALL	DelaySW


			CALL	OUT1_ON
			CALL	OUT0_OFF
			CALL	DelaySW
			CALL	OUT1_OFF
			CALL	OUT0_OFF
			CALL	DelaySW

			RETURN

;--------------------------------------------------------------------
DelaySW:
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms

			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			RETURN

;--------------------------------------------------------------------
OUT0_OFF:
			BCF	RAMportB,_PB_OUT0
			CALL	UpdatePortB
			RETURN
;--------------------------------------------------------------------
OUT0_ON:
			BSF	RAMportB,_PB_OUT0
			CALL	UpdatePortB
			RETURN
;--------------------------------------------------------------------
OUT1_OFF:
			BSF	RAMportB,_PB_NotOUT1
			CALL	UpdatePortB
			RETURN
;--------------------------------------------------------------------
OUT1_ON:
			BCF	RAMportB,_PB_NotOUT1
			CALL	UpdatePortB
			RETURN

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
_WaitForButtonState	EQU	($-Branch_Table1)	;
			GOTO	WaitForButtonState
_IncBrightnessState	EQU	($-Branch_Table1)	;
			GOTO	IncBrightnessState
_DecBrightnessState		EQU	($-Branch_Table1)	;
			GOTO	DecBrightnessState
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
			CALL	InitButtonMinus
			CALL	InitButtonPlus
			CALL	SetActLED_Ready

			BCF	Flag,_FirstEntry

			MOVLW	_WaitForButtonState
			CALL	SetState

			RETURN
;--------------------------------------------------------------------
WaitForButtonState:
			CALL	CheckButtonMinus
			CALL	CheckButtonPlus

			BTFSS	ButtonMinus_Flags,_ButtonCurrentlyPressed
			GOTO	WaitForButtonState01
			MOVLW	_DecBrightnessState
			CALL	SetState
			GOTO	WaitForButtonStateRet
WaitForButtonState01:
			BTFSS	ButtonPlus_Flags,_ButtonCurrentlyPressed
			GOTO	WaitForButtonState02
			MOVLW	_IncBrightnessState
			CALL	SetState
			GOTO	WaitForButtonStateRet
WaitForButtonState02:

WaitForButtonStateRet:
			RETURN

;--------------------------------------------------------------------
IncBrightnessState:
			CALL	CheckButtonMinus
			CALL	CheckButtonPlus

			BTFSC	Flag,_FirstEntry
			GOTO	IncBrightnessState01
			CALL	IncBrightness
			BSF	Flag,_FirstEntry

			BTFSS	ButtonPlus_Flags,_ButtonCurrentlyPressed
			BCF	Flag,_FirstEntry
IncBrightnessState01:
			BTFSC	ButtonPlus_Flags,_ButtonCurrentlyPressed
			GOTO	IncBrightnessStateRet
			BCF	Flag,_FirstEntry
			MOVLW	_WaitForButtonState
			CALL	SetState
			GOTO	IncBrightnessStateRet
IncBrightnessStateRet:

			RETURN

;--------------------------------------------------------------------
DecBrightnessState:
			CALL	CheckButtonMinus
			CALL	CheckButtonPlus

			BTFSC	Flag,_FirstEntry
			GOTO	DecBrightnessState01
			CALL	DecBrightness
			BSF	Flag,_FirstEntry

			BTFSS	ButtonMinus_Flags,_ButtonCurrentlyPressed
			BCF	Flag,_FirstEntry
DecBrightnessState01:
			BTFSC	ButtonMinus_Flags,_ButtonCurrentlyPressed
			GOTO	DecBrightnessStateRet
			BCF	Flag,_FirstEntry
			MOVLW	_WaitForButtonState
			CALL	SetState
			GOTO	DecBrightnessStateRet
DecBrightnessStateRet:
			RETURN

;--------------------------------------------------------------------
IncBrightness:
			INCF	Brightness,w
			SUBLW	_NumberOfStates2	; max
			BTFSC	STATUS,Z
			GOTO	IncBrightnessRet
			INCF	Brightness,f
			CALL	UpdatePWM
IncBrightnessRet:
			RETURN
;--------------------------------------------------------------------
DecBrightness:
			DECF	Brightness,w
			SUBLW	0xFF	; min
			BTFSC	STATUS,Z
			GOTO	DecBrightnessRet
			DECF	Brightness,f
			CALL	UpdatePWM
DecBrightnessRet:
			RETURN

;--------------------------------------------------------------------
CriticalError:
			CALL	PWM_Off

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

#if 0
;--------------------------------------------------------------------
LED_Off:
			BCF	RAMportB,_PB_PWM
			CALL	UpdatePortB
			RETURN
;--------------------------------------------------------------------
LED_On:
			BSF	RAMportB,_PB_PWM
			CALL	UpdatePortB
			RETURN
#endif

;--------------------------------------------------------------------
UpdatePortB:
			MOVF	RAMportB,w
			MOVWF	PORTB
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
                        BCF     PORTB,_PB_PWM     ; TRISB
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
; in: Brightness
UpdatePWM:
			MOVF	Brightness,w
			CALL	Branch2
                        MOVWF   CCPR1L
                        RETURN                        

;--------------------------------------------------------------------
PWM_Off:
;StopPWM:
; set PWM duty cycle to 0x00
                        MOVLW   0x00
			MOVWF	PWM_Value
                        MOVWF   CCPR1L
			RETURN

;--------------------------------------------------------------------
; Fixed Timing: 14 cycles (Not incl. CALL)
; in: WREG
Branch2:
			MOVWF	State2
			MOVLW	_NumberOfStates2
			SUBWF	State2,w			; W:=State-nn
			BTFSC	STATUS,C
			GOTO	BranchError		; C=0 if (-)
			MOVF	State2,w
			MOVWF	Offset
			                                                                                                                                                  
			MOVLW	LOW Branch_Table2		;
			ADDWF	Offset,f		; Offset is [00..10h]
			MOVLW	HIGH Branch_Table2
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	Offset,w		
			MOVWF	PCL			; load computed offset in PCL
Branch_Table2:
			RETLW	0x00
			RETLW	0x02
			RETLW	0x04
			RETLW	0x08
			RETLW	0x0A
			RETLW	0x10
			RETLW	0x18
			RETLW	0x20
			RETLW	0x40
			RETLW	0x80
			RETLW	0xFF

BranchTable2_End	EQU	$
_NumberOfStates2		EQU	BranchTable2_End-Branch_Table2

;--------------------------------------------------------------------

;--------------------------------------------------------------------
PowerOnInit:
			CLRF	INTCON
; 
; clock adjust
			BSF	STATUS,RP0	; bank 1
			MOVLW	0x00
			MOVWF	OSCTUNE	& 0x7F
#if CLOCK==D'8000000'
			MOVLW	(1<<IRCF2)|(1<<IRCF1)|(1<<IRCF0)	; 8MHz
#else
#if CLOCK==D'4000000'
			MOVLW	(1<<IRCF2)|(1<<IRCF1)	; 4MHz
;			MOVLW	(1<<IRCF2)|(1<<IRCF0)	; 2MHz
#else
	ERROR	"Not supported clock"
#endif
			MOVWF	OSCCON	& 0x7F
			BCF	STATUS,RP0	; bank 0
#endif

#if PIC16F819
; Set PORTA to proper operations
				BSF	STATUS,RP0
;				MOVLW	(1<<ADFM)|(1<<PCFG2)|(1<<PCFG1)
				MOVLW	(1<<ADFM)|(1<<PCFG3)|(1<<PCFG2)|(1<<PCFG0)
				MOVWF	ADCON1	& 0x7F
				BCF	STATUS,RP0
#endif
; Set Bank 0 (00h-7fh)
			BCF	STATUS,RP1
			BCF	STATUS,RP0
; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
			MOVLW	_Init_A
			MOVWF	PORTA	; TRISA		; Set data direction for PORTA
			MOVLW	_Init_B
			MOVWF	PORTB	; TRISB		; Set data direction for PORTB
			BCF	STATUS,RP0

			CLRF	PORTA		;
			CLRF	PORTB		;
			CLRF	RAMportA
			CLRF	RAMportB
			RETURN

			END
