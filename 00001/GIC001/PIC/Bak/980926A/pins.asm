;----------------- Pins descriptions --------------

;Port_A
GIC		EQU	0

_SerialPortTX	EQU	Port_B
_TX		EQU	0	; serial output transmit signal

_Init_A		EQU	B'00010001'	; RX-in (a4)

;Port_B
_LED_Data	EQU	Port_B	; in/out (RB7..RB4 equal DB7..DB4 for LCD)

Port9		EQU	Port_B
_Speaker	EQU	1	; out (Speaker)
_GreenLEDon	EQU	2	; out (Green LED indicator)
_RedLEDon	EQU	3	; out (Red LED indicator)
_InfraRedData	EQU	3

_Init_B0	EQU	B'00001000'	; for Out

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


