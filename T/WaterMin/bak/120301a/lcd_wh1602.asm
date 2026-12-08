;--------------------------------------------------------------------
LCD_Init:
; init ports _PE_LCD_RS, _PE_LCD_RD_WR, _PE_LCD_E for output
		CLRF	LATE
; initialization procedure as specified in LCD datasheet
		CALL	SetLCD_RS_Low
		CALL	SetLCD_E_Low
		CALL	SetLCD_RD_WR_Low
; Function set ( Interface is 8 bits long. )
		MOVLW	0x30
		CALL	WriteDataToLCD
; wait >4.1ms
		CALL	Delay10ms

; Function set ( Interface is 8 bits long. )
		MOVLW	0x30
		CALL	WriteDataToLCD
; wait >100us
		CALL	Delay10ms

; Function set ( Interface is 8 bits long. )
		MOVLW	0x30
		CALL	WriteDataToLCD

			CALL	Delay10ms

#if 0
; BF can now be checked
LCD_InitW01:
		CALL	CheckLCD_BusyFlag
		BNZ	LCD_InitW01
#endif
; specify the number of display lines and font
;The number of display lines and character font
;can not be changed after this point.
		MOVLW	0x3C
		CALL	WriteDataToLCD

			CALL	Delay10ms
#if 0
LCD_InitW02:
		CALL	CheckLCD_BusyFlag
		BNZ	LCD_InitW02
#endif
; Display off
		MOVLW	0x08
		CALL	WriteDataToLCD

			CALL	Delay10ms
#if 0
LCD_InitW03:
		CALL	CheckLCD_BusyFlag
		BNZ	LCD_InitW03
#endif
; Display clear
		MOVLW	0x01
		CALL	WriteDataToLCD

			CALL	Delay10ms
#if 0
LCD_InitW04:
		CALL	CheckLCD_BusyFlag
		BNZ	LCD_InitW04
#endif
; Entry mode set
; Cursor moving direstion and enable/disable shift of entire display
		MOVLW	0x04
		CALL	WriteDataToLCD
LCD_InitW05:
		CALL	CheckLCD_BusyFlag
		BNZ	LCD_InitW05
; $$$$$$$$$$$$$$$

		MOVLW	0x00
		CALL	SetLCD_DDRAM_Address

		MOVLW	0x30
		CALL	LCD_WriteByteToDDRAM

		RETURN

;--------------------------------------------------------------------
; out: Zero flag is set if READY
; out: LCD_Addr
CheckLCD_BusyFlag:
; $$$ to be done
		CALL	SetLCD_RS_Low
;		CALL	SetLCD_RD_WR_High
		CALL	ReadDataFromLCD
		MOVWF	LCD_Addr


		BSF	STATUS,Z
		BTFSC	LCD_Addr,7
		BCF	STATUS,Z

		BCF	LCD_Addr,7	; reset BUSY Flag bit (we need ADDRESS only)
		RETURN

;--------------------------------------------------------------------
; in: wreg
SetLCD_DDRAM_Address:
		MOVWF	LCD_Addr
; $$$ range check 00..7F
SetLCD_DDRAM_Address01:
		CALL	CheckLCD_BusyFlag
		BNZ	SetLCD_DDRAM_Address01

		CALL	SetLCD_RS_Low		
		CALL	SetLCD_RD_WR_Low		
		MOVF	LCD_Addr,w
		IORLW	80h

		CALL	WriteDataToLCD

		RETURN
;--------------------------------------------------------------------
; in: wreg: byte to write
LCD_WriteByteToDDRAM:
		MOVWF	LCD_Data

WriteByteToDDRAM01:
		CALL	CheckLCD_BusyFlag
		BNZ	WriteByteToDDRAM01

		CALL	SetLCD_RS_High
		CALL	SetLCD_RD_WR_Low

		MOVF	LCD_Data,w
		CALL	WriteDataToLCD
			
		RETURN

;--------------------------------------------------------------------
; out: W (LCD Data)
ReadDataFromLCD:
; set data direction from LCD to PIC
		MOVLW	0xFF
		MOVWF	TRISD

		CALL	SetLCD_RD_WR_High

		CALL	SetLCD_E_High
		MOVF	PORTD,W
		MOVWF	LCD_Data
		CALL	SetLCD_E_Low

; set data direction from PIC to LCD
		CLRF	TRISD

		MOVF	LCD_Data,w
		RETURN

;--------------------------------------------------------------------
WriteDataToLCD:
		MOVWF	LCD_Data

; set data direction from PIC to LCD
		CLRF	TRISD

;		CALL	SetLCD_RS_Low
;		CALL	SetLCD_RD_WR_Low

		MOVF	LCD_Data,w
		MOVWF	_LCD_DATA_PORT
		NOP
		
		CALL	LCD_Strobe

		RETURN

;---------- Put Byte to LCD --------------------
; input data: WREG
;PutByte2LCD:
		MOVWF	LCD_Data

;		BTFSC	Flag,_RedLEDmode
;		CALL	RedLEDon
PutByte2LCD01:
		CALL	CheckLCD_BusyFlag
		BNZ	PutByte2LCD01

;		BTFSC	Flag,_RedLEDmode
;		CALL	RedLEDoff

		MOVF	LCD_Data,w
		CALL	WriteDataToLCD
		MOVF	LCD_Data,w	; restore WREG
		RETURN		

;--------------------------------------------------------------------
LCD_Strobe:
		CALL	SetLCD_E_High
		CALL	SetLCD_E_Low
		RETURN

;--------------------------------------------------------------------
SetLCD_E_Low:
		BCF	LATE,_PE_LCD_E
		RETURN
;--------------------------------------------------------------------
SetLCD_E_High:
		BSF	LATE,_PE_LCD_E
		RETURN
;--------------------------------------------------------------------
SetLCD_RD_WR_Low:
		BCF	LATE,_PE_LCD_RD_WR
		RETURN
;--------------------------------------------------------------------
SetLCD_RD_WR_High:
		BSF	LATE,_PE_LCD_RD_WR
		RETURN
;--------------------------------------------------------------------
SetLCD_RS_Low:
		BCF	LATE,_PE_LCD_RS
		RETURN
;--------------------------------------------------------------------
SetLCD_RS_High:
		BSF	LATE,_PE_LCD_RS
		RETURN
