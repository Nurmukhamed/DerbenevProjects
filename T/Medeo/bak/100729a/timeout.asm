; Software timing support
; Modified: 2009-0621

_TimingUnit100ms        SET     D'300'

;--------------------------------------------------------------------
_ManualModeTimeout 	EQU     (D'2'*D'10'*_TimingUnit100ms)&0xFFFF	; 2 sec
_ManualModeTimeoutG  	EQU     ((D'2'*D'10'*_TimingUnit100ms)>>D'16')
SetManualModeTimeout:
                        MOVLW   _ManualModeTimeoutG
                        MOVWF   TimeoutG
                        MOVLW   HIGH _ManualModeTimeout
                        MOVWF   TimeoutH
                        MOVLW   LOW  _ManualModeTimeout
                        MOVWF   TimeoutL
                        RETURN

_TimingUnit100ms        SET     D'500'
;--------------------------------------------------------------------
_AutoModeTimeout 	EQU     (D'2'*D'10'*_TimingUnit100ms)&0xFFFF	; 2 sec
_AutoModeTimeoutG  	EQU     ((D'2'*D'10'*_TimingUnit100ms)>>D'16')
SetAutoModeTimeout:
                        MOVLW   _AutoModeTimeoutG
                        MOVWF   TimeoutG
                        MOVLW   HIGH _AutoModeTimeout
                        MOVWF   TimeoutH
                        MOVLW   LOW  _AutoModeTimeout
                        MOVWF   TimeoutL
                        RETURN

_TimingUnit100ms        SET     D'300'
;--------------------------------------------------------------------
_ManualMeasureT_Timeout 	EQU     (D'2'*D'10'*_TimingUnit100ms)&0xFFFF	; 2 sec
_ManualMeasureT_TimeoutG  	EQU     ((D'2'*D'10'*_TimingUnit100ms)>>D'16')
SetManualMeasureT_Timeout:
                        MOVLW   _ManualMeasureT_TimeoutG
                        MOVWF   TimeoutG
                        MOVLW   HIGH _ManualMeasureT_Timeout
                        MOVWF   TimeoutH
                        MOVLW   LOW  _ManualMeasureT_Timeout
                        MOVWF   TimeoutL
                        RETURN

_TimingUnit100ms        SET     D'500'
;--------------------------------------------------------------------
_AutoMeasureT_Timeout 	EQU     (D'2'*D'10'*_TimingUnit100ms)&0xFFFF	; 2 sec
_AutoMeasureT_TimeoutG  	EQU     ((D'2'*D'10'*_TimingUnit100ms)>>D'16')
SetAutoMeasureT_Timeout:
                        MOVLW   _AutoMeasureT_TimeoutG
                        MOVWF   TimeoutG
                        MOVLW   HIGH _AutoMeasureT_Timeout
                        MOVWF   TimeoutH
                        MOVLW   LOW  _AutoMeasureT_Timeout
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
