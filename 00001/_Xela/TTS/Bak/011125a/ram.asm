; PIC 16F877
; 0C..4F - register file 20..7Fh (on page #0)

; port mirror variables 
RAMportA		EQU	0x20	; Memory register for PortA
RAMportB		EQU	0x21	; Memory register for PortB
RAMportC		EQU	0x22	; Memory register for PortC
RAMportD		EQU	0x23	; Memory register for PortD
RAMportE		EQU	0x24	; Memory register for PortE

RAMportAtemp		EQU	0x25	; Memory register for PortA
RAMportBtemp		EQU	0x26	; Memory register for PortB
RAMportCtemp		EQU	0x27	; Memory register for PortC
RAMportDtemp		EQU	0x28	; Memory register for PortD
RAMportEtemp		EQU	0x29	; Memory register for PortE

temp			EQU	0x2A
Offset			EQU	0x2B
LED_Digit		EQU	0x2C

ButtonState		EQU	0x2D
LED_temp		EQU	0x2E
LED_DataH		EQU	0x2F
LED_DataL		EQU	0x30
CurrentDigit		EQU	0x31
TempCount		EQU	0x32

TimeoutG		EQU	0x33
TimeoutH		EQU	0x34
TimeoutL		EQU	0x35
ElapsedTimeG		EQU	0x36
ElapsedTimeH		EQU	0x37
ElapsedTimeL		EQU	0x38

