; Date: 28-Aug-1999 Rev. B
;------------------- Project 'Panasonic PBX protocol analyzer' -------
; Layout rev C1
; Telephone: KX-T7130
; F=4MHz
; 1 command=1 mks or 2.0 mks
#include <p16F84.inc>        ; processor specific variable definitions
	 __CONFIG   _CP_OFF & _WDT_ON & _PWRTE_ON & _XT_OSC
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

Interrupt:
		CLRF	INTCON
		RETFIE
;--------------------------------------------------------------------
Start:
#if DEBUG
;		CALL	AON_Test
#endif
		CALL	PowerOnInit
Start0:
		CALL	RedLEDon
		CALL	Delay26mks
		CALL	RedLEDoff
		CALL	SetInitialBuffer001
;--------------------------------------------------------------------
; Main Cycle
Begin:
Begin0:
		CLRWDT

		CALL	SendData2PBX
		CALL	CheckPbxParityBit
		BTFSC	Flag,_PbxParityError
		GOTO	Start0

		CALL	GreenLEDon
		CALL	SendData2Phone
		CALL	GreenLEDoff

		CALL	CheckPhoneParityBit
		BTFSC	Flag,_PhoneParityError
		GOTO	Start0

		CALL	ProcessData
		GOTO	Begin0
Begin1:
		CALL	AON_Test
		CALL	LCD_Display
		CALL	LCD_DisplayRefresh
		GOTO	Begin0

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
		CALL	SendData2Phone
		CALL	SendData2PBX

		MOVLW	LCD_DataBuf+.4
		MOVWF	FSR
		MOVLW	02h
		MOVWF	PBXdataBuf+0
		CALL	LCD_DisplCopy
		CALL	SetPbxRangeBits
		CALL	CalculatePbxParityBit
		CALL	SendData2Phone
		CALL	SendData2PBX

		MOVLW	LCD_DataBuf+.8
		MOVWF	FSR
		MOVLW	03h
		MOVWF	PBXdataBuf+0
		CALL	LCD_DisplCopy
		CALL	SetPbxRangeBits
		CALL	CalculatePbxParityBit
		CALL	SendData2Phone
		CALL	SendData2PBX

		MOVLW	LCD_DataBuf+.12
		MOVWF	FSR
		MOVLW	04h
		MOVWF	PBXdataBuf+0
		CALL	LCD_DisplCopy
		CALL	SetPbxRangeBits
		CALL	CalculatePbxParityBit
		CALL	SendData2Phone
		CALL	SendData2PBX
		RETURN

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
		MOVLW	00h
		MOVWF	PBXdataBuf+2
		MOVWF	PBXdataBuf+3
		MOVLW	00h
		MOVWF	PBXdataBuf+4
		MOVLW	00h
		MOVWF	PBXdataBuf+5
		CALL	SetPbxRangeBits
		CALL	CalculatePbxParityBit

		CALL	SendData2Phone
		CALL	SendData2PBX

		MOVLW	0Ch
		MOVWF	PBXdataBuf+0
		MOVLW	00h
		MOVWF	PBXdataBuf+1
		MOVLW	00h
		MOVWF	PBXdataBuf+2
		MOVWF	PBXdataBuf+3
		MOVLW	00h
		MOVWF	PBXdataBuf+4
		MOVLW	00h
		MOVWF	PBXdataBuf+5
		CALL	SetPbxRangeBits
		CALL	CalculatePbxParityBit

		CALL	SendData2Phone
		CALL	SendData2PBX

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
ImitateRing:
		MOVLW	.200
		MOVWF	CycleCounter
Imitate1:
		MOVLW	08h
		MOVWF	PBXdataBuf+0
		MOVLW	00h
		MOVWF	PBXdataBuf+1
		MOVLW	00h
		MOVWF	PBXdataBuf+2
		MOVLW	00h
		MOVWF	PBXdataBuf+3
		MOVLW	00h
		MOVWF	PBXdataBuf+4
		MOVLW	00h
		MOVWF	PBXdataBuf+5
		CALL	SetPbxRangeBits
		CALL	CalculatePbxParityBit

		CALL	SendData2Phone
		CALL	SendData2PBX

		MOVLW	0ch
		MOVWF	PBXdataBuf+0
		MOVLW	00h
		MOVWF	PBXdataBuf+1
		MOVLW	00h
		MOVWF	PBXdataBuf+2
		MOVLW	00h
		MOVWF	PBXdataBuf+3
		MOVLW	00h
		MOVWF	PBXdataBuf+4
		MOVLW	0c0h
		MOVWF	PBXdataBuf+5
		CALL	SetPbxRangeBits
		CALL	CalculatePbxParityBit

		CALL	SendData2Phone
		CALL	SendData2PBX

		DECFSZ	CycleCounter,f
		GOTO	Imitate1
		RETURN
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
		RETURN

