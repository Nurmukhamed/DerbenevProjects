; Date: 16-Aug-1999 Rev. A
;------------------- Project 'Panasonic PBX protocol analyzer' -------
; F=8MHz
; 1 command=.5 mks or 1.0 mks
#include <p16F84.inc>        ; processor specific variable definitions
	 __CONFIG   _CP_OFF & _WDT_OFF & _PWRTE_ON & _HS_OSC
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

;--------------------------------------------------------------------
Start:
#if DEBUG
	CALL	AON_Test
	CALL	LCD_Display
#endif
		CALL	PowerOnInit
		CALL	InitSerialPort
		CALL	SetInitialBuffer001
		CALL	RedLEDoff
	GOTO Test
Begin:
		CALL	GreenLEDoff
		CALL	SendData2PBX
		CALL	SendData2Phone
		CALL	ProcessData
		CALL	ErrorCheck	; check confirmation pulse
		CALL	GreenLEDon
		CALL	SendDataRS232
;	call Delay50ms
;		CALL	SendData2Test
		CALL	GreenLEDoff
		GOTO	Begin

;--------------------------------------------------------------------
Test:

Test0:
		CALL	SendData2PBX
		CALL	SendData2Phone
		CALL	SendDataRS232
		CALL	CheckReceiverState
		BTFSS	Flag,_EQ
		GOTO	Test0
Test1:
		CALL	AON_Test
		CALL	LCD_Display
		GOTO	Test0


;		CALL	RedLEDoff
;Test1:
;		CALL	GreenLEDoff
;		CALL	GetAllData
;		CALL	SetInitialBuffer001
;		CALL	SendData2Phone
;		CALL	GreenLEDon
;		CALL	ErrorCheck
;		CALL	SendDataRS232
;		GOTO	Test1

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

		BTFSS	Flag,_EQ
		CALL	RedLEDon
		BTFSC	Flag,_EQ
		CALL	RedLEDoff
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
		MOVF	INDF0,w		; character 0
		CALL	ShiftLeft2
		MOVWF	temp
		ANDLW	03h
		IORWF	PBXdataBuf+1,f
;
		MOVF	temp,w
		ANDLW	0FCh
		MOVWF	PBXdataBuf+2

		INCF	FSR,f
		MOVF	INDF0,w		; character 0
		CALL	ShiftLeft2
		MOVWF	temp
		ANDLW	03h
		IORWF	PBXdataBuf+2,f

;
		MOVF	temp,w
		ANDLW	0FCh
		MOVWF	PBXdataBuf+3

		INCF	FSR,f
		MOVF	INDF0,w		; character 0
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
LCD_Display:
		MOVLW	LCD_DataBuf+0
		MOVWF	FSR
		CALL	EncodeCurrentCharacters		; first 4 chars
		MOVLW	44h
		IORWF	PBXdataBuf+0,f
		CALL	CalculateParityBit
		MOVLW	01h
		BTFSC	Flag,_Parity
		IORLW	02h
		MOVWF	PBXdataBuf+5
		CALL	SendData2Phone
		CALL	SendDataRS232
		CALL	SendData2PBX

		MOVLW	LCD_DataBuf+4
		MOVWF	FSR
		CALL	EncodeCurrentCharacters		; first 4 chars
		MOVLW	48h
		IORWF	PBXdataBuf+0,f
		CALL	CalculateParityBit
		MOVLW	01h
		BTFSC	Flag,_Parity
		IORLW	02h
		MOVWF	PBXdataBuf+5
		CALL	SendData2Phone
		CALL	SendDataRS232
		CALL	SendData2PBX

		MOVLW	LCD_DataBuf+8
		MOVWF	FSR
		CALL	EncodeCurrentCharacters		; first 4 chars
		MOVLW	4ch
		IORWF	PBXdataBuf+0,f
		CALL	CalculateParityBit
		MOVLW	01h
		BTFSC	Flag,_Parity
		IORLW	02h
		MOVWF	PBXdataBuf+.5
		CALL	SendData2Phone
		CALL	SendDataRS232
		CALL	SendData2PBX

		MOVLW	LCD_DataBuf+.12
		MOVWF	FSR
		CALL	EncodeCurrentCharacters		; first 4 chars
		MOVLW	50h
		IORWF	PBXdataBuf+0,f
		CALL	CalculateParityBit
		MOVLW	01h
		BTFSC	Flag,_Parity
		IORLW	02h
		MOVWF	PBXdataBuf+.5
		CALL	SendData2Phone
		CALL	SendDataRS232
		CALL	SendData2PBX

		MOVLW	.30
		MOVWF	CycleCounter
Test2:
		MOVLW	70h
		MOVWF	PBXdataBuf+0
		CLRW
		MOVWF	PBXdataBuf+1
		MOVWF	PBXdataBuf+2
		MOVWF	PBXdataBuf+3
		MOVWF	PBXdataBuf+4
		CALL	CalculateParityBit
		MOVLW	01h
		BTFSC	Flag,_Parity
		IORLW	02h
		MOVWF	PBXdataBuf+5

		CALL	SendData2Phone
		CALL	SendDataRS232
		CALL	SendData2PBX

		MOVLW	60h
		MOVWF	PBXdataBuf+0
		CLRW
		MOVWF	PBXdataBuf+1
		MOVWF	PBXdataBuf+2
		MOVWF	PBXdataBuf+3
		MOVWF	PBXdataBuf+4
		CALL	CalculateParityBit
		MOVLW	01h
		BTFSC	Flag,_Parity
		IORLW	02h
		MOVWF	PBXdataBuf+5

		CALL	SendData2Phone
		CALL	SendDataRS232
		CALL	SendData2PBX
		DECFSZ	CycleCounter,f
		GOTO	Test2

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
CalculateParityBit:
		BCF	Flag,_Parity
		MOVF	PBXdataBuf+0,w
		XORWF	PBXdataBuf+1,w
		XORWF	PBXdataBuf+2,w
		XORWF	PBXdataBuf+3,w
		XORWF	PBXdataBuf+4,w
		MOVWF	temp
		SWAPF	temp,w
		XORWF	temp,f

		MOVF	temp,w
		RRF	temp,f
		RRF	temp,f
		XORWF	temp,f

		MOVF	temp,w
		RRF	temp,f
		XORWF	temp,w
		ANDLW	1
		BTFSC	STATUS,Z
		BSF	Flag,_Parity
		RETURN
		
