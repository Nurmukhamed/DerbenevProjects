;--------------------------------------------------------------------
_TransparentModeTimeoutG	EQU	0x40
_TransparentModeTimeout		EQU	0xFFFF
SetTransparentModeTimeout:
				MOVLW	_TransparentModeTimeoutG
				MOVWF	TimeoutG
				MOVLW	HIGH _TransparentModeTimeout
				MOVWF	TimeoutH
				MOVLW	LOW _TransparentModeTimeout
				MOVWF	TimeoutL
				RETURN

;--------------------------------------------------------------------
_CorrectionTimeoutG		EQU	0x01
_CorrectionTimeout		EQU	0xFFFF
SetCorrectionTimeout:
				MOVLW	_CorrectionTimeoutG
				MOVWF	TimeoutG
				MOVLW	HIGH _CorrectionTimeout
				MOVWF	TimeoutH
				MOVLW	LOW _CorrectionTimeout
				MOVWF	TimeoutL
				RETURN

;--------------------------------------------------------------------
_CU_AnswerTimeoutG		EQU	0x00
_CU_AnswerTimeout		EQU	0x1FFF
SetCU_AnswerTimeout:    
				MOVLW	_CU_AnswerTimeoutG
				MOVWF	TimeoutG
				MOVLW	HIGH _CU_AnswerTimeout
				MOVWF	TimeoutH
				MOVLW	LOW  _CU_AnswerTimeout
				MOVWF	TimeoutL
				RETURN

;--------------------------------------------------------------------
_CU_IntercommandTimeoutG	EQU	0x00
_CU_IntercommandTimeout		EQU	0x3FFF
SetCU_IntercommandTimeout:
				MOVLW	_CU_IntercommandTimeoutG
				MOVWF	TimeoutG
				MOVLW	HIGH _CU_IntercommandTimeout
				MOVWF	TimeoutH
				MOVLW	LOW  _CU_IntercommandTimeout
				MOVWF	TimeoutL
				RETURN

;--------------------------------------------------------------------
_CU_IntercommandShortTimeoutG	EQU	0x00
_CU_IntercommandShortTimeout	EQU	0x00FF
SetCU_IntercommandShortTimeout:
				MOVLW	_CU_IntercommandShortTimeoutG
				MOVWF	TimeoutG
				MOVLW	HIGH _CU_IntercommandShortTimeout
				MOVWF	TimeoutH
				MOVLW	LOW  _CU_IntercommandShortTimeout
				MOVWF	TimeoutL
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
                        BRA     IncElapsedTime0
                        INCFSZ  ElapsedTimeH,f
                        BRA     IncElapsedTimeRet
                        INCF    ElapsedTimeG,f
                        RETURN
IncElapsedTime0:
                        BRA     IncElapsedTimeRet
IncElapsedTimeRet:
                        RETURN

;--------------------------------------------------------------------
; Fixed timing: 15 cycles (incl. CALL)
TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare highest bytes
                        MOVF    TimeoutG,w               ;
                        SUBWF   ElapsedTimeG,w           ; W:=ElapsedTimeG-nn
                        BNZ     TimeoutCheckTimeoutG              	; ElapsedTimeH>SpecifiedTimeH
; Compare higher bytes
                        MOVF    TimeoutH,w               ;
                        SUBWF   ElapsedTimeH,w           ; W:=ElapsedTimeH-nn
                        BNZ     TimeoutCheckTimeoutL
; Compare lower bytes
                        MOVF    TimeoutL,W               ;
                        SUBWF   ElapsedTimeL,w           ;W:=ElapsedTimeL-nn
                        BNC     TimeoutCheckExit
                        NOP
; If ElapsedTime>Timeout Value then we're here
TimeoutCheckTimeout:
                        BSF     STATUS,Z
                        RETLW   0x00            ; Timeout has been reached
TimeoutCheckTimeoutG:
                        BRA     TimeoutCheckTimeoutG1
TimeoutCheckTimeoutG1:
                        NOP
TimeoutCheckTimeoutL:
                        NOP
                        BNC     TimeoutCheckExit
                        NOP
                        BSF     STATUS,Z
                        RETLW   0x00            ; Timeout has been reached
TimeoutCheckExit:
                        BCF     STATUS,Z        ; Timeout hasn't been reached
                        RETLW   0x01

