;
;
; LCD Module commands
;
LINE1                   EQU             0x080   ; Set display to line 1 character 0
LINE2                   EQU             0x0C0   ; Set display to line 2 character 0
FUNCTION_SET            EQU             0x028   ; 4 bits, 2 lines, 5x7 Font 
DISP_ON                 EQU             0x00C   ; Display on
DISP_ON_C               EQU             0x00E   ; Display on, Cursor on
DISP_ON_B               EQU             0x00F   ; Display on, Cursor on, Blink cursor
DISP_OFF                EQU             0x008   ; Display off
CLR_DISP                EQU             0x001   ; Clear the Display
ENTRY_INC               EQU             0x006   ;
ENTRY_INC_S             EQU             0x007   ;
ENTRY_DEC               EQU             0x004   ;
ENTRY_DEC_S             EQU             0x005   ;
DD_RAM_ADDR             EQU             0x080   ; Least Significant 7-bit are for address
DD_RAM_UL               EQU             0x080   ; Upper Left coner of the Display
;

;--------------------------------------------------------------------
LCD_Init:
; init ports _PE_LCD_RS, _PE_LCD_RD_WR, _PE_LCD_E for output
		CLRF	TRISE

; initialization procedure as specified in LCD datasheet
		CALL	SetLCD_RS_Low
		CALL	SetLCD_E_Low
		CALL	SetLCD_RD_WR_Low

		CLRF	TRISD		; set port to OUT
		MOVLW	0x30
		MOVWF	LATD
		CALL	LCD_Strobe
		CALL	Delay05ms	; at least 4.1 ms

;		MOVLW	0x30
;		MOVWF	LATD
		CALL	LCD_Strobe
		CALL	Delay05ms	; at least 100mks

;		MOVLW	0x30
;		MOVWF	LATD
		CALL	LCD_Strobe
		CALL	Delay05ms	; at least 100mks

		MOVLW	0x20		; 4-bit interface
		MOVWF	LATD
		CALL	LCD_Strobe
		CALL	Delay05ms 	; delay at least 100mks before continuing

		MOVLW	FUNCTION_SET		; 4-bit interface
		ANDLW	0xF0
		MOVWF	LATD
		CALL	LCD_Strobe
		MOVLW	FUNCTION_SET		; 4-bit interface
		SWAPF	WREG,w
		ANDLW	0xF0
		MOVWF	LATD
		CALL	LCD_Strobe

		CALL	Wait_Busy
;;		CALL	Delay05ms 	; delay at least 100mks before continuing

		MOVLW	DISP_OFF		; 4-bit interface
		ANDLW	0xF0
		MOVWF	LATD
		CALL	LCD_Strobe
		MOVLW	DISP_OFF		; 4-bit interface
		SWAPF	WREG,w
		ANDLW	0xF0
		MOVWF	LATD
		CALL	LCD_Strobe
;		CALL	Delay05ms 	; delay at least 100mks before continuing
		CALL	Wait_Busy

		MOVLW	CLR_DISP		; 4-bit interface
		ANDLW	0xF0
		MOVWF	LATD
		CALL	LCD_Strobe
		MOVLW	CLR_DISP		; 4-bit interface
		SWAPF	WREG,w
		ANDLW	0xF0
		MOVWF	LATD
		CALL	LCD_Strobe
;		CALL	Delay05ms 	; delay at least 100mks before continuing
		CALL	Wait_Busy

		MOVLW	ENTRY_INC		; 4-bit interface
		ANDLW	0xF0
		MOVWF	LATD
		CALL	LCD_Strobe
		MOVLW	ENTRY_INC		; 4-bit interface
		SWAPF	WREG,w
		ANDLW	0xF0
		MOVWF	LATD
		CALL	LCD_Strobe
		CALL	Wait_Busy


; LCD module is now initialized
		MOVLW	DISP_ON_B		; 4-bit interface
		ANDLW	0xF0
		MOVWF	LATD
		CALL	LCD_Strobe
		MOVLW	DISP_ON_B		; 4-bit interface
		SWAPF	WREG,w
		ANDLW	0xF0
		MOVWF	LATD
		CALL	LCD_Strobe
		CALL	Wait_Busy

		RETURN

;*******************************************************************
;*SendChar - Sends character to LCD                                *
;*This routine splits the character into the upper and lower       * 
;*nibbles and sends them to the LCD, upper nibble first.           *
;*******************************************************************
; write data to DDRAM or CGRAM
PutChar2LCD:
	movwf   Char            ; Character to be sent is in W
	call    Wait_Busy       ; Wait for LCD to be ready
	movf    Char,w          
	andlw   0xF0            ; Get upper nibble
	MOVWF   PORTD	      ; Send data to LCD
;	bcf     LCD_CNTL, R_W   ; Set LCD to write
		BCF	LATE,_PE_LCD_RD_WR
;	bsf     LCD_CNTL, RS    ; Set LCD to data mode
		BSF	LATE,_PE_LCD_RS
	CALL	LCD_Strobe

	swapf   Char,W
	andlw   0xF0            ; Get lower nibble
	MOVWF   PORTD	      ; Send data to LCD
	CALL	LCD_Strobe
	return

;--------------------------------------------------------------------
; IR write as internal operation
WriteDataToLCD:
	movwf   Char            ; Character to be sent is in W
	call    Wait_Busy       ; Wait for LCD to be ready
	movf    Char,w          
	andlw   0xF0            ; Get upper nibble
	MOVWF   PORTD	      ; Send data to LCD
		BCF	LATE,_PE_LCD_RD_WR
		BCF	LATE,_PE_LCD_RS
	CALL	LCD_Strobe

	swapf   Char,W
	andlw   0xF0            ; Get lower nibble
	MOVWF   PORTD	      ; Send data to LCD
	CALL	LCD_Strobe
	return

