; Date: 09-Apr-2000 Rev. A
; Improvements: pulse detection timing corrected (improved reliability)
; Bugs: specific device recognition is not ok.
;
;------------------- Project 'Panasonic PBX Caller ID' -------
; Layout rev C4
; Telephone: KX-T7130
; F=4MHz
; 1 command=1 mks or 2.0 mks

; PIC 16C622A (fully functional version) or 16F84 (test version w/o caller ID)

#define PIC16F84 TRUE

#if !PIC16F84
;
#include <p16c622a.inc>        ; processor specific variable definitions
	__CONFIG   _CP_OFF & _WDT_OFF & _PWRTE_ON & _XT_OSC & _BODEN_OFF
#else
;#include <p16f84.inc>        ; processor specific variable definitions
; processor specific variable definitions
	__CONFIG   _CP_OFF & _WDT_OFF & _PWRTE_ON & _XT_OSC
#endif

		TITLE	"Project 'Panasonic PBX Caller ID'"
#if PIC16F84
		LIST P=16F84
#else
		LIST P=16C622A
#endif
;		INCLUDE	"PicReg.equ"
		INCLUDE	"Ram.asm"
		INCLUDE	"Pins.asm"
		INCLUDE "Const.asm"

_INTE		EQU	.4	; enable RB0/INT
_INTF		EQU	.1	; interrupt flag bit (on RB0)
_T0IF		EQU	.2	; TMR0 interrupt occured
_T0IE		EQU	.5	; TMR0 interrupt enable bit

TRUE	equ	1
FALSE	equ	0
#define DEBUG	FALSE

		ORG	0000h


		GOTO	Start		; 0000
		NOP			; 0002
		NOP			; 0002
		NOP			; 0003
		GOTO	Interrupt	; 0004

#if !PIC16F84
sintab:
; MOVWF	temp
; MOVLW	LOW SinTBL	;
; ADDWF	temp,f		;
; MOVLW	HIGH SinTBL
; BTFSC	STATUS,C
; ADDLW	1
; MOVWF	PCLATH
; MOVF	temp,w
	andlw	b'01111000'
	addwf	PCL,f
;SinTBL:
#include	<sintbl4.txt>
SETMEM:	macro	beg, len, val
	local	m1
	movlw	beg
	movwf	FSR
	movlw	len
	movwf	temp
	movlw	val
m1:
	movwf	0
	incf	FSR, f
	decfsz	temp, f
	goto	m1
	endm

	
;--------------------------------------------------------------------

dgtable:

	addwf	PCL, f
#include	<dgtbl.txt>

#endif

#include <macro.inc>	

DELAY	macro	t
	movlw	t
#if DEBUG==FALSE
	call	delay
#endif
	endm
	
;--------------------------------------------------------------------
Interrupt:
		CLRF	INTCON
		RETFIE
;--------------------------------------------------------------------
Start:
#if 0
 MOVLW	0x09
 movwf CurrentNumber
 goto aaa
; call GetNumberAddress
 movlw	NumbersArea+80h
 movwf FSR
 MOVLW	25h
 movwf INDF
 incf FSR,f
 MOVLW	09h
 movwf INDF
 incf FSR,f
 MOVLW	09h
 movwf INDF
 incf FSR,f
 MOVLW	01h
 movwf INDF
 CALL	ShiftNumbers
; CALL	ShiftNumbers
; CALL	ShiftNumbers
 movlw .1
 movwf CurrentNumber
 call aaa
 goto $
#endif
#if 0
; for TESTING PIC memory banks only
  BSF	STATUS,RP0
  movlw 12h
  movwf 20h
  movlw 23h
  movwf 21h
  movlw 34h
  movwf 22h
  movlw 45h
  movwf 23h

  movlw 56h
  movwf 24h
  movlw 67h
  movwf 25h
  movlw 78h
  movwf 26h
  movlw 89h
  movwf 27h

  movlw 90h
  movwf 28h
  movlw 01h
  movwf 29h
  movlw 12h
  movwf 2ah
  movlw 23h
  movwf 2bh

  movlw 34h
  movwf 2ch
  movlw 45h
  movwf 2dh
  movlw 56h
  movwf 2eh
  movlw 67h
  movwf 2fh
  BCF	STATUS,RP0
#endif
		CALL	PowerOnInit
Start0:
		CALL	RedLEDon
		CALL	Delay26mks
		CALL	RedLEDoff
		CALL	SetInitialPhoneBuffer

		CLRF	QueueLength
		CLRF	CurrentNumber
		CALL	SetTimeout
		BCF	Flag1,_CallerID_Activated
		BSF	Flag1,_ShowVersionInfo

; Clear numbers memory after power-on (not while software reset)
_SignatureValue	EQU	0x5A
		MOVLW	_SignatureValue
		SUBWF	Signature,w
		BTFSC	STATUS,Z
		GOTO	Start1
		MOVLW	_SignatureValue
		MOVWF	Signature
		CALL	ClearNumbersMemory
Start1:
;--------------------------------------------------------------------
; Main Cycle
Begin:
; Disconnect PITS from PBX (after GetCallerID etc.)
		CALL	DirectConnectOff
Begin0:
		CLRWDT
		CALL	SendData2PBX
		CALL	CheckPbxParityBit
		BTFSC	Flag,_PbxParityError
		GOTO	Start0			

		CALL	ProcessDataA

		CALL	RedLEDon
		CALL	SendData2Phone
		CALL	RedLEDoff

		CALL	CheckPhoneParityBit
		BTFSC	Flag,_PhoneParityError
		GOTO	Start0

		CALL	ProcessDataB
		GOTO	Begin0

;--------------------------------------------------------------------
ProcessDataA:
; Check for 'Get Device ID' command
		BCF	Flag,_DeviceID_Check
		MOVF	PBXdataBuf+0,w
		ANDLW	0Fh
		SUBLW	07h
		BTFSS	STATUS,Z
		GOTO	ExitCheckID
		MOVF	PBXdataBuf+1,w
		SUBLW	04h
		BTFSS	STATUS,Z
		GOTO	ExitCheckID
		CLRW
		IORWF	PBXdataBuf+2,w
		IORWF	PBXdataBuf+3,w
		IORWF	PBXdataBuf+4,w
		IORWF	PBXdataBuf+5,w
		BTFSS	STATUS,Z
		GOTO	ExitCheckID
; check ID confirmed	
		BSF	Flag,_DeviceID_Check
		BCF	Flag1,_SecondCycle
ExitCheckID:

		MOVF	Timeout,f	; check for zero
		BTFSS	STATUS,Z
		GOTO	ProcessDataA1
		CLRF	QueueLength
		GOTO	ProcessDataA_Ret
ProcessDataA1:
		MOVLW	0x04
		SUBWF	QueueLength,w
		BTFSS	STATUS,Z
		GOTO	ProcessDataA2
		MOVLW	0xF0
		ANDWF	PBXdataBuf+0,f
		MOVLW	0x01
		IORWF	PBXdataBuf+0,f
ProcessDataA2:
		MOVLW	0x0F
		ANDWF	PBXdataBuf+0,w
		SUBLW	0x01
		BTFSS	STATUS,Z
		GOTO	ProcessDataA3

		BTFSS	Flag1,_ShowVersionInfo
		GOTO	ProcessDataA2x
; Set version information
		MOVLW	'C'
		MOVWF	PBXdataBuf+1
		MOVLW	'a'
		MOVWF	PBXdataBuf+2
		MOVLW	'l'
		MOVWF	PBXdataBuf+3
		MOVWF	PBXdataBuf+4
		CLRF	PBXdataBuf+5
		GOTO	ProcessDataA_R0
