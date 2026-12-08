;Date: 20-June-1998 Rev. C
;------------------- Project 'Vote Terminal with LCD and keyboard ' --------------------
; F=3.58MHz
; LED=SC1602A-AH (Russian characters support) 2 lines*16 symbols
; Screen addresses:	.00 - .39 - first line (visible only 16 symbols from left to right)
;			.40 - .79 - second (lower) line

	TITLE	"Project 'Vote Terminal'"
	LIST P=16F84

	INCLUDE	"PicReg.equ"
	INCLUDE	"Ram.asm"
	INCLUDE	"Pins.asm"
	INCLUDE "Const.asm"

	ORG	0000h
	GOTO	Start
;--------- Debug -------------------
;Test:

;--------------------- Main program ---------------------------------
Start:
	CALL	PowerOnInit
	CALL	SelfTest
	CALL	Beep

	CALL	LCDinit

	CALL	InKey
	SUBLW	_Enter
	BTFSC	STATUS,Z
	CALL	TestMenu

Begin:
	CALL	DisplayOn
	CALL	GreenLEDtoggle

	CALL	DisplayGreetings
	CALL	Delay1s
	MOVLW	'O'
	CALL	PutWinChar2LCD
	CALL	GreenLEDoff
	CALL	Delay1s
	MOVLW	'k'
	CALL	PutWinChar2LCD
	CALL	GreenLEDon
	CALL	Delay1s
BB1:
	CALL	ReadKey
	CALL	Beep
	CALL	CursorAtHome
	MOVWF	KeyCode
	SWAPF	KeyCode,w
	ANDLW	0Fh
	ADDLW	'0'
	CALL	PutWinChar2LCD
	MOVF	KeyCode,w
	ANDLW	0Fh
	ADDLW	'0'
	CALL	PutWinChar2LCD

	GOTO	BB1

;--------------- Hardware Self-test procedure -------------------
SelfTest:
		CALL	RedLEDoff
		CALL	GreenLEDon
		CALL	Delay100ms
		CALL	RedLEDon
		CALL	GreenLEDoff
		CALL	Delay100ms
		CALL	RedLEDon
		CALL	GreenLEDon
		CALL	Delay100ms
		CALL	RedLEDoff
		CALL	GreenLEDoff

		CALL	LCDinit
		CALL	DisplayOn
		CALL	DisplaySelfTestMessage
		CALL	Delay1s
		CALL	ClearDisplay
		RETURN

;------------------ Test menu --------------------------------
TestMenu:
		CALL	GreenLEDon
		CALL	DisplayOn
		CALL	DisplayTestMenuMessage
		BSF	Flag,_RedLEDmode	; set Red LED mode to show LCD busy state

TM0:
		MOVLW	_LEDflashCountValue
		MOVWF	LEDflashCount
TM1:
		MOVLW	.40
		CALL	SetDDRAMaddr	; set the cursor to the lower line

		CALL	InKey
		CALL	DisplayHexValue
		CALL	Delay100ms
		DECFSZ	LEDflashCount,f
		GOTO	TM1
		CALL	GreenLEDtoggle
		GOTO	TM0

;		RETURN

;------------------ Display Hexadecimal Value (Byte) -------------------
DisplayHexValue:
		MOVWF	KeyCode
		SWAPF	KeyCode,w
		ANDLW	0Fh
		SUBLW	.10-1
		BTFSC	STATUS,C
		GOTO	Number
;Letter (A..F)
		XORLW	0FFh
		ADDLW	'A'
		CALL	PutWinChar2LCD
		GOTO	LowerBits
Number:
		ADDLW	0F6h	; =-10
		XORLW	0FFh
		ADDLW	'0'
		CALL	PutWinChar2LCD
LowerBits:
		MOVF	KeyCode,w
		ANDLW	0Fh
		SUBLW	.10-1
		BTFSC	STATUS,C
		GOTO	NumberL
;Letter (A..F)
		XORLW	0FFh
		ADDLW	'A'
		CALL	PutWinChar2LCD
		GOTO	LowerBitsL
NumberL:
		ADDLW	0F6h	; =-10
		XORLW	0FFh
		ADDLW	'0'
		CALL	PutWinChar2LCD
LowerBitsL:
		RETURN


;----------------- Initialization on power-on -------------------
PowerOnInit:
;Set Bank 0 (00h-7fh)
		BCF	STATUS,RP1
		BCF	STATUS,RP0

