;------------------------- Pins descriptions ------------------------

; GPIO
_T_ADC		EQU	0x0
_V_REF		EQU	0x1
_FAN_VoltageADC	EQU	0x2
_GP3		EQU	0x3	; input only /NotMCLR - not used here
_OverheatOut	EQU	0x4	; OSC2/CLKOUT
_PWM_Out	EQU	0x5	; OSC1/CLKIN

_Init_GPIO	EQU	(1<<_T_ADC)|(1<<_V_REF)|(1<<_FAN_VoltageADC)	; for input
