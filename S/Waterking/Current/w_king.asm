; Date: 27-Apr-2000 Rev. A
;
;------------------- Project 'WATERKING Water Softener' ---------------

; Status: seems OK
;
; F=4 MHz
; 1 command=1 mks or 2 mks

TRUE	equ	1
FALSE	equ	0

; PIC 16C54 (fully functional version) or 16F84 (test version)

#define PIC16F84	TRUE

#define DEBUG	FALSE


		TITLE	"Project"

#if PIC16F84
		LIST P=16F84
#include <p16f84.inc>        ; processor specific variable definitions
	__CONFIG   _CP_ON & _WDT_ON & _PWRTE_ON & _XT_OSC
#else
		LIST P=16C54A
#include <p16c5x.inc>        ; processor specific variable definitions
	__CONFIG   _CP_ON & _WDT_ON & _XT_OSC
#endif

		INCLUDE	"Ram.asm"
		INCLUDE	"Pins.asm"
		INCLUDE "Const.asm"


		ORG	0000h

		GOTO	Start		; 0000
#if PIC16F84
		NOP			; 0002
		NOP			; 0002
		NOP			; 0003
		GOTO	Interrupt	; 0004
;--------------------------------------------------------------------
Interrupt:
		CLRF	INTCON
		RETFIE
#endif

;--------------------------------------------------------------------
Init:
; Initialize variables
		MOVLW	B'00110011'	;B'11001100'
		MOVWF	Wrk0
; 
		MOVLW	(1<<_LED1)
		MOVWF	SelectedLED

		CLRF	LEDcounterL
		CLRF	LEDcounterH
#if PIC16F84
		RETURN
#else
		RETLW	0
#endif

;--------------------------------------------------------------------
; 8 cycles (incl. CALL)
GenerateOutput:
; Prepare output signals
		RRF	Wrk0,w
		RRF	Wrk0,f
		ANDLW	(1<<_Out1)+(1<<_Out2)
		MOVWF	PORTA
#if PIC16F84
		RETURN
#else
		RETLW	0
#endif

;--------------------------------------------------------------------
PowerOnInit:
#if PIC16F84
; Set Page 0
;		BCF	STATUS,RP0	; this seems to be unnecessary
#else
; Set Program Page 0 (00h-1ffh)
		BCF	STATUS,PA1	; this seems to be unnecessary
		BCF	STATUS,PA0
#endif

#if PIC16F84
; Set Bank 1 (80h -ffh)
		BSF	STATUS,RP0
		MOVLW	_Init_A
		MOVWF	PORTA		; Set data direction for PORTA
		MOVLW	_Init_B
		MOVWF	PORTB		; Set data direction for PORTB
		BCF	STATUS,RP0
#else
		MOVLW	_Init_A
		TRIS	PORTA		; Set data direction for PORTA
		MOVLW	_Init_B
		TRIS	PORTB		; Set data direction for PORTB
#endif
; set prescaler to WDT, set 1:128 prescaler rate
; 
#if PIC16F84
		CLRWDT
		CLRF	TMR0
		MOVLW	B'1000000'|(1<<PSA)+(1<<PS0)+(1<<PS1)+(1<<PS2)
		MOVLW	OPTION_REG
#else
		CLRWDT
		CLRF	TMR0
		MOVLW	(0<<T0CS)+(0<<T0SE)+(1<<PSA)+(1<<PS0)+(1<<PS1)+(1<<PS2)
		OPTION
#endif
		CLRF	PORTA		; 
		CLRF	PORTB		; turn off everything
		CLRF	RAMportA
#if PIC16F84
		RETURN
#else
		RETLW	0
#endif

;--------------------------------------------------------------------
Start:
		CALL	PowerOnInit

;--------------------------------------------------------------------
; Main Cycle
Begin:
		CALL	Init

; Start-up diagnostics

		MOVLW	.4+1
		MOVWF	Counter
Cycle:
		CLRWDT
		CALL UpdateLEDsN
		CALL	DelayS
		DECFSZ	Counter,f
		GOTO	Cycle

Begin0:
		CLRWDT