;Set Bank 1 (80h -ffh)
		BSF	STATUS,RP0
		MOVLW	_Init_A
		MOVWF	TRISA		;Set data direction for Port_A
		MOVLW	_Init_B0
		MOVWF	TRISB		;Set data direction for Port_B
		BCF	STATUS,RP0
		CLRF	DDRAMaddr
		CLRF	RAMportA
		CLRF	RAMportB
		CALL	UpdatePortA
		CALL	UpdatePortB
		BCF	Flag,_RedLEDmode	; set if red LED is used for LCD busy check
		RETURN

;--------------------------------------------------------------------		
RedLEDon:
		BSF	RAMportB,_RedLEDon	; light red LED on
		CALL	UpdatePortB
		RETURN

;----------------------------------------------------------------------
RedLEDoff:
		BCF	RAMportB,_RedLEDon	; light red LED off
		CALL	UpdatePortB
		RETURN

;--------------------------------------------------------------------		
GreenLEDon:
		BSF	RAMportB,_GreenLEDon	; green LED on
		CALL	UpdatePortB
		RETURN

;----------------------------------------------------------------------
GreenLEDoff:
		BCF	RAMportB,_GreenLEDon	; green LED off
		CALL	UpdatePortB
		RETURN

;----------------------------------------------------------------------
GreenLEDtoggle:
		BTFSS	RAMportB,_GreenLEDon
		GOTO	GreenLEDset
		CALL	GreenLEDoff
		GOTO	GLT1
GreenLEDset:
		CALL	GreenLEDon
GLT1:
		RETURN

;--------- Check if LCD is busy ----------------
; out: PortBstatus
; modifies: WREG
LCDbusyCheck:
		MOVF	RAMportA,w
		MOVWF	KeepPortAstatus

		CALL	ResetRS
		CALL	SetRW
;Reprogram portB for reading
		BSF	STATUS,RP0
		MOVLW	_Init_B1
		MOVWF	TRISB		;Set data direction for Port_B
		BCF	STATUS,RP0
		CALL	SetE
		MOVF	Port_B,w	; Get bits 7..4
		CALL	ResetE
		MOVF	RAMportTemp,w
		ANDLW	B'11110000'
		MOVWF	PortBstatus
		SWAPF	PortBstatus,f
		CALL	SetE
		MOVF	Port_B,w	; Get bits 3..0
		CALL	ResetE
		ANDLW	B'11110000'
		IORWF	PortBstatus,F
		SWAPF	PortBstatus,f
;Reprogram portB for writing
		BSF	STATUS,RP0
		MOVLW	_Init_B0
		MOVWF	TRISB		;Set data direction for Port_B
		BCF	STATUS,RP0
		CALL	UpdatePortB
		CALL	ResetRS
		CALL	ResetRW
		MOVF	KeepPortAstatus,w
		MOVWF	RAMportA
		CALL	UpdatePortA
		RETURN

;------------------ LCD Initialization ----------------------------
LCDinit:
		CALL	Delay5ms
		CALL	Delay5ms
		CALL	Delay5ms
		CALL	Delay5ms

		CALL	ResetRS
		CALL	ResetRW

		MOVLW	B'00000011'
		CALL	PutData2LCD

		CALL	Delay5ms

		MOVLW	B'00000011'
		CALL	PutData2LCD


		CALL	Delay100ms

		MOVLW	B'00000011'
		CALL	PutData2LCD
		CALL	Delay5ms

		MOVLW	B'00000010'	; Function Set (Interface is 4-bit long)
		CALL	PutData2LCD
		CALL	Delay5ms

		MOVLW	B'00000010'
		CALL	PutData2LCD
		CALL	Delay5ms

;			B'0000NF**'
		MOVLW	B'00001000'
		CALL	PutData2LCD
		CALL	Delay5ms

		MOVLW	B'00000000'	; Display off
		CALL	PutData2LCD
		CALL	Delay5ms

		MOVLW	B'00001000'
		CALL	PutData2LCD
		CALL	Delay5ms

		MOVLW	B'00000000'	; Display on
		CALL	PutData2LCD
		CALL	Delay5ms

		MOVLW	B'000000001'
		CALL	PutData2LCD
		CALL	Delay5ms

		MOVLW	B'00000000'	; Entry mode set
		CALL	PutData2LCD
		CALL	Delay5ms

