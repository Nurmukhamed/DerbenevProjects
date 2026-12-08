; Software timing support
; Modified: 2005-0225 (removed TABs)

_TimingUnit10ms        EQU     D'143'

;--------------------------------------------------------------------
_ActiveIntervalTimeout          EQU     D'20'     ; no idea so far
_ActiveIntervalTimeoutG         EQU     0x00
SetActiveIntervalTimeout:
                        MOVLW   _ActiveIntervalTimeoutG
                        MOVWF   TimeoutG
                        MOVLW   HIGH _ActiveIntervalTimeout
                        MOVWF   TimeoutH
                        MOVLW   LOW  _ActiveIntervalTimeout
                        MOVWF   TimeoutL
                        RETURN

;--------------------------------------------------------------------
_ActiveIntervalTimeoutP         EQU     D'20'     ; no idea so far
_ActiveIntervalTimeoutPG        EQU     0x00
SetActiveIntervalTimeoutP:
                        MOVLW   _ActiveIntervalTimeoutPG
                        MOVWF   TimeoutG
                        MOVLW   HIGH _ActiveIntervalTimeoutP
                        MOVWF   TimeoutH
                        MOVLW   LOW  _ActiveIntervalTimeoutP
                        MOVWF   TimeoutL
                        RETURN

;--------------------------------------------------------------------
; in: IntervalCounter
_PassiveIntervalTimeout          SET     D'80'     ; no idea so far
_PassiveIntervalTimeoutG         SET     0x00
SetPassiveIntervalTimeout:
                        MOVF    IntervalCounter,w
                        BTFSS   STATUS,Z
                        GOTO    SetPassiveIntervalTimeout01
                        MOVLW   _PassiveIntervalTimeoutG
                        MOVWF   TimeoutG
                        MOVLW   HIGH _PassiveIntervalTimeout
                        MOVWF   TimeoutH
                        MOVLW   LOW  _PassiveIntervalTimeout
                        MOVWF   TimeoutL
                        RETURN
_PassiveIntervalTimeout          SET     D'80'*3/2     ; no idea so far
_PassiveIntervalTimeoutG         SET     0x00
SetPassiveIntervalTimeout01:
                        MOVLW   0x01
                        SUBWF    IntervalCounter,w
                        BTFSS   STATUS,Z
                        GOTO    SetPassiveIntervalTimeout02
                        MOVLW   _PassiveIntervalTimeoutG
                        MOVWF   TimeoutG
                        MOVLW   HIGH _PassiveIntervalTimeout
                        MOVWF   TimeoutH
                        MOVLW   LOW  _PassiveIntervalTimeout
                        MOVWF   TimeoutL
                        RETURN
_PassiveIntervalTimeout          SET     D'80'*2     ; no idea so far
_PassiveIntervalTimeoutG         SET     0x00
SetPassiveIntervalTimeout02:
;                        MOVLW   0x02
;                        SUBWF    IntervalCounter,w
;                        BTFSS   STATUS,Z
;                        GOTO    SetPassiveIntervalTimeout03
                        MOVLW   _PassiveIntervalTimeoutG
                        MOVWF   TimeoutG
                        MOVLW   HIGH _PassiveIntervalTimeout
                        MOVWF   TimeoutH
                        MOVLW   LOW  _PassiveIntervalTimeout
                        MOVWF   TimeoutL
                        RETURN

;--------------------------------------------------------------------
; in: IntervalCounter
_PassiveIntervalTimeout          SET     D'80'     ; no idea so far
_PassiveIntervalTimeoutG         SET     0x00
SetPassiveIntervalTimeoutP:
                        MOVF    IntervalCounter,w
                        BTFSS   STATUS,Z
                        GOTO    SetPassiveIntervalTimeoutP01
                        MOVLW   _PassiveIntervalTimeoutG
                        MOVWF   TimeoutG
                        MOVLW   HIGH _PassiveIntervalTimeout
                        MOVWF   TimeoutH
                        MOVLW   LOW  _PassiveIntervalTimeout
                        MOVWF   TimeoutL
                        RETURN
_PassiveIntervalTimeout          SET     D'80'*3/2     ; no idea so far
_PassiveIntervalTimeoutG         SET     0x00
SetPassiveIntervalTimeoutP01:
                        MOVLW   0x01
                        SUBWF    IntervalCounter,w
                        BTFSS   STATUS,Z
                        GOTO    SetPassiveIntervalTimeoutP02
                        MOVLW   _PassiveIntervalTimeoutG
                        MOVWF   TimeoutG
                        MOVLW   HIGH _PassiveIntervalTimeout
                        MOVWF   TimeoutH
                        MOVLW   LOW  _PassiveIntervalTimeout
                        MOVWF   TimeoutL
                        RETURN
_PassiveIntervalTimeout          SET     D'80'*2     ; no idea so far
_PassiveIntervalTimeoutG         SET     0x00
SetPassiveIntervalTimeoutP02:
;                        MOVLW   0x02
;                        SUBWF    IntervalCounter,w
;                        BTFSS   STATUS,Z
;                        GOTO    SetPassiveIntervalTimeout03
                        MOVLW   _PassiveIntervalTimeoutG
                        MOVWF   TimeoutG
                        MOVLW   HIGH _PassiveIntervalTimeout
                        MOVWF   TimeoutH
                        MOVLW   LOW  _PassiveIntervalTimeout
                        MOVWF   TimeoutL
                        RETURN

#if 0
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

#endif
#if 0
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
#endif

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
