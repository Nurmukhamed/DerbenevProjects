; Software timing support
; Modified: 2005-0225 (removed TABs)

;--------------------------------------------------------------------
_LED_OnTimeout          EQU     D'1000'         ;
_LED_OnTimeoutG         EQU     D'0'
SetLED_OnTimeout:
                        MOVLW   _LED_OnTimeoutG
                        MOVWF   TimeoutG
                        MOVLW   HIGH _LED_OnTimeout
                        MOVWF   TimeoutH
                        MOVLW   LOW _LED_OnTimeout
                        MOVWF   TimeoutL
                        RETURN
;--------------------------------------------------------------------
_ButtonConfigTimeout    EQU     D'55000'         ; about 10 seconds
_ButtonConfigTimeoutG   EQU     D'0'
SetButtonConfigTimeout:
                        MOVLW   _ButtonConfigTimeoutG
                        MOVWF   TimeoutG
                        MOVLW   HIGH _ButtonConfigTimeout
                        MOVWF   TimeoutH
                        MOVLW   LOW _ButtonConfigTimeout
                        MOVWF   TimeoutL
                        RETURN
;--------------------------------------------------------------------
; Timing: 7 (including CALL)
ClearElapsedTime:
                        CLRF    ElapsedTimeG
                        CLRF    ElapsedTimeH
                        CLRF    ElapsedTimeL
                        RETURN

;--------------------------------------------------------------------
; Timing: 9 commands (incl. CALL)
IncElapsedTime:
                        INCFSZ  ElapsedTimeL,f
                        GOTO    IE0
                        INCFSZ  ElapsedTimeH,f
                        GOTO    IncElapsedTimeRet
                        INCF    ElapsedTimeG,f
                        RETURN
IE0:
                        GOTO    IncElapsedTimeRet
IncElapsedTimeRet:
                        RETURN
;--------------------------------------------------------------------
; Fixed timing: 18 cycles (incl. CALL)
TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare highest bytes
                        MOVF    TimeoutG,w              ;
                        SUBWF   ElapsedTimeG,w          ; W:=ElapsedTimeG-nn
                        BTFSS   STATUS,Z
                        GOTO    L_TimeoutG              ; ElapsedTimeH>SpecifiedTimeH
; Compare higher bytes
                        MOVF    TimeoutH,w              ;
                        SUBWF   ElapsedTimeH,w          ; W:=ElapsedTimeH-nn
                        BTFSS   STATUS,Z
                        GOTO    L_TimeoutL
; Compare lower bytes
                        MOVF    TimeoutL,W              ;
                        SUBWF   ElapsedTimeL,w          ;W:=ElapsedTimeL-nn
                        BTFSS   STATUS,C
                        GOTO    TE_Exit
                        NOP
; If ElapsedTime>Timeout Value then we're here
                        BSF     STATUS,Z
                        RETLW   0x00                    ; Timeout has been reached
L_TimeoutG:
                        GOTO    $+1
                        GOTO    $+1
L_TimeoutL:
                        NOP
                        BTFSS   STATUS,C
                        GOTO    TE_Exit
                        NOP
                        BSF     STATUS,Z
                        RETLW   0x00            ; Timeout has been reached
TE_Exit:
                        BCF     STATUS,Z        ; Timeout hasn't been reached
                        RETLW   0xFF
