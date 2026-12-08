; LCD: 20 chars * 4 lines
;
; LCD Module commands
;
;LINE1                   EQU             0x80   ; Set display to line 1 character 0
;LINE2                   EQU             0xC0   ; Set display to line 2 character 0
FUNCTION_SET            EQU             0x28   ; 4 bits, 2 lines, 5x7 Font 
DISP_ON                 EQU             0x0C   ; Display on
DISP_ON_C               EQU             0x0E   ; Display on, Cursor on
DISP_ON_B               EQU             0x0F   ; Display on, Cursor on, Blink cursor
DISP_OFF                EQU             0x08   ; Display off
DISP_CLR                EQU             0x01   ; Clear the Display
ENTRY_INC               EQU             0x06   ;
ENTRY_INC_S             EQU             0x07   ;
ENTRY_DEC               EQU             0x04   ;
ENTRY_DEC_S             EQU             0x05   ;
DD_RAM_ADDR             EQU             0x80   ; Least Significant 7-bit are for address
DD_RAM_UL               EQU             0x80   ; Upper Left coner of the Display
;

;--------------------------------------------------------------------
_LCD_UpArrow		EQU	'^'	;	B'11011001'	; 0xD9	; Up arrow symbol
;--------------------------------------------------------------------
; sets LCD screen current position (X:0..19, Y:0..3). X=0&Y=0 - Upper left corner
; in: LCD_X, LCD_Y
; out/mod: LCD_DDRAM_Address
LCD_GotoXY:
; range check
			MOVF	LCD_X,w
			SUBLW	D'19'
			BNC	LCD_GotoXY_Error
			MOVF	LCD_Y,w
			SUBLW	D'3'
			BNC	LCD_GotoXY_Error
; valid range, calculate DDRAM Address to set to
			MOVF	LCD_Y,f
			BNZ	LCD_GotoXY_L01
; Y=0, Addr=0x00
			CLRF	LCD_DDRAM_Address
			BRA	LCD_GotoXY_L0F
LCD_GotoXY_L01:
			MOVLW	0x01
			SUBWF	LCD_Y,w
			BNZ	LCD_GotoXY_L02
; Y=1, Addr=0x40
			MOVLW	0x40
			MOVWF	LCD_DDRAM_Address
			BRA	LCD_GotoXY_L0F
LCD_GotoXY_L02:
			MOVLW	0x02
			SUBWF	LCD_Y,w
			BNZ	LCD_GotoXY_L03
; Y=2, Addr=0x14
			MOVLW	0x14
			MOVWF	LCD_DDRAM_Address
			BRA	LCD_GotoXY_L0F
LCD_GotoXY_L03:
			MOVLW	0x03
			SUBWF	LCD_Y,w
			BNZ	LCD_GotoXY_L04
; Y=2, Addr=0x14
			MOVLW	0x54
			MOVWF	LCD_DDRAM_Address
			BRA	LCD_GotoXY_L0F
LCD_GotoXY_L04:
; $$$ Error - should not be here
LCD_GotoXY_L0F:
; add X position
			MOVF	LCD_X,w
			ADDWF	LCD_DDRAM_Address,f

			MOVF	LCD_DDRAM_Address,w
			CALL	SetLCD_DDRAM_Address
 			RETURN
LCD_GotoXY_Error:
			MOVLW	_LCD_XY_OutOfRange
			GOTO	CriticalErrorReboot

;--------------------------------------------------------------------
LCD_Init:
			BANKSEL	0
; init ports _PE_LCD_RS, _PE_LCD_RD_WR, _PE_LCD_E for output
		CLRF	TRISE

; initialization procedure as specified in LCD datasheet
		CALL	SetLCD_RS_Low
		CALL	SetLCD_E_Low
		CALL	SetLCD_RD_WR_Low

; FUNCTION SET
		CLRF	TRISD		; set port to OUT
		MOVLW	0x30
	SWAPF	WREG,w
		MOVWF	LATD
		CALL	LCD_Strobe
		CALL	Delay50mks	; at least 37 mks

; FUNCTION SET
		MOVLW	FUNCTION_SET		; 4-bit interface
		CALL	WriteDataToLCD_NWB
		CALL	Delay50mks 	; delay at least 37mks before continuing

		MOVLW	FUNCTION_SET		; 4-bit interface
		CALL	WriteDataToLCD_NWB
		CALL	Delay50mks 	; delay at least 37mks before continuing

		MOVLW	DISP_ON
		CALL	WriteDataToLCD_WB

		MOVLW	DISP_CLR
		CALL	WriteDataToLCD_WB

		MOVLW	ENTRY_INC
		CALL	WriteDataToLCD_WB

		MOVLW	DISP_ON		;DISP_ON_B
		CALL	WriteDataToLCD_WB
		RETURN