ProcessDataA2x:
		MOVLW	_SpaceSign
		CALL	ConvertDigit
		MOVWF	PBXdataBuf+1
		MOVWF	PBXdataBuf+2
		MOVWF	PBXdataBuf+3
		MOVWF	PBXdataBuf+4
		CLRF	PBXdataBuf+5
		GOTO	ProcessDataA_R0
ProcessDataA3:
		MOVLW	0x03
		SUBWF	QueueLength,w
		BTFSS	STATUS,Z
		GOTO	ProcessDataA4
		MOVLW	0xF0
		ANDWF	PBXdataBuf+0,f
		MOVLW	0x02
		IORWF	PBXdataBuf+0,f
ProcessDataA4:
		MOVLW	0x0F
		ANDWF	PBXdataBuf+0,w
		SUBLW	0x02
		BTFSS	STATUS,Z
		GOTO	ProcessDataA5

		BTFSS	Flag1,_ShowVersionInfo
		GOTO	ProcessDataA4x
; Set version information
		MOVLW	'e'
		MOVWF	PBXdataBuf+1
		MOVLW	'r'
		MOVWF	PBXdataBuf+2
		MOVLW	' '
		MOVWF	PBXdataBuf+3
		MOVLW	'I'
		MOVWF	PBXdataBuf+4
		CLRF	PBXdataBuf+5
		GOTO	ProcessDataA_R0

ProcessDataA4x:
		MOVLW	' '
		MOVWF	PBXdataBuf+1
		MOVWF	PBXdataBuf+2
		MOVWF	PBXdataBuf+3
		CALL	GetNumberAddress
		MOVWF	FSR		; set pointer to current number
		MOVF	INDF,w
		ANDLW	0x0F
		CALL	ConvertDigit
		MOVWF	PBXdataBuf+4	; H
		CLRF	PBXdataBuf+5
		GOTO	ProcessDataA_R0
ProcessDataA5:
		MOVLW	0x02
		SUBWF	QueueLength,w
		BTFSS	STATUS,Z
		GOTO	ProcessDataA6
		MOVLW	0xF0
		ANDWF	PBXdataBuf+0,f
		MOVLW	0x03
		IORWF	PBXdataBuf+0,f
ProcessDataA6:
		MOVLW	0x0F
		ANDWF	PBXdataBuf+0,w
		SUBLW	0x03
		BTFSS	STATUS,Z
		GOTO	ProcessDataA7

		BTFSS	Flag1,_ShowVersionInfo
		GOTO	ProcessDataA6x
; Set version information
		MOVLW	'D'
		MOVWF	PBXdataBuf+1
		MOVLW	' '
		MOVWF	PBXdataBuf+2
		MOVLW	'v'
		MOVWF	PBXdataBuf+3
		MOVLW	'1'
		MOVWF	PBXdataBuf+4
		CLRF	PBXdataBuf+5
		GOTO	ProcessDataA_R0

ProcessDataA6x:
		CALL	GetNumberAddress
		MOVWF	FSR		; set pointer to current number
		INCF	FSR,f

		SWAPF	INDF,w
		ANDLW	0x0F
		CALL	ConvertDigit
		MOVWF	PBXdataBuf+1	; H

		MOVF	INDF,w
		ANDLW	0x0F
		CALL	ConvertDigit
		MOVWF	PBXdataBuf+2	; L

		INCF	FSR,f
		SWAPF	INDF,w
		ANDLW	0x0F
		CALL	ConvertDigit
		MOVWF	PBXdataBuf+3	; H

		MOVF	INDF,w
		ANDLW	0x0F
		CALL	ConvertDigit
		MOVWF	PBXdataBuf+4	; L

		CLRF	PBXdataBuf+5
		GOTO	ProcessDataA_R0
ProcessDataA7:
		MOVLW	0x01
		SUBWF	QueueLength,w
		BTFSS	STATUS,Z
		GOTO	ProcessDataA8
aaa:		MOVLW	0xF0
		ANDWF	PBXdataBuf+0,f
		MOVLW	0x04
		IORWF	PBXdataBuf+0,f
ProcessDataA8:
		MOVLW	0x0F
		ANDWF	PBXdataBuf+0,w
		SUBLW	0x04
		BTFSS	STATUS,Z
		GOTO	ProcessDataA9

		BTFSS	Flag1,_ShowVersionInfo
		GOTO	ProcessDataA8x
; Set version information
		MOVLW	'.'
		MOVWF	PBXdataBuf+1
		MOVLW	'0'
		MOVWF	PBXdataBuf+2
		MOVLW	'0'
		MOVWF	PBXdataBuf+3
		MOVLW	' '
		MOVWF	PBXdataBuf+4
		CLRF	PBXdataBuf+5
		GOTO	ProcessDataA_R0

ProcessDataA8x:
		CALL	GetNumberAddress
		MOVWF	FSR		; set pointer to current number
		MOVLW	0x03
		ADDWF	FSR,f

		SWAPF	INDF,w
		ANDLW	0x0F
		CALL	ConvertDigit
		MOVWF	PBXdataBuf+1	; H
		MOVLW	_MinusSign
		CALL	ConvertDigit
		MOVWF	PBXdataBuf+2	;

; if PIC16F84 then show device ID number instead of current number
; - used only for debugging purposes
#if !PIC16F84
		SWAPF	CurrentNumber,w
#else
; MOVLW  0x23
; movwf DeviceID
		SWAPF	DeviceID,w
#endif
		ANDLW	0x0F
		BTFSC	STATUS,Z
		MOVLW	0x0A		; special handling of '0'
		CALL	ConvertDigit
		MOVWF	PBXdataBuf+3	; H
#if !PIC16F84
		MOVF	CurrentNumber,w
#else
		MOVF	DeviceID,w
#endif
		ANDLW	0x0F
		BTFSC	STATUS,Z
		MOVLW	0x0A		; '0'
		CALL	ConvertDigit
		MOVWF	PBXdataBuf+4	; L

		CLRF	PBXdataBuf+5
		GOTO	ProcessDataA_R0
ProcessDataA9:
		GOTO	ProcessDataA_Ret
ProcessDataA_R0:
		CALL	SetPbxRangeBits
		DECF	QueueLength,f
ProcessDataA_Ret:
		CALL	RingCheck
		BTFSC	Flag,_EQ
		GOTO	ProcessDataA_Ring
; No ring from PBX
; Check Caller ID status
		BTFSS	Flag1,_CallerID_Activated
		RETURN
; Check local ring timeout
		DECFSZ	RingTimeoutL,f
		GOTO	ProcessDataAR0
		DECFSZ	RingTimeoutH,f
		GOTO	ProcessDataAR0
; ring time expired
; hang up
		BCF	RAMportB,hset
		BCF	RAMportB,rqst
		MOVF	RAMportB,w
		MOVWF	PORTB
		BCF	Flag1,_CallerID_Activated
		GOTO	ProcessDataAR_Ret
ProcessDataAR0:
; imitate ring:
_LongRing	EQU	0x01
_DoubleRing	EQU	0x02
_TripleRing	EQU	0x05

		MOVLW	0xF8
		ANDWF	PBXdataBuf+5,f
		MOVF	RingCode,w
		ANDLW	0x07
		IORWF	PBXdataBuf+5,f
ProcessDataAR_Ret:
		RETURN

ProcessDataA_Ring:
; Ring detected
		CALL	GetCallerID
		BTFSS	Flag,_CallerIDisOk
		GOTO	ProcessDataA_Ring1
