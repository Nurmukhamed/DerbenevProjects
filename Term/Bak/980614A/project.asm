;Date: 14-June-1998 Rev. A
;------------------- Project 'Vote Terminal with LCD and keyboard ' --------------------
;F=4MHz
	TITLE	"Project 'Vote Terminal'"
	LIST P=16F84

	INCLUDE	"PicReg.equ"
	INCLUDE	"Ram.asm"
	INCLUDE	"Pins.asm"
	INCLUDE "Const.asm"

	ORG	0000h
	GOTO	Start
	GOTO	Test	; Debug
;--------- Debug -------------------
Test:
	CALL	PowerOnInit
Test1:
	CALL	ReadKey
	BTFSS	STATUS,Z
	GOTO	NotPressed
	CALL	RedLEDoff
	GOTO	Test1
NotPressed:
	CALL	RedLEDon
	GOTO	Test1

Cycle:
	GOTO	Cycle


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
		RETURN

;--------------------- Main program ---------------------------------
Start:
		CALL	PowerOnInit
		CALL	GreenLEDon

		CALL	GreenLEDtoggle
		CALL	Delay1s

		CALL	LEDinit
Begin:
	CALL	ResetRS
	CALL	ResetRW

	MOVLW	B'00001111'	;
	CALL	PutByte2LED
	CALL	GreenLEDtoggle
;	CALL	Delay1s

;	CALL	ClearLCDbuffer

BB1:
	MOVLW	31h
	MOVWF	Counter
aa0:
	CALL	ReadKey
	BTFSS	STATUS,Z
	GOTO	NotPressed1

;;	MOVLW	B'10000000'	; Set DDRAM Address
;	MOVF	DDRAMaddr,w
	CALL	ResetRW
	CALL	ResetRS
	MOVF	Counter,w
	ANDLW	3fh
	IORLW	80h	
	CALL	PutByte2LED
	CALL	SetRS	; Data mode
	MOVF	Counter,w
	ANDLW	3fh
	ADDLW	30h	; '0'
	CALL	ResetRW
	CALL	PutByte2LED
	CALL	ResetRS
	CALL	GreenLEDtoggle
NotPressed1:

	CALL	ResetRW
	CALL	SetRS	; Data mode
	MOVLW	55h	; 'U'
	CALL	PutByte2LED
	CALL	ResetRS
	CALL	Delay1s


	INCFSZ	Counter,f
	GOTO	aa0

	CALL	Delay5s

	GOTO	BB1

;------------- Fill LCD buffer with spaces --------------------------
ClearLCDbuffer:
		CLRF	Counter
CLB1:
		CALL	ResetRW
		CALL	ResetRS
		MOVF	Counter,w
		IORLW	80h	
		CALL	PutByte2LED	; Command mode

		CALL	ResetRW
		CALL	SetRS	; Data mode
		MOVLW	2Eh	; '.'
		CALL	PutByte2LED
		CALL	ResetRS
		INCF	Counter,f
		MOVF	Counter,w
		SUBLW	.80+1
		BTFSS	STATUS,Z
		GOTO	CLB1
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

;------------ Delay ----------------
Delay:
		CLRF	temp
DLY:
		DECFSZ	temp,f
		GOTO	DLY
		RETURN

;--------- Check if LCD is busy ----------------
; out: PortBstatus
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

;------------------ LED Initialization ----------------------------
LEDinit:
		CALL	Delay5ms
		CALL	Delay5ms
		CALL	Delay5ms
		CALL	Delay5ms

		CALL	ResetRS
		CALL	ResetRW

		MOVLW	B'00000011'
		CALL	PutData2LED

		CALL	Delay5ms

		MOVLW	B'00000011'
		CALL	PutData2LED


		CALL	Delay100ms

		MOVLW	B'00000011'
		CALL	PutData2LED
		CALL	Delay5ms

		MOVLW	B'00000010'	; Function Set (Interface is 4-bit long)
		CALL	PutData2LED
		CALL	Delay5ms

		MOVLW	B'00000010'
		CALL	PutData2LED
		CALL	Delay5ms

;			B'0000NF**'
		MOVLW	B'00001000'
		CALL	PutData2LED
		CALL	Delay5ms

		MOVLW	B'00000000'	; Display off
		CALL	PutData2LED
		CALL	Delay5ms

		MOVLW	B'00001000'
		CALL	PutData2LED
		CALL	Delay5ms

		MOVLW	B'00000000'	; Display on
		CALL	PutData2LED
		CALL	Delay5ms

		MOVLW	B'000000001'
		CALL	PutData2LED
		CALL	Delay5ms

		MOVLW	B'00000000'	; Entry mode set
		CALL	PutData2LED
		CALL	Delay5ms

;			B'000001mS'	; where m=[1-increment, 0-decrement], S=1-display with shift	
		MOVLW	B'00000110'	; 
		CALL	PutData2LED
		CALL	Delay5ms

		RETURN

;-------- LED write procedure (set Enable [E]) signal to high level and then back to low level -----
LEDstrobe:
		CALL	SetE
		CALL	ResetE	; Data is valid at this time
		RETURN

;------- Set Enable Signal ---------------
SetE:
		BSF	RAMportA,_E
		CALL	UpdatePortA
		RETURN

;------- Reset Enable Signal ---------------
ResetE:
		BCF	RAMportA,_E
		CALL	UpdatePortA
		RETURN

;------- Set Register Select signal (0-instructions, 1-data) ---------------
SetRS:
		BSF	RAMportA,_RS
		CALL	UpdatePortA
		RETURN

