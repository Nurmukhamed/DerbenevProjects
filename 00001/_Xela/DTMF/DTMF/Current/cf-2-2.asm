	include	<p16c622a.inc>
	include	<macro.inc>
;;	include	<i2c.inc>
	include	<frqs4.asm>
;	radix dec


mclk	equ	d'10000000'
dc	equ	d'15'

fb	equ	0	;portA
scl	equ	3	;portA
sda	equ	4	;portA
ringdtct	equ	0	;portB
outpin	equ	1	;portB
i2cpwr	equ	2	;portB
hsw	equ	3	;portB

modeA	equ	B'00000110'
modeB	equ	B'00000001'
optval	equ	B'11001010'
intval	equ	B'10000000'
vrmode	equ	b'11001100'
cmmode	equ	b'00000101'
pie1val	equ	0

xpin	equ	0	;flags
pd	equ	1	;flags
pwok	equ	2	;flags

gdcnt	equ	d'1300'

wcc	equ	d'400'

dtonval		equ	d'20'
dtmfonval	equ	3
dtmfoffval	equ	3
faxonval	equ	5

beepoklen	equ	d'16000'


SMPLNUM	equ	d'0'

chStrikeoff	equ	d'15'
chDT		equ	d'14'
chFax		equ	d'16'
chTimeOut	equ	d'17'
chEscape	equ	d'10'

dtmflen	equ	D'3000'

	cblock	20h
adata
fi1
fi2
fi3
fi4
fi5
fi6
fi7
fi8
fi9
sin1
cos1
sin2
cos2
sin3
cos3
sin4
cos4
sin5
cos5
sin6
cos6
sin7
cos7
sin8
cos8
sin9
cos9
curind
max1ind
max2ind
temp
smplcnt
max
maxptr
aprx
cntrlo
cntrhi
dlcnt
lfrqtmp
lfrqcnt
odt
odcntr
ldctr
dtonctr
dtmfonctr
prev
buf1
buf2
buf3
resd
r1
r2
ss
sa
ad1
ad2
flags
tmp
tmp1
cpwtmp
faxonctr

pwd1
pwd2
pwd3
pwd4
dgtnum
to1
to2
to3
fax1
fax2
fax3
flashtime
voicemode
	endc
;;	I2C_VAR
	
f1lo	equ	sin1
f1hi	equ	cos1
f2lo	equ	sin2
f2hi	equ	cos2
p1lo	equ	sin3
p1hi	equ	cos3
p2lo	equ	sin4
p2hi	equ	cos4
ctrlo	equ	sin5
ctrhi	equ	cos5
i2	equ	sin6
mean	equ	cos6
step	equ	sin7
pdc	equ	cos7
bctr	equ	sin8
ppos	equ	cos8

;--------------------------------------------------------------

SETMEM:	macro	beg, len, val
	local	m1
	movlw	beg
	movwf	FSR
	movlw	len
	movwf	temp
	movlw	val
m1:
	movwf	0
	incf	FSR, f
	decfsz	temp, f
	goto	m1
	endm

DELAY	macro  ms
	movlw	ms
	call	delay
	endm

LONGDEL	macro	ds
	local	l1
	movlw	ds*d'100'/d'72'
	call	_longdel_proc
	endm

AONSRV	macro
	local	aoe, positive
	
	btfsc	CMCON, C2OUT
	goto	positive
	
				bcf	PORTA, fb	
	movlw	sin1
	movwf	FSR
	
	movlw	f1
	addwf	fi1, f
	rrf	fi1, w
	call	sintbl		;13
	
	movlw	f2
	addwf	fi2, f
	rrf	fi2, w
	call	sintbl
	
	movlw	f3
	addwf	fi3, f
	rrf	fi3, w
	call	sintbl
	
	movlw	f4
	addwf	fi4, f
	rrf	fi4, w
	call	sintbl
	
	movlw	f5
	addwf	fi5, f
	
	movlw	f6
	addwf	fi6, f
	
	movlw	f7
	addwf	fi7, f
	
	movlw	f8
	addwf	fi8, f
	
	movlw	f9
	addwf	fi9, f
	
	FILL	(nop), 14
	
	goto	aoe
	
