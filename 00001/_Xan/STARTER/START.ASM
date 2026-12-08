
; --------------------------------- Start ------------------------------------
Start
;-----------------------------------------------------------------------------
;	Всё почистить, установить Option, проверить флаг WDT.

		clrf	Port_A
		clrf	Port_B
		clrf	IntCon

		clrf	ClockPre
		clrf	ClockCnt
		clrf	ClockTicks
		clrf	Net_Cnt
		clrf	Gen_Cnt
		clrf	NetDly_Cnt
	mvi	NetDly_Cnt, 8
		clrf	GenDly_Cnt
		clrf	Stat_Flags
		clrf	Phase_Flags
		clrf	AlarmCnt
		clrf	Starter_Timer
		clrf	Starter_Stat
		clrf	Starter_Flags

		bsf	Status, RP0		; Первая страница
		  mvi	OptionReg, 22h		; T0CE = 1, PS = 8
		  bcf	OptionReg, RBPull	; Включить нагрузки на входах
		  mvi	Tris_A,	Init_A
		  mvi	Tris_B,	Init_B
		bcf	Status, RP0		; Нулевая страница
		btfsc	Status, T_Out
			goto	Start2
; Если WDT
		decf	AlarmCnt		; При сбое будет мигать.
		goto	MainLoop

;-----------------------------------------------------------------------------
Start2
		Red_Led_On
		Yellow_Led_On
		Green_Led_On
Start_Loop
		clrwdt
		decfsz	ClockPre
			goto	Start_Loop
		decfsz	ClockCnt
			goto	Start_Loop

		Red_Led_Off
		Yellow_Led_Off
		Green_Led_Off
		goto	MainLoop

;-----------------------------------------------------------------------------
