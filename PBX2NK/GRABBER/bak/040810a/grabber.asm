; Date: 
;------- Project '' -------
; Status: 

#define CLOCK	D'7372800'
#define	PIC16F88	1
#define DEBUG	0


			TITLE	"PROJECT"

			LIST P=16F88
#include <p16f88.inc>        ; processor specific variable definitions
		__CONFIG	_CONFIG1,_CP_OFF & _HS_OSC & _WDT_OFF & _MCLR_OFF & _CPD_OFF  & _BODEN_ON & _PWRTE_ON
		__CONFIG	_CONFIG2, _IESO_OFF & _FCMEN_OFF

#include		"ram.asm"
#include		"pins.asm"
#include		"const.asm"

			ORG	0000h

			GOTO	Start		; 0000
			NOP			; 0001
			NOP			; 0002
			NOP			; 0003
			GOTO	IntHandle	; 0004

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit
			CALL	ADC_Init
	GOTO	TestSerial
;--------------------------------------------------------------------
MainCycle:
			CLRWDT
			GOTO	MainCycle

;--------------------------------------------------------------------
TestSerial:
;Sample:
	  	CALL	InitSerialTX
		CALL	InitSerialRX
TestSerial01:
		MOVLW	0x55
 		CALL	SendByte
	CALL	RedLED_On
Loop01:
		CALL	CheckTX_Status
		BTFSS	STATUS,Z
		GOTO	Loop01
	CALL	RedLED_Off
		CALL	Delay
		GOTO	TestSerial01
#if 1
LoopRX:
		CALL	CheckRX_Status
	 	MOVWF	temp
		SUBLW	0xFF
		BTFSC	STATUS,Z
		GOTO	LoopRX		; data not ready
		CALL	ReceiveByte
#endif
 		CALL	SendByte
Loop02:
		CALL	CheckTX_Status
		BTFSS	STATUS,Z
		GOTO	Loop02

		GOTO	TestSerial

;--------------------------------------------------------------------
Delay:
			MOVLW	D'2'
			MOVWF	DelayValueH
Delay00:
			MOVLW	D'23'
			MOVWF	DelayValueL
Delay01:
			CLRWDT
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			DECFSZ	DelayValueL,f
			GOTO	Delay01

			DECFSZ	DelayValueH,f
			GOTO	Delay00
			RETURN
;--------------------------------------------------------------------
ADC_Init:
			RETURN
;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
RedLED_On:
			BSF	RAMportB,_RedLED
			MOVF	RAMportB,w
			MOVWF	PORTB
			RETURN
;--------------------------------------------------------------------
RedLED_Off:
			BCF	RAMportB,_RedLED
			MOVF	RAMportB,w
			MOVWF	PORTB
			RETURN

;--------------------------------------------------------------------
#include	"ser_hw88.asm"

;--------------------------------------------------------------------
PowerOnInit:
; disable interrupts
			CLRF	INTCON

; Set Bank 0 (00h-7fh)
			BCF	STATUS,RP1
			BCF	STATUS,RP0

			CLRF	PORTA
			CLRF	PORTB

; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
; 
			BCF	OSCCON & 0x7F,SCS1
			BCF	OSCCON & 0x7F,SCS0
#if 0
; set operating mode for PORTA - digital operations
			MOVLW	(1<<ADFM)|(1<<ADCS2)
			MOVWF	ADCON1 &0x7F
#endif
; initialize ports
			MOVLW	_Init_A
			MOVWF	PORTA	; TRISA		; Set data direction for PORTA
			MOVLW	_Init_B
			MOVWF	PORTB	; TRISB		; Set data direction for PORTB
			BCF	STATUS,RP0

; initialize variables

			RETURN

;--------------------------------------------------------------------
			END
