; Software timing support
; Modified: 2005-0225 (removed TABs)

_TimingUnit100ms        EQU     D'1700'
;--------------------------------------------------------------------
_WaitPromptTimeout          EQU     (D'50'*_TimingUnit100ms)&0xFFFF
_WaitPromptTimeoutG         EQU     ((D'50'*_TimingUnit100ms)>>D'16')
SetWaitPromptTimeout:
                        MOVLW   _WaitPromptTimeoutG
                        MOVWF   TimeoutG
                        MOVLW   HIGH _WaitPromptTimeout
                        MOVWF   TimeoutH
                        MOVLW   LOW _WaitPromptTimeout
                        MOVWF   TimeoutL
                        RETURN

;--------------------------------------------------------------------
_WaitForPowerOnTimeout  EQU     (D'300'*_TimingUnit100ms)&0xFFFF
_WaitForPowerOnTimeoutG EQU     ((D'300'*_TimingUnit100ms)>>D'16')
SetWaitForPowerOnTimeout:
                        MOVLW   _WaitForPowerOnTimeoutG
                        MOVWF   TimeoutG
                        MOVLW   HIGH _WaitForPowerOnTimeout
                        MOVWF   TimeoutH
                        MOVLW   LOW _WaitForPowerOnTimeout
                        MOVWF   TimeoutL
                        RETURN

#if 0
;--------------------------------------------------------------------
_WaitForPowerOnFinTimeout  EQU     (D'10'*_TimingUnit100ms)&0xFFFF
_WaitForPowerOnFinTimeoutG EQU     ((D'10'*_TimingUnit100ms)>>D'16')
SetWaitForPowerOnFinTimeout:
                        MOVLW   _WaitForPowerOnFinTimeoutG
                        MOVWF   TimeoutG
                        MOVLW   HIGH _WaitForPowerOnFinTimeout
                        MOVWF   TimeoutH
                        MOVLW   LOW _WaitForPowerOnFinTimeout
                        MOVWF   TimeoutL
                        RETURN
#endif
;--------------------------------------------------------------------
_WaitForPowerOffTimeout  EQU     (D'150'*_TimingUnit100ms)&0xFFFF
_WaitForPowerOffTimeoutG EQU     ((D'150'*_TimingUnit100ms)>>D'16')
SetWaitForPowerOffTimeout:
                        MOVLW   _WaitForPowerOffTimeoutG
                        MOVWF   TimeoutG
                        MOVLW   HIGH _WaitForPowerOffTimeout
                        MOVWF   TimeoutH
                        MOVLW   LOW _WaitForPowerOffTimeout
                        MOVWF   TimeoutL
                        RETURN

#if 0
;--------------------------------------------------------------------
_WaitForPowerOffFinTimeout  EQU     (D'10'*_TimingUnit100ms)&0xFFFF
_WaitForPowerOffFinTimeoutG EQU     ((D'10'*_TimingUnit100ms)>>D'16')
SetWaitForPowerOffFinTimeout:
                        MOVLW   _WaitForPowerOffFinTimeoutG
                        MOVWF   TimeoutG
                        MOVLW   HIGH _WaitForPowerOffFinTimeout
                        MOVWF   TimeoutH
                        MOVLW   LOW _WaitForPowerOffFinTimeout
                        MOVWF   TimeoutL
                        RETURN
#endif

;--------------------------------------------------------------------
_IntercommandTimeout    EQU     (D'20'*_TimingUnit100ms)&0xFFFF
_IntercommandTimeoutG   EQU     ((D'20'*_TimingUnit100ms)>>D'16')
SetIntercommandTimeout:
                        MOVLW   _IntercommandTimeoutG
                        MOVWF   TimeoutG
                        MOVLW   HIGH _IntercommandTimeout
                        MOVWF   TimeoutH
                        MOVLW   LOW _IntercommandTimeout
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
