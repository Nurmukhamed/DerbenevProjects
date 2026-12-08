;--------------------------------------------------------------------
; SLM24xx modem support (parallel mode)
; Date: 2005-0820
;--------------------------------------------------------------------

;--------------------------------------------------------------------
; Used RAM locations:
; ModemData	EQU	BASERAM+0x00


;--------------------------------------------------------------------
; ??? PDN bit in Control Register
;--------------------------------------------------------------------
ResetModem:
		BSF	LATG,_MODEM_CS
		BSF	LATG,_MODEM_RD
		BSF	LATC,_SRAM_WE
; assert RESET (Active LOW)
		BCF	LATD,_MODEM_RESET
		GOTO	$+_NEXT_CMD_REL
		GOTO	$+_NEXT_CMD_REL
		GOTO	$+_NEXT_CMD_REL
		GOTO	$+_NEXT_CMD_REL
		GOTO	$+_NEXT_CMD_REL
; deactivate RESET
		BSF	LATD,_MODEM_RESET
		RETURN
;--------------------------------------------------------------------
; out: zero flag is set if we have data from the modem
CheckModemRx:
		CALL	CheckModemFIFO
		BCF	STATUS,Z
		BTFSS	ModemData,7	; RXE
		BSF	STATUS,Z
		RETURN

;--------------------------------------------------------------------
CheckModemFIFO:
; reprogram DATA port for INPUT
		BSF	TRISB,0xFF

		BSF	LATG,_MODEM_CS
		BSF	LATG,_MODEM_RD
		BSF	LATC,_SRAM_WE

; set PORTA to Digital output mode
		CLRF	LATA
		MOVLW	(1<<PCFG3)|(1<<PCFG2)|(1<<PCFG1)|(1<<PCFG0)
		MOVWF	ADCON1
		BCF	TRISA,_MODEM_A0
; set A0 bit
		BSF	LATA,_MODEM_A0
		NOP
; assert RD
		BSF	LATG,_MODEM_RD
		NOP
; read data (control register)
		MOVF	PORTB,W
; deactivate RD
		BSF	LATG,_MODEM_RD
; RXE=bit7, TXE=bit6 of Parallel Register 1 (A0=1)
		MOVWF	ModemData
		RETURN


;--------------------------------------------------------------------
