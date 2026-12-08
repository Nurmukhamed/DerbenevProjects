; Date: 27-Apr-2000 Rev. A
;
;------------------- Project 'WATERKING 2 Water Softener' ---------------

; Status: seems OK
;
; F=4 MHz
; 1 command=1 mks or 2 mks

TRUE	equ	1
FALSE	equ	0

; PIC 16C54 (fully functional version) or 16F84 (test version)

#define PIC16F84	TRUE
#define PIC_NUMBER	1

#define DEBUG	TRUE


		TITLE	"Project"

#if PIC16F84
		LIST P=16F84
#include <p16f84.inc>        ; processor specific variable definitions
	__CONFIG   _CP_OFF & _WDT_ON & _PWRTE_ON & _XT_OSC
#else
		LIST P=16C54A
#include <p16c5x.inc>        ; processor specific variable definitions
	__CONFIG   _CP_OFF & _WDT_ON & _XT_OSC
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
GetNumberOfCycles:
		MOVLW	CyclesTable
		ADDWF	Stage,w
		CALL	GetNumberOfCycles01
		MOVWF	NumberOfCyclesL

		MOVLW	CyclesTable+1
		ADDWF	Stage,w
		CALL	GetNumberOfCycles01
		MOVWF	NumberOfCyclesH
		RETLW	0x00
GetNumberOfCycles01:
		MOVWF	PCL

;--------------------------------------------------------------------
HalfPeriodDelay:
		MOVLW	JumpTable
		ADDWF	Stage,w
		MOVWF	PCL
		
JumpTable:
		GOTO	Delay00
#if 0
		GOTO	Delay01
		GOTO	Delay02
		GOTO	Delay03
		GOTO	Delay04
		GOTO	Delay05
		GOTO	Delay06
		GOTO	Delay07
		GOTO	Delay08
		GOTO	Delay09
		GOTO	Delay10
		GOTO	Delay11
		GOTO	Delay12
		GOTO	Delay13
		GOTO	Delay14
		GOTO	Delay15
		GOTO	Delay16
		GOTO	Delay17
		GOTO	Delay18
		GOTO	Delay19
		GOTO	Delay20
		GOTO	Delay21
		GOTO	Delay22
		GOTO	Delay23
		GOTO	Delay24
		GOTO	Delay25
		GOTO	Delay26
		GOTO	Delay27
		GOTO	Delay28
		GOTO	Delay29
		GOTO	Delay30
		GOTO	Delay31
		GOTO	Delay32
		GOTO	Delay33
		GOTO	Delay34
		GOTO	Delay35
		GOTO	Delay36
		GOTO	Delay37
		GOTO	Delay38
		GOTO	Delay39
		GOTO	Delay40
		GOTO	Delay41
		GOTO	Delay42
		GOTO	Delay43
		GOTO	Delay44
		GOTO	Delay45
		GOTO	Delay46
		GOTO	Delay47
		GOTO	Delay48
		GOTO	Delay49
		GOTO	Delay50
		GOTO	Delay51
		GOTO	Delay52
		GOTO	Delay53
		GOTO	Delay54
		GOTO	Delay55
		GOTO	Delay56
		GOTO	Delay57
		GOTO	Delay58
		GOTO	Delay59
		GOTO	Delay60
		GOTO	Delay61
		GOTO	Delay62
		GOTO	Delay63
		GOTO	Delay64
		GOTO	Delay65
		GOTO	Delay66
		GOTO	Delay67
		GOTO	Delay68
		GOTO	Delay69
#endif

;--------------------------------------------------------------------
CyclesTable:
_C00		SET	D'7536'
		RETLW	LOW	_C00
		RETLW	HIGH	_C00

_C01		SET	D'7497'
		RETLW	LOW	_C01
		RETLW	HIGH	_C01

;--------------------------------------------------------------------
; Delay 10*W cycles
; In: W=delay Value (0x02..0xFF)
Delay_10:
#if !DEBUG
		GOTO	$+1
		GOTO	$+1
		MOVWF	temp
		DECF	temp,f
Delay_10a:
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		NOP
		DECFSZ	temp,f
		GOTO	Delay_10a
		NOP
#endif
#if PIC16F84
		RETURN
#else
		RETLW	0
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
		RETLW	0x00
#endif

;--------------------------------------------------------------------
; 6 cycles (incl. CALL)
GenerateHighOutput:
; Prepare output signals
		MOVLW	(1<<_Out1)
		MOVWF	PORTA
#if PIC16F84
		RETURN
#else
		RETLW	0
#endif

;--------------------------------------------------------------------
; 6 cycles (incl. CALL)
GenerateLowOutput:
; Prepare output signals
		MOVLW	(1<<_Out2)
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
		CALL	UpdateLEDsN
		CALL	DelayS
		DECFSZ	Counter,f
		GOTO	Cycle

		MOVLW	0x00
		MOVWF	Stage
