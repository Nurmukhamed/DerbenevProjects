; Date: 24-Sep-2000 Rev. A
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
; PIC number (1..3)
#define PIC_NUMBER	3

#define DEBUG	0


		TITLE	"Project"

#if PIC16F84
		LIST P=16F84
#include <p16f84.inc>        ; processor specific variable definitions
	__CONFIG   _CP_ON & _WDT_ON & _PWRTE_ON & _XT_OSC
#else
		LIST P=16C54B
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
CyclesTable:
		ADDWF	PCL,f

		RETLW	LOW	_C00
		RETLW	HIGH	_C00

		RETLW	LOW	_C01
		RETLW	HIGH	_C01

		RETLW	LOW	_C02
		RETLW	HIGH	_C02

		RETLW	LOW	_C03
		RETLW	HIGH	_C03

		RETLW	LOW	_C04
		RETLW	HIGH	_C04

		RETLW	LOW	_C05
		RETLW	HIGH	_C05

		RETLW	LOW	_C06
		RETLW	HIGH	_C06

		RETLW	LOW	_C07
		RETLW	HIGH	_C07

		RETLW	LOW	_C08
		RETLW	HIGH	_C08

		RETLW	LOW	_C09
		RETLW	HIGH	_C09

		RETLW	LOW	_C10
		RETLW	HIGH	_C10

		RETLW	LOW	_C11
		RETLW	HIGH	_C11

		RETLW	LOW	_C12
		RETLW	HIGH	_C12

		RETLW	LOW	_C13
		RETLW	HIGH	_C13

		RETLW	LOW	_C14
		RETLW	HIGH	_C14

		RETLW	LOW	_C15
		RETLW	HIGH	_C15

		RETLW	LOW	_C16
		RETLW	HIGH	_C16

		RETLW	LOW	_C17
		RETLW	HIGH	_C17

		RETLW	LOW	_C18
		RETLW	HIGH	_C18

		RETLW	LOW	_C19
		RETLW	HIGH	_C19

		RETLW	LOW	_C20
		RETLW	HIGH	_C20

		RETLW	LOW	_C21
		RETLW	HIGH	_C21

		RETLW	LOW	_C22
		RETLW	HIGH	_C22

		RETLW	LOW	_C23
		RETLW	HIGH	_C23

		RETLW	LOW	_C24
		RETLW	HIGH	_C24

		RETLW	LOW	_C25
		RETLW	HIGH	_C25

		RETLW	LOW	_C26
		RETLW	HIGH	_C26

		RETLW	LOW	_C27
		RETLW	HIGH	_C27

		RETLW	LOW	_C28
		RETLW	HIGH	_C28

		RETLW	LOW	_C29
		RETLW	HIGH	_C29

		RETLW	LOW	_C30
		RETLW	HIGH	_C30

		RETLW	LOW	_C31
		RETLW	HIGH	_C31

		RETLW	LOW	_C32
		RETLW	HIGH	_C32

		RETLW	LOW	_C33
		RETLW	HIGH	_C33

		RETLW	LOW	_C34
		RETLW	HIGH	_C34

		RETLW	LOW	_C35
		RETLW	HIGH	_C35

		RETLW	LOW	_C36
		RETLW	HIGH	_C36

		RETLW	LOW	_C37
		RETLW	HIGH	_C37

		RETLW	LOW	_C38
		RETLW	HIGH	_C38

		RETLW	LOW	_C39
		RETLW	HIGH	_C39

		RETLW	LOW	_C40
		RETLW	HIGH	_C40

		RETLW	LOW	_C41
		RETLW	HIGH	_C41

		RETLW	LOW	_C42
		RETLW	HIGH	_C42

		RETLW	LOW	_C43
		RETLW	HIGH	_C43

		RETLW	LOW	_C44
		RETLW	HIGH	_C44

		RETLW	LOW	_C45
		RETLW	HIGH	_C45

		RETLW	LOW	_C46
		RETLW	HIGH	_C46

		RETLW	LOW	_C47
		RETLW	HIGH	_C47

		RETLW	LOW	_C48
		RETLW	HIGH	_C48

		RETLW	LOW	_C49
		RETLW	HIGH	_C49

		RETLW	LOW	_C50
		RETLW	HIGH	_C50

		RETLW	LOW	_C51
		RETLW	HIGH	_C51

		RETLW	LOW	_C52
		RETLW	HIGH	_C52

		RETLW	LOW	_C53
		RETLW	HIGH	_C53

		RETLW	LOW	_C54
		RETLW	HIGH	_C54

		RETLW	LOW	_C55
		RETLW	HIGH	_C55

		RETLW	LOW	_C56
		RETLW	HIGH	_C56

		RETLW	LOW	_C57
		RETLW	HIGH	_C57

		RETLW	LOW	_C58
		RETLW	HIGH	_C58

		RETLW	LOW	_C59
		RETLW	HIGH	_C59

		RETLW	LOW	_C60
		RETLW	HIGH	_C60

		RETLW	LOW	_C61
		RETLW	HIGH	_C61

		RETLW	LOW	_C62
		RETLW	HIGH	_C62

		RETLW	LOW	_C63
		RETLW	HIGH	_C63

		RETLW	LOW	_C64
		RETLW	HIGH	_C64

		RETLW	LOW	_C65
		RETLW	HIGH	_C65

		RETLW	LOW	_C66
		RETLW	HIGH	_C66

		RETLW	LOW	_C67
		RETLW	HIGH	_C67

		RETLW	LOW	_C68
		RETLW	HIGH	_C68

		RETLW	LOW	_C69
		RETLW	HIGH	_C69

