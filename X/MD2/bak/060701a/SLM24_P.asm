;--------------------------------------------------------------------
; SLM24xx modem support (parallel mode)
; Date: 2005-0820
;--------------------------------------------------------------------

;--------------------------------------------------------------------
; Used RAM locations:
; ModemData     EQU     BASERAM+0x00


;--------------------------------------------------------------------
; SLM24xx Parallel Register 1 signals

; R/W - Receive FIFO almost full
;  RXF=0 if receive buffer contains less then 10 bytes
_MDM_PR1_RXF    EQU     0x7     

; R/W - Transmit FIFO empty
;  TXE=1 if tramsmit FIFO contains two or fewer bytes
_MDM_PR1_TXE    EQU     0x6


; R - Receive FIFO empty - REM=1 if receive FIFO is empty
_MDM_PR1_REM    EQU     0x5

; R/W - Interrupt Mask
;  0 = INT pin triggered on rising edge of RXF or TXE only.
;  1 = INT pin triggered on rising edge of RXF, TXE or INT (bit 3 below).
_MDM_PR1_INTM   EQU     0x4

; R/W - Interrupt
;  0 = No interrupt.
;  1 = Interrupt triggered
_MDM_PR1_INT    EQU     0x3

; R/W - ESC
; 
_MDM_PR1_ESC    EQU     0x2

; R/W - ~RTS (Active LOW) - Request-to-Send.
_MDM_PR1_RTS    EQU     0x1

; R - ~CTS (Active LOW) - Clear-to-Send.
_MDM_PR1_CTS    EQU     0x0


;--------------------------------------------------------------------
; ??? PDN bit in Control Register
;--------------------------------------------------------------------
ResetModem:
        BCF     INTCON,GIE
; Deactivate SRAM CS
                BCF     LATC,_NOT_SRAM_OE
                BCF     LATC,_NOT_SRAM_CS
                BSF     LATC,_NOT_SRAM_CS
                BSF     LATC,_NOT_SRAM_OE
; program LED port bits, reset modem LEDs
                BCF     LATD,_MODEM_RX_LED
                BCF     TRISD,_MODEM_RX_LED
                BCF     LATD,_MODEM_TX_LED
                BCF     TRISD,_MODEM_TX_LED
; set PORTA to Digital output mode
                CLRF    LATA
                MOVLW   (1<<PCFG3)|(1<<PCFG2)|(1<<PCFG1)|(1<<PCFG0)
                MOVWF   ADCON1
; reprogram ports
                BCF     TRISG,_NOT_MODEM_RD
                BCF     TRISG,_NOT_MODEM_CS
                BCF     TRISC,_NOT_SRAM_WE
                BCF     TRISD,_NOT_MODEM_RESET

                BSF     LATG,_NOT_MODEM_CS
                BSF     LATG,_NOT_MODEM_RD
                BSF     LATC,_NOT_SRAM_WE
                BCF     TRISA,_MODEM_A0

; assert RESET (Active LOW)
                BCF     LATD,_NOT_MODEM_RESET
                GOTO    $+_NEXT_CMD_REL
                GOTO    $+_NEXT_CMD_REL
                GOTO    $+_NEXT_CMD_REL
                GOTO    $+_NEXT_CMD_REL
                GOTO    $+_NEXT_CMD_REL
; deactivate RESET
                BSF     LATD,_NOT_MODEM_RESET
        BSF     INTCON,GIE
                RETURN
;--------------------------------------------------------------------
; out: zero flag is set if we have no data from the modem
CheckModemRX:
                CALL    CheckModemFIFO
                BCF     STATUS,Z
                BTFSC   ModemData,_MDM_PR1_REM
                BSF     STATUS,Z        ; Receive FIFO is empty (no data received from the modem)
                RETURN

;--------------------------------------------------------------------
; out: zero flag is set if we have no data in the input modem buffer 
;  (to the modem) - which means that the modem can receive data from PIC
CheckModemTX:
                CALL    CheckModemFIFO
                BSF     STATUS,Z
                BTFSS   ModemData,_MDM_PR1_TXE  ; TXE
                BCF     STATUS,Z
                RETURN

;--------------------------------------------------------------------
; out: ModemData (RXE=bit7, TXE=bit6)
CheckModemFIFO:
        BCF     INTCON,GIE