;			B'000001mS'	; where m=[1-increment, 0-decrement], S=1-display with shift	
		MOVLW	B'00000110'	; 
		CALL	PutData2LCD
		CALL	Delay5ms

		RETURN

;-------- LCD write procedure (set Enable [E]) signal to high level and then back to low level -----
LCDstrobe:
		CALL	SetE
		CALL	ResetE	; Data is valid at this time
		RETURN

;------- Set Enable Signal ---------------
SetE:
		BSF	RAMportA,_E
		GOTO	UpdatePortA

;------- Reset Enable Signal ---------------
ResetE:
		BCF	RAMportA,_E
		GOTO	UpdatePortA

;------- Set Register Select signal (0-instructions, 1-data) ---------------
SetRS:
		BSF	RAMportA,_RS
		GOTO	UpdatePortA

;------- Set Register Select signal (0-instructions, 1-data) ---------------
ResetRS:
		BCF	RAMportA,_RS
		GOTO	UpdatePortA

;------- Set Read/Write signal (0-write, 1-read) ---------------
SetRW:
		BSF	RAMportA,_RW
		GOTO	UpdatePortA

;------- Reset Read/Write signal (0-write, 1-read) ---------------
ResetRW:
		BCF	RAMportA,_RW
		GOTO	UpdatePortA

;---------- Put Byte to LCD --------------------
; input data: WREG (changed while processing)
PutByte2LCD:
		MOVWF	LCDbyte

		BTFSC	Flag,_RedLEDmode
		CALL	RedLEDon
Wait1:
		CALL	LCDbusyCheck
		BTFSC	PortBstatus,_BF
		GOTO	Wait1

		BTFSC	Flag,_RedLEDmode
		CALL	RedLEDoff

		SWAPF	LCDbyte,w
		ANDLW	B'00001111'
		CALL	PutData2LCD

		BTFSC	Flag,_RedLEDmode
		CALL	RedLEDon
Wait2:
		CALL	LCDbusyCheck
		BTFSC	PortBstatus,_BF
		GOTO	Wait2

		BTFSC	Flag,_RedLEDmode
		CALL	RedLEDoff

		MOVF	LCDbyte,w
		ANDLW	B'00001111'
		CALL	PutData2LCD
		RETURN		

;----------- Put A Command to LCD --------------------
PutCommand2LCD:
		CALL	ResetRW
		CALL	ResetRS
		CALL	PutByte2LCD
		RETURN

;----------- Put A Character to LCD (LCD Encoding) -------------------
PutChar2LCD:
		CALL	ResetRW
		CALL	SetRS
		CALL	PutByte2LCD
		CALL	ResetRS
		RETURN

;----------- Put A Character to LCD (Windows Encoding) -------------------
PutWinChar2LCD:
		CALL	ResetRW
		CALL	SetRS
		CALL	Win2LCD
		CALL	PutByte2LCD
		CALL	ResetRS
		RETURN

;---------- PutData to LCD (low level) --------------------
; input data: LEDdataW (changed while processing)
PutData2LCD:
		MOVWF	LCDdataW
		SWAPF	LCDdataW,w
		ANDLW	B'11110000'
		MOVWF	LCDdataW

		MOVF	RAMportB,w
		ANDLW	B'00001111'
		IORWF	LCDdataW,w
		MOVWF	RAMportB
		CALL	UpdatePortB
		CALL	LCDstrobe
		RETURN		

;----------- Display On/Off Control -------------------------
DisplayOn:
;			B'00001DCB'	D=0-Display off, D=1-display on
; C=0-Cursor off, C=1-Cursor On; B=0-blink off, B=1-blink on
		MOVLW	B'00001111'	;
		CALL	PutByte2LCD
		RETURN

;-------- Clear display and return the cursor to home position (address 0)--------
ClearDisplay:
		MOVWF	temp
		MOVLW	B'00000001'	;
		CALL	PutByte2LCD
		MOVF	temp,w
		RETURN

;-------- Returns the cursor to home position (address 0)--------
; Also returns the display being shifted to the original position.
CursorAtHome:
		MOVWF	temp
		MOVLW	B'00000010'	;
		CALL	PutByte2LCD
		MOVF	temp,w
		RETURN

;-------- Moves the cursor right ----------
CursorRight:
		MOVWF	temp
		MOVLW	B'00010100'	;
		CALL	PutByte2LCD
		MOVF	temp,w
		RETURN

