; Date: 2010-0512
;------- Project 'ZAPPER' -------
; Status: 

#define CLOCK   D'4000000'
#define PIC16F628A      1
#define DEBUG   0


                        TITLE   "PROJECT"
                        LIST P=16F628A
#include <p16f628a.inc>        ; processor specific variable definitions
        __CONFIG _CP_ON & _WDT_ON & _BODEN_OFF & _PWRTE_ON & _INTOSC_OSC_CLKOUT & _MCLRE_OFF & _LVP_OFF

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
Start:
                        CALL    PowerOnInit

			CALL	EnablePWM
;--------------------------------------------------------------------
MainCycle:
                        CLRWDT
;			CALL	WorkingLED_On

;			CALL	WorkingLED_Off

                        GOTO    MainCycle

;--------------------------------------------------------------------
IntHandle:
                        CLRF    INTCON
                        RETFIE

;--------------------------------------------------------------------
WorkingLED_On:
			BSF	RAMportB,_WorkingLED
			MOVF	RAMportB,w
			MOVWF	PORTB
			RETURN
;--------------------------------------------------------------------
WorkingLED_Off:
			BCF	RAMportB,_WorkingLED
			MOVF	RAMportB,w
			MOVWF	PORTB
			RETURN

;--------------------------------------------------------------------
HW_ButtonCheck:
			MOVLW	0xFF
			XORWF	PORTB,w
			ANDLW	(1<<_NotStartButton)|(1<<_NotStopButton)
; 1 if a button is pressed
			RETURN

;--------------------------------------------------------------------
CriticalError:
; $$$
			GOTO	CriticalError

;--------------------------------------------------------------------
#include		"buttons.asm"

;--------------------------------------------------------------------
_PWM_DutyCycle		EQU	0x007F	; word (10-bits)
EnablePWM:
; set frequency
			MOVLW	0x1F
			BSF	STATUS,RP0
			MOVWF	PR2
			BCF	STATUS,RP0

			CLRF	CCP1CON
			MOVLW	(1<<CCP1M3)|(1<<CCP1M2)	; PWM mode
			MOVWF	CCP1CON
			CLRF	CCPR1L
			MOVLW	HIGH	_PWM_DutyCycle
			MOVWF	CCPR1H
			MOVLW	LOW	_PWM_DutyCycle
			MOVWF	CCPR1L
; enable out
#if _PWM_Out!=0x3
	ERROR "Need 0x3 bit!"
#endif
			BSF	STATUS,RP0
			BCF	TRISB,_PWM_Out	; bit 3
			BCF	STATUS,RP0
; set TMR2 prescaler

;			MOVLW	(1<<T2CKPS1)|(1<<T2CKPS0)	;
			MOVLW	(1<<T2CKPS0)	;
;			MOVLW	0x00
			MOVWF	T2CON
; enable TMR2
			BSF	T2CON,TMR2ON

			RETURN

;--------------------------------------------------------------------
PowerOnInit:
#if PIC16F628A
                                CLRF    PORTA
; turn off comparators
                                MOVLW   (1<<CM0)|(1<<CM1)|(1<<CM2)
                                MOVWF   CMCON
#endif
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
