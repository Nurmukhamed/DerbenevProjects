;--------------------------------------------------------------------
;StatusLED_State                EQU     BASERAM+0x2A
_StatusLED_Off                  EQU     0x00
_StatusLED_Connected            EQU     0x01
_StatusLED_Ready                EQU     0x02
_StatusLED_Ring                 EQU     0x03
_StatusLED_Dialout              EQU     0x04
_StatusLED_ReadyLocal           EQU     0x05
_MaxStatusLED_State             EQU     0x06

;StatusLED_StatePrev            EQU     BASERAM+0x2B

;--------------------------------------------------------------------
SetStatusLED_ReadyLocal:
                        MOVLW   _StatusLED_ReadyLocal
                        MOVWF   StatusLED_State
                        BRA     ProcessStatusLED

;--------------------------------------------------------------------
ProcessStatusLED:
                        BRA     UpdateStatusLED
;                       RETURN
;--------------------------------------------------------------------
UpdateStatusLED_Init:
                        BSF     LATA,_MODEM_STATUS_LED
                        RCALL   SetStatusLED_OnTimeout
                        BRA     ClearStatusLED_ElapsedTime
;                       RETURN
;--------------------------------------------------------------------
; Sets timing value depending on StatusLED_State
SetStatusLED_OffTimeout:
; check StatusLED_State range
                        MOVLW   _MaxStatusLED_State
                        SUBWF   StatusLED_State,w
                        BC      SetStatusLED_OnTimeout_Err      ; CommandNumber>=

                        MOVLW   HIGH    StatusLED_OFF_Table
                        MOVWF   TBLPTRH
                        MOVLW   LOW     StatusLED_OFF_Table
                        MOVWF   TBLPTRL
                        BRA     SetStatusLED_OnTimeout01
;--------------------------------------------------------------------
; Sets timing value depending on StatusLED_State
SetStatusLED_OnTimeout:
; check StatusLED_State range
                        MOVLW   _MaxStatusLED_State
                        SUBWF   StatusLED_State,w
                        BC      SetStatusLED_OnTimeout_Err      ; CommandNumber>=

                        MOVLW   HIGH    StatusLED_ON_Table
                        MOVWF   TBLPTRH
                        MOVLW   LOW     StatusLED_ON_Table
                        MOVWF   TBLPTRL
SetStatusLED_OnTimeout01:
; *4 (StatusLED_ON_TableSize)
                        MOVF    StatusLED_State,w
                ADDWF   StatusLED_State,w
                ADDWF   StatusLED_State,w
                ADDWF   StatusLED_State,w
                        ADDWF   TBLPTRL,f
                        BTFSC   STATUS,C
                        INCF    TBLPTRH,f

; test - get table data
                        TBLRD   *+              ; get low byte of address from program memory
                        MOVF    TABLAT,w
                        MOVWF   StatusLED_TimeoutL

                        TBLRD   *+              ; get low byte of address from program memory
                        MOVF    TABLAT,w
                        MOVWF   StatusLED_TimeoutH

                        TBLRD   *+              ; get low byte of address from program memory
                        MOVF    TABLAT,w
                        MOVWF   StatusLED_TimeoutG
                        RETURN
;--------------------------------------------------------------------
SetStatusLED_OnTimeout_Err:
                MOVLW   _StatusLED_StateOutOfRangeError
                GOTO    CriticalError
;--------------------------------------------------------------------
_StatusLED_Unit100ms    EQU     0x40    ;(0x01D0/D'8')
StatusLED_ON_Table:
; 0
                        DW      D'1'*_StatusLED_Unit100ms
                        DB      0x00,0x00
; 1
                        DW      D'49'*_StatusLED_Unit100ms
                        DB      0x00,0x00
; 2
                        DW      D'1'*_StatusLED_Unit100ms
                        DB      0x00,0x00
; 3
                        DW      D'1'*_StatusLED_Unit100ms
                        DB      0x00,0x00
; 4
                        DW      D'8'*_StatusLED_Unit100ms
                        DB      0x00,0x00
; 5
                        DW      D'1'*_StatusLED_Unit100ms
                        DB      0x00,0x00
