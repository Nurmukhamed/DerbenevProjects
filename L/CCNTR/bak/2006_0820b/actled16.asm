;--------------------------------------------------------------------
; LED routines for PIC16
; Modified: 2006-0718

; Hardware-specific
#define _ACT_LED_MEM            RAMportB
#define _ACT_LED_PORT           PORTB
#define _ACT_LED_BIT            _AlarmLED

;--------------------------------------------------------------------
;ActLED_State                EQU     BASERAM+0x2A
_ActLED_Off                  EQU     0x00
_ActLED_WaitForObject        EQU     0x01
_ActLED_WaitForObjectToPass  EQU     0x02
_ActLED_Error                EQU     0x03
_ActLED_On                   EQU     0x04
_MaxActLED_State             EQU     0x05

;ActLED_StatePrev            EQU     BASERAM+0x2B

;--------------------------------------------------------------------
SetActLED_OffNow:
                        BCF     _ACT_LED_MEM,_ACT_LED_BIT
                        MOVF    _ACT_LED_MEM,w
                        MOVWF   _ACT_LED_PORT
                        RETURN
;--------------------------------------------------------------------
SetActLED_OnNow:
                        BSF     _ACT_LED_MEM,_ACT_LED_BIT
                        MOVF    _ACT_LED_MEM,w
                        MOVWF   _ACT_LED_PORT
                        RETURN
;--------------------------------------------------------------------
SetActLED_On:
                        MOVLW   _ActLED_On
                        MOVWF   ActLED_State
                        RETURN
;--------------------------------------------------------------------
SetActLED_Off:
                        MOVLW   _ActLED_Off
                        MOVWF   ActLED_State
                        RETURN
;--------------------------------------------------------------------
SetActLED_Error:
                        MOVLW   _ActLED_Error
                        MOVWF   ActLED_State
                        RETURN

;--------------------------------------------------------------------
SetActLED_WaitForObject:
                        MOVLW   _ActLED_WaitForObject
                        MOVWF   ActLED_State
                        RETURN
;--------------------------------------------------------------------
SetActLED_WaitForObjectToPass:
                        MOVLW   _ActLED_WaitForObjectToPass
                        MOVWF   ActLED_State
                        RETURN
;--------------------------------------------------------------------
ProcessActLED_Init:
                        MOVLW   _ActLED_Off
                        MOVWF   ActLED_State
                        CALL    SetActLED_OnTimeout
                        GOTO    ClearActLED_ElapsedTime

;--------------------------------------------------------------------
; Sets timing value depending on ActLED_State
SetActLED_OffTimeout:
; check ActLED_State range
                        MOVLW   _MaxActLED_State
                        SUBWF   ActLED_State,w
                        BTFSC   STATUS,C
                        GOTO    SetActLED_OffTimeout_Err      ; CommandNumber>=

                        MOVLW   HIGH    ActLED_OFF_Table
                        MOVWF   OffsetH
                        MOVLW   LOW     ActLED_OFF_Table
                        MOVWF   OffsetL
                        GOTO    SetActLED_OnTimeout01
;--------------------------------------------------------------------
; Sets timing value depending on ActLED_State
SetActLED_OnTimeout:
; check ActLED_State range
                        MOVLW   _MaxActLED_State
                        SUBWF   ActLED_State,w
                        BTFSC   STATUS,C
                        GOTO    SetActLED_OnTimeout_Err      ; CommandNumber>=

                        MOVLW   HIGH    ActLED_ON_Table
                        MOVWF   OffsetH
                        MOVLW   LOW     ActLED_ON_Table
                        MOVWF   OffsetL
SetActLED_OnTimeout01:
; *4 (ActLED_ON_TableSize)
                        MOVF    ActLED_State,w
                ADDWF   ActLED_State,w
                ADDWF   ActLED_State,w
;                ADDWF   ActLED_State,w
                        ADDWF   OffsetL,f
                        BTFSC   STATUS,C
                        INCF    OffsetH,f
; test - get table data
                        CALL    GetByte
                        MOVWF   ActLED_TimeoutL

                        INCF    OffsetL,f
                        BTFSC   STATUS,Z
                        INCF    PCLATH,f

                        CALL    GetByte
                        MOVWF   ActLED_TimeoutH

                        INCF    OffsetL,f
                        BTFSC   STATUS,Z
                        INCF    PCLATH,f

                        CALL    GetByte
                        MOVWF   ActLED_TimeoutG
                        RETURN
;--------------------------------------------------------------------
; goto @ Offset Addr
GetByte:
                        MOVF    OffsetH,w
                        MOVWF   PCLATH
                        MOVF    OffsetL,w
                        MOVWF   PCL

;--------------------------------------------------------------------
SetActLED_OnTimeout_Err:
SetActLED_OffTimeout_Err:
                MOVLW   _ActLED_StateOutOfRangeError
                GOTO    CriticalErrorReboot