; Deactivate SRAM CS
                BCF     LATC,_NOT_SRAM_OE
                BCF     LATC,_NOT_SRAM_CS
                BSF     LATC,_NOT_SRAM_CS
                BSF     LATC,_NOT_SRAM_OE
; reprogram DATA port for INPUT
                MOVLW   0xFF
                MOVWF   TRISB

                BSF     LATG,_NOT_MODEM_CS
                BSF     LATG,_NOT_MODEM_RD
                BSF     LATC,_NOT_SRAM_WE

; set A0 bit
                BSF     LATA,_MODEM_A0
                NOP
; Activate CS
                BCF     LATG,_NOT_MODEM_CS

; assert RD
                BCF     LATG,_NOT_MODEM_RD
                NOP
                NOP
; read data (control register)
                MOVF    PORTB,W
; deactivate RD
                BSF     LATG,_NOT_MODEM_RD
; Deactivate CS
                BSF     LATG,_NOT_MODEM_CS
; RXE=bit7, TXE=bit6 of Parallel Register 1 (A0=1)
                MOVWF   ModemData
        BSF     INTCON,GIE
                RETURN


;--------------------------------------------------------------------
; out: W=ModemData
ReadModemData:
                CALL    ActivateModemRX_LED
        BCF     INTCON,GIE
; Deactivate SRAM CS
                BCF     LATC,_NOT_SRAM_OE
                BCF     LATC,_NOT_SRAM_CS
                BSF     LATC,_NOT_SRAM_CS
                BSF     LATC,_NOT_SRAM_OE
; Reprogram Data port for INPUT
                MOVLW   0xFF
                MOVWF   TRISB
; Deactivate WR
                BSF     LATC,_NOT_SRAM_WE
; Deactivate CS
                BSF     LATG,_NOT_MODEM_CS
; Select Data register
                BCF     LATA,_MODEM_A0
; Activate CS (LOW)
                BCF     LATG,_NOT_MODEM_CS
; Activate RD (LOW)
                BCF     LATG,_NOT_MODEM_RD
; Wait for data
                NOP
                NOP
; Read data
                MOVF    PORTB,w
                MOVWF   ModemData
; Deactivate RD
                BSF     LATG,_NOT_MODEM_RD
; Deactivate CS
                BSF     LATG,_NOT_MODEM_CS
        BSF     INTCON,GIE
                CALL    DeactivateModemRX_LED
                RETURN

;--------------------------------------------------------------------
; In: W=ModemData
WriteModemData:
                CALL    ActivateModemTX_LED
        BCF     INTCON,GIE
; keep WREG
                MOVWF   ModemData
; Deactivate SRAM CS
                BCF     LATC,_NOT_SRAM_OE
                BCF     LATC,_NOT_SRAM_CS
                BSF     LATC,_NOT_SRAM_CS
                BSF     LATC,_NOT_SRAM_OE
; Reprogram Data port for OUTPUT
                MOVLW   0x00
                MOVWF   TRISB
; Deactivate WR
                BSF     LATC,_NOT_SRAM_WE
; Deactivate CS
                BSF     LATG,_NOT_MODEM_CS
; Select Data register
                BCF     LATA,_MODEM_A0
; Activate CS (LOW)
                BCF     LATG,_NOT_MODEM_CS
; Set Data
                NOP
                MOVF    ModemData,w
                MOVWF   LATB
                NOP
; Activate WR
                BCF     LATC,_NOT_SRAM_WE
                NOP
; Deactivate WR
                BSF     LATC,_NOT_SRAM_WE
                NOP
; Deactivate CS
                BSF     LATG,_NOT_MODEM_CS
; Reprogram Data port for INPUT
                MOVLW   0xFF
                MOVWF   TRISB
        BSF     INTCON,GIE
                CALL    DeactivateModemTX_LED
; restore data
                MOVF    ModemData,w
                RETURN     

;--------------------------------------------------------------------
ActivateModemRX_LED:
                BSF     LATD,_MODEM_RX_LED
                RETURN
;--------------------------------------------------------------------
DeactivateModemRX_LED:
                BCF     LATD,_MODEM_RX_LED
                RETURN
;--------------------------------------------------------------------
ActivateModemTX_LED:
                BSF     LATD,_MODEM_TX_LED
                RETURN
;--------------------------------------------------------------------
DeactivateModemTX_LED:
                BCF     LATD,_MODEM_TX_LED
                RETURN
;--------------------------------------------------------------------
