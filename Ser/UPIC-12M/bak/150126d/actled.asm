;--------------------------------------------------------------------
; LED routines for PIC18
; Modified: 2006-0128

; Hardware-specific
#define _ACT_LED_PORT           LATA
#define _ACT_LED_BIT            _PA_STATUS_LED

#if 0
;--------------------------------------------------------------------
;ActLED_State                EQU     BASERAM+0x2A
_ActLED_Off                  EQU     0x00
_ActLED_Connected            EQU     0x01
_ActLED_Ready                EQU     0x02
_ActLED_Ring                 EQU     0x03
_ActLED_Dialout              EQU     0x04
_MaxActLED_State             EQU     0x05

;ActLED_StatePrev            EQU     BASERAM+0x2B
#endif

;--------------------------------------------------------------------
SetActLED_OffNow:
                        BCF     _ACT_LED_PORT,_ACT_LED_BIT
                        RETURN
;--------------------------------------------------------------------
SetActLED_OnNow:
                        BSF     _ACT_LED_PORT,_ACT_LED_BIT
                        RETURN
;--------------------------------------------------------------------
SetActLED_Off:
                        MOVLW   _ActLED_Off
                        MOVWF   ActLED_State
                        RETURN
;--------------------------------------------------------------------
SetActLED_Ready:
                        MOVLW   _ActLED_Ready
                        MOVWF   ActLED_State
                        RETURN

;--------------------------------------------------------------------
ProcessActLED:
                        BRA     UpdateActLED
;                       RETURN
;--------------------------------------------------------------------
ProcessActLED_Init:
                        MOVLW   _ActLED_Off
                        MOVWF   ActLED_State
                        RCALL   SetActLED_OnTimeout
                        BRA     ClearActLED_ElapsedTime
;                       RETURN
;--------------------------------------------------------------------
; Sets timing value depending on ActLED_State
SetActLED_OffTimeout:
; check ActLED_State range
                        MOVLW   _MaxActLED_State
                        SUBWF   ActLED_State,w
                        BC      SetActLED_OffTimeout_Err      ; CommandNumber>=

                        MOVLW   HIGH    ActLED_OFF_Table
                        MOVWF   TBLPTRH
                        MOVLW   LOW     ActLED_OFF_Table
                        MOVWF   TBLPTRL
                        BRA     SetActLED_OnTimeout01
;--------------------------------------------------------------------
; Sets timing value depending on ActLED_State
SetActLED_OnTimeout:
; check ActLED_State range
                        MOVLW   _MaxActLED_State
                        SUBWF   ActLED_State,w
                        BC      SetActLED_OnTimeout_Err      ; CommandNumber>=

                        MOVLW   HIGH    ActLED_ON_Table
                        MOVWF   TBLPTRH
                        MOVLW   LOW     ActLED_ON_Table
                        MOVWF   TBLPTRL
SetActLED_OnTimeout01:
; *4 (ActLED_ON_TableSize)
                        MOVF    ActLED_State,w
                ADDWF   ActLED_State,w
                ADDWF   ActLED_State,w
                ADDWF   ActLED_State,w
                        ADDWF   TBLPTRL,f
                        BTFSC   STATUS,C
                        INCF    TBLPTRH,f

; test - get table data
                        TBLRD   *+              ; get low byte of address from program memory
                        MOVF    TABLAT,w
                        MOVWF   ActLED_TimeoutL

                        TBLRD   *+              ; get low byte of address from program memory
                        MOVF    TABLAT,w
                        MOVWF   ActLED_TimeoutH

                        TBLRD   *+              ; get low byte of address from program memory
                        MOVF    TABLAT,w
                        MOVWF   ActLED_TimeoutG
                        RETURN
;--------------------------------------------------------------------
SetActLED_OnTimeout_Err:
SetActLED_OffTimeout_Err:
                MOVLW   _ActLED_StateOutOfRangeError
                GOTO    CriticalErrorReboot

;--------------------------------------------------------------------
_ActLED_Unit100ms    EQU     0x40    ;(0x01D0/D'8')
ActLED_ON_Table:
; 0
                        DW      D'1'*_ActLED_Unit100ms
                        DB      0x00,0x00
; 1
                        DW      D'49'*_ActLED_Unit100ms
                        DB      0x00,0x00
