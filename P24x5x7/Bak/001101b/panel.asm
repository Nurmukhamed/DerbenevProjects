; ------------------------
; LED PANEL 24x5*7 Project
; ------------------------
; Date: Nov 01, 2000 Rev.A

#include moto.h

#define END .end
#define DB .byte

	ORG	0000h

;--------------------------------------------------------------------
; Hardware addresses:
; 0000h..7FFFh - Program memory
; 8000h..FFFFh - RAM

;--------------------------------------------------------------------
; Hardware Ports (Register Latches):
; write only
Reg00:		EQU	00h
Reg01:		EQU	01h
Reg02:		EQU	02h
Reg03:		EQU	03h
Reg04:		EQU	04h
Reg05:		EQU	05h
Reg06:		EQU	06h
Reg07:		EQU	07h
Reg08:		EQU	08h
Reg09:		EQU	09h
Reg0A:		EQU	0Ah
Reg0B:		EQU	0Bh
Reg0C:		EQU	0Ch
Reg0D:		EQU	0Dh
Reg0E:		EQU	0Eh

ModeReg:	EQU	0Fh
; bits assignments:
_NotEnableAllRegs	EQU	7
_DiagnosticsLED		EQU	6

; Constants:
_Stack	EQU	0FFFFh

	JP	Start

Start:
	DI
	LD	SP,_Stack
	CALL	RamTest
	JP	Start

;--------------------------------------------------------------------
RamTest:
; light the diagnostics LED
	LD	A,((1<<_DiagnosticsLED)|(1<<_NotEnableAllRegs))
	OUT	(ModeReg),A

	RET

;--------------------------------------------------------------------
CharTable:
#include chars.asm

	END

