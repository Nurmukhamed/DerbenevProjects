	LIST	p=16f84
;	@4MHz
;	B.3	 - io (in)
;	B.2	 - rqst
;	B.1	 - hset	


	include	p16f84.inc

;========================== I/O ports ==============================
hset	equ	1
rqst	equ	2
io	equ	3

;=========================== Constants =============================

mclk		equ	d'4000000'	;Hz


chStrikeoff	equ	D'15'
chStart	equ	D'13'
chRepeat equ	D'14'
startWaitAttempts		equ	D'40'
SMPLNUM	equ	D'128'

wasRep	equ	0

modeA	equ	B'00001110'

optval	equ	B'01101111'

intval	equ	B'00000000'

#include	<frqs4.txt>

f1	equ	D'7'
f2	equ	D'9'
f3	equ	D'11'
f4	equ	D'13'
f5	equ	D'15'
f6	equ	D'17'

;=========================== RAM ====================================

	CBLOCK	0ch
	fi1
	fi2
	fi3
	fi4
	fi5
	fi6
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

	smfr
;	temp
	smplcnt
	tmrcnt
	atmptcntr
	dgtcntr
	rqcnt
	prev
	curdgt
	prevdgt
	aonbuf, ab1, ab2, ab3, ab4, ab5, ab6, ab7, ab8, ab9, ab10
	ENDC

max		equ	fi1
maxptr		equ	fi2
curind		equ	fi3
max1ind		equ	fi4
max2ind		equ	fi5
wcdlcntr	equ	fi6


#include	<macro.inc>
	
SETMEM:	macro	beg, len, val
	local	m1
	movlw	beg
	movwf	FSR
	movlw	len
	movwf	temp
	movlw	val
m1:
	movwf	INDF
	incf	FSR, f
	decfsz	temp, f
	goto	m1
	endm

	
DELAY	macro	t
	movlw	t
	call	delay
	endm
; ========================================================================

	
;	org	0
	goto	start
	
;	org	4
;	retfie	
	
sintab:
	
	andlw	b'01111000'
	addwf	PCL,f
#include	<sintbl4.txt>
;--------------------------------------------------------

dgtable:

	addwf	PCL, f
#include	<dgtbl.txt>
;---------------------------------------------------------


;aonsrv:	
AONSRV	macro		;61 clk
	local	aoe
	movlw	1
	xorwf	PORTB, f
	btfsc	PORTB, io
	goto	positive
	
	
	movlw	sin1
	movwf	FSR
	
	movlw	f1
	addwf	fi1, f
	movf	fi1, w
	call	sintab
	
	movlw	f2
	addwf	fi2, f
	movf	fi2, w
	call	sintab
	
	movlw	f3
	addwf	fi3, f
	movf	fi3, w
	call	sintab
	
	movlw	f4
	addwf	fi4, f
	
	movlw	f5
	addwf	fi5, f
	
	movlw	f6
	addwf	fi6, f
	
	goto	aoe
	
positive:
;				bsf	PORTB, 0
	movlw	sin4
	movwf	FSR
	
	movlw	f1
	addwf	fi1, f
	
	movlw	f2
	addwf	fi2, f
	
	movlw	f3
	addwf	fi3, f
	
	movlw	f4
	addwf	fi4, f
	movf	fi4, w
	call	sintab
	
	movlw	f5
	addwf	fi5, f
	movf	fi5, w
	call	sintab
	
	movlw	f6
	addwf	fi6, f
	movf	fi6, w
	call	sintab
	nop

aoe:
	endm

;========================================================================

GetCallerID:
start:
	call	init	;ports etc.


pLoop:
	SETMEM	aonbuf, 10, 3
	bsf	PORTB, hset	
	DELAY	d'150'
rqLoop:
	call	aonRequest
	call	waitStart
	JC	pLoop
	call	doAon
;;	goto	pLoop
	RETURN			;;

; ========================================================================

waitStart:
	movlw	2
	movwf	dgtcntr
	movlw	startWaitAttempts
	movwf	atmptcntr
wsLoop:
	call	getRawDigit
	xorlw	chStart
	JNZ	wsAtFl
	decfsz	dgtcntr, f
	goto	wsContinue
	bcf	STATUS, C
	return
wsAtFl:
	movlw	2
	movwf	dgtcntr
wsContinue:
	decfsz	atmptcntr, f
	goto	wsLoop
	bsf	STATUS, C
	return


getRawDigit:			; Uses smplcnt, temp
	SETMEM	sin1, D'12', 0
	movlw	SMPLNUM
	movwf	smplcnt

grd1:				;87
	AONSRV			;61
	DELAYuS	d'78', d'65'
	LOOP	smplcnt, grd1

	movlw	sin1
	movwf	FSR
	movlw	6
	movwf	temp
grdLoop1:
	btfss	INDF, 7
	goto	grdPos1
	comf	INDF, f
	incf	INDF, f