positive:
				bsf	PORTA, fb
	movlw	sin5
	movwf	FSR
	
	movlw	f1
	addwf	fi1, f
	
	movlw	f2
	addwf	fi2, f
	
	movlw	f3
	addwf	fi3, f
	
	movlw	f4
	addwf	fi4, f
	
	movlw	f5
	addwf	fi5, f
	rrf	fi5, w
	call	sintbl
	
	movlw	f6
	addwf	fi6, f
	rrf	fi6, w
	call	sintbl
	
	movlw	f7
	addwf	fi7, f
	rrf	fi7, w
	call	sintbl
	
	movlw	f8
	addwf	fi8, f
	rrf	fi8, w
	call	sintbl
	
	movlw	f9		;16 clk
	addwf	fi9, f
	rrf	fi9, w
	call	sintbl		;13 clk
	
	nop
	
aoe:
	endm

;---------------------------------------------------------------------------	

	org	0
	goto	start

offhook:
	bsf	PORTB, hsw
	bsf	PORTB, outpin
	return


	
	org	4
	
	movwf	sa		;16 clk
	swapf	STATUS, w
	movwf	ss
	movf	ad1, w
	btfsc	PORTB, outpin
	movf	ad2, w
	movwf	TMR0
	bcf	INTCON, T0IF
	movlw	(1<<outpin)
	xorwf	PORTB, f
	bcf	flags, xpin
	swapf	ss, w
	movwf	STATUS
	swapf	sa, f
	swapf	sa, w
	retfie

dtmffrq:
	clrf	PCLATH
	addwf	PCL, f
	include	<dtfrq64.asm>

dgtable:
	clrf	PCLATH
	addwf	PCL, f
	include	<dgtbl.asm>
	
sintbl:
	andlw	b'01111000'
	addwf	PCL, f
	include	<sintbl4.asm>

dialExt:
	movf	buf1, w
	call	outdtmf
	movf	buf2, w
	call	outdtmf
	btfss	dgtnum, 0
	return
	movf	buf3, w
	call	outdtmf
	return
	
;	org	0ffh	
sintab:
	addwf	PCL, f
	include	<sinpwm.asm>

loadfrq:
			;load f1, f2 from dtmffrq table
	movwf	lfrqtmp
	rlf	lfrqtmp, f
	rlf	lfrqtmp, w
	andlw	07ch
	movwf	lfrqtmp
	movlw	4
	movwf	lfrqcnt
	movlw	f1lo
	movwf	FSR
lfrqm1:
	movf	lfrqtmp, w
	call	dtmffrq
	movwf	0
	incf	FSR, f
	incf	lfrqtmp, f
	LOOP	lfrqcnt, lfrqm1
	
	return


outdt:				;41
	movlw	high (sintab+5)
	movwf	PCLATH
	clrf	ad1
	clrf	ad2
	clrf	TMR0
	bsf	flags, xpin
	bsf	INTCON, T0IE
	
;	bsf	PORTB, outpin
	
odl1:
odl2:	
	clrwdt

	ADD16	p1lo, f1lo	;6
	movf	p1hi, w
	andlw	d'63'
	call	sintab		;6
	movwf	adata
	
	ADD16	p2lo, f2lo
	movf	p2hi, w
	andlw	d'63'
	call	sintab
	addwf	adata, f

	rrf	adata, w
	addwf	resd, w
	movwf	r1
				bcf	STATUS, C
	rrf	adata, w
	subwf	adata, w
	movwf	resd
	movf	adata, w
	sublw	d'122'
	movwf	r2
	movf	r1, w

	btfsc	flags, xpin
	goto	$-1
	btfsc	PORTB, outpin
	goto	$-1
	bsf	flags, xpin
	movwf	ad1
	movf	r2, w
	movwf	ad2
	
