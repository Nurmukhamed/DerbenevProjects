	TITLE	"Phone pulses number analyzer	20-Mar-1998 by Evgeny Derbenyov"
	LIST 	P=16F84
;
STATUS			EQU	03h
;Definitions of STATUS flags
C			EQU	00h	;carry bit
Z			EQU	02h	;zero bit

Port_A			EQU	05h
Port_B			EQU	06h
TRISA			EQU	85h
TRISB			EQU	86h

;Indirect data memory address pointer 0
FSR			EQU	04h
INDF			EQU	00h	; Indirect memory access register (not a physical register)

;Definitions Of Constants
_WaitingForReceiverUp	EQU	01h
_WaitingForPulse	EQU	02h
_GotUpperLevel		EQU	03h
_GotLowerLevel		EQU	04h
_DigitError		EQU	05h
_DialCancelled		EQU	06h
_TooManyDigitsError	EQU	07h
_NumberIsDialed		EQU	08h

_DialToneCountCN	EQU	40h	; Number of program cycles for dialtone generating
_T			EQU	02h	; Pulse period time (in number of cycles)
_TT			EQU	20h	; Finish dialing timeout
_MaxNumberOfDigits	EQU	02h	; Maximum number of digits allowed in number

;Definitions of variables
State			EQU	0Ch
Number			EQU	10h	;buffer 10h..1fh for 16 digits of number
NumberOfDigitsEntered	EQU	20h
Digit			EQU	21h

ElapsedTimeL		EQU	22h	; Low byte of ElapsedTime Count
ElapsedTimeH		EQU	23h	; High byte of ElapsedTime Count
ElapsedTimeG		EQU	24h	; Third byte of ElapsedTime Count
TimeoutL		EQU	25h	; Low byte of Timeout value
TimeoutH		EQU	26h	; High byte of timeout value
TimeoutG		EQU	27h	; Third byte of timeout value

ResultCode		EQU	28h	
DialToneCount		EQU	29h	; Number of program cycles for dialtone generating 
DialTonePresentFlag	EQU	2Ah
Temp			EQU	2Bh

;Definitions of port B bits
RA0		EQU	0
RA1		EQU	1
RA2		EQU	2
RA3		EQU	3

RB0		EQU	0
RB1		EQU	1

;Bank select bits of STATUS register
PR0		EQU	5h
PR1		EQU	6h

		ORG	0000h
START:
;Set Bank 0 (00h-7fh)
		BCF	STATUS,PR1		;Clear bit 6 of STATUS Register
		BCF	STATUS,PR0		;Clear bit 5 of STATUS Register


;Set Bank 1 (80h -ffh)
		BSF	STATUS,PR0		;Set bit 5 of STATUS Register
		CLRF	TRISA		;Program all bits of Port_A to output	

		MOVLW	01h		;Program RB0 to input, RB1..RB7 to output
		MOVWF	TRISB		;
;Go back to Bank 0
		BCF	STATUS,PR0		;Clear bit 5 of STATUS Register

		CLRF	Port_A

;Initialization

		CLRF	NumberOfDigitsEntered
		MOVLW	_WaitingForReceiverUp
		MOVWF	State
		MOVLW	01h
		MOVWF	DialTonePresentFlag

		CALL	ClearElapsedTime
;Set Timeout value
	MOVLW	0h
	MOVWF	TimeoutG
	MOVLW	30h
	MOVWF	TimeoutH
	MOVLW	00h
	MOVWF	TimeoutL
Begin:	
;	CALL	IncElapsedTime
;	CALL	TimeoutCheck
;	IORLW	0
;	BTFSS	STATUS,Z
;	GOTO	B1
;	CALL	ClearElapsedTime
;	MOVLW B'00001000'
;	XORWF Port_A,1			
;B1:
;	GOTO	Begin
			
;		CALL	GetLineStatus	; if W=0 then Receiver is UP, W=1 - Down
;		BTFSS	STATUS,Z
;		CALL	Reset_UpLED
		
;		CALL	GetLineStatus	; if W=0 then Receiver is UP, W=1 - Down
;		BTFSC	STATUS,Z
;		CALL	Set_UpLED
;		GOTO	Begin

