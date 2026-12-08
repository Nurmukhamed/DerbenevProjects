; Date: 2013-0102b
;------- Project 'Sample PIC16F1827' -------
; Status: 

#define CLOCK	D'4000000' ;
#define	PIC16F1827	1
#define DEBUG	0

#define ADC_Hysteresis	5

			TITLE	"PROJECT"
			LIST	P=16f1827      ; list directive to define processor
#include	<p16f1827.inc> ; processor specific variable definitions

;    __CONFIG _CONFIG1, _FOSC_INTOSC & _WDTE_OFF & _PWRTE_OFF & _MCLRE_ON & _CP_OFF & _CPD_OFF & _BOREN_OFF & _CLKOUTEN_ON & _IESO_OFF & _FCMEN_OFF
;    __CONFIG _CONFIG2, _WRT_OFF & _PLLEN_OFF & _STVREN_OFF & _BORV_19 & _LVP_OFF

    __CONFIG _CONFIG1, _FOSC_INTOSC & _WDTE_OFF & _PWRTE_OFF & _MCLRE_OFF & _CP_OFF & _CPD_OFF & _BOREN_OFF & _CLKOUTEN_ON & _IESO_OFF & _FCMEN_OFF
    __CONFIG _CONFIG2, _WRT_OFF & _PLLEN_OFF & _STVREN_OFF & _BORV_19 & _LVP_OFF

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
IntHandle:
			CLRF	INTCON
			RETFIE

#include	"actled16.asm"
#include	"rs232sw.asm"
#include	"adc1827.asm"

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit
			CALL	ProcessActLED_Init
			CALL	InitSerial
			CALL	ADC_Init

			CALL	SetActLED_Ready
#if 0
Loop:
		CLRWDT
			MOVLW	"A"
			CALL	T_SendChar
			MOVLW	"B"
			CALL	T_SendChar
			MOVLW	' '
			CALL	T_SendChar
			MOVLW	CR
			CALL	T_SendChar
			MOVLW	LF
			CALL	T_SendChar
	BRA	Loop

	BCF	LATB,_PB_S0
	NOP
	NOP
	BSF	LATB,_PB_S0
		BRA	Loop

		MOVLW	0x00
		MOVWF	ADC_State
		CALL	ADC_Process

		MOVLW	0x01
		MOVWF	ADC_State
		CALL	ADC_Process

		MOVLW	0x02
		MOVWF	ADC_State
		CALL	ADC_Process
		BRA	Loop
#endif

;--------------------------------------------------------------------
MainCycle:
			CLRWDT
			CALL	ProcessActLED
			CALL	ADC_Process

			BTFSS	Flags,_ADC_ResultUpdated
			GOTO	MainCycle01

			BCF	Flags,_ADC_ResultUpdated

			CALL	MotorControl

			MOVF	ADC_ResultH1,w
			CALL	DisplayHexValue
			MOVF	ADC_ResultL1,w
			CALL	DisplayHexValue
			MOVLW	' '
			CALL	T_SendChar

			MOVF	ADC_ResultH0,w
			CALL	DisplayHexValue
			MOVF	ADC_ResultL0,w
			CALL	DisplayHexValue
			MOVLW	' '
			CALL	T_SendChar

			MOVF	ADC_DeltaH,w
			CALL	DisplayHexValue
			MOVF	ADC_DeltaL,w
			CALL	DisplayHexValue
			MOVLW	' '
			CALL	T_SendChar

			MOVF	Direction,w
			CALL	DisplayHexValue
			MOVLW	' '
			CALL	T_SendChar

			MOVLW	CR
			CALL	T_SendChar
			MOVLW	LF
			CALL	T_SendChar
MainCycle01:
			GOTO	MainCycle

;--------------------------------------------------------------------
CriticalErrorReboot:
			RESET

;--------------------------------------------------------------------
;----------------- Display Hexadecimal Value (Byte) -----------------
DisplayHexValue:
			MOVWF	HexValue
			SWAPF	HexValue,w
