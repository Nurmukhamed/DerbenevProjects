;--------------------------------------------------------------------
; Terminal Configuration mode (on SERIAL)

;--------------------------------------------------------------------
Term:
;                        CALL    SetCMD_OutputDeviceToSerial1

                        CALL    ME_SetTerminalTimeout    ;
                        CALL    ME_ClearElapsedTime

; Display welcome message
                        MOVLW   HIGH    TerminalStartMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     TerminalStartMessage
                        MOVWF   TBLPTRL
                        CALL    CMD_DisplayMessage

#if 0
                        CALL    VerifyIntEE_Checksum
                        BZ      TerminalMenu01a
; Display bad checksum message
                        MOVLW   HIGH    IntEE_BadChecksumMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     IntEE_BadChecksumMessage
                        MOVWF   TBLPTRL
                        CALL    CMD_DisplayMessage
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
; show remaining text
                        MOVLW   HIGH    LastErrorCodeMessage02
                        MOVWF   TBLPTRH
                        MOVLW   LOW     LastErrorCodeMessage02
                        MOVWF   TBLPTRL
                        CALL    CMD_DisplayMessage
TerminalMenu01b:
#endif


Term1_01:
;                        CALL    SendInPromptToSEB_ToModem
; Display prompt
                        MOVLW   HIGH    PromptLocalMessage
                        MOVWF   TBLPTRH
                        MOVLW   LOW     PromptLocalMessage
                        MOVWF   TBLPTRL
                        CALL    CMD_DisplayMessage

                        CALL    CMD_ReaderInit


                        CALL    ME_SetTerminalTimeout
                        CALL    ME_ClearElapsedTime

Term1_02:
                        CLRWDT

                CALL    RX_TX

                        CALL    RX_QueueStatusEmpty
                        BZ      Term1_02t               ; empty queue
; we have data received
; reset time
                        CALL    ME_ClearElapsedTime

                        CALL    GetByteFromRX_Queue

                CALL    CMD_ReaderProc
                BZ      Term1_02n
                        SUBLW   ESC
                        BZ      Term1_02_NC  ; ESC
Term1_02t:
                       CALL    ME_IncTimeTimeoutCheck
                       BNZ     Term1_02         ;Term1_02_Ret    ; continue to wait
; timeout
                        BRA     Term1_02_NC       ; Term1_02n
; EXIT
Term1_02_NC:
                        RETURN
; <CR> detected, new prompt
Term1_02n:
                        BRA     Term1_01
Term1_02_Ret:
                        BRA     Term1_02

;--------------------------------------------------------------------
TerminalStartMessage:
                        DB      CR,LF
                        DB      '>',' '
                        DB      'P','B'
                        DB      'X','X'
                        DB      'F','R'
                        DB      '1',' '
                        DB      'C','o'
                        DB      'n','f'
                        DB      'i','g'
                        DB      'u','r'
                        DB      'a','t'
                        DB      'i','o'
                        DB      'n',' '
                        DB      'm','e'
                        DB      'n','u'
                        DB      ' ','<'
                        DB      CR,LF
                        DB      0x00,0x00


;--------------------------------------------------------------------
; "<CR><LF>PBXXFR1> "
PromptLocalMessage:
                        DB      CR,LF
                        DB      'P','B'
                        DB      'X','X'
                        DB      'F','R'
                        DB      '1','>'
                        DB      ' ',0x00

