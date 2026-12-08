;------------------------- Pins descriptions ------------------------

; PORTA
_NotPowerButton		EQU	0x0
_NotSelectButton	EQU	0x1
_LED_PS			EQU	0x2	; not used
_LED_SH			EQU	0x3
_PA4			EQU	0x4	; not used

_Init_A			EQU	(1<<_NotPowerButton)|(1<<_NotSelectButton)	; for input

; PORTB
_LED_ST			EQU	0x0
_LED_SEL0		EQU	0x1	;
_LED_SEL1		EQU	0x2	; 
_PWM			EQU	0x3
_DS1820 		EQU	0x4
_LED_SEL2		EQU	0x5
_ICSP_CLK		EQU	0x6

_PB_Test		EQU	0x7
;_ICSP_DAT		EQU	0x7

_Init_B			EQU	(1<<_DS1820)	;|(1<<_ICSP_CLK)|(1<<_ICSP_DAT)

;--------------------------------------------------------------------
; Temperature sensors
DSPORT_IN		EQU	PORTB
DSPORT_RAM		EQU	RAMportB
DSPORT_OUT		EQU	PORTB

DSTRIS			EQU	TRISB
;DSBIT			EQU	_DS1820
