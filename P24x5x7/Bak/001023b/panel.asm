; ------------------------
; LED PANEL 24x5*7 Project
; ------------------------
; Date: Oct 23,2000 Rev.A

	ORG	0000h

; Hardware addresses:
; 0000h..7FFFh - Program memory
; 8000h..FFFFh - RAM

; Ports:

; Constants:
_Stack	EQU	0FFFFh

	JP	Start

Start:
	LD	SP,_Stack
	LD	A,00h
	LD	B,A
Loop:
	INC	B
	LD	A,B
	OUT	(00),A
	JR	Loop

	NOP
	DI
	HALT

;--------------------------------------------------------------------
CharTable:
	DEFB	00h


	END

