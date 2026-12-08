;Date: 11-June-1998 Rev. A
;------------------- Project 'Vote Terminal' --------------------
;F=4MHz
	TITLE	"Project 'Vote Terminal'"
	LIST P=16F84

	INCLUDE	"PicReg.equ"
	INCLUDE	"Ram.asm"
	INCLUDE	"Pins.asm"
	INCLUDE "Const.asm"

	ORG	0000h
	GOTO	Start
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
		CLRF	RAMportA
		CLRF	RAMportB
		CALL	UpdatePortA
		CALL	UpdatePortB
		RETURN

Start:
		CALL	PowerOnInit

		CALL	RedLEDon
		CALL	Delay1s

		CALL	LEDinit
Begin:
		MOVLW	B'00000001'	; clear display
		CALL	PutByte2LED
		CALL	RedLEDoff
		CALL	Delay1s

		MOVLW	B'00000010'	; cursor at home
		CALL	PutByte2LED
		CALL	RedLEDon
		CALL	Delay1s
BB1:

		BCF	RAMportA,_RS
		CALL	UpdatePortA

	MOVLW	B'00001101'	; Display On/Off Control
	CALL	PutByte2LED
	CALL	RedLEDoff
	CALL	Delay5s

	MOVLW	B'00000111'	; Entry Mode Set
	CALL	PutByte2LED
	CALL	RedLEDoff
	CALL	Delay5s
bb2:
;	MOVLW	B'00010100'	; Move the cursor to the right
	MOVLW	55h	
	CALL	PutByte2LED
	CALL	RedLEDon
	CALL	Delay1s
	CALL	RedLEDoff
	GOTO	bb2

;	MOVLW	B'10000000'	; Set DDRAM Address=0000
;	CALL	PutByte2LED
;	CALL	RedLEDoff
;	CALL	Delay1s

;	BSF	RAMportA,_RS
;	CALL	UpdatePortA

;	CLRF	Counter
;aa0:
;	MOVF	Counter,w	; write data into DDRAM
;	ANDLW	0Fh
;	ADDLW	30h
;	CALL	PutByte2LED
;	CALL	Delay1s
;	INCFSZ	Counter,f
;	GOTO	aa0
;	CALL	RedLEDon

;	BCF	RAMportA,_RS
;	CALL	UpdatePortA


	GOTO	BB1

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
		BCF	RAMportA,_RS
		BSF	RAMportA,_RW
		CALL	UpdatePortA
		CALL	SetE
;Reprogram portB for reading
		BSF	STATUS,RP0
		MOVLW	_Init_B1
		MOVWF	TRISB		;Set data direction for Port_B
		BCF	STATUS,RP0
		MOVF	Port_B,w
		ANDLW	B'11110000'
		MOVWF	PortBstatus
		SWAPF	PortBstatus,f
		CALL	ResetE
		CALL	SetE
		MOVF	Port_B,w
		CALL	ResetE
		ANDLW	B'11110000'
		IORWF	PortBstatus,w
;Reprogram portB for writing
		BSF	STATUS,RP0
		MOVLW	_Init_B0
		MOVWF	TRISB		;Set data direction for Port_B
		BCF	STATUS,RP0
		CALL	UpdatePortB

		BCF	RAMportA,_RS
		BCF	RAMportA,_RW
		CALL	UpdatePortA
		RETURN

;------------------ LED Initialization ----------------------------
LEDinit:
		BCF	RAMportA,_RS
		BCF	RAMportA,_RW
		CALL	UpdatePortA

		MOVLW	B'00000011'
		CALL	PutData2LED

		CALL	Delay5ms

		MOVLW	B'00000011'
		CALL	PutData2LED


;		CALL	Delay50s		; wait for 100ms+
;		CALL	Delay50s
	CALL	Delay100ms

		MOVLW	B'00000011'
		CALL	PutData2LED

		MOVLW	B'00000010'	; Function Set (Interface is 4-bit long)
		CALL	PutData2LED

		MOVLW	B'00000010'
		CALL	PutData2LED

;			B'0000NF**'
		MOVLW	B'00001000'
		CALL	PutData2LED

		MOVLW	B'00000000'	; Display off
		CALL	PutData2LED
		MOVLW	B'00001000'
		CALL	PutData2LED

		MOVLW	B'00000000'	; Display on
		CALL	PutData2LED
		MOVLW	B'000000001'
		CALL	PutData2LED

		MOVLW	B'00000000'	; Entry mode set
		CALL	PutData2LED
		CALL	LEDstrobe
		MOVLW	B'00000111'	; 
		CALL	PutData2LED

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

;---------- Put Byte to LED --------------------
; input data: WREG (changed while processing)
PutByte2LED:
		MOVWF	LEDbyte
		SWAPF	LEDbyte,w
		ANDLW	B'00001111'
		CALL	PutData2LED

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
		MOVWF	RAMportTemp
		MOVLW	.23		; ! Clock frequency specific constant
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


		END