;	CALL UpdateLEDsN
;	goto Begin0
;##
		CALL	GenerateOutput
		CALL	Delay10

		CALL	GenerateOutput
		CALL	Delay05

		CALL	GenerateOutput
		CALL	Delay13

		CALL	GenerateOutput
		CALL	Delay03

		CALL	GenerateOutput
		CALL	Delay09

		CALL	GenerateOutput
		CALL	Delay07

		CALL	GenerateOutput
		CALL	Delay13

		CALL	GenerateOutput
		CALL	Delay03

		CALL	GenerateOutput
		CALL	Delay12

		CALL	GenerateOutput
		CALL	Delay06

		CALL	GenerateOutput
		CALL	Delay14

		CALL	GenerateOutput
		CALL	Delay08

		CALL	GenerateOutput
		CALL	Delay09

		CALL	GenerateOutput
		CALL	Delay07

		CALL	GenerateOutput
		CALL	Delay10

		CALL	GenerateOutput
		CALL	Delay04

		CALL	GenerateOutput
		CALL	Delay10

		CALL	GenerateOutput
		CALL	Delay05

		CALL	GenerateOutput
		CALL	Delay16

		CALL	GenerateOutput
		CALL	Delay08

		CALL	GenerateOutput
		CALL	Delay09

		CALL	GenerateOutput
		CALL	Delay07

		CALL	GenerateOutput
		CALL	Delay14

		CALL	GenerateOutput
		CALL	Delay08

		CALL	GenerateOutput
		CALL	Delay19

		CALL	GenerateOutput
; 6 cycles delay
	RRF	Wrk0,w
	RRF	Wrk0,f
	ANDLW	(1<<_Out1)+(1<<_Out2)
	MOVWF	PORTA

		CALL	Delay13

		CALL	GenerateOutput
		CALL	Delay03

		CALL	GenerateOutput
		CALL	Delay09

		CALL	GenerateOutput
		CALL	Delay07

		CALL	GenerateOutput
		CALL	Delay10

		CALL	GenerateOutput
		CALL	Delay04

		CALL	GenerateOutput
		CALL	Delay12

		CALL	GenerateOutput
		CALL	Delay06

		CALL	GenerateOutput
		CALL	Delay11

		CALL	GenerateOutput
		CALL	Delay02

		CALL	GenerateOutput
		CALL	Delay12

		CALL	GenerateOutput
		CALL	Delay06

		CALL	GenerateOutput
		CALL	Delay13

		CALL	GenerateOutput
		CALL	Delay03

		CALL	GenerateOutput
		CALL	Delay15

		CALL	GenerateOutput
; 6 cycles delay
	RRF	Wrk0,w
	RRF	Wrk0,f
	ANDLW	(1<<_Out1)+(1<<_Out2)
	MOVWF	PORTA

		CALL	Delay11

		CALL	GenerateOutput
		CALL	Delay02

		CALL	GenerateOutput
		CALL	Delay10

		CALL	GenerateOutput
		CALL	Delay05

		CALL	GenerateOutput
		CALL	Delay10

		CALL	GenerateOutput
		CALL	Delay04

		CALL	GenerateOutput
		CALL	Delay17

		CALL	GenerateOutput
; 6 cycles delay
	RRF	Wrk0,w
	RRF	Wrk0,f
	ANDLW	(1<<_Out1)+(1<<_Out2)
	MOVWF	PORTA

		CALL	Delay11

		CALL	GenerateOutput
		CALL	Delay02

		CALL	GenerateOutput
		CALL	Delay15

		CALL	GenerateOutput
; 6 cycles delay
	RRF	Wrk0,w
	RRF	Wrk0,f
	ANDLW	(1<<_Out1)+(1<<_Out2)
	MOVWF	PORTA
;##
		CALL	Delay18
		CALL	UpdateLEDs

		CALL	GenerateOutput
		CALL	Delay08

		CALL	GenerateOutput
		CALL	Delay12

		CALL	GenerateOutput
		CALL	Delay06

		CALL	GenerateOutput
		CALL	Delay11

		CALL	GenerateOutput
		GOTO	$+1		; 13-8=5-3=2

		GOTO	Begin0

;--------------------------------------------------------------------
Delay01:
		RETLW	0
;--------------------------------------------------------------------
; 13-8 mks=5
Delay02:				;
		NOP
		RETLW	0		; 2+2

;--------------------------------------------------------------------
; 18-8 mks=10
Delay03:				;
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		RETLW	0		; 2+2

;--------------------------------------------------------------------
; 24-8 mks=16
Delay04:				; 6+3*3=15
		MOVLW	D'3'		; 1
		GOTO	DelayProc

