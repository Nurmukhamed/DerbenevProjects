;--------------------------------------------------------------------
; Timing: 11
TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare higher bytes
			MOVF	TimeoutH,W		;
			SUBWF	ElapsedTimeH,w		;W:=ElapsedTimeH-nn
			BTFSS	STATUS,Z
			GOTO	Cmpr_notz
; Compare lower bytes
			MOVF	TimeoutL,W		;
			SUBWF	ElapsedTimeL,w		;W:=ElapsedTimeL-nn
			BTFSS	STATUS,C		;C=0 of (-) ElapsedTimeL<SpecifiedTimeL
			RETLW	0x01			; Timeout hasn't been reached
			RETLW	0x00
Cmpr_notz:
			NOP
			BTFSS	STATUS,C		;C=0 of (-) ElapsedTimeL<SpecifiedTimeL
			RETLW	0x01			; Timeout hasn't been reached
; If ElapsedTime>Timeout Value then we're here
			RETLW	0x00