;Main routine
		MOVF	State,0		;W:=State
		XORLW	_WaitingForReceiverUp
		BTFSC	STATUS,Z
		CALL	WaitingForReceiverUp

		MOVF	State,0		;W:=State
		XORLW	_WaitingForPulse
		BTFSC	STATUS,Z
		CALL	WaitingForPulse

		MOVF	State,0		;W:=State
		XORLW	_GotUpperLevel
		BTFSC	STATUS,Z
		CALL	GotUpperLevel

		MOVF	State,0		;W:=State
		XORLW	_GotLowerLevel
		BTFSC	STATUS,Z
		CALL	GotLowerLevel

		MOVF	State,0		;W:=State
		XORLW	_NumberIsDialed
		BTFSC	STATUS,Z
		CALL	NumberIsDialed

		MOVF	ResultCode,0		;W:=State
		XORLW	_DialCancelled
		BTFSS	STATUS,Z
		GOTO	Main5

 BSF Port_A,0
 BSF Port_A,1
 BSF Port_A,2
MM5:		
 NOP
 GOTO	MM5		
		
Main5:		
		
		GOTO	Begin

Set_UpLED:
;Set the receiver LED
		BSF	Port_A,RA0
		RETURN

Reset_UpLED:
;Reset the receiver LED
		BCF	Port_A,RA0
		RETURN

;################# Get Line Status ##########################
;# On exit : 	W=0 - Receiver Is Up (Low voltage)
;# 		W=1 - Receiver Is Down (High voltage
;# Also Z flag is set/reset correspondingly
GetLineStatus:
		MOVLW	B'0000001'	;
		ANDWF	Port_B,0	;W:=W and Port_B
		RETURN
;############################################################

WaitingForReceiverUp:
 MOVLW B'00000001'
 XORWF Port_A,1			
 BCF Port_A,1
 		CALL	GetLineStatus
		BTFSS	STATUS,Z
		GOTO	WaitingForReceiverUp1
;Receiver is Up if CPU goes here

		MOVLW	_WaitingForPulse
		MOVWF	State
		CLRF	DialToneCount		

WaitingForReceiverUp1:

		RETURN

WaitingForPulse:
		 MOVF	DialTonePresentFlag,0
		 BTFSC	STATUS,Z
		 GOTO	SkipDialTone
;Generating DialTone 
		 INCF	DialToneCount,1		;Increment
		 MOVF	DialToneCount,0		;W:=
		 SUBLW	_DialToneCountCN	;CN-W=>W
		 BTFSC	STATUS,C
		 GOTO	WP1
;In DialToneCount>_DialTOneCountCN then we're here
		 CLRF	DialToneCount
 
 MOVLW B'00000010'
 XORWF Port_A,1			
 BCF Port_A,0
;generate dialtone
		 MOVLW B'00000010'
		 XORWF Port_B,1			
WP1:
SkipDialTone:
		CALL GetLineStatus
		BTFSC	STATUS,Z
		GOTO	WaitingForPulse1
;if high voltage (got a pulse)
; clear dialtone low output level
		MOVLW	B'11111101'
		ANDWF	Port_B,1

		MOVLW	_GotUpperLevel
		MOVWF	State
		CLRF	DialTonePresentFlag
		CLRF	Digit
		CALL	ClearElapsedTime
		
WaitingForPulse1:

		RETURN

GotUpperLevel:
; MOVLW B'00000100'
; XORWF Port_A,1			
 BCF Port_A,0
 BCF Port_A,1
; RETURN
 BSF Port_A,2
		CALL GetLineStatus
		BTFSS	STATUS,Z
		GOTO	GotUpperLevel1
;if low voltage
		MOVLW	_GotLowerLevel
		MOVWF	State

		INCF	Digit,1		;Increment Digit
		MOVF	Digit,0		;W:=Digit
		SUBLW	10		;W:=10-W

		BTFSC	STATUS,C
		GOTO	GotUpperLevel2
;If > 10 pulses then error (too many pulses counted)
		MOVLW	_DigitError
		MOVWF	ResultCode

GotUpperLevel1:
GotUpperLevel2:
;Increment ElapsedTime
		CALL	IncElapsedTime
	CALL	TimeoutCheck
	IORLW	0
	BTFSS	STATUS,Z
	GOTO	GU1
;In ElapsedTime>Timeout then we're here
;	CALL	ClearElapsedTime
		MOVF	Digit,1		;Test for zero
		BTFSC	STATUS,Z
		GOTO	GU2
;In Digit=0 then we're here
		MOVLW	_WaitingForReceiverUp
		MOVWF	State
		GOTO	GU3

GU2:
		MOVLW	_DialCancelled	;Hang up while dialing
		MOVWF	ResultCode

GU3:
GU1:		
		RETURN

GotLowerLevel:
; MOVLW B'00000100'
; XORWF Port_A,1			
 BCF Port_A,0
 BCF Port_A,1
 BCF Port_A,2