;--------------------------------------------------------------------
AON_Test:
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
		CALL	CheckForDigit1
		BTFSS	Flag,_EQ
		GOTO	ProcessDataRet
; '1' is pressed (receiver is down)				
		BTFSS	Flag,_RedTest
		GOTO	SetRed
; Reset Red
		BCF	Flag,_RedTest
		CALL	RedLEDoff
		GOTO	ProcessData1
SetRed:
		BSF	Flag,_RedTest
		CALL	RedLEDon
ProcessData1:
; pretend as if nothing happened
		MOVLW	04h
		MOVWF	PhoneDataBuf+0
		MOVLW	00h
		MOVWF	PhoneDataBuf+1
		MOVLW	85h
		MOVWF	PhoneDataBuf+2
ProcessDataRet:
		RETURN

;--------------------------------------------------------------------
CheckForDigit1:
		BCF	Flag,_EQ
		MOVLW	04h
		SUBWF	PhoneDataBuf+0,w
		BTFSS	STATUS,Z
		GOTO	CheckForDigit1_NE

		MOVLW	44h
		SUBWF	PhoneDataBuf+1,w
		BTFSS	STATUS,Z
		GOTO	CheckForDigit1_NE

		MOVF	PhoneDataBuf+2,w
		SUBLW	85h
		BTFSS	STATUS,Z
		GOTO	CheckForDigit1_NE
		BSF	Flag,_EQ
CheckForDigit1_NE:
		RETURN

;--------------------------------------------------------------------
GetAllData:
		CALL	GetPhoneData

		CALL	RedLEDon
		CALL	GetPBXdata
		CALL	RedLEDoff

		CALL	GetConfirmationPulseFromPhone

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
		MOVLW	04h
		MOVWF	INDF0

		MOVLW	02h
		MOVWF	BitMask
		MOVLW	.13
		MOVWF	TimeCounter
		MOVLW	.19-1
		MOVWF	BitCounter

; waiting for the first signal from phone
		CALL	WaitForPulseFromPhone
; delay is appx 16 commands = 8mks

;--------------------------------------------------------------------
; Set beginning position right in the middle between pulses
; Total time should be 32*1.5=48mks
; 15*2.5=40mks

;--------------------------------------------------------------------
; Collect Data from PHONE to PBX
Cycle000:
Cycle00:
		NOP				; 0.5mks
		NOP				; 0.5mks
; dec time counter
		DECFSZ	TimeCounter,f		; 0.5mks
		GOTO	Cycle00			; 2.5 mks this cycle
		NOP

; Timeout for current bit expired
		BTFSC	Port_B,_GetLatchB		; check point
; check the trigger
		GOTO	ThisIs1
; Current bit is zero
		NOP
		NOP
		NOP
		NOP

		NOP
		NOP
		MOVF	BitMask,w
		XORLW	0ffh
		ANDWF	INDF0,f		; clear current bit

		MOVLW	.11-.3
		MOVWF	TimeCounter

		BCF	STATUS,C
		RRF	BitMask,f
		BTFSS	STATUS,C	; if 8 bits processed
		GOTO	Next02a
		INCF	FSR,f
		BSF	BitMask,7	; should be 80h
		NOP
		NOP
		GOTO	Next01
ThisIs1:
		BCF	RAMportB,_ResetB	; reset trigger
		MOVF	RAMportB,w
		MOVWF	Port_B
		BSF	RAMportB,_ResetB
		MOVF	RAMportB,w
		MOVWF	Port_B
		MOVLW	.11-.3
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
Next02a:
		NOP
		GOTO	Next01
Next01:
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
		CALL	EnableLatchA
;--------------------------------------------------------------------
; assume that the first bit is always 1
		MOVLW	PBXdataBuf+0
		MOVWF	FSR
		MOVLW	40h
		MOVWF	INDF0

		MOVLW	20h
		MOVWF	BitMask

		MOVLW	.13
		MOVWF	TimeCounter
		MOVLW	.47-1
		MOVWF	BitCounter

;--------------------------------------------------------------------
; waiting for the 'START SIGNAL' to appear
		CALL	WaitForPulseFromPBX
; delay is appx 16 commands = 8mks

;--------------------------------------------------------------------
; Set beginning position right in the middle between pulses
; Total time should be 32*1.5=48mks
; 16*2.5=40mks

;--------------------------------------------------------------------
; Collect Data from PBX to PHONE
nCycle000:
nCycle00:
		NOP				; 0.5mks
		NOP				; 0.5mks
; dec time counter
		DECFSZ	TimeCounter,f		; 0.5mks
		GOTO	nCycle00		; 1.0mks
		NOP

; Timeout for current bit expired
		BTFSC	Port_B,_GetLatchA		; check point
; check the trigger
		GOTO	nThisIs1
; Current bit is zero
		NOP
		NOP
		NOP

		NOP
		NOP
		MOVF	BitMask,w
		XORLW	0ffh
		ANDWF	INDF0,f		; set current bit

		MOVLW	.11-.3
		MOVWF	TimeCounter

		BCF	STATUS,C
		RRF	BitMask,f
		BTFSS	STATUS,C	; if 8 bits processed
		GOTO	nNext02a
		NOP
		INCF	FSR,f
		BSF	BitMask,7	; should be 80h
		NOP
		NOP
		GOTO	nNext01
nNext02a:
		NOP
		GOTO	nNext01
nThisIs1:
		BCF	RAMportB,_ResetA	; reset trigger
		MOVF	RAMportB,w
		MOVWF	Port_B
		BSF	RAMportB,_ResetA
		MOVF	RAMportB,w
		MOVWF	Port_B
		MOVLW	.11-.3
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
		DECFSZ	BitCounter,f
		GOTO	nCycle000	
		GOTO	nFinish
nFinish:
		RETURN