; if we got a valid number
		MOVLW	_TripleRing
		MOVWF	RingCode
		CALL	SetQueueLength
		CALL	SetTimeout
		BCF	Flag1,_ShowVersionInfo
		GOTO	ProcessDataA_Ring2
ProcessDataA_Ring1:
; if we did not get a valid number
		MOVLW	_LongRing
		MOVWF	RingCode
		GOTO	ProcessDataA_Ring2
ProcessDataA_Ring2:
; hold the line
; and ring for some time
		BSF	Flag1,_CallerID_Activated
; Set time to ring locally when line is hold
		MOVLW	0x02
		MOVWF	RingTimeoutH
		MOVLW	0xff
		MOVWF	RingTimeoutL
		CALL	SetQueueLength
		CALL	SetTimeout
		CLRF	CurrentNumber
		RETURN

;--------------------------------------------------------------------
GetNumberAddress:
#if !PIC16F84
; Calculate absolute RAM address based on CurrentNumber
		MOVF	CurrentNumber,w
		SUBLW	0x07		; 8 numbers
		BTFSS	STATUS,C
		GOTO	CheckNumb1
		MOVF	CurrentNumber,w
		ADDWF   CurrentNumber,w
		ADDWF   CurrentNumber,w
		ADDWF   CurrentNumber,w
		ADDLW	NumbersArea+80h
		GOTO	GetNumberAddressRet
CheckNumb1:
		MOVF	CurrentNumber,w
		SUBLW	0x09		; 8+2 numbers
		BTFSS	STATUS,C
		GOTO	CheckNumb2
		MOVLW	0x08
		SUBWF	CurrentNumber,w
		MOVWF	temp
		ADDWF   temp,w
		ADDWF   temp,w
		ADDWF   temp,w
		ADDLW	NumbersArea0
		GOTO	GetNumberAddressRet
CheckNumb2:
GetNumberAddressRet:
#else
		MOVLW	NumbersArea
#endif
		RETURN

;--------------------------------------------------------------------
; Convert digit 0x00..0x0F to Char for LCD
ConvertDigit:
	ANDLW	0x0F
	MOVWF	temp

	MOVF	temp,w
	SUBLW	0x00
	BTFSC	STATUS,Z
	RETLW	'_'		; 0x00
	MOVF	temp,w
	SUBLW	0x01
	BTFSC	STATUS,Z
	RETLW	'1'		; 0x01
	MOVF	temp,w
	SUBLW	0x02
	BTFSC	STATUS,Z
	RETLW	'2'		; 0x02
	MOVF	temp,w
	SUBLW	0x03
	BTFSC	STATUS,Z
	RETLW	'3'		; 0x03
	MOVF	temp,w
	SUBLW	0x04
	BTFSC	STATUS,Z
	RETLW	'4'		; 0x04
	MOVF	temp,w
	SUBLW	0x05
	BTFSC	STATUS,Z
	RETLW	'5'		; 0x05
	MOVF	temp,w
	SUBLW	0x06
	BTFSC	STATUS,Z
	RETLW	'6'		; 0x06
	MOVF	temp,w
	SUBLW	0x07
	BTFSC	STATUS,Z
	RETLW	'7'		; 0x07
	MOVF	temp,w
	SUBLW	0x08
	BTFSC	STATUS,Z
	RETLW	'8'		; 0x08
	MOVF	temp,w
	SUBLW	0x09
	BTFSC	STATUS,Z
	RETLW	'9'		; 0x09
	MOVF	temp,w
	SUBLW	0x0A
	BTFSC	STATUS,Z
	RETLW	'0'		; 0x0A
	MOVF	temp,w
	SUBLW	0x0B
	BTFSC	STATUS,Z
	RETLW	' '		; 0x0B
	MOVF	temp,w
	SUBLW	0x0C
	BTFSC	STATUS,Z
	RETLW	'-'		; 0x0C
	MOVF	temp,w
	SUBLW	0x0D
	BTFSC	STATUS,Z
	RETLW	'.'		; 0x0D
	MOVF	temp,w
	SUBLW	0x0E
	BTFSC	STATUS,Z
	RETLW	'*'		; 0x0E
	MOVF	temp,w
	SUBLW	0x0F
	BTFSC	STATUS,Z
	RETLW	'X'		; 0x0F
	RETLW	0x00		; this should never happen

_SpaceSign	EQU	0x0B
_MinusSign	EQU	0x0C
_PointSign	EQU	0x0D

_X_Sign		EQU	0x0F

;--------------------------------------------------------------------
ClearNumbersMemory:
#if !PIC16F84
;
		MOVLW	NumbersAreaEnd+80h
		MOVWF	FSR
ClearNumbersMemory1:
		MOVLW	(_X_Sign<<4)+_X_Sign
		MOVWF	INDF
		DECF	FSR,f
		MOVLW	NumbersArea+80h
		SUBWF	FSR,w
		BTFSC	STATUS,C
		GOTO	ClearNumbersMemory1

		MOVLW	NumbersArea0End
		MOVWF	FSR
ClearNumbersMemory2:
		MOVLW	(_X_Sign<<4)+_X_Sign
		MOVWF	INDF
		DECF	FSR,f
		MOVLW	NumbersArea0
		SUBWF	FSR,w
		BTFSC	STATUS,C
		GOTO	ClearNumbersMemory2

#else
		MOVLW	NumbersArea0End
		MOVWF	FSR

ClearNumbersMemory1:
		MOVLW	(_X_Sign<<4)+_X_Sign
		MOVWF	INDF
		DECF	FSR,f
		MOVLW	NumbersArea0
		SUBWF	FSR,w
		BTFSC	STATUS,C
		GOTO	ClearNumbersMemory1
#endif

		RETURN
;--------------------------------------------------------------------
ShiftNumbers:
#if !PIC16F84
; shift second area
		MOVLW	NumbersArea0End
		MOVWF	FSR
Shift0:
		MOVLW	4
		SUBWF	FSR,f
		MOVF	INDF,w
		MOVWF	temp
		MOVLW	4
		ADDWF	FSR,f
		MOVF	temp,w
		MOVWF	INDF
		DECF	FSR,f
		MOVLW	NumbersArea0+4
		SUBWF	FSR,w
		BTFSC	STATUS,C
		GOTO	Shift0
; copy from first area to second
		MOVLW	NumbersAreaEnd+80h
		MOVWF	FSR
		MOVF	INDF,w
		MOVWF	NumbersArea0+3
		DECF	FSR,f
		MOVF	INDF,w
		MOVWF	NumbersArea0+2
		DECF	FSR,f
		MOVF	INDF,w
		MOVWF	NumbersArea0+1
		DECF	FSR,f
		MOVF	INDF,w
		MOVWF	NumbersArea0+0
; shift first area
		MOVLW	NumbersAreaEnd+80h
		MOVWF	FSR
Shift1:
		MOVLW	4
		SUBWF	FSR,f
		MOVF	INDF,w
		MOVWF	temp
		MOVLW	4
		ADDWF	FSR,f
		MOVF	temp,w
		MOVWF	INDF
		DECF	FSR,f
		MOVLW	NumbersArea+80h+4
		SUBWF	FSR,w
		BTFSC	STATUS,C
		GOTO	Shift1
#endif
		RETURN

;--------------------------------------------------------------------
ProcessDataB:
		BTFSS	Flag,_DeviceID_Check
		GOTO	ProcessDataB0
		BTFSS	Flag1,_SecondCycle
		GOTO	ProcessDataB0x
