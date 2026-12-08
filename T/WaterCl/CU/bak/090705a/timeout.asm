; Software timing support
; Modified: 2009-0621

_TimingUnit100ms        EQU     D'1600'

;--------------------------------------------------------------------
_WaitSaltLevelTimeout  	 	EQU     (D'15'*D'60'*D'10'*_TimingUnit100ms)&0xFFFF	; 15 min
_WaitSaltLevelTimeoutG  	EQU     ((D'15'*D'60'*D'10'*_TimingUnit100ms)>>D'16')
SetWaitSaltLevelTimeout:
                        MOVLW   _WaitSaltLevelTimeoutG
                        MOVWF   TimeoutG
                        MOVLW   HIGH _WaitSaltLevelTimeout
                        MOVWF   TimeoutH
                        MOVLW   LOW  _WaitSaltLevelTimeout
                        MOVWF   TimeoutL
                        RETURN

;--------------------------------------------------------------------
_WaitMCU_To_StopWaterTimeout    EQU     (D'60'*D'10'*_TimingUnit100ms)&0xFFFF
_WaitMCU_To_StopWaterTimeoutG  	EQU     ((D'60'*D'10'*_TimingUnit100ms)>>D'16')
SetWaitMCU_ToStopWaterTimeout:
                        MOVLW   _WaitMCU_To_StopWaterTimeoutG
                        MOVWF   TimeoutG
                        MOVLW   HIGH _WaitMCU_To_StopWaterTimeout
                        MOVWF   TimeoutH
                        MOVLW   LOW  _WaitMCU_To_StopWaterTimeout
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
                        GOTO    $+_NEXT_CMD_REL
                        GOTO    $+_NEXT_CMD_REL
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
