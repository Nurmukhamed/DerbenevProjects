; Date: 26-Sep-1999 Rev. A
;------------------- Project 'Panasonic PBX protocol analyzer' -------
; Layout rev C3
; Telephone: KX-T7130
; F=4MHz
; 1 command=1 mks or 2.0 mks
#include <p16F84.inc>        ; processor specific variable definitions
	 __CONFIG   _CP_OFF & _WDT_OFF & _PWRTE_ON & _XT_OSC
		TITLE	"Project 'Panasonic PBX protocol analyzer'"
		LIST P=16F84

		INCLUDE	"PicReg.equ"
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
		NOP			; 0001
		NOP			; 0002
		NOP			; 0003
		GOTO	Interrupt	; 0004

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
	include	<macro.inc>
	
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

	
DELAY	macro	t
	movlw	t
#if DEBUG==FALSE
	call	delay
#endif
	endm
	
;--------------------------------------------------------------------

dgtable:

	addwf	PCL, f
#include	<dgtbl.txt>
;--------------------------------------------------------------------

Interrupt:
		CLRF	INTCON
		RETFIE
;--------------------------------------------------------------------
Start:
		CALL	PowerOnInit
#if DEBUG
;		CALL	getRawDigit
		CALL	X_AON	;GetCallerID
#endif
Start0:
#if 0
	MOVLW	80h
	XORWF	PORTB,f
	CALL	DirectConnectOn
	BTFSS	PORTB,io
	GOTO	Clr
;set
	BSF	PORTB,6
	GOTO	Start0
Clr:
	BCF	PORTB,6
	GOTO	Start0
#endif	
		CALL	RedLEDon
		CALL	Delay26mks
		CALL	RedLEDoff
		CALL	SetInitialBuffer001
;--------------------------------------------------------------------
; Main Cycle
Begin:
Begin0:
		CLRWDT
; Disconnect PITS from PBX (after GetCallerID etc.)
		CALL	DirectConnectOff
;	goto Begin0
		CALL	SendData2PBX
		CALL	CheckPbxParityBit
		BTFSC	Flag,_PbxParityError
		GOTO	Start0

#if FALSE
; delay to avoid surge from ring relay of PBX during sending 
; digital information to the phone

		MOVLW	.20
		MOVWF	TimeCounter
Dl01:
		CALL	Delay26mks
		DECFSZ	TimeCounter,f
		GOTO	Dl01
#endif

		CALL	GreenLEDon
		CALL	SendData2Phone
		CALL	GreenLEDoff

		CALL	CheckPhoneParityBit
		BTFSC	Flag,_PhoneParityError
		GOTO	Start0

		CALL	ProcessData
		GOTO	Begin0
#if FALSE
Begin1:
		CALL	AON_Test
		CALL	LCD_Display
		CALL	LCD_DisplayRefresh
		GOTO	Begin0
#endif

;--------------------------------------------------------------------
; Direct connect PBX and PITS (used when CALLER ID in progress)
; to avoid disconnection from PBX
DirectConnectOn:
		BCF	Port_B,_DirectConnect
		BSF	Port_B,_DirectConnectL
		RETURN

;--------------------------------------------------------------------
DirectConnectOff:
		BSF	Port_B,_DirectConnect
		BCF	Port_B,_DirectConnectL
		RETURN

;--------------------------------------------------------------------
; Sends characters to a telephone LCD (16 symbols)
LCD_Display:
		MOVLW	LCD_DataBuf+0
		MOVWF	FSR

		MOVLW	01h
		MOVWF	PBXdataBuf+0
		CALL	LCD_DisplCopy
		CALL	SetPbxRangeBits
		CALL	CalculatePbxParityBit
		CALL	SendAll

		MOVLW	LCD_DataBuf+.4
		MOVWF	FSR
		MOVLW	02h
		MOVWF	PBXdataBuf+0
		CALL	LCD_DisplCopy
		CALL	SetPbxRangeBits
		CALL	CalculatePbxParityBit
		CALL	SendAll

		MOVLW	LCD_DataBuf+.8
		MOVWF	FSR
		MOVLW	03h
		MOVWF	PBXdataBuf+0
		CALL	LCD_DisplCopy
		CALL	SetPbxRangeBits
		CALL	CalculatePbxParityBit
		CALL	SendAll

		MOVLW	LCD_DataBuf+.12
		MOVWF	FSR
		MOVLW	04h
		MOVWF	PBXdataBuf+0
		CALL	LCD_DisplCopy
		CALL	SetPbxRangeBits
		CALL	CalculatePbxParityBit
		GOTO	SendAll

