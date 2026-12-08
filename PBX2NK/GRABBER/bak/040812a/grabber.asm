; Date: 2004-0811
;------- Project 'Nokia ACI protocol data grabber' -------
; Status: 

#define CLOCK	D'7372800'
#define	PIC16F88	1
#define DEBUG	0


			TITLE	"PROJECT"

			LIST P=16F88
#include <p16f88.inc>        ; processor specific variable definitions
		__CONFIG	_CONFIG1,_CP_OFF & _HS_OSC & _WDT_OFF & _MCLR_OFF & _CPD_OFF  & _BODEN_OFF & _PWRTE_ON & _DEBUG_OFF & _LVP_OFF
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
;	CALL	GetBinaryData

	CALL	Delay6000
	CALL	StartPulseGen
#if 0
_DelayWait	EQU	D'540'		; n*60
		MOVLW	HIGH	_DelayWait
		MOVWF	DelayCounterH
		MOVLW	LOW	_DelayWait
		MOVWF	DelayCounterL
		CALL	DelayProc
#endif
	CALL	GetBinaryData
	CALL	SendBinaryData

	CALL	RedLED_On
; halt
Loop:
;	CALL	GetBinaryData
;	CALL	SendBinaryData
	GOTO	Loop

;	GOTO	SendData
;	GOTO	TestSerial
;--------------------------------------------------------------------
MainCycle:
			CLRWDT
			GOTO	MainCycle

;--------------------------------------------------------------------
SetIO_HighZ:
			BSF	STATUS,RP0
			BSF	TRISB &0x7F,_IO	; TRISB
			BCF	STATUS,RP0
			RETURN
;--------------------------------------------------------------------
SetIO_Low:
; reprogram to out
			BSF	STATUS,RP0
			BCF	TRISB &0x7F,_IO	; TRISB
			BCF	STATUS,RP0

			BCF	RAMportB,_IO
			MOVF	RAMportB,w
			MOVWF	PORTB
			RETURN
;--------------------------------------------------------------------
SetIO_High:
; reprogram to out
			BSF	STATUS,RP0
			BCF	TRISB &0x7F,_IO	; TRISB
			BCF	STATUS,RP0

			BSF	RAMportB,_IO
			MOVF	RAMportB,w
			MOVWF	PORTB
			RETURN

;--------------------------------------------------------------------
StartPulseTest:

StartPulseTestLoop:
		CALL	RedLED_On
		CALL	StartPulseGen
		CALL	RedLED_Off
		CALL	Delay6000
			GOTO	StartPulseTestLoop
;--------------------------------------------------------------------
StartPulseGen:
		CALL	SetIO_HighZ
		CALL	Delay808
		CALL	SetIO_High
		CALL	Delay194
		CALL	SetIO_Low
		CALL	Delay32
		CALL	SetIO_High
;		CALL	Delay34
		CALL	SetIO_HighZ
			RETURN

;--------------------------------------------------------------------
_Delay6000	EQU	D'6000'
Delay6000:
		MOVLW	HIGH	_Delay6000
		MOVWF	DelayCounterH
		MOVLW	LOW	_Delay6000
		MOVWF	DelayCounterL
		GOTO	DelayProc
;--------------------------------------------------------------------
_Delay808	EQU	D'808'
Delay808:
		MOVLW	HIGH	_Delay808
		MOVWF	DelayCounterH
		MOVLW	LOW	_Delay808
		MOVWF	DelayCounterL
		GOTO	DelayProc
;--------------------------------------------------------------------
_Delay194	EQU	D'194'
Delay194:
		MOVLW	HIGH	_Delay194
		MOVWF	DelayCounterH
		MOVLW	LOW	_Delay194
		MOVWF	DelayCounterL
		GOTO	DelayProc
;--------------------------------------------------------------------
_Delay34	EQU	D'34'
Delay34:
		MOVLW	HIGH	_Delay34
		MOVWF	DelayCounterH
		MOVLW	LOW	_Delay34
		MOVWF	DelayCounterL
		GOTO	DelayProc
;--------------------------------------------------------------------
_Delay32	EQU	D'32'
Delay32:
		MOVLW	HIGH	_Delay32
		MOVWF	DelayCounterH
		MOVLW	LOW	_Delay32
		MOVWF	DelayCounterL
		GOTO	DelayProc
;--------------------------------------------------------------------
DelayProc:
		CALL	Delay120us
		DECF	DelayCounterL,f
		INCF	DelayCounterL,w
		BTFSS	STATUS,Z
		GOTO	DelayProc01
		DECF	DelayCounterH,f
		INCF	DelayCounterH,w
		BTFSS	STATUS,Z
DelayProc01:	GOTO	DelayProc
;		GOTO	DelayProcRet
DelayProcRet:
		RETURN		

;--------------------------------------------------------------------
; appx 221 cmd
Delay120us:
;		NOP
;		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		MOVLW	D'50'
		MOVWF	DelayProcCounter
Delay120us01:
		NOP
		DECFSZ	DelayProcCounter,f
		GOTO	Delay120us01		; *4
		NOP
		RETURN
;--------------------------------------------------------------------
GetBinaryData:
		CALL	SetIO_HighZ

		MOVLW	_RX_BufferLength
		MOVWF	BinaryDataCounter
		MOVLW	RX_Buffer
		MOVWF	FSR
GetBinaryData01:
		MOVLW	0x80
		MOVWF	BinaryDataMask
		CLRF	INDF
GetBinaryData02:
		CLRWDT
		CALL	DelayN15	;N15
		MOVF	BinaryDataMask,w
		CALL	ReadDataPort	; 7
		BTFSS	STATUS,Z
		IORWF	INDF,f
		BCF	STATUS,C
		RRF	BinaryDataMask,f
		BTFSS	STATUS,C
		GOTO	GetBinaryData02c
; continue with tne next address
		NOP
		INCF	FSR,f
		DECFSZ	BinaryDataCounter,f
		GOTO	GetBinaryData01
; done
		RETURN
GetBinaryData02c:
		NOP
		GOTO	$+1
		GOTO	$+1
		GOTO	GetBinaryData02

;--------------------------------------------------------------------
SendBinaryData:
		  	CALL	InitSerialTX
			CALL	InitSerialRX

		MOVLW	_RX_BufferLength
		MOVWF	BinaryDataCounter
		MOVLW	RX_Buffer
		MOVWF	FSR

SendBinaryData01:
	CALL	RedLED_On
		MOVF	INDF,w
 		CALL	SendByte
;  check if sending still in progress
SendBinaryData02:
		CALL	CheckTX_Status
		BTFSS	STATUS,Z
		GOTO	SendBinaryData02
	CALL	RedLED_Off

		INCF	FSR,f
		DECFSZ	BinaryDataCounter,f
		GOTO	SendBinaryData01
			RETURN

;--------------------------------------------------------------------
; out: zero flag is set if 0x0
; Timing: 7
ReadDataPort:
		BCF	STATUS,Z
		BTFSC	PORTB,_NotDataIn
		BSF	STATUS,Z
		RETURN
;--------------------------------------------------------------------
DelayN33:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1

			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			NOP
			NOP
DelayN15:
			GOTO	$+1

			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			NOP
			RETURN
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

; set all AN bits to analog inputs except AN6(RB7)and AN5(RB6)
			MOVLW	0x1F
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

; disable TMR1
			BCF	T1CON,TMR1ON
			BCF	T1CON,T1RUN
; internal Timer1 clock selection
			BCF	T1CON,TMR1CS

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