;--------------------------------------------------------------------
SendPhoneData:
; send phone data to PBX
		MOVLW	PhoneDataBuf+0
		MOVWF	FSR
		MOVLW	004h
		MOVWF	BitMask

		MOVLW	.19
		MOVWF	BitCounter

		MOVLW	.13-.3
		MOVWF	TimeCounter
; Send Data
SendCycle0002PBX:
SendCycle002PBX:
		NOP				; 0.4mks
		NOP				; 0.4mks
; dec time counter
		DECFSZ	TimeCounter,f		; 0.4mks
		GOTO	SendCycle002PBX	; 0.8mks - one loop is 2 mks
		NOP
; Timeout for current bit expired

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
		CALL	Delay6mks

		BSF	RAMportA,_Pulse2PBX
		MOVF	RAMportA,w
		MOVWF	Port_A

		MOVLW	.7-.3
		MOVWF	TimeCounter

		BCF	STATUS,C
		RRF	BitMask,f
		BTFSS	STATUS,C	; if 8 bits processed
		GOTO	SendNext02a2PBX
		NOP
		INCF	FSR,f
		BSF	BitMask,7	; should be 80h
		GOTO	SendNext012PBX
SendNext02a2PBX:
		NOP
		NOP
		NOP
		NOP
SendNext012PBX:
		NOP

		NOP
		NOP
		NOP
		NOP
		DECFSZ	BitCounter,f
		GOTO	SendCycle0002PBX
		GOTO	SendFinish2PBX
SendFinish2PBX:
		BSF	RAMportA,_Pulse2PBX
		MOVF	RAMportA,w
		MOVWF	Port_A

		CALL	Delay6mks
		CALL	Delay6mks
		CALL	ResetLatches

		RETURN

;--------------------------------------------------------------------
SendPBXdata:
;--------------------------------------------------------------------
; send PBX data to the phone
		MOVLW	PBXdataBuf+0
		MOVWF	FSR
		MOVLW	40h
		MOVWF	BitMask

		MOVLW	.47
		MOVWF	BitCounter

		MOVLW	.13-.3
		MOVWF	TimeCounter
; Send Data
SendCycle0002Phone:
SendCycle002Phone:
		NOP				; 0.4mks
		NOP				; 0.4mks
; dec time counter
		DECFSZ	TimeCounter,f		; 0.4mks
		GOTO	SendCycle002Phone	; 0.8mks - one loop is 2 mks
		NOP
; Timeout for current bit expired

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
		CALL	Delay6mks

		BSF	RAMportA,_Pulse2Phone
		MOVF	RAMportA,w
		MOVWF	Port_A

		MOVLW	.7-.3
		MOVWF	TimeCounter

		BCF	STATUS,C
		RRF	BitMask,f
		BTFSS	STATUS,C	; if 8 bits processed
		GOTO	SendNext02a2Phone
		NOP
		INCF	FSR,f
		BSF	BitMask,7	; should be 80h
		GOTO	SendNext012Phone
SendNext02a2Phone:
		NOP
		NOP
		NOP
		NOP
SendNext012Phone:
		NOP

		NOP
		NOP
		NOP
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
		CALL	ResetLatches
		RETURN
;--------------------------------------------------------------------
SendData2PBX:
#if DEBUG
		RETURN
#endif
		CALL	WaitForStartFromPBX
; some delay (appx 80 mks?)
		CALL	Delay26mks
		CALL	Delay26mks

		CALL	SendPhoneData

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

		RETURN
;--------------------------------------------------------------------
SendData2Phone:
#if DEBUG
	RETURN
#endif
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
;		CALL	Delay6mks
;		CALL	Delay6mks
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
		CALL	GetConfirmationPulseFromPhone

		RETURN

;--------------------------------------------------------------------
SendData2Test:
; Send 'Start' signal
		BSF	RAMportB,_Pulse2Test
		MOVF	RAMportB,w
		MOVWF	Port_B
		CALL	Delay6mks
		BCF	RAMportB,_Pulse2Test
		MOVF	RAMportB,w
		MOVWF	Port_B
		CALL	Delay6mks
		BSF	RAMportB,_Pulse2Test
		MOVF	RAMportB,w
		MOVWF	Port_B

; skip signal from phone
; 19*32mks=608mks /6.4=95
		MOVLW	.95+.10
		MOVWF	send_temp
SendSkip2Test:
		CALL	Delay6mks
; dec time counter
		DECFSZ	send_temp,f		; 0.4mks
		GOTO	SendSkip2Test			; 0.8mks this cycle is 14mks

;--------------------------------------------------------------------
; send PBX data to the test phone
		MOVLW	PBXdataBuf+0
		MOVWF	FSR
		MOVLW	40h
		MOVWF	BitMask

		MOVLW	.47
		MOVWF	BitCounter

		MOVLW	.13
		MOVWF	TimeCounter
; Send Data
SendCycle0002Test:
SendCycle002Test:
		NOP				; 0.4mks
		NOP				; 0.4mks
; dec time counter
		DECFSZ	TimeCounter,f		; 0.4mks
		GOTO	SendCycle002Test	; 0.8mks - one loop is 2 mks
		NOP
; Timeout for current bit expired

		MOVF	INDF0,w		; get current byte from buffer
		ANDWF	BitMask,w
		BTFSS	STATUS,Z	;SS
		GOTO	SendOne2Test
;Send Zero
		NOP
		BSF	RAMportB,_Pulse2Test
		MOVF	RAMportB,w
		MOVWF	Port_B
		GOTO	SendNext2Test
SendOne2Test:
		BCF	RAMportB,_Pulse2Test
		MOVF	RAMportB,w
		MOVWF	Port_B
		GOTO	SendNext2Test

SendNext2Test:
		CALL	Delay6mks

		BSF	RAMportB,_Pulse2Test
		MOVF	RAMportB,w
		MOVWF	Port_B

		MOVLW	.7
		MOVWF	TimeCounter

		BCF	STATUS,C
		RRF	BitMask,f
		BTFSS	STATUS,C	; if 8 bits processed
		GOTO	SendNext02a2Test
		NOP
		INCF	FSR,f
		BSF	BitMask,7	; should be 80h
		GOTO	SendNext012Test
