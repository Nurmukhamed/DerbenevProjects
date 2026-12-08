	TITLE	"Phone pulses number analyzer	20-Mar-1998 by Evgeny Derbenyov"
	LIST 	P=16F84
;
STATUS			EQU	03h
;Definitions of STATUS flags
C			EQU	0	;carry bit
Z			EQU	2	;zero bit

Port_A			EQU	05h
Port_B			EQU	06h
TRISA			EQU	85h
TRISB			EQU	86h

;Indirect data memory address pointer 0
FSR			EQU	04h
;Definitions Of Constants
_WaitingForReceiverUp	EQU	1
_WaitingForPulse	EQU	2
_GotUpperLevel		EQU	3
_GotLowerLevel		EQU	4
_DigitError		EQU	5

;Definitions of variables
State			EQU	0Ch
Number			EQU	10h	;buffer 10h..1fh for 16 digits of number
NumberOfDigitsEntered	EQU	20h
Digit			EQU	21h
ElapsedTimeL		EQU	22h	; Low byte of ElapsedTime Count
ElapsedTimeH		EQU	23h	; High byte of ElapsedTime Count
ResultCode		EQU	24h	
DialToneCount		EQU	25h

;Definitions of port B bits
RA0		EQU	0
RA1		EQU	1

RB0		EQU	0
RB1		EQU	1

;Bank select bits of STATUS register
PR0		EQU	5h
PR1		EQU	6h

		ORG	0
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

Begin:	
		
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
		BTFSS	STATUS,Z
		GOTO	Main1
		CALL	WaitingForReceiverUp
Main1:		
		MOVF	State,0		;W:=State
		XORLW	_WaitingForPulse
		BTFSS	STATUS,Z
		GOTO	Main2
		CALL	WaitingForPulse
Main2:		
		MOVF	State,0		;W:=State
		XORLW	_GotUpperLevel
		BTFSS	STATUS,Z
		GOTO	Main3
		CALL	GotUpperLevel
Main3:		
		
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

WaitingForReceiverUp1:

		CLRF	DialToneCount		
		RETURN

WaitingForPulse:
 INCF	DialToneCount,1		;Increment
 MOVF	DialToneCount,0		;W:=
 SUBLW	40		;40-W=>W
 BTFSC	STATUS,C
 GOTO	WP1
;
 CLRF	DialToneCount
 
 MOVLW B'00000010'
 XORWF Port_A,1			
 BCF Port_A,0
;generate dialtone
 MOVLW B'00000010'
 XORWF Port_B,1			
WP1:		CALL GetLineStatus
		BTFSC	STATUS,Z
		GOTO	WaitingForPulse1
;if high voltage (got a pulse)
; clear dialtone low output level
		MOVLW	B'11111101'
		ANDWF	Port_B,1

		MOVLW	_GotUpperLevel
		MOVWF	State
		CLRF	Digit
		CLRF	ElapsedTimeL
		CLRF	ElapsedTimeH
		
WaitingForPulse1:

		RETURN

GotUpperLevel:
 MOVLW B'00000100'
 XORWF Port_A,1			
 BCF Port_A,0
 BCF Port_A,1
 RETURN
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

		RETURN


		END

