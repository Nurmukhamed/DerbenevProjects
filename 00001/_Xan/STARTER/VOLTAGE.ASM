; -------------------------------- Voltage -----------------------------------

if_Net_then		macro
		btfsc	Stat_Flags, Net
		endm

if_not_Net_then		macro
		btfss	Stat_Flags, Net
		endm

if_NetDly_then		macro
		btfsc	Stat_Flags, NetDly
		endm

if_not_NetDly_then	macro
		btfss	Stat_Flags, NetDly
		endm

if_Gen_then		macro
		btfsc	Stat_Flags, Gen
		endm

if_not_Gen_then		macro
		btfss	Stat_Flags, Gen
		endm

if_GenDly_then		macro
		btfsc	Stat_Flags, GenDly
		endm

if_not_GenDly_then	macro
		btfss	Stat_Flags, GenDly
		endm


; -------------------------------- Voltage -----------------------------------

;	Проверяется наличие переменных напряжений и вырабатываются 
;	сигналы быстрые Net и Gen и задержанные NetDly и GenDly.

; ----------------------------------------------------------------------------
Voltage
		movlw	0xff
		if_Net1_then
			movwf	Net_Cnt
		if_Net2_then
			movwf	Net_Cnt

		movf	Net_Cnt
		if_not_zero_then
			decf	Net_Cnt

		movf	Net_Cnt
		if_not_zero_then
			bsf	Stat_Flags, Net
		if_zero_then
			bcf	Stat_Flags, Net

		movlw	0xff
		if_Gen1_then
			movwf	Gen_Cnt
		if_Gen2_then
			movwf	Gen_Cnt

		movf	Gen_Cnt
		if_not_zero_then
			decf	Gen_Cnt

		movf	Gen_Cnt
		if_not_zero_then
			bsf	Stat_Flags, Gen
		if_zero_then
			bcf	Stat_Flags, Gen

; -------------------------------------------------- Net & Gen are ready


		movlw	NET_DELAY
		if_Net_then
			goto	Volt_N
		if_not_NetDly_then
			movwf	NetDly_Cnt
		goto	Volt__N
Volt_N
		nop
		if_NetDly_then
			movwf	NetDly_Cnt
Volt__N
		if_not_Tick0_25_then
			goto	Volt___N
		movf	NetDly_Cnt
		if_not_zero_then
			decf	NetDly_Cnt
Volt___N
		movf	NetDly_Cnt
		if_not_zero_then
			goto	Volt____N
		if_Net_then
			bsf	Stat_Flags, NetDly
		if_not_Net_then
			bcf	Stat_Flags, NetDly
Volt____N

		movlw	GEN_DELAY
		if_Gen_then
			goto	Volt_D
		if_not_GenDly_then
			movwf	GenDly_Cnt
		goto	Volt__D
Volt_D
		nop
		if_GenDly_then
			movwf	GenDly_Cnt
Volt__D
		if_not_Tick0_25_then
			goto	Volt___D
		movf	GenDly_Cnt
		if_not_zero_then
			decf	GenDly_Cnt
Volt___D
		movf	GenDly_Cnt
		if_not_zero_then
			goto	Volt____D
		if_Gen_then
			bsf	Stat_Flags, GenDly
		if_not_Gen_then
			bcf	Stat_Flags, GenDly
Volt____D
; -------------------------------------------------- NetDly & GenDly are ready

		return

