;------------------------ Pins descriptions -------------------------

;--------------------------------------------------------------------
; PORTA
_T_SENSOR0_IO		EQU	0x0
_T_SENSOR0_I1		EQU	0x1
_T_SENSOR0_I2		EQU	0x2
_T_SENSOR0_I3		EQU	0x3
_RA4			EQU	0x4	; not used
_RA5			EQU	0x5	; not used

_Init_A			EQU	(1<<_T_SENSOR0_IO)|(1<<_T_SENSOR0_I1)|(1<<_T_SENSOR0_I2)		; for input

;--------------------------------------------------------------------
; PORTB
_RB0			EQU	0x0	; not used
_RB1			EQU	0x1	; not used
_RB2			EQU	0x2	; not used
_PB3			EQU	0x3	; not used
_ActLED			EQU	0x4
_DC_ENABLE		EQU	0x5
_DATA_IN_D6		EQU	0x6
_DATA_IN_D7		EQU	0x7

_Init_B			EQU	(1<<_DATA_IN_D6)|(1<<_DATA_IN_D7)

;--------------------------------------------------------------------
; PORTC
_DATA_IN_D0		EQU	0x0
_DATA_IN_D1		EQU	0x1
_DATA_IN_D2		EQU	0x2
_DATA_IN_D3		EQU	0x3
_DATA_IN_D4		EQU	0x4
_DATA_IN_D5		EQU	0x5
_TERM_TX		EQU	0x6
_TERM_RX		EQU	0x7

_Init_C			EQU	(1<<_DATA_IN_D0)|(1<<_DATA_IN_D1)|(1<<_DATA_IN_D2)|(1<<_DATA_IN_D3)|(1<<_DATA_IN_D4)|(1<<_DATA_IN_D5)	;|(1<<_TERM_RX)

;--------------------------------------------------------------------
; PORTD
_DATA_OUT_D0		EQU	0x0
_DATA_OUT_D1		EQU	0x1
_DATA_OUT_D2		EQU	0x2
_DATA_OUT_D3		EQU	0x3
_DATA_OUT_D4		EQU	0x4
_DATA_OUT_D5		EQU	0x5
_DATA_OUT_D6		EQU	0x6
_DATA_OUT_D7		EQU	0x7

_Init_D			EQU	0x00	; out

;--------------------------------------------------------------------
_Init_E			EQU	0x00	; out

;--------------------------------------------------------------------
; Temperature sensors
DSPORT0_IN		EQU	PORTA
DSPORT0_OUT		EQU	LATA
DSPORT1_IN		EQU	PORTA
DSPORT1_OUT		EQU	LATA
DSPORT2_IN		EQU	PORTA
DSPORT2_OUT		EQU	LATA
DSPORT3_IN		EQU	PORTA
DSPORT3_OUT		EQU	LATA
DSTRIS0			EQU	TRISA
DSTRIS1			EQU	TRISA
DSTRIS2			EQU	TRISA
DSTRIS3			EQU	TRISA
DSBIT0			EQU	_T_SENSOR0_IO
DSBIT1			EQU	_T_SENSOR0_I1
DSBIT2			EQU	_T_SENSOR0_I2
DSBIT3			EQU	_T_SENSOR0_I3