SendNext02a2Test:
		NOP
		NOP
		NOP
		NOP
SendNext012Test:
		NOP
		DECFSZ	BitCounter,f
		GOTO	SendCycle0002Test
		GOTO	SendFinish2Test
SendFinish2Test:
		BSF	RAMportB,_Pulse2Test
		MOVF	RAMportB,w
		MOVWF	Port_B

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
ButtonCheck:
		MOVLW	0
		BTFSS	Port_B,_GetButton
		GOTO	ButtonCheck1
		MOVLW	1
ButtonCheck1:
		IORLW	0
		RETURN

;--------------------------------------------------------------------
WaitForStartFromPBX:
#if DEBUG
		RETURN
#endif
		CALL	ResetLatches
;		CALL	EnableLatchA
;		CALL	EnableLatchB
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
		CALL	ResetLatches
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
		CALL	ResetLatches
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
;		CALL	ResetLatches
;		BTFSC	Port_B,_GetLatchB
;		GOTO	WaitForPulseFromPhone2
		CALL	ResetLatches
	GOTO	$+1
	GOTO	$+1
	GOTO	$+1
	GOTO	$+1
;	GOTO	$+1
;	GOTO	$+1
;	GOTO	$+1
		RETURN

;--------------------------------------------------------------------
ErrorCheck:
		CALL	RedLEDoff
		BTFSS	Flag,_Confirmation
		CALL	RedLEDon

		BCF	Flag,_Error
		BTFSS	Flag,_Confirmation
		BSF	Flag,_Error
		RETURN

;--------------------------------------------------------------------
SendDataRS232:
#if DEBUG
		RETURN
#endif
		CALL	GreenLEDon

		CLRF	CharCounter
;		MOVLW	'#'
;		CALL	RS232_PutChar1
		MOVLW	PhoneDataBuf+0	;2
		MOVWF	FSR
;		CLRF	BitCounter		
		MOVLW	.3
		MOVWF	ByteCounter
SendPhoneDataCycle:
		MOVF	INDF0,w
;		CALL	RS232_DisplayBits
		CALL	DisplayHexValue
		INCF	FSR,f
		DECFSZ	ByteCounter,f
		GOTO	SendPhoneDataCycle

		MOVLW	' '
		CALL	RS232_PutChar1

		MOVLW	PBXdataBuf+0
		MOVWF	FSR
		MOVLW	.6
		MOVWF	ByteCounter
SendPBXdataCycle:
		MOVF	INDF0,w
;		CALL	RS232_DisplayBits
		CALL	DisplayHexValue
		INCF	FSR,f
		DECFSZ	ByteCounter,f
		GOTO	SendPBXdataCycle

		BTFSS	Flag,_Error
		GOTO	SendDataCycle1
		GOTO	SendDataCycle1
		MOVLW	' '
		CALL	RS232_PutChar1
		MOVLW	'E'
		CALL	RS232_PutChar1
SendDataCycle1:
		MOVLW	0dh
		CALL	RS232_PutChar1
		MOVLW	0Ah
		CALL	RS232_PutChar1

		CALL	GreenLEDoff
		RETURN

;--------------------------------------------------------------------
RS232_DisplayBits:
		MOVWF	temp

		MOVLW	'0'
		BTFSC	temp,7
		MOVLW	'1'
		CALL	RS232_PutChar1

		MOVLW	'0'
		BTFSC	temp,6
		MOVLW	'1'
		CALL	RS232_PutChar1

		MOVLW	'0'
		BTFSC	temp,5
		MOVLW	'1'
		CALL	RS232_PutChar1

		MOVLW	'0'
		BTFSC	temp,4
		MOVLW	'1'
		CALL	RS232_PutChar1

		MOVLW	'0'
		BTFSC	temp,3
		MOVLW	'1'
		CALL	RS232_PutChar1

		MOVLW	'0'
		BTFSC	temp,2
		MOVLW	'1'
		CALL	RS232_PutChar1

		MOVLW	'0'
		BTFSC	temp,1
		MOVLW	'1'
		CALL	RS232_PutChar1

		MOVLW	'0'
		BTFSC	temp,0
		MOVLW	'1'
		CALL	RS232_PutChar1

		MOVF	temp,w
		RETURN
		
;------------------ Display Hexadecimal Value (Byte) -------------------
DisplayHexValue:
		MOVWF	ByteCode
		SWAPF	ByteCode,w
		ANDLW	0Fh
		SUBLW	.10-1
		BTFSC	STATUS,C
		GOTO	Number
;Letter (A..F)
		XORLW	0FFh
		ADDLW	'A'
		CALL	RS232_PutChar1
		GOTO	LowerBits
Number:
		ADDLW	0F6h	; =-10
		XORLW	0FFh
		ADDLW	'0'
		CALL	RS232_PutChar1
LowerBits:
		MOVF	ByteCode,w
		ANDLW	0Fh
		SUBLW	.10-1
		BTFSC	STATUS,C
		GOTO	NumberL
;Letter (A..F)
		XORLW	0FFh
		ADDLW	'A'
		CALL	RS232_PutChar1
		GOTO	LowerBitsL
NumberL:
		ADDLW	0F6h	; =-10
		XORLW	0FFh
		ADDLW	'0'
		CALL	RS232_PutChar1
LowerBitsL:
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
		MOVWF	RAMportAtemp
		MOVF	RAMportA,w
		MOVWF	Port_A
		MOVF	RAMportAtemp,w
		RETURN

;--------------------------------------------------------------------
;------- Update PortB based on memory mirror cell ------------
UpdatePortB:
		MOVWF	RAMportBtemp
		MOVF	RAMportB,w
		MOVWF	Port_B
		MOVF	RAMportBtemp,w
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
		BCF	STATUS,RP0
		CLRF	Port_A		; turn off everything
		CLRF	Port_B		;
		RETURN

;--------------------------------------------------------------------
Delay6mks:
		NOP			; 0.5
		NOP			; 0.5
		NOP			; 0.5
		NOP			; 0.5

		NOP			; 0.5
		NOP			; 0.5
		NOP			; 0.5
		NOP			; 0.5

		RETURN			; 1.0 + 1.0