;*******************************************************************
;* This routine checks the busy flag, returns when not busy        *
;*  Affects:                                                       *
;*      Temp - Returned with busy/address                          *
;*******************************************************************
;
Wait_Busy:
	movlw   0xf0            ; Set port to input
	iorwf   TRISD,W ; Only set upper half of port
	movwf   TRISD
		BCF	LATE,_PE_LCD_RS
		BSF	LATE,_PE_LCD_RD_WR

	BSF	LATE,_PE_LCD_E
	NOP
	movf    PORTD, W     ; Read upper nibble busy flag, DDRam address
		BCF	LATE,_PE_LCD_E
	andlw   0xF0            ; Mask out lower nibble
	movwf   Temp

		BSF	LATE,_PE_LCD_E
	NOP
	swapf   PORTD, w     ; Read lower nibble busy flag, DDRam address
		BCF	LATE,_PE_LCD_E
	andlw   0x0F            ; Mask out upper nibble
	iorwf   Temp,W          ; Combine nibbles
	btfsc   Temp, 7         ; Check busy flag, high = busy
	goto    Wait_Busy       ; If busy, check again
;	bcf     LCD_CNTL, R_W        
		BCF	LATE,_PE_LCD_RD_WR
	movlw   0x0F
	andwf   TRISD,W
	movwf   TRISD   ; Set Port for output
	return
;
;*******************************************************************
;* This routine checks the busy flag, returns ff if busy 00 if not *
;* busy.  Temp will contain the current address.                   *
;*                                                                 *
;*  Affects:                                                       *
;*      Temp - Returned with busy/address                          *
;*******************************************************************
;
Check_Busy:
		MOVLW	0xFF
		MOVWF   TRISD
; Set LCD for Command mode
		BCF	LATE,_PE_LCD_RS
		BSF	LATE,_PE_LCD_RD_WR

		BSF	LATE,_PE_LCD_E
		NOP
		movf    PORTD, W     ; Read upper nibble busy flag, DDRam address
		BCF	LATE,_PE_LCD_E

		andlw   0xF0            ; Mask out lower nibble
		movwf   Temp

		BSF	LATE,_PE_LCD_E
		NOP
		swapf   PORTD, w     ; Read lower nibble busy flag, DDRam address
		BCF	LATE,_PE_LCD_E

		andlw   0x0F            ; Mask out upper nibble
		iorwf   Temp,W          ; Combine nibbles
		btfsc   Temp, 7         ; Check busy flag, high = busy
		goto    Busy_Exit       ; If busy exit with busy flag set

		BCF	LATE,_PE_LCD_RD_WR
		movlw   0x0F
		andwf   TRISD,W
		movwf   TRISD   ; Set Port for output
		BSF	STATUS,Z
		RETLW	0x00

Busy_Exit:
		BCF	LATE,_PE_LCD_RD_WR

		MOVLW	0x00
		MOVWF   TRISD   ; Set Port for output
		BCF	STATUS,Z
		RETLW	0xFF

;--------------------------------------------------------------------
; in: wreg
SetLCD_CGRAM_Address:
		MOVWF	LCD_Addr
; $$$ range check 00..3F
SetLCD_CGRAM_Address01:
		CALL	Check_Busy
		BNZ	SetLCD_CGRAM_Address01

		MOVF	LCD_Addr,w
		IORLW	40h

		CALL	WriteDataToLCD

		RETURN
;--------------------------------------------------------------------
; in: wreg: byte to write
LCD_WriteByteToDDRAM:
		MOVWF	LCD_Data
		CALL	Wait_Busy

		MOVF	LCD_Data,w
		CALL	WriteDataToLCD
			
		RETURN

;--------------------------------------------------------------------
ClearDisplay:
		RETURN

;--------------------------------------------------------------------
CursorAtHome:
		CALL	Wait_Busy

		MOVLW	0x02
		CALL	WriteDataToLCD
		RETURN
;--------------------------------------------------------------------
CursorLeft:
		CALL	Wait_Busy

		MOVLW	0x10
		CALL	WriteDataToLCD
		RETURN
;--------------------------------------------------------------------
CursorRight:
		CALL	Wait_Busy

		MOVLW	0x14
		CALL	WriteDataToLCD
		RETURN

;--------------------------------------------------------------------
LCD_Strobe:
		BSF	LATE,_PE_LCD_E
		NOP
		BCF	LATE,_PE_LCD_E
		RETURN

;--------------------------------------------------------------------
ResetE:
SetLCD_E_Low:
		BCF	LATE,_PE_LCD_E
		RETURN
;--------------------------------------------------------------------
SetE:
SetLCD_E_High:
		BSF	LATE,_PE_LCD_E
		RETURN
;--------------------------------------------------------------------
ResetRW:
SetLCD_RD_WR_Low:
		BCF	LATE,_PE_LCD_RD_WR
		RETURN
;--------------------------------------------------------------------
SetRW:
SetLCD_RD_WR_High:
		BSF	LATE,_PE_LCD_RD_WR
		RETURN
;--------------------------------------------------------------------
ResetRS:
SetLCD_RS_Low:
		BCF	LATE,_PE_LCD_RS
		RETURN
;--------------------------------------------------------------------
SetRS:
SetLCD_RS_High:
		BSF	LATE,_PE_LCD_RS
		RETURN
