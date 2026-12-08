; Software timing support
; Modified: 2005-0225 (removed TABs)

_TimingUnit100ms        EQU     D'567'
;--------------------------------------------------------------------
_PowerupTimeout          EQU     (D'30'*_TimingUnit100ms)&0xFFFF
_PowerupTimeoutG         EQU     ((D'30'*_TimingUnit100ms)>>D'16')
SetPowerupTimeout:
                        MOVLW   _PowerupTimeoutG
                        MOVWF   TimeoutG
                        MOVLW   HIGH _PowerupTimeout
                        MOVWF   TimeoutH
                        MOVLW   LOW _PowerupTimeout
                        MOVWF   TimeoutL
                        RETURN

;--------------------------------------------------------------------
Set1secTimeout:
_1secTimeout           EQU     (D'10'*_TimingUnit100ms)&0xFFFF
_1secTimeoutG          EQU     ((D'10'*_TimingUnit100ms)>>D'16')
                        MOVLW   _1secTimeoutG
                        MOVWF   TimeoutG
                        MOVLW   HIGH _1secTimeout
                        MOVWF   TimeoutH
                        MOVLW   LOW _1secTimeout
                        MOVWF   TimeoutL
			RETURN

;--------------------------------------------------------------------
Set5secTimeout:
_5secTimeout          EQU     (D'50'*_TimingUnit100ms)&0xFFFF
_5secTimeoutG         EQU     ((D'50'*_TimingUnit100ms)>>D'16')
                        MOVLW   _5secTimeoutG
                        MOVWF   TimeoutG
                        MOVLW   HIGH _5secTimeout
                        MOVWF   TimeoutH
                        MOVLW   LOW _5secTimeout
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