;--------------------------------------------------------------------
Delay50ms:
		MOVLW	.98
		MOVWF	dly_temp
Dl_1:
		CALL	Delay26mks
		CALL	Delay26mks
		CALL	Delay26mks
		CALL	Delay26mks
		CALL	Delay26mks
		CALL	Delay26mks
		CALL	Delay26mks
		CALL	Delay26mks
		CALL	Delay26mks
		CALL	Delay26mks
		CALL	Delay26mks
		CALL	Delay26mks
		CALL	Delay26mks
		CALL	Delay26mks
		CALL	Delay26mks
		CALL	Delay26mks
		CALL	Delay26mks
		CALL	Delay26mks
		CALL	Delay26mks

		DECFSZ	dly_temp,f
		GOTO	Dl_1
		RETURN

;--------------------------------------------------------------------
Delay26mks:		; 25.6=32-6.4
		MOVLW	.5	; /5  = 25mks
		MOVWF	TimeCounter26
Delay26mksA:
		NOP				; 0.5mks
		NOP				; 0.5mks
		NOP				; 0.5mks
		NOP				; 0.5mks
		NOP				; 0.5mks

		NOP				; 0.5mks
		NOP				; 0.5mks
		DECFSZ	TimeCounter26,f		; 0.5mks
		GOTO	Delay26mksA		; 1.0mks = 5.0 mks for one loop
		NOP

		RETURN	; 25+1.0=26 mks

;-----------------------------------------------------------------------------
; Serial data format:
;  01234567
; 0xxxxxxxx1
; 0-Start bit (log 0=+12V)
; 1-Stop bit (log 1=-12V)

;----------------------------- Serial port routines --------------------------
;- Derived from AN555 
;	TITLE           "RS232 Communications : Half Duplex : PIC16C8x"
;	SUBTITLE        "Software Implementation : Interrupt Driven"
;  Description :
;               Half Duplex RS-232 Mode Is implemented in Software.
;               Both Reception & Transmission are Interrupt driven
;               Only 1 peripheral (RTCC) used for both transmission & reception
;               RTCC is used for both timing generation (for bit transmission & bit polling)
;               and Start Bit Detection in reception mode.
;               This is explained in more detail in the Interrupt Subroutine.
;               Programmable Baud Rate (speed depnding on Input Clock Freq.), programmable
;               #of bits, Parity enable/disable, odd/even parity is implemented.
;                       Parity & Framing errors are detected on Reception
;
;                               RS-232 Parameters
;
;The RS-232 Parameters are defined as shown below:
;
;               _ClkIn          :       Input Clock Frequency of the processor
;                                       (NOTE : RC Clock Mode Is Not Suggested due to wide variations)
;               _BaudRate       :       Desired Baud Rate. Any valid value can be used.
;                                       The highest Baud Rate achievable depends on Input Clock Freq.
;                                       300 to 4800 Baud was tested using 4 Mhz Input Clock
;                                       300 to 19200 Baud was tested using 10 Mhz Input Clock
;                                       Higher rates can be obtained using higher Input Clock Frequencies.
;                                       Once the _BaudRate & _ClkIn are specified the program
;                                       automatically selectes all the appropiate timings
;               _DataBits       :       Can specify 1 to 8 Bits.
;               _StopBits       :       Limited to 1 Stop Bit. Must set it to 1.
;               _PARITY_ENABLE  :       Parity Enable Flag. Set it to TRUE or FALSE. If PARITY
;                                       is used, then set it to TRUE, else FALSE. See "_ODD_PARITY" flag
;                                       description below
;               _ODD_PARITY     :       Set it to TRUE or FALSE. If TRUE, then ODD PARITY is used, else
;                                       EVEN Parity Scheme is used.
;                                       This Flag is ignored if _PARITY_ENABLE is set to FALSE.
;                
;
;  Usage :
;               An example is given in the main program on how to Receive & Transmit Data
;               In the example, the processor waits until a command is received. The command is interpreted
;               as the A/D Channel Number of PIC16C71. Upon reception of a command, the desired A/D channel
;               is selected and after A/D conversion, the 8 Bit A/D data is transmitted back to the Host.
;
;                       The RS-232 Control/Status Reg's bits are explained below :
;
;       "SerialStatus"          : RS-232 Status/Control Register
;
;       Bit 0   :       _txmtProgress   (1 if transmission in progress, 0 if transmission is complete)
;                                       After a byte is transmitted by calling "PutChar" function, the
;                                       user's code can poll this bit to check if transmission is complete.
;                                       This bit is reset after the STOP bit has been transmitted
;       Bit 1   :       _txmtEnable     Set this bit to 1 on initialization to enable transmission.
;                                       This bit can be used to Abort a transmission while the transmitter
;                                       is in progress (i.e when _txmtProgress = 1)
;       Bit 2   :       _rcvProgress    Indicates that the receiver is in middle of reception.It is reset when
;                                       a byte is received.
;       Bit 3   :       _rcvOver        This bit indicates the completion of Reception of a Byte. The user's
;                                       code can poll this bit after calling "GetChar" function. Once "GetChar"
;                                       function is called, this bit is 1 and is set to 0 after reception of
;                                       a complete byte (parity bit if enabled & stop bit)
;       Bit 4   :       _ParityErr      A 1 indicates Parity Error on Reception (for both even & odd parity) 
;       Bit 5   :       _FrameErr       A 1 indicates Framing Error On Reception
;
;       Bit 6   :       _unused_        Unimplemented Bit
;
;       Bit 7   :       _parityBit      The 9 th bit of transmission or reception (status of PARITY bit
;                                       if parity is enabled)
;
;       To Transmit A Byte Of Data :
;                       1) Make sure _txmtProgress & _rcvOver bits are cleared
;                       2) Load TxReg with data to be transmitted
;                       3) CALL  PutChar function                   
;
;       To Receive A Byte Of Data :
;                       1) Make sure _txmtProgress & _rcvOver bits are cleared
;                       2) CALL GetChar function
;                       3) The received Byte is in TxReg after _rcvOver bit is cleared
;
;
;
;       Program:          RS232.ASM 
;       Revision Date:   
;	                  May 17,1994 Scott Fink    (Rev 2)
;	                        	Corrected 7 bit and parity operation, corrected stop bit generation, corrected
;                       		receive prescaler settings.  Protected against inadvertant WDT reset.
;                         1-16-97      Compatibility with MPASMWIN 1.40