;*******************************************************************
;*SendChar - Sends character to LCD                                *
;*This routine splits the character into the upper and lower       * 
;*nibbles and sends them to the LCD, upper nibble first.           *
;*******************************************************************
; write data to DDRAM or CGRAM
PutCharToLCD:
		BANKSEL	0
		movwf   Char            ; Character to be sent is in W
		call    Wait_Busy       ; Wait for LCD to be ready

		BCF	LATE,_PE_LCD_RD_WR
		BSF	LATE,_PE_LCD_RS

		movf    Char,w          
		andlw   0xF0            ; Get upper nibble
		SWAPF	WREG,w

		MOVWF   LATD	      ; Send data to LCD

		CALL	LCD_Strobe

		swapf   Char,W
		andlw   0xF0            ; Get lower nibble
		SWAPF	WREG,w
		MOVWF   LATD	      ; Send data to LCD
		CALL	LCD_Strobe
		return

;--------------------------------------------------------------------
; IR write as internal operation
WriteDataToLCD_WB:
		movwf   Char            ; Character to be sent is in W
		call    Wait_Busy       ; Wait for LCD to be ready

		BCF	LATE,_PE_LCD_RD_WR
		BCF	LATE,_PE_LCD_RS

		movf    Char,w          
		andlw   0xF0            ; Get upper nibble
		SWAPF	WREG,w
		MOVWF   LATD	      ; Send data to LCD

		CALL	LCD_Strobe

		swapf   Char,W
		andlw   0xF0            ; Get lower nibble
		SWAPF	WREG,w
		MOVWF   LATD	      ; Send data to LCD
		CALL	LCD_Strobe
		return

;--------------------------------------------------------------------
; IR write as internal operation
WriteDataToLCD_NWB:
		BANKSEL	0
		movwf   Char            ; Character to be sent is in W

		movf    Char,w          
		andlw   0xF0            ; Get upper nibble
		SWAPF	WREG,w
		MOVWF   PORTD	      ; Send data to LCD

		BCF	LATE,_PE_LCD_RD_WR
		BCF	LATE,_PE_LCD_RS

		CALL	LCD_Strobe

		swapf   Char,W
		andlw   0xF0            ; Get lower nibble
		SWAPF	WREG,w
		MOVWF   PORTD	      ; Send data to LCD
		CALL	LCD_Strobe
		return

;*******************************************************************
;* This routine checks the busy flag, returns when not busy        *
;*  Affects:                                                       *
;*      Temp - Returned with busy/address                          *
;*******************************************************************
; out: LCD_Status: current LCD address
; used: Temp
Wait_Busy:
		BANKSEL	0
		BCF	LATE,_PE_LCD_RS
		BSF	LATE,_PE_LCD_RD_WR

		MOVLW   0x0F    ; Set port (bits 0..3) to input
		IORWF   TRISD,f ; Only set upper half of port
Wait_Busy1:
		CLRWDT
		BSF	LATE,_PE_LCD_E
		NOP
		SWAPF    PORTD, W	; Read upper nibble busy flag, DDRam address
		andlw   0xF0            ; Mask out lower nibble
		BCF	LATE,_PE_LCD_E
		movwf   Temp

		BSF	LATE,_PE_LCD_E
		NOP
		MOVFF   PORTD,WREG     ; Read lower nibble busy flag, DDRam address
		andlw   0x0F            ; Mask out upper nibble
		BCF	LATE,_PE_LCD_E

		iorwf   Temp,f          ; Combine nibbles
		btfsc   Temp,7         ; Check busy flag, high = busy
		goto    Wait_Busy1       ; If busy, check again

		BCF	LATE,_PE_LCD_RD_WR

		MOVLW   0xF0	; 
		ANDWF   TRISD,f	; Set Port (bits 0..3) for output

		MOVF	temp,w
		MOVWF	LCD_Status	; current address
		return

;--------------------------------------------------------------------
; in: wreg
SetLCD_CGRAM_Address:
		MOVWF	LCD_Addr
; $$$ range check 00..3F

		MOVF	LCD_Addr,w
		IORLW	40h

		CALL	WriteDataToLCD_WB

		RETURN
;--------------------------------------------------------------------
; in: wreg
SetLCD_DDRAM_Address:
		IORLW	0x80

		CALL	WriteDataToLCD_WB

		RETURN
;--------------------------------------------------------------------
; in: wreg: byte to write
LCD_WriteByteToDDRAM:
		CALL	WriteDataToLCD_WB
			
		RETURN

;--------------------------------------------------------------------
ClearScreen:
ClearDisplay:
		MOVLW	0x01
		CALL	WriteDataToLCD_WB
		RETURN

;--------------------------------------------------------------------
CursorAtHome:
		MOVLW	0x02
		CALL	WriteDataToLCD_WB
		RETURN
;--------------------------------------------------------------------
CursorLeft:
		MOVLW	0x10
		CALL	WriteDataToLCD_WB
		RETURN
;--------------------------------------------------------------------
CursorRight:
		MOVLW	0x14
		CALL	WriteDataToLCD_WB
		RETURN

;--------------------------------------------------------------------
LCD_Strobe:
		BSF	LATE,_PE_LCD_E
		NOP
		BCF	LATE,_PE_LCD_E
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
