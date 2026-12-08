
; --------------------------------- Relay ------------------------------------
									;   Ok
; ----------------------------------------------------------------------------

Relay
;	NetDly, GenDly, Sync

		if_Sync_then
			goto	Relay_
		nop
		nop
		nop
		nop
		nop
		nop
		nop
		nop
		nop
		return

Relay_
		if_not_NetDly_then
			goto	Relay_GenDly
		nop
		nop
		nop
		goto	Set_Relay_Off

Relay_GenDly
		if_GenDly_then
			goto	Set_Relay_On
		goto	Set_Relay_Off

Set_Relay_On
		nop
		Relay_On
		return
	
Set_Relay_Off
		Relay_Off
		return