;--------------------------------------------------------------------
#if CLOCK==D'7372800'
_ActLED_Unit100ms    EQU     D'1786'
#else
        ERROR   "Unsupported clock"
#endif

ActLED_ON_Table:
; 0
                        RETLW   0x01
                        RETLW   0x00
                        RETLW   0x00
; 1
                        RETLW   LOW     (D'1'*_ActLED_Unit100ms)
                        RETLW   HIGH    (D'1'*_ActLED_Unit100ms)
                        RETLW   0x00
; 2
                        RETLW   LOW     (D'8'*_ActLED_Unit100ms)
                        RETLW   HIGH    (D'8'*_ActLED_Unit100ms)
                        RETLW   0x00
; 3
                        RETLW   LOW     (D'1'*_ActLED_Unit100ms)
                        RETLW   HIGH    (D'1'*_ActLED_Unit100ms)
                        RETLW   0x00
; 4
                        RETLW   0xFF
                        RETLW   0xFF
                        RETLW   0xFF
;--------------------------------------------------------------------
ActLED_OFF_Table:
; 0
                        RETLW   0xFF
                        RETLW   0xFF
                        RETLW   0xFF
; 1
                        RETLW   LOW     (D'20'*_ActLED_Unit100ms)
                        RETLW   HIGH    (D'20'*_ActLED_Unit100ms)
                        RETLW   0x00
; 2
                        RETLW   LOW     (D'8'*_ActLED_Unit100ms)
                        RETLW   HIGH    (D'8'*_ActLED_Unit100ms)
                        RETLW   0x00
; 3
                        RETLW   LOW     (D'1'*_ActLED_Unit100ms)
                        RETLW   HIGH    (D'1'*_ActLED_Unit100ms)
                        RETLW   0x00
; 4
                        RETLW   0x01
                        RETLW   0x00
                        RETLW   0x00
                        
;--------------------------------------------------------------------
ProcessActLED:
UpdateActLED:
                        MOVF    ActLED_StatePrev,w
                        SUBWF   ActLED_State,w
                        BTFSS   STATUS,Z
                        GOTO    UpdateActLED_01

                        CALL    IncActLED_ElapsedTime
                        CALL    ActLED_TimeoutCheck
                        BTFSC   STATUS,Z
                        GOTO    ToggleActLED_T
                        RETURN
; force immediate update on status change
UpdateActLED_01:
                        MOVF   ActLED_State,w
                        MOVWF   ActLED_StatePrev
;--------------------------------------------------------------------
ToggleActLED_T:
                        CALL    ClearActLED_ElapsedTime
                        MOVLW   (1<<_ACT_LED_BIT)
                        XORWF   _ACT_LED_MEM,f
                        MOVF    _ACT_LED_MEM,w
                        MOVWF   _ACT_LED_PORT

                        BTFSS   _ACT_LED_MEM,_ACT_LED_BIT
                        CALL    SetActLED_OffTimeout
                        BTFSC   _ACT_LED_MEM,_ACT_LED_BIT
                        CALL    SetActLED_OnTimeout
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
                        INCF    ActLED_ElapsedTimeL,f
                        BTFSS   STATUS,Z
                        GOTO    ActLED_IE0
                        INCF    ActLED_ElapsedTimeH,f
                        BTFSS   STATUS,Z
                        GOTO    IncActLED_ElapsedTimeRet
                        INCF    ActLED_ElapsedTimeG,f
                        RETURN
ActLED_IE0:
                        GOTO    IncActLED_ElapsedTimeRet
IncActLED_ElapsedTimeRet:
                        RETURN

;--------------------------------------------------------------------
; Fixed timing: xx cycles (incl. CALL)
ActLED_TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare highest bytes
                        MOVF    ActLED_TimeoutG,w            ;
                        SUBWF   ActLED_ElapsedTimeG,w                ; W:=ElapsedTimeG-nn
                        BTFSS   STATUS,Z
                        GOTO    ActLED_TE_TimeoutG           ; ElapsedTimeH>SpecifiedTimeH
; Compare higher bytes
                        MOVF    ActLED_TimeoutH,w            ;
                        SUBWF   ActLED_ElapsedTimeH,w                ; W:=ElapsedTimeH-nn
                        BTFSS   STATUS,Z
                        GOTO    ActLED_TE_TimeoutL
; Compare lower bytes
                        MOVF    ActLED_TimeoutL,W            ;
                        SUBWF   ActLED_ElapsedTimeL,w                ;W:=ElapsedTimeL-nn
                        BTFSS   STATUS,C
                        GOTO    ActLED_TE_Exit
                        NOP
; If ElapsedTime>Timeout Value then we're here
ActLED_Timeout:
                        BSF     STATUS,Z
                        RETLW   0x00            ; Timeout has been reached
ActLED_TE_TimeoutG:
                        GOTO    ActLED_TE_TimeoutG1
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

