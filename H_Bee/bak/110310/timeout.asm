; Software timing support
; Modified: 

_TimingUnit100ms        SET     D'900'
;--------------------------------------------------------------------
_PowerupTimeout          EQU     (D'10'*_TimingUnit100ms)&0xFFFF
_PowerupTimeoutG         EQU     ((D'10'*_TimingUnit100ms)>>D'16')
SetPowerupTimeout:
                        MOVLW   _PowerupTimeoutG
                        MOVWF   TimeoutG
                        MOVLW   HIGH _PowerupTimeout
                        MOVWF   TimeoutH
                        MOVLW   LOW _PowerupTimeout
                        MOVWF   TimeoutL
                        RETURN

_TimingUnit100ms        SET     D'1200'
;--------------------------------------------------------------------
SetWaitTemperatureTimeout:
_WaitTemperatureTimeout		EQU     (D'10'*_TimingUnit100ms)&0xFFFF
_WaitTemperatureTimeoutG	EQU     ((D'10'*_TimingUnit100ms)>>D'16')
                        	MOVLW   _WaitTemperatureTimeoutG
                        	MOVWF   TimeoutG
                        	MOVLW   HIGH _WaitTemperatureTimeout
                        	MOVWF   TimeoutH
                        	MOVLW   LOW _WaitTemperatureTimeout
                        	MOVWF   TimeoutL
				RETURN

;--------------------------------------------------------------------
SetShowTemperatureTimeout:
_ShowTemperatureTimeout		EQU     (D'1'*_TimingUnit100ms)&0xFFFF
_ShowTemperatureTimeoutG	EQU     ((D'1'*_TimingUnit100ms)>>D'16')
                        	MOVLW   _ShowTemperatureTimeoutG
                        	MOVWF   TimeoutG
                        	MOVLW   HIGH _ShowTemperatureTimeout
                        	MOVWF   TimeoutH
                        	MOVLW   LOW _ShowTemperatureTimeout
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