LCD_DisplCopy:
		MOVF	INDF,w
		MOVWF	PBXdataBuf+1
		INCF	FSR,f
		MOVF	INDF,w
		MOVWF	PBXdataBuf+2
		INCF	FSR,f
		MOVF	INDF,w
		MOVWF	PBXdataBuf+3
		INCF	FSR,f
		MOVF	INDF,w
		MOVWF	PBXdataBuf+4
		MOVLW	0
		MOVWF	PBXdataBuf+5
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
CalculatePbxParityBit:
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
		CALL	CalculatePbxParityBit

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
		CALL	CalculatePbxParityBit

		CALL	SendAll

		DECFSZ	CycleCounter,f
		GOTO	Refresh1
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
		RETURN

;--------------------------------------------------------------------
#if FALSE
ImitateRing:
		MOVLW	.200
		MOVWF	CycleCounter
Imitate1:
		MOVLW	08h
		MOVWF	PBXdataBuf+0
		MOVLW	00h
		MOVWF	PBXdataBuf+1
;		MOVLW	00h
		MOVWF	PBXdataBuf+2
;		MOVLW	00h
		MOVWF	PBXdataBuf+3
;		MOVLW	00h
		MOVWF	PBXdataBuf+4
;		MOVLW	00h
		MOVWF	PBXdataBuf+5
		CALL	SetPbxRangeBits
		CALL	CalculatePbxParityBit

		CALL	SendAll

		MOVLW	0ch
		MOVWF	PBXdataBuf+0
		MOVLW	00h
		MOVWF	PBXdataBuf+1
;		MOVLW	00h
		MOVWF	PBXdataBuf+2
;		MOVLW	00h
		MOVWF	PBXdataBuf+3
;		MOVLW	00h
		MOVWF	PBXdataBuf+4
		MOVLW	0c0h
		MOVWF	PBXdataBuf+5
		CALL	SetPbxRangeBits
		CALL	CalculatePbxParityBit

		CALL	SendAll

		DECFSZ	CycleCounter,f
		GOTO	Imitate1
		RETURN
#endif
;--------------------------------------------------------------------
AON_Test:
; Filling LCD_DataBuf with ASCII printable characters (16 characters)
; unused space should be filled with ' '(20h)
#if 0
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
SetInitialBuffer001:
#if FALSE
		MOVLW	PhoneDataBuf+0
		MOVWF	FSR
		MOVLW	01h
		MOVWF	INDF0
		INCF	FSR,f	;+1
		MOVLW	00h
		MOVWF	INDF0
		INCF	FSR,f	;+2
		MOVWF	INDF0
		INCF	FSR,f	;+3
		MOVLW	040h
		MOVWF	INDF0
#endif
#if FALSE
		MOVLW	PBXdataBuf+0
		MOVWF	FSR
		MOVLW	010h
		MOVWF	INDF0	;+0
		INCF	FSR,f	
		CLRF	INDF0	;+1
		INCF	FSR,f	
		CLRF	INDF0	;+2
		INCF	FSR,f	
		CLRF	INDF0	;+3
		INCF	FSR,f	
		CLRF	INDF0	;+4
		INCF	FSR,f	
		CLRF	INDF0	;+5
		INCF	FSR,f	
		MOVLW	40h
		MOVWF	INDF0	;+6
#endif
		RETURN

;--------------------------------------------------------------------
RingCheck:
	CALL	RedLEDoff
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

; check whether the receiver is up
		BTFSS	PhoneDataBuf+2,1
		GOTO	RingCheck_NE
;		BSF	Flag,_EQ
	CALL	GetCallerID
	BSF	Flag,_OkToDisplay
	CLRF	NumberOfCycles
		GOTO	RingCheck_Ret
RingCheck_NE:
;	CALL	RedLEDoff
RingCheck_NE1:
		MOVF	PBXdataBuf+0,w
		MOVWF	PrevPBX0
		MOVF	PBXdataBuf+5,w
		MOVWF	PrevPBX5
RingCheck_Ret:
		RETURN
;--------------------------------------------------------------------
ProcessData:
; check whether the receiver is up
		BTFSS	PhoneDataBuf+2,1
		GOTO	ProcessData_1
