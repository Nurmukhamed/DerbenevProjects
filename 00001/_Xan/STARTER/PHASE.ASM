; --------------------------------- Phase ------------------------------------
									;   Ok
if_Sync_then		macro
		btfsc	Phase_Flags, Sync
		endm

if_not_Sync_then	macro
		btfss	Phase_Flags, Sync
		endm

; ----------------------------------------------------------------------------

;	Net1, Net2, Gen1, Gen2 ==> Sync

; ----------------------------------------------------------------------------
Phase
		if_not_Net1_then
			goto	Phase_1
		if_Gen2_then
			bsf	Phase_Flags, Diff
Phase_1
		if_not_Net2_then
			goto	Phase_2
		if_Gen1_then
			bsf	Phase_Flags, Diff

Phase_2	; ------------------------------------------- Если противофазные, Diff

		bsf	Phase_Flags, NewNull
		if_Net1_then
			bcf	Phase_Flags, NewNull
		if_Gen2_then
			bcf	Phase_Flags, NewNull
		if_Net2_then
			bcf	Phase_Flags, NewNull
		if_Gen1_then
			bcf	Phase_Flags, NewNull

		btfss	Phase_Flags, NewNull
			goto	Phase_3
		nop
		bsf	Phase_Flags, Null		; Null = Yes
		goto	Phase_4
Phase_3
		btfsc	Phase_Flags, Null
			bcf	Phase_Flags, Diff	; Сброс задним фронтом
		bcf	Phase_Flags, Null		; Null = No

; ------------------------------------------- Все нули
Phase_4
		bcf	Phase_Flags, Sync
		btfsc	Phase_Flags, Diff
			goto	Phase_6

		btfsc	Phase_Flags, Null
			bsf	Phase_Flags, Sync
		return
Phase_6
		nop
		return

