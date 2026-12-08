;----------------- Pins descriptions --------------

;Port_A
; Register select for LCD
_RS		EQU	0	; out

; Read/Write for LCD
_RW		EQU	1	; out
; bits 0,1,2 are used for keyboard polling as well

; Enable signal for LCD
_E		EQU	3	; out

_SerialPortTX	EQU	Port_B
_TX		EQU	0	; serial output transmit signal

_Init_A		EQU	B'00010000'	; everything's set to Out except RX

;Port_B
_LED_Data	EQU	Port_B	; in/out (RB7..RB4 equal DB7..DB4 for LCD)

Port9		EQU	Port_B
_Speaker	EQU	1	; out (Speaker)
_GreenLEDon	EQU	2	; out (Green LED indicator)
_RedLEDon	EQU	3	; out (Red LED indicator)
_InfraRedData	EQU	3

_Init_B0	EQU	B'00001000'	; for Out
_Init_B1	EQU	B'11110000'	; when In for LED Data

; Other
_BF		EQU	7	; busy bit of LCD status register

;**************************************************************************************************
;			Pin Assignements
;**************************************************************************************************
#define RX_MASK 0x10		; RX pin is connected to RA4, ie. bit 4
#define	RX_Pin	Port_A,4	; RX Pin : RA4
#define	RX	RxTemp,4

#define	TX	_SerialPortTX,_TX		; 



#define	_txmtProgress	SerialStatus,0
#define	_txmtEnable	SerialStatus,1

#define	_rcvProgress	SerialStatus,2
#define	_rcvOver	SerialStatus,3
#define	_ParityErr	SerialStatus,4
#define	_FrameErr	SerialStatus,5

#define	_parityBit	SerialStatus,7


