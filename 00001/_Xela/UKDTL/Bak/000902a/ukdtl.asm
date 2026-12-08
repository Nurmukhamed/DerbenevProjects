; Date: 02-Sep-2000 Rev. A
;
;--------- Project 'UKDTL' -------
; Based on TELESYSTEMS UKDTL schematics
; Telephone: 
; F=32KHz
; 1 command=.125 ms

TRUE	equ	1
FALSE	equ	0

; PIC 12C508A (fully functional version) or 16F84 (test version)

#define 	PIC16F84	1
#define 	DEBUG		1
#define EEPROM	FALSE


			TITLE	"Project"

#if PIC16F84
			LIST P=16F84
#include <p16f84.inc>        ; processor specific variable definitions
			__CONFIG   _CP_OFF & _WDT_OFF & _PWRTE_ON & _LP_OSC
#else
			LIST P=12C508A
#include <p12c508a.inc>        ; processor specific variable definitions
			__CONFIG   _MCLRE_OFF & _CP_OFF & _WDT_OFF & _LP_OSC
#endif

			INCLUDE	"Ram.asm"
			INCLUDE	"Pins.asm"
			INCLUDE "Const.asm"


			ORG	0000h

			GOTO	Start		; 0000

			ORG	0005h

;--------------------------------------------------------------------
Start:
			GOTO	PowerOnInit
Start1:
			GOTO	Init

;--------------------------------------------------------------------
Init:
;--------------------------------------------------------------------
; Read Code From EEPROM
; current code is placed to RAM from CodeArea
#if EEPROM
#else
; for testing only
			MOVLW	BufCodeArea
			MOVWF	FSR
			MOVLW	TestCode0
			MOVWF	INDF
			INCF	FSR,f
			MOVLW	TestCode1
			MOVWF	INDF
			INCF	FSR,f
			MOVLW	TestCode2
			MOVWF	INDF
			INCF	FSR,f
			MOVLW	TestCode3
			MOVWF	INDF
			INCF	FSR,f
			MOVLW	TestCode4
			MOVWF	INDF
; for testing only
			MOVLW	CodeArea
			MOVWF	FSR
			MOVLW	TestCode0
			MOVWF	INDF
			INCF	FSR,f
			MOVLW	TestCode1
			MOVWF	INDF
			INCF	FSR,f
			MOVLW	TestCode2
			MOVWF	INDF
			INCF	FSR,f
			MOVLW	TestCode3
			MOVWF	INDF
			INCF	FSR,f
			MOVLW	TestCode4
			MOVWF	INDF
#endif

; clear code buffer
#if 1
			CLRF	BufCodeArea+0
			CLRF	BufCodeArea+1
			CLRF	BufCodeArea+2
			CLRF	BufCodeArea+3
			CLRF	BufCodeArea+4
#else
			MOVLW	BufCodeArea
			MOVWF	FSR
Init01:			CLRF	INDF
			INCF	FSR,f
			MOVLW	BufCodeAreaEnd+1
			SUBWF	FSR,w
			BTFSS	STATUS,C
			GOTO	Init01
#endif

; set default blocking mode
			BSF	Flag,_BlockDialing
			BSF	Flag,_CheckCode
			BCF	Flag,_CodeBufferOverflow
; set timeout
			CALL	SetDigitTimeout
			CLRF	NumberOfDigitsEntered
; goto aaa

			GOTO	WaitingForReceiverUp
;--------------------------------------------------------------------
WaitingForReceiverUp:
#if PIC16F84
			BTFSC	PORTB,_NOT_OH_In
#else
			BTFSC	GPIO,_NOT_OH_In
#endif
			GOTO	WaitingForReceiverUpRet
; Receiver is UP - low voltage
			GOTO	WaitingForPulse
WaitingForReceiverUpRet:
			GOTO	WaitingForReceiverUp
;--------------------------------------------------------------------
WaitingForPulse:
#if DEBUG
	MOVLW	0x01
	MOVWF	PORTA
#endif

#if PIC16F84
			BTFSS	PORTB,_NOT_OH_In
#else
			BTFSS	GPIO,_NOT_OH_In
#endif
			GOTO	WaitingForPulseRet
; if high voltage in the line

; clear current digit
			CLRF	Digit
			CALL	ClearElapsedTime

			CALL	SetDigitTimeout
			GOTO	GotUpperLevel
WaitingForPulseRet:
			GOTO	WaitingForPulse
;--------------------------------------------------------------------
GotUpperLevel:
#if DEBUG
	MOVLW	0x02
	MOVWF	PORTA
#endif
; check blocking mode
			BTFSS	Flag,_BlockDialing
			GOTO	GotUpperLevel0a
