;----------------- Pins descriptions --------------

;--------------------------------------------------------------------
; GPIO
_Out		EQU	0x0	; out (PWM)
_GreenLED	EQU	0x1	; out
_NotZeroDet	EQU	0x2	; AC zero voltage detector (0V=zero voltage)
_NotButton	EQU	0x3	; in - active low level (if pressed)
_GP4		EQU	0x4	; resonator
_GP5		EQU	0x5	; resonator

_Init_GPIO		EQU	(1<<_GP5)|(1<<_GP4)|(1<<_NotZeroDet)|(1<<_NotButton)