; we've got device ID now (second cycle)
		MOVF	PhoneDataBuf+1,w
		MOVWF	DeviceID		; remember device ID
; 0x92= device ID for KXT-7130
;;		MOVWF	PhoneDataBuf+1
		BCF	Flag,_DeviceID_Check ; reset flag
;		BCF	Flag1,_SecondCycle
#if 0
	SUBLW	0x92	; KX-7130
	BTFSS	STATUS,Z
	GOTO	NotSupportedPhone
#endif
		GOTO	ProcessDataB0
ProcessDataB0x:
		BSF	Flag1,_SecondCycle
ProcessDataB0:
; Check receiver state
		BTFSS	PhoneDataBuf+2,1	;
		GOTO	ProcessDataB1
; Receiver is UP, disconnect HSER and REQUEST (of CALLER ID)
ProcessDataB0r:
		bcf RAMportB,hset
		bcf RAMportB,rqst
		MOVF	RAMportB,w
		MOVWF	PORTB
		BCF	Flag1,_CallerID_Activated

		CLRF	Timeout
		CLRF	QueueLength
		GOTO	ProcessDataB_Ret
; Receiver is DOWN, check '#'
ProcessDataB1:
		CALL	CheckForViewKey
		BTFSS	Flag,_EQ
		GOTO	ProcessDataB2
; '#' is pressed
		MOVF	Timeout,f
		BTFSC	STATUS,Z
		GOTO	ProcessDataB2A0

		INCF	CurrentNumber,f
		MOVF	CurrentNumber,w
		SUBLW	MaxNumber
		BTFSC	STATUS,C
		GOTO	ProcessDataB2A
; Number is out of range
ProcessDataB2A0:
		CLRF	CurrentNumber
ProcessDataB2A:

		CALL	SetQueueLength
		CALL	SetTimeout
		BCF	Flag1,_ShowVersionInfo
ProcessDataB2B:
		GOTO	ProcessDataB_Ret
ProcessDataB2:
; it is somewhat useful for testing Caller ID
		CALL	CheckForF1
		BTFSS	Flag,_EQ
		GOTO	ProcessDataB3
; F1 is pressed
		CALL	GetCallerID
		GOTO	ProcessDataB_Ret
ProcessDataB3:
		CALL	CheckForSpPhone
		BTFSS	Flag,_EQ
		GOTO	ProcessDataB4
; SP-PHONE is pressed
		GOTO	ProcessDataB0r	; the same as Receiver is UP
ProcessDataB4:
		MOVF	Timeout,f
		BTFSC	STATUS,Z
		GOTO	ProcessDataB_Ret
;		MOVF	QueueLength,f
;		BTFSS	STATUS,Z
;		GOTO	ProcessDataB_Ret
		DECF	Timeout,f
ProcessDataB_Ret:
		RETURN

;--------------------------------------------------------------------
NotSupportedPhone:
		CALL	RedLEDon
		CALL	DirectConnectOn
		MOVLW	0xFF
		MOVWF	CycleCounter
WaitCycle:
		MOVLW	0xFF
		MOVWF	temp
WaitCycle1:
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		DECFSZ	temp,f
		GOTO	WaitCycle1

		DECFSZ	CycleCounter,f
		GOTO	WaitCycle

		CALL	RedLEDoff
		CALL	DirectConnectOff
		RETURN

;--------------------------------------------------------------------
SetQueueLength:
		MOVF	QueueLength,f
		BTFSS	STATUS,Z
		GOTO	SetQueueLenght1
		MOVLW	0x04
		MOVWF	QueueLength
SetQueueLenght1:
		RETURN

;--------------------------------------------------------------------
SetTimeout:
		MOVLW	.255
		MOVWF	Timeout
		RETURN

;--------------------------------------------------------------------
; Direct connect PBX and PITS (used when CALLER ID in progress)
; to avoid disconnection from PBX
DirectConnectOn:
		BCF	RAMportB,_DirectConnect
		BSF	RAMportB,_DirectConnectL
		MOVF	RAMportB,w
		MOVWF	PORTB
		RETURN

;--------------------------------------------------------------------
DirectConnectOff:
		BSF	RAMportB,_DirectConnect
		BCF	RAMportB,_DirectConnectL
		MOVF	RAMportB,w
		MOVWF	PORTB
		RETURN

;--------------------------------------------------------------------
CheckPhoneParityBit:
		BCF	Flag,_Parity
		BCF	Flag,_PhoneParityError
		MOVF	PhoneDataBuf+1,w
		XORWF	PhoneDataBuf+2,w
		MOVWF	temp
		SWAPF	temp,w
		XORWF	temp,f

		MOVF	temp,w
		RRF	temp,f
		RRF	temp,f
		XORWF	temp,f

		MOVF	temp,w
		RRF	temp,f
		XORWF	temp,f
		BTFSC	temp,0
		BSF	Flag,_Parity

		BTFSS	Flag,_Parity
		GOTO	PhoneParityIs0
; PhoneParityIs1
		BTFSS	PhoneDataBuf+3,7
		BSF	Flag,_PhoneParityError
		GOTO	PhoneParityRet
PhoneParityIs0:
		BTFSC	PhoneDataBuf+3,7
		BSF	Flag,_PhoneParityError
PhoneParityRet:
		RETURN
		
;--------------------------------------------------------------------
CalculatePhoneParityBit:
		CALL	CheckPhoneParityBit
; Set or reset parity bit depending on data
		BTFSC	Flag,_Parity
		GOTO	SetPhoneParityBit
; Reset parity bit
		BCF	PhoneDataBuf+3,7
		GOTO	CalculatePhoneParityBitRet
; Set parity bit
SetPhoneParityBit:
		BSF	PhoneDataBuf+3,7
CalculatePhoneParityBitRet:
		RETURN

;--------------------------------------------------------------------
CheckPbxParityBit:
		BCF	Flag,_Parity
		BCF	Flag,_PbxParityError
		MOVF	PBXdataBuf+0,w
		ANDLW	0Fh
		XORWF	PBXdataBuf+1,w
		XORWF	PBXdataBuf+2,w
		XORWF	PBXdataBuf+3,w
		XORWF	PBXdataBuf+4,w
		XORWF	PBXdataBuf+5,w

		MOVWF	temp
		SWAPF	temp,w
		XORWF	temp,f

		MOVF	temp,w
		RRF	temp,f
		RRF	temp,f
		XORWF	temp,f

		MOVF	temp,w
		RRF	temp,f
		XORWF	temp,f
		BTFSC	temp,0
		BSF	Flag,_Parity

		BTFSS	Flag,_Parity
		GOTO	PbxParityIs0
; PbxParityIs1
		BTFSS	PBXdataBuf+6,7
		BSF	Flag,_PbxParityError
		GOTO	PbxParityRet
PbxParityIs0:
		BTFSC	PBXdataBuf+6,7
		BSF	Flag,_PbxParityError
PbxParityRet:
		RETURN
		
;--------------------------------------------------------------------
SetPbxRangeBits:
; set start bit
		MOVLW	0fH
		ANDWF	PBXdataBuf+0,f
		MOVLW	10h
		IORWF	PBXdataBuf+0,f
; set stop bit
		MOVLW	80H
		ANDWF	PBXdataBuf+6,f
		MOVLW	40h
		IORWF	PBXdataBuf+6,f

; CalculatePbxParityBit
		CALL	CheckPbxParityBit
; Set or reset parity bit depending on data
		BTFSC	Flag,_Parity
		GOTO	SetPbxParityBit
; Reset parity bit
		BCF	PBXdataBuf+6,7
		GOTO	CalculatePbxParityBitRet