; Receiver is UP, disconnect HSER and REQUEST (of CALLER ID)
		bcf Port_B,hset
		bcf Port_B,rqst
ProcessData_1:
		CALL	RingCheck
;#if FALSE
		CALL	CheckForDigit1
		BTFSS	Flag,_EQ
		GOTO	ProcessData1
; 'F1' is pressed
		CALL	RedLEDon
#if FALSE
		CALL	ImitateRing
#endif
	CALL	GetCallerID			; for testing ONLY
	BSF	Flag,_OkToDisplay
	CLRF	NumberOfCycles
;	CALL	LCD_Display
;	CALL	LCD_DisplayRefresh
		GOTO	ProcessDataRet0
ProcessData1:
		CALL	CheckForDigit2
		BTFSS	Flag,_EQ
		GOTO	ProcessDataRet
; 'F2' is pressed
		CALL	RedLEDoff
		GOTO	ProcessDataRet0
ProcessDataRet0:
; pretend as if nothing happened
		MOVLW	00h
		MOVWF	PhoneDataBuf+1
		MOVLW	21h		; receiver is down
		MOVWF	PhoneDataBuf+2
ProcessDataRet:
;#endif
		BTFSS	Flag,_OkToDisplay
		GOTO	ProcessData0
		INCF	NumberOfCycles,f
		MOVF	NumberOfCycles,w
		SUBLW	.10
		BTFSC	STATUS,C
		GOTO	ProcessData0
	CALL	LCD_Display
	CALL	LCD_DisplayRefresh
	BCF	Flag,_OkToDisplay
ProcessData0:
		RETURN

;--------------------------------------------------------------------
GetCallerID:
; Direct connect PITS and PBX
		CALL	DirectConnectOn
#if 1
		BSF	Port_B,hset

		DELAY	D'250'
		BCF	Flag,_CallerIDisOk
		CALL	X_AON
#else
	BSF	Port_B,hset
#endif

; process caller ID data to be displayed
		CLRF	ByteCounter

#if 0
; test
	movlw	ab1
	movwf	FSR
	movlw	.1
	movwf	INDF
	incf	FSR,f
	movlw	.2
	movwf	INDF
#endif

#if 1
_NumberOfDigits	EQU	6
GetCallerID1:
		MOVLW	ab1
		ADDWF	ByteCounter,w
		MOVWF	FSR
		MOVF	INDF,w
		ADDLW	'0'
; check if Caller ID is valid
		BTFSS	Flag,_CallerIDisOk
		MOVLW	'*'
		MOVWF	CurrentChar	; get source char

		MOVLW	LCD_DataBuf+0
		ADDWF	ByteCounter,w
		MOVWF	FSR
		MOVF	CurrentChar,w
		MOVWF	INDF		; put it to LCD buffer

		INCF	ByteCounter,f
		MOVF	ByteCounter,w
		SUBLW	_NumberOfDigits-1		; max. digits
		BTFSC	STATUS,C
		GOTO	GetCallerID1
; fill remaining area with spaces
FillSpace:
		MOVLW	LCD_DataBuf+0
		ADDWF	ByteCounter,w
		MOVWF	FSR
		MOVLW	' '
		MOVWF	INDF
		INCF	ByteCounter,f
		MOVF	ByteCounter,w
		SUBLW	.16-1		; max. digits
		BTFSC	STATUS,C
		GOTO	FillSpace
; Clear RAM
		CLRF	ByteCounter
ClearRAM:
		MOVLW	17h	; END of RAM
		ADDWF	ByteCounter,w
		MOVWF	FSR
		CLRF	INDF
		INCF	ByteCounter,f
		MOVF	ByteCounter,w
		SUBLW	40h-17h-1		; max. digits
		BTFSC	STATUS,C
		GOTO	ClearRAM
#endif	
#if 1
;	CALL	AON_Test

	MOVLW	.255
	MOVWF	CurrentChar
xxx:
	MOVLW	.255
	MOVWF	ByteCounter
xxx1:
	CLRWDT
	CALL	Delay26mks
	DECFSZ	ByteCounter,f
	GOTO	xxx1
	DECFSZ	CurrentChar,f
	GOTO	xxx
#endif
		RETURN

;--------------------------------------------------------------------
CheckForDigit1:
; if F1
		BCF	Flag,_EQ
		MOVLW	30h
		SUBWF	PhoneDataBuf+1,w
		BTFSS	STATUS,Z
		GOTO	CheckForDigit1_NE
		BSF	Flag,_EQ
