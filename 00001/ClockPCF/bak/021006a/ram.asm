; PIC16F870
; 20..7Fh
; port mirror variables 

RAMportA		EQU	0x20	; Memory register for PortA
RAMportAtemp		EQU	0x21	; temp for WREG
RAMportB		EQU	0x22	; Memory register for PortB
RAMportBtemp		EQU	0x23	; temp for WREG
RAMportC		EQU	0x24	; Memory register for PortB
RAMportCtemp		EQU	0x25	; temp for WREG

Offset			EQU	0x26
LED_Digit		EQU	0x27

Digit0			EQU	0x28
Digit1			EQU	0x29
Digit2			EQU	0x2A
Digit3			EQU	0x2B

RefreshCounter		EQU	0x2C

PCF_Address		EQU	0x2D
PCF_Data		EQU	0x2E
PCF_Command		EQU	0x2F
ByteCounter		EQU	0x30

Flag			EQU	0x31
_Success		EQU	0x0

temp			EQU	0x32

