
; -------------------------------- Starter -----------------------------------

if_Alarm_then	macro
		movf	AlarmCnt
		if_not_zero_then
		endm

if_not_Alarm_then	macro
		movf	AlarmCnt
		if_zero_then
		endm

; ----------------------------------------------------------------------------

Starter
		if_Net_then
			goto	Starter_End
		if_Gen_then
			goto	Starter_End
		if_NetDly_then
			goto	Starter_End
		if_GenDly_then
			goto	Starter_End	; Если хоть одно напряжение...

		if_not_Tick0_5_then
			goto	Starter_

		movf	Starter_Timer		; Продвижение таймера.
		if_not_zero_then
			decf	Starter_Timer
Starter_
; ----------------------------------------------------------------------------

		movf	Starter_Timer
		if_not_zero_then
			goto	Starter__

; ------------------------------------------------ Таймер дошел до нуля.
		btfss	Starter_Flags, Alarm
			goto	Starter_New

; ------------------------------------------------ Стартовать не удалось.
		if_not_Alarm_then
			incf	AlarmCnt
		return

; ------------------------------------------------ Изменение состояния.
Starter_New
		call	Starter_Table_T		; Got new status
		movwf	Starter_Timer

		call	Starter_Table_F
		movwf	Starter_Flags

		incf	Starter_Stat

; ------------------------------------------------ Состояние не меняется.
Starter__
		btfsc	Starter_Flags, On_Flag
			call	Starter_Zzz
		return
