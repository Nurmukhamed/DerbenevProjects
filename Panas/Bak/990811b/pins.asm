;----------------- Pins descriptions --------------

;Port_A
_RedLED		EQU	.0
_GreenLED	EQU	.1
_Pulse2PBX	EQU	.2
_Pulse2Phone	EQU	.3

_Init_A		EQU	B'00000000'

;Port_B
_SerialPortTX	EQU	Port_B
_TX		EQU	0	; serial output transmit signal

_TestA		EQU	.1	; bit 1
_Pulse2Test	EQU	.2	; bit 2
_GetKey		EQU	.7	; bit 7
_ResetA		EQU	.5	; bit 5	(out)
_ResetB		EQU	.6	; bit 6 (out)
_GetLatchA	EQU	.3	; bit 3 (in)
_GetLatchB	EQU	.4	; bit 4 (in)
_GetButton	EQU	.7	; button
_Init_B		EQU	B'10011000'	; input

;**************************************************************************************************
;			Pin Assignements
;**************************************************************************************************
#define RX_MASK 0x10		; RX pin is connected to RA4, ie. bit 4
#define	RX_Pin	Port_A,4	; RX Pin : RA4
#define	RX	RxTemp,4

#define	_txmtProgress	SerialStatus,0
#define	_txmtEnable	SerialStatus,1

#define	_rcvProgress	SerialStatus,2
#define	_rcvOver	SerialStatus,3
#define	_ParityErr	SerialStatus,4
#define	_FrameErr	SerialStatus,5

#define	_parityBit	SerialStatus,7