;-------- Moves the cursor left ----------
CursorLeft:
		MOVWF	temp
		MOVLW	B'00010000'	;
		CALL	PutByte2LCD
		MOVF	temp,w
		RETURN

;-------- Display shift right ----------
DisplayShiftRight:
		MOVWF	temp
		MOVLW	B'00011100'	;
		CALL	PutByte2LCD
		MOVF	temp,w
		RETURN

;-------- Display shift left ----------
DisplayShiftLeft:
		MOVWF	temp
		MOVLW	B'00011000'	;
		CALL	PutByte2LCD
		MOVF	temp,w
		RETURN

;---- Set DDRAM Address for LCD Display and moves the cursor to corresponding position ----
SetDDRAMaddr:
; in: DDRAM address in WREG [00.. .79]
		MOVWF	temp
		ANDLW	B'01111111'
		IORLW	B'10000000'
		CALL	PutByte2LCD
		MOVF	temp,w
		RETURN


;------------ Delay 5ms ----------------
Delay5ms:
; return
		MOVWF	temp2		; keep WREG
		MOVLW	.200		; ! Clock frequency specific constant
		MOVWF	temp1
Dly5ms:
		NOP
		NOP
		NOP
		NOP
		NOP
		NOP
		NOP
		NOP
		NOP
		NOP
		NOP
		NOP
		NOP
		NOP
		NOP
		NOP
		NOP
		NOP
		NOP
		NOP
		DECFSZ	temp1,f
		GOTO	Dly5ms
		MOVF	temp2,w		; restore WREG
		RETURN

;------------ Delay 100ms ----------------
Delay100ms:
; return
		MOVWF	temp3		; keep WREG
		MOVLW	.20		; ! Clock frequency specific constant
		MOVWF	temp4
Dly100ms:
		CALL	Delay5ms
		DECFSZ	temp4,f
		GOTO	Dly100ms
		MOVF	temp3,w		; restore WREG
		RETURN

;------------ Delay 1s ----------------
Delay1s:
; return
		MOVWF	temp5		; keep WREG
		MOVLW	.10		; ! Clock frequency specific constant
		MOVWF	temp6
Dly1s:
		CALL	Delay100ms
		DECFSZ	temp6,f
		GOTO	Dly1s
		MOVF	temp5,w		; restore WREG
		RETURN

;------------ Delay 5s ----------------
Delay5s:
		CALL	Delay1s
		CALL	Delay1s
		CALL	Delay1s
		CALL	Delay1s
		CALL	Delay1s
		RETURN

;-------------- Update port A using memory mirror copy ------------
UpdatePortA:
		MOVWF	RAMportTemp
		MOVF	RAMportA,w
		MOVWF	Port_A
		MOVF	RAMportTemp,w
		RETURN

;-------------- Update port B using memory mirror copy ------------
UpdatePortB:
		MOVWF	RAMportTemp
		MOVF	RAMportB,w
		MOVWF	Port_B
		MOVF	RAMportTemp,w
		RETURN

;--------- XLAT	Win to LCD character code converting -------------
Win2LCD:
; 0C0..0FFh - Russian Symbol Set in Windows
		MOVWF	InputCode
		SUBLW	0C0h			;W:=0C0h-nn
		BTFSC	STATUS,C
		GOTO	NoLookup
		MOVLW	0C0h			; C=0 if (-)
		SUBWF	InputCode,f
		CALL	TableLookup
		RETURN	
NoLookup:
		MOVF	InputCode,w
		RETURN
TableLookup:
		MOVLW	LOW Win2LCDtable	;
		ADDWF	InputCode,f		; Offset is
		MOVLW	HIGH Win2LCDtable
		BTFSC	STATUS,C
		ADDLW	1
		MOVWF	PCLATH
		MOVF	InputCode,w		
		MOVWF	PCL			; load computed offset in PCL