; RETURN
;Increment ElapsedTime
		CALL	IncElapsedTime

	MOVLW	10		;Set timeout for about 10 sec.
	MOVWF	TimeoutG
	CALL	TimeoutCheck
	IORLW	0
	BTFSS	STATUS,Z
	GOTO	GL1

;In ElapsedTime>Number Timeout then we're here
		MOVLW	_NumberIsDialed
		MOVWF	State
		GOTO	GLR		

GL1:
	MOVLW	0
	MOVWF	TimeoutG
	CALL	TimeoutCheck
	IORLW	0
	BTFSS	STATUS,Z
	GOTO	GL2

;In ElapsedTime>_T then we're here (Current digit is dialed)
		MOVLW	Number
		MOVWF	FSR
		MOVF	NumberOfDigitsEntered,0
		ADDWF	FSR,1		;FSR:=FSR+NumberOfDigitsEntered
		MOVF	Digit,0		;W:=Digit
		MOVWF	INDF		;(FSR):=Digit
;for debugging
AA:
	CALL	ShowDigit
	NOP
	NOP
	NOP
	NOP
	NOP
	NOP
	NOP
	NOP
	Goto	AA
;Increment NumberOfDigitsEntered
		MOVF	NumberOfDigitsEntered,0	;W:=NumberOfDigitsEntered
		ADDLW	1
		MOVWF	NumberOfDigitsEntered
		SUBLW	_MaxNumberOfDigits	;MaxNumberOfDigits-W=>W
		BTFSC	STATUS,C
		GOTO	GL2
;In NumberOfDigitsEntered>_MaxNumberOfDigits then we're here
		MOVLW	_TooManyDigitsError
		MOVWF	ResultCode

GL2:
 		CALL	GetLineStatus
		BTFSC	STATUS,Z
		GOTO	GL3
;if high voltage

		MOVLW	_GotUpperLevel
		MOVWF	State

GL3:

GLR:
		RETURN

;################# NumberIsDialed ##########################
NumberIsDialed:
; MOVLW B'00000111'
; XORWF Port_A,1			
		RETURN

;################# ShowDigit [begin] ##########################
ShowDigit:
;# For debugging purposes
		MOVF	Digit,0	;W:=Digit
		MOVWF	Temp
;Digit is definite number of pulses on port RA3
		BCF	Port_A,RA3
SD0:
		MOVF	Temp,0	;W:=Temp
		BTFSC	STATUS,Z
		GOTO	SD1
		BSF	Port_A,RA3
		BCF	Port_A,RA3
		DECFSZ	Temp,1	;Decrement Temp
		GOTO	SD0  
SD1:
		RETURN
;################# ShowDigit [end] ##########################

;############## Clear Elapsed Time ###########################
ClearElapsedTime:
		CLRF	ElapsedTimeL
		CLRF	ElapsedTimeH
		CLRF	ElapsedTimeG
		RETURN

;############## Increment Elapsed Time ###########################
IncElapsedTime:
		INCFSZ	ElapsedTimeL,1
		GOTO	IE0
		INCFSZ	ElapsedTimeH,1
		GOTO	IE0
		INCF	ElapsedTimeG,1
IE0:
		RETURN

;############## Timeout Check ###########################
TimeoutCheck:
;Compare ElapsedTime And specified Time
;Compare highest bytes
		MOVF	TimeoutG,0		;
		SUBWF	ElapsedTimeG,0		;W:=ElapsedTimeG-nn
		BTFSS	STATUS,C
		GOTO	TE_Exit			;C=0 if (-) ElapsedTimeH<SpecifiedTimeH
		BTFSS	STATUS,Z
		GOTO	Timeout			;ElapsedTimeH>SpecifiedTimeH
;Compare higher bytes
		MOVF	TimeoutH,0		;
		SUBWF	ElapsedTimeH,0		;W:=ElapsedTimeH-nn
		BTFSS	STATUS,C
		GOTO	TE_Exit			;C=0 if (-) ElapsedTimeH<SpecifiedTimeH
		BTFSS	STATUS,Z
		GOTO	Timeout			;ElapsedTimeH>SpecifiedTimeH
CompareL:
;Compare lower bytes
		MOVF	TimeoutL,0		;
		SUBWF	ElapsedTimeL,0		;W:=ElapsedTimeL-nn
		BTFSS	STATUS,C		;C=0 of (-) ElapsedTimeL<SpecifiedTimeL
		GOTO	TE_Exit
;If ElapsedTime>Timeout Value then we're here
Timeout:
;		CALL	ClearElapsedTime
		RETLW	0			; Timeout has been reached
; MOVLW B'00001000'
; XORWF Port_A,1			
TE_Exit:
		RETLW	1			; Timeout hasn't been reached
		RETURN

		END