;--------------------------------------------------------------------
HalfPeriodDelay:
		MOVF	Stage,w
		ADDWF	PCL,f
		GOTO	Delay00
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

;--------------------------------------------------------------------
GetNumberOfCycles:
		MOVF	Stage,w
		ADDWF	Stage,w
		CALL	GetNumberOfCycles01
		MOVWF	NumberOfCyclesL

		INCF	Stage,w
		ADDWF	Stage,w
		CALL	GetNumberOfCycles01
		MOVWF	NumberOfCyclesH
		RETLW	0x00
GetNumberOfCycles01:
		GOTO	CyclesTable

;--------------------------------------------------------------------
Start:
		GOTO	PowerOnInit
Start1:
;--------------------------------------------------------------------
; Main Cycle
Begin:
		GOTO	Init
Begin00:	; return point from Init
; set initial LEDs values
		MOVF	SelectedLED,w
		XORLW	0xF0
		MOVWF	PORTB
;
		MOVLW	0x01
		MOVWF	Stage
; get corresponding timing value
		CALL	GetNumberOfCycles
Begin0:
		CLRWDT

		MOVLW	1<<_On
		XORWF	Flag,f
		BTFSS	Flag,_On
; GenerateHighOutput
		MOVLW	(1<<_Out1)
		MOVWF	PORTA

		BTFSC	Flag,_On
; GenerateLowOutput
		MOVLW	(1<<_Out2)
		MOVWF	PORTA

		CALL	HalfPeriodDelay
		DECFSZ	NumberOfCyclesL,f
		GOTO	Begin0
		DECFSZ	NumberOfCyclesH,f
		GOTO	Begin0

		GOTO	UpdateLEDsN
Begin01:	; Return Point
		INCF	Stage,f
		MOVLW	.70			; maximum stage number
		SUBWF	Stage,w
		BTFSS	STATUS,C
		GOTO	Begin0
; all stages processed
		CLRF	Stage		; 
		GOTO	Begin0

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
;_LEDcounterValue	EQU	0x3FF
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
		GOTO	Begin01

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
		GOTO	Start1

#if PIC_NUMBER==1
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
; 82,0
Delay12:
		MOVLW	D'82'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 81,1
Delay13:
		MOVLW	D'81'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 80,0
