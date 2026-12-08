;-------------------------------------------------------------------
;- LED Panel Controller
;- Date: 17-May-1999


$MOD51

;-------------------------------------------------------------------
;- Constants

ScreenSizeX	EQU	30	; 0..29
ScreenSizeY	EQU	10	; 0..09




RamSize		EQU	256 ; 32768	; Data area to be copied
CR		EQU	0Dh
LF		EQU	0Ah

    ;timer reload calculation
    ; baud_const = 256 - (crystal / (12 * 16 * baud))
				
baud_const	EQU	247	         ; 9600,N,8,1
;baud_const	EQU	247 ;	9600 w/16.588MHz
;baud_const	EQU	221 ;221.277        ;2400 baud w/ 16 MHz
;baud_const	EQU	247 ;247.319        ;9600 baud w/ 16 MHz

SelKey0		EQU	'0'
SelKey1		EQU	'1'
SelKey2		EQU	'2'
SelKey3		EQU	'3'
SelKey4		EQU	's'
NumberOfSelections	EQU	5
;-------------------------------------------------------------------
;- Memory locations
TempA		EQU	00h
RamCounterH	EQU	29h
RamCounterL	EQU	2ah
Flag		EQU	28h
_Silent		EQU	0h	; bit 0

;-------------------------------------------------------------------
; Hardware decoded external registers
SelectRowReg	EQU	100000000000B	; output only

LowAddrPort	EQU	0110000000000000b	; output only
HighAddrPort	EQU	0010000000000000b	; output only
DataPort	EQU	0100000000000000b	; input only

;-------------------------------------------------------------------

		ORG	0000h
		JMP	Start
		ORG	0003h
		RETI
	        ORG	000Bh
		RETI
	        ORG	0013h
		RETI
	        ORG	001bh
		RETI
		ORG	0023h
		RETI
Start:
	mov	sp, #30h
	CALL	PowerOnInit
	CALL	RAM_Test
	jmp Start
;xxx
;aaa:
; call DisplayMainMenu
; call GetChar
; JMP aaa
;xxx end

Main:

 JMP CriticalError
; jmp aa
	MOV	DPTR,#0000000000000000b
	MOV	A,#55H
	MOVX	@DPTR,A
	MOVX	A,@DPTR
;	CJNE	A,#55H,RAM_Error
	MOV	P1,a
BB:
;	MOV	P1,#00
	JMP	BB ;Main
RAM_Error:
AA:
 INC P1
 JMP AA
	JB	Flag._Silent,SkipMAinMenu
	CALL	DisplayMainMenu
SkipMainMenu:
	CALL	Selection
;	CALL	Branch
 Call BR00
;	CALL	GetChar
	JMP	Main

Selection:
	CALL	GetChar
	CJNE	A,#SelKey0,Selection1
	MOV	A,#0
	JMP	SelRet
Selection1:
	CJNE	A,#SelKey1,Selection2
	MOV	A,#1
	JMP	SelRet
Selection2:
	CJNE	A,#SelKey2,Selection3
	MOV	A,#2
	JMP	SelRet
Selection3:
	CJNE	A,#SelKey3,Selection4
	MOV	A,#3
	JMP	SelRet
Selection4:
	CJNE	A,#SelKey4,Selection5
	MOV	A,#4
	JMP	SelRet
Selection5:
; invalid char pressed
	MOV	A,#0FFh

SelRet:
	RET

;-------------------------------------------------------------------
Branch:
	MOV	TempA,A
	CLR	C
	SUBB	A,#0ffh
	JZ	BranchError

	MOV	DPTR,#BranchTable
	MOV	A,TempA
	CLR	C
	SUBB	A,#NumberOfSelections	;+1
	JNC	BranchError
	MOV	A,TempA
	ADD	A,TempA
	ADD	A,TempA
	ADD	A,DPL
	push	psw
	MOV	DPL,A
	pop	psw
	JNC	Br000	;$+4
	INC	DPH
Br000:
	JMP	@A+DPTR		; Jump to table vector

	MOV	A,#'k'	
	RET
Branch1:
	MOV	A,TempA
	
BranchError:
	MOV	A,#'E'	
	RET

BranchTable:
	JMP	BR00
	JMP	BR01
	JMP	BR02
	JMP	BR03
	JMP	BR04

BR00:
	MOV	A,#00h
	CALL	SelectMemoryBank
	CALL	SendDataToPC
	RET
BR01:
	MOV	A,#01h
	CALL	SelectMemoryBank
	CALL	SendDataToPC
	RET
BR02:
	MOV	A,#02h
	CALL	SelectMemoryBank
	CALL	SendDataToPC
	RET
BR03:
	MOV	A,#03h
	CALL	SelectMemoryBank
	CALL	SendDataToPC
	RET
BR04:
	CPL	Flag._Silent
	RET

;-------------------------------------------------------------------
SelectMemoryBank:
	RET

;-------------------------------------------------------------------
ResetMemoryAddress:
	MOV	RamCounterH,#0
	MOV	RamCounterL,#0
	CALL	UpdateAddrPorts
	RET
IncMemoryAddress:
	INC	RamCounterL
	MOV	A,RamCounterL
	ORL	A,#0
	JNZ	IncMem1
	INC	RamCounterH