od1:				;5
	LOOP	cntrlo, odl1
	LOOP	cntrhi, odl2
	
	bcf	INTCON, T0IE
	
	bsf	PORTB, outpin
	
	return

outdtmf:
	call	loadfrq
		
	movlw	low dtmflen	;load digit duration
	movwf	cntrlo
	movlw	high dtmflen
	movwf	cntrhi
	
	call	outdt
;	DELAY	D'50'		;delay 50 ms
;	call	delay
	LONGDEL	2
	return
	
	
start:
	clrf	PORTA
	clrf	PORTB
	bsf	STATUS, RP0
	movlw	optval
	movwf	OPTION_REG
	movlw	modeA	
	movwf	TRISA
	movlw	modeB
	movwf	TRISB
	movlw	intval
	movwf	INTCON
	bcf	STATUS, RP0
#if 1
	call	getDTMF
	goto $
#endif
	call	analog_off

		
ml1:
	call	analog_off
	call	onhook
	call	waitCall2
	LONGDEL	d'15'
	call	offhook
	LONGDEL	d'25'

	bsf	PORTB, i2cpwr
	sleep
;;	I2C_READSEQ	pwd1, d'8160', d'13'
	bcf	PORTB, i2cpwr

	btfsc	voicemode, 2
	call	tritone
	btfsc	voicemode, 1
	call	play
	btfsc	voicemode, 0
	call	tone425

	call	analog_on
	call	getExt
	call	analog_off
	JC	ml2
ml3:
	call	flash
	LONGDEL	d'15'
	call	dialExt
	goto	ml1
	
ml2:	movwf	buf1
	xorlw	chDT
	JZ	ml1

	movf	buf1, w
	xorlw	chTimeOut
	JNZ	ml4
	incf	to1, w
	JZ	ml1
	movf	to1, w
	movwf	buf1
	movf	to2, w
	movwf	buf2
	movf	to3, w
	movwf	buf3
	goto	ml3

ml4:
	movf	buf1, w
	xorlw	chFax
	JNZ	ml5
	incf	fax1, w
	JZ	ml1
	movf	fax1, w
	movwf	buf1
	movf	fax2, w
	movwf	buf2
	movf	fax3, w
	movwf	buf3
	goto	ml3

ml5:
	movf	buf1, w
	xorlw	chEscape
	JNZ	ml1
	call	analog_on
	call	checkPWD
	JC	ml1
	call	beepOK

mll6:
	call	getDTMF
	movwf	buf1
	JC	ml1
	
	decf	buf1, f
	JNZ	notPW
	
	call	setPWD
	call	checkPWD
	JC	ml1
	call	beepOK
	goto	mll6
	
notPW:
	decf	buf1, f
	JNZ	notNumdgt
	call	getDTMF
	movwf	buf2
	JC	ml1
	
	xorlw	2
	JNZ	ndgt1
	bcf	dgtnum, 0
	call	beepOK
	goto	mll6
ndgt1:
	movf	buf2, w
	xorlw	3
	JNZ	ml1
	bsf	dgtnum, 0
	call	beepOK
	goto	mll6
	
notNumdgt:
	decf	buf1, f
	JNZ	notTO
	call	getExt
	JNC	nnd1
	xorlw	chEscape
	JNZ	ml1
nnd1:
	movf	buf1, w
	movwf	to1
	movf	buf2, w
	movwf	to2
	movf	buf3, w
	movwf	to3
	call	beepOK
	goto	mll6
	
notTO:
	decf	buf1, f
	JNZ	notFax
	call	getExt
	JNC	nto1
	xorlw	chEscape
	JNZ	ml1
nto1:
	movf	buf1, w
	movwf	fax1
	movf	buf2, w
	movwf	fax2
	movf	buf3, w
	movwf	fax3
	call	beepOK
	goto	mll6
	
notFax:	
	decf	buf1, f
	JNZ	notVM
	call	getDTMF
	movwf	voicemode
	call	beepOK
	goto	mll6

