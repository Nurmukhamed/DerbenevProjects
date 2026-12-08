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
 clrw test
	CALL	Delay5ms
	CALL	Delay5ms
		CALL	LEDinit
Begin:
		MOVLW	B'00000001'	; clear display
		CALL	PutByte2LED


BB1:		BCF	RAMportB,_RedLEDon	; light red LED
		CALL	UpdatePortB
		CALL	Delay

		INCF	test,f
		MOVF	test,w
		CALL	PutByte2LED
		CALL	Delay

		BSF	RAMportB,_RedLEDon	; light red LED
		CALL	UpdatePortB
		CALL	Delay
	GOTO	BB1
		
;------------ Delay ----------------
Delay:
		CLRF	temp
DLY:
		DECFSZ	temp,f
		GOTO	DLY
		RETURN

;------------------ LED Initialization ----------------------------
LEDinit:
		BCF	RAMportA,_RS
		BCF	RAMportA,_RW
		CALL	UpdatePortA

		MOVLW	B'00000011'
		MOVWF	LEDdataW
		CALL	PutData2LED
		CALL	Delay5ms

		CALL	LEDstrobe

;		CALL	Delay50s		; wait for 100s+
;		CALL	Delay50s
	CALL	Delay5ms

		CALL	LEDstrobe

		MOVLW	B'00000010'
		MOVWF	LEDdataW
		CALL	PutData2LED

		CALL	LEDstrobe

		MOVLW	B'00001000'
		MOVWF	LEDdataW
		CALL	PutData2LED

		MOVLW	B'00000000'	; Display off
		MOVWF	LEDdataW
		CALL	PutData2LED
		MOVLW	B'00001000'
		MOVWF	LEDdataW
		CALL	PutData2LED

		MOVLW	B'00000000'	; Display on
		MOVWF	LEDdataW
		CALL	PutData2LED
		MOVLW	B'000000001'
		MOVWF	LEDdataW
		CALL	PutData2LED

		MOVLW	B'00000000'	; Entry mode set
		MOVWF	LEDdataW
		CALL	PutData2LED
		CALL	LEDstrobe
		MOVLW	B'00000110'	; 
		MOVWF	LEDdataW
		CALL	PutData2LED

		RETURN

;-------- LED write procedure (set Enable [E]) signal to high level and then back to low level -----
LEDstrobe:
;		BCF	RAMportA,_E	
;		CALL	UpdatePortA
		BSF	RAMportA,_E
		CALL	UpdatePortA
	CALL	Delay5ms
		BCF	RAMportA,_E	; Data is valid at this time
		CALL	UpdatePortA
	CALL	Delay5ms
		RETURN

;---------- Put Byte to LED --------------------
; input data: WREG (changed while processing)
PutByte2LED:
		MOVWF	LEDbyte
		SWAPF	LEDbyte,w
		ANDLW	B'00001111'
		MOVWF	LEDdataW
		CALL	PutData2LED

		MOVF	LEDbyte,w
		ANDLW	B'00001111'
		MOVWF	LEDdataW
		CALL	PutData2LED
		RETURN		

;---------- PutData to LED --------------------
; input data: LEDdataW (changed while processing)
PutData2LED:
;		MOVWF	LEDdataW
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
 return	;zzz
		MOVWF	RAMportTemp
		MOVLW	.167		; ! Clock frequency specific constant
		MOVWF	temp
Dly5ms:
		DECFSZ	temp,f
		GOTO	Dly5ms
		MOVF	RAMportTemp,w
		RETURN

;------------ Delay 100s ----------------
Delay100s:
		CALL	Delay50s
		CALL	Delay50s
		RETURN

;------------ Delay 50s ----------------
Delay50s:
		MOVWF	RAMportTemp
		MOVLW	.230		; ! Clock frequency specific constant
		MOVWF	temp
Dly50s:
		CLRF	temp1
Dly50s1:
		NOP
		NOP
		NOP
		NOP
		NOP
		DECFSZ	temp1,f
		GOTO	Dly50s1

		DECFSZ	temp,f
		GOTO	Dly50s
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

