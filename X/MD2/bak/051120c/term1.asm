;--------------------------------------------------------------------
; Terminal Configuration mode (on SERIAL1)

;--------------------------------------------------------------------
Term1:
                        CALL    SetCMD_OutputDeviceToSerial1
                        CALL    CMD_ReaderInit

                        CALL    ModemWaitRingTimeout    ; $$$
                        CALL    ModemClearElapsedTime
; Display welcome message
                        MOVLW   HIGH    TerminalStartMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     TerminalStartMessage
                        MOVWF   TBLPTRL
                        CALL    CMD_DisplayMessage

Term1_01:
;                        CALL    SendInPromptToSEB_ToModem
; Display prompt
                        MOVLW   HIGH    PromptLocalMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     PromptLocalMessage
                        MOVWF   TBLPTRL
                        CALL    CMD_DisplayMessage

#if 0
                        CALL    CMD_DisplayCRLF
                        MOVLW   '>'
                        CALL    CMD_SendChar
                        MOVLW   ' '
                        CALL    CMD_SendChar
#endif

;                CALL    SetCMD_OutputDeviceToSerial2   ; works
                CALL    CMD_ReaderInit


                        CALL    ModemSetConnectionTimeout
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
                       CALL    ModemIncTimeTimeoutCheck
                       BNZ     Term1_02         ;Term1_02_Ret    ; continue to wait
; timeout
                        BRA     Term1_02
; EXIT
Term1_02_NC:
                        RETURN
; <CR> detected, new prompt
Term1_02n:
                        BRA     Term1_01
Term1_02_Ret:
                        BRA     Term1_02