Delay14:
		MOVLW	D'80'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 79,0
Delay15:
		MOVLW	D'79'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 78,0
Delay16:
		MOVLW	D'78'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 77,1
Delay17:
		MOVLW	D'77'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 76,0
Delay18:
		MOVLW	D'76'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 75,0
Delay19:
		MOVLW	D'75'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 74,0
Delay20:
		MOVLW	D'74'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 73,1
Delay21:
		MOVLW	D'73'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 72,1
Delay22:
		MOVLW	D'74'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 71,1
Delay23:
		MOVLW	D'71'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 70,1
Delay24:
		MOVLW	D'70'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 69,0
Delay25:
		MOVLW	D'69'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 68,0
Delay26:
		MOVLW	D'68'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 67,1
Delay27:
		MOVLW	D'67'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 66,0
Delay28:
		MOVLW	D'66'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 65,1
Delay29:
		MOVLW	D'65'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 64,1
Delay30:
		MOVLW	D'64'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 63,1
Delay31:
		MOVLW	D'63'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 62,1
Delay32:
		MOVLW	D'62'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 61,1
Delay33:
		MOVLW	D'61'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 60,1
Delay34:
		MOVLW	D'60'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 59,1
Delay35:
		MOVLW	D'59'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 58,1
Delay36:
		MOVLW	D'58'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 57,1
Delay37:
		MOVLW	D'57'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 56,1
Delay38:
		MOVLW	D'56'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 55,1
Delay39:
		MOVLW	D'55'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 54,0
Delay40:
		MOVLW	D'54'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 53,1
Delay41:
		MOVLW	D'53'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 52,1
Delay42:
		MOVLW	D'52'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 51,1
Delay43:
		MOVLW	D'51'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 50,1
Delay44:
		MOVLW	D'50'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 49,1
Delay45:
		MOVLW	D'49'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 48,1
Delay46:
		MOVLW	D'48'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 47,1
Delay47:
		MOVLW	D'47'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 46,1
Delay48:
		MOVLW	D'46'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 45,1
Delay49:
		MOVLW	D'45'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 45,0 ?
Delay50:
		MOVLW	D'45'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 44,2
Delay51:
		MOVLW	D'44'
		GOTO	DelayProc2

;--------------------------------------------------------------------
; 43,1
Delay52:
		MOVLW	D'43'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 41,2
Delay53:
		MOVLW	D'41'
		GOTO	DelayProc2

;--------------------------------------------------------------------
; 39,2
Delay54:
		MOVLW	D'39'
		GOTO	DelayProc2

;--------------------------------------------------------------------
; 39,0
Delay55:
		MOVLW	D'39'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 37,2
Delay56:
		MOVLW	D'37'
		GOTO	DelayProc2

;--------------------------------------------------------------------
; 36,0
Delay57:
		MOVLW	D'36'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 35,2
Delay58:
		MOVLW	D'35'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 34,0
Delay59:
		MOVLW	D'34'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 33,1
Delay60:
		MOVLW	D'33'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 32,2
Delay61:
		MOVLW	D'32'
		GOTO	DelayProc2

;--------------------------------------------------------------------
; 32,0
Delay62:
		MOVLW	D'32'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 31,1
Delay63:
		MOVLW	D'31'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 30,2
Delay64:
		MOVLW	D'30'
		GOTO	DelayProc2

;--------------------------------------------------------------------
; 29,2
Delay65:
		MOVLW	D'29'
		GOTO	DelayProc2

;--------------------------------------------------------------------
; 28,2
Delay66:
		MOVLW	D'28'
		GOTO	DelayProc2

;--------------------------------------------------------------------
; 27,2
Delay67:
		MOVLW	D'27'
		GOTO	DelayProc2

;--------------------------------------------------------------------
; 26,2
Delay68:
		MOVLW	D'26'
		GOTO	DelayProc2

;--------------------------------------------------------------------
; 25,2
Delay69:
		MOVLW	D'25'
		GOTO	DelayProc2

