WW55A	equ	0
WW55B	equ	1
WW55C	equ	2
WW55RUS	equ	3
WI53	equ	16
REG1	equ	32
REG2	equ	48

cmSendError  equ FFh;
cmSendData   equ FEh;
cmTerminate equ FDh;

First	equ	38
Last	equ	44
Strobe	equ	42

InitPort macro
	ld	a,80h
	out	(WW55RUS),a
	endm

Pause	macro	a1
	ld	b,a1
m01#:
	djnz	m01#
	endm

PauseW	macro	a1
	ld	bc,a1
m00#:
	dec	bc
	ld	a,b
	or	c
	jr	nz,m00#
	endm

Decode	macro
	and	7
	xor	4
	endm

SetVoltage macro
	and	3Fh
	rrca
	rrca
	out	(WW55C),a
	endm

;======================================
PaperScanArray	equ	50000
prHolder	equ	50050

	org	0
	di
	Pause	255
	ld	sp,40000
	InitPort
	call	WaitForPaper
	ld	a,2
	out	(WW55A),a
	call	ScanPaper
	call	SendResultOfPaperScan
	call	TestStrobe
m111:	jr	m111

WaitForPaper:
	ld	a,0
	SetVoltage
Wa2:
	ld	a,First
Wa1:
	push	af
	call	GetScan
	cp	7
	jr	nz,WaExit
	pop	af
	cp	Last
	jr	z,Wa2
	inc	a
	jr	Wa1
WaExit:
	pop	af
	ret

ScanPaper:
	call	FillScanArray
	call	ExecuteScanPaper
	ret

FillScanArray:
	ld	hl,PaperScanArray
	ld	de,PaperScanArray+1
	ld	bc,Last-First
	ld	(hl),0
	ldir
	ret

ExecuteScanPaper:
	ld	b,60
Ex0:
	push	bc
	ld	e,First
	ld	hl,PaperScanArray
Ex1:
	ld	a,(hl)
	SetVoltage
	ld	a,e
	ld	b,10
	push	de
	push	hl
	call	MultiScanWithDiv
	pop	hl
	pop	de
	cp	7
	jr	z,Ex2
	inc	(hl)
Ex2:
	ld	a,e
	cp	Last
	jr	z,Ex3
	inc	e
	inc	hl
	jr	Ex1
Ex3:
	pop	bc
	djnz	Ex0
	ret

SendResultOfPaperScan:
	ld	hl,PaperScanArray
	ld	b,Last-First+1
Se1:
	push	bc
	ld	a,(hl)
	push	hl
	call	SendByte
	PauseW	1000
	pop	hl
	pop	bc
	inc	hl
	djnz	Se1
	ret

TestStrobe:
	ld	hl,PaperScanArray+Strobe-First
	ld	a,(hl)
	SetVoltage
	ld	a,0
	ld	(prHolder),a
Te1:
	ld	a,0
	out	(WW55A),a
	call	IsStrobe
	cp	1
	jr	nz,Te1
Te2:
	ld	a,3
	out	(WW55A),a
	call	IsBlank
	cp	1
	jr	nz,Te2
	jr	Te1



IsStrobe:
	ld	b,10
	ld	a,Strobe
	call	MultiScanWithDiv
	cp	a,6
	jr	nc,Is1
	ld	a,(prHolder)
	inc	a
	ld	(prHolder),a
	cp	a,2
	jr	nz,Is2
	ld	a,0
	ld	(prHolder),a
	ld	a,1
	ret
Is2:
	ld	a,0
	ret
Is1:
	ld	a,0
	ld	(prHolder),a
	ret
	
IsBlank:
	ld	b,10
	ld	a,Strobe
	call	MultiScanWithDiv
	cp	a,6
	jr	c,Is3
	ld	a,(prHolder)
	inc	a
	ld	(prHolder),a
	cp	a,2
	jr	nz,Is4
	ld	a,0
	ld	(prHolder),a
	ld	a,1
	ret
Is4:
	ld	a,0
	ret
Is3:
	ld	a,0
	ld	(prHolder),a
	ret
	


;=====================================
;=   Common procedures & functions   =
;=====================================
	
; Input:
;	b = times to scan
;	a = device to scan
; Output:
;	a = average ariphmetic sum of all iterations
MultiScanWithDiv:
	push	bc
	call	MultiScan
	exx
	ld	hl,0
	ld	de,0
	exx
	pop	de
	ld	e,d
	ld	d,0
	call	Div
	ld	a,c
	ret

; Input:
;	b = times to scan
;	a = device to scan
; Output:
;	hl = sum of all iterations
MultiScan:
	ld	hl,0
Mu1:
	push	af
	push	bc
	call	GetScan
	ld	e,a
	ld	d,0
	add	hl,de
	pop	bc
	pop	af
	djnz	Mu1
	ret

GetScan:
	or	80h
	out	(WW55B),a
	and	7Fh
	out	(WW55B),a
	Pause	8		;	Время импульма = Pause 18
	in	a,(REG2)
	and	7
	xor	4
	ret




; Input: a = byte to send
SendByte:
	ld	b,4
se1:
	push	af
	push	bc
	and	a,3
	call	SendPair
	pop	bc
	pop	af
	rrca
	rrca
	djnz	se1
	ret

; Input: a = bit to send
SendPair:
	or	8
	out	(WW55A),a
	Pause	40
	ld	a,0
	out	(WW55A),a
	Pause	40
	ret

;	(hl':hl) / (de':de) => bc
Div:
	exx
	ld	bc,1
	exx
	ld	b,15
Di1	exx
	rlc	d
	exx
	jr	c,Di6
	exx
	rrc	d
	exx
	and	a
	rl	e
	rl	d
	exx
	rl	e
	rl	d
	and	a
	rl	c
	rl	b
	exx
	djnz	Di1
	jr	Di2
Di6	exx
	rrc	d
	exx
Di2	ld	bc,0
Di5	and	a
	sbc	hl,de
	exx
	sbc	hl,de
	exx
	jr	nc,Di3
	add	hl,de
	exx
	adc	hl,de
	exx
	jr	Di4
Di3	exx
	ld	a,c
	exx
	or	c
	ld	c,a
	exx
	ld	a,b
	exx
	or	b
	ld	b,a
Di4	exx
	and	a
	rr	d
	rr	e
	exx
	rr	d
	rr	e
	exx
	and	a
	rr	b
	rr	c
	exx
	jr	nc,Di5
	ret	

