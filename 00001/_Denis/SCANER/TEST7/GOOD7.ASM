WW55A	equ	0
WW55B	equ	1
WW55C	equ	2
WW55RUS	equ	3
WI53	equ	16
REG1	equ	32
REG2	equ	48

cmSendError     equ FFh;
cmSendData      equ FEh;
cmTerminate     equ FDh;

;+++++++++++    Constants     +++++++++++

First	        equ	20
Last	        equ	44
Strobe	        equ	44
NumberOfRow     equ     50
ActiveLevel     equ     5
Shure           equ     3
UndivCycle      equ     7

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

LightOn	macro
	ld	a,3
	out	(WW55A),a
	endm

LightOff macro
	ld	a,0
	out	(WW55A),a
	endm


;======================================
PaperScanArray	equ	35000
DataScanArray	equ	35050
NumberScanArray	equ	35150
ResultScanArray	equ	35200
ResultOfScaning equ     35250
prHolder	equ	37250
prCurDevice	equ	37251
IndexOfRow      equ     37252

	org	0
	di
	Pause	255
	ld	sp,34000
	InitPort
	call	WaitForPaper
	LightOn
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
	call	ClearPaperScanArray
	call	ExecuteScanPaper
	ret

ClearPaperScanArray:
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
	call	MultiScanWithApprox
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
	ld	a,0
	ld	(prHolder),a
        ld      hl,ResultOfScaning
        ld      (IndexOfRow),hl
        ld      b,NumberOfRow
Te3:
        push    bc
	ld	a,First
	ld	(prCurDevice),a
	call	ClearDataScanArray
	call	ClearNumberScanArray
	LightOff
Te1:
	call	IsStrobe
	cp	1
	jr	nz,Te1
	LightOn
Te2:
	call	PeformData
	call	IsBlank
	cp	1
	jr	nz,Te2
	call	DecideData
        call    SaveResult
        pop     bc
        djnz    Te3
        call    SendResultOfScaning
        ret

IsStrobe:
	ld	a,Strobe
	call	GetVoltageForDevice
	SetVoltage
	ld	b,6
	ld	a,Strobe
	call	MultiScanWithApprox
	cp	a,ActiveLevel
	jr	nc,Is1
	ld	a,(prHolder)
	inc	a
	ld	(prHolder),a
	cp	a,Shure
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
	ld	a,Strobe
	call	GetVoltageForDevice
	SetVoltage
	ld	b,6
	ld	a,Strobe
	call	MultiScanWithApprox
	cp	a,ActiveLevel
	jr	c,Is3
	ld	a,(prHolder)
	inc	a
	ld	(prHolder),a
	cp	a,Shure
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
	
ClearDataScanArray:
	ld	hl,DataScanArray
	ld	de,DataScanArray+1
	ld	bc,(Last-First)*2+1
	ld	(hl),0
	ldir
	ret

ClearNumberScanArray:
	ld	hl,NumberScanArray
	ld	de,NumberScanArray+1
	ld	bc,Last-First
	ld	(hl),0
	ldir
	ret

PeformData:
        ld      b,UndivCycle
Pe1:
        push    bc
	ld	a,(prCurDevice)
	call	GetVoltageForDevice
	SetVoltage
	ld	a,(prCurDevice)
	call	GetScan
	push	af
	ld	a,(prCurDevice)
	call	GetDataScanArrayIndex
	ld	e,(hl)
	inc	hl
	ld	d,(hl)
	dec	hl
	pop	af
	push	hl
	ld	l,a
	ld	h,0
	add	hl,de
	ex	de,hl
	pop	hl
	ld	(hl),e
	inc	hl
	ld	(hl),d
	ld	a,(prCurDevice)
	call	GetNumberScanArrayIndex
	inc	(hl)
	ld	a,(prCurDevice)
	inc	a
	cp	a,Last
	jr	nz,Pe2
	ld	a,First
Pe2:
	ld	(prCurDevice),a
        pop     bc
        djnz    Pe1
	ret

DecideData:
	ld	b,Last-First
	ld	ix,DataScanArray
	ld	iy,NumberScanArray
        ld      hl,ResultScanArray
De1:
	push	bc
        push    hl
	ld	l,(ix)
	inc	ix
	ld	h,(ix)
	inc	ix
	ld	e,(iy)
	inc	iy
	ld	d,0
	call	DivWithApprox
        pop     hl
        ld      (hl),c
        inc     hl
	pop	bc
        djnz    De1
	ret
        
SaveResult:
        ld      de, (IndexOfRow)
        ld      hl, ResultScanArray
        ld      bc,Last-First
        ldir
        ld      hl, (IndexOfRow)
        ld      de,Last-First
        add     hl,de
        ld      (IndexOfRow), hl
        ret

SendResultOfScaning:
	ld	hl,ResultOfScaning
	ld	bc,(Last-First)*NumberOfRow
Se01:
	push	bc
	ld	a,(hl)
	push	hl
	call	SendByte
	PauseW	2000
	pop	hl
	pop	bc
	inc	hl
        dec     bc
        ld      a,b
        or      c
	jr      nz,Se01
	ret

;	Input:	a = Index of DataScanArray
;	Output:	hl = DataScanArray+Index
GetDataScanArrayIndex:
	sub	First
	ld	l,a
	ld	h,0
	add	hl,hl
	ld	de,DataScanArray
	add	hl,de
	ret
	
;	Input:	a = Index of NumberScanArray
;	Output:	hl = NumberScanArray+Index
GetNumberScanArrayIndex:
	sub	First
	ld	l,a
	ld	h,0
	ld	de,NumberScanArray
	add	hl,de
	ret
	
	



;=====================================
;=   Common procedures & functions   =
;=====================================
	
; Input:
;	b = times to scan
;	a = device to scan
; Output:
;	a = average ariphmetic sum of all iterations
MultiScanWithApprox:
	push	bc
	call	MultiScan
	pop	de
	ld	e,d
	ld	d,0
	call	DivWithApprox
	ld	a,c
	ret

; Input:
;	b = times to scan
;	a = device to scan
; Output:
;	a = ariphmetic sum of all iterations
MultiScanWithDiv:
	push	bc
	call	MultiScan
	pop	de
	ld	e,d
	ld	d,0
	call	DivB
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
	Pause       16           ;Время импульма = Pause 18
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

DivWithApprox:
	push	de
	call	DivB
	and	a
	pop	de
	rr	d
	rr	e
	jr	nc,Di6
	inc	e
Di6:
	and	a
	sbc	hl,de
	jr	c,Di7
	inc	c
Di7:
	ret

;	(hl) / (de) => c
;        hl = remainder
DivB:
	ld	c,1
	ld	b,7
Di10:     
        ld	a,d
	cp	80h
	jr	nc,Di20
	and	a
	rl	e
	rl	d
        rlc	c
	djnz	Di10
Di20:
	ld	b,c
        ld      c,0
Di50:
	and	a
	sbc	hl,de
	jr	nc,Di30
	add	hl,de
	jr	Di40
Di30:
	ld	a,b
	or	c
        ld      c,a
Di40:
        and     a
	rr	d
	rr	e
	and	a
	rr	b
	jr	nc,Di50
	ret

;	(hl':hl) / (de':de) => bc
;        hl':hl = remainder
DivW:
	exx
	ld	bc,1
	exx
	ld	b,15
Di1	exx
	ld	a,d
	cp	80h
	jr	nc,Di2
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

GetVoltageForDevice:
	sub	First
	ld	e,a
	ld	d,0
	ld	hl,PaperScanArray
	add	hl,de
	ld	a,(hl)
	ret

