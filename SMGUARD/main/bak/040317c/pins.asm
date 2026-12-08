;----------------- Pins descriptions -----------------

; PORTA
_AN0			EQU	0x0
_MuxSel1		EQU	0x1
_AN2			EQU	0x2
_PA3			EQU	0x3
_NotEnableCurrentDet	EQU	0x4
_MuxSel2		EQU	0x5

_Init_A			EQU	(1<<_AN0)|(1<<_AN2)|(1<<_PA3)		; for input

; PORTB
_PB0			EQU	0x0
_PB1			EQU	0x1
_Out0			EQU	0x2
#define			TRIS_SENSOR2	TRISB,_Out0

_PWM_OUT		EQU	0x3	; out (PWM test)
_NotBlueLED		EQU	0x4
_ArmDisarmButton	EQU	_NotBlueLED	; dual-function
_DS1820			EQU	0x5
_SelectVoltageSource	EQU	_DS1820		; for measuring primary or secondary DC voltage
_MuxSel0		EQU	_DS1820		;

_WhiteLED		EQU	0x6
_BatteryLED		EQU	0x7

_Init_B			EQU	(1<<_PB0)|(1<<_PB1)

; PORTC
_Out1			EQU	0x0
_Out2			EQU	0x1
_TTX			EQU	0x2
_EE_SCL			EQU	0x3
_EE_SDA			EQU	0x4
_TRX			EQU	0x5
_PC6			EQU	0x6
_PC7			EQU	0x7

_Init_C			EQU	(1<<_EE_SDA)|(1<<_TRX)|(1<<_PC6)|(1<<_PC7)

;--------------------------------------------------------------------
DSPORT_OUT		EQU	LATB
DSPORT_IN		EQU	PORTB
DSTRIS			EQU	TRISB
DSBIT			EQU	_DS1820

