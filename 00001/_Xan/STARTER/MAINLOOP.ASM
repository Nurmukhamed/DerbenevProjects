
; ------------------------------- Main Loop ----------------------------------
;
;		Frequency = 256 Hz  <==>  Time = 4 ms

MainLoop
		clrwdt
		call	Clock
		call	Voltage
		call	Phase
		call	Relay
		call	Starter
		call	Indicator
		if_not_Tick0_125_then
			goto	MainLoop

; --------------------------------------------- 4 Hz only
		if_Alarm_then
			decf	AlarmCnt
		call	Display
		goto	MainLoop

