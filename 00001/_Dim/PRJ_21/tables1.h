;***************************************
T_SPEED_R:
	DB	1,S9600		;default
	DB	2,S150
	DB	3,S300
	DB	4,S600
	DB	5,S1200
	DB	6,S2400
	DB	7,S4800
	DB	8,S9600
	DB	9,S19200
	DB	10,S38400
	DB	11,S57600
	DB	12,S115200
	DB	0FFH
;***************************************
T_SPEED_T:
	DB	2
	DW	SH1200
	DB	3
	DW	SH2400
	DB	4
	DW	SH4800
	DB	5
	DW	SH9600
	DB	6
	DW	SH19200
	DB	7
	DW	SH38400
	DB	8
	DW	SH57600
	DB	9
	DW	SH115200
	DB	0FFH
;***************************************
T_DISP_SPEED:
	DB	1
	DB	"  300",0FFH
	DB	2
	DB	" 1200",0FFH
	DB	3
	DB	" 2400",0FFH
	DB	4
	DB	" 4800",0FFH
	DB	5
	DB	" 9600",0FFH
	DB	6
	DB	"19200",0FFH
	DB	7
	DB	"38400",0FFH
	DB	8
	DB	"57600",0FFH
	DB	9
	DB	" 115K",0FFH
	DB	00H
;***************************************
R_DISP_SPEED:
	DB	1
	DB	" Auto",0FFH
	DB	2
	DB	"  150",0FFH
	DB	3
	DB	"  300",0FFH
	DB	4
	DB	"  600",0FFH
	DB	5
	DB	" 1200",0FFH
	DB	6
	DB	" 2400",0FFH
	DB	7
	DB	" 4800",0FFH
	DB	8
	DB	" 9600",0FFH
	DB	9
	DB	"19200",0FFH
	DB	10
	DB	"38400",0FFH
	DB	11
	DB	"57600",0FFH
	DB	12
	DB	" 115K",0FFH
	DB	00H
;***************************************
T_AUTOBAUD:			;F_Crystal=14318KHz, T1M=1.
	DW	25119,22725	;150
	DW	12561,11361	;300
	DW	6282,5679	;600
	DW	3141,2838	;1200
	DW	1572,1419	;2400
	DW	786,708		;4800
	DW	393,336		;(393,354) ;9600
	DW	198,150		;(198,177) ;19200
	DW	99,70		;(99,87)   ;38400
	DW	69,40		;(69,57)   ;57600
	DW	34,8		;(33,27)   ;115K
;***************************************
T_BUFFERS:
	DB	VPOINTER0
	DB	POINTER0
	DW	STACK_R0
	DW	TOP_R0
	DB	VPOINTER1
	DB	POINTER1
	DW	STACK_R1
	DW	TOP_R1
;	DB	VPOINTER2
;	DB	POINTER2
;	DW	STACK_R2
;	DW	TOP_R2
;***************************************
