;-------------------------------------------------------------------
;- Memory reader
;- Date: 24-Mar-1999


$MOD51
;-------------------------------------------------------------------
;- Constants

RamSize		EQU	32768	; Data area to be copied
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
LowAddrPort	EQU	0000h	; output only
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
	CALL	PowerOnInit
Main:
	JB	Flag._Silent,SkipMAinMenu
	CALL	DisplayMainMenu
SkipMainMenu:
	CALL	Selection
;	CALL	Branch
 Call BR00
	CALL	GetChar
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

	mov	sp, #30h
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
HelloString:
	Db	'Hello from Me! ',0

;-------------------------------------------------------------------
MainMenuText:
	Db	CR,LF
	Db	'--------------------------------',CR,LF
	Db	'- MEMORY READER v.22-Mar-1999  -',CR,LF
	Db	'-                              -',CR,LF
	Db	'- Select one of the following: -',CR,LF
	Db	'-                              -',CR,LF
	Db	'- 0 - read from bank 0         -',CR,LF
	Db	'- 1 - read from bank 1         -',CR,LF
	Db	'- 2 - read from bank 2         -',CR,LF
	Db	'- 3 - read from bank 3         -',CR,LF
	Db	'- s - silent mode on/off       -',CR,LF
	Db	'--------------------------------',CR,LF
	Db	0

	END