Win2LCDtable:					;      0C0h is base address
		RETLW	041H			;0	00	'À'
		RETLW	0A0H			;0	01	'Á'
		RETLW	042H			;0	02	'Â'
		RETLW	0A1H			;0	03	'Ã'
		RETLW	0E0H			;0	04	'Ä'
		RETLW	045H			;0	05	'Å'
		RETLW	0A3H			;0	06	'Æ'
		RETLW	0A4H			;0	07	'Ç'
		RETLW	0A5H			;0	08	'È'
		RETLW	0A6H			;0	09	'É'
		RETLW	04BH			;0	0A	'Ê'
		RETLW	0A7H			;0	0B	'Ë'
		RETLW	04DH			;0	0C	'Ì'
		RETLW	048H			;0	0D	'Í'
		RETLW	04FH			;0	0E	'Î'
		RETLW	0A8H			;0	0F	'Ï'
		RETLW	050H			;0	10	'Ð'
		RETLW	043H			;0	11	'Ñ'
		RETLW	054H			;0	12	'Ò'
		RETLW	0A9H			;0	13	'Ó'
		RETLW	0AAH			;0	14	'Ô'
		RETLW	058H			;0	15	'Õ'
		RETLW	0E1H			;0	16	'Ö'
		RETLW	0ABH			;0	17	'×'
		RETLW	0ACH			;0	18	'Ø'
		RETLW	0E2H			;0	19	'Ù'
		RETLW	0ADH			;0	1A	'Ú'
		RETLW	0AEH			;0	1B	'Û'
		RETLW	06AH			;0	1C	'Ü'
		RETLW	0AFH			;0	1D	'Ý'
		RETLW	0B0H			;0	1E	'Þ'
		RETLW	0B1H			;0	1F	'ß'
		RETLW	061H			;0	20	'à'
		RETLW	0B2H			;0	21	'á'
		RETLW	0B3H			;0	22	'â'
		RETLW	0B4H			;0	23	'ã'
		RETLW	0E3H			;0	24	'ä'
		RETLW	065H			;0	25	'å'
		RETLW	0B6H			;0	26	'æ'
		RETLW	0B7H			;0	27	'ç'
		RETLW	0B8H			;0	28	'è'
		RETLW	0B9H			;0	29	'é'
		RETLW	0BAH			;0	2A	'ê'
		RETLW	0BBH			;0	2B	'ë'
		RETLW	0BCH			;0	2Ñ	'ì'
		RETLW	0BDH			;0	2D	'í'
		RETLW	06FH			;0	2E	'î'
		RETLW	0BEH			;0	2F	'ï'
		RETLW	070H			;0	30	'ð'
		RETLW	063H			;0	31	'ñ'
		RETLW	0BFH			;0	32	'ò'
		RETLW	079H			;0	33	'ó'
		RETLW	0E4H			;0	34	'ô'
		RETLW	0D4H			;0	35	'õ'
		RETLW	0E5H			;0	36	'ö'
		RETLW	0C0H			;0	37	'÷'
		RETLW	0C1H			;0	38	'ø'
		RETLW	0E6H			;0	39	'ù'
		RETLW	0C2H			;0	3A	'ú'
		RETLW	0C3H			;0	3B	'û'
		RETLW	0C4H			;0	3C	'ü'
		RETLW	0C5H			;0	3D	'ý'
		RETLW	0C6H			;0	3E	'þ'
		RETLW	0C7H			;0	3F	'ÿ'
;------------- END OF Win2LCD TABLE ------------------

DisplaySelfTestMessage:
		MOVWF	temp11
		MOVLW	LOW SelfTestMessage
		MOVWF	LowMessageAddr
		MOVLW	HIGH SelfTestMessage
		MOVWF	HighMessageAddr
		CALL	DisplayMessage
		MOVF	temp11,w
		RETURN

DisplayGreetings:
		MOVWF	temp11
		MOVLW	LOW GreetingMessage
		MOVWF	LowMessageAddr
		MOVLW	HIGH GreetingMessage
		MOVWF	HighMessageAddr
		CALL	DisplayMessage
		MOVF	temp11,w
		RETURN

DisplayTestMenuMessage:
		MOVWF	temp11
		MOVLW	LOW TestMenuMessage
		MOVWF	LowMessageAddr
		MOVLW	HIGH TestMenuMessage
		MOVWF	HighMessageAddr
		CALL	DisplayMessage
		MOVF	temp11,w
		RETURN

;---------------- Display Message procedure -----------------------------------
; in: HighMessageAddr, LowMessageAddr - message address
;  Message should consist of 'RETLW <char>' commands, followed by 'RETLW 0'
DisplayMessage:
		CLRF	CharCounter		; Clear position
