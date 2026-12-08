;----------------- Pins descriptions -----------------

; PORTA
_PA0			EQU	0x0	; not used
_PA1			EQU	0x1	; not used
_RingVoltageEnable	EQU	0x2	; not (currently) used
_KCLOCK			EQU	0x3	; ME keyboard interface clock
_KDATA			EQU	0x4	; ME keyboard interface data
_DTMF_SD		EQU	0x5	; 

_Init_A			EQU	(1<<_DTMF_SD)	;

; PORTB
_RingEnable		EQU	0x0	;
_OH_DET			EQU	0x1	
_DTMF_EST		EQU	0x2
_DTMF_ACK		EQU	0x3	;
_BRIDGE_A		EQU	0x4
_BRIDGE_B		EQU	0x5
_BRIDGE_C		EQU	0x6
_BRIDGE_D		EQU	0x7

_Init_B			EQU	(1<<_OH_DET)|(1<<_DTMF_EST)

; PORTC
_PC0			EQU	0x0	;  not used
_TONE_GEN		EQU	0x1
_ActLED			EQU	0x2
_ME_LED			EQU	0x3
_TTX			EQU	0x4
_TRX			EQU	0x5
_FBUS_TX		EQU	0x6	; hardware TX
_FBUS_RX		EQU	0x7	; hardware RX

_Init_C			EQU	(1<<_TRX)|(1<<_FBUS_TX)|(1<<_FBUS_RX)