#endif
#if PIC_NUMBER==2
;--------------------------------------------------------------------
; 93,2
Delay00:
		MOVLW	D'93'
		GOTO	DelayProc2

;--------------------------------------------------------------------
; 93,0
Delay01:
		MOVLW	D'93'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 92,2
Delay02:
		MOVLW	D'92'
		GOTO	DelayProc2

;--------------------------------------------------------------------
; 92,0
Delay03:
		MOVLW	D'92'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 91,1
Delay04:
		MOVLW	D'91'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 91,0
Delay05:
		MOVLW	D'91'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 90,1
Delay06:
		MOVLW	D'90'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 90,0
Delay07:
		MOVLW	D'90'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 88,0
Delay08:
		MOVLW	D'88'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 86,1
Delay09:
		MOVLW	D'86'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 83,2
Delay10:
		MOVLW	D'83'
		GOTO	DelayProc2

;--------------------------------------------------------------------
; 83,0
Delay11:
		MOVLW	D'83'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 81,2
Delay12:
		MOVLW	D'81'
		GOTO	DelayProc2

;--------------------------------------------------------------------
; 81,1
Delay13:
		MOVLW	D'81'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 80,0
Delay14:
		MOVLW	D'80'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 79,0
Delay15:
		MOVLW	D'79'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 78,0
Delay16:
		MOVLW	D'78'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 77,1
Delay17:
		MOVLW	D'77'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 76,0
Delay18:
		MOVLW	D'76'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 75,0
Delay19:
		MOVLW	D'75'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 74,0
Delay20:
		MOVLW	D'74'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 73,1
Delay21:
		MOVLW	D'73'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 72,1
Delay22:
		MOVLW	D'74'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 71,1
Delay23:
		MOVLW	D'71'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 70,1
Delay24:
		MOVLW	D'70'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 69,0
Delay25:
		MOVLW	D'69'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 68,0
Delay26:
		MOVLW	D'68'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 67,1
Delay27:
		MOVLW	D'67'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 66,0
Delay28:
		MOVLW	D'66'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 65,1
Delay29:
		MOVLW	D'65'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 64,1
Delay30:
		MOVLW	D'64'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 63,1
Delay31:
		MOVLW	D'63'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 62,1
Delay32:
		MOVLW	D'62'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 61,1
Delay33:
		MOVLW	D'61'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 60,1
Delay34:
		MOVLW	D'60'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 59,1
Delay35:
		MOVLW	D'59'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 58,1
Delay36:
		MOVLW	D'58'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 57,1
Delay37:
		MOVLW	D'57'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 56,1
Delay38:
		MOVLW	D'56'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 55,1
Delay39:
		MOVLW	D'55'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 54,0
Delay40:
		MOVLW	D'54'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 53,1
Delay41:
		MOVLW	D'53'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 52,1
Delay42:
		MOVLW	D'52'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 51,1
Delay43:
		MOVLW	D'51'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 50,1
Delay44:
		MOVLW	D'50'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 49,1
Delay45:
		MOVLW	D'49'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 48,1
Delay46:
		MOVLW	D'48'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 47,1
Delay47:
		MOVLW	D'47'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 46,1
Delay48:
		MOVLW	D'46'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 45,1
Delay49:
		MOVLW	D'45'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 45,0 ?
Delay50:
		MOVLW	D'45'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 44,2
Delay51:
		MOVLW	D'44'
		GOTO	DelayProc2

;--------------------------------------------------------------------
; 43,1
Delay52:
		MOVLW	D'43'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 41,2
Delay53:
		MOVLW	D'41'
		GOTO	DelayProc2

;--------------------------------------------------------------------
; 39,2
Delay54:
		MOVLW	D'39'
		GOTO	DelayProc2

;--------------------------------------------------------------------
; 39,0
Delay55:
		MOVLW	D'39'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 37,2
Delay56:
		MOVLW	D'37'
		GOTO	DelayProc2

