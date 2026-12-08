;	LIST	p=16f84
;	A.0, A.1 - LCD (out)
;	A.3	 - io (in)
;	A.2	 - rqst
;	A.4	 - SpPhone

;	B.0-B.6  - kbd
;	B.7	 - ringdtct

	include	<p16f84.inc>

;========================== I/O ports ==============================

LCD_Dat		equ	0;
LCD_Clk		equ	1;

mute	equ	0    ;                     


hset	equ	7

rqst	equ	2
io	equ	3



kbPort		equ	PORTB

;=========================== Constants =============================

mclk		equ	d'4000000'	;Hz
;smpltime	equ	d'10000'	;uS


SMPLNUM		equ	d'128'

LEFTKEY		equ	1
RIGHTKEY	equ	2

chStrikeoff	equ	D'15'
chStart	equ	D'13'
chRepeat equ	D'14'

startWaitAttempts	equ	D'40'

wasRep	equ	0

modeA	equ	B'00001100'

modeB	equ	B'11111111'

optval	equ	B'01101111'

intval	equ	B'00000000'

defaultA	equ	B'00010010'
	include	<frqs4.>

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
temp
smplcnt
tmrcnt
atmptcntr
dgtcntr
rqcnt
prev
curdgt
prevdgt
dtemp
dcntr
dlcntr1
dlcntr2
diaux
cbuf
aonbuf, ab1, ab2, ab3, ab4, ab5, ab6, ab7, ab8, ab9, ab10
LCD_tmp
	ENDC




max		equ	fi1
maxptr		equ	fi2
curind		equ	fi3
max1ind		equ	fi4
max2ind		equ	fi5
wcdlcntr	equ	fi6


	include	<macro.inc>
	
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

	
DELAY	macro	t
	movlw	t
	call	delay
	endm
	
; ========================================================================

	
	org	0
	goto	start
	
	org	4
	retfie	
	
sintab:
	
	andlw	b'01111000'
	addwf	PCL,f
	include	<sintbl4.>
;--------------------------------------------------------

dgtable:

	addwf	PCL, f
	include	<dgtbl.>
;---------------------------------------------------------

;aonsrv:	
AONSRV	macro		;61 clk
	local	aoe
			movlw	1
			xorwf	PORTA, f
	
	btfsc	PORTA, io
	goto	positive
	
;				bcf	PORTA, 0
	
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
;				bsf	PORTA, 0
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


start:
	call	init	;ports etc.
	
pLoop:
	SETMEM	aonbuf, 10, 3
	btfsc	PORTB, hset
	goto	pLoop ;scan of handset
	DELAY	D'250'
	btfsc	PORTB, hset
	goto	pLoop ;scan of handset
;	call	hold_line
	call	aonRequest
	call	waitStart
	call	doAon
	JC	pLoop
sit76:
	
	movlw	10
	movwf	temp
clr_it:
	clrf	LCD_tmp
	call	OutDigit_
        LOOP	temp,clr_it
whook:
	call	display_number
wait56:
	btfss	PORTB, hset
	goto	wait56 ;scan of handset
	DELAY	D'250'
        goto	pLoop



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
	clrf	0	

	movlw	6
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
	decfsz	temp, f
	goto	grdLoop3

	movf	max1ind, w
	addwf	max2ind, w

;----------------------------------------------------------

	goto	dgtable
;----------------------------------------------

init:
	clrf	PORTA
	clrf	PORTB
	clrf	smfr
;	call	muteOff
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
	
	return


delay:
	movwf	temp
	
dll2:
	DELAYuS	d'1000', 3
	LOOP	temp, dll2
	return
	

aonRequest:
	bsf	STATUS, RP0
	bcf	PORTA, rqst
	bcf	STATUS, RP0
	movlw	D'100'
	movwf	sin1
arql2:
	DELAYuS	d'1000', 5
	movlw	(1<<rqst)
	xorwf	PORTA, f
	LOOP	sin1, arql2
	bsf	STATUS, RP0
	bsf	PORTA, rqst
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
	movwf	0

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

OutDigit_:
		swapf	LCD_tmp
		call	RiseDat
		call	RiseClk
		rlf	LCD_tmp
		btfss STATUS, C
			call	DownDat
		call	DownClk
		call	RiseDat
		call	RiseClk
		rlf	LCD_tmp
		btfss STATUS, C
			call	DownDat
		call	DownClk
		call	RiseDat
		call	RiseClk
		rlf	LCD_tmp
		btfss STATUS, C
			call	DownDat
		call	DownClk
		call	RiseDat
		call	RiseClk
		rlf	LCD_tmp
		btfss STATUS, C
			call	DownDat
		call	DownClk
		call	DownDat
		return
RiseDat:	bsf	PORTA, LCD_Dat
		return

RiseClk:	bsf	PORTA, LCD_Clk
		return

DownDat:	bcf	PORTA, LCD_Dat
		return

DownClk:	bcf	PORTA, LCD_Clk

		return

display_number:

	movlw	10
	movwf	temp
clear_it:
	clrf	LCD_tmp
	call	OutDigit_
        LOOP	temp,clear_it
	movlw	6
	movwf	temp
	movlw	low (aonbuf+2)
	movwf	FSR
out45:
	movf	INDF,0
	movwf	LCD_tmp
	call	OutDigit_
	incf	FSR
	LOOP	temp, out45
	return
	

;;	org	2007h
;;	dw	_CP_OFF & _WDT_OFF & _PWRTE_ON & _XT_OSC
	
;;	end
