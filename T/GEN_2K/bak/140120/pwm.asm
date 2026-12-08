;--------------------------------------------------------------------
; memory locations used:
;PWM_Level	EQU	BASERAM+0x02


;--------------------------------------------------------------------
; use 8-bit PWM resolution
PWM_Init:
			BANKSEL	TRISIO
			BSF	TRISIO,_GP2	; set PWM bit to INPUT
			CLRF	STATUS	; select bank 0
; set PWM period
			

; set PWM mode active HIGH
			MOVLW	(1<<CCP1M3)|(1<<CCP1M2)
			MOVWF	CCP1CON

		GOTO	PWM_LevelInit
			RETURN
;
;--------------------------------------------------------------------
PWM_LevelInit:
				CLRF	PWM_Level

; clear lower bits
				BCF	CCP1CON,DC1B1
				BCF	CCP1CON,DC1B0

			BCF	PIR1,TMR2IF
			CLRF	T2CON		; set TMR2 prescaler to 1
; enable TMR2
			BSF	T2CON,TMR2ON
; wait for TMR2 overflow
PWM_WaitStart:
			BTFSS	PIR1,TMR2IF
			GOTO	PWM_WaitStart
				
			BANKSEL	TRISIO
			BCF	TRISIO,_GP2	; set PWM bit to OUT
			CLRF	STATUS	; select bank 0


;				GOTO	UpdatePWM
;--------------------------------------------------------------------
; in: PWM_Level
UpdatePWM:
; use higher bits
				MOVF	PWM_Level,w
				MOVWF	CCPR1L
				RETURN
PWM_Stop:
				CLRF	CCPR1L
				BCF	CCP1CON,DC1B1
				BCF	CCP1CON,DC1B0

				RETURN
			