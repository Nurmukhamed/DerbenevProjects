; PIC 16F877
; 0C..4F - register file 20..7Fh (on page #0)

; port mirror variables 
RAMportA		EQU	0x20	; Memory register for PortA
RAMportB		EQU	0x21	; Memory register for PortB
RAMportC		EQU	0x22	; Memory register for PortC
RAMportD		EQU	0x23	; Memory register for PortD
RAMportE		EQU	0x24	; Memory register for PortE

temp			EQU	0x25
Offset			EQU	0x26
LED_Digit		EQU	0x27

