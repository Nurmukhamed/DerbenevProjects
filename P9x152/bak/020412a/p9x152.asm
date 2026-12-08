; ------------------------
; LED PANEL 9*152 Project
; ------------------------
; Date: Apr 11, 2002 Rev.A

#include moto.h

#define END .end
#define DB .byte
#define DW .word

		ORG	0000h
		JP	Start
; Reserved 'clean' entries to support programming of additional areas of EPROM
			DB	0FFh,0FFh,0FFh	; 3
			DB	0FFh,0FFh,0FFh	; 6
			DB	0FFh,0FFh,0FFh	; 9
			DB	0FFh,0FFh,0FFh	; C
			DB	0FFh,0FFh,0FFh	; F
			DB	0FFh,0FFh,0FFh	; 12
			DB	0FFh,0FFh,0FFh	; 15
			DB	0FFh,0FFh,0FFh	; 18
			DB	0FFh,0FFh,0FFh	; 1B
			DB	0FFh,0FFh,0FFh	; 1E
			DB	0FFh,0FFh,0FFh	; 21
			DB	0FFh,0FFh,0FFh	; 24
			DB	0FFh,0FFh,0FFh	; 27
			DB	0FFh,0FFh,0FFh	; 2A
			DB	0FFh,0FFh,0FFh	; 2D
			DB	0FFh,0FFh,0FFh	; 30
			DB	0FFh,0FFh,0FFh	; 33
			DB	0FFh,0FFh	; 36
			ORG	0038h
			JP	IntHandle

;--------------------------------------------------------------------
; Hardware Ports (Register Latches):
; write only
Reg00:			EQU	00h
Reg01:			EQU	01h
Reg02:			EQU	02h
Reg03:			EQU	03h
Reg04:			EQU	04h
Reg05:			EQU	05h
Reg06:			EQU	06h
Reg07:			EQU	07h
Reg08:			EQU	08h
Reg09:			EQU	09h
Reg0A:			EQU	0Ah
Reg0B:			EQU	0Bh
Reg0C:			EQU	0Ch
Reg0D:			EQU	0Dh
Reg0E:			EQU	0Eh
Reg0F:			EQU	0Fh
Reg10:			EQU	10h
Reg11:			EQU	11h
Reg12:			EQU	12h

ModeReg:		EQU	13h
; bits assignments:
_NotEnableAllRegs	EQU	7
_TX			EQU	6
_NotEnableSelect	EQU	4
; bits 0..3 - select row (valid values: 00..08)

ModeReg1:		EQU	14h
; bits assignments:
_SCL_OUT		EQU	0
_SDA_OUT		EQU	1
_DiagnosticsLED		EQU	2

; Read only
StatusReg		EQU	00h
_RX			EQU	0	; RX Serial data
_SDA_IN			EQU	1

;--------------------------------------------------------------------
; Entry point
Start:
		DI			; disable interrupts
		JP	HW_Test		; If success then returns to Begin
Begin:
;		JP	RamTest
Begin1:
;		DI
;		LD	SP,_Stack
;		CALL	PowerOnInit

		JP	Begin1

HW_Test:
		INC	A
		OUT	(ModeReg1),A
		JP	HW_Test

;--------------------------------------------------------------------
IntHandle:
		PUSH	AF
		PUSH	BC
		PUSH	DE
		PUSH	HL
; main

		POP	HL
		POP	DE
		POP	BC
		POP	AF
		RETI

;--------------------------------------------------------------------
		END
