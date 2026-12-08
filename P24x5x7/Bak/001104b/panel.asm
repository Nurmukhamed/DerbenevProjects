; ------------------------
; LED PANEL 24x5*7 Project
; ------------------------
; Date: Nov 02, 2000 Rev.A

#include moto.h

#define END .end
#define DB .byte

			ORG	0000h

;--------------------------------------------------------------------
; Hardware addresses:
; 0000h..7FFFh - Program memory
; 8000h..FFFFh - RAM
_RAM			EQU	8000h
_RAM_Size		EQU	0FFFFh-8000h

; Constants
_ScreenSizeX		EQU	(24*5)
_ScreenSizeY		EQU	8
_ScreenSizeX_Bytes	EQU	(_ScreenSizeX+7)/8
_CharSizeY		EQU	7
_CharTableSise		EQU	8

_VideoRAM		EQU	9000h
; (!) Note: assembler cannot calculate the following expression (commented)
_VideoRAM_Size		EQU	1016	;((_ScreenSizeX+7)*_ScreenSizeY)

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

ModeReg:		EQU	0Fh
; bits assignments:
_NotEnableAllRegs	EQU	7
_TX			EQU	6
_DiagnosticsLED		EQU	5
_EnableSelect		EQU	3

;--------------------------------------------------------------------
; Constants:
_Stack	EQU	0FFFFh

;--------------------------------------------------------------------
; Memory locations:
RamModeReg		EQU	_RAM+00h
RefreshRowCounter	EQU	_RAM+01h
RefreshAddress		EQU	_RAM+02h	; word

; used by GR_PutCharXY
GR_X_CharPosition	EQU	_RAM+04h	; graphics mode char position
GR_Y_CharPosition	EQU	_RAM+05h
VRAM_Pointer		EQU	_RAM+06h	; word
BitMaskH		EQU	_RAM+08h
BitMaskL		EQU	_RAM+09h
CharCode		EQU	_RAM+0Ah
BitNumber		EQU	_RAM+0Bh
TempCode		EQU	_RAM+0Ch
TempHL			EQU	_RAM+0Dh	; word

; Used by UpdateX
ShiftCounter		EQU	_RAM+0Fh	; word
_ShiftCounterValue	EQU	100h

TXT_X_CharPosition	EQU	_RAM+11h	; text mode char position
;TXT_Y_CharPosition	EQU	_RAM+12h	; not used in single-line displays

TempCounter		EQU	_RAM+13h

;--------------------------------------------------------------------
; Entry point

		JP	Start
; 
	LD	A,_ScreenSizeX_Bytes

Start:
		DI
		LD	SP,_Stack
		JP	RamTest
Start1:
		CALL	PowerOnInit
	 	CALL	ClearScreen

; test
		LD	A,09
		LD	(GR_X_CharPosition),A
		LD	A,00h
		LD	(GR_Y_CharPosition),A
		LD	A,'2'
		CALL	GR_PutCharXY
;	CALL	CharToBitmap
Start2:
		CALL	ShowDelay
		CALL	RefreshLine
		CALL	UpdateX
		JP	Start2
;--------------------------------------------------------------------
UpdateX:
		LD	HL,(ShiftCounter)
		DEC	HL
		LD	(ShiftCounter),HL
		LD	A,H
		OR	L
		JR	NZ,UpdateX_Ret
; initialize ShiftCounter
		LD	HL,_ShiftCounterValue
		LD	(ShiftCounter),HL
; Update X
		LD	A,(GR_X_CharPosition)
		INC	A
		SUB	_ScreenSizeX
		JR	NC,UpdateX_01
 
		LD	A,' '
		CALL	GR_PutCharXY

		LD	A,(GR_X_CharPosition)
		INC	A
		LD	(GR_X_CharPosition),A

		LD	A,'2'
		CALL	GR_PutCharXY

		JR	UpdateX_Ret
