;----------------- Pins descriptions --------------

;Port_A

_SerialPortTX	EQU	Port_B
_TX		EQU	0	; serial output transmit signal

_Init_A		EQU	B'00010000'	; everything's set to Out except RX

;Port_B

_Speaker	EQU	1	; out (Speaker)
_ButtonState	EQU	2	; button
_MX_State	EQU	3	; multiplexer output
_EnableRelays	EQU	7	; enable signal for relays (active 0)

_Init_B0	EQU	B'00001100'	; for Out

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