grdPos1:
	movf	INDF, w
	incf	FSR, f
	btfss	INDF, 7
	goto	grdPos2
	comf	INDF, f
	incf	INDF, f
grdPos2:
	addwf	INDF, f
	incf	FSR, f
	decfsz	temp, f
	goto	grdLoop1

	clrf	max
	clrf	curind
	clrf	max1ind
	clrf	max2ind
	movlw	6
	movwf	temp
	movlw	cos1
	movwf	FSR
	movwf	maxptr
grdLoop2:
	movf	max, w
	subwf	INDF, w		; w=f-w=f-max
	btfss	STATUS, C	; skip if not /carry
	goto	grdLess1	; carry, max1>f
	movf	INDF, w		; max1<=f, new max
	movwf	max
	movf	curind, w
	movwf	max1ind
	movf	FSR, w
	movwf	maxptr
grdLess1:
	incf	FSR, f
	incf	FSR, f
	movlw	6
	addwf	curind, f
	decfsz	temp, f
	goto	grdLoop2

		movlw	d'256'-d'40'
		addwf	max, w
		btfss	STATUS, C
		retlw	d'15'

	movf	maxptr, w
	movwf	FSR
	clrf	INDF	

	movlw	6
	movwf	temp
	clrf	curind
	clrf	max
	movlw	cos1
	movwf	FSR
grdLoop3:
	movf	max, w
	subwf	INDF, w		; w=f-w=f-max
	btfss	STATUS, C	; skip if not /carry
	goto	grdLess2	; carry, max1>f
	movf	INDF, w		; max1<=f, new max
	movwf	max
	movf	curind, w
	movwf	max2ind
grdLess2:
	incf	FSR, f
	incf	FSR, f
	incf	curind, f
	decfsz	temp, f
	goto	grdLoop3

	movf	max1ind, w
	addwf	max2ind, w

;----------------------------------------------------------

init:
	clrf	PORTB
	clrf	smfr
;;	bsf	STATUS, RP0
;;	movlw	optval
;;	movwf	OPTION_REG
;;	movlw	modeB
;;	movwf	TRISB
;;	movlw	intval
;;	movwf	INTCON
;;	bcf	STATUS, RP0
	return	


delay:
	movwf	temp
	
dll2:
	DELAYuS	d'1000', 3
	LOOP	temp, dll2
	return
	

aonRequest:
	bsf	STATUS, RP0
	bcf	PORTB, rqst
	bcf	STATUS, RP0
	movlw	D'100'
	movwf	sin1
arql2:
	DELAYuS	d'1000', 5
	movlw	(1<<rqst)
	xorwf	PORTB, f
	LOOP	sin1, arql2
	bsf	STATUS, RP0
	bsf	PORTB, rqst
	bcf	STATUS, RP0
	return

;--------------------
doAon:				;return : w: 	0 - attempts exhausted
				;		1 - all digits received
				;
	movlw	D'64'
	movwf	atmptcntr
	movlw	D'9'
	movwf	dgtcntr
	
 IF(0)				; 0 if assumed to be called immediately
				; after successful call to waitStart
daLoop1:
	call	getRawDigit
	decfsz	atmptcntr, f
	goto	$+2
	retlw	0
	movwf	prev		;previous raw code
	movwf	prevdgt		;previous recovered digit
	xorlw	chStart
	JNZ	daLoop1
 ELSE
	movlw	chStart
	movwf	prev
	movwf	prevdgt
	goto	daCont2
 ENDIF
daCont1:
	call	getRawDigit
	decfsz	atmptcntr, f
	goto	$+2
	retlw	0
	movwf	curdgt
	xorwf	prev, w
	JZ	daEq
	movf	curdgt, w
	movwf	prev
	goto	daCont1
daEq:	
	movf	curdgt, w
				xorwf	prevdgt, w
				JZ	daCont2
				movf	curdgt, w
	movwf	prevdgt
	xorlw	chRepeat
	JNZ	daNR
	bsf	smfr, wasRep
	goto	daCont2
daNR:
		if(0)
		movlw	prevdgt	;current digit is in prevdgt
		movwf	FSR	;do whatever you want with it
		call	outdigit;(store or display like in this xmpl)
		endif
		
	movlw	aonbuf-1
	addwf	dgtcntr, w
	movwf	FSR
	movf	prevdgt, w
	movwf	INDF

	decfsz	dgtcntr, f
	goto	daCont3
	retlw	1
daCont3:
	btfss	smfr, wasRep
	goto	daCont2
	bcf	smfr, wasRep
	goto	daNR
daCont2:
	call	getRawDigit
	decfsz	atmptcntr, f
	goto	$+2
	retlw	0
	movwf	curdgt
	xorwf	prevdgt, w
	JZ	daCont2
	movf	curdgt, w
	movwf	prev
	goto	daCont1

;	org	2007h
;	dw	_CP_OFF & _WDT_OFF & _PWRTE_ON & _XT_OSC
	
	end