UpdateX_01:
		LD	A,' '
		CALL	GR_PutCharXY
		XOR	A
		LD	(GR_X_CharPosition),A
UpdateX_Ret:
		RET

;--------------------------------------------------------------------
ShowDelay:
		LD	BC,080h
ShowDelay1:
		NOP
		NOP
		DEC	BC
		LD	A,B
		OR	C
		JR	NZ,ShowDelay1
		RET

;--------------------------------------------------------------------
; Clears Display Memory
ClearScreen:
		LD	HL,_VideoRAM
		LD	DE,_VideoRAM+1
		LD	BC,3072	;_VideoRAM_Size
		LD	(HL),00h
		LDIR
		RET

;--------------------------------------------------------------------
; Refreshes next line (copies data from VideoRAM to LED panel)
RefreshLine:
		LD	HL,(RefreshAddress)

; turn off the display
		LD	A,(RamModeReg)
		SET	_NotEnableAllRegs,A
		OUT	(ModeReg),A

; update screen contents (current line)
		LD	A,(HL)
		OUT	(Reg00),A
		INC	HL
		LD	A,(HL)
		OUT	(Reg01),A
		INC	HL
		LD	A,(HL)
		OUT	(Reg02),A
		INC	HL
		LD	A,(HL)
		OUT	(Reg03),A
		INC	HL
		LD	A,(HL)
		OUT	(Reg04),A
		INC	HL
		LD	A,(HL)
		OUT	(Reg05),A
		INC	HL
		LD	A,(HL)
		OUT	(Reg06),A
		INC	HL
		LD	A,(HL)
		OUT	(Reg07),A
		INC	HL
		LD	A,(HL)
		OUT	(Reg08),A
		INC	HL
		LD	A,(HL)
		OUT	(Reg09),A
		INC	HL
		LD	A,(HL)
		OUT	(Reg0A),A
		INC	HL
		LD	A,(HL)
		OUT	(Reg0B),A
		INC	HL
		LD	A,(HL)
		OUT	(Reg0C),A
		INC	HL
		LD	A,(HL)
		OUT	(Reg0D),A
		INC	HL
		LD	A,(HL)
		OUT	(Reg0E),A
		INC	HL

; turn on the display (the current line becomes active)
		LD	A,(RefreshRowCounter)
		AND	07h
		LD	D,A
		LD	A,(RamModeReg)
		AND	11111000b
		OR	D
		RES	_NotEnableAllRegs,A
		SET	_EnableSelect,A
		OUT	(ModeReg),A

		LD	A,(RefreshRowCounter)
		INC	A
		LD	(RefreshRowCounter),A
		SUB	7				; _ScreenSizeY
		JR	C,RefreshLine01		; continue to the next row
;< all rows are processed, reset to the first row >
		XOR	A
		LD	(RefreshRowCounter),A
		LD	HL,_VideoRAM
RefreshLine01:
		LD	(RefreshAddress),HL
		RET

;--------------------------------------------------------------------
PowerOnInit:
; set variables to their initial values
		XOR	A
		LD	(RefreshRowCounter),A
		LD	(RamModeReg),A
; initialize hardware registers
		OUT	(ModeReg),A
		LD	HL,_VideoRAM
		LD	(RefreshAddress),HL

; Clear VideoRAM
		LD	HL,_VideoRAM
		LD	BC,_VideoRAM_Size
		LD	D,00h
PowerOnInit01:
		LD	(HL),B
		INC	HL
		DEC	BC
		LD	A,B
		OR	C
		JR	NZ,PowerOnInit01
		RET

;--------------------------------------------------------------------
RamTest:
; turn on the diagnostics LED
		XOR	A
		SET	_DiagnosticsLED,A
		SET	_NotEnableAllRegs,A
		LD	(RamModeReg),A
		OUT	(ModeReg),A
; Fill RAM
		LD	HL,_RAM
		LD	BC,_RAM_Size
