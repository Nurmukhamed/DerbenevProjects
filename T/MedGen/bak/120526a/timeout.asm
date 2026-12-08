; Software timing support
; Modified: 2009-0621

_TimingUnit100ms        SET     D'1600'

;--------------------------------------------------------------------
_E_TimeCorrectionTimeout 	EQU     (D'11'*D'60'*D'10'*_TimingUnit100ms)&0xFFFF	; 1 min
_E_TimeCorrectionTimeoutG  	EQU     ((D'1'*D'60'*D'10'*_TimingUnit100ms)>>D'16')
SetE_TimeCorrectionTimeout:
                        MOVLW   _E_TimeCorrectionTimeoutG
                        MOVWF   TimeoutG
                        MOVLW   HIGH _E_TimeCorrectionTimeout
                        MOVWF   TimeoutH
                        MOVLW   LOW  _E_TimeCorrectionTimeout
                        MOVWF   TimeoutL
                        RETURN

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
_AddWaterToFullTimeout1m 	EQU     (D'1'*D'60'*D'10'*_TimingUnit100ms)&0xFFFF	; should be 1 min
_AddWaterToFullTimeout1mG  	EQU     ((D'1'*D'60'*D'10'*_TimingUnit100ms)>>D'16')
SetAddWaterToFullTimeout1m:
                        MOVLW   _AddWaterToFullTimeout1mG
                        MOVWF   TimeoutG
                        MOVLW   HIGH _AddWaterToFullTimeout1m
                        MOVWF   TimeoutH
                        MOVLW   LOW  _AddWaterToFullTimeout1m
                        MOVWF   TimeoutL
                        RETURN

;--------------------------------------------------------------------
_TimingUnit100ms        SET     D'367'
;--------------------------------------------------------------------
#if TEST_MODE1
_E_Timeout1m 		EQU     (D'1'*D'10'*_TimingUnit100ms)&0xFFFF	; should be 1 sec
_E_Timeout1mG  		EQU     ((D'1'*D'10'*_TimingUnit100ms)>>D'16')
#else
_E_Timeout1m 		EQU     (D'60'*D'10'*_TimingUnit100ms)&0xFFFF	; should be 1 min
_E_Timeout1mG  		EQU     ((D'60'*D'10'*_TimingUnit100ms)>>D'16')
#endif

SetE_Timeout1m:
                        MOVLW   _E_Timeout1mG
                        MOVWF   TimeoutG
                        MOVLW   HIGH _E_Timeout1m
                        MOVWF   TimeoutH
                        MOVLW   LOW  _E_Timeout1m
                        MOVWF   TimeoutL
                        RETURN

;--------------------------------------------------------------------
_WaitMCU_To_StopWaterTimeout1s	EQU     (D'1'*D'10'*_TimingUnit100ms)&0xFFFF
_WaitMCU_To_StopWaterTimeout1sG EQU     ((D'1'*D'10'*_TimingUnit100ms)>>D'16')	; 1s
SetWaitMCU_ToStopWaterTimeout1s:
                        MOVLW   _WaitMCU_To_StopWaterTimeout1sG
                        MOVWF   TimeoutG
                        MOVLW   HIGH _WaitMCU_To_StopWaterTimeout1s
                        MOVWF   TimeoutH
                        MOVLW   LOW  _WaitMCU_To_StopWaterTimeout1s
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