; 2
                        DW      D'1'*_ActLED_Unit100ms
                        DB      0x00,0x00
; 3
                        DW      D'1'*_ActLED_Unit100ms
                        DB      0x00,0x00
; 4
                        DW      D'8'*_ActLED_Unit100ms
                        DB      0x00,0x00
;--------------------------------------------------------------------
ActLED_OFF_Table:
; 0
                        DW      0xFFFF
                        DB      0xFF,0x00
; 1
                        DW      D'1'*_ActLED_Unit100ms
                        DB      0x00,0x00
; 2
                        DW      D'49'*_ActLED_Unit100ms
                        DB      0x00,0x00
; 3
                        DW      D'1'*_ActLED_Unit100ms
                        DB      0x00,0x00
; 4
                        DW      D'8'*_ActLED_Unit100ms
                        DB      0x00,0x00
                        
;--------------------------------------------------------------------
UpdateActLED:
                        MOVF    ActLED_StatePrev,w
                        SUBWF   ActLED_State,w
                        BNZ     UpdateActLED_01

                        RCALL   IncActLED_ElapsedTime
                        RCALL   ActLED_TimeoutCheck
                        BZ      ToggleActLED_T
                        RETURN
; force immediate update on status change
UpdateActLED_01:
                        MOVFF   ActLED_State,ActLED_StatePrev
;--------------------------------------------------------------------
ToggleActLED_T:
                        RCALL   ClearActLED_ElapsedTime
                        BTG     _ACT_LED_PORT,_ACT_LED_BIT

                        BTFSS   _ACT_LED_PORT,_ACT_LED_BIT
                        RCALL   SetActLED_OffTimeout
                        BTFSC   _ACT_LED_PORT,_ACT_LED_BIT
                        RCALL   SetActLED_OnTimeout
                        RETURN
;--------------------------------------------------------------------
; Timing: 7 (including CALL)
ClearActLED_ElapsedTime:
                        CLRF    ActLED_ElapsedTimeG
                        CLRF    ActLED_ElapsedTimeH
                        CLRF    ActLED_ElapsedTimeL
                        RETURN

;--------------------------------------------------------------------
; Timing: 9 commands (incl. CALL)
IncActLED_ElapsedTime:
                        INCFSZ  ActLED_ElapsedTimeL,f
                        BRA     ActLED_IE0
                        INCFSZ  ActLED_ElapsedTimeH,f
                        BRA     IncActLED_ElapsedTimeRet
                        INCF    ActLED_ElapsedTimeG,f
                        RETURN
ActLED_IE0:
                        BRA     IncActLED_ElapsedTimeRet
IncActLED_ElapsedTimeRet:
                        RETURN

;--------------------------------------------------------------------
; Fixed timing: 15 cycles (incl. CALL)
ActLED_TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare highest bytes
                        MOVF    ActLED_TimeoutG,w            ;
                        SUBWF   ActLED_ElapsedTimeG,w                ; W:=ElapsedTimeG-nn
                        BNZ     ActLED_TE_TimeoutG           ; ElapsedTimeH>SpecifiedTimeH
; Compare higher bytes
                        MOVF    ActLED_TimeoutH,w            ;
                        SUBWF   ActLED_ElapsedTimeH,w                ; W:=ElapsedTimeH-nn
                        BNZ     ActLED_TE_TimeoutL
; Compare lower bytes
                        MOVF    ActLED_TimeoutL,W            ;
                        SUBWF   ActLED_ElapsedTimeL,w                ;W:=ElapsedTimeL-nn
                        BNC     ActLED_TE_Exit
                        NOP
; If ElapsedTime>Timeout Value then we're here
ActLED_Timeout:
                        BSF     STATUS,Z
                        RETLW   0x00            ; Timeout has been reached
ActLED_TE_TimeoutG:
                        BRA     ActLED_TE_TimeoutG1
ActLED_TE_TimeoutG1:
                        NOP
ActLED_TE_TimeoutL:
                        NOP
                        BNC     ActLED_TE_Exit
                        NOP
                        BSF     STATUS,Z
                        RETLW   0x00            ; Timeout has been reached
ActLED_TE_Exit:
                        BCF     STATUS,Z        ; Timeout hasn't been reached
                        RETLW   0x01

