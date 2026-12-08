; Date: 30-Aug-2000 Rev. A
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


			TITLE	"Project"

#if PIC16F84
			LIST P=16F84
#include <p16f84.inc>        ; processor specific variable definitions
			__CONFIG   _CP_OFF & _WDT_ON & _PWRTE_ON & _LP_OSC
#else
			LIST P=12C508A
#include <p12c508a.inc>        ; processor specific variable definitions
			__CONFIG   _MCLRE_OFF & _CP_OFF & _WDT_ON & _LP_OSC
#endif

			INCLUDE	"Ram.asm"
			INCLUDE	"Pins.asm"
			INCLUDE "Const.asm"


			ORG	0000h

			GOTO	Start		; 0000

			ORG	0005h

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit
; Set initial State
			MOVLW	_Init
			MOVWF	State
;--------------------------------------------------------------------
; Main Cycle
Begin:
			CLRWDT

;#if DEBUG
;			CALL	Confirmation
;			CALL	Test
;#else
			CALL	Branch
;#endif
			GOTO	Begin

;--------------------------------------------------------------------
Branch:
; check validity (range) of State
			MOVLW	_NumberOfStates
			SUBWF	State,w
			BTFSC	STATUS,C
			GOTO	BranchError
			MOVF	State,w
			ADDWF	PCL,f
BranchError:		
			GOTO	Init
;--------------------------------------------------------------------
BranchTableBegin:
			GOTO	Init
_Init			EQU	$-BranchTableBegin
			GOTO	WaitingForReceiverUp
_WaitingForReceiverUp	EQU	$-BranchTableBegin
			GOTO	WaitingForPulse
_WaitingForPulse	EQU	$-BranchTableBegin
			GOTO	GotUpperLevel
_GotUpperLevel		EQU	$-BranchTableBegin
			GOTO	GotLowerLevel
_GotLowerLevel		EQU	$-BranchTableBegin
			GOTO	DigitOutOfRange
_DigitOutOfRange	EQU	$-BranchTableBegin
			GOTO	TooManyDigitsError
_TooManyDigitsError	EQU	$-BranchTableBegin
			GOTO	NumberIsDialed
_NumberIsDialed		EQU	$-BranchTableBegin
			GOTO	Confirmation
_Confirmation		EQU	$-BranchTableBegin
_NumberOfStates		EQU	$-BranchTableBegin+1

;--------------------------------------------------------------------
Init:
; clear code buffer
			MOVLW	BufCodeArea
			MOVWF	FSR
Init01:			CLRF	INDF
			INCF	FSR,f
			MOVLW	BufCodeAreaEnd+1
			SUBWF	FSR,w
			BTFSS	STATUS,C
			GOTO	Init01

; set default blocking mode
			BSF	Flag,_BlockDialing
			BSF	Flag,_CheckCode
			BCF	Flag,_CodeBufferOverflow
; change state
			MOVLW	_WaitingForReceiverUp
			MOVWF	State
; set timeout
			CALL	SetDigitTimeout
			CLRF	NumberOfDigitsEntered
			RETLW	0x00
;--------------------------------------------------------------------
WaitingForReceiverUp:
#if PIC16F84
			BTFSC	PORTB,_NOT_OH_In
#else
			BTFSC	GPIO,_NOT_OH_In
#endif
			GOTO	WaitingForReceiverUpRet
; Receiver is UP - low voltage
; change state
			MOVLW	_WaitingForPulse
			MOVWF	State
WaitingForReceiverUpRet:
			RETLW	0x00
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
; change state
			CALL	SetDigitTimeout
			MOVLW	_GotUpperLevel
			MOVWF	State
WaitingForPulseRet:
			RETLW	0x00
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
			BSF	RAMportB,_OH_Out
			MOVF	RAMportB,w
			MOVWF	PORTB
			CALL	Delay60ms
			BCF	RAMportB,_OH_Out
			MOVF	RAMportB,w
			MOVWF	PORTB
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
			MOVLW	_GotLowerLevel
			MOVWF	State
; Set number timeout
			CALL	SetNumberTimeout
			CALL	ClearElapsedTime
			BSF	Flag,_CheckDigitTimeout

			INCF	Digit,f
			MOVLW	0x0A+1
			SUBWF	Digit,w
			BTFSS	STATUS,C
			GOTO	GotUpperLevel1
