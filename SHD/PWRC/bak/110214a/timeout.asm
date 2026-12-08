; Software timing support
; Modified: 2009-0621

_TimingUnit100ms        SET     D'1600'

;--------------------------------------------------------------------
_DisplayPhaseTime 	EQU     (D'1'*D'1'*D'4'*_TimingUnit100ms)&0xFFFF	;
_DisplayPhaseTimeG  	EQU     ((D'1'*D'1'*D'4'*_TimingUnit100ms)>>D'16')
SetDisplayPhaseTimeTimeout:
                        MOVLW   _DisplayPhaseTimeG
                        MOVWF   TimeoutG
                        MOVLW   HIGH _DisplayPhaseTime
                        MOVWF   TimeoutH
                        MOVLW   LOW  _DisplayPhaseTime
                        MOVWF   TimeoutL
                        RETURN

;--------------------------------------------------------------------
_DisplayVoltageTime 	EQU     (D'1'*D'1'*D'10'*_TimingUnit100ms)&0xFFFF	;
_DisplayVoltageTimeG  	EQU     ((D'1'*D'1'*D'10'*_TimingUnit100ms)>>D'16')
SetDisplayVoltageTimeTimeout:
                        MOVLW   _DisplayVoltageTimeG
                        MOVWF   TimeoutG
                        MOVLW   HIGH _DisplayVoltageTime
                        MOVWF   TimeoutH
                        MOVLW   LOW  _DisplayVoltageTime
                        MOVWF   TimeoutL
                        RETURN

_TimingUnit100ms        SET     D'1000'
;--------------------------------------------------------------------
_IdleTime 		EQU     (D'1'*D'5'*D'10'*_TimingUnit100ms)&0xFFFF	;
_IdleTimeG  		EQU     ((D'1'*D'5'*D'10'*_TimingUnit100ms)>>D'16')
SetIdleTimeout:
                        MOVLW   _IdleTimeG
                        MOVWF   TimeoutG
                        MOVLW   HIGH _IdleTime
                        MOVWF   TimeoutH
                        MOVLW   LOW  _IdleTime
                        MOVWF   TimeoutL
                        RETURN

;--------------------------------------------------------------------
_MainStartupTime	EQU     (D'1'*D'1'*D'3'*_TimingUnit100ms)&0xFFFF	;
_MainStartupTimeG	EQU     ((D'1'*D'1'*D'3'*_TimingUnit100ms)>>D'16')
SetMainStartupTimeout:
                        MOVLW   _MainStartupTimeG
                        MOVWF   TimeoutG
                        MOVLW   HIGH _MainStartupTime
                        MOVWF   TimeoutH
                        MOVLW   LOW  _MainStartupTime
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
