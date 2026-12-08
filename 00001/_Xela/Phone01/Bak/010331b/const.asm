;
; Constants
_A			EQU	D'1000'
_B			EQU	D'30'*D'1000000'/CLOCK/D'4'	;

_DetectionInterval	EQU	D'100'*_B/_A	; 16-bit value pulse width in (ms intervals)
_OffInterval		EQU	D'2000'*_B/_A	; 16-bit value in (ms intervals)

