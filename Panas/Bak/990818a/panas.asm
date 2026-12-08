; Date: 17-Aug-1999 Rev. A
;------------------- Project 'Panasonic PBX protocol analyzer' -------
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
		CALL	DisableInterrupts
		RETFIE
;--------------------------------------------------------------------
Start:
#if DEBUG
	CALL	GetPBXdata
#endif
		CALL	PowerOnInit
		CALL	RedLEDon
		CALL	Delay26mks
		CALL	RedLEDoff
		CALL	SetInitialBuffer001
;	GOTO	Test
;--------------------------------------------------------------------
; Main Cycle
Begin:
Begin0:
		CLRWDT
		CALL	SendData2PBX
		CALL	CheckPbxParityBit
		BTFSC	Flag,_PbxParityError
		CALL	GreenLEDon
		CALL	SendData2Phone
		CALL	CheckPhoneParityBit
		BTFSC	Flag,_PhoneParityError
		CALL	GreenLEDon

		CALL	ProcessData
;		CALL	ErrorCheck	; check confirmation pulse
;		CALL	CheckReceiverState
;		BTFSS	Flag,_EQ
		GOTO	Begin0
Begin1:
		CALL	AON_Test
		CALL	LCD_Display
		CALL	LCD_DisplayRefresh
		GOTO	Begin0

;--------------------------------------------------------------------
Test:
		CALL	AON_Test
		CALL	LCD_Display
Test1:
		CLRWDT
		CALL	LCD_DisplayRefresh
		GOTO	Test1

;--------------------------------------------------------------------
CheckReceiverState:
		BSF	Flag,_EQ	; set equals flag
		MOVLW	04h
		SUBWF	PhoneDataBuf+0,w
		BTFSS	STATUS,Z
		BCF	Flag,_EQ
		MOVLW	00h
		SUBWF	PhoneDataBuf+1,w
		BTFSS	STATUS,Z
		BCF	Flag,_EQ
		MOVLW	8fh
		SUBWF	PhoneDataBuf+2,w
		BTFSS	STATUS,Z
		BCF	Flag,_EQ
		RETURN

;--------------------------------------------------------------------
; in: FSR-source characters buffer
EncodeCurrentCharacters:
		MOVF	INDF0,w		; character 0
		CALL	ShiftLeft2
		MOVWF	temp
		ANDLW	03h
;		IORLW	B'01000100'
		MOVWF	PBXdataBuf+0

		MOVF	temp,w
		ANDLW	0FCh
		MOVWF	PBXdataBuf+1

		INCF	FSR,f
		MOVF	INDF0,w		; character 1
		CALL	ShiftLeft2
		MOVWF	temp
		ANDLW	03h
		IORWF	PBXdataBuf+1,f
;
		MOVF	temp,w
		ANDLW	0FCh
		MOVWF	PBXdataBuf+2

		INCF	FSR,f
		MOVF	INDF0,w		; character 2
		CALL	ShiftLeft2
		MOVWF	temp
		ANDLW	03h
		IORWF	PBXdataBuf+2,f

;
		MOVF	temp,w
		ANDLW	0FCh
		MOVWF	PBXdataBuf+3

		INCF	FSR,f
		MOVF	INDF0,w		; character 3
		CALL	ShiftLeft2
		MOVWF	temp
		ANDLW	03h
		IORWF	PBXdataBuf+3,f
;
		MOVF	temp,w
		ANDLW	0FCh
		MOVWF	PBXdataBuf+4

;		MOVLW	03h
;		MOVWF	PBXdataBuf+5

		RETURN

;--------------------------------------------------------------------
; Sends characters to a telephone LCD (16 symbols)
LCD_Display:
		MOVLW	LCD_DataBuf+0
		MOVWF	FSR
		CALL	EncodeCurrentCharacters		; first 4 chars
		MOVLW	44h
		IORWF	PBXdataBuf+0,f
		MOVLW	01h
		MOVWF	PBXdataBuf+5
		CALL	CalculateParityBit
		CALL	SendData2Phone
		CALL	SendData2PBX

		MOVLW	LCD_DataBuf+4
		MOVWF	FSR
		CALL	EncodeCurrentCharacters		; second 4 chars
		MOVLW	48h
		IORWF	PBXdataBuf+0,f
		MOVLW	01h
		MOVWF	PBXdataBuf+5
		CALL	CalculateParityBit
		CALL	SendData2Phone
		CALL	SendData2PBX

		MOVLW	LCD_DataBuf+8
		MOVWF	FSR
		CALL	EncodeCurrentCharacters		; third 4 chars
		MOVLW	4ch
		IORWF	PBXdataBuf+0,f
		MOVLW	01h
		MOVWF	PBXdataBuf+.5
		CALL	CalculateParityBit
		CALL	SendData2Phone
		CALL	SendData2PBX

		MOVLW	LCD_DataBuf+.12
		MOVWF	FSR
		CALL	EncodeCurrentCharacters		; fourth(last) 4 chars
		MOVLW	50h
		IORWF	PBXdataBuf+0,f
		MOVLW	01h
		MOVWF	PBXdataBuf+.5
		CALL	CalculateParityBit
		CALL	SendData2Phone
		CALL	SendData2PBX
		RETURN

