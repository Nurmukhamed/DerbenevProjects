;--------------------------------------------------------------------
; Terminal Configuration mode (on SERIAL1)

;--------------------------------------------------------------------
Term1:
                        MOVLW   _CONFIG_MODE
                        MOVFF   WREG,CurrentOperationMode

                        CALL    SetCMD_OutputDeviceToSerial1

                        CALL    ModemSetTerminalTimeout    ;
                        CALL    ModemClearElapsedTime

; Display welcome message
                        MOVLW   HIGH    TerminalStartMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     TerminalStartMessage
                        MOVWF   TBLPTRL
                        CALL    CMD_DisplayMessage
                        CALL    CMD_FlushOut

                        CALL    VerifyIntEE_Checksum
                        BZ      TerminalMenu01a
; Display bad checksum message
                        MOVLW   HIGH    IntEE_BadChecksumMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     IntEE_BadChecksumMessage
                        MOVWF   TBLPTRL
                        CALL    CMD_DisplayMessage
                        CALL    CMD_FlushOut
TerminalMenu01a:
; Display LastError code (if available)
                        CALL    IntEE_Init
                        MOVLW   HIGH    _EEi_LastError
                        MOVWF   iEE_AddressH
                        MOVLW   LOW     _EEi_LastError
                        MOVWF   iEE_AddressL

                        CALL    IntEE_Read
                        MOVWF   ErrorCode
                        MOVF    ErrorCode,w
                        BZ      TerminalMenu01b         ; ErrorCode is 0x00, do not display
; show LastError Code (hex)
                        MOVLW   HIGH    LastErrorCodeMessage01
                        MOVWF   TBLPTRH
                        MOVLW   LOW     LastErrorCodeMessage01
                        MOVWF   TBLPTRL
                        CALL    CMD_DisplayMessage
; show Error code itself
                        MOVF    ErrorCode,w
                        CALL    CMD_DisplayHexValue
                        CALL    CMD_FlushOut
; show remaining text
                        MOVLW   HIGH    LastErrorCodeMessage02
                        MOVWF   TBLPTRH
                        MOVLW   LOW     LastErrorCodeMessage02
                        MOVWF   TBLPTRL
                        CALL    CMD_DisplayMessage
                        CALL    CMD_FlushOut
TerminalMenu01b:

Term1_01:
;                        CALL    SendInPromptToSEB_ToModem
; Display prompt
                        MOVLW   HIGH    PromptConfigMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     PromptConfigMessage
                        MOVWF   TBLPTRL
                        CALL    CMD_DisplayMessage
                        CALL    CMD_FlushOut

                        CALL    CMD_ReaderInit
                        CLRF    DelayVal01              ; memory location used for bigger delay for timeout

                        CALL    QuitCommandInit

                        CALL    ModemSetTerminalTimeout
                        CALL    ModemClearElapsedTime

Term1_02:
                        CLRWDT

                CALL    RX_TX1
;                CALL    RX_TX2
;                CALL    MRX_TX

                        CALL    RX1_QueueStatusEmpty
                        BZ      Term1_02t               ; empty queue
; we have data received
; reset time
                        CALL    ModemClearElapsedTime

                        CALL    GetByteFromRX1_Queue
;                CALL    QT2_SendCharModemResp
;                        CALL    CMD_SendChar

                CALL    CMD_ReaderProc
                BZ      Term1_02n
                        SUBLW   ESC
                        BZ      Term1_02_NC  ; ESC
Term1_02t:
                        INCF    DelayVal01,f
                        BTFSC   STATUS,Z
                        CALL    ModemIncTimeTimeoutCheck
                       BNZ     Term1_02         ;Term1_02_Ret    ; continue to wait
; timeout
                        BRA     Term1_QuitOnTimeout
;                        BRA     Term1_02_NC       ; Term1_02n
; EXIT
Term1_02_NC:
Term1_Ret:
                        RETURN
Term1_QuitOnTimeout:
                        MOVLW   HIGH    T_InactivityTimeoutMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     T_InactivityTimeoutMessage
                        MOVWF   TBLPTRL
                        CALL    CMD_DisplayMessage
                        CALL    CMD_FlushOut

                        BRA     Term1_Ret
; <CR> detected, new prompt
Term1_02n:
; check for Quit command
                        CALL    CheckQuitCommand
                        BZ      Term1_Ret
                        BRA     Term1_01
Term1_02_Ret:
                        BRA     Term1_02

