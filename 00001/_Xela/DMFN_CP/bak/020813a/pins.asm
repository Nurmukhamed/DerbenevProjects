;----------------- Pins descriptions --------------

; PORTA

_DTMF_Est	EQU	0x0	; in
_DTMF_Ack	EQU	0x1	; out
_DTMF_SD	EQU	0x2	; in

_EE_SCL		EQU	0x3	; out EE clock
_LOCK		EQU	0x4	; out

_EE_SDA		EQU	0x5	; in/out EE data

_Init_A1	EQU	(1<<_DTMF_Est)|(1<<_DTMF_SD)	; PIC to EE
_Init_A2	EQU	(1<<_DTMF_Est)|(1<<_DTMF_SD)|(1<<_EE_SDA)	; EE to PIC

; PORTB
_LS		EQU	0x0	; in
_Tone		EQU	0x1	; out
_RORL		EQU	0x2	; out - ring relay On
_PV_ON		EQU	0x3	; out - activate DC-DC converter 12>60V
_A		EQU	0x4	; out
_B		EQU	0x5	; out
_C		EQU	0x6	; out
_D		EQU	0x7	; out

_Init_B		EQU	(1<<_LS)

; PORTC

_KeyboardLED	EQU	0x0	; out
; keyboard pins
_C1		EQU	0x1	; in
_C2		EQU	0x2	; in
_C3		EQU	0x3	; in
_R1		EQU	0x4	; out
_R2		EQU	0x5	; out
_R3		EQU	0x6	; out
_R4		EQU	0x7	; out

_Init_C		EQU	(1<<_C1)|(1<<_C2)|(1<<_C3)

; PORTD
_ExitButton	EQU	0x0	; in
_RS232_RX	EQU	0x1	; in
_RS232_TX	EQU	0x2	; out
_PWR_Aok	EQU	0x3	; in
_RS485_DE	EQU	0x4	; out - Data Enable
_RS485_D	EQU	0x5	; out - Data (Out)
_RS485_R	EQU	0x6	; in - Data (in)
_PD7		EQU	0x7	; in - not used

_Init_D		EQU	(1<<_ExitButton)|(1<<_RS232_RX)|(1<<_PWR_Aok)|(1<<_RS485_R)|(1<<_PD7)

; PORTE
_PE0		EQU	0x0	; in - not used
_PE1		EQU	0x1	; in - not used
_PE2		EQU	0x2	; in - not used

_Init_E		EQU	(1<<_PE0)|(1<<_PE1)|(1<<_PE2)