;--------------------------------------------------------------------
; 36,0
Delay57:
		MOVLW	D'36'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 35,2
Delay58:
		MOVLW	D'35'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 34,0
Delay59:
		MOVLW	D'34'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 33,1
Delay60:
		MOVLW	D'33'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 32,2
Delay61:
		MOVLW	D'32'
		GOTO	DelayProc2

;--------------------------------------------------------------------
; 32,0
Delay62:
		MOVLW	D'32'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 31,1
Delay63:
		MOVLW	D'31'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 30,2
Delay64:
		MOVLW	D'30'
		GOTO	DelayProc2

;--------------------------------------------------------------------
; 29,2
Delay65:
		MOVLW	D'29'
		GOTO	DelayProc2

;--------------------------------------------------------------------
; 28,2
Delay66:
		MOVLW	D'28'
		GOTO	DelayProc2

;--------------------------------------------------------------------
; 27,2
Delay67:
		MOVLW	D'27'
		GOTO	DelayProc2

;--------------------------------------------------------------------
; 26,2
Delay68:
		MOVLW	D'26'
		GOTO	DelayProc2

;--------------------------------------------------------------------
; 25,2
Delay69:
		MOVLW	D'25'
		GOTO	DelayProc2

#endif
#if PIC_NUMBER==3
;--------------------------------------------------------------------
; 96,1
Delay00:
		MOVLW	D'96'
		GOTO	DelayProc1
;--------------------------------------------------------------------
; 96,0
Delay01:
		MOVLW	D'96'
		GOTO	DelayProc
;--------------------------------------------------------------------
; 94,1
Delay02:
		MOVLW	D'94'
		GOTO	DelayProc1
;--------------------------------------------------------------------
; 93,0
Delay03:
		MOVLW	D'93'
		GOTO	DelayProc
;--------------------------------------------------------------------
; 91,0
Delay04:
		MOVLW	D'91'
		GOTO	DelayProc
;--------------------------------------------------------------------
; 90,0
Delay05:
		MOVLW	D'90'
		GOTO	DelayProc
;--------------------------------------------------------------------
; 87,0
Delay06:
		MOVLW	D'87'
		GOTO	DelayProc
;--------------------------------------------------------------------
; 86,0
Delay07:
		MOVLW	D'86'
		GOTO	DelayProc
;--------------------------------------------------------------------
; 85,2
Delay08:
		MOVLW	D'85'
		GOTO	DelayProc2
;--------------------------------------------------------------------
; 84,2
Delay09:
		MOVLW	D'84'
		GOTO	DelayProc2
;--------------------------------------------------------------------
; 83,2
Delay10:
		MOVLW	D'83'
		GOTO	DelayProc2
;--------------------------------------------------------------------
; 83,0
Delay11:
		MOVLW	D'83'
		GOTO	DelayProc
;--------------------------------------------------------------------
; 82,0
Delay12:
		MOVLW	D'82'
		GOTO	DelayProc
;--------------------------------------------------------------------
; 81,1
Delay13:
		MOVLW	D'81'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 80,0
Delay14:
		MOVLW	D'80'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 79,0
Delay15:
		MOVLW	D'79'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 78,0
Delay16:
		MOVLW	D'78'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 77,1
Delay17:
		MOVLW	D'77'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 76,0
Delay18:
		MOVLW	D'76'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 75,0
Delay19:
		MOVLW	D'75'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 74,0
Delay20:
		MOVLW	D'74'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 73,1
Delay21:
		MOVLW	D'73'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 72,1
Delay22:
		MOVLW	D'74'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 71,1
Delay23:
		MOVLW	D'71'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 70,1
Delay24:
		MOVLW	D'70'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 69,0
Delay25:
		MOVLW	D'69'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 68,0
Delay26:
		MOVLW	D'68'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 67,1
Delay27:
		MOVLW	D'67'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 66,0
Delay28:
		MOVLW	D'66'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 65,1
Delay29:
		MOVLW	D'65'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 64,1
