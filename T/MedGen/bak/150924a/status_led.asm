;--------------------------------------------------------------------
_StatusLED_Unit100ms       EQU     0x00E8

;--------------------------------------------------------------------
SetStatusLED_To_Off:
				MOVLW	0x00
				MOVFF	WREG,StatusLED_State
				RETURN
;--------------------------------------------------------------------
SetStatusLED_To_Ready:
				MOVLW	0x05
				MOVFF	WREG,StatusLED_State
				RETURN

;--------------------------------------------------------------------
SetStatusLED_To_Alarm:
				MOVLW	0x06
				MOVFF	WREG,StatusLED_State
				RETURN

;--------------------------------------------------------------------
ProcessStatusLED_Init:
			CALL	SetStatusLED_To_Off

			MOVFF	StatusLED_State,WREG
			INCF	WREG,W
			MOVFF	WREG,StatusLED_State
			MOVFF	WREG,StatusLED_StatePrev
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
                        MOVFF   StatusLED_State,temp
                        SUBWF   temp,w
                        BC      SetStatusLED_OnTimeout_Err ; CommandNumber>=

                        MOVLW   HIGH    StatusLED_OFF_Table
			BANKSEL	TBLPTRH
                        MOVWF   TBLPTRH
                        MOVLW   LOW     StatusLED_OFF_Table
;			BANKSEL	TBLPTRL
                        MOVWF   TBLPTRL
                        BRA     SetStatusLED_OnTimeout01
;--------------------------------------------------------------------
; Sets timing value depending on StatusLED_State
SetStatusLED_OnTimeout:
; check StatusLED_State range
                        MOVLW   _NumberOfStatusLED_States
                        MOVFF   StatusLED_State,temp
                        SUBWF   temp,w
                        BC      SetStatusLED_OnTimeout_Err ; CommandNumber>=

                        MOVLW   HIGH    StatusLED_ON_Table
			BANKSEL	TBLPTRH
                        MOVWF   TBLPTRH
                        MOVLW   LOW     StatusLED_ON_Table
;			BANKSEL	TBLPTRL
                        MOVWF   TBLPTRL
SetStatusLED_OnTimeout01:
; *4 (StatusLED_ON_TableSize)
                        MOVFF    StatusLED_State,temp
			MOVF	temp,w
                ADDWF   temp,w
                ADDWF   temp,w
                ADDWF   temp,w
			BANKSEL	TBLPTRL
                        ADDWF   TBLPTRL,f
			BNC	SetStatusLED_OnTimeout01sk
;			BANKSEL	TBLPTRH
                        INCF    TBLPTRH,f
SetStatusLED_OnTimeout01sk:
; test - get table data
                        TBLRD   *+              ; get low byte of address from program memory
                        MOVFF   TABLAT,StatusLED_TimeoutL

                        TBLRD   *+              ; get low byte of address from program memory
                        MOVFF   TABLAT,StatusLED_TimeoutH

                        TBLRD   *+              ; get low byte of address from program memory
                        MOVFF   TABLAT,StatusLED_TimeoutG
			BANKSEL	0x00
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
                        MOVFF   StatusLED_StatePrev,WREG
			MOVFF	StatusLED_State,temp
                        SUBWF   temp,w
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
			BANKSEL	LATC
                        BTG     LATC,_PC_STATUS_LED,1
			MOVLB	0x00

			MOVFF	LATC,WREG
                        BTFSC   WREG,_PC_STATUS_LED
			BRA	ToggleStatusLED_T01

                        RCALL   SetStatusLED_OffTimeout
			BRA	ToggleStatusLED_T_Ret
ToggleStatusLED_T01:
                        RCALL   SetStatusLED_OnTimeout
ToggleStatusLED_T_Ret:
                        RETURN
;--------------------------------------------------------------------
StatusLED_ON:
			BANKSEL	LATC
                        BSF     LATC,_PC_STATUS_LED,1
			BANKSEL	0x00
			RETURN
;--------------------------------------------------------------------
; Timing: 7 (including CALL)
ClearStatusLED_ElapsedTime:
			MOVLW	0x00
                        MOVFF   WREG,StatusLED_ElapsedTimeG
                        MOVFF   WREG,StatusLED_ElapsedTimeH
                        MOVFF   WREG,StatusLED_ElapsedTimeL
                        RETURN

;--------------------------------------------------------------------
; Timing: 9 commands (incl. CALL)
IncStatusLED_ElapsedTime:
			MOVFF	StatusLED_ElapsedTimeL,WREG
			INCF	WREG,w
			MOVFF	WREG,StatusLED_ElapsedTimeL
			BNZ	StatusLED_IE0

			MOVFF	StatusLED_ElapsedTimeH,WREG
			INCF	WREG,w
			MOVFF	WREG,StatusLED_ElapsedTimeH
			BNZ	StatusLED_IE0

			MOVFF	StatusLED_ElapsedTimeG,WREG
			INCF	WREG,w
			MOVFF	WREG,StatusLED_ElapsedTimeG
                        RETURN
StatusLED_IE0:
                        BRA     IncStatusLED_ElapsedTimeRet
IncStatusLED_ElapsedTimeRet:
                        RETURN

;--------------------------------------------------------------------
; Fixed timing: x (incl. CALL)
StatusLED_TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare highest bytes
                        MOVFF   StatusLED_TimeoutG,WREG               ;
			MOVFF	StatusLED_ElapsedTimeG,temp
                        SUBWF   temp,w			           ; W:=ElapsedTimeG-nn
                        BNZ     StatusLED_TE_TimeoutG              ; ElapsedTimeH>SpecifiedTimeH
; Compare higher bytes
                        MOVFF   StatusLED_TimeoutH,WREG               ;
                        MOVFF   StatusLED_ElapsedTimeH,temp        ;
                        SUBWF   temp,w                             ; W:=ElapsedTimeH-nn
                        BNZ     StatusLED_TE_TimeoutL
; Compare lower bytes
                        MOVFF   StatusLED_TimeoutL,WREG		;
                        MOVFF   StatusLED_ElapsedTimeL,temp	;W:=ElapsedTimeL-nn
                        SUBWF   temp,w           		;W:=ElapsedTimeL-nn
                        BNC     StatusLED_TE_Exit
                        NOP
; If ElapsedTime>Timeout Value then we're here
StatusLED_Timeout:
			BANKSEL	STATUS
                        BSF     STATUS,Z
			BANKSEL	0x00
                        RETLW   0x00            ; Timeout has been reached
StatusLED_TE_TimeoutG:
                        BRA     StatusLED_TE_TimeoutG1
StatusLED_TE_TimeoutG1:
                        NOP
StatusLED_TE_TimeoutL:
                        NOP
                        BNC     StatusLED_TE_Exit
                        NOP
			BANKSEL	STATUS
                        BSF     STATUS,Z
			BANKSEL	0x00
                        RETLW   0x00            ; Timeout has been reached
StatusLED_TE_Exit:
			BANKSEL	STATUS
                        BCF     STATUS,Z        ; Timeout hasn't been reached
			BANKSEL	0x00
                        RETLW   0x01