FillCycle:
		LD	(HL),L
		LD	A,(HL)
		CP	L
		JR	NZ,FillError
		DEC	BC
		LD	A,B
		OR	C
		JR	NZ,FillCycle
; fill process finished ok

; turn off the diagnostics LED
		LD	A,(RamModeReg)
		RES	_DiagnosticsLED,A
		OUT	(ModeReg),A
		JP	RamTestRet

FillError:
		JP	CriticalError	
RamTestRet:
		JP	Start1

;--------------------------------------------------------------------
CriticalError:
		DI
; turn off the display and turn on diagnostics LED
		XOR	A
		SET	_DiagnosticsLED,A
		SET	_NotEnableAllRegs,A
		OUT	(ModeReg),A

; some delay:
		LD	BC,2000h
CriticalError01:
		DEC	BC
		LD	A,B
		OR	C
		JR	NZ,CriticalError01

; turn off the diagnostics LED
		XOR	A
		RES	_DiagnosticsLED,A
		SET	_NotEnableAllRegs,A
		LD	(RamModeReg),A
		OUT	(ModeReg),A

; some delay:
		LD	BC,3000h
CriticalError02:
		DEC	BC
		LD	A,B
		OR	C
		JR	NZ,CriticalError02

		JP	CriticalError

;--------------------------------------------------------------------
; R0E      R0D          R01      R00
; 000E     000D         0001         0000
; 76543210 76543210 ... 76543210 76543210
; 76543210 76543210 ... 76543210 76543210
; ...
; 76543210 76543210 ... 76543210 76543210

;--------------------------------------------------------------------
; Places bitmap of required (in A) character in VideoRAM
; In: 
; (GR_X_CharPosition):byte within 0.._ScreenSizeX, 
; (GR_Y_CharPosition):byte within 0.._ScreenSizeY
; A: char code
GR_PutCharXY:
; Calculate beginning VRAM address
; Addr=(GR_X_CharPosition)/8+(GR_Y_CharPosition)*_ScreenSizeX_Bytes

; remember char code
		LD	(CharCode),A

; check for range
		LD	A,(GR_X_CharPosition)
		SUB	(_ScreenSizeX+1)
		JP	NC,GR_PutCharXY_OutOfRange

		LD	A,(GR_Y_CharPosition)
		SUB	(_ScreenSizeY+1)
		JP	NC,GR_PutCharXY_OutOfRange

		LD	A,(GR_X_CharPosition)
		RRA
		RRA
		RRA
		AND	1Fh
		LD	E,A
		LD	D,00h
		LD	HL,_VideoRAM
		ADD	HL,DE
		LD	(VRAM_Pointer),HL


; +(GR_Y_CharPosition)*_ScreenSizeX_Bytes
; assume _ScreenSizeX_Bytes=15 = 16-1

		LD	A,(GR_Y_CharPosition)
		LD	E,A
		LD	D,00h
		LD	H,D
		LD	L,E
		ADD	HL,HL	;*2
		ADD	HL,HL	;*2
		ADD	HL,HL	;*2
		ADD	HL,HL	;*2
		OR	A	; clear carry flag
		SBC	HL,DE
		LD	D,H
		LD	E,L

		LD	HL,(VRAM_Pointer)
		ADD	HL,DE
		LD	(VRAM_Pointer),HL
; finished VRAM address calculations

; calculate bit masks
		LD	A,(GR_X_CharPosition)
		CALL	GetBitMask
		LD	A,H
		LD	(BitMaskH),A
		LD	A,L
		LD	(BitMaskL),A


		LD	A,(CharCode)
		LD	L,A
		LD	H,00h
; assume that _CharTableSise = 8
		ADD	HL,HL	;*2
		ADD	HL,HL	;*2
		ADD	HL,HL	;*2

		LD	DE,CharTable
		ADD	HL,DE
; now we have char address
		LD	D,H
		LD	E,L

		LD	HL,(VRAM_Pointer)
