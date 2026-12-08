	NOLIST
	
	radix dec

DIM	macro name, cnt
	cblock
name
	endc
	cblock name + cnt
	endc
	endm
	
ROR32	macro r
	bcf	STATUS, C
	rrf	r+3, f
	rrf	r+2, f
	rrf	r+1, f
	rrf	r, f
	btfsc	STATUS, C
	bsf	r+3, 0
	endm

ROL32	macro	r
	bcf	STATUS, C
	rlf	r, f
	rlf	r+1, f
	rlf	r+2, f
	rlf	r+3, f
	btfsc	STATUS, C
	bsf	r, 7
	endm

	
RR16	macro	r
	bcf	STATUS, C
	rrf	r+1, f
	rrf	r, f
	endm
	
RL16	macro	r
	bcf	STATUS, C
	rlf	r, f
	rlf	r+1, f
	endm
	
ADD16	macro	dst, src
	movf	src+1, w
	addwf	dst+1, f
	movf	src, w
	addwf	dst, f
	btfsc	STATUS, C
	incf	dst+1, f
	endm
	
MOV16	macro	dst, src
	movf	src, w
	movwf	dst
	movf	src+1, w
	movwf	dst+1
	endm
	
NEG16	macro	r
	comf	r, f
	comf	r+1, f
	incf	r, f
	btfsc	STATUS, Z
	incf	r+1
	endm

NEG32	macro r
	comf	r, f
	comf	r+1, f
	comf	r+2, f
	comf	r+3, f
	incf	r, f
	btfsc	STATUS, Z
	incf	r+1
	btfsc	STATUS, Z
	incf	r+2
	btfsc	STATUS, Z
	incf	r+3
	endm
	
MOV32	macro dst, src
	MOV16	dst, src
	MOV16	dst+2, src+2
	endm

XOR16	macro	dst, src
	movf	src, w
	xorwf	dst, f
	movf	src+1, w
	xorwf	dst+1, f
	endm

XOR32	macro	dst, src
	XOR16	dst, src
	XOR16	dst+2, src+2
	endm
	
SWAP16	macro dst, src
	IFNDEF	tmp
	cblock
tmp
	endc
	ENDIF
	movf	src, w
	movwf	tmp
	movf	dst, w
	movwf	src
	movf	tmp, w
	movwf	dst

	movf	src+1, w
	movwf	tmp
	movf	dst+1, w
	movwf	src+1
	movf	tmp, w
	movwf	dst+1
	endm
	
SWAP32	macro dst, src
	SWAP16	dst, src
	SWAP16	dst+2, src+2
	endm
	
ADD32	macro	dst, src
	movf	src, w
	addwf	dst, f
	movf	src+1, w
	btfsc	STATUS, C
	incfsz	src+1, f
	addwf	dst+1, f

	movf	src+2, w
	btfsc	STATUS, C
	incfsz	src+2, f
	addwf	dst+2, f

	movf	src+3, w
	btfsc	STATUS, C
	incfsz	src+3, f
	addwf	dst+3, f
	endm
	
SUB32	macro dst, src
	NEG32	dst
	ADD32	dst, src
	endm
	
SUB16	macro	dst, src
	movf	src+1, w
	subwf	dst+1, f
	movf	src, w
	subwf	dst, f
	btfss	STATUS, C
	decf	dst+1, f
	endm
	
MUL10	macro	r, tmp
	RL16	r
	bcf	STATUS, C
	rlf	r, w
	movwf	tmp
	rlf	r+1, w
	movwf	tmp+1
	RL16	tmp
	ADD16	r, tmp
	endm
	

JZ	macro	label
	btfsc	STATUS, Z
	goto	label
	endm
	
JNZ	macro	label
	btfss	STATUS, Z
	goto	label
	endm
	

JC	macro	label
	btfsc	STATUS, C
	goto	label
	endm
	

JNC	macro	label
	btfss	STATUS, C
	goto	label
	endm
	

RZL	macro	val
	btfsc	STATUS, Z
	retlw	val
	endm
	

RNZL	macro	val
	btfss	STATUS, Z
	retlw	val
	endm
	

RCL	macro	val
	btfsc	STATUS, C
	retlw	val
	endm
	
RNCL	macro	val
	btfss	STATUS, C
	retlw	val
	endm
	
	
RZ	macro
	btfsc	STATUS, Z
	return
	endm
	

RNZ	macro
	btfss	STATUS, Z
	return
	endm
	

RC	macro
	btfsc	STATUS, C
	return
	endm
	
RNC	macro
	btfss	STATUS, C
	return
	endm
	
	
LOOP	macro	reg, label
	decfsz	reg, f
	goto	label
	endm
	
NEG	macro	reg
	comf	reg, f
	incf	reg, f
	endm

ABS	macro	reg
	local	m1
	btfss	reg, 7
	goto	m1
	NEG	reg
m1:
	endm

NEGABS	macro	reg
	local	m1
	btfsc	reg, 7
	goto	m1
	NEG	reg
m1:
	endm

EEWRDIS	macro
	bsf	STATUS, RP0
	bcf	EECON1, WREN
	bcf	STATUS, RP0
	endm
	
EEWRITE	macro
	bsf	STATUS, RP0
	btfsc	EECON1, WR
	goto	$-1
	bsf	EECON1, WREN
	movlw	55h
	movwf	EECON2
	movlw	0aah
	movwf	EECON2
	bsf	EECON1, WR
	bcf	EECON1, WREN
	bcf	STATUS, RP0
	endm
	
EEREAD	macro
	bsf	STATUS, RP0
	bsf	EECON1, RD
	bcf	STATUS, RP0
	endm

DELAYuS	macro	t, n
	local	m, m2, m3, m12
	local	tt, tt1
tt1=mclk/D'1000'*t/d'4000'-n
	IF(tt1<0)
	 MESSG  "Negative delay."
	 EXITM
	ELSE
	 IF(tt1<7)
	  FILL (nop), tt1
	  exitm
	 ENDIF
	ENDIF
	IFNDEF _delcnt1
	 cblock
_delcnt1
	 endc
	ENDIF
	
tt=(mclk/D'1000'*t/d'4000'-1-n)/3
	IF(tt<D'256')
	 movlw	tt
	 movwf	_delcnt1
m:	 LOOP	_delcnt1, m
tt1=tt1-tt*3
	 FILL	(nop), tt1
	 EXITM
	ENDIF
tt=(mclk/D'1000'*t/D'4000'-1-n)/5
	IF(tt<D'65536')
	 IF(tt<d'256')
	 movlw	low(tt)
	 movwf	_delcnt1
m12:	 nop
	 nop
	 LOOP	_delcnt1, m12
tt1=tt1-tt*5
	 FILL (nop), tt1
	 EXITM
	 ENDIF
	 IFNDEF _delcnt2
	 cblock
_delcnt2
	 endc
	 ENDIF
	 movlw	high(tt)
	 movwf	_delcnt2
	 movlw	low(tt)
	 movwf	_delcnt1
m2:	 nop
	 nop
m3:	 LOOP	_delcnt1, m2
	 LOOP	_delcnt2, m3
tt1=tt1-tt*5
	 FILL (nop), tt1
	 EXITM
	ELSE
	 MESSG "Delay value too high."
	ENDIF
	ENDM

	
	LIST
