;----------------- Pins descriptions --------------

;Port_A

_SerialPortTX	EQU	Port_B
_TX		EQU	0	; serial output transmit signal

_Init_A		EQU	B'00010000'	; RX-in (a4)

;Port_B
_GreenLEDon	EQU	2	; out (Green LED indicator)
_RedLEDon	EQU	1	; out (Red LED indicator)
_ProgVoltage	EQU	5	; out (Programming Voltage 13V) Active LOW
_ProgrData	EQU	7	; in/out data
_ProgrClock	EQU	6	; out
_Vss		EQU	4	; Vss (Ground) on
_Vdd		EQU	3	; Vdd (+5V) power


_Init_B0	EQU	B'00000000'	; for Out
_Init_B1	EQU	B'10000000'	; for Read Mode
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