; process higher 4 bits
			CALL	DisplayHex01
; Process lower 4 Bits
			MOVF	HexValue,w
			CALL	DisplayHex01
			MOVF	HexValue,w
			RETURN

;--------------------------------------------------------------------
DisplayHex01:
			ANDLW	0Fh
			SUBLW	.10-1
			BTFSC	STATUS,C
			GOTO	NumberL
; Letter (A..F)
			XORLW	0FFh
			ADDLW	'A'
			GOTO	NumberL1
NumberL:
			ADDLW	0F6h	; =-10
			XORLW	0FFh
			ADDLW	'0'
NumberL1:
			GOTO	T_SendChar

;--------------------------------------------------------------------
MotorStop:
			BCF	LATB,_PB_S0
			BCF	LATB,_PB_PWM
			RETURN
;--------------------------------------------------------------------
MotorOnRight:
			BCF	LATB,_PB_S0
			BSF	LATB,_PB_PWM
			RETURN
;--------------------------------------------------------------------
MotorOnLeft:
			BSF	LATB,_PB_S0
			BSF	LATB,_PB_PWM
			RETURN

;--------------------------------------------------------------------
; in: ADC_ResultH1, ADC_ResultL1; ADC_ResultH0, ADC_Result_L0
MotorControl:
#if 0
; compare data from sensors
			MOVF	ADC_ResultH1,w
			SUBWF	ADC_ResultH0,w
			BNZ	MC_CL
			MOVF	ADC_ResultL1,w
			SUBWF	ADC_ResultL0,w
MC_CL:
			BTFSS	STATUS,C
			BRA	MotorControlL
			CALL	MotorOnRight
			BRA	MotorControlRet
MotorControlL:
			CALL	MotorOnLeft
			BRA	MotorControlRet
MotorControlRet:
#endif


; Calculate Delta
			MOVF	ADC_ResultL0,w
			SUBWF	ADC_ResultL1,w
			MOVWF	ADC_DeltaL
			MOVF	ADC_ResultH0,w
			SUBWFB	ADC_ResultH1,w
			MOVWF	ADC_DeltaH
; if (-) then make positive
			MOVLW	_DirectionRight
			BTFSS	ADC_DeltaH,7
			MOVLW	_DirectionLeft
			MOVWF	Direction
#if 1
			BTFSS	ADC_DeltaH,7
			BRA	MC_02
; make positive from negative
			DECF	ADC_DeltaL,f
			INCF	ADC_DeltaL,w
			BTFSC	STATUS,Z
			DECF	ADC_DeltaH,f
			MOVLW	0xFF
			XORWF	ADC_DeltaL,f
			XORWF	ADC_DeltaH,f
MC_02:
#endif
; check Hysteresis


			RETURN
;--------------------------------------------------------------------
PowerOnInit:
			BANKSEL	PORTA ;
			CLRF	PORTA ;Init PORTA
			BANKSEL	LATA  ;Data Latch
			CLRF	LATA ;
			BANKSEL	ANSELA ;
			MOVLW	(1<<_PA0)|(1<<_PA1)
			BANKSEL	TRISA
			MOVLW	_Init_A
			MOVWF	TRISA

			BANKSEL	PORTB
			CLRF	PORTB ;Init PORTB
			BANKSEL	LATB  ;Data Latch
			CLRF	LATB
			BANKSEL	ANSELB ;
			CLRF	ANSELB ;digital I/O
			BANKSEL	TRISB
			MOVLW	_Init_B
			MOVWF	TRISB
; initialize oscillator
; OSC=4MHz: IRCF<3:0>=1101
; SCS<1:0>=1x = internal oscillator block
			BANKSEL	OSCCON
			MOVLW	(1<<SPLLEN)|(1<<IRCF3)|(1<<IRCF2)|(1<<IRCF0)|(1<<SCS1)
			MOVWF	OSCCON

			BANKSEL PORTA

			RETURN

			END
