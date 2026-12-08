
; ----------------------------Subrs for Starter ------------------------------

Starter_Table_T
		movf	Starter_Stat, W
		andlw	0x07
		addwf	PCL
		retlw	0x04	;  2 sec
		retlw	0x1e	; 15 sec
		retlw	0x08	;  4 sec
		retlw	0x3c	; 30 sec
		retlw	0x10	;  8 sec
		retlw	0	; End
		retlw	0
		retlw	0

; ----------------------------------------------------------------------------
Starter_Table_F
		movf	Starter_Stat, W
		andlw	0x07
		addwf	PCL
		retlw	1	; On
		retlw	0	; Off
		retlw	1	; On
		retlw	0	; Off
		retlw	1	; On
		retlw	2	; End = Alarm
		retlw	0
		retlw	0

; ----------------------------------------------------------------------------
Starter_Zzz
		movlw	0xfc
		andwf	ClockPre, W
		if_zero_then
			goto	Starter_Z_
		decf	ClockPre
		decf	ClockPre
		decf	ClockPre	; Коррекция скорости часов.
Starter_Z_

		call	Starter_Z	;  1
		call	Starter_Z	;  2
		call	Starter_Z
		call	Starter_Z
		call	Starter_Z
		call	Starter_Z
		call	Starter_Z
		call	Starter_Z
		call	Starter_Z
		call	Starter_Z	; 10

		clrwdt

		call	Starter_Z	; 11
		call	Starter_Z
		call	Starter_Z
		call	Starter_Z
		call	Starter_Z
		call	Starter_Z
		call	Starter_Z
		call	Starter_Z
		call	Starter_Z	; 19

		return

Starter_Z
		Starter_On
		nop
		nop
		nop
		nop
		Starter_Off
		nop
		nop
		nop
		nop
		Starter_On
		nop
		nop
		nop
		nop
		Starter_Off
		return

; ----------------------------------------------------------------------------
Starter_End
		clrf	Starter_Stat
		clrf	Starter_Timer
		clrf	Starter_Flags
		return

; ----------------------------------------------------------------------------