; blocking mode is ON
#if PIC16F84
			BSF	RAMportB,_OH_Out
			MOVF	RAMportB,w
			MOVWF	PORTB
			CALL	Delay60ms
			BCF	RAMportB,_OH_Out
			MOVF	RAMportB,w
			MOVWF	PORTB
#else
			BSF	RAM_GPIO,_OH_Out
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
			CALL	Delay60ms
			BCF	RAM_GPIO,_OH_Out
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
#endif
; timing correction
			MOVLW	LOW	_Timeout_AddOn
			ADDWF	ElapsedTimeL,f
			BTFSC	STATUS,C
			INCF	ElapsedTimeH,f
			MOVLW	HIGH	_Timeout_AddOn
			ADDWF	ElapsedTimeH,f

#if PIC16F84
			BTFSC	PORTB,_NOT_OH_In
#else
			BTFSC	GPIO,_NOT_OH_In
#endif
; might need correction (if the pulse (High voltage>60ms then hung-up))
; this might not work on mechanical phones
			GOTO	GotUpperLevelHU
; if low voltage in the line

GotUpperLevel0a:
			CALL	IncElapsedTime
#if PIC16F84
			BTFSC	PORTB,_NOT_OH_In
#else
			BTFSC	GPIO,_NOT_OH_In
#endif
			GOTO	GotUpperLevel1
; if low voltage in the line
; Set timeout
			CALL	SetDigitTimeout
			CALL	ClearElapsedTime
			BSF	Flag,_CheckDigitTimeout

			INCF	Digit,f
			MOVLW	0x0A+1
			SUBWF	Digit,w
			BTFSS	STATUS,C
			GOTO	GotLowerLevel
; If > 10 pulses then error (too many pulses counted)
			GOTO	DigitOutOfRange
GotUpperLevel1:
			CALL	TimeoutCheck
			IORLW	0
			BTFSS	STATUS,Z
			GOTO	GotUpperLevelRet
; In ElapsedTime>Timeout then we're here
; Hang up
; if buffer not empty then dialing finished
;			MOVF	BufCodeArea+0,f
;			BTFSS	STATUS,Z
;			GOTO	GotUpperLevelRet
GotUpperLevelHU:
			GOTO	Init
GotUpperLevelRet:
			GOTO	GotUpperLevel
;--------------------------------------------------------------------
GotLowerLevel:
#if DEBUG
	MOVLW	0x04
	MOVWF	PORTA
#endif
			CALL	IncElapsedTime

			BTFSS	Flag,_CheckDigitTimeout
			GOTO	GotLowerLevel2

			CALL	SetDigitTimeout
			CALL	TimeoutCheck
			IORLW	0
			BTFSS	STATUS,Z
			GOTO	GotLowerLevel2

; If ElapsedTime > Digit_Timeout Value then we're here (Current digit is dialed)
			BCF	Flag,_CheckDigitTimeout

; if code buffer is full then skip enable code checking and do not place current digit to memory
			BTFSC	Flag,_CodeBufferOverflow
			GOTO	GLL02

; placing current (dialed) digit to memory
			MOVLW	BufCodeArea
			MOVWF	FSR
			MOVF	NumberOfDigitsEntered,w
			ADDWF	FSR,f
			MOVF	Digit,w
			MOVWF	INDF		;(FSR):=Digit

			BTFSS	Flag,_CheckCode
			GOTO	SkipCodeChecking
; check for 'ENABLE' code
; by comparing RAM locations CodeArea and BufCodeArea
;aaa:
			MOVLW	0x00
			MOVWF	temp
ChkCode:
			MOVLW	BufCodeArea
			ADDWF	temp,w
			MOVWF	FSR

			MOVF	INDF,w
			MOVWF	temp1

			MOVLW	CodeArea
			ADDWF	temp,w
			MOVWF	FSR

			MOVF	INDF,w
			SUBWF	temp1,w
			BTFSS	STATUS,Z
			GOTO	DifferentCodes
; codes are the same
			INCF	temp,f
			MOVLW	_CodeLength
			SUBWF	temp,w
			BTFSS	STATUS,C
			GOTO	ChkCode
; finished - both codes are THE SAME

			GOTO	TheSameCodes

TheSameCodes:

#if 0
;$$$			MOVLW	0x04
			SUBWF	INDF,w
			BTFSS	STATUS,Z
			GOTO	GLL01
			INCF	FSR,f
			MOVLW	0x05
			SUBWF	INDF,w
			BTFSS	STATUS,Z
			GOTO	GLL01
#endif
TheSameCodes:
; got the right code
; enable dialing
			BCF	Flag,_BlockDialing
; once the right code is entered do not check for it until the receiver is down
			BCF	Flag,_CheckCode
			CALL	Beep