; If > 10 pulses then error (too many pulses counted)
			MOVLW	_DigitOutOfRange
			MOVWF	State
			GOTO	GotUpperLevelRet
GotUpperLevel1:
			CALL	TimeoutCheck
			IORLW	0
			BTFSS	STATUS,Z
			GOTO	GotUpperLevelRet
; In ElapsedTime>Timeout then we're here
; Hang up
; if buffer not empty then dialing finished
			MOVF	BufCodeArea+0,f
			BTFSS	STATUS,Z
			GOTO	GotUpperLevelRet
GotUpperLevelHU:
			MOVLW	_Init
			MOVWF	State
			GOTO	GotUpperLevelRet
GotUpperLevelRet:
			RETLW	0x00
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

; if code fuffer is full then skip enable code checking and do not place current digit to memory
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
			GOTO	GLL01
; check for 'ENABLE' code
; '45'
			MOVLW	BufCodeArea
			MOVWF	FSR
			MOVLW	0x04
			SUBWF	INDF,w
			BTFSS	STATUS,Z
			GOTO	GLL01
			INCF	FSR,f
			MOVLW	0x05
			SUBWF	INDF,w
			BTFSS	STATUS,Z
			GOTO	GLL01
; got the right code
; enable dialing
			BCF	Flag,_BlockDialing
; once the right code is entered do not check for it until the receiver is down
			BCF	Flag,_CheckCode
			CALL	Beep
GLL01:
			CLRF	Digit		; clear counter for a new digit
; Increment NumberOfDigitsEntered
; check for too many digits

			BTFSC	Flag,_CodeBufferOverflow
			GOTO	GLL02

			INCF	NumberOfDigitsEntered,f
			MOVF	NumberOfDigitsEntered,w
			SUBLW	_MaxNumberOfDigits	; MaxNumberOfDigits-NumberOfDigitsEntered
			BTFSC	STATUS,C
			GOTO	GotLowerLevel2
; In NumberOfDigitsEntered>_MaxNumberOfDigits then we're here
;			MOVLW	_TooManyDigitsError
;			MOVWF	State
;			CALL	ClearElapsedTime
;			CALL	SetDigitTimeout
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

#if 0
			MOVLW	_NumberIsDialed
			MOVWF	State
#endif
			CALL	SetDigitTimeout
			GOTO	GotLowerLevelRet

GotLowerLevel2a:
#if PIC16F84
			BTFSS	PORTB,_NOT_OH_In
#else
			BTFSS	GPIO,_NOT_OH_In
#endif
			GOTO	GotLowerLevelRet
; if high voltage in the line
			CALL	SetDigitTimeout
			MOVLW	_GotUpperLevel
			MOVWF	State
			CALL	ClearElapsedTime
			GOTO	GotLowerLevelRet
GotLowerLevelRet:
			RETLW	0x00
;--------------------------------------------------------------------
DigitOutOfRange:
#if DEBUG
	MOVLW	0x03
	MOVWF	PORTA
#endif

			RETLW	0x00
;--------------------------------------------------------------------
TooManyDigitsError:
#if DEBUG
	MOVLW	0x07
	MOVWF	PORTA
#endif
			RETLW	0x00
;--------------------------------------------------------------------
NumberIsDialed:
			MOVLW	_Confirmation
			MOVWF	State
			CALL	ClearElapsedTime
; check for special codes
; '98'
			MOVLW	0x02
			SUBWF	NumberOfDigitsEntered,w
			BTFSS	STATUS,Z
			GOTO	NumberIsDialedRet
;
			MOVLW	BufCodeArea
			MOVWF	FSR
			MOVLW	0x09
			SUBWF	INDF,w
			BTFSS	STATUS,Z
			GOTO	NumberIsDialedRet
			INCF	FSR,f
			MOVLW	0x08
			SUBWF	INDF,w
			BTFSS	STATUS,Z
			GOTO	NumberIsDialedRet
; got the right code
			CALL	Beep
			CALL	Beep
NumberIsDialedRet:
			RETLW	0x00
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
Confirmation1:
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

; change state
			MOVLW	_Init
			MOVWF	State
			RETLW	0x00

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
			RETLW	0x00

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
#if !PIC16F84
		ORG	0x1FF	; 
; this address contains calibration value
; it should never be overwritten
#endif
		END

