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
                        MOVLW   _WaitForObjectToPassTimeoutG
                        MOVWF   TimeoutG
                        MOVLW   HIGH _WaitForObjectToPassTimeout
                        MOVWF   TimeoutH
                        MOVLW   LOW  _WaitForObjectToPassTimeout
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
