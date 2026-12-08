	TITLE	"Phone pulses number analyzer	23-Mar-1998 by Evgeny Derbenyov"
	LIST 	P=16F84
;
STATUS			EQU	03h
;Definitions of STATUS flags
C			EQU	00h	;carry bit
Z			EQU	02h	;zero bit

PCL			EQU	02h
Port_A			EQU	05h
Port_B			EQU	06h
TRISA			EQU	85h
TRISB			EQU	86h

;Do not change these two lines
w			EQU	0	;Accumulator
f			EQU	1	;File register

;Indirect data memory address pointer 0
FSR			EQU	04h
INDF			EQU	00h	; Indirect memory access register (not a physical register)

;Definitions Of Constants (Do not change numbers because they're used in table addressing)
_Init			EQU	00h
_WaitingForReceiverUp	EQU	01h
_WaitingForPulse	EQU	02h
_GotUpperLevel		EQU	03h
_GotLowerLevel		EQU	04h
_DigitError		EQU	05h
_TooManyDigitsError	EQU	06h
_NumberIsDialed		EQU	07h
_Confirmation		EQU	08h

_ToneCountCN		EQU	40h	; Number of program cycles for dialtone generating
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

TonePulseTime		EQU	28h	; Number of program cycles for dialtone generating 
Temp			EQU	29h
NumberOfFlashes		EQU	2Ah	;

Flag			EQU	2Bh	; Flag variable and its bits
TonePresent		EQU	0	; bit 0
CheckDigitTimeout	EQU	1	; bit 1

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

		CALL	Init

;########### Main loop ###############
Begin:	
	CALL	Branch
	GOTO	Begin


;################# Branch - go to specified state ##############
Branch:
		MOVLW	8h
		SUBWF	State,w			;W:=State-nn
		BTFSC	STATUS,C
		GOTO	BranchError		;C=0 if (-) ElapsedTimeH<SpecifiedTimeH
		MOVF	State,w
		ADDWF	PCL,f
		GOTO	Init			;0
		GOTO	WaitingForReceiverUp	;1
		GOTO	WaitingForPulse		;2
		GOTO	GotUpperLevel		;3
		GOTO	GotLowerLevel		;4
		GOTO	DigitError		;5
		GOTO	TooManyDigitsError	;6
		GOTO	NumberIsDialed		;7
BranchError:		
		MOVLW	0FFh
		XORWF	Port_A,f
		GOTO	BranchError
;###########################################################

Init:
;Initialization

		CLRF	Port_A
		CLRF	NumberOfDigitsEntered
		MOVLW	_WaitingForReceiverUp
		MOVWF	State
		BSF	Flag,TonePresent

		CALL	ClearElapsedTime
;Set Timeout value
		CLRF	TimeoutG
		MOVLW	30h
		MOVWF	TimeoutH
		MOVLW	00h
		MOVWF	TimeoutL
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


ToneGen:
		 BTFSS	Flag,TonePresent
		 GOTO	SkipTone
;Generating Tone 
		 INCF	TonePulseTime,f
		 MOVF	TonePulseTime,w
		 SUBLW	_ToneCountCN	;CN-W=>W
		 BTFSC	STATUS,C
		 GOTO	SkipTone
;In ToneCount>TonePulseTime then we're here
		 CLRF	TonePulseTime
;generate dialtone
		 MOVLW B'00000010'
		 XORWF Port_B,f
SkipTone:

		RETURN

WaitingForReceiverUp:
 MOVLW B'00000001'
 XORWF Port_A,1			
 BCF Port_A,RA1
 		CALL	GetLineStatus
		BTFSS	STATUS,Z
		GOTO	WaitingForReceiverUp1
;Receiver is Up if CPU goes here
		MOVLW	_WaitingForPulse
		MOVWF	State
		CLRF	TonePulseTime
WaitingForReceiverUp1:
		RETURN

WaitingForPulse:
		CALL	ToneGen
		CALL GetLineStatus
		BTFSC	STATUS,Z
		GOTO	WaitingForPulse1
;if high voltage (got a pulse)
; clear dialtone low output level
		MOVLW	B'11111101'
		ANDWF	Port_B,f

		MOVLW	_GotUpperLevel
		MOVWF	State
		BCF	Flag,TonePresent
		CLRF	Digit
		CALL	ClearElapsedTime
		
WaitingForPulse1:
		RETURN

GotUpperLevel:
 BCF Port_A,RA0
 BCF Port_A,RA1
 BSF Port_A,RA2
;Increment ElapsedTime
		CALL	IncElapsedTime
		CALL 	GetLineStatus
		BTFSS	STATUS,Z
		GOTO	GotUpperLevel1
;if low voltage
		MOVLW	_GotLowerLevel
		MOVWF	State
		CALL	ClearElapsedTime
		BSF	Flag,CheckDigitTimeout

		INCF	Digit,f
		MOVF	Digit,w
		SUBLW	0Ah		;W:=0Ah-W ;C=0 if (-)

		BTFSC	STATUS,C
		GOTO	GotUpperLevel1
;If > 10 pulses then error (too many pulses counted)
		MOVLW	_DigitError
		MOVWF	State
		GOTO	GUL
GotUpperLevel1:
		CALL	TimeoutCheck
		IORLW	0
		BTFSS	STATUS,Z
		GOTO	GUL
;In ElapsedTime>Timeout then we're here
;Hang up
		MOVLW	_Init		;Go to the beginning
		MOVWF	State
GUL:
		RETURN

GotLowerLevel:
; MOVLW B'00000100'
; XORWF Port_A,f
 BCF Port_A,RA0
 BCF Port_A,RA1
 BCF Port_A,RA2
;Increment ElapsedTime
		CALL	IncElapsedTime

	MOVLW	3		;Set timeout for about 5 sec.
	MOVWF	TimeoutG
	CALL	TimeoutCheck
	IORLW	0
	BTFSS	STATUS,Z
	GOTO	GL1

;In ElapsedTime>Number Timeout then we're here
		MOVLW	_NumberIsDialed
		MOVWF	State
		MOVLW	1			;#
		MOVWF	TimeoutG		;#
		CLRF	TimeoutH		;#
		CLRF	TimeoutL		;#
		GOTO	GLR		

GL1:
	BTFSS	Flag,CheckDigitTimeout
	GOTO	GL2
	CLRF	TimeoutG
	CALL	TimeoutCheck
	IORLW	0
	BTFSS	STATUS,Z
	GOTO	GL2
;If ElapsedTime>Digit Timeout Value then we're here (Current digit is dialed)
	BCF	Flag,CheckDigitTimeout
;		MOVLW	Number
;		MOVWF	FSR
;		MOVF	NumberOfDigitsEntered,w
;		ADDWF	FSR,f
;		MOVF	Digit,w
;		MOVWF	INDF		;(FSR):=Digit
;for debugging
;AA:
;	CALL	ShowDigit
;	NOP
;	NOP
;	NOP
;	NOP
;	NOP
;	NOP
;	NOP
;	NOP
;	Goto	AA
;Increment NumberOfDigitsEntered
		INCF	NumberOfDigitsEntered,f
		MOVF	NumberOfDigitsEntered,w
		SUBLW	_MaxNumberOfDigits	;MaxNumberOfDigits-NumberOfDigitsEntered
		BTFSC	STATUS,C
		GOTO	GL2
;In NumberOfDigitsEntered>_MaxNumberOfDigits then we're here
		MOVLW	_TooManyDigitsError
		MOVWF	State
		CALL	ClearElapsedTime	;#
		MOVLW	1			;#
		MOVWF	TimeoutG		;#
		CLRF	TimeoutH		;#
		CLRF	TimeoutL		;#
		GOTO	GLR
GL2:
 		CALL	GetLineStatus
		BTFSC	STATUS,Z
		GOTO	GL3
;if high voltage

		MOVLW	_GotUpperLevel
		MOVWF	State
		CALL	ClearElapsedTime
GL3:

GLR:

		RETURN

DigitError:
 BCF Port_A,RA0
 BCF Port_A,RA1
 BCF Port_A,RA2
		RETURN

TooManyDigitsError:
 BCF	Port_A,RA1
 BCF	Port_A,RA2
	CALL	IncElapsedTime
	CALL	TimeoutCheck
	IORLW	0
	BTFSS	STATUS,Z
	GOTO	TME
	MOVLW	B'0000001'	
	XORWF	Port_A,f
	CALL	ClearElapsedTime
		CALL 	GetLineStatus
		BTFSC	STATUS,Z
		GOTO	TME
;if hang up
;Change state here
		MOVLW	_Init		;Go to the beginning
		MOVWF	State
TME:
	RETURN


;################# NumberIsDialed ##########################
NumberIsDialed:
 BCF	Port_A,RA0
 BCF	Port_A,RA2
	CALL	IncElapsedTime
	CALL	TimeoutCheck
	IORLW	0
	BTFSS	STATUS,Z
	GOTO	TME
	MOVLW	B'0000010'	
	XORWF	Port_A,f
	CALL	ClearElapsedTime
		CALL 	GetLineStatus
		BTFSC	STATUS,Z
		GOTO	TME1
;if hang up
;Change state here
		MOVLW	_Init		;Go to the beginning
		MOVWF	State
TME1:
		RETURN

;################# ShowDigit [begin] ##########################
ShowDigit:
;# For debugging purposes
		MOVF	Digit,w
		MOVWF	Temp
;Digit is definite number of pulses on port RA3
		BCF	Port_A,RA3
SD0:
		MOVF	Temp,w
		BTFSC	STATUS,Z
		GOTO	SD1
		BSF	Port_A,RA3
		BCF	Port_A,RA3
		DECFSZ	Temp,f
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
		INCFSZ	ElapsedTimeL,f
		GOTO	IE0
		INCFSZ	ElapsedTimeH,f
		GOTO	IE0
		INCF	ElapsedTimeG,f
IE0:
		RETURN

;############## Timeout Check ###########################
TimeoutCheck:
;Compare ElapsedTime And specified Time
;Compare highest bytes
		MOVF	TimeoutG,w		;
		SUBWF	ElapsedTimeG,w		;W:=ElapsedTimeG-nn
		BTFSS	STATUS,C
		GOTO	TE_Exit			;C=0 if (-) ElapsedTimeH<SpecifiedTimeH
		BTFSS	STATUS,Z
		GOTO	Timeout			;ElapsedTimeH>SpecifiedTimeH
;Compare higher bytes
		MOVF	TimeoutH,w		;
		SUBWF	ElapsedTimeH,w		;W:=ElapsedTimeH-nn
		BTFSS	STATUS,C
		GOTO	TE_Exit			;C=0 if (-) ElapsedTimeH<SpecifiedTimeH
		BTFSS	STATUS,Z
		GOTO	Timeout			;ElapsedTimeH>SpecifiedTimeH
CompareL:
;Compare lower bytes
		MOVF	TimeoutL,w		;
		SUBWF	ElapsedTimeL,w		;W:=ElapsedTimeL-nn
		BTFSS	STATUS,C		;C=0 of (-) ElapsedTimeL<SpecifiedTimeL
		GOTO	TE_Exit
;If ElapsedTime>Timeout Value then we're here
Timeout:
		RETLW	0			; Timeout has been reached
TE_Exit:
		RETLW	1			; Timeout hasn't been reached
		RETURN

		END