;------- Set Register Select signal (0-instructions, 1-data) ---------------
ResetRS:
		BCF	RAMportA,_RS
		CALL	UpdatePortA
		RETURN

;------- Set Read/Write signal (0-write, 1-read) ---------------
SetRW:
		BSF	RAMportA,_RW
		CALL	UpdatePortA
		RETURN

;------- Reset Read/Write signal (0-write, 1-read) ---------------
ResetRW:
		BCF	RAMportA,_RW
		CALL	UpdatePortA
		RETURN

;---------- Put Byte to LED --------------------
; input data: WREG (changed while processing)
PutByte2LED:
		MOVWF	LEDbyte

		CALL	RedLEDon
Wait1:
		CALL	LCDbusyCheck
		BTFSC	PortBstatus,_BF
		GOTO	Wait1
		CALL	RedLEDoff

		SWAPF	LEDbyte,w
		ANDLW	B'00001111'
		CALL	PutData2LED

		CALL	RedLEDon
Wait2:
		CALL	LCDbusyCheck
		BTFSC	PortBstatus,_BF
		GOTO	Wait2
		CALL	RedLEDoff

		MOVF	LEDbyte,w
		ANDLW	B'00001111'
		CALL	PutData2LED
		RETURN		

;---------- PutData to LED --------------------
; input data: LEDdataW (changed while processing)
PutData2LED:
		MOVWF	LEDdataW
		SWAPF	LEDdataW,w
		ANDLW	B'11110000'
		MOVWF	LEDdataW

		MOVF	RAMportB,w
		ANDLW	B'00001111'
		IORWF	LEDdataW,w
		MOVWF	RAMportB
		CALL	UpdatePortB
		CALL	LEDstrobe
		RETURN		

;------------ Delay 5ms ----------------
Delay5ms:
; return
		MOVWF	RAMportTemp
		MOVLW	.167		; ! Clock frequency specific constant
		MOVWF	temp
Dly5ms:
		DECFSZ	temp,f
		GOTO	Dly5ms
		MOVF	RAMportTemp,w
		RETURN

;------------ Delay 100ms ----------------
Delay100ms:
; return
		CALL	Delay5ms
		CALL	Delay5ms
		CALL	Delay5ms
		CALL	Delay5ms
		CALL	Delay5ms
		CALL	Delay5ms
		CALL	Delay5ms
		CALL	Delay5ms
		CALL	Delay5ms
		CALL	Delay5ms
		CALL	Delay5ms
		CALL	Delay5ms
		CALL	Delay5ms
		CALL	Delay5ms
		CALL	Delay5ms
		CALL	Delay5ms
		CALL	Delay5ms
		CALL	Delay5ms
		CALL	Delay5ms
		CALL	Delay5ms
		RETURN

;------------ Delay 1s ----------------
Delay1s:
; return
		MOVWF	RAMportTemp
		MOVLW	.2 ;.23		; ! Clock frequency specific constant
		MOVWF	temp
Dly1s:
		CLRF	temp1
Dly1s1:
		DECFSZ	temp1,f
		GOTO	Dly1s1

		DECFSZ	temp,f
		GOTO	Dly1s
		MOVF	RAMportTemp,w
		RETURN

;------------ Delay 5s ----------------
Delay5s:
; return
		MOVWF	RAMportTemp
		MOVLW	.23		; ! Clock frequency specific constant
		MOVWF	temp
Dly5s:
		CLRF	temp1
Dly5s1:
		NOP
		NOP
		NOP
		NOP
		NOP
		DECFSZ	temp1,f
		GOTO	Dly5s1

		DECFSZ	temp,f
		GOTO	Dly5s
		MOVF	RAMportTemp,w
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

;-------------- ButtonCheck -------------------
ReadKey:
		BTFSS	Port_B,_KeyIn
		GOTO	KeyPressed
		MOVLW	0	; not pressed
		GOTO	KeyRet
KeyPressed:
		MOVLW	1
KeyRet:
		IORLW	0
		RETURN

;--------- Write DDRAMaddr in hexadecimal text mode to 2 memory location of LCD ------
ADDR2RAM:
		SWAPF	DDRAMaddr,w
		ANDLW	B'00001111'	; get four bits (7..4)
		SUBLW	.9
		BTFSC	STATUS,C
		GOTO	CheckL
; if 0..9		
		SWAPF	DDRAMaddr,w
		ANDLW	B'00001111'	; get four bits (7..4)
		ADDLW	30h	; '0'
		CALL	PutByte2LED
		GOTO	Next
CheckL:
		SWAPF	DDRAMaddr,w
		ANDLW	B'00001111'	; get four bits (7..4)
		ADDLW	'A'-0Ah		;				
		CALL	PutByte2LED
Next:
; Lower bits
		MOVF	DDRAMaddr,w
		ANDLW	B'00001111'	; get four bits (7..4)
		SUBLW	.9
		BTFSC	STATUS,C
		GOTO	CheckL1
; if 0..9		
		SWAPF	DDRAMaddr,w
		ANDLW	B'00001111'	; get four bits (7..4)
		ADDLW	30h	; '0'
		CALL	PutByte2LED
		GOTO	Next1
CheckL1:
		SWAPF	DDRAMaddr,w
		ANDLW	B'00001111'	; get four bits (7..4)
		ADDLW	'A'-0Ah		;				
		CALL	PutByte2LED
Next1:
		RETURN



		END

