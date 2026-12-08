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
; set PORTA to Digital output mode
		CLRF	LATA
		MOVLW	(1<<PCFG3)|(1<<PCFG2)|(1<<PCFG1)|(1<<PCFG0)
		MOVWF	ADCON1
; reprogram ports
		BCF	TRISG,_NOT_MODEM_RD
		BCF	TRISG,_NOT_MODEM_CS
		BCF	TRISC,_NOT_SRAM_WE
		BCF	TRISD,_NOT_MODEM_RESET

		BSF	LATG,_NOT_MODEM_CS
		BSF	LATG,_NOT_MODEM_RD
		BSF	LATC,_NOT_SRAM_WE
		BCF	TRISA,_MODEM_A0

; assert RESET (Active LOW)
		BCF	LATD,_NOT_MODEM_RESET
		GOTO	$+_NEXT_CMD_REL
		GOTO	$+_NEXT_CMD_REL
		GOTO	$+_NEXT_CMD_REL
		GOTO	$+_NEXT_CMD_REL
		GOTO	$+_NEXT_CMD_REL
; deactivate RESET
		BSF	LATD,_NOT_MODEM_RESET
		RETURN
;--------------------------------------------------------------------
; out: zero flag is set if we have no data from the modem
CheckModemRX:
		CALL	CheckModemFIFO
		BCF	STATUS,Z
		BTFSC	ModemData,5	; (!) Note: bit 7 is specified in the modem datasheet
		BSF	STATUS,Z
		RETURN

;--------------------------------------------------------------------
; out: zero flag is set if we have no data in the input modem buffer 
;  (to the modem) - which means that the modem can receive data from PIC
CheckModemTX:
		CALL	CheckModemFIFO
		BSF	STATUS,Z
		BTFSS	ModemData,6	; TXE
		BCF	STATUS,Z
		RETURN

;--------------------------------------------------------------------
; out: ModemData (RXE=bit7, TXE=bit6)
CheckModemFIFO:
; reprogram DATA port for INPUT
		MOVLW	0xFF
		MOVWF	TRISB

		BSF	LATG,_NOT_MODEM_CS
		BSF	LATG,_NOT_MODEM_RD
		BSF	LATC,_NOT_SRAM_WE

; set A0 bit
		BSF	LATA,_MODEM_A0
		NOP
; Activate CS
		BCF	LATG,_NOT_MODEM_CS

; assert RD
		BCF	LATG,_NOT_MODEM_RD
		NOP
; read data (control register)
		MOVF	PORTB,W
; deactivate RD
		BSF	LATG,_NOT_MODEM_RD
; Deactivate CS
		BSF	LATG,_NOT_MODEM_CS
; RXE=bit7, TXE=bit6 of Parallel Register 1 (A0=1)
		MOVWF	ModemData
		RETURN


;--------------------------------------------------------------------
; out: W=ModemData
ReadModemData:
; Reprogram Data port for INPUT
		MOVLW	0xFF
		MOVWF	TRISB
; Deactivate WR
		BSF	LATC,_NOT_SRAM_WE
; Deactivate CS
		BSF	LATG,_NOT_MODEM_CS
; Select Data register
		BCF	LATA,_MODEM_A0
; Activate CS (LOW)
		BCF	LATG,_NOT_MODEM_CS
; Activate RD (LOW)
		BCF	LATG,_NOT_MODEM_RD
; Wait for data
		NOP
; Read data
		MOVF	PORTB,w
		MOVWF	ModemData
; Deactivate RD
		BSF	LATG,_NOT_MODEM_RD
; Deactivate CS
		BSF	LATG,_NOT_MODEM_CS
		RETURN

;--------------------------------------------------------------------
; In: W=ModemData
WriteModemData:
; keep WREG
		MOVWF	ModemData
; Reprogram Data port for OUTPUT
		MOVLW	0x00
		MOVWF	TRISB
; Deactivate WR
		BSF	LATC,_NOT_SRAM_WE
; Deactivate CS
		BSF	LATG,_NOT_MODEM_CS
; Select Data register
		BCF	LATA,_MODEM_A0
; Activate CS (LOW)
		BCF	LATG,_NOT_MODEM_CS
; Set Data
		MOVF	ModemData,w
		MOVWF	LATB
		NOP
; Activate WR
		BCF	LATC,_NOT_SRAM_WE
		NOP
; Deactivate WR
		BSF	LATC,_NOT_SRAM_WE
; Deactivate CS
		BSF	LATG,_NOT_MODEM_CS
; Reprogram Data port for INPUT
		MOVLW	0xFF
		MOVWF	TRISB
; restore data
		MOVF	ModemData,w
		RETURN     

;--------------------------------------------------------------------