; get corresponding timing value
		CALL	GetNumberOfCycles
Begin0:
		CLRWDT

		MOVLW	1<<_On
		XORWF	Flag,f
		BTFSS	Flag,_On
		CALL	GenerateHighOutput
		BTFSC	Flag,_On
		CALL	GenerateLowOutput
		CALL	HalfPeriodDelay
		DECFSZ	NumberOfCyclesL,f
		GOTO	Begin0
		DECFSZ	NumberOfCyclesH,f
		GOTO	Begin0

		INCF	Stage,f
		MOVLW	.70			; maximum stage number
		SUBWF	Stage,w
		BTFSS	STATUS,C
		GOTO	Begin0
		NOP
; all stages processed

		GOTO	Begin0

;--------------------------------------------------------------------
; 102,0
Delay00:
		MOVLW	D'102'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 101,1
Delay01:
		MOVLW	D'101'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 100,2
Delay02:
		MOVLW	D'100'
		GOTO	DelayProc2

;--------------------------------------------------------------------
; 100,0
Delay03:
		MOVLW	D'100'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 99,1
Delay04:
		MOVLW	D'99'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 99,0
Delay05:
		MOVLW	D'99'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 98,1
Delay06:
		MOVLW	D'98'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 97,2
Delay07:
		MOVLW	D'97'
		GOTO	DelayProc2

;--------------------------------------------------------------------
; 97,0
Delay08:
		MOVLW	D'97'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 96,1
Delay09:
		MOVLW	D'96'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 94,2
Delay10:
		MOVLW	D'94'
		GOTO	DelayProc2

;--------------------------------------------------------------------
; 83,2
Delay11:
		MOVLW	D'83'
		GOTO	DelayProc2

;--------------------------------------------------------------------
; 95,0
Delay05:
		MOVLW	D'95'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 95,0
Delay05:
		MOVLW	D'95'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 95,0
Delay05:
		MOVLW	D'95'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 95,0
Delay05:
		MOVLW	D'95'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 95,0
Delay05:
		MOVLW	D'95'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 95,0
Delay05:
		MOVLW	D'95'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 95,0
Delay05:
		MOVLW	D'95'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 95,0
Delay05:
		MOVLW	D'95'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 95,0
Delay05:
		MOVLW	D'95'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 95,0
Delay05:
		MOVLW	D'95'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 95,0
Delay05:
		MOVLW	D'95'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 95,0
Delay05:
		MOVLW	D'95'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 95,0
Delay05:
		MOVLW	D'95'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 95,0
Delay05:
		MOVLW	D'95'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 95,0
Delay05:
		MOVLW	D'95'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 95,0
Delay05:
		MOVLW	D'95'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 95,0
Delay05:
		MOVLW	D'95'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 95,0
Delay05:
		MOVLW	D'95'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 95,0
Delay05:
		MOVLW	D'95'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 95,0
Delay05:
		MOVLW	D'95'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 95,0
Delay05:
		MOVLW	D'95'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 95,0
Delay05:
		MOVLW	D'95'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 95,0
Delay05:
		MOVLW	D'95'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 95,0
Delay05:
		MOVLW	D'95'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 95,0
Delay05:
		MOVLW	D'95'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 95,0
Delay05:
		MOVLW	D'95'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 95,0
Delay05:
		MOVLW	D'95'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 95,0
Delay05:
		MOVLW	D'95'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 95,0
Delay05:
		MOVLW	D'95'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 95,0
Delay05:
		MOVLW	D'95'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 95,0
Delay05:
		MOVLW	D'95'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 95,0
Delay05:
		MOVLW	D'95'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 95,0
Delay05:
		MOVLW	D'95'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 95,0
Delay05:
		MOVLW	D'95'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 95,0
Delay05:
		MOVLW	D'95'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 95,0
Delay05:
		MOVLW	D'95'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 95,0
Delay05:
		MOVLW	D'95'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 95,0
Delay05:
		MOVLW	D'95'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 95,0
Delay05:
		MOVLW	D'95'
		GOTO	DelayProc

;--------------------------------------------------------------------
DelayProc2:
		NOP
DelayProc1:
		NOP
DelayProc:
#if !DEBUG
		MOVWF	temp
		DECFSZ	temp,f		; 1
		GOTO	$-1		; 2
#endif
		RETLW	0		; 2+2

;--------------------------------------------------------------------
DelayS:
#if !DEBUG
		MOVLW	0xFF
		MOVWF	DelayVal
DelayS1:	CALL	Delay19
		DECFSZ	DelayVal,f
		GOTO	DelayS1
#endif
		RETLW	0

;--------------------------------------------------------------------
_LEDcounterValue	EQU	0x3FF
; Cycles: 15 (incl.CALL) if no LEDs update
;
UpdateLEDs:
#if 0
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
#endif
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

