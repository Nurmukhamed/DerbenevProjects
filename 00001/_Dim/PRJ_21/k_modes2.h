T_KEY_MODE:
	DB	1
	DW	KEY_MODE1
	DB	2
	DW	SEND_R0_PC
	DB	3
	DW	SEND_R1_PC
	DB	4
	DW	KEY_MODE8
	DB	0FFH
;***************************************
T_KEY_MODE1:
	DB	1
	DW	KEY_MODE2
	DB	2
	DW	CHANGE_UP
	DB	3
	DW	CHANGE_DN
	DB	4
	DW	RET_TO_MAIN
	DB	0FFH
;***************************************
T_KEY_MODE2:
	DB	1
	DW	KEY_MODE3
	DB	2
	DW	CHANGE_UP
	DB	3
	DW	CHANGE_DN
	DB	4
	DW	RET_TO_MAIN
	DB	0FFH
;***************************************
T_KEY_MODE3:
	DB	1
	DW	KEY_MODE4
	DB	2
	DW	CHANGE_UP
	DB	3
	DW	CHANGE_DN
	DB	4
	DW	RET_TO_MAIN
	DB	0FFH
;***************************************
T_KEY_MODE4:
	DB	1
	DW	BUFFER_R0_VIEW
	DB	2
	DW	CHANGE_UP
	DB	3
	DW	CHANGE_DN
	DB	4
	DW	RET_TO_MAIN
	DB	0FFH
;***************************************
T_BUFFER_R0_VIEW:
	DB	1
	DW	BUFFER_R1_VIEW
	DB	2
	DW	INC_VPOINTER
	DB	3
	DW	DEC_VPOINTER
	DB	4
	DW	RET_TO_MAIN
	DB	0FFH
;***************************************
T_BUFFER_R1_VIEW:
	DB	1
	DW	KEY_MODE7
	DB	2
	DW	INC_VPOINTER
	DB	3
	DW	DEC_VPOINTER
	DB	4
	DW	RET_TO_MAIN
	DB	0FFH
****************************************
T_KEY_MODE7:
	DB	1
	DW	KEY_MODE8
	DB	2
	DW	CHANGE_UP
	DB	3
	DW	CHANGE_DN
	DB	4
	DW	RET_TO_MAIN
	DB	0FFH
;***************************************
T_KEY_MODE8:
	DB	1
	DW	KEY_MODE1
	DB	2
	DW	CHANGE_NRZ_INV_BIT
	DB	3
	DW	CHANGE_NRZ_INV_BIT
	DB	4
	DW	RET_TO_MAIN
	DB	0FFH
;***************************************