;			July-26-1998	Deleted RTS/CTS functionality

;*********************************************************************************************************
;                               Setup RS-232 Parameters
;*********************************************************************************************************

_ClkIn          equ     .8000000         ; Input Clock Frequency is 4 Mhz
_BaudRate       set     .4800            ; Baud Rate (bits per second) is
; .2400 is maximum for .3580000Hz resonator

_DataBits       set     .8               ; 8 bit data, can be 1 to 8
_StopBits       set     .1               ; 1 Stop Bit, 2 Stop Bits is not implemented

#define _PARITY_ENABLE  FALSE           ; NO Parity
#define _ODD_PARITY     FALSE           ; EVEN Parity, if Parity enabled

;*****************************************************************************************
;				RS-232 Header File
;   PIC16C6X/7X/8X
;*****************************************************************************************

_ClkOut		equ	(_ClkIn >> 2)		; Instruction Cycle Freq = CLKIN/4 
;

_CyclesPerBit	set	(_ClkOut/_BaudRate)
_tempCompute	set	(_CyclesPerBit >> 8)
;
;*****************************************************************************************
;		Auto Generation Of Prescaler & Rtcc Values
;   Computed during Assembly Time
;*****************************************************************************************

;  At first set Default values for RtccPrescale & RtccPreLoad
;
RtccPrescale	set	0
RtccPreLoad	set	_CyclesPerBit
UsePrescale	set	FALSE

 if (_tempCompute >= 1)
RtccPrescale	set	0
RtccPreLoad	set	(_CyclesPerBit >> 1)

UsePrescale	set	TRUE
 endif

 if (_tempCompute >= .2)
RtccPrescale	set	1
RtccPreLoad	set	(_CyclesPerBit >> 2)
 endif

 if (_tempCompute >= .4)
RtccPrescale	set	2
RtccPreLoad	set	(_CyclesPerBit >> 3)
 endif

 if (_tempCompute >= .8)
RtccPrescale	set	3
RtccPreLoad	set	(_CyclesPerBit >> 4)
 endif


 if (_tempCompute >= .16)
RtccPrescale	set	4
RtccPreLoad	set	(_CyclesPerBit >> 5)
 endif


 if (_tempCompute >= .32)
RtccPrescale	set	5
RtccPreLoad	set	(_CyclesPerBit >> 6)
 endif

 
 if (_tempCompute >= .64)
RtccPrescale	set	6
RtccPreLoad	set	(_CyclesPerBit >> 7)
 endif


 if   (_tempCompute >= .128)
RtccPrescale	set	7
RtccPreLoad	set	(_CyclesPerBit >> 8)
 endif

;
     if( (RtccPrescale == 0) && (RtccPreLoad < .60))
		messg	"Warning : Baud Rate May Be Too High For This Input Clock"
     endif
;
; Compute RTCC & Presclaer Values For 1.5 Times the Baud Rate for Start Bit Detection
;

_SBitCycles	set	(_ClkOut/_BaudRate) + ((_ClkOut/2)/_BaudRate)
_tempCompute	set	(_SBitCycles >> 8)

_BIT1_INIT	set	08
SBitPrescale	set	0
SBitRtccLoad	set	_SBitCycles


 if (_tempCompute >= 1)
SBitPrescale	set	0
SBitRtccLoad	set	(_SBitCycles >> 1)
_BIT1_INIT	set	0
 endif

 if (_tempCompute >= 2)
SBitPrescale	set	1
SBitRtccLoad	set	(_SBitCycles >> 2)
 endif

 if (_tempCompute >= 4)
SBitPrescale	set	2
SBitRtccLoad	set	(_SBitCycles >> 3)
 endif

 if (_tempCompute >= 8)
SBitPrescale	set	3
SBitRtccLoad	set	(_SBitCycles >> 4)
 endif


 if (_tempCompute >= .16)
SBitPrescale	set	4
SBitRtccLoad	set	(_SBitCycles >> 5)
 endif


 if (_tempCompute >= .32)
SBitPrescale	set	5
SBitRtccLoad	set	(_SBitCycles >> 6)
 endif


 if (_tempCompute >= .64)
SBitPrescale	set	6
SBitRtccLoad	set	(_SBitCycles >> 7)
 endif


 if   (_tempCompute >= .128)
SBitPrescale	set	7
SBitRtccLoad	set	(_SBitCycles >> 8)
 endif

    

;
;*****************************************************************************************
;
#define	_Cycle_Offset1	.24			;account for interrupt latency, call time

LOAD_RTCC	MACRO	Mode, K, Prescale

    if(UsePrescale == 0 && Mode == 0)
	movlw	-K + _Cycle_Offset1
    else
	movlw	-K + (_Cycle_Offset1 >> (Prescale+1))  ; Re Load RTCC init value + INT Latency Offset
    endif
	movwf	TMR0		; Note that Prescaler is cleared when RTCC is written

		ENDM
;*****************************************************************************************

;***************************************************************************************************

_OPTION_SBIT	set	0x38		; Increment on Ext Clock (falling edge), for START Bit Detect

  if UsePrescale
_OPTION_INIT	set	0x00		; Prescaler is used depending on Input Clock & Baud Rate
  else
_OPTION_INIT	set	0x0F
  endif

