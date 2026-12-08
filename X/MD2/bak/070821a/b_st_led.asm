;--------------------------------------------------------------------
;StatusLED_State                EQU     BASERAM+0x2A
_BL_StatusLED_Off                  EQU     0x00
_BL_StatusLED_Connected            EQU     0x01
_BL_StatusLED_Ready                EQU     0x02
_BL_StatusLED_Ring                 EQU     0x03
_BL_StatusLED_Dialout              EQU     0x04
_BL_StatusLED_ReadyLocal           EQU     0x05
_BL_MaxStatusLED_State             EQU     0x06

;StatusLED_StatePrev            EQU     BASERAM+0x2B

;--------------------------------------------------------------------
BL_SetStatusLED_ReadyLocal:
                        MOVLW   _BL_StatusLED_ReadyLocal
                        MOVWF   StatusLED_State
                        BRA     BL_ProcessStatusLED

;--------------------------------------------------------------------
BL_ProcessStatusLED:
                        BRA     BL_UpdateStatusLED
;                       RETURN
;--------------------------------------------------------------------
BL_UpdateStatusLED_Init:
                        RCALL   BL_SetStatusLED_OnTimeout
                        BRA     BL_ClearStatusLED_ElapsedTime
;                       RETURN
;--------------------------------------------------------------------
; Sets timing value depending on StatusLED_State
BL_SetStatusLED_OffTimeout:
; check StatusLED_State range
                        MOVLW   _BL_MaxStatusLED_State
                        SUBWF   StatusLED_State,w
                        BC      BL_SetStatusLED_OnTimeout_Err      ; CommandNumber>=

                        MOVLW   HIGH    BL_StatusLED_OFF_Table
                        MOVWF   TBLPTRH
                        MOVLW   LOW     BL_StatusLED_OFF_Table
                        MOVWF   TBLPTRL
                        BRA     BL_SetStatusLED_OnTimeout01
;--------------------------------------------------------------------
; Sets timing value depending on StatusLED_State
BL_SetStatusLED_OnTimeout:
; check StatusLED_State range
                        MOVLW   _BL_MaxStatusLED_State
                        SUBWF   StatusLED_State,w
                        BC      BL_SetStatusLED_OnTimeout_Err      ; CommandNumber>=

                        MOVLW   HIGH    BL_StatusLED_ON_Table
                        MOVWF   TBLPTRH
                        MOVLW   LOW     BL_StatusLED_ON_Table
                        MOVWF   TBLPTRL
BL_SetStatusLED_OnTimeout01:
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
BL_SetStatusLED_OnTimeout_Err:
;                MOVLW   _StatusLED_StateOutOfRangeError
;                GOTO    CriticalError
                        RETURN

;--------------------------------------------------------------------
#if CLOCK==D'11059200'*d'4'          ; HSPLL
_BL_StatusLED_Unit100ms    EQU     0x40*D'4'
#else
#if CLOCK==D'11059200'
_BL_StatusLED_Unit100ms    EQU     0x40
#endif
#endif


BL_StatusLED_ON_Table:
; 0
                        DW      D'1'*_BL_StatusLED_Unit100ms
                        DB      0x00,0x00
; 1
                        DW      D'49'*_BL_StatusLED_Unit100ms
                        DB      0x00,0x00
; 2
                        DW      D'1'*_BL_StatusLED_Unit100ms
                        DB      0x00,0x00
; 3
                        DW      D'1'*_BL_StatusLED_Unit100ms
                        DB      0x00,0x00
; 4
                        DW      D'8'*_BL_StatusLED_Unit100ms
                        DB      0x00,0x00
; 5
                        DW      D'1'*_BL_StatusLED_Unit100ms
                        DB      0x00,0x00
;--------------------------------------------------------------------
BL_StatusLED_OFF_Table:
; 0
                        DW      0xFFFF
                        DB      0xFF,0x00
; 1
                        DW      D'1'*_BL_StatusLED_Unit100ms
                        DB      0x00,0x00
; 2
                        DW      D'49'*_BL_StatusLED_Unit100ms
                        DB      0x00,0x00