; Set parity bit
SetPbxParityBit:
		BSF	PBXdataBuf+6,7
CalculatePbxParityBitRet:
		RETURN

#if 0
;--------------------------------------------------------------------
LCD_DisplayRefresh:
; Update telephone LCD during some time

		MOVLW	.30
		MOVWF	CycleCounter
Refresh1:
		MOVLW	08h
		MOVWF	PBXdataBuf+0
		MOVLW	00h
		MOVWF	PBXdataBuf+1
;		MOVLW	00h
		MOVWF	PBXdataBuf+2
		MOVWF	PBXdataBuf+3
;		MOVLW	00h
		MOVWF	PBXdataBuf+4
;		MOVLW	00h
		MOVWF	PBXdataBuf+5
		CALL	SetPbxRangeBits

		CALL	SendAll

		MOVLW	0Ch
		MOVWF	PBXdataBuf+0
		MOVLW	00h
		MOVWF	PBXdataBuf+1
;		MOVLW	00h
		MOVWF	PBXdataBuf+2
		MOVWF	PBXdataBuf+3
;		MOVLW	00h
		MOVWF	PBXdataBuf+4
;		MOVLW	00h
		MOVWF	PBXdataBuf+5
		CALL	SetPbxRangeBits

		CALL	SendAll

		DECFSZ	CycleCounter,f
		GOTO	Refresh1
		RETURN

#endif
#if 0
;--------------------------------------------------------------------
AON_Test:
; Filling LCD_DataBuf with ASCII printable characters (16 characters)
; unused space should be filled with ' '(20h)
		MOVLW	'M'
		MOVWF	LCD_DataBuf+0
		MOVLW	'u'
		MOVWF	LCD_DataBuf+.1
		MOVLW	'r'
		MOVWF	LCD_DataBuf+.2
		MOVLW	'p'
		MOVWF	LCD_DataBuf+.3
		MOVLW	'h'
		MOVWF	LCD_DataBuf+.4
		MOVLW	'y'
		MOVWF	LCD_DataBuf+.5
		MOVLW	' '
		MOVWF	LCD_DataBuf+.6
		MOVLW	'T'
		MOVWF	LCD_DataBuf+.7
		MOVLW	':'
		MOVWF	LCD_DataBuf+.8
		MOVLW	'2'
		MOVWF	LCD_DataBuf+.9
		MOVLW	'6'
		MOVWF	LCD_DataBuf+.10
		MOVLW	'2'
		MOVWF	LCD_DataBuf+.11
		MOVLW	'5'
		MOVWF	LCD_DataBuf+.12
		MOVLW	'5'
		MOVWF	LCD_DataBuf+.13
		MOVLW	'8'
		MOVWF	LCD_DataBuf+.14
		MOVLW	'6'
		MOVWF	LCD_DataBuf+.15
#endif
		RETURN

;--------------------------------------------------------------------
SetInitialPhoneBuffer:
		MOVLW	PhoneDataBuf+0
		MOVWF	FSR
		MOVLW	01h
		MOVWF	INDF
		INCF	FSR,f	;+1
		MOVLW	00h
		MOVWF	INDF
		INCF	FSR,f	;+2
		MOVWF	INDF
		INCF	FSR,f	;+3
		MOVLW	040h
		MOVWF	INDF
		RETURN

;--------------------------------------------------------------------
RingCheck:
		BCF	Flag,_EQ
		MOVF	PBXdataBuf+0,w
		ANDLW	0fh
		SUBLW	08h		;#
		BTFSS	STATUS,Z
		GOTO	RingCheck_NE
		MOVF	PrevPBX0,w
		ANDLW	0fh
		SUBLW	0Ch		;#
		BTFSS	STATUS,Z
		GOTO	RingCheck_NE
; Now check ring type
; long is 01
; 02 is local (double ring) ???
#define 	Ring	01h
		MOVF	PBXdataBuf+5,w
		ANDLW	0fh
		SUBLW	Ring	;#
		BTFSS	STATUS,Z
		GOTO	RingCheck_NE
		MOVF	PrevPBX5,w
		ANDLW	0fh
		SUBLW	Ring	;#
		BTFSS	STATUS,Z
		GOTO	RingCheck_NE
		BSF	Flag,_EQ
; Required ring detected		
	CALL	RedLEDon

		GOTO	RingCheck_Ret
RingCheck_NE:
RingCheck_NE1:
		MOVF	PBXdataBuf+0,w
		MOVWF	PrevPBX0
		MOVF	PBXdataBuf+5,w
		MOVWF	PrevPBX5
RingCheck_Ret:
		RETURN

;--------------------------------------------------------------------
GetCallerID:
; Direct connect PITS and PBX
		CALL	RedLEDoff
		CALL	DirectConnectOn

		BSF	RAMportB,hset
		MOVF	RAMportB,w
		MOVWF	PORTB

#if !PIC16F84
		DELAY	D'180'	; 250
#endif
		BCF	Flag,_CallerIDisOk
#if !PIC16F84
		CALL	X_AON
#endif
; process caller ID data to be displayed
		CLRF	ByteCounter

GetCallerID1:
; check if Caller ID is valid
#if !PIC16F84
		BTFSC	Flag,_CallerIDisOk
#endif
		GOTO	GetCallerID2
; number not valid
		GOTO	GetCallerID3
GetCallerID2:
		CALL	ShiftNumbers
; place number to memory as '_n nn nn n_'
		MOVLW	ab1	;+1	; skip the first '2'
		MOVWF	FSR

#if !PIC16F84
		BSF	STATUS,RP0		; select bank 1
		MOVF	INDF,w
#else
		MOVLW	0x02		; second digit of number (test)
#endif
		ANDLW	0x0F
		MOVWF	NumbersArea+0
		SWAPF	NumbersArea+0,f

		INCF	FSR,f
#if !PIC16F84
		MOVF	INDF,w
#else
		MOVLW	0x03		; third digit of number (test)
#endif
		ANDLW	0x0F
		IORWF	NumbersArea+0,f		;

		INCF	FSR,f
#if !PIC16F84
		MOVF	INDF,w
#else
		MOVLW	0x04		; fourth digit of number (test)
#endif
		ANDLW	0x0F
		MOVWF	NumbersArea+1
		SWAPF	NumbersArea+1,f

		INCF	FSR,f
#if !PIC16F84
		MOVF	INDF,w
#else
		MOVLW	0x05		;  fifth digit of number (test)
#endif
		ANDLW	0x0F
		IORWF	NumbersArea+1,f		;

		INCF	FSR,f
#if !PIC16F84
		MOVF	INDF,w
#else
		MOVLW	0x06		; sixth digit of number (test)
#endif
		ANDLW	0x0F
		MOVWF	NumbersArea+2
		SWAPF	NumbersArea+2,f		;

		INCF	FSR,f
#if !PIC16F84
		MOVF	INDF,w
#else
		MOVLW	0x07		; seventh digit of number (test)
#endif
		ANDLW	0x0F
		IORWF	NumbersArea+2,f		;

		INCF	FSR,f
		MOVF	INDF,w
		ANDLW	0x0F
		MOVWF	NumbersArea+3
		SWAPF	NumbersArea+3,f		;

		INCF	FSR,f
		MOVF	INDF,w
		ANDLW	0x0F
		IORWF	NumbersArea+3,f		;

		BCF	STATUS,RP0		; select bank 0

GetCallerID3:
		CALL	DirectConnectOff
		RETURN