notVM:
	decf	buf1, f
	JNZ	notFT
	call	getDTMF
	movwf	flashtime
	incf	flashtime, f
	call	beepOK
	goto	mll6

notFT:
	decf	buf1, f
	JNZ	ml1
	
pagesize = d'13'
	bsf	PORTB, i2cpwr
	sleep
;;	I2C_WRITEPAGE	d'8160', pwd1
	call	beepOK
	bcf	PORTB, i2cpwr
	goto	ml1
	
	
	
	
;				goto	$
;--------------------------------------------------------------------

onhook:
	bcf	PORTB, hsw
	bcf	PORTB, outpin
	return

flash:
	call	onhook
;	LONGDEL	6
	movf	flashtime, w
	andlw	0fh
	call	_longdel_proc
	call	offhook
	return
	
getExt:
	call	getDTMF
	movwf	buf1
	RC
	xorlw	chEscape
	JNZ	gxcont
	movlw	-1
	movwf	buf1
	movwf	buf2
	movwf	buf3
	bsf	STATUS, C
	retlw	chEscape
gxcont:
	call	getDTMF
	movwf	buf2
	RC
	btfss	dgtnum, 0
	return
	call	getDTMF
	movwf	buf3
	return


delay:			;delay=w*1ms
	movwf	dlcnt
dll3:
	clrwdt
	DELAYuS	1000, 4
	LOOP	dlcnt, dll3
	return
	
 if(0)
	
outdigit:			; [ 1234567890FJLP-]
	movwf	odt
	swapf	odt, f
	movlw	4
	movwf	odcntr
odm1:
	rlf	odt, f
	bcf	PORTA, 2
	btfsc	STATUS, C
	bsf	PORTA,2
	bsf	PORTA,3
	bcf	PORTA,3
	decfsz	odcntr, f
	goto	odm1
	rlf	odt,f
	retlw	0
 endif

getRawDigit:			; Uses smplcnt, temp
	SETMEM	sin1, D'18', 0
	clrf	PCLATH
	movlw	SMPLNUM
	movwf	smplcnt

grd1:
	clrwdt
	AONSRV
	DELAYuS	d'55', d'99'
	LOOP	smplcnt, grd1

	movlw	sin1
	movwf	FSR
	movlw	9
	movwf	temp
grdLoop1:
	btfss	0, 7
	goto	grdPos1
	comf	0, f
	incf	0, f
grdPos1:
	movf	0, w
	incf	FSR, f
	btfss	0, 7
	goto	grdPos2
	comf	0, f
	incf	0, f
grdPos2:
	addwf	0, f
	incf	FSR, f
	LOOP	temp, grdLoop1

	clrf	max
	clrf	curind
	clrf	max1ind
	clrf	max2ind
	movlw	9
	movwf	temp
	movlw	cos1
	movwf	FSR
	movwf	maxptr
grdLoop2:
	movf	max, w
	subwf	0, w		; w=f-w=f-max
	btfss	STATUS, C	; skip if not /carry
	goto	grdLess1	; carry, max1>f
	movf	0, w		; max1<=f, new max
	movwf	max
	movf	curind, w
	movwf	max1ind
	movf	FSR, w
	movwf	maxptr
grdLess1:
	incf	FSR, f
	incf	FSR, f
	movlw	7
	addwf	curind, f
	LOOP	temp, grdLoop2

		movlw	d'256'-d'40'
		addwf	max, w
		btfss	STATUS, C
		retlw	chStrikeoff

	movf	maxptr, w
	movwf	FSR
	clrf	0
	
	movf	max1ind, w
	sublw	7*7
	btfsc	STATUS, Z
	retlw	chDT
	
	movf	max1ind, w
	sublw	8*7
	btfsc	STATUS, Z
	retlw	chFax
	

	movlw	7
	movwf	temp
	clrf	curind
	clrf	max
	movlw	cos1
	movwf	FSR