; finished - codes are different
DifferentCodes:
SkipCodeChecking:
			CLRF	Digit		; clear counter for a new digit
; Increment NumberOfDigitsEntered
; check for too many digits

			BTFSC	Flag,_CodeBufferOverflow
			GOTO	GLL02

			INCF	NumberOfDigitsEntered,f
;			MOVF	NumberOfDigitsEntered,w
;			SUBLW	_MaxNumberOfDigits	; MaxNumberOfDigits-NumberOfDigitsEntered
			MOVLW	_MaxNumberOfDigits
			SUBWF	NumberOfDigitsEntered,w	; MaxNumberOfDigits-NumberOfDigitsEntered
			BTFSS	STATUS,C
			GOTO	GotLowerLevel2
; In NumberOfDigitsEntered>_MaxNumberOfDigits then we're here
			BSF	Flag,_CodeBufferOverflow
			GOTO	GotLowerLevelRet
GLL02:
			CLRF	Digit		; clear counter for a new digit
GotLowerLevel2:
; check for number timeout
			CALL	SetNumberTimeout
			CALL	TimeoutCheck
			IORLW	0
			BTFSS	STATUS,Z
			GOTO	GotLowerLevel2a
; In ElapsedTime > Number_Timeout then we're here

			CALL	SetDigitTimeout
			GOTO	NumberIsDialed

GotLowerLevel2a:
#if PIC16F84
			BTFSS	PORTB,_NOT_OH_In
#else
			BTFSS	GPIO,_NOT_OH_In
#endif
			GOTO	GotLowerLevelRet
; if high voltage in the line
			CALL	SetDigitTimeout
			CALL	ClearElapsedTime
			GOTO	GotUpperLevel
GotLowerLevelRet:
			GOTO	GotLowerLevel

;--------------------------------------------------------------------
Delay60ms:
		MOVLW	.47
		MOVWF	temp	; 2
Delay60ms1:
		GOTO	$+1	;
		GOTO	$+1	;
		GOTO	$+1	;
		NOP	
		DECFSZ	temp,f
		GOTO	Delay60ms1	; 10
		NOP
		GOTO	$+1
		GOTO	$+1
		RETLW	0x00	; 4
; total delay (incl. CALL) =2+10*47+4=480x.125ms=60ms

;--------------------------------------------------------------------
DigitOutOfRange:
#if DEBUG
	MOVLW	0x03
	MOVWF	PORTA
#endif
			GOTO	DigitOutOfRange
;--------------------------------------------------------------------
TooManyDigitsError:
#if DEBUG
	MOVLW	0x07
	MOVWF	PORTA
#endif
			GOTO	TooManyDigitsError
;--------------------------------------------------------------------
NumberIsDialed:
			CALL	ClearElapsedTime
; check for special codes
; '98'
			MOVLW	0x02
			SUBWF	NumberOfDigitsEntered,w
			BTFSS	STATUS,Z
			GOTO	Confirmation
;
#if 1
			MOVLW	BufCodeArea
			MOVWF	FSR
			MOVLW	0x09
			SUBWF	INDF,w
			BTFSS	STATUS,Z
			GOTO	Confirmation
			INCF	FSR,f
			MOVLW	0x08
			SUBWF	INDF,w
			BTFSS	STATUS,Z
			GOTO	Confirmation
; got the right code
			CALL	Beep
			CALL	Beep
#endif
NumberIsDialedRet:
			GOTO	Confirmation
;--------------------------------------------------------------------
; Generate tone 250ms
Confirmation:
#if DEBUG
	MOVLW	0x07
	MOVWF	PORTA
#endif
			MOVLW	.200
			MOVWF	DelayValue
#if PIC16F84
			BSF	RAMportB,_OH_Out
			MOVF	RAMportB,w
			MOVWF	temp
			BCF	RAMportB,_OH_Out
			MOVF	RAMportB,w
#else
			BSF	RAM_GPIO,_OH_Out
			MOVF	RAM_GPIO,w
			MOVWF	temp
			BCF	RAM_GPIO,_OH_Out
			MOVF	RAM_GPIO,w
#endif
Confirmation1:
#if PIC16F84
			MOVF	temp,w
			MOVWF	PORTB
			NOP
			GOTO	$+1

			MOVF	RAMportB,w
			MOVWF	PORTB

#else
			BSF	RAM_GPIO,_OH_Out
			MOVF	RAM_GPIO,w
			MOVWF	temp
			BCF	RAM_GPIO,_OH_Out
			MOVF	RAM_GPIO,w

			MOVF	temp,w
			MOVWF	GPIO

			NOP
			GOTO	$+1
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
#endif
			DECFSZ	DelayValue,f
			GOTO	Confirmation1

			GOTO	Init

