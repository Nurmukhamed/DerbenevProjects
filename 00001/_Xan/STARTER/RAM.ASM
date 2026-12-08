
; ---------------------------------- Ram -------------------------------------


					; Clock
ClockPre	equ	0x0c	; byte
ClockCnt	equ	0x0d	; byte
ClockTicks	equ	0x0e	; Flags
Tick0_5		equ	7
Tick0_25	equ	6
Tick0_125	equ	5
Tick0_0625	equ	4
Pulse_16	equ	0

Net_Cnt		equ	0x10	; byte
Gen_Cnt		equ	0x11	; byte
NetDly_Cnt	equ	0x12	; byte
GenDly_Cnt	equ	0x13	; byte
Stat_Flags	equ	0x14	; Flags
Net		equ	0
Gen		equ	1
NetDly		equ	2
GenDly		equ	3

Phase_Flags	equ	0x19	; Flags
Sync		equ	0
Diff		equ	1
Null		equ	2
NewNull		equ	3

AlarmCnt	equ	0x20	; byte

Starter_Stat	equ	0x21	; byte
Starter_Timer	equ	0x22	; byte
Starter_Flags	equ	0x23	; Flags
On_Flag		equ	0
Alarm		equ	1

LCD_tmp		equ	0x2f

LCD_Value1	equ	Stat_Flags
LCD_Value2	equ	Phase_Flags
LCD_Value3	equ	NetDly_Cnt

