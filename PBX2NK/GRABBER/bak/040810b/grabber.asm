; Date: 2004-0810
;------- Project 'Nokia ACI protocol data grabber' -------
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
	GOTO	SendData
;	GOTO	TestSerial
;--------------------------------------------------------------------
MainCycle:
			CLRWDT
			GOTO	MainCycle

;--------------------------------------------------------------------
SendData:
		  	CALL	InitSerialTX
			CALL	InitSerialRX

			CALL	SelectAN0
SendData00:
			BCF	Flag,_GotResult

			MOVLW	D'6'
			MOVWF	LoopCounter
SendData01:
			CALL	StartADC
SendData02:
			CALL	CheckADC	; 7
			BTFSS	STATUS,Z
			GOTO	SendData03	; wait
			BSF	Flag,_GotResult
			CALL	ReadADC_Data	;14
			GOTO	SendData03a
SendData03:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
SendData03a:
			DECF	LoopCounter,f
			BTFSS	STATUS,Z
			GOTO	SendData02	; *30cmd
; check if we have valid result
			MOVLW	0x55
			BTFSS	Flag,_GotResult
			MOVWF	ADC_Result
; send result to PC
;  check if sending still in progress from previous loop
	CALL	RedLED_On
S_Loop01:
		CALL	CheckTX_Status
		BTFSS	STATUS,Z
		GOTO	S_Loop01
	CALL	RedLED_Off

		MOVF	ADC_Result,w
 		CALL	SendByte
			GOTO	SendData00

			RETURN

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
			BSF	STATUS,RP0	; bank 1
; set Vref to AVdd and AVss, result is right-justified
			MOVLW	(1<<ADFM)|(ADCS2)
			MOVWF	ADCON1 &0x7F

; set all AN bits to analog inputs
			MOVLW	0x7F
			MOVWF	ANSEL; &0x7F

			BCF	STATUS,RP0	; bank 0
#if CLOCK>D'10000000'
	ERROR	"Clock frequency is too high"
#endif
; select ADC clock (OSC/16)
			BCF	ADCON0,ADCS1
			BSF	ADCON0,ADCS0
; enable ADC converter (turn it on)
			BSF	ADCON0,ADON
			RETURN
;--------------------------------------------------------------------
SelectAN0:
			BCF	ADCON0,CHS2
			BCF	ADCON0,CHS1
			BCF	ADCON0,CHS0
			RETURN
;--------------------------------------------------------------------
; timing: 5
StartADC:
			BSF	ADCON0,GO
			RETURN

;--------------------------------------------------------------------
; out: zero flag is set if ADC conversion finished
; timing: 7
CheckADC:
			BCF	STATUS,Z
			BTFSS	ADCON0,NOT_DONE
			BSF	STATUS,Z
			RETURN
;--------------------------------------------------------------------
; get only highest 8-bits
; out: ADC_Result
; timing: 14
ReadADC_Data:
			RRF	ADRESH,w
			BSF	STATUS,RP0
			RRF	ADRESL &0x7F,W
			BCF	STATUS,RP0
			MOVWF	ADC_Result

			BCF	STATUS,C
			BTFSC	ADRESH,1	; bit 1
			BSF	STATUS,C
			RRF	ADC_Result,f
			MOVF	ADC_Result,w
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