;--------------------------------------------------------------------
; Generate tone 250ms
Beep:
			MOVLW	.255
			MOVWF	DelayValue
#if PIC16F84
			BSF	RAMportB,_OH_Out
			MOVF	RAMportB,w
			MOVWF	temp
			BCF	RAMportB,_OH_Out
			MOVF	RAMportB,w

Beep1:
			MOVF	temp,w
			MOVWF	PORTB
			NOP
			GOTO	$+1

			MOVF	RAMportB,w
			MOVWF	PORTB

#else
			BSF	RAM_GPIO,_OH_Out
			MOVF	RAM_GPIO,w
			MOVWF	temp
			BCF	RAM_GPIO,_OH_Out
			MOVF	RAM_GPIO,w

Beep1:
			MOVF	temp,w
			MOVWF	GPIO

			NOP
			GOTO	$+1
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
#endif
			DECFSZ	DelayValue,f
			GOTO	Beep1

			RETLW	0x00

;--------------------------------------------------------------------
ClearElapsedTime:
			CLRF	ElapsedTimeH
			CLRF	ElapsedTimeL
			RETLW	0x00

;--------------------------------------------------------------------
IncElapsedTime:
			INCFSZ	ElapsedTimeL,f
			GOTO	IE0
			INCF	ElapsedTimeH,f
IE0:
			RETLW	0x00

;--------------------------------------------------------------------
TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare higher bytes
			MOVF	TimeoutH,W		;
			SUBWF	ElapsedTimeH,w		;W:=ElapsedTimeH-nn
			BTFSS	STATUS,Z
			GOTO	Cmpr_notz
; Compare lower bytes
			MOVF	TimeoutL,W		;
			SUBWF	ElapsedTimeL,w		;W:=ElapsedTimeL-nn
Cmpr_notz:
			BTFSS	STATUS,C		;C=0 of (-) ElapsedTimeL<SpecifiedTimeL
			GOTO	TE_Exit
; If ElapsedTime>Timeout Value then we're here
Timeout:
			RETLW	0x00
TE_Exit:
			RETLW	0x01			; Timeout hasn't been reached

;--------------------------------------------------------------------
SetDigitTimeout:
			MOVLW	HIGH	_Timeout_1
			MOVWF	TimeoutH
			MOVLW	LOW	_Timeout_1
			MOVWF	TimeoutL
			RETLW	0x00
;--------------------------------------------------------------------
SetNumberTimeout:
			MOVLW	HIGH	_Timeout_5
			MOVWF	TimeoutH
			MOVLW	LOW	_Timeout_5
			MOVWF	TimeoutL
			RETLW	0x00
;--------------------------------------------------------------------
#if DEBUG
Test:
#if PIC16F84
			BCF	RAMportB,_OH_Out
			BTFSC	PORTB,_NOT_OH_In
			BSF	RAMportB,_OH_Out
			MOVF	RAMportB,w
			MOVWF	PORTB		
#else
			BCF	GPIO,_OH_Out
			BTFSC	GPIO,_NOT_OH_In
			BSF	GPIO,_OH_Out
			MOVF	RAM_GPIO,w
			MOVWF	GPIO
#endif
			RETLW	0x00
#endif

;
;--------------------------------------------------------------------
PowerOnInit:
#if !PIC16F84
			MOVLW	(1<<NOT_GPWU)|(1<<PSA)|(1<<PS2)|(1<<PS1)|(1<<PS0) ; |(1<<NOT_GPPU)|(1<<T0CS)|(1<<T0SE)|(1<<PSA)|(1<<PS2)|(1<<PS1)|(1<<PS0)
			OPTION
			MOVLW	_TRIS1
			TRIS	GPIO
#else
; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
			MOVLW	_Init_A
			MOVWF	PORTA		;Set data direction for Port_A
			MOVLW	_Init_B1
			MOVWF	PORTB		;Set data direction for Port_B
; set prescaler to WDT, set 1:128 prescaler rate
; 
			MOVLW	(1<<PSA)|(1<<PS2)|(1<<PS1)|(1<<PS0)
			MOVWF	OPTION_REG
			BCF	STATUS,RP0
			CLRF	RAMportB

			MOVLW	0x00		; disable all interrupts
			MOVWF	INTCON
#endif
; initialize variables
#if PIC16F84
			CLRF	RAMportB
			CLRF	PORTB
			CLRF	PORTA
#else
			CLRF	RAM_GPIO
#endif
			GOTO	Start1

;--------------------------------------------------------------------
#if !PIC16F84
		ORG	0x1FF	; 
; this address contains calibration value
; it should never be overwritten
#endif
		END