;--------------------------------------------------------------------
SetInitialBuffer001:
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
#define 	Ring	02h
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
		CALL	AON_Test
		CALL	LCD_Display
		CALL	LCD_DisplayRefresh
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
		CALL	RingCheck
;	RETURN
;#if FALSE
		CALL	CheckForDigit1
		BTFSS	Flag,_EQ
		GOTO	ProcessData1
; 'F1' is pressed
		CALL	RedLEDon
		CALL	ImitateRing
;		CALL	AON_Test
;		CALL	LCD_Display
;		CALL	LCD_DisplayRefresh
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
; if F2
		BCF	Flag,_EQ
		MOVLW	31h
		SUBWF	PhoneDataBuf+1,w
		BTFSS	STATUS,Z
		GOTO	CheckForDigit1_NE
		BSF	Flag,_EQ
CheckForDigit2_NE:
		RETURN

;--------------------------------------------------------------------
GetPhoneData:
; waiting for the 'START SIGNAL' to appear
		CALL	WaitForStartFromPBX

		CALL	EnableLatchB
GetPhoneDataNW:
		MOVLW	PhoneDataBuf+0
		MOVWF	FSR
; assume that the first bit is always 1
		MOVLW	01h
		MOVWF	INDF0
		INCF	FSR,f

		MOVLW	80h
		MOVWF	BitMask
		MOVLW	.3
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
Cycle000:
Cycle00:
		GOTO	$+1
; dec time counter
		DECFSZ	TimeCounter,f		; 1mks
		GOTO	Cycle00			; 5 mks this cycle
		NOP

; Timeout for current bit expired
;		BTFSC	Port_B,_GetLatchB		; check point
		BTFSC	INTCON,_T0IF
; check the trigger
		GOTO	ThisIs1
; Current bit is zero
		GOTO	$+1
		GOTO	$+1
		GOTO	$+1
		MOVF	BitMask,w
		XORLW	0ffh
		ANDWF	INDF0,f		; clear current bit

		MOVLW	1	;.11-.3
		MOVWF	TimeCounter

		BCF	STATUS,C
		RRF	BitMask,f
		BTFSS	STATUS,C	; if 8 bits processed
		GOTO	Next02
		INCF	FSR,f
		BSF	BitMask,7	; should be 80h
		GOTO	$+1
		GOTO	Next01
ThisIs1:
;		BCF	RAMportB,_ResetB	; reset trigger
;		MOVF	RAMportB,w
;		MOVWF	Port_B
;		BSF	RAMportB,_ResetB
;		MOVF	RAMportB,w
;		MOVWF	Port_B
	NOP
	NOP
	NOP
	BCF	INTCON,_T0IF
	MOVLW	0ffh
	MOVWF	TMR0
		MOVLW	1;	.11-.3
		MOVWF	TimeCounter
		MOVF	BitMask,w
		IORWF	INDF0,f		; set current bit
		BCF	STATUS,C
		RRF	BitMask,f
		BTFSS	STATUS,C	; if 8 bits processed
		GOTO	Next02
		INCF	FSR,f
		BSF	BitMask,7	; should be 80h
		GOTO	Next01
Next02:
		NOP
		GOTO	Next01
Next01:
		NOP
		GOTO	$+1
		DECFSZ	BitCounter,f
		GOTO	Cycle000	
		GOTO	Finish
Finish:
		RETURN

;--------------------------------------------------------------------
GetConfirmationPulseFromPhone:
;--------------------------------------------------------------------
		CALL	EnableLatchB

		MOVLW	.10	; time to wait confirmation from phone
		MOVWF	TimeCounter
;--------------------------------------------------------------------
; Collect Data from PHONE to PBX (Confirmation pulse)
mCycle000:
mCycle00:
;		BTFSC	Port_B,_GetLatchB		; check the trigger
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
;		BCF	RAMportB,_ResetB
;		MOVF	RAMportB,w
;		MOVWF	Port_B
;		BSF	RAMportB,_ResetB	; reset trigger
;		MOVF	RAMportB,w
;		MOVWF	Port_B
		GOTO	ResetLatchB
;		RETURN

