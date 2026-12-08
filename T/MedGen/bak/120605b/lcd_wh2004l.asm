;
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
LCD_Init:
; init ports _PE_LCD_RS, _PE_LCD_RD_WR, _PE_LCD_E for output
		BANKSEL	TRISE
		CLRF	TRISE
		BANKSEL	0x00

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
		CALL	Delay05ms	; at least 37 mks

; FUNCTION SET
		MOVLW	FUNCTION_SET		; 4-bit interface
		CALL	WriteDataToLCD_NWB
		CALL	Delay05ms 	; delay at least 37mks before continuing

		MOVLW	FUNCTION_SET		; 4-bit interface
		CALL	WriteDataToLCD_NWB
		CALL	Delay05ms 	; delay at least 37mks before continuing

		MOVLW	DISP_ON
		CALL	WriteDataToLCD_WB

		MOVLW	DISP_CLR
		CALL	WriteDataToLCD_WB

		MOVLW	ENTRY_INC
		CALL	WriteDataToLCD_WB

		MOVLW	DISP_ON_B
		CALL	WriteDataToLCD_WB
		RETURN

;*******************************************************************
;*SendChar - Sends character to LCD                                *
;*This routine splits the character into the upper and lower       * 
;*nibbles and sends them to the LCD, upper nibble first.           *
;*******************************************************************
; write data to DDRAM or CGRAM
PutCharToLCD:
		movwf   Char            ; Character to be sent is in W
		call    Wait_Busy       ; Wait for LCD to be ready
; CALL Delay05ms
		BANKSEL	LATE
		BCF	LATE,_PE_LCD_RD_WR
		BSF	LATE,_PE_LCD_RS

		movf    Char,w          
		andlw   0xF0            ; Get upper nibble
		SWAPF	WREG,w
		BANKSEL	LATD
		MOVWF   LATD	      ; Send data to LCD

		CALL	LCD_Strobe

		swapf   Char,W
		andlw   0xF0            ; Get lower nibble
		SWAPF	WREG,w
		BANKSEL	LATD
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
		BANKSEL	LATD
		MOVWF   LATD	      ; Send data to LCD

		CALL	LCD_Strobe

		swapf   Char,W
		andlw   0xF0            ; Get lower nibble
		SWAPF	WREG,w
		BANKSEL	LATD
		MOVWF   LATD	      ; Send data to LCD
		CALL	LCD_Strobe
		return

;--------------------------------------------------------------------
; IR write as internal operation
WriteDataToLCD_NWB:
	movwf   Char            ; Character to be sent is in W
;	call    Wait_Busy       ; Wait for LCD to be ready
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
Wait_Busy:
		BANKSEL	LATE
		BCF	LATE,_PE_LCD_RS
		BSF	LATE,_PE_LCD_RD_WR

		MOVLW   0x0F    ; Set port (bits 0..3) to input
		BANKSEL	TRISD
		IORWF   TRISD,f ; Only set upper half of port
Wait_Busy1:
		CLRWDT
		BANKSEL	LATE
		BSF	LATE,_PE_LCD_E
		NOP
		BANKSEL	PORTD
		SWAPF    PORTD, W	; Read upper nibble busy flag, DDRam address
		andlw   0xF0            ; Mask out lower nibble
		BANKSEL	LATE
		BCF	LATE,_PE_LCD_E
		BANKSEL	0x00
		movwf   Temp

		BANKSEL	LATE
		BSF	LATE,_PE_LCD_E
		NOP
		BANKSEL	PORTD
		MOVFF   PORTD,WREG     ; Read lower nibble busy flag, DDRam address
		andlw   0x0F            ; Mask out upper nibble
		BANKSEL	LATE
		BCF	LATE,_PE_LCD_E

		BANKSEL	0x00
		iorwf   Temp,f          ; Combine nibbles
		btfsc   Temp,7         ; Check busy flag, high = busy
		goto    Wait_Busy1       ; If busy, check again

		BANKSEL	LATE
		BCF	LATE,_PE_LCD_RD_WR

		MOVLW   0xF0	; 
		BANKSEL	TRISD
		ANDWF   TRISD,f	; Set Port (bits 0..3) for output

		BANKSEL	0x00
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
; in: wreg: byte to write
LCD_WriteByteToDDRAM:
		CALL	WriteDataToLCD_WB
			
		RETURN

;--------------------------------------------------------------------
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
		BANKSEL	LATE
		BSF	LATE,_PE_LCD_E
		NOP
		BCF	LATE,_PE_LCD_E
		BANKSEL	0x00
		RETURN

;--------------------------------------------------------------------
ResetE:
SetLCD_E_Low:
		BANKSEL	LATE
		BCF	LATE,_PE_LCD_E
		BANKSEL	0x00
		RETURN
;--------------------------------------------------------------------
SetE:
SetLCD_E_High:
		BANKSEL	LATE
		BSF	LATE,_PE_LCD_E
		BANKSEL	0x00
		RETURN
;--------------------------------------------------------------------
ResetRW:
SetLCD_RD_WR_Low:
		BANKSEL	LATE
		BCF	LATE,_PE_LCD_RD_WR
		BANKSEL	0x00
		RETURN
;--------------------------------------------------------------------
SetRW:
SetLCD_RD_WR_High:
		BANKSEL	LATE
		BSF	LATE,_PE_LCD_RD_WR
		BANKSEL	0x00
		RETURN
;--------------------------------------------------------------------
ResetRS:
SetLCD_RS_Low:
		BANKSEL	LATE
		BCF	LATE,_PE_LCD_RS
		BANKSEL	0x00
		RETURN
;--------------------------------------------------------------------
SetRS:
SetLCD_RS_High:
		BANKSEL	LATE
		BSF	LATE,_PE_LCD_RS
		BANKSEL	0x00
		RETURN
