; Software timing support
; Modified: 2005-0225 (removed TABs)

_TimingUnit1000ms        EQU     D'37'*D'3'    ; 1000ms/28ms (3 periods)~=37

;--------------------------------------------------------------------
_WaitForObjectToPassTimeout1     EQU     (D'1'*_TimingUnit1000ms)&0xFFFF       ; should be 1 min here
_WaitForObjectToPassTimeoutG1    EQU     ((D'1'*_TimingUnit1000ms)>>D'16')
SetWaitForObjectToPassTimeout1:
#if 1
                        MOVLW   LOW  (_TimingUnit1000ms*D'1')  ; 1 sec interval
                        MOVWF   Multiplier+0
                        MOVLW   HIGH (_TimingUnit1000ms*D'1')  ; 1 sec interval
                        MOVWF   Multiplier+1

                        MOVF    SettingTimeL,w
                        MOVWF   Multiplicand+0
                        MOVF    SettingTimeH,w
                        MOVWF   Multiplicand+1

                        CALL    Mul16x16
; range check
                        MOVF    Product+3,f
                        BTFSS   STATUS,Z
                        GOTO    MulOutOfRangeError1
; save results
                        MOVF    Product+2,w
                        MOVWF   TimeoutG1
                        MOVF    Product+1,w
                        MOVWF   TimeoutH1
                        MOVF    Product+0,w
                        MOVWF   TimeoutL1
#else
                        MOVLW   _WaitForObjectToPassTimeoutG1
                        MOVWF   TimeoutG1
                        MOVLW   HIGH _WaitForObjectToPassTimeout1
                        MOVWF   TimeoutH1
                        MOVLW   LOW  _WaitForObjectToPassTimeout1
                        MOVWF   TimeoutL1
#endif
                        RETURN
MulOutOfRangeError1:
                        MOVLW   _MulOutOfRangeError
                        GOTO    CriticalError


;--------------------------------------------------------------------
; Timing: 7 (including CALL)
ClearElapsedTime1:
                        CLRF    ElapsedTimeG1
                        CLRF    ElapsedTimeH1
                        CLRF    ElapsedTimeL1
                        RETURN

;--------------------------------------------------------------------
; Timing: 9 commands (incl. CALL)
IncElapsedTime1:
                        INCFSZ  ElapsedTimeL1,f
                        GOTO    IE01
                        INCFSZ  ElapsedTimeH1,f
                        GOTO    IncElapsedTimeRet1
                        INCF    ElapsedTimeG1,f
                        RETURN
IE01:
                        GOTO    IncElapsedTimeRet1
IncElapsedTimeRet1:
                        RETURN
;--------------------------------------------------------------------
; Fixed timing: 18 cycles (incl. CALL)
TimeoutCheck1:
; Compare ElapsedTime And specified Time
; Compare highest bytes
                        MOVF    TimeoutG1,w              ;
                        SUBWF   ElapsedTimeG1,w          ; W:=ElapsedTimeG-nn
                        BTFSS   STATUS,Z
                        GOTO    L_TimeoutG1              ; ElapsedTimeH>SpecifiedTimeH
; Compare higher bytes
                        MOVF    TimeoutH1,w              ;
                        SUBWF   ElapsedTimeH1,w          ; W:=ElapsedTimeH-nn
                        BTFSS   STATUS,Z
                        GOTO    L_TimeoutL1
; Compare lower bytes
                        MOVF    TimeoutL1,W              ;
                        SUBWF   ElapsedTimeL1,w          ;W:=ElapsedTimeL-nn
                        BTFSS   STATUS,C
                        GOTO    TE_Exit1
                        NOP
; If ElapsedTime>Timeout Value then we're here
                        BSF     STATUS,Z
                        RETLW   0x00                    ; Timeout has been reached
L_TimeoutG1:
                        GOTO    $+1
                        GOTO    $+1
L_TimeoutL1:
                        NOP
                        BTFSS   STATUS,C
                        GOTO    TE_Exit1
                        NOP
                        BSF     STATUS,Z
                        RETLW   0x00            ; Timeout has been reached
TE_Exit1:
                        BCF     STATUS,Z        ; Timeout hasn't been reached
                        RETLW   0xFF
