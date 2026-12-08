;----------------- Pins descriptions --------------

;Port_A
_RedLED		EQU	.0
_GreenLED	EQU	.1
_Pulse2PBX	EQU	.2
_Pulse2Phone	EQU	.3

_Init_A		EQU	B'00010000'

;Port_B
_SerialPortTX	EQU	Port_B
_GetA		EQU	0	; bit 0 / IRQ

_TestA		EQU	.1	; bit 1
_Pulse2Test	EQU	.2	; bit 2
_GetKey		EQU	.7	; bit 7
_ResetA		EQU	.5	; bit 5	(out)
_ResetB		EQU	.6	; bit 6 (out)
_GetLatchA	EQU	.3	; bit 3 (in)
_GetLatchB	EQU	.4	; bit 4 (in)
_GetButton	EQU	.7	; button
_Init_B		EQU	B'10011001'	; input


