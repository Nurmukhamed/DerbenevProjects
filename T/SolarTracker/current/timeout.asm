; Software timing support
; Modified: 2005-0225 (removed TABs)

_TimingUnit100ms        EQU     D'2'	; for testing	D'1700'
;--------------------------------------------------------------------
; about 2 sec for testing
_WaitTimeout          EQU     (D'20'*_TimingUnit100ms)&0xFFFF
_WaitTimeoutG         EQU     ((D'20'*_TimingUnit100ms)>>D'16')
SetWaitTimeout:
                        MOVLW   _WaitTimeoutG
                        MOVWF   TimeoutG
                        MOVLW   HIGH _WaitTimeout
                        MOVWF   TimeoutH
                        MOVLW   LOW _WaitTimeout
                        MOVWF   TimeoutL
                        RETURN

;--------------------------------------------------------------------
; about 30 sec for testing
_WaitMR_Timeout		        EQU     (D'300'*_TimingUnit100ms)&0xFFFF
_WaitMR_TimeoutG	        EQU     ((D'300'*_TimingUnit100ms)>>D'16')
SetMR_Timeout:
                        MOVLW   _WaitMR_TimeoutG
                        MOVWF   TimeoutG
                        MOVLW   HIGH _WaitMR_Timeout
                        MOVWF   TimeoutH
                        MOVLW   LOW _WaitMR_Timeout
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