IncMem1:
	CALL	UpdateAddrPorts
	RET

UpdateAddrPorts:
	PUSH	DPL
	PUSH	DPH
	MOV	DPTR,#LowAddrPort
	MOV	A,RamCounterL
	MOVX	@DPTR,A
	MOV	DPTR,#HighAddrPort
	MOV	A,RamCounterH
	MOVX	@DPTR,A
	POP	DPH
	POP	DPL	
	RET
GetRamData:
	PUSH	DPL
	PUSH	DPH
	MOV	DPTR,#DataPort
	MOVX	A,@DPTR
	POP	DPH
	POP	DPL	
	RET

;-------------------------------------------------------------------
SendDataToPC:
;	MOV	DPTR,#0000h
	CALL	ResetMemoryAddress
SendData1:
;	CLR	A
;	CALL	GetRamData
;aa:
	CALL	GetRamData
	CALL	PutChar

;	MOV	A,RamCounterH
;	CALL	PutChar
;	MOV	A,RamCounterL
;	CALL	PutChar
; jmp aa
	CALL	IncMemoryAddress
; MOV	A,#'!'
	CLR	C
	MOV	A,RamCounterH
	SUBB	A,#(High RamSize)
	JNC	SendDataFinished
SendData2:
	jmp	SendData1
SendDataFinished:
	RET

;---------------------------------------------------------;
;							  ;
;	       Subroutines for serial I/O		  ;
;							  ;
;---------------------------------------------------------;
;-------------------------------------------------------------------
GetChar:
	jnb	ri, GetChar
	clr	ri
	mov	a, sbuf
	ret

PutChar:
	jnb	ti, PutChar
	clr	ti
	mov	sbuf, a
	ret

;-------------------------------------------------------------------
DisplayMainMenu:
	MOV	DPTR,#MainMenuText
	CALL	PutString
	RET

;-------------------------------------------------------------------
PutString:
	CLR	A
	MOVC	A,@A+DPTR
	ORL	A,#0
	JZ	PutStringRet
	CALL	PutChar
	INC	DPTR
	JMP	PutString
PutStringRet:
	RET

;-------------------------------------------------------------------
PowerOnInit:
;first we initialize all the registers we can, setting up
;for serial communication.

	clr	psw.3		;set for register bank 0 (init needs it)
	clr	psw.4

	
	orl	PCON,#10000000b   ; set double baud rate

	MOV	TMOD,#00100010b

	MOV	SCON,#01010000b  ; Set Serial for mode 1 &
				 ; Enable reception
	ORL	TCON,#01010010b  ; Start timer 1 both timer

	mov	a, #baud_const
	mov	th1, a

	setb	ti		;ti is normally set in this program
	clr	ri		;ri is normally cleared

; initialize software variables
	CLR	Flag.0	; Silent mode = off

	RET

;-------------------------------------------------------------------
CriticalError:
	MOV	A,#00
	MOV	P1,A
	CALL	ErrDly
	MOV	A,#0FFh
	MOV	P1,A
	CALL	ErrDly
	JMP	CriticalError

;-------------------------------------------------------------------
ErrDly:
	MOV	R0,#80h
ErrDly1:
	MOV	R1,#00h
ErrDly2:
	DJNZ	R1,ErrDly2
	DJNZ	R0,ErrDly1
	RET	
;-------------------------------------------------------------------
RAM_Test:
	CALL	TestLEDon

	MOV	DPTR,#0000000000000000b	; 
	MOV	R1,#01
RAM_TestW1:
	MOV	A,R1
	MOVX	@DPTR,A
	MOV	R0,A
	MOVX	A,@DPTR
	CLR	C
 	SUBB	A,R0
	JNZ	RAM_TestError
	INC	DPTR
	INC	R1
	MOV	A,DPH
	ANL	A,#80h
	JZ	RAM_TestW1
	CALL	TestLEDoff
; checking RAM
	MOV	DPTR,#0000000000000000b	; 
	MOV	R1,#01
RAM_TestR1:
	MOV	A,R1
;	MOVX	@DPTR,A
;	MOV	R0,A
	MOVX	A,@DPTR
	CLR	C
 	SUBB	A,R1
	JNZ	RAM_TestError
	INC	DPTR
	INC	R1
	MOV	A,DPH
	ANL	A,#80h
	JZ	RAM_TestR1
	CALL	TestLEDon
	RET

RAM_TestError:
	JMP	CriticalError
;	RET

;-------------------------------------------------------------------
TestLEDon:
	MOV	P1,#00h
	RET

;-------------------------------------------------------------------
TestLEDoff:
	MOV	P1,#01h
	RET

;-------------------------------------------------------------------
MainMenuText:
	Db	CR,LF
	Db	'--------------------------------',CR,LF
	Db	'- LED Display Controller       -',CR,LF
	Db	'-  v.22-Mar-1999               -',CR,LF
	Db	'-                              -',CR,LF
	Db	'- Type required string and     -',CR,LF
	Db	'- press <enter> to process     -',CR,LF
	Db	'- or <ESC to exit              -',CR,LF
	Db	'--------------------------------',CR,LF
	Db	0

	END