; 3
                        DW      D'1'*_BL_StatusLED_Unit100ms
                        DB      0x00,0x00
; 4
                        DW      D'8'*_BL_StatusLED_Unit100ms
                        DB      0x00,0x00
; 5
                        DW      D'25'*_BL_StatusLED_Unit100ms
                        DB      0x00,0x00
;--------------------------------------------------------------------
BL_UpdateStatusLED:
                        MOVF    StatusLED_StatePrev,w
                        SUBWF   StatusLED_State,w
                        BNZ     BL_UpdateStatusLED_01

                        RCALL   BL_IncStatusLED_ElapsedTime
                        RCALL   BL_StatusLED_TimeoutCheck
                        BZ      BL_ToggleStatusLED_T
                        RETURN
; force immediate update on status change
BL_UpdateStatusLED_01:
                        MOVFF   StatusLED_State,StatusLED_StatePrev
;--------------------------------------------------------------------
BL_ToggleStatusLED_T:
                        RCALL   BL_ClearStatusLED_ElapsedTime
                        BTG     LATA,_MODEM_STATUS_LED

                        BTFSS   LATA,_MODEM_STATUS_LED
                        RCALL   BL_SetStatusLED_OffTimeout
                        BTFSC   LATA,_MODEM_STATUS_LED
                        RCALL   BL_SetStatusLED_OnTimeout
                        RETURN
;--------------------------------------------------------------------
; Timing: 7 (including CALL)
BL_ClearStatusLED_ElapsedTime:
                        CLRF    StatusLED_ElapsedTimeG
                        CLRF    StatusLED_ElapsedTimeH
                        CLRF    StatusLED_ElapsedTimeL
                        RETURN

;--------------------------------------------------------------------
; Timing: 9 commands (incl. CALL)
BL_IncStatusLED_ElapsedTime:
                        INCFSZ  StatusLED_ElapsedTimeL,f
                        BRA     BL_StatusLED_IE0
                        INCFSZ  StatusLED_ElapsedTimeH,f
                        BRA     BL_IncStatusLED_ElapsedTimeRet
                        INCF    StatusLED_ElapsedTimeG,f
                        RETURN
BL_StatusLED_IE0:
                        BRA     BL_IncStatusLED_ElapsedTimeRet
BL_IncStatusLED_ElapsedTimeRet:
                        RETURN

;--------------------------------------------------------------------
; Fixed timing: 15 cycles (incl. CALL)
BL_StatusLED_TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare highest bytes
                        MOVF    StatusLED_TimeoutG,w            ;
                        SUBWF   StatusLED_ElapsedTimeG,w                ; W:=ElapsedTimeG-nn
                        BNZ     BL_StatusLED_TE_TimeoutG           ; ElapsedTimeH>SpecifiedTimeH
; Compare higher bytes
                        MOVF    StatusLED_TimeoutH,w            ;
                        SUBWF   StatusLED_ElapsedTimeH,w                ; W:=ElapsedTimeH-nn
                        BNZ     BL_StatusLED_TE_TimeoutL
; Compare lower bytes
                        MOVF    StatusLED_TimeoutL,W            ;
                        SUBWF   StatusLED_ElapsedTimeL,w                ;W:=ElapsedTimeL-nn
                        BNC     BL_StatusLED_TE_Exit
                        NOP
; If ElapsedTime>Timeout Value then we're here
BL_StatusLED_Timeout:
                        BSF     STATUS,Z
                        RETLW   0x00            ; Timeout has been reached
BL_StatusLED_TE_TimeoutG:
                        BRA     BL_StatusLED_TE_TimeoutG1
BL_StatusLED_TE_TimeoutG1:
                        NOP
BL_StatusLED_TE_TimeoutL:
                        NOP
                        BNC     BL_StatusLED_TE_Exit
                        NOP
                        BSF     STATUS,Z
                        RETLW   0x00            ; Timeout has been reached
BL_StatusLED_TE_Exit:
                        BCF     STATUS,Z        ; Timeout hasn't been reached
                        RETLW   0x01