CheckForDigit1_NE:
		RETURN

;--------------------------------------------------------------------
CheckForDigit2:
#if FALSE
; if F2
		BCF	Flag,_EQ
		MOVLW	31h
		SUBWF	PhoneDataBuf+1,w
		BTFSS	STATUS,Z
		GOTO	CheckForDigit1_NE
		BSF	Flag,_EQ
CheckForDigit2_NE:
#endif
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
		MOVWF	INDF0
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
		MOVWF	INDF0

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
		ANDWF	INDF0,f		; clear current bit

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
		IORWF	INDF0,f		; set current bit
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
		MOVWF	IntMask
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
		MOVWF	IntMask
		GOTO	SendData

;--------------------------------------------------------------------
SendData:
SendCycle0002PBX:
		MOVF	INDF0,w		; get current byte from buffer
		ANDWF	BitMask,w
		BTFSS	STATUS,Z	;SS
		GOTO	SendOne2PBX
;Send Zero
		MOVF	PinMask,w
		XORLW	0FFh
		ANDWF	RAMportA,f

		MOVF	RAMportA,w
		MOVWF	Port_A
		GOTO	SendNext2PBX
SendOne2PBX:
		MOVF	PinMask,w
		IORWF	RAMportA,f

		MOVF	RAMportA,w
		MOVWF	Port_A
		GOTO	SendNext2PBX

SendNext2PBX:
		MOVF	PinMask,w
		XORLW	0FFh
		ANDWF	RAMportA,w

		MOVWF	Port_A
		MOVWF	RAMportA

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
		ANDWF	RAMportA,f

		MOVF	RAMportA,w
		MOVWF	Port_A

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
		BCF	RAMportA,_Pulse2PBX
		MOVF	RAMportA,w
		MOVWF	Port_A
		CALL	Delay6mks
		BSF	RAMportA,_Pulse2PBX
		MOVF	RAMportA,w
		MOVWF	Port_A
		CALL	Delay6mks
		BCF	RAMportA,_Pulse2PBX
		MOVF	RAMportA,w
		MOVWF	Port_A

		CALL	Delay6mks
		GOTO	ResetLatches

;--------------------------------------------------------------------
SendData2Phone:
; Send 'Start' signal
		BCF	RAMportA,_Pulse2Phone
		MOVF	RAMportA,w
		MOVWF	Port_A
		CALL	Delay6mks
		BSF	RAMportA,_Pulse2Phone
		MOVF	RAMportA,w
		MOVWF	Port_A
		CALL	Delay6mks
		BCF	RAMportA,_Pulse2Phone
		MOVF	RAMportA,w
		MOVWF	Port_A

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
		GOTO	ResetLatches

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
		CALL	ResetLatches
		BTFSC	INTCON,_T0IF
		GOTO	WaitForPulseFromPhone2
		GOTO	ResetLatches

;--------------------------------------------------------------------
RedLEDon:
#if DEBUG
		RETURN
#endif
		BSF	RAMportA,_RedLED
		GOTO	UpdatePortA

;--------------------------------------------------------------------
RedLEDoff:
#if DEBUG
		RETURN
#endif
		BCF	RAMportA,_RedLED
		GOTO	UpdatePortA

;--------------------------------------------------------------------
GreenLEDon:
#if DEBUG
		RETURN
#endif
		BSF	RAMportA,_GreenLED
		GOTO	UpdatePortA

;--------------------------------------------------------------------
GreenLEDoff:
#if DEBUG
		RETURN
#endif
		BCF	RAMportA,_GreenLED
		GOTO	UpdatePortA

;--------------------------------------------------------------------
;------- Update PortA based on memory mirror cell ------------
UpdatePortA:
		MOVWF	temp
		MOVF	RAMportA,w
		MOVWF	Port_A
		MOVF	temp,w
		RETURN

;--------------------------------------------------------------------
;------- Update PortB based on memory mirror cell ------------
;UpdatePortB:
;		MOVWF	temp
;		MOVF	RAMportB,w
;		MOVWF	Port_B
;		MOVF	temp,w
;		RETURN

;--------------------------------------------------------------------
PowerOnInit:
; Set Bank 0 (00h-7fh)
		BCF	STATUS,RP1
		BCF	STATUS,RP0

; Set Bank 1 (80h -ffh)
		BSF	STATUS,RP0
		MOVLW	_Init_A
		MOVWF	TRISA		;Set data direction for Port_A
		MOVLW	_Init_B
		MOVWF	TRISB		;Set data direction for Port_B