Delay30:
		MOVLW	D'64'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 63,1
Delay31:
		MOVLW	D'63'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 62,1
Delay32:
		MOVLW	D'62'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 61,1
Delay33:
		MOVLW	D'61'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 60,1
Delay34:
		MOVLW	D'60'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 59,1
Delay35:
		MOVLW	D'59'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 58,1
Delay36:
		MOVLW	D'58'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 57,1
Delay37:
		MOVLW	D'57'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 56,1
Delay38:
		MOVLW	D'56'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 55,1
Delay39:
		MOVLW	D'55'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 54,0
Delay40:
		MOVLW	D'54'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 53,1
Delay41:
		MOVLW	D'53'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 52,1
Delay42:
		MOVLW	D'52'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 51,1
Delay43:
		MOVLW	D'51'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 50,1
Delay44:
		MOVLW	D'50'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 49,1
Delay45:
		MOVLW	D'49'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 48,1
Delay46:
		MOVLW	D'48'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 47,1
Delay47:
		MOVLW	D'47'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 46,1
Delay48:
		MOVLW	D'46'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 45,1
Delay49:
		MOVLW	D'45'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 45,0 ?
Delay50:
		MOVLW	D'45'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 44,2
Delay51:
		MOVLW	D'44'
		GOTO	DelayProc2

;--------------------------------------------------------------------
; 43,1
Delay52:
		MOVLW	D'43'
		GOTO	DelayProc1

;--------------------------------------------------------------------
; 41,2
Delay53:
		MOVLW	D'41'
		GOTO	DelayProc2

;--------------------------------------------------------------------
; 39,2
Delay54:
		MOVLW	D'39'
		GOTO	DelayProc2

;--------------------------------------------------------------------
; 39,0
Delay55:
		MOVLW	D'39'
		GOTO	DelayProc

;--------------------------------------------------------------------
; 37,2
Delay56:
		MOVLW	D'37'
		GOTO	DelayProc2

;--------------------------------------------------------------------
; 36,0
Delay57:
		MOVLW	D'36'
		GOTO	DelayProc
;--------------------------------------------------------------------
; 35,2
Delay58:
		MOVLW	D'35'
		GOTO	DelayProc
;--------------------------------------------------------------------
; 34,0
Delay59:
		MOVLW	D'34'
		GOTO	DelayProc
;--------------------------------------------------------------------
; 33,1
Delay60:
		MOVLW	D'33'
		GOTO	DelayProc1
;--------------------------------------------------------------------
; 32,2
Delay61:
		MOVLW	D'32'
		GOTO	DelayProc2
;--------------------------------------------------------------------
; 32,0
Delay62:
		MOVLW	D'32'
		GOTO	DelayProc
;--------------------------------------------------------------------
; 31,1
Delay63:
		MOVLW	D'31'
		GOTO	DelayProc1
;--------------------------------------------------------------------
; 30,2
Delay64:
		MOVLW	D'30'
		GOTO	DelayProc2
;--------------------------------------------------------------------
; 29,2
Delay65:
		MOVLW	D'29'
		GOTO	DelayProc2
;--------------------------------------------------------------------
; 28,2
Delay66:
		MOVLW	D'28'
		GOTO	DelayProc2
;--------------------------------------------------------------------
; 27,2
Delay67:
		MOVLW	D'27'
		GOTO	DelayProc2
;--------------------------------------------------------------------
; 26,2
Delay68:
		MOVLW	D'26'
		GOTO	DelayProc2
;--------------------------------------------------------------------
; 25,2
Delay69:
		MOVLW	D'25'
		GOTO	DelayProc2
#endif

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
Init:
; Initialize variables
		MOVLW	B'00110011'	;B'11001100'
		MOVWF	Wrk0
; 
		MOVLW	(1<<_LED1)
		MOVWF	SelectedLED

		CLRF	LEDcounterL
		CLRF	LEDcounterH
		GOTO	Begin00

		END