;--------------------------------------------------------------------
GetPBXdata:
		CALL	ResetLatches
		MOVLW	PBXdataBuf+0
		MOVWF	FSR
;; assume that the first bit is always 1
		MOVLW	10h
		MOVWF	INDF0

		MOVLW	08h
		MOVWF	BitMask
		MOVLW	.3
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
nCycle000:
nCycle00:
		GOTO	$+1
; dec time counter
		DECFSZ	TimeCounter,f		; 1mks
		GOTO	nCycle00			; 5 mks this cycle
		NOP

; Timeout for current bit expired
;		BTFSC	Port_B,_GetLatchA		; check point
		BTFSC	INTCON,_INTF
; check the trigger
		GOTO	nThisIs1
; Current bit is zero
		GOTO	$+1
		GOTO	$+1

		GOTO	$+1
		MOVF	BitMask,w
		XORLW	0ffh
		ANDWF	INDF0,f		; clear current bit

		MOVLW	1	;.11-.3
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
;		BCF	RAMportB,_ResetA	; reset trigger
;		MOVF	RAMportB,w
;		MOVWF	Port_B
;		BSF	RAMportB,_ResetA
;		MOVF	RAMportB,w
;		MOVWF	Port_B
	NOP
	NOP
	NOP
	NOP
	NOP
	BCF	INTCON,_INTF
		MOVLW	1;	.11-.3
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
		GOTO	$+1
		DECFSZ	BitCounter,f
		GOTO	nCycle000	
		NOP
; Get Parity bit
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

SendCycle0002PBX:
		MOVF	INDF0,w		; get current byte from buffer
		ANDWF	BitMask,w
		BTFSS	STATUS,Z	;SS
		GOTO	SendOne2PBX
;Send Zero
		NOP
		BCF	RAMportA,_Pulse2PBX
		MOVF	RAMportA,w
		MOVWF	Port_A
		GOTO	SendNext2PBX
SendOne2PBX:
		BSF	RAMportA,_Pulse2PBX
		MOVF	RAMportA,w
		MOVWF	Port_A
		GOTO	SendNext2PBX

SendNext2PBX:
		NOP
		BCF	RAMportA,_Pulse2PBX
		MOVF	RAMportA,w
		MOVWF	Port_A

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
		GOTO	$+1
		NOP
		DECFSZ	BitCounter,f
		GOTO	SendCycle0002PBX
		GOTO	SendFinish2PBX
SendFinish2PBX:
		BCF	RAMportA,_Pulse2PBX
		MOVF	RAMportA,w
		MOVWF	Port_A

		CALL	Delay6mks
		GOTO	ResetLatches
;		RETURN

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

SendCycle0002Phone:
		MOVF	INDF0,w		; get current byte from buffer
		ANDWF	BitMask,w
		BTFSS	STATUS,Z	;SS
		GOTO	SendOne2Phone
;Send Zero
		NOP
		BCF	RAMportA,_Pulse2Phone
		MOVF	RAMportA,w
		MOVWF	Port_A
		GOTO	SendNext2Phone
SendOne2Phone:
		BSF	RAMportA,_Pulse2Phone
		MOVF	RAMportA,w
		MOVWF	Port_A
		GOTO	SendNext2Phone

SendNext2Phone:
		NOP
		BCF	RAMportA,_Pulse2Phone
		MOVF	RAMportA,w
		MOVWF	Port_A

		BCF	STATUS,C
		RRF	BitMask,f
		BTFSS	STATUS,C	; if 8 bits processed
		GOTO	SendNext02a2Phone
		INCF	FSR,f
		BSF	BitMask,7	; should be 80h
		GOTO	SendNext012Phone
SendNext02a2Phone:
		GOTO	$+1
		NOP
SendNext012Phone:
		GOTO	$+1

		GOTO	$+1
		GOTO	$+1
		NOP
		DECFSZ	BitCounter,f
		GOTO	SendCycle0002Phone
		GOTO	SendFinish2Phone
SendFinish2Phone:
		BCF	RAMportA,_Pulse2Phone
		MOVF	RAMportA,w
		MOVWF	Port_A

		CALL	Delay6mks
		CALL	Delay6mks
		GOTO	ResetLatches
;		RETURN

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
;		RETURN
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
; We use 32*3=96
; It should NOT exceed appx 150mks
		MOVLW	.2
		MOVWF	TimeCounter
Dl0001:
		CALL	Delay26mks
		CALL	Delay6mks
		DECFSZ	TimeCounter,f
		GOTO	Dl0001

		CALL	SendPBXdata