DM1:
		MOVF	CharCounter,w
		MOVWF	Offset1
		CALL	MsgTableLookup
		IORLW	0
		BTFSC	STATUS,Z
		GOTO	RetDM
		CALL	PutWinChar2LCD
		INCF	CharCounter,f
		GOTO	DM1
RetDM:
		RETURN	
MsgTableLookup:
		MOVF	LowMessageAddr,w	;
		ADDWF	Offset1,f		; Offset is
		MOVF	HighMessageAddr,w	;
		BTFSC	STATUS,C
		ADDLW	1
		MOVWF	PCLATH
		MOVF	Offset1,w		
		MOVWF	PCL			; load computed offset in PCL

;------------------------------ Keyboard scan procedure --------------------------
; Returns key code or 0ffh if no key pressed
InKey:
		MOVF	RAMportA,w	; Keep port state for portA
		MOVWF	temp7
		MOVF	RAMportB,w
		MOVWF	temp8

		CALL	ResetE

		CLRF	KeyCode
		MOVLW	0FEH
		MOVWF	KeySelMask
;Reprogram portB for reading data
		BSF	STATUS,RP0
		MOVLW	_Init_B1
		MOVWF	TRISB		;Set data direction for Port_B (input mode)
		BCF	STATUS,RP0
InKey1:
		MOVLW	B'11110000'
		ANDWF	RAMportA,f
		MOVF	KeySelMask,w
		ANDLW	B'00000111'
		IORWF	RAMportA,f
		CALL	UpdatePortA	; Select current row
		MOVF	Port_B,w	; Get bits 7..4
		ANDLW	B'11110000'
		MOVWF	RAMportB
		SWAPF	RAMportB,f
		RRF	RAMportB,f
		BTFSS	STATUS,C
		GOTO	InKeyRet	; pressed
		INCF	KeyCode,f
		RRF	RAMportB,f
		BTFSS	STATUS,C
		GOTO	InKeyRet	; pressed
		INCF	KeyCode,f
		RRF	RAMportB,f
		BTFSS	STATUS,C
		GOTO	InKeyRet	; pressed
		INCF	KeyCode,f
		RRF	RAMportB,f
		BTFSS	STATUS,C
		GOTO	InKeyRet	; pressed
; Not pressed - select next line of keys
		INCF	KeyCode,f
		BSF	STATUS,C	; Set carry flag
		RLF	KeySelMask,f
		BTFSC	KeySelMask,3	; if scan finished
		GOTO	InKey1
; Nothing pressed - 0FFh return code
		MOVLW	0FFh
		MOVWF	KeyCode
InKeyRet:
; Reprogram portB for writing
		BSF	STATUS,RP0
		MOVLW	_Init_B0
		MOVWF	TRISB		;Set data direction for Port_B
		BCF	STATUS,RP0

		MOVF	temp7,w		; Restore ports
		MOVWF	RAMportA
		MOVF	temp8,w
		MOVWF	RAMportB
		CALL	UpdatePortA
		CALL	UpdatePortB
		MOVF	KeyCode,w
		ADDLW	1
		BTFSC	STATUS,Z	; if nothing pressed
		GOTO	InKeyRet1
		
		MOVLW	LOW KeyCodesTable	;
		ADDWF	KeyCode,f		; Offset is
		MOVLW	HIGH KeyCodesTable
		BTFSC	STATUS,C
		ADDLW	1
		MOVWF	PCLATH
		MOVF	KeyCode,w		
		CALL	GotoPCL
		MOVWF	KeyCode
InKeyRet1:
		MOVF	KeyCode,w
		RETURN
GotoPCL:	MOVWF	PCL			; load computed offset in PCL

_Enter		EQU	0Dh	; ENTER key
_BackSpace	EQU	08h

KeyCodesTable:
		RETLW	'4'
		RETLW	'3'
		RETLW	'2'
		RETLW	'1'

		RETLW	_Enter
		RETLW	'0'
		RETLW	'9'
		RETLW	_BackSpace

		RETLW	'8'
		RETLW	'7'
		RETLW	'6'
		RETLW	'5'
;------------------------- End of Keyboard scan procedure ----------------------

;------------------------- Read Key procedure ----------------------------------
ReadKey:
		MOVLW	_MinKeyPressedTime
		MOVWF	KeyTimeCount
		BCF	Flag,_KeyPressed
