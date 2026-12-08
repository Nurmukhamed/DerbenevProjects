;--------------------------------------------------------------------
_StatusLED_Unit100ms       EQU     0x00E8

;--------------------------------------------------------------------
SetStatusLED_To_Off:
				MOVLW	0x00
				MOVWF	StatusLED_State
				RETURN
;--------------------------------------------------------------------
SetStatusLED_To_Ready:
				MOVLW	0x05
				MOVWF	StatusLED_State
				RETURN

;--------------------------------------------------------------------
SetStatusLED_To_Alarm:
				MOVLW	0x06
				MOVWF	StatusLED_State
				RETURN

;--------------------------------------------------------------------
ProcessStatusLED_Init:
			CALL	SetStatusLED_To_Off

			INCF	StatusLED_State,w
			MOVWF	StatusLED_StatePrev
			BRA	UpdateStatusLED_Init

;--------------------------------------------------------------------
ProcessStatusLED:
                        BRA     UpdateStatusLED
;                       RETURN
;--------------------------------------------------------------------
UpdateStatusLED_Init:
                        RCALL   SetStatusLED_OnTimeout
                        BRA     ClearStatusLED_ElapsedTime
;                       RETURN
;--------------------------------------------------------------------
; Sets timing value depending on StatusLED_State
SetStatusLED_OffTimeout:
; check StatusLED_State range
                        MOVLW   _NumberOfStatusLED_States
                        SUBWF   StatusLED_State,w
                        BC      SetStatusLED_OnTimeout_Err ; CommandNumber>=

                        MOVLW   HIGH    StatusLED_OFF_Table
                        MOVWF   TBLPTRH
                        MOVLW   LOW     StatusLED_OFF_Table
                        MOVWF   TBLPTRL
                        BRA     SetStatusLED_OnTimeout01
;--------------------------------------------------------------------
; Sets timing value depending on StatusLED_State
SetStatusLED_OnTimeout:
; check StatusLED_State range
                        MOVLW   _NumberOfStatusLED_States
                        SUBWF   StatusLED_State,w
                        BC      SetStatusLED_OnTimeout_Err ; CommandNumber>=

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
	                GOTO    CriticalErrorHalt
;--------------------------------------------------------------------
StatusLED_ON_Table:
; 0
                        DW      D'1'*_StatusLED_Unit100ms
                        DB      0x00,0x00
; 1
                        DW      D'49'*_StatusLED_Unit100ms
                        DB      0x00,0x00
; 2
                        DW      D'5'*_StatusLED_Unit100ms
                        DB      0x00,0x00
; 3
                        DW      D'1'*_StatusLED_Unit100ms
                        DB      0x00,0x00
; 4
                        DW      D'50'*_StatusLED_Unit100ms
                        DB      0x00,0x00
; 5
                        DW      D'1'*_StatusLED_Unit100ms
                        DB      0x00,0x00
; 6
                        DW      D'2'*_StatusLED_Unit100ms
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
                        DW      D'5'*_StatusLED_Unit100ms
                        DB      0x00,0x00
; 3
                        DW      D'1'*_StatusLED_Unit100ms
                        DB      0x00,0x00
; 4
                        DW      D'10'*_StatusLED_Unit100ms
                        DB      0x00,0x00
; 5
                        DW      D'50'*_StatusLED_Unit100ms
                        DB      0x00,0x00
; 6
                        DW      D'2'*_StatusLED_Unit100ms
                        DB      0x00,0x00
StatusLED_OFF_TableEnd:
_NumberOfStatusLED_States	EQU	(StatusLED_OFF_TableEnd-StatusLED_OFF_Table)/_NEXT_CMD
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
                        BTG     LATC,_PC_STATUS_LED

                        BTFSS   LATC,_PC_STATUS_LED
                        RCALL   SetStatusLED_OffTimeout
                        BTFSC   LATC,_PC_STATUS_LED
                        RCALL   SetStatusLED_OnTimeout
                        RETURN
;--------------------------------------------------------------------
StatusLED_ON:
                        BSF     LATC,_PC_STATUS_LED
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
                        MOVF    StatusLED_TimeoutG,w               ;
                        SUBWF   StatusLED_ElapsedTimeG,w           ; W:=ElapsedTimeG-nn
                        BNZ     StatusLED_TE_TimeoutG              ; ElapsedTimeH>SpecifiedTimeH
; Compare higher bytes
                        MOVF    StatusLED_TimeoutH,w               ;
                        SUBWF   StatusLED_ElapsedTimeH,w           ; W:=ElapsedTimeH-nn
                        BNZ     StatusLED_TE_TimeoutL
; Compare lower bytes
                        MOVF    StatusLED_TimeoutL,W               ;
                        SUBWF   StatusLED_ElapsedTimeL,w           ;W:=ElapsedTimeL-nn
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


