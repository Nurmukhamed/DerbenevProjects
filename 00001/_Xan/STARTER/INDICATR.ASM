
; ------------------------------- Indicator ----------------------------------
Indicator								;   Ok
;-----------------------------------------------------------------------------

;	Выбросить меандр.  Где реле, там 1/16.

Ind_Green
;	Net, NetDly, Relay, Alarm, 1Hz, Pulse16
;
;		if_Alarm_then
;			goto	Ind_Green_Off

		if_Net_then
			goto	Ind_Green_Rly
; ---------------------------------------------- Net = 0
		if_Relay_then
			goto	Ind_Green_Off
		goto	Ind_Green_0
			
Ind_Green_Rly	; ------------------------------ Net = 1
		if_Relay_then
			goto	Ind_Green_On
		goto	Ind_Green_1

; ----------------------------------------------
Ind_Green_0
		if_Pulse16_then
			goto	Ind_Green_On
		goto	Ind_Green_Off

Ind_Green_1
		if_Pulse16_then
			goto	Ind_Green_Off
		goto	Ind_Green_On

Ind_Green_On
		Green_Led_On
		goto	Ind_Yellow

Ind_Green_Off
		Green_Led_Off

;-----------------------------------------------------------------------------
Ind_Yellow
;	Gen, GenDly, Relay, Alarm, 1Hz, Pulse16
;
;		if_Alarm_then
;			goto	Ind_Yellow_Off

		if_Gen_then
			goto	Ind_Yellow_Rly
; ----------------------------------------------- Gen = 0
		if_not_Relay_then
			goto	Ind_Yellow_Off
		goto	Ind_Yellow_0
			
Ind_Yellow_Rly	; ------------------------------- Gen = 1
		if_not_Relay_then
			goto	Ind_Yellow_On
		goto	Ind_Yellow_1

; -----------------------------------------------
Ind_Yellow_0
		if_Pulse16_then
			goto	Ind_Yellow_On
		goto	Ind_Yellow_Off

Ind_Yellow_1
		if_Pulse16_then
			goto	Ind_Yellow_Off
		goto	Ind_Yellow_On

Ind_Yellow_On
		Yellow_Led_On
		goto	Ind_Red

Ind_Yellow_Off
		Yellow_Led_Off

;-----------------------------------------------------------------------------
Ind_Red
;	Alarm, 4Hz
		if_not_Alarm_then
			goto	Ind_Red_Off
		if_4Hz_then
			goto	Ind_Red_Off	; Meander if error.
Ind_Red_On
		Red_Led_On
		return
Ind_Red_Off
		Red_Led_Off
;
;		if_not_Net_then
;			return
;		if_not_Gen_then
;			return
;		if_Sync_then
;			Red_Led_On
		return

;-----------------------------------------------------------------------------