;--------------------------------------------------------------------
DelayProc1:
#if !DEBUG
		GOTO	$+1
#endif
DelayProc:
#if !DEBUG
		MOVWF	temp
		DECFSZ	temp,f		; 1
		GOTO	$-1		; 2
#endif
		RETLW	0		; 2+2

;--------------------------------------------------------------------
; 29-8 mks=21
Delay05:				; 6+3*5=21
		MOVLW	D'5'-1		; 1
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 35-8 mks=27
Delay06:				; 6+3*7=27
		MOVLW	D'7'-1		; 1
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 40-8 mks=32
Delay07:				; 6+3*8=31
		MOVLW	D'8'		; 1
		GOTO	DelayProc

;--------------------------------------------------------------------
; 47-8 mks=39
Delay08:				; 6+3*11=39
		MOVLW	D'11'-1		; 1
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 54-8 mks=46
Delay09:				; 6+3*13=45
		MOVLW	D'13'		; 1
		GOTO	DelayProc

;--------------------------------------------------------------------
; 65-8 mks=57
Delay10:				; 6+3*17=57
		MOVLW	D'17'-1		; 1
		GOTO	DelayProc1
;--------------------------------------------------------------------
; 77-8 mks=69
Delay11:				; 6+3*21=69
		MOVLW	D'21'-1		; 1
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 150-8 mks=142
Delay12:				; 6+3*45=141
		MOVLW	D'45'		; 1
		GOTO	DelayProc

;--------------------------------------------------------------------
; 163-8 mks=155
Delay13:				; 6+3*49=153
		MOVLW	D'49'		; 1
		NOP
		GOTO	DelayProc

;--------------------------------------------------------------------
; 226-8 mks=218
Delay14:				; 6+3*70=216
		MOVLW	D'70'		; 1
		NOP
		GOTO	DelayProc

;--------------------------------------------------------------------
; 270-8 mks=262
Delay15:				; 6+3*85=261
		MOVLW	D'85'		; 1
		GOTO	DelayProc
;--------------------------------------------------------------------
; 317-8 mks=309
Delay16:				; 6+3*101=309
		MOVLW	D'101'-1		; 1
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 362-8 mks=354
Delay17:				; 6+3*116=354
		MOVLW	D'116'-1		; 1
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 500-15-8 mks=477
Delay18:				; 6+3*157=477
		MOVLW	D'157'-1		; 1
		GOTO	DelayProc1
;--------------------------------------------------------------------
; 545-8 mks=537
Delay19:				; 6+3*177=537
		MOVLW	D'177'-1		; 1
		GOTO	DelayProc1

;--------------------------------------------------------------------
DelayS:
		MOVLW	0xFF
		MOVWF	DelayVal
DelayS1:	CALL	Delay19
		DECFSZ	DelayVal,f
		GOTO	DelayS1
		RETLW	0

;--------------------------------------------------------------------
_LEDcounterValue	EQU	0x3FF
; Cycles: 15 (incl.CALL) if no LEDs update
;
UpdateLEDs:
#if !DEBUG
		INCFSZ	LEDcounterL,f
		GOTO	$+2
		INCF	LEDcounterH,f
; compare higher bytes
		MOVLW	HIGH _LEDcounterValue
		SUBWF	LEDcounterH,w
		BTFSS	STATUS,Z
		GOTO	UpdateLEDs01
; compare lower bytes
		MOVLW	LOW _LEDcounterValue
		SUBWF	LEDcounterL,w
		BTFSS	STATUS,Z
		GOTO	UpdateLEDs02
#endif
		CLRF	LEDcounterL
		CLRF	LEDcounterH

UpdateLEDsN:
		MOVLW	0x01
		ANDWF	SelectedLED,w
		BTFSC	STATUS,Z
		GOTO	UpdateLEDs00
		MOVLW	(1<<_LED1)
		MOVWF	SelectedLED
UpdateLEDs00:
; UpdateLEDs
		MOVF	SelectedLED,w
		XORLW	0xF0
		MOVWF	PORTB

; prepare for next LED
		RLF	SelectedLED,f
		
		BCF	SelectedLED,0
		BTFSC	STATUS,C
		BSF	SelectedLED,0	; cyclic rotation
		GOTO	UpdateLEDsRet

UpdateLEDs01:
		GOTO	$+1
		NOP
UpdateLEDs02:

UpdateLEDsRet:
		RETLW	0

		END