;--------------------------------------------------------------------
CheckForViewKey:
; if '#' pressed
		BCF	Flag,_EQ
		MOVLW	1Ch		; code of "#'
		SUBWF	PhoneDataBuf+1,w
		BTFSS	STATUS,Z
		GOTO	$+2
		BSF	Flag,_EQ
		RETURN

;--------------------------------------------------------------------
CheckForSpPhone:
; if 'SP-PHONE' pressed
		BCF	Flag,_EQ
		MOVLW	0x23		; code of "SP-PHONE'
		SUBWF	PhoneDataBuf+1,w
		BTFSS	STATUS,Z
		GOTO	$+2
		BSF	Flag,_EQ
		RETURN

;--------------------------------------------------------------------
CheckForF1:
; if F1
		BCF	Flag,_EQ
		MOVLW	30h
		SUBWF	PhoneDataBuf+1,w
		BTFSS	STATUS,Z
		GOTO	$+2
		BSF	Flag,_EQ
		RETURN

;--------------------------------------------------------------------
GetPhoneData:
; waiting for the 'START SIGNAL' to appear
		CALL	WaitForStartFromPBX

GetPhoneDataNW:
		MOVLW	PhoneDataBuf+0
		MOVWF	FSR
; assume that the first bit is always 1
		MOVLW	01h
		MOVWF	INDF
		INCF	FSR,f

		MOVLW	80h
		MOVWF	BitMask
		MOVLW	.2
		MOVWF	TimeCounter
		MOVLW	.19-1
		MOVWF	BitCounter

; waiting for the first signal from phone
		CALL	WaitForPulseFromPhone
; delay is appx 16 commands = 16mks

;--------------------------------------------------------------------
; Set beginning position right in the middle between pulses
; Total time should be 32*1.5=48mks
; 6*5=30mks

;--------------------------------------------------------------------
; Collect Data from PHONE to PBX
		MOVLW	1 << _T0IF
		MOVWF	IntMask
		GOTO	CollectData

;--------------------------------------------------------------------
GetConfirmationPulseFromPhone:
;--------------------------------------------------------------------
		MOVLW	.10	; time to wait confirmation from phone
		MOVWF	TimeCounter
;--------------------------------------------------------------------
; Collect Data from PHONE to PBX (Confirmation pulse)
mCycle000:
mCycle00:
; check the trigger
		BTFSC	INTCON,_T0IF
		GOTO	mThisIs1

		CALL	Delay26mks
; dec time counter
		DECFSZ	TimeCounter,f		; 0.4mks
		GOTO	mCycle00			; 0.8mks
; confirmation is NOT found
		BCF	Flag,_Confirmation
		GOTO	mReturn
mThisIs1:
		BSF	Flag,_Confirmation
mReturn:
		GOTO	ResetLatchB

;--------------------------------------------------------------------
GetPBXdata:
		CALL	ResetLatches
		MOVLW	PBXdataBuf+0
		MOVWF	FSR
; assume that the first bit is always 1
		MOVLW	10h
		MOVWF	INDF

		MOVLW	08h
		MOVWF	BitMask
		MOVLW	.2
		MOVWF	TimeCounter
		MOVLW	.47-1
		MOVWF	BitCounter

; waiting for the first signal from phone
		CALL	WaitForPulseFromPBX
; delay is appx 16 commands = 16mks

;--------------------------------------------------------------------
; Set beginning position right in the middle between pulses
; Total time should be 32*1.5=48mks
; 6*5=30mks

;--------------------------------------------------------------------
; Collect Data from PBX to phone
		MOVLW	1 << _INTF
		MOVWF	IntMask
		CALL	CollectData
; Get Parity bit here
		RETURN

;--------------------------------------------------------------------
; in: BitMask, IntMask, TimeCounter (initial value), FSR
CollectData:
nCycle000:
nCycle00:
		GOTO	$+1
; dec time counter
		DECFSZ	TimeCounter,f		; 1mks
		GOTO	nCycle00			; 5 mks this cycle
		NOP

; Timeout for current bit expired
		MOVF	IntMask,w
		ANDWF	INTCON,w
		BTFSS	STATUS,Z
; check the trigger
		GOTO	nThisIs1
; Current bit is zero
		CALL	Delay6mks

		MOVF	BitMask,w
		XORLW	0ffh
		ANDWF	INDF,f		; clear current bit

		MOVLW	1
		MOVWF	TimeCounter

		BCF	STATUS,C
		RRF	BitMask,f
		BTFSS	STATUS,C	; if 8 bits processed
		GOTO	nNext02
		INCF	FSR,f
		BSF	BitMask,7	; should be 80h
		GOTO	$+1
		GOTO	nNext01
nThisIs1:
; reset trigger
		MOVF	IntMask,w
		XORLW	0ffh
		ANDWF	INTCON,f
; if this if TMR0 interrupt flag then Set TMR0 to 0FFh
		MOVLW	0ffh
		BTFSC	IntMask,_T0IF
		MOVWF	TMR0

		MOVLW	1
		MOVWF	TimeCounter
		MOVF	BitMask,w
		IORWF	INDF,f		; set current bit
		BCF	STATUS,C
		RRF	BitMask,f
		BTFSS	STATUS,C	; if 8 bits processed
		GOTO	nNext02
		INCF	FSR,f
		BSF	BitMask,7	; should be 80h
		GOTO	nNext01
nNext02:
		NOP
		GOTO	nNext01
nNext01:
		NOP
		DECFSZ	BitCounter,f
		GOTO	nCycle000	
		RETURN

;--------------------------------------------------------------------
SendPhoneData:
; send phone data to PBX
		MOVLW	PhoneDataBuf+0
		MOVWF	FSR
		MOVLW	01h
		MOVWF	BitMask

		MOVLW	.19
		MOVWF	BitCounter

		MOVLW	1 << _Pulse2PBX
		MOVWF	PinMask
		GOTO	SendData

;--------------------------------------------------------------------
SendPBXdata:
;--------------------------------------------------------------------
; send PBX data to the phone
		MOVLW	PBXdataBuf+0
		MOVWF	FSR
		MOVLW	10h
		MOVWF	BitMask

		MOVLW	.47
		MOVWF	BitCounter

		MOVLW	1 << _Pulse2Phone
		MOVWF	PinMask
		GOTO	SendData

;--------------------------------------------------------------------
SendData:
SendCycle0002PBX:
		MOVF	INDF,w		; get current byte from buffer
		ANDWF	BitMask,w
		BTFSS	STATUS,Z	;SS
		GOTO	SendOne2PBX
;Send Zero
		MOVF	PinMask,w
		XORLW	0FFh
		ANDWF	RAMportB,f

		MOVF	RAMportB,w
		MOVWF	PORTB
		GOTO	SendNext2PBX
SendOne2PBX:
		MOVF	PinMask,w
		IORWF	RAMportB,f

		MOVF	RAMportB,w
		MOVWF	PORTB
		GOTO	SendNext2PBX

SendNext2PBX:
		MOVF	PinMask,w
		XORLW	0FFh
		ANDWF	RAMportB,w

		MOVWF	PORTB
		MOVWF	RAMportB

		BCF	STATUS,C
		RRF	BitMask,f
		BTFSS	STATUS,C	; if 8 bits processed
		GOTO	SendNext02a2PBX
		INCF	FSR,f
		BSF	BitMask,7	; should be 80h
		GOTO	SendNext012PBX
SendNext02a2PBX:
		GOTO	$+1
		NOP
SendNext012PBX:
		GOTO	$+1
		GOTO	$+1
		NOP
		DECFSZ	BitCounter,f
		GOTO	SendCycle0002PBX
		GOTO	SendFinish2PBX