grdLoop3:
	movf	max, w
	subwf	0, w		; w=f-w=f-max
	btfss	STATUS, C	; skip if not /carry
	goto	grdLess2	; carry, max1>f
	movf	0, w		; max1<=f, new max
	movwf	max
	movf	curind, w
	movwf	max2ind
grdLess2:
	incf	FSR, f
	incf	FSR, f
	incf	curind, f
	LOOP	temp, grdLoop3

	movf	max1ind, w
	addwf	max2ind, w

	goto	dgtable
	
waitCall:

wcl2:
;					bcf	PORTB, 4
		bsf	STATUS, RP0
		movlw	b'11001111'
		movwf	OPTION_REG
		bcf	STATUS, RP0
	movlw	(1<<INTE)
	movwf	INTCON
	sleep
	nop
;	bcf	INTCON, INTF
;					bsf	PORTB, 4
	btfss	PORTB, ringdtct
	goto	wcl2
		bsf	STATUS, RP0
		movlw	optval
		movwf	OPTION_REG
		bcf	STATUS, RP0
	
	movlw	4
	movwf	fi1
wcl10:
	movlw	d'3'		;3ms	
	movwf	fi2
wcl11:
	btfss	PORTB, ringdtct
	goto	wcl2
	DELAY	1
	LOOP	fi2, wcl11
	movlw	d'50'		;50ms
	movlw	fi2
wcl12:
	btfss	PORTB, ringdtct
	goto	wcm1
	DELAY	1
	LOOP	fi2, wcl12
	goto	wcl2
wcm1:
	movlw	d'3'		;3ms
	movwf	fi2
wcl21:
	btfsc	PORTB, ringdtct
	goto	wcl2
	DELAY	1
	LOOP	fi2, wcl21
	movlw	d'50'		;50ms
	movwf	fi2
wcl22:
	btfsc	PORTB, ringdtct
	goto	wcm2
	DELAY	1
	LOOP	fi2, wcl22
	goto	wcl2
wcm2:
	LOOP	fi1, wcl10

	movlw	intval
	movwf	INTCON
	return

getDTMF:
	movlw	high(gdcnt)
	movwf	cntrhi
	movlw	low(gdcnt)
	movwf	cntrlo
	movlw	-1
	movwf	prev
gdl1:
	call	getRawDigit
	movwf	temp
	sublw	chStrikeoff
	JZ	gdm1
	movf	temp, w
	subwf	prev, w
	JZ	gdeq
	movf	temp, w
	movwf	prev
	movlw	dtmfonval
	movwf	dtmfonctr
	movlw	dtonval
	movwf	dtonctr
	movlw	faxonval
	movwf	faxonctr
gdm1:
	LOOP	cntrlo, gdl1
	LOOP	cntrhi, gdl1
	movlw	chTimeOut
	bsf	STATUS, C
	return	
gdeq:
	movf	prev, w
	sublw	chFax
	JZ	gdfax
	movf	prev, w
	sublw	chDT
	JNZ	gddtmf
	LOOP	dtonctr, gdm1
	movf	prev, w
	bsf	STATUS, C
	return
gdfax:
	LOOP	faxonctr, gdm1
	movf	prev, w
	bsf	STATUS, C
	return
gddtmf:
	LOOP	dtmfonctr, gdm1

	movlw	dtmfoffval
	movwf	dtmfonctr
gdl2:
	call	getRawDigit
	subwf	prev, w
	JNZ	gdm2
	movlw	dtmfoffval
	movwf	dtmfonctr
gdm3:
	LOOP	cntrlo, gdl2
	LOOP	cntrhi, gdl2
	movlw	chTimeOut
	bsf	STATUS, C
	return
gdm2:
	LOOP	dtmfonctr, gdm3
	movf	prev, w
	bcf	STATUS, C
	return

play:
	bsf	PORTB, i2cpwr
;	DELAY	d'100'
	sleep
;;	I2C_READSEQ	ctrlo, 0, 4
	movlw	4
