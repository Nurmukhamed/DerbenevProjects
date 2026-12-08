;PIC 16F84
;0C..4F - register file

; Variables
RAMportA		EQU	0Ch	; Memory register for PortA
RAMportB		EQU	0Dh	; Memory register for PortA

Flag			EQU	0Eh
_DialingDetected	EQU	.0	; bit 0
_RingBit		EQU	.1	; bit 1
TimeCounter		EQU	0Fh