SendFinish2PBX:
		MOVF	PinMask,w
		XORLW	0FFh
		ANDWF	RAMportB,f

		MOVF	RAMportB,w
		MOVWF	PORTB

		CALL	Delay6mks
		GOTO	ResetLatches

;--------------------------------------------------------------------
; 2 procedures
SendAll:	CALL	SendData2Phone
;--------------------------------------------------------------------
SendData2PBX:
		CLRWDT
		CALL	WaitForStartFromPBX
; some delay (appx 80 mks?)
		CALL	Delay26mks
		CALL	Delay26mks

		CALL	SendPhoneData
		CALL	ResetLatches

		CALL	GetPBXdata

; some delay 32*3=96mks
		MOVLW	.3
		MOVWF	TimeCounter
Dl0002:
		CALL	Delay26mks
		CALL	Delay6mks
		DECFSZ	TimeCounter,f
		GOTO	Dl0002

; send confirmation pulse to PBX
		BCF	RAMportB,_Pulse2PBX
		MOVF	RAMportB,w
		MOVWF	PORTB
		CALL	Delay6mks
		BSF	RAMportB,_Pulse2PBX
		MOVF	RAMportB,w
		MOVWF	PORTB
		CALL	Delay6mks
		BCF	RAMportB,_Pulse2PBX
		MOVF	RAMportB,w
		MOVWF	PORTB

		CALL	Delay6mks
		GOTO	ResetLatches

;--------------------------------------------------------------------
SendData2Phone:
; Send 'Start' signal
		BCF	RAMportB,_Pulse2Phone
		MOVF	RAMportB,w
		MOVWF	PORTB
		CALL	Delay6mks
		BSF	RAMportB,_Pulse2Phone
		MOVF	RAMportB,w
		MOVWF	PORTB
		CALL	Delay6mks
		BCF	RAMportB,_Pulse2Phone
		MOVF	RAMportB,w
		MOVWF	PORTB

; this is to get rid of false trigger sets by generated pulses
; 2*Tpulse delay
		CALL	Delay6mks
		CALL	Delay6mks
		CALL	ResetLatches

		CALL	GetPhoneDataNW

; Delay between phone data and pbx data
; We use 32*4=128
; It should NOT exceed appx 150mks
		MOVLW	.4
		MOVWF	TimeCounter
Dl0001:
		CALL	Delay26mks
		CALL	Delay6mks
		DECFSZ	TimeCounter,f
		GOTO	Dl0001

		CALL	SendPBXdata

; check confirmation pulse here
		GOTO	GetConfirmationPulseFromPhone

;--------------------------------------------------------------------
ResetLatches:
; reset trigger (A)
		CALL	ResetLatchB
		GOTO	ResetLatchA

;--------------------------------------------------------------------
ResetLatchB:
; preload TMR0 with 0ffh
		CLRF	TMR0
		DECF	TMR0,f
		BCF	INTCON,_T0IF
		RETURN

;--------------------------------------------------------------------
ResetLatchA:
		BCF	INTCON,_INTF
		RETURN

;--------------------------------------------------------------------
WaitForPulseFromPBX:
;
#if DEBUG
		RETURN
#endif
; waiting for a pulse to appear
WaitForPulseFromPBX1:
		BTFSS	INTCON,_INTF
		GOTO	WaitForPulseFromPBX1
; waiting for the pulse to finish
WaitForPulseFromPBX2:
		CALL	ResetLatchA
		BTFSC	INTCON,_INTF
		GOTO	WaitForPulseFromPBX2
		CALL	ResetLatchB
		CALL	Delay6mks
		GOTO	$+1
		RETURN

;--------------------------------------------------------------------
WaitForPulseFromPhone:
#if DEBUG
		RETURN
#endif
; waiting for a pulse to appear
WaitForPulseFromPhone1:
		BTFSS	INTCON,_T0IF
		GOTO	WaitForPulseFromPhone1
; waiting for the pulse to finish
WaitForPulseFromPhone2:
		CALL	ResetLatchB
		BTFSC	INTCON,_T0IF
		GOTO	WaitForPulseFromPhone2
		CALL	ResetLatchA
		CALL	Delay6mks
		GOTO	$+1
		GOTO	$+1
		RETURN

;--------------------------------------------------------------------
WaitForStartFromPBX:
;
#if DEBUG
		RETURN
#endif
		CALL	ResetLatchA
WaitForClearState:
		MOVLW	.10
		MOVWF	TimeCounter
WaitForClearState0:
		CALL	Delay26mks
		BTFSS	INTCON,_INTF
		GOTO	WaitForClearState1
; if pulse, wait next
		CALL	ResetLatches
		GOTO	WaitForClearState
WaitForClearState1:
		DECFSZ	TimeCounter,f
		GOTO	WaitForClearState0

; waiting for a pulse to appear
WaitForStartFromPBX1:
		BTFSS	INTCON,_INTF
		GOTO	WaitForPulseFromPBX1

; waiting for the pulse to finish
WaitForStartFromPBX1a:
		CALL	ResetLatchA
		BTFSC	INTCON,_INTF
		GOTO	WaitForStartFromPBX1a
		GOTO	ResetLatches

;--------------------------------------------------------------------
RedLEDon:
		BSF	RAMportB,_LED
		MOVF	RAMportB,w
		MOVWF	PORTB
		RETURN

;--------------------------------------------------------------------
RedLEDoff:
		BCF	RAMportB,_LED
		MOVF	RAMportB,w
		MOVWF	PORTB
		RETURN

;--------------------------------------------------------------------
PowerOnInit:
; Set Bank 0 (00h-7fh)
		BCF	STATUS,RP1	; this seems to be unnecessary
		BCF	STATUS,RP0

#if !PIC16F84
; set comparators mode (two independent comparators)
		MOVLW	04h
		MOVWF	CMCON
#endif
; Set Bank 1 (80h -ffh)
		BSF	STATUS,RP0
		MOVLW	_Init_A
		MOVWF	PORTA		;Set data direction for Port_A
		MOVLW	_Init_B
		MOVWF	PORTB		;Set data direction for Port_B
; set prescaler to WDT, set 1:128 prescaler rate
; 
		MOVLW	B'10001111'
		MOVLW	OPTION_REG
		BCF	STATUS,RP0
		CLRF	PORTA		; 
		CLRF	PORTB		; turn off everything
		CLRF	RAMportB
; Clear Global Interrupt Enable bit, however enable RB0/int activity
; this should not generate an interrupt, just set corresponding bit
; enable TMR0 overflow interrupt & RB0/INT
; preload TMR0 with 0ffh

		MOVLW	B'00110000'
		MOVWF	INTCON
		MOVLW	0ffh
		MOVWF	TMR0
		RETURN

;--------------------------------------------------------------------
Delay6mks:
		GOTO	$+1
		RETURN			; 1.0 + 1.0

;--------------------------------------------------------------------
Delay26mks:		; 25.6=32-6.4
		MOVLW	.4	; /5  = 25mks
		MOVWF	TimeCounter26
Delay26mksA:
		GOTO	$+1
		DECFSZ	TimeCounter26,f		; 0.5mks
		GOTO	Delay26mksA		; 1.0mks = 5.0 mks for one loop
		NOP

		RETURN	; 25+1.0=26 mks


;=========================== Constants =============================

mclk		equ	d'4000000'	;Hz
;smpltime	equ	d'10000'	;uS


SMPLNUM		equ	d'128'

LEFTKEY		equ	1
RIGHTKEY	equ	2