;--------------------------------------------------------------------
ShiftLeft2:
		MOVWF	temp
		ADDWF	temp,f
		BTFSC	STATUS,C
		BSF	temp,0		; if carry
		MOVF	temp,w
		ADDWF	temp,w
		BTFSC	STATUS,C
		IORLW	01h		; if carry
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
CalculateParityBit:
		RETURN

;--------------------------------------------------------------------
LCD_DisplayRefresh:
; Update telephone LCD during some time

		MOVLW	.30
		MOVWF	CycleCounter
Refresh1:
		MOVLW	70h
		MOVWF	PBXdataBuf+0
		CLRW
		MOVWF	PBXdataBuf+1
		MOVWF	PBXdataBuf+2
		MOVWF	PBXdataBuf+3
		MOVWF	PBXdataBuf+4
		MOVLW	01h
		MOVWF	PBXdataBuf+5
		CALL	CalculateParityBit

		CALL	SendData2Phone
		CALL	SendData2PBX

		MOVLW	60h
		MOVWF	PBXdataBuf+0
		CLRW
		MOVWF	PBXdataBuf+1
		MOVWF	PBXdataBuf+2
		MOVWF	PBXdataBuf+3
		MOVWF	PBXdataBuf+4
		MOVLW	01h
		MOVWF	PBXdataBuf+5
		CALL	CalculateParityBit

		CALL	SendData2Phone
		CALL	SendData2PBX

		DECFSZ	CycleCounter,f
		GOTO	Refresh1
		RETURN

;--------------------------------------------------------------------
ImitateRing:

 goto aaa
		MOVLW	.100
		MOVWF	CycleCounter
Imitate1:
		MOVLW	60h
		MOVWF	PBXdataBuf+0
		MOVLW	30h
		MOVWF	PBXdataBuf+1
		MOVLW	00h
		MOVWF	PBXdataBuf+2
		MOVWF	PBXdataBuf+3
		MOVWF	PBXdataBuf+4
		MOVLW	1bh
		MOVWF	PBXdataBuf+5
		CALL	CalculateParityBit

		CALL	SendData2Phone
		CALL	SendData2PBX

		MOVLW	70h
		MOVWF	PBXdataBuf+0
		MOVLW	00h
		MOVWF	PBXdataBuf+1
		MOVLW	00h
		MOVWF	PBXdataBuf+2
		MOVWF	PBXdataBuf+3
		MOVWF	PBXdataBuf+4
		MOVLW	19h
		MOVWF	PBXdataBuf+5
		CALL	CalculateParityBit

		CALL	SendData2Phone
		CALL	SendData2PBX

		DECFSZ	CycleCounter,f
		GOTO	Imitate1
aaa:

		MOVLW	.200
		MOVWF	CycleCounter
Imitate2:
 goto bbb
		MOVLW	74h
		MOVWF	PBXdataBuf+0
		MOVLW	00h
		MOVWF	PBXdataBuf+1
		MOVLW	00h
		MOVWF	PBXdataBuf+2
		MOVWF	PBXdataBuf+3
		MOVWF	PBXdataBuf+4
		MOVLW	03h
		MOVWF	PBXdataBuf+5
		CALL	CalculateParityBit

		CALL	SendData2Phone
		CALL	SendData2PBX
bbb:
		MOVLW	60h
		MOVWF	PBXdataBuf+0
		MOVLW	30h
		MOVWF	PBXdataBuf+1
		MOVLW	00h
		MOVWF	PBXdataBuf+2
		MOVWF	PBXdataBuf+3
		MOVWF	PBXdataBuf+4
		MOVLW	1Bh
		MOVWF	PBXdataBuf+5
		CALL	CalculateParityBit

		CALL	SendData2Phone
		CALL	SendData2PBX

		DECFSZ	CycleCounter,f
		GOTO	Imitate2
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
		MOVLW	04h
		MOVWF	INDF0
		INCF	FSR,f	;+1
		MOVLW	000h
		MOVWF	INDF0
		INCF	FSR,f	;+2
		MOVLW	001h
		MOVWF	INDF0

		MOVLW	PBXdataBuf+0
		MOVWF	FSR
		MOVLW	040h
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
		MOVLW	001h
		MOVWF	INDF0	;+5
		RETURN