;;	movwf	i2caddr
;;	clrf	i2caddrhi
;;	call	i2c_setaddr
;;	call	i2c_start
	movlw	b'10100001'
;;	movwf	i2ctx
;;	call	i2c_write
	clrf	max
	movlw	dc
	movwf	ppos
	movlw	1
	movwf	pdc
	bsf	flags, xpin
	clrf	ad1
	clrf	ad2
	bsf	INTCON, T0IE
;;	iSET	sda
pll2:
pll3:
	movlw	8
	movwf	bctr
	
pll1:
	LOOP	ppos, plsmd
	bcf	STATUS, C
	rrf	max, f
	movlw	dc
	movwf	ppos
plsmd:

;	iSET(scl)
	clrwdt

	rrf	max, w
	andlw	7ch
	movwf	step
	bcf	STATUS, C
	rrf	step, f
	rrf	step, f

;	bcf	STATUS, C
;	btfss	PORTA, sda
;	goto	pln
;;					I2C_INBIT
					JNC	pln
					bcf	STATUS, C
	btfss	flags, pd
	goto	plp1
		rlf	pdc, f
		goto	plp2
plp1:
		movlw	1
		movwf	pdc
plp2:
	rrf	pdc, w
	addwf	step, w
	addwf	i2, f
	bsf	flags, pd
	goto	pl2
	
pln:
	btfsc	flags, pd
	goto	pln1
		rlf	pdc, f
		goto	pln2
pln1:
		movlw	1
		movwf	pdc
pln2:
	rrf	pdc, w
	addwf	step, w
	subwf	i2, f
	bcf	flags, pd



pl2:
	movf	i2, w
	sublw	d'10'
	movlw	d'10'
	btfsc	STATUS, C
	movwf	i2
	movf	i2, w
	sublw	d'120'
	movlw	d'120'
	btfss	STATUS, C
	movwf	i2


	movf	i2, w
	subwf	mean, w
	movwf	tmp
;;	ABS	tmp
	movf	max, w
	subwf	tmp, w
	JNC	pl4
	 movf	tmp, w
	 movwf	max
	 movlw	dc
	 movwf	ppos
pl4:
	movf	i2, w
	sublw	0
	btfsc	flags, xpin
	goto	$-1
	btfsc	PORTB, outpin
	goto	$-1
	bsf	flags, xpin
	movwf	ad1
	sublw	d'122'
	movwf	ad2
	
	LOOP	bctr, pll1
;;	CLR(sda)
;;	iSET(scl)
;;	WHP
;;	CLR(scl)
;;	iSET(sda)
	
	LOOP	ctrlo, pll2
	LOOP	ctrhi, pll3	
;;	I2C_STOP
	bcf	INTCON, T0IE
	bsf	PORTB, outpin
	bcf	PORTB, i2cpwr
	return

_longdel_proc:
	movwf	ldctr
_ldpl1:
	sleep
	LOOP	ldctr, _ldpl1

analog_on:
	bsf	STATUS, RP0
	bsf	TRISA, 1
	bsf	TRISA, 2
	movlw	vrmode
	movwf	VRCON
	bcf	STATUS, RP0
	movlw	cmmode
	movwf	CMCON
	return

analog_off:
	clrf	CMCON
	bsf	STATUS, RP0
	clrf	VRCON
	bcf	TRISA, 1
	bcf	TRISA, 2
	bcf	STATUS, RP0
	bcf	PORTA, 1
	bcf	PORTA, 2
	return

clrph:
	clrf	p1lo
	clrf	p1hi
	clrf	p2lo
	clrf	p2hi
	return

beepOK:
	movlw	d'12'
	call	loadfrq
	movlw	low	beepoklen
	movwf	cntrlo
	movlw	high	beepoklen
	movwf	cntrhi
	call	clrph
	call	outdt
	
	return