;;		LD	HL,_VideoRAM
		LD	BC,_ScreenSizeX_Bytes
		LD	A,_CharSizeY
		LD	(TempCounter),A

; Placing character (its bitmap) to VideoRAM
PutCharXY_01:
; clear char area in VideoRAM
		LD	A,(BitMaskL)
		AND	(HL)
		LD	(HL),A
		INC	HL
		LD	A,(BitMaskH)
		AND	(HL)
		LD	(HL),A
		DEC	HL
		
; place char
		LD	A,(DE)	; get current bitmap byte of char
		CALL	ShiftCh
;		OR	(HL)
;		LD	(HL),A
		ADD	HL,BC	; select next address in VideoRAM 
		INC	DE	; move pointer to the next byte of char bitmap

		LD	A,(TempCounter)
		DEC	A
		LD	(TempCounter),A
		JR	NZ,PutCharXY_01
GR_PutCharXY_OutOfRange:
; do nothing
		JP	GR_PutCharXY_Ret
GR_PutCharXY_Ret:
		RET

;--------------------------------------------------------------------
; Gets Bitmask
; In: A: xxxx xNNN	- bit number
; Out: HL-bitmask
GetBitMask:
		LD	HL,GetBitMaskTable
		AND	07h
		LD	(BitNumber),A
		LD	E,A
		LD	D,0
; HL=HL+(table record size=3)
		ADD	HL,DE
		ADD	HL,DE
		ADD	HL,DE
		ADD	HL,DE
		JP	(HL)
GetBitMaskTable:
; 00
		LD	HL,0FF00h
		RET
; 01
		LD	HL,0FE01h
		RET
; 02
		LD	HL,0FC03h
		RET
; 03
		LD	HL,0F807h
		RET
; 04
		LD	HL,0F00Fh
		RET
; 05
		LD	HL,0E01Fh
		RET
; 06
		LD	HL,0C03Fh
		RET
; 07
		LD	HL,0807Fh
		RET

;--------------------------------------------------------------------
; 
ShiftCh:
; RET
		LD	(TempCode),A
		LD	(TempHL),HL
		LD	HL,ShiftChTable
		LD	A,(BitNumber)
		AND	07h
		PUSH	DE
		LD	E,A
		LD	D,00
; HL=HL+(table record size=3)
		ADD	HL,DE
		ADD	HL,DE
		ADD	HL,DE
		POP	DE
		PUSH	HL
		LD	HL,(TempHL)
		RET	; (HL)
ShiftChTable:
		JP	ShiftCh0
		JP	ShiftCh1
		JP	ShiftCh2
		JP	ShiftCh3
		JP	ShiftCh4
		JP	ShiftCh5
		JP	ShiftCh6
		JP	ShiftCh7
ShiftCh0:
		LD	A,(TempCode)
		OR	(HL)
		LD	(HL),A
		RET
ShiftCh1:
		LD	A,(TempCode)
		ADD	A,A
		OR	(HL)
		LD	(HL),A
		INC	HL
		LD	A,(TempCode)
		RLCA
		AND	01h
		OR	(HL)
		LD	(HL),A
		DEC	HL
		RET
ShiftCh2:
		LD	A,(TempCode)
		ADD	A,A
		ADD	A,A
		OR	(HL)
		LD	(HL),A
		INC	HL
		LD	A,(TempCode)
		RLCA
		RLCA
		AND	03h
		OR	(HL)
		LD	(HL),A
		DEC	HL
		RET
ShiftCh3:
		LD	A,(TempCode)
		ADD	A,A
		ADD	A,A
		ADD	A,A
		OR	(HL)
		LD	(HL),A
		INC	HL
		LD	A,(TempCode)
		RLCA
		RLCA
		RLCA
		AND	07h
		OR	(HL)
		LD	(HL),A
		DEC	HL
		RET