; check confirmation pulse here
		CALL	GetConfirmationPulseFromPhone
		RETURN

;--------------------------------------------------------------------
ResetLatches:
;		BCF	RAMportB,_ResetA
;		MOVF	RAMportB,w
;		MOVWF	Port_B
;		BSF	RAMportB,_ResetA	; reset trigger
;		MOVF	RAMportB,w
;		MOVWF	Port_B
	NOP
	NOP
	NOP
	NOP
	NOP
	BCF	INTCON,_INTF

;		BCF	RAMportB,_ResetB
;		MOVF	RAMportB,w
;		MOVWF	Port_B
;		BSF	RAMportB,_ResetB	; reset trigger
;		MOVF	RAMportB,w
;		MOVWF	Port_B
	NOP
	NOP
	NOP
	BCF	INTCON,_T0IF
	MOVLW	0ffh
	MOVWF	TMR0

; works ok but faster
;	MOVLW	9Fh
;	ANDWF	RAMportB,w
;	MOVWF	Port_B
;	IORLW	60h
;	MOVWF	Port_B
;	MOVWF	RAMportB
		RETURN

;--------------------------------------------------------------------
ResetLatchA:
;		BCF	RAMportB,_ResetA
;		MOVF	RAMportB,w
;		MOVWF	Port_B
;		BSF	RAMportB,_ResetA	; reset trigger
;		MOVF	RAMportB,w
;		MOVWF	Port_B
		MOVF	INTCON,w
		ANDLW	B'11101101'
		MOVWF	INTCON
		BSF	INTCON,_INTE
		RETURN

;--------------------------------------------------------------------
ResetLatchB:
;		BCF	RAMportB,_ResetB
;		MOVF	RAMportB,w
;		MOVWF	Port_B
;		BSF	RAMportB,_ResetB	; reset trigger
;		MOVF	RAMportB,w
;		MOVWF	Port_B
	NOP
	NOP
	NOP
	BCF	INTCON,_T0IF
	MOVLW	0ffh
	MOVWF	TMR0
		RETURN

;--------------------------------------------------------------------
EnableLatchA:
;		BSF	RAMportB,_ResetA	; enable trigger
;		MOVF	RAMportB,w
;		MOVWF	Port_B
		RETURN

;--------------------------------------------------------------------
EnableLatchB:
;		BSF	RAMportB,_ResetB	; enable trigger
;		MOVF	RAMportB,w
;		MOVWF	Port_B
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
;		BTFSS	Port_B,_GetLatchA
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
;		BTFSS	Port_B,_GetLatchA
		BTFSS	INTCON,_INTF
		GOTO	WaitForPulseFromPBX1

; waiting for the pulse to finish
WaitForStartFromPBX1a:
		CALL	ResetLatchA
;		BTFSC	Port_B,_GetLatchA
		BTFSC	INTCON,_INTF
		GOTO	WaitForStartFromPBX1a
		CALL	ResetLatches
		RETURN

;--------------------------------------------------------------------
WaitForPulseFromPBX:
;
#if DEBUG
		RETURN
#endif
		CALL	EnableLatchA
; waiting for a pulse to appear
WaitForPulseFromPBX1:
;		BTFSS	Port_B,_GetLatchA
		BTFSS	INTCON,_INTF
		GOTO	WaitForPulseFromPBX1
; waiting for the pulse to finish
WaitForPulseFromPBX2:
		CALL	ResetLatchA
;		BTFSC	Port_B,_GetLatchA
		BTFSC	INTCON,_INTF
		GOTO	WaitForPulseFromPBX2
		CALL	ResetLatches
		RETURN

;--------------------------------------------------------------------
WaitForPulseFromPhone:
#if DEBUG
		RETURN
#endif
; waiting for a pulse to appear
;		BSF	Port_B,_ResetB	; enable trigger
WaitForPulseFromPhone1:
;		BTFSS	Port_B,_GetLatchB
		BTFSS	INTCON,_T0IF
		GOTO	WaitForPulseFromPhone1
; waiting for the pulse to finish
WaitForPulseFromPhone2:
		CALL	ResetLatches
;		BTFSC	Port_B,_GetLatchB
		BTFSC	INTCON,_T0IF
		GOTO	WaitForPulseFromPhone2
		CALL	ResetLatches
		RETURN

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
UpdatePortB:
		MOVWF	temp
		MOVF	RAMportB,w
		MOVWF	Port_B
		MOVF	temp,w
		RETURN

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

		END

