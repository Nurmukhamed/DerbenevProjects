; Software timing support
; Modified: 2005-0225 (removed TABs)

_TimingUnit10ms        EQU     D'143'
;--------------------------------------------------------------------
_RequiredIntervalTimeout        EQU     (D'15'*_TimingUnit10ms)&0xFFFF          ; 150 ms
_RequiredIntervalTimeoutG       EQU     ((D'15'*_TimingUnit10ms)>>D'16')
SetRequiredIntervalTimeout:
                        MOVLW   _RequiredIntervalTimeoutG
                        MOVWF   TimeoutG
                        MOVLW   HIGH _RequiredIntervalTimeout
                        MOVWF   TimeoutH
                        MOVLW   LOW  _RequiredIntervalTimeout
                        MOVWF   TimeoutL
                        RETURN
;--------------------------------------------------------------------
_WaitForObjectToPassTimeout     EQU     (D'12000'/D'2'*_TimingUnit10ms)&0xFFFF       ; should be 1 min here
_WaitForObjectToPassTimeoutG    EQU     ((D'12000'/D'2'*_TimingUnit10ms)>>D'16')
SetWaitForObjectToPassTimeout:
#if 1
                        MOVLW   LOW  (_TimingUnit10ms*D'100')  ; 1 sec interval
                        MOVWF   Multiplier+0
                        MOVLW   HIGH (_TimingUnit10ms*D'100')  ; 1 sec interval
                        MOVWF   Multiplier+1

                        MOVF    SettingTimeL,w
                        MOVWF   Multiplicand+0
                        MOVF    SettingTimeH,w
                        MOVWF   Multiplicand+1

                        CALL    Mul16x16
; range check
                        MOVF    Product+3,f
                        BTFSS   STATUS,Z
                        GOTO    MulOutOfRangeError
; save results
                        MOVF    Product+2,w
                        MOVWF   TimeoutG
                        MOVF    Product+1,w
                        MOVWF   TimeoutH
                        MOVF    Product+0,w
                        MOVWF   TimeoutL
#else
                        MOVLW   _WaitForObjectToPassTimeoutG
                        MOVWF   TimeoutG
                        MOVLW   HIGH _WaitForObjectToPassTimeout
                        MOVWF   TimeoutH
                        MOVLW   LOW  _WaitForObjectToPassTimeout
                        MOVWF   TimeoutL
#endif
                        RETURN
MulOutOfRangeError:
                        MOVLW   _MulOutOfRangeError
                        GOTO    CriticalError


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