RK0:
		CALL	InKey
		MOVWF	ReadKeyCode
		SUBLW	0FFh
		BTFSC	STATUS,Z
		GOTO	RK00		; Wait unlil a key is pressed
		GOTO	RK10
RK00:
; 0ffh - key is not pressed
		BSF	Flag,_KeyPressed
		GOTO	RK0
RK10:
; check KeyPressed flag
; if clear - keyboard was pressed since previous press - ignore that event
		BTFSS	Flag,_KeyPressed
		GOTO	RK0
RK1:
		CALL	InKey
		SUBWF	ReadKeyCode,w
		BTFSS	STATUS,Z
		GOTO	RK2
; values are equal, verify the minimum time
		DECFSZ	KeyTimeCount,f
		GOTO	RK1
		GOTO	RKret
RK2:
		GOTO	RK0
RKret:
; key is pressed, get the key value and return
		MOVF	ReadKeyCode,w
		RETURN

;===============================================================================
;------------ Beep procedure ---------------
; Input paremeters: Freq, Length(2 bytes)
Beep:
; return
		MOVWF	temp9
		MOVLW	.200
		MOVWF	Freq
		MOVLW	.70
		MOVWF	BeepLengthH
		MOVLW	.255
		MOVWF	BeepLengthL

		MOVF	RAMportB,w
		MOVWF	temp8

BeepCycleInt0:
		MOVF	Freq,w
		MOVWF	TempFreq
BeepCycleInt:
		DECFSZ	BeepLengthL,f
		GOTO	BC1
		DECFSZ	BeepLengthH,f
		GOTO	BC1
		GOTO	BC3
BC1:
		INCFSZ	TempFreq,f
		GOTO	BeepCycleInt
		MOVF	RAMportB,w
		XORLW	B'00000010'
		MOVWF	RAMportB
		MOVWF	Port_B
		GOTO	BeepCycleInt0
BC3:
		MOVF	temp8,w
		MOVWF	RAMportB
		CALL	UpdatePortB
		MOVF	temp9,w
		RETURN

;----------------- Bin to BCD Conversion ------------------
Bin2BCD:
		clrf	BCD_temp	;
		call	Display_100
		return
Display_100
		incf	BCD_temp,f
		addlw	.156		; == -100
		BTFSC	STATUS,C
		GOTO	Display_100	
		decf	BCD_temp,f
		addlw	.100
; error if WREG is not zero (overflow condition)

		clrf	BCD_temp
Display_10
		incf	BCD_temp,f
		addlw	.246		; == -10
		BTFSC	STATUS,C
		GOTO	Display_10
		decf	BCD_temp,f
		addlw	.10
		call	OutHighNibble		
		MOVWF	BCD_temp
		call	OutLowNibble		
		MOVF	BCD_Result,w
		return
OutHighNibble:	
		MOVWF	temp10
		MOVF	BCD_temp,w
		MOVWF	BCD_Result
		ADDLW	0	; clear carry
		RLF	BCD_Result,f
		RLF	BCD_Result,f
		RLF	BCD_Result,f
		RLF	BCD_Result,f
		MOVF	temp10,w
		RETURN
OutLowNibble:	
		MOVWF	temp10
		MOVF	BCD_temp,w
		IORWF	BCD_Result,f
		MOVF	temp10,w
		RETURN
		
;---------------- Messages -------------------------------
SelfTestMessage:
		RETLW	'S'
		RETLW	'e'
		RETLW	'l'
		RETLW	'f'
		RETLW	' '
		RETLW	't'
		RETLW	'e'
		RETLW	's'
		RETLW	't'
		RETLW	' '
		RETLW	'O'
		RETLW	'k'
		RETLW	'.'
		RETLW	0

GreetingMessage:
		RETLW	'W'
		RETLW	'a'
		RETLW	'i'
		RETLW	't'
		RETLW	'i'
		RETLW	'n'
		RETLW	'g'
		RETLW	' '
		RETLW	'f'
		RETLW	'o'
		RETLW	'r'
		RETLW	' '
		RETLW	'C'
		RETLW	'O'
		RETLW	'M'
		RETLW	' '
		RETLW	0

TestMenuMessage:
		RETLW	'T'
		RETLW	'e'
		RETLW	's'
		RETLW	't'
		RETLW	' '
		RETLW	'M'
		RETLW	'e'
		RETLW	'n'
		RETLW	'u'
		RETLW	':'
		RETLW	0


		END

