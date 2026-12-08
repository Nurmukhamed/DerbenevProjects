;--------------------------------------------------------------------
; Terminal Configuration mode (on SERIAL)

;--------------------------------------------------------------------
Terminal:
;                        CALL    SetCMD_OutputDeviceToSerial1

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


; long timeout (about 300 seconds)
                        CALL    ME_SetTerminalTimeout300    ;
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
_TerminalTimeout                EQU     D'15000'                ;
_TerminalTimeoutG               EQU     0x05
ME_SetTerminalTimeout:
                        MOVLW   _TerminalTimeoutG
                        MOVWF   ME_TimeoutG
                        MOVLW   HIGH    _TerminalTimeout
                        MOVWF   ME_TimeoutH
                        MOVLW   LOW     _TerminalTimeout
                        MOVWF   ME_TimeoutL
                        RETURN
;--------------------------------------------------------------------
_TerminalTimeout300             EQU     0xFFFF                ; max.timeout (300sec???)
_TerminalTimeout300G            EQU     0xFF
ME_SetTerminalTimeout300:
                        MOVLW   _TerminalTimeout300G
                        MOVWF   ME_TimeoutG
                        MOVLW   HIGH    _TerminalTimeout300
                        MOVWF   ME_TimeoutH
                        MOVLW   LOW     _TerminalTimeout300
                        MOVWF   ME_TimeoutL
                        RETURN
;--------------------------------------------------------------------
; Timing: 7 (including CALL)
ME_ClearElapsedTime:
                        CLRF    ME_ElapsedTimeG
                        CLRF    ME_ElapsedTimeH
                        CLRF    ME_ElapsedTimeL
                        RETURN

;--------------------------------------------------------------------
; Timing: 9 commands (incl. CALL)
ME_IncElapsedTime:
                        INCFSZ  ME_ElapsedTimeL,f
                        BRA     ME_IE0
                        INCFSZ  ME_ElapsedTimeH,f
                        BRA     ME_IncElapsedTimeRet
                        INCF    ME_ElapsedTimeG,f
                        RETURN
ME_IE0:
                        BRA     ME_IncElapsedTimeRet
ME_IncElapsedTimeRet:
                        RETURN
;--------------------------------------------------------------------
ME_IncTimeTimeoutCheck:
                        RCALL   ME_IncElapsedTime
;                       BRA     ME_TimeoutCheck
;--------------------------------------------------------------------
; Fixed timing: 15 cycles (incl. CALL)
ME_TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare highest bytes
                        MOVF    ME_TimeoutG,w           ;
                        SUBWF   ME_ElapsedTimeG,w               ; W:=ElapsedTimeG-nn
                        BNZ     ME_TE_TimeoutG          ; ElapsedTimeH>SpecifiedTimeH
; Compare higher bytes
                        MOVF    ME_TimeoutH,w           ;
                        SUBWF   ME_ElapsedTimeH,w               ; W:=ElapsedTimeH-nn
                        BNZ     ME_TE_TimeoutL
; Compare lower bytes
                        MOVF    ME_TimeoutL,W           ;
                        SUBWF   ME_ElapsedTimeL,w               ;W:=ElapsedTimeL-nn
                        BNC     ME_TE_Exit
                        NOP
; If ElapsedTime>Timeout Value then we're here
ME_Timeout:
                        BSF     STATUS,Z
                        RETLW   0x00            ; Timeout has been reached
ME_TE_TimeoutG:
                        BRA     ME_TE_TimeoutG1
ME_TE_TimeoutG1:
                        NOP
ME_TE_TimeoutL:
                        NOP
                        BNC     ME_TE_Exit
                        NOP
                        BSF     STATUS,Z
                        RETLW   0x00            ; Timeout has been reached
ME_TE_Exit:
                        BCF     STATUS,Z        ; Timeout hasn't been reached
                        RETLW   0x01

;--------------------------------------------------------------------
; change register of English letters to uppercase
; in: W
; out:W
ToUpper:
                        MOVWF   temp
                        MOVLW   'a'
                        SUBWF   temp,w
                        BNC     ToUpperErr
                        MOVLW   'z'+1
                        SUBWF   temp,w
                        BC      ToUpperErr
                        MOVLW   'a'-'A'
                        SUBWF   temp,w
                        RETURN
; no change otherwise
ToUpperErr:
                        MOVF    temp,w
                        RETURN

;--------------------------------------------------------------------
TerminalStartMessage:
                        DB      CR,LF
                        DB      '>',' '
                        DB      'L','O'
                        DB      'G','T'
                        DB      'E','R'
                        DB      'M',' '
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
; "<CR><LF>LOGTERM> "
PromptLocalMessage:
                        DB      CR,LF
                        DB      'L','O'
                        DB      'G','T'
                        DB      'E','R'
                        DB      'M','>'
                        DB      ' ',0x00