;--------------------------------------------------------------------
ProcessData:
;#if FALSE
		CALL	CheckForDigit1
		BTFSS	Flag,_EQ
		GOTO	ProcessData1
; 'F1' is pressed (receiver is down)				
		CALL	RedLEDon
		CALL	ImitateRing
		GOTO	ProcessDataRet0
ProcessData1:
		CALL	CheckForDigit2
		BTFSS	Flag,_EQ
		GOTO	ProcessDataRet
; 'F2' is pressed (receiver is down)				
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
; if 1
		BCF	Flag,_EQ
		MOVLW	11h
		SUBWF	PhoneDataBuf+1,w
		BTFSS	STATUS,Z
		GOTO	CheckForDigit1_NE
		BSF	Flag,_EQ
CheckForDigit1_NE:
		RETURN

;--------------------------------------------------------------------
CheckForDigit2:
; if 2
		BCF	Flag,_EQ
		MOVLW	12h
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
		BTFSC	Port_B,_GetLatchB		; check point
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
		BCF	RAMportB,_ResetB	; reset trigger
		MOVF	RAMportB,w
		MOVWF	Port_B
		BSF	RAMportB,_ResetB
		MOVF	RAMportB,w
		MOVWF	Port_B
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

		MOVLW	.10	; ??? time to wait confirmation from phone
		MOVWF	TimeCounter
;--------------------------------------------------------------------
; Collect Data from PHONE to PBX (Confirmation pulse)
mCycle000:
mCycle00:
		BTFSC	Port_B,_GetLatchB		; check the trigger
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
		BCF	RAMportB,_ResetB
		MOVF	RAMportB,w
		MOVWF	Port_B
		BSF	RAMportB,_ResetB	; reset trigger
		MOVF	RAMportB,w
		MOVWF	Port_B
		RETURN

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
; Collect Data from PHONE to PBX
nCycle000:
nCycle00:
		GOTO	$+1
; dec time counter
		DECFSZ	TimeCounter,f		; 1mks
		GOTO	nCycle00			; 5 mks this cycle
		NOP

; Timeout for current bit expired
		BTFSC	Port_B,_GetLatchA		; check point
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
		BCF	RAMportB,_ResetA	; reset trigger
		MOVF	RAMportB,w
		MOVWF	Port_B
		BSF	RAMportB,_ResetA
		MOVF	RAMportB,w
		MOVWF	Port_B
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
		BSF	RAMportA,_Pulse2PBX
		MOVF	RAMportA,w
		MOVWF	Port_A
		GOTO	SendNext2PBX
SendOne2PBX:
		BCF	RAMportA,_Pulse2PBX
		MOVF	RAMportA,w
		MOVWF	Port_A
		GOTO	SendNext2PBX

SendNext2PBX:
		NOP
		BSF	RAMportA,_Pulse2PBX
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
		BSF	RAMportA,_Pulse2PBX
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
		BSF	RAMportA,_Pulse2Phone
		MOVF	RAMportA,w
		MOVWF	Port_A
		GOTO	SendNext2Phone
SendOne2Phone:
		BCF	RAMportA,_Pulse2Phone
		MOVF	RAMportA,w
		MOVWF	Port_A
		GOTO	SendNext2Phone

SendNext2Phone:
		NOP
		BSF	RAMportA,_Pulse2Phone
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
		BSF	RAMportA,_Pulse2Phone
		MOVF	RAMportA,w
		MOVWF	Port_A

		CALL	Delay6mks
		CALL	Delay6mks
		GOTO	ResetLatches
;		RETURN

;--------------------------------------------------------------------
SendData2PBX:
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
		BSF	RAMportA,_Pulse2PBX
		MOVF	RAMportA,w
		MOVWF	Port_A
		CALL	Delay6mks
		BCF	RAMportA,_Pulse2PBX
		MOVF	RAMportA,w
		MOVWF	Port_A
		CALL	Delay6mks
		BSF	RAMportA,_Pulse2PBX
		MOVF	RAMportA,w
		MOVWF	Port_A

		CALL	Delay6mks
		GOTO	ResetLatches
;		RETURN
;--------------------------------------------------------------------
SendData2Phone:
		CALL	GreenLEDon