;*********************************************************************************************************
;                               RS-232 Routines
;;*********************************************************************************************************
;                               Interrupt Service Routine
;
; Only RTCC Inturrupt Is used. RTCC Inturrupt is used as timing for Serial Port Receive & Transmit
; Since RS-232 is implemented only as a Half Duplex System, The RTCC is shared by both Receive &
; Transmit Modules.
;       Transmission :
;                       RTCC is setup for Internal Clock increments and interrupt is generated when
;                       RTCC overflows. Prescaler is assigned, depending on The INPUT CLOCK & the
;                       desired BAUD RATE.
;       Reception :
;                       When put in receive mode, RTCC is setup for external clock mode (FALLING EDGE)
;                       and preloaded with 0xFF. When a Falling Edge is detected on RTCC Pin, RTCC 
;                       rolls over and an Interrupt is generated (thus Start Bit Detect). Once the start
;                       bit is detected, RTCC is changed to INTERNAL CLOCK mode and RTCC is preloaded
;                       with a certain value for regular timing interrupts to Poll RTCC Pin (i.e RX pin). 
;
;*********************************************************************************************************

Interrupt:
	btfss   INTCON,RTI_Flag
	retfie                          ; other interrupt, simply return & enable GIE
;
; Save Status On INT : WREG & STATUS Regs
;
	movwf   SaveWReg
	swapf   STATUS,W               ; affects no STATUS bits : Only way OUT to save STATUS Reg ?????
	movwf   SaveStatus
;
	btfsc   _txmtProgress
	goto    _TxmtNextBit            ; Txmt Next Bit
#if FALSE
	btfsc   _rcvProgress
	goto    _RcvNextBit             ; Receive Next Bit
	goto    _SBitDetected           ; Must be start Bit     
#endif
;
RestoreIntStatus:
	swapf   SaveStatus,W
	movwf   STATUS                 ; restore STATUS Reg
	swapf   SaveWReg, F             ; save WREG
	swapf   SaveWReg,W              ; restore WREG
	bcf     INTCON,RTI_Flag
	retfie
;
;*********************************************************************************************************
;  
;  
;
; Configure TX Pin as output, make sure TX Pin Comes up in high state on Reset
; Configure, RX_Pin (RTCC pin) as Input, which is used to poll data on reception
;
;  Program Memory :     9 locations
;  Cycles         :     10
;*********************************************************************************************************
						
InitSerialPort:
	clrf    SerialStatus
	return
;
;*********************************************************************************************************

;*********************************************************************************************************
;				PutChar Function
;
;	Function to transmit A Byte Of Data
;	Before calling this routine, load the Byte to be transmitted into TxReg
;	Make sure _txmtProgress & _rcvOver bits (in Status Reg) are cleared before
;	calling this routine
;
;  Program Memory :	6 locations (10 locations if PARITY is Used)
;  Cycles	  :	8 (13 if PARITY is Used)
;
;*********************************************************************************************************
RS232_PutChar:
	bsf	_txmtEnable			; enable transmission
	bsf	_txmtProgress

	movlw	_DataBits+1
	movwf	BitCount
	movlw	1
	movwf	ExtraBitCount	

	decf	BitCount,f

	call	_TxmtStartBit
	bsf	INTCON,RTI_En				; Enable RTCC Overflow INT
	retfie					; return with _GIE Bit Set

RS232_PutChar1:
	MOVWF	temp12
	movwf   TxReg
	call    RS232_PutChar
	btfsc   _txmtProgress
	goto    $-1                     ; Loop Until Transmission Over, User Can Perform Other Jobs

		INCF	CharCounter,f
		MOVF	CharCounter,w
		SUBLW	.19
		BTFSS	STATUS,Z
		GOTO	RS_2
		MOVLW	' '		;
		call    RS232_PutChar
		btfsc   _txmtProgress
		goto    $-1                     ; Loop Until Transmission Over, User Can Perform Other Jobs
		GOTO	RS_E
RS_2:
		MOVF	CharCounter,w
		SUBLW	.19+.47
		BTFSS	STATUS,Z
		GOTO	RS_3
		MOVLW	' '		;
		call    RS232_PutChar
		btfsc   _txmtProgress
		goto    $-1                     ; Loop Until Transmission Over, User Can Perform Other Jobs
		GOTO	RS_E
RS_3:
;		MOVF	CharCounter,w
;		SUBLW	.19+.47
;		BTFSS	STATUS,Z
;		GOTO	RS_E
;		MOVLW	' '		;
;		call    RS232_PutChar
;		btfsc   _txmtProgress
;		goto    $-1                     ; Loop Until Transmission Over, User Can Perform Other Jobs
;		GOTO	RS_E
RS_E:
	MOVF	temp12,w
	RETURN
;
;*********************************************************************************************************
;			Internal Subroutine
; entered from Interrupt Service Routine when Start Bit Is detected.
;
;  Program Memory :   30 locations  (38 locations if PARITY is used)
;  Cycles	  :   15 Worst Case
;
;*********************************************************************************************************

_TxmtNextBit:
	bcf	STATUS,RP0
	LOAD_RTCC  0,RtccPreLoad, RtccPrescale	; Macro to reload RTCC

	movf	BitCount, F			;done with data xmission?
	btfsc	STATUS,Z
	goto	_ParityOrStop			;yes, do parity or stop bit

	decf	BitCount, F
	goto	_NextTxmtBit			;no, send another

_ParityOrStop:
	movf	ExtraBitCount,f			;check if sending stop bit
	btfsc	STATUS,Z
	goto	DoneTxmt
	decf 	ExtraBitCount,f

_StopBit:
	bsf	RAMportB,_TX				; STOP Bit is High
	CALL	UpdatePortB
	goto	RestoreIntStatus
;	goto	DoneTxmt

_NextTxmtBit:
	bsf	STATUS,C
	rrf	TxReg, F
	btfss	STATUS,C
        bcf	RAMportB,_TX
	CALL	UpdatePortB
	btfsc	STATUS,C
	bsf	RAMportB,_TX
	CALL	UpdatePortB

	btfss	_txmtEnable
	bsf	INTCON,RTI_En				; disable further interrupts, Transmission Aborted

	goto	RestoreIntStatus

DoneTxmt
	bsf	RAMportB,_TX				;STOP Bit is High
	CALL	UpdatePortB
	bcf	INTCON,RTI_En				;disable further interrupts
	bcf	_txmtProgress			;indicates end of xmission
	goto	RestoreIntStatus