ShiftCh4:
		LD	A,(TempCode)
		ADD	A,A
		ADD	A,A
		ADD	A,A
		ADD	A,A
		OR	(HL)
		LD	(HL),A
		INC	HL
		LD	A,(TempCode)
		RLCA
		RLCA
		RLCA
		RLCA
		AND	0Fh
		OR	(HL)
		LD	(HL),A
		DEC	HL
		RET
ShiftCh5:
		LD	A,(TempCode)
		RRCA
		RRCA
		RRCA
		AND	0E0h
		OR	(HL)
		LD	(HL),A
		INC	HL
		LD	A,(TempCode)
		RRCA
		RRCA
		RRCA
		AND	01Fh
		OR	(HL)
		LD	(HL),A
		DEC	HL
		RET
ShiftCh6:
		LD	A,(TempCode)
		RRCA
		RRCA
		AND	0C0h
		OR	(HL)
		LD	(HL),A
		INC	HL
		LD	A,(TempCode)
		RRCA
		RRCA
		AND	03Fh
		OR	(HL)
		LD	(HL),A
		DEC	HL
		RET
ShiftCh7:
		LD	A,(TempCode)
		RRCA
		AND	080h
		OR	(HL)
		LD	(HL),A
		INC	HL
		LD	A,(TempCode)
		RRCA
		AND	07Fh
		OR	(HL)
		LD	(HL),A
		DEC	HL
		RET

;--------------------------------------------------------------------
CharTable:
#include chars.asm

		END

; GARBAGE GARBAGE GARBAGE GARBAGE
;--------------------------------------------------------------------
; Places bitmap of required (in A) character in VideoRAM
CharToBitmap:
		LD	HL,_VideoRAM
		LD	DE,CharTable+('2'*8)
		LD	BC,_ScreenSizeX_Bytes
		LD	A,_CharSizeY
		LD	(TempCounter),A

#if 0
CharToBitmap01:
		LD	A,(DE)
		LD	(HL),A
		ADD	HL,BC	; select next address in VideoRAM 
		INC	DE	; move pointer to the next byte of char bitmap

		LD	A,(TempCounter)
		DEC	A
		LD	(TempCounter),A
		JR	NZ,CharToBitmap01
#endif

;#if 0
		LD	A,0FFh
		LD	(HL),A
		ADD	HL,BC	; select next address in VideoRAM 
		INC	DE	; move pointer to the next byte of char bitmap

		LD	A,40h
		LD	(HL),A
		ADD	HL,BC	; select next address in VideoRAM 
		INC	DE	; move pointer to the next byte of char bitmap

		LD	A,20h
		LD	(HL),A
		ADD	HL,BC	; select next address in VideoRAM 
		INC	DE	; move pointer to the next byte of char bitmap

		LD	A,10h
		LD	(HL),A
		ADD	HL,BC	; select next address in VideoRAM 
		INC	DE	; move pointer to the next byte of char bitmap

		LD	A,08h
		LD	(HL),A
		ADD	HL,BC	; select next address in VideoRAM 
		INC	DE	; move pointer to the next byte of char bitmap

		LD	A,04h
		LD	(HL),A
		ADD	HL,BC	; select next address in VideoRAM 
		INC	DE	; move pointer to the next byte of char bitmap

		LD	A,02h
		LD	(HL),A
		ADD	HL,BC	; select next address in VideoRAM 
		INC	DE	; move pointer to the next byte of char bitmap

		LD	A,01h
		LD	(HL),A
		ADD	HL,BC	; select next address in VideoRAM 
		INC	DE	; move pointer to the next byte of char bitmap
;#endif

		RET


;--------------------------------------------------------------------
; Fill VideoRAM by 55AAh
Fill55AA:
		LD	HL,_VideoRAM
		LD	B,4
Fill55AA_01:
; one row
		LD	A,00h	;55h
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL

; next row
		LD	A,00h	;0AAh
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL
		LD	(HL),A
		INC	HL

		DEC	B
		LD	A,B
		OR	A
		JR	NZ,Fill55AA_01

		RET