; Send 'Start' signal
		BSF	RAMportA,_Pulse2Phone
		MOVF	RAMportA,w
		MOVWF	Port_A
		CALL	Delay6mks
		BCF	RAMportA,_Pulse2Phone
		MOVF	RAMportA,w
		MOVWF	Port_A
		CALL	Delay6mks
		BSF	RAMportA,_Pulse2Phone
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

		CALL	GreenLEDoff
		RETURN

;--------------------------------------------------------------------
ResetLatches:
		BCF	RAMportB,_ResetA
		MOVF	RAMportB,w
		MOVWF	Port_B
		BSF	RAMportB,_ResetA	; reset trigger
		MOVF	RAMportB,w
		MOVWF	Port_B

		BCF	RAMportB,_ResetB
		MOVF	RAMportB,w
		MOVWF	Port_B
		BSF	RAMportB,_ResetB	; reset trigger
		MOVF	RAMportB,w
		MOVWF	Port_B
		RETURN

;--------------------------------------------------------------------
ResetLatchA:
		BCF	RAMportB,_ResetA
		MOVF	RAMportB,w
		MOVWF	Port_B
		BSF	RAMportB,_ResetA	; reset trigger
		MOVF	RAMportB,w
		MOVWF	Port_B
		RETURN

;--------------------------------------------------------------------
EnableLatchA:
		BSF	RAMportB,_ResetA	; enable trigger
		MOVF	RAMportB,w
		MOVWF	Port_B
		RETURN

;--------------------------------------------------------------------
EnableLatchB:
		BSF	RAMportB,_ResetB	; enable trigger
		MOVF	RAMportB,w
		MOVWF	Port_B
		RETURN

;--------------------------------------------------------------------
WaitForStartFromPBX:
#if DEBUG
		RETURN
#endif
		CALL	ResetLatchA
WaitForClearState:
		MOVLW	.10
		MOVWF	TimeCounter
WaitForClearState0:
		CALL	Delay26mks
		BTFSS	Port_B,_GetLatchA
		GOTO	WaitForClearState1
; if pulse, wait next
		CALL	ResetLatches
		GOTO	WaitForClearState
WaitForClearState1:
		DECFSZ	TimeCounter,f
		GOTO	WaitForClearState0

; waiting for a pulse to appear
WaitForStartFromPBX1:
		BTFSS	Port_B,_GetLatchA
		GOTO	WaitForPulseFromPBX1

; waiting for the pulse to finish
WaitForStartFromPBX1a:
		CALL	ResetLatchA
		BTFSC	Port_B,_GetLatchA
		GOTO	WaitForStartFromPBX1a
		CALL	ResetLatches
		RETURN

;--------------------------------------------------------------------
WaitForPulseFromPBX:
#if DEBUG
		RETURN
#endif
		CALL	EnableLatchA
; waiting for a pulse to appear
WaitForPulseFromPBX1:
		BTFSS	Port_B,_GetLatchA
		GOTO	WaitForPulseFromPBX1
; waiting for the pulse to finish
WaitForPulseFromPBX2:
		CALL	ResetLatchA
		BTFSC	Port_B,_GetLatchA
		GOTO	WaitForPulseFromPBX2
		CALL	ResetLatches
		RETURN

;--------------------------------------------------------------------
WaitForPulseFromPhone:
#if DEBUG
		RETURN
#endif
; waiting for a pulse to appear
		BSF	Port_B,_ResetB	; enable trigger
WaitForPulseFromPhone1:
		BTFSS	Port_B,_GetLatchB
		GOTO	WaitForPulseFromPhone1
; waiting for the pulse to finish
WaitForPulseFromPhone2:
		CALL	ResetLatches
		BTFSC	Port_B,_GetLatchB
		GOTO	WaitForPulseFromPhone2
		CALL	ResetLatches
		RETURN

;--------------------------------------------------------------------
ErrorCheck:
		BCF	Flag,_Error
		BTFSS	Flag,_Confirmation
		BSF	Flag,_Error

		BTFSC	Flag,_Error
		CALL	GreenLEDon
		BTFSS	Flag,_Error
		CALL	GreenLEDoff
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
		MOVLW	B'11001111'
		MOVLW	OPTIONREG
		BCF	STATUS,RP0
		CLRF	Port_A		; turn off everything
		CLRF	Port_B		;
		RETURN

;------------------- Disable Interrupts -----------------------
DisableInterrupts:
		CLRF	INTCON
		MOVF	INTCON,f		; check for zero
		BTFSS	STATUS,Z
		GOTO	DisableInterrupts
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