tritone:
	call	clrph
	movlw	low f950
	movwf	f1lo
	movwf	f2lo
	movlw	high f950
	movwf	f1hi
	movwf	f2hi
	movlw	low (sps/3)
	movwf	cntrlo
	movlw	high (sps/3)
	movwf	cntrhi
	call	outdt
	DELAY	d'30'

	movlw	low f1400
	movwf	f1lo
	movwf	f2lo
	movlw	high f1400
	movwf	f1hi
	movwf	f2hi
	movlw	low (sps/3)
	movwf	cntrlo
	movlw	high (sps/3)
	movwf	cntrhi
	call	outdt
	DELAY	d'30'
	
	movlw	low f1800
	movwf	f1lo
	movwf	f2lo
	movlw	high f1800
	movwf	f1hi
	movwf	f2hi
	movlw	low (sps/3)
	movwf	cntrlo
	movlw	high (sps/3)
	movwf	cntrhi
	call	outdt
	
	LONGDEL	5
	return

tone425:
	call	clrph
	movlw	low f425
	movwf	f1lo
	movwf	f2lo
	movlw	high f425
	movwf	f1hi
	movwf	f2hi
	movlw	low (sps*4/10)
	movwf	cntrlo
	movlw	high (sps*4/10)
	movwf	cntrhi
	call	outdt
	return
	

checkPWD:
	bcf	STATUS, C
	incf	pwd1, w
	RZ
	bsf	flags, pwok
	movlw	4
	movwf	tmp1
	movlw	pwd1
	movwf	cpwtmp
cpwdl1:	
	call	getDTMF
	RC
	movwf	tmp
	movf	cpwtmp, w
	movwf	FSR
	movf	tmp, w
	xorwf	0, w
	btfss	STATUS, Z
	bcf	flags, pwok
	incf	cpwtmp, f
	LOOP	tmp1, cpwdl1
	
	bcf	STATUS, C
	btfss	flags, pwok
	bsf	STATUS, C
	return

setPWD:
	call	getDTMF
	RC
	movwf	pwd1
	xorlw	chEscape
	JNZ	gpwcont
	movlw	-1
	movwf	pwd1
	movwf	pwd2
	movwf	pwd3
	movwf	pwd4
	bsf	STATUS, C
	retlw	chEscape
gpwcont:
	call	getDTMF
	movwf	pwd2
	RC
	call	getDTMF
	movwf	pwd3
	RC
	call	getDTMF
	movwf	pwd4
	return

waitCall2:

wcl222:
;					bcf	PORTB, 4
		bsf	STATUS, RP0
		movlw	b'11001111'
		movwf	OPTION_REG
		bcf	STATUS, RP0
	movlw	(1<<INTE)
	movwf	INTCON
	sleep
	nop
;	bcf	INTCON, INTF
;					bsf	PORTB, 4
	btfss	PORTB, ringdtct
	goto	wcl222
		bsf	STATUS, RP0
		movlw	optval
		movwf	OPTION_REG
		bcf	STATUS, RP0
	
	movlw	high wcc
	movwf	fi1
	movlw	low wcc
	movwf	fi2
	clrf	fi3

wcl2m4:
	incf	fi3, f
wcl2l1:
	DELAY	1
	btfss	PORTB, ringdtct
	goto	wcl2m1
	LOOP	fi2, wcl2l1
	LOOP	fi1, wcl2l1
	goto	wcl2m3
	
wcl2m1:
	incf	fi3, f
wcl2l2:
	DELAY	1
	btfsc	PORTB, ringdtct
	goto	wcl2m4
	LOOP	fi2, wcl2l2
	LOOP	fi1, wcl2l2
	goto	wcl2m3
	
wcl2m3:
	movf	fi3, w
	sublw	d'10'			; minimum transitions count
	JC	wcl222

	movlw	intval
	movwf	INTCON
	return


;;	I2C_FUN	

;---------------------------------------------------------------------
	org	2007h
;;	dw	_CP_OFF & _HS_OSC & _PWRTE_ON _WDT_ON & _BODEN_OFF

	end