;--------------------------------------------------------------------
StatusLED_OFF_Table:
; 0
                        DW      0xFFFF
                        DB      0xFF,0x00
; 1
                        DW      D'1'*_StatusLED_Unit100ms
                        DB      0x00,0x00
; 2
                        DW      D'49'*_StatusLED_Unit100ms
                        DB      0x00,0x00
; 3
                        DW      D'1'*_StatusLED_Unit100ms
                        DB      0x00,0x00
; 4
                        DW      D'8'*_StatusLED_Unit100ms
                        DB      0x00,0x00
; 5
                        DW      D'25'*_StatusLED_Unit100ms
                        DB      0x00,0x00
;--------------------------------------------------------------------
UpdateStatusLED:
                        MOVF    StatusLED_StatePrev,w
                        SUBWF   StatusLED_State,w
                        BNZ     UpdateStatusLED_01

                        RCALL   IncStatusLED_ElapsedTime
                        RCALL   StatusLED_TimeoutCheck
                        BZ      ToggleStatusLED_T
                        RETURN
; force immediate update on status change
UpdateStatusLED_01:
                        MOVFF   StatusLED_State,StatusLED_StatePrev
;--------------------------------------------------------------------
ToggleStatusLED_T:
                        RCALL   ClearStatusLED_ElapsedTime
                        BTG     LATA,_MODEM_STATUS_LED

                        BTFSS   LATA,_MODEM_STATUS_LED
                        RCALL   SetStatusLED_OffTimeout
                        BTFSC   LATA,_MODEM_STATUS_LED
                        RCALL   SetStatusLED_OnTimeout
                        RETURN
;--------------------------------------------------------------------
; Timing: 7 (including CALL)
ClearStatusLED_ElapsedTime:
                        CLRF    StatusLED_ElapsedTimeG
                        CLRF    StatusLED_ElapsedTimeH
                        CLRF    StatusLED_ElapsedTimeL
                        RETURN

;--------------------------------------------------------------------
; Timing: 9 commands (incl. CALL)
IncStatusLED_ElapsedTime:
                        INCFSZ  StatusLED_ElapsedTimeL,f
                        BRA     StatusLED_IE0
                        INCFSZ  StatusLED_ElapsedTimeH,f
                        BRA     IncStatusLED_ElapsedTimeRet
                        INCF    StatusLED_ElapsedTimeG,f
                        RETURN
StatusLED_IE0:
                        BRA     IncStatusLED_ElapsedTimeRet
IncStatusLED_ElapsedTimeRet:
                        RETURN

;--------------------------------------------------------------------
; Fixed timing: 15 cycles (incl. CALL)
StatusLED_TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare highest bytes
                        MOVF    StatusLED_TimeoutG,w            ;
                        SUBWF   StatusLED_ElapsedTimeG,w                ; W:=ElapsedTimeG-nn
                        BNZ     StatusLED_TE_TimeoutG           ; ElapsedTimeH>SpecifiedTimeH
; Compare higher bytes
                        MOVF    StatusLED_TimeoutH,w            ;
                        SUBWF   StatusLED_ElapsedTimeH,w                ; W:=ElapsedTimeH-nn
                        BNZ     StatusLED_TE_TimeoutL
; Compare lower bytes
                        MOVF    StatusLED_TimeoutL,W            ;
                        SUBWF   StatusLED_ElapsedTimeL,w                ;W:=ElapsedTimeL-nn
                        BNC     StatusLED_TE_Exit
                        NOP
; If ElapsedTime>Timeout Value then we're here
StatusLED_Timeout:
                        BSF     STATUS,Z
                        RETLW   0x00            ; Timeout has been reached
StatusLED_TE_TimeoutG:
                        BRA     StatusLED_TE_TimeoutG1
StatusLED_TE_TimeoutG1:
                        NOP
StatusLED_TE_TimeoutL:
                        NOP
                        BNC     StatusLED_TE_Exit
                        NOP
                        BSF     STATUS,Z
                        RETLW   0x00            ; Timeout has been reached
StatusLED_TE_Exit:
                        BCF     STATUS,Z        ; Timeout hasn't been reached
                        RETLW   0x01