chStrikeoff	equ	D'15'
chStart	equ	D'13'
chRepeat equ	D'14'

startWaitAttempts	equ	D'40'

wasRep	equ	0

	include	<frqs4.txt>

;aonsrv:	
AONSRV	macro		;61 clk
	local	aoe
;			movlw	1 << mute
;			xorwf	PORTA, f
 NOP
 NOP
	
	BTFSC	CMCON,C1OUT	; PORTB,io
	goto	positive
	
;				bcf	PORTB, 0
	
	movlw	sin1
	movwf	FSR
	
	movlw	f1
	addwf	fi1, f
	movf	fi1, w
	call	sintab
	
	movlw	f2
	addwf	fi2, f
	movf	fi2, w
	call	sintab
	
	movlw	f3
	addwf	fi3, f
	movf	fi3, w
	call	sintab
	
	movlw	f4
	addwf	fi4, f
	
	movlw	f5
	addwf	fi5, f
	
	movlw	f6
	addwf	fi6, f
	
	goto	aoe
	
positive:
;				bsf	PORTB, 0
	movlw	sin4
	movwf	FSR
	
	movlw	f1
	addwf	fi1, f
	
	movlw	f2
	addwf	fi2, f
	
	movlw	f3
	addwf	fi3, f
	
	movlw	f4
	addwf	fi4, f
	movf	fi4, w
	call	sintab
	
	movlw	f5
	addwf	fi5, f
	movf	fi5, w
	call	sintab
	
	movlw	f6
	addwf	fi6, f
	movf	fi6, w
	call	sintab
	
	nop
	
aoe:
	endm
;	RETURN

;========================================================================

#if !PIC16F84
X_AON:
start:
;	call	init	;ports etc.
	
	SETMEM	aonbuf, 10, 3
	call	aonRequest
	call	waitStart
	JC	pLoop1
;pLoop0:
	call	doAon
	BSF	Flag,_CallerIDisOk
pLoop1:
	RETURN

; ========================================================================

waitStart:
	movlw	2
	movwf	dgtcntr
	movlw	startWaitAttempts
	movwf	atmptcntr
wsLoop:
	call	getRawDigit
	xorlw	chStart
	JNZ	wsAtFl
	decfsz	dgtcntr, f
	goto	wsContinue
	bcf	STATUS, C
	return
wsAtFl:
	movlw	2
	movwf	dgtcntr
wsContinue:
	decfsz	atmptcntr, f
	goto	wsLoop
	bsf	STATUS, C
	return



getRawDigit:			; Uses smplcnt, temp
	SETMEM	sin1, D'12', 0
	movlw	SMPLNUM
	movwf	smplcnt

grd1:				;87
	AONSRV			;61
	DELAYuS	d'78', d'65'
	LOOP	smplcnt, grd1

	movlw	sin1
	movwf	FSR
	movlw	6
	movwf	temp
grdLoop1:
	btfss	0, 7
	goto	grdPos1
	comf	0, f
	incf	0, f
grdPos1:
	movf	0, w
	incf	FSR, f
	btfss	0, 7
	goto	grdPos2
	comf	0, f
	incf	0, f
grdPos2:
	addwf	0, f
	incf	FSR, f
	decfsz	temp, f
	goto	grdLoop1

	clrf	max
	clrf	curind
	clrf	max1ind
	clrf	max2ind
	movlw	6
	movwf	temp
	movlw	cos1
	movwf	FSR
	movwf	maxptr
grdLoop2:
	movf	max, w
	subwf	0, w		; w=f-w=f-max
	btfss	STATUS, C	; skip if not /carry
	goto	grdLess1	; carry, max1>f
	movf	0, w		; max1<=f, new max
	movwf	max
	movf	curind, w
	movwf	max1ind
	movf	FSR, w
	movwf	maxptr
grdLess1:
	incf	FSR, f
	incf	FSR, f
	movlw	6
	addwf	curind, f
	decfsz	temp, f
	goto	grdLoop2

		movlw	d'256'-d'40'
		addwf	max, w
		btfss	STATUS, C
		retlw	d'15'

	movf	maxptr, w
	movwf	FSR
	clrf	0	

	movlw	6
	movwf	temp
	clrf	curind
	clrf	max
	movlw	cos1
	movwf	FSR
grdLoop3:
	movf	max, w
	subwf	0, w		; w=f-w=f-max
	btfss	STATUS, C	; skip if not /carry
	goto	grdLess2	; carry, max1>f
	movf	0, w		; max1<=f, new max
	movwf	max
	movf	curind, w
	movwf	max2ind
grdLess2:
	incf	FSR, f
	incf	FSR, f
	incf	curind, f
	decfsz	temp, f
	goto	grdLoop3

	movf	max1ind, w
	addwf	max2ind, w

;--------------------------------------------------------------------

	goto	dgtable
;--------------------------------------------------------------------

aonRequest:
;;	bsf	STATUS, RP0
	bcf	PORTB, rqst
;;	bcf	STATUS, RP0
	movlw	D'150'	; 100
	movwf	sin1
arql2:
#if DEBUG==FALSE
	DELAYuS	d'995', 5
#endif
	movlw	(1<<rqst)
	xorwf	PORTB, f
	LOOP	sin1, arql2
;;	bsf	STATUS, RP0
;;	bsf	PORTB, rqst
;;	bcf	STATUS, RP0
	return

;--------------------------------------------------------------------
doAon:				;return : w: 	0 - attempts exhausted
				;		1 - all digits received
				;
	movlw	D'64'
	movwf	atmptcntr
	movlw	D'9'
	movwf	dgtcntr
	
 IF(0)				; 0 if assumed to be called immediately
				; after successful call to waitStart
daLoop1:
	call	getRawDigit
	decfsz	atmptcntr, f
	goto	$+2
	retlw	0
	movwf	prev		;previous raw code
	movwf	prevdgt		;previous recovered digit
	xorlw	chStart
	JNZ	daLoop1
 ELSE
	movlw	chStart
	movwf	prev
	movwf	prevdgt
	goto	daCont2
 ENDIF
daCont1:
	call	getRawDigit
	decfsz	atmptcntr, f
	goto	$+2
	retlw	0
	movwf	curdgt
	xorwf	prev, w
	
	JZ	daEq
	movf	curdgt, w
	movwf	prev
	goto	daCont1
daEq:	
	movf	curdgt, w
				xorwf	prevdgt, w
				JZ	daCont2
				movf	curdgt, w
	movwf	prevdgt
	xorlw	chRepeat
	JNZ	daNR
	bsf	smfr, wasRep
	goto	daCont2
daNR:
		if(0)
		movlw	prevdgt	;current digit is in prevdgt
		movwf	FSR	;do whatever you want with it
		call	outdigit;(store or display like in this xmpl)
		endif
		
	movlw	aonbuf-1
	addwf	dgtcntr, w
	movwf	FSR
	movf	prevdgt, w
	movwf	0

	decfsz	dgtcntr, f
	goto	daCont3
	retlw	1
daCont3:
	btfss	smfr, wasRep
	goto	daCont2
	bcf	smfr, wasRep
	goto	daNR
daCont2:
	call	getRawDigit
	decfsz	atmptcntr, f
	goto	$+2
	retlw	0
	movwf	curdgt
	xorwf	prevdgt, w
	JZ	daCont2
	movf	curdgt, w
	movwf	prev
	goto	daCont1

#endif

delay:
	movwf	temp
	
dll2:
	DELAYuS	d'1000', 3
	LOOP	temp, dll2
	return
	
;--------------------------------------------------------------------


		END