;
;*********************************************************************************************************
;			Internal Subroutine
; entered from Interrupt Service Routine when Start Bit Is detected.
;
;  Program Memory :	9 locations
;  Cycles	  :	10
;
;*********************************************************************************************************
_TxmtStartBit:
	bcf	STATUS,RP0
	clrf	TMR0
	clrwdt
	bsf	STATUS,RP0
	movlw	07h
	movwf	OPTIONREG
	bcf	STATUS,RP0
	clrf	TMR0
	bsf	STATUS,RP0
	movlw	0Fh
	movwf	OPTIONREG
	clrwdt
	movlw	(_OPTION_INIT | RtccPrescale)
	movwf	OPTIONREG				; Set Option Reg Located In Page 1
	bcf	STATUS,RP0				; make sure to select Page 0
	bcf	RAMportB,_TX				; Send Start Bit
	CALL	UpdatePortB
	movlw	-RtccPreLoad			; Prepare for Timing Interrupt
	movwf	TMR0
	bcf	INTCON,RTI_Flag
	return

#if FALSE
;*****************************************************************************************
;			GetChar Function
;  Receives a Byte Of Data
;		When reception is complete, _rcvOver Bit is cleared
;		The received data is in RxReg
;
;  Program Memory :	15 locations (17 locations if PARITY is used)
;  Cycles	  :	16 (18 if PARITY is USED)
;
;*****************************************************************************************
GetChar:
	bcf	STATUS,RP0
	bsf	_rcvOver		; Enable Reception, this bit gets reset on Byte Rcv Complete

	movlw	_DataBits+1
	movwf	BitCount
	movlw	1
	movwf	ExtraBitCount	

        clrf	RxReg
	bcf	_FrameErr
        bcf	_ParityErr	     ; Init Parity & Framing Errors
	clrf	TMR0
	clrwdt
	bsf	STATUS,RP0
	movlw	07h
	movwf	OPTIONREG
	bcf	STATUS,RP0
	clrf	TMR0
	bsf	STATUS,RP0
	movlw	0Fh
	movwf	OPTIONREG
	clrwdt
        movlw	_OPTION_SBIT	     ; Inc On Ext Clk Falling Edge
	movwf	OPTIONREG		     ; Set Option Reg Located In Page 1
	bcf	STATUS,RP0		     ; make sure to select Page 0
	movlw	0xFF
	movwf	TMR0		     ; A Start Bit will roll over RTCC & Gen INT
	bcf	INTCON,RTI_Flag
	bsf	INTCON,RTI_En		     ; Enable RTCC Interrupt
	retfie			     ; Enable Global Interrupt

;*****************************************************************************************
;			Internal Subroutine
; entered from Interrupt Service Routine when Start Bit Is detected.
;
;  Program Memory :	14 locations
;  Cycles	  :	12 (worst case)
;
;*****************************************************************************************
_SBitDetected:
	bcf	STATUS,RP0
	btfsc	RX_Pin				; Make sure Start Bit Interrupt is not a Glitch
	goto	_FalseStartBit			; False Start Bit	
	bsf	_rcvProgress
	clrf	TMR0
	clrwdt
	bsf	STATUS,RP0
	movlw	07h
	movwf	OPTIONREG
	bcf	STATUS,RP0
	clrf	TMR0
	bsf	STATUS,RP0
	movlw	0Fh
	movwf	OPTIONREG
	clrwdt
	movlw	(_BIT1_INIT | SBitPrescale)	; Switch Back to INT Clock
	movwf	OPTIONREG				; Set Option Reg Located In Page 1
	bcf	STATUS,RP0				; make sure to select Page 0
	LOAD_RTCC  1,(SBitRtccLoad), SBitPrescale
	goto	RestoreIntStatus

_FalseStartBit:
	movlw	0xFF
        movwf	TMR0				; reload RTCC with 0xFF for start bit detection
	goto	RestoreIntStatus

;*****************************************************************************************
;			Internal Subroutine
; entered from Interrupt Service Routine when Start Bit Is detected.
;
;  Program Memory :	28 locations ( 43 locations with PARITY enabled)
;  Cycles	  :     24 Worst Case 
;
;*****************************************************************************************
_RcvNextBit:
	clrwdt
	bsf	STATUS,RP0
	movlw	07h
	movwf	OPTIONREG
	bcf	STATUS,RP0
	clrf	TMR0
	clrwdt
	bsf	STATUS,RP0
	movlw	07h
	movwf	OPTIONREG
	bcf	STATUS,RP0
	clrf	TMR0
	bsf	STATUS,RP0
	movlw	0Fh
	movwf	OPTIONREG
	clrwdt
	movlw	(_OPTION_INIT | RtccPrescale)	; Switch Back to INT Clock
	movwf	OPTIONREG				; Set Option Reg Located In Page 1

	bcf	STATUS,RP0
	movf	Port_A,W	; read RX pin immediately into WREG
	movwf	RxTemp
	LOAD_RTCC  0,RtccPreLoad, RtccPrescale	; Macro to reload RTCC
	movf	Port_A,W
	xorwf	RxTemp,W
	andlw	RX_MASK		; mask for only RX PIN (RA4)
	btfsc	STATUS,Z
	goto	_PinSampled	; both samples are same state
_SampleAgain:
	movf	Port_A,W
	movwf	RxTemp		; 2 out of 3 majority sampling done
_PinSampled:
	movf	BitCount,f
	btfsc	STATUS,Z
	goto	_RcvP_Or_S

	decfsz	BitCount, F
	goto	_NextRcvBit

_RcvP_Or_S:
_RcvStopBit:
	btfss	RX
	bsf	_FrameErr		; may be framing Error or Glitch        
	bcf	INTCON,RTI_En			; disable further interrupts
	bcf	_rcvProgress
	bcf	_rcvOver		; Byte Received, Can RCV/TXMT an other Byte

	goto	RestoreIntStatus

_NextRcvBit:
	bcf	STATUS,C
	btfsc	RX			; prepare bit for shift
	bsf	STATUS,C	
	rrf	RxReg, F		; shift in received data	
	goto	RestoreIntStatus

#endif
		END

