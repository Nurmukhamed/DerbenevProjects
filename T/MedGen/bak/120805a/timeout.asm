; Software timing support
; Modified: 2009-0621

_TimingUnit100ms        SET     D'1600'

;--------------------------------------------------------------------
_FinishedBeepTimeout 	EQU     (D'2'*_TimingUnit100ms)&0xFFFF	; 
_FinishedBeepTimeoutG  	EQU     ((D'2'*_TimingUnit100ms)>>D'16')
SetFinishedBeepTimeout:
                        MOVLW   _FinishedBeepTimeoutG
                        MOVWF   TimeoutG
                        MOVLW   HIGH _FinishedBeepTimeout
                        MOVWF   TimeoutH
                        MOVLW   LOW  _FinishedBeepTimeout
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
