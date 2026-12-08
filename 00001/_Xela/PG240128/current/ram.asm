#if PIC16F628
; PIC 16F628
; 20..7F - register file
BASERAM			EQU	0x20
#endif

RAMportA		EQU	BASERAM+0x00
RAMportB		EQU	BASERAM+0x01
RAMportAtemp		EQU	BASERAM+0x02
RAMportBtemp		EQU	BASERAM+0x03
TempChar		EQU	BASERAM+0x04
RX_TempChar		EQU	BASERAM+0x05
temp			EQU	BASERAM+0x06
HexValue		EQU	BASERAM+0x07

Status			EQU	BASERAM+0x08
Command			EQU	BASERAM+0x09
KeyCode			EQU	BASERAM+0x0A

AddressH		EQU	BASERAM+0x0B
AddressL		EQU	BASERAM+0x0C
LCD_Data		EQU	BASERAM+0x0D

Offset			EQU	BASERAM+0x0E

ByteCounterH		EQU	BASERAM+0x0F
ByteCounterL		EQU	BASERAM+0x10

CurrentAddressH		EQU	BASERAM+0x11
CurrentAddressL		EQU	BASERAM+0x12

OldAddressH		EQU	BASERAM+0x13
OldAddressL		EQU	BASERAM+0x14

PeekAddressH		EQU	BASERAM+0x15
PeekAddressL		EQU	BASERAM+0x16

PokeAddressH		EQU	BASERAM+0x17
PokeAddressL		EQU	BASERAM+0x18

ScreenData		EQU	BASERAM+0x19
LineCounter		EQU	BASERAM+0x1A
CharCounter		EQU	BASERAM+0x1B

ScrollBuffer		EQU	0xA0
; buffer size = _ScreenSizeX_Bytes
;#if _ScreenSizeX_Bytes>(D'16'*6)
;	ERROR	"Out of range"
;#endif