; set prescaler to WDT, set 1:128 prescaler rate
; 
		MOVLW	B'10001111'
		MOVLW	OPTIONREG
		BCF	STATUS,RP0
		CLRF	Port_A		; turn off everything
		CLRF	Port_B		;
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

;--------------------------------------------------------------------
;	LIST	p=16f84
;	A.0, A.1 - LCD (out)
;	A.3	 - io (in)
;	A.2	 - rqst
;	A.4	 - SpPhone

;	B.0-B.6  - kbd
;	B.7	 - ringdtct

;========================== I/O ports ==============================

#if 0
LCD_Dat		equ	0;
LCD_Clk		equ	1;

mute	equ	0    ;                     

kbPort		equ	PORTB
#endif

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

;=========================== RAM ====================================

	CBLOCK	17h
fi1
fi2
fi3
fi4
fi5
fi6
sin1
cos1
sin2
cos2
sin3
cos3
sin4
cos4
sin5
cos5
sin6
cos6

smfr
;;temp
smplcnt
tmrcnt
atmptcntr
dgtcntr
rqcnt
prev
curdgt
prevdgt
dtemp
dcntr
dlcntr1
dlcntr2
diaux
cbuf
aonbuf, ab1, ab2, ab3, ab4, ab5, ab6, ab7, ab8, ab9, ab10
LCD_tmp
	ENDC




max		equ	fi1
maxptr		equ	fi2
curind		equ	fi3
max1ind		equ	fi4
max2ind		equ	fi5
wcdlcntr	equ	fi6


; ========================================================================

	
;aonsrv:	
AONSRV	macro		;61 clk
	local	aoe
;			movlw	1 << mute
;			xorwf	PORTA, f
 NOP
 NOP
	
	btfsc	PORTB, io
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
;	call	aonRequest
;	call	waitStart
;	JNC	pLoop0
;	RETURN
#if 0
sit76:
	
	movlw	10
	movwf	temp
clr_it:
	clrf	LCD_tmp
	call	OutDigit_
        LOOP	temp,clr_it
whook:
;	call	display_number
wait56:
	btfss	PORTB, hset
	goto	wait56 ;scan of handset
	DELAY	D'250'
        goto	pLoop
#endif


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

;----------------------------------------------------------

	goto	dgtable
;----------------------------------------------

delay:
	movwf	temp
	
dll2:
	DELAYuS	d'1000', 3
	LOOP	temp, dll2
	return
	

aonRequest:
;;	bsf	STATUS, RP0
	bcf	PORTB, rqst
;;	bcf	STATUS, RP0
	movlw	D'100'
	movwf	sin1
arql2:
#if DEBUG==FALSE
	DELAYuS	d'1000', 5
#endif
	movlw	(1<<rqst)
	xorwf	PORTB, f
	LOOP	sin1, arql2
;;	bsf	STATUS, RP0
;;	bsf	PORTB, rqst
;;	bcf	STATUS, RP0
	return

;--------------------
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

#if 0
OutDigit_:
		swapf	LCD_tmp
		call	RiseDat
		call	RiseClk
		rlf	LCD_tmp
		btfss STATUS, C
			call	DownDat
		call	DownClk
		call	RiseDat
		call	RiseClk
		rlf	LCD_tmp
		btfss STATUS, C
			call	DownDat
		call	DownClk
		call	RiseDat
		call	RiseClk
		rlf	LCD_tmp
		btfss STATUS, C
			call	DownDat
		call	DownClk
		call	RiseDat
		call	RiseClk
		rlf	LCD_tmp
		btfss STATUS, C
			call	DownDat
		call	DownClk
		call	DownDat
		return
RiseDat:	bsf	PORTA, LCD_Dat
		return

RiseClk:	bsf	PORTA, LCD_Clk
		return

DownDat:	bcf	PORTA, LCD_Dat
		return

DownClk:	bcf	PORTA, LCD_Clk

		return

display_number:

	movlw	10
	movwf	temp
clear_it:
	clrf	LCD_tmp
	call	OutDigit_
        LOOP	temp,clear_it
	movlw	6
	movwf	temp
	movlw	low (aonbuf+2)
	movwf	FSR
out45:
	movf	INDF,0
	movwf	LCD_tmp
	call	OutDigit_
	incf	FSR
	LOOP	temp, out45
	return
#endif

		END

