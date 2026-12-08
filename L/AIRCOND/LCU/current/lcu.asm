; Date: 
;------- Project 'Sample PIC16F819' -------
; Status: 

#define CLOCK	D'4000000' ;
#define	PIC16F819	1
#define DEBUG	0


			TITLE	"PROJECT"
			LIST P=16F819
#include <p16f819.inc>        ; processor specific variable definitions
	__CONFIG _CP_ALL & _WDT_ON & _BODEN_OFF & _PWRTE_ON & _XT_OSC & _MCLR_OFF & _LVP_OFF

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
			CALL	DisableOut
			CALL	ClearAlarm
			CALL	InitSerial

;--------------------------------------------------------------------
MainCycle:
			CLRWDT
			CALL	Test
			GOTO	MainCycle

;--------------------------------------------------------------------
Test:
			CALL	DisableOut
			CALL	GreenLED_Off
			CALL	RedLED_Off
			CALL	Delay100ms

			MOVLW	D'10'
			MOVWF	LoopCounter
TestLoop01:
			CALL	RedLED_On
			CALL	Delay100ms
			CALL	GreenLED_On
			CALL	Delay100ms
			CALL	RedLED_Off
			CALL	Delay100ms
			CALL	GreenLED_Off
			CALL	Delay100ms
			DECFSZ	LoopCounter,f
			GOTO	TestLoop01

TestLoop02:
;		BSF	RAMportB,_TX
			CALL	EnableOut
;			CALL	GreenLED_On
;			CALL	RedLED_On
			CALL	Delay1s

		BCF	RAMportB,_TX
			CALL	DisableOut
			CALL	GreenLED_Off
			CALL	RedLED_Off
			CALL	Delay5s

			GOTO	TestLoop02

;			RETURN
Delay1s:
			MOVLW	D'10'
			MOVWF	DelayVal03
			GOTO	Delay5s_01
;--------------------------------------------------------------------
Delay5s:
			MOVLW	D'50'
			MOVWF	DelayVal03
Delay5s_01:
			CALL	Delay100ms
			DECFSZ	DelayVal03,f
			GOTO	Delay5s_01

			RETURN

;--------------------------------------------------------------------
GreenLED_Off:
			BCF	RAMportB,_GreenLED_Multi
			GOTO	UpdatePortB
;--------------------------------------------------------------------
GreenLED_On:
			BSF	RAMportB,_GreenLED_Multi
			GOTO	UpdatePortB
;--------------------------------------------------------------------
RedLED_Off:
			BCF	RAMportB,_RedLED_Multi
			GOTO	UpdatePortB
;--------------------------------------------------------------------
RedLED_On:
			BSF	RAMportB,_RedLED_Multi
			GOTO	UpdatePortB

;--------------------------------------------------------------------
EnableOut:
			BSF	RAMportB,_EnableOut
			GOTO	UpdatePortB
;--------------------------------------------------------------------
DisableOut:
			BCF	RAMportB,_EnableOut
			GOTO	UpdatePortB

;--------------------------------------------------------------------
InitSerial:
			BCF	RAMportB,_TX
			GOTO	UpdatePortB

;--------------------------------------------------------------------
ClearAlarm:
			BCF	RAMportB,_AlarmOut
			GOTO	UpdatePortB
;--------------------------------------------------------------------
SetAlarm:
			BSF	RAMportB,_AlarmOut
			GOTO	UpdatePortB
;--------------------------------------------------------------------
UpdatePortB:
			MOVF	RAMportB,w
			MOVWF	PORTB
			RETURN

;--------------------------------------------------------------------
#include	"delay4.asm"

;--------------------------------------------------------------------
Delay100ms:
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms

			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			GOTO	Delay10ms
;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
PowerOnInit:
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
