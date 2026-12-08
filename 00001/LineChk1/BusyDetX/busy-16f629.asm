	LIST	p=12f629
	#include	p12f629.inc
;ZQ=32000 Hz
;========================== Debug options ==========================
;========================== I/O ports ==============================
mute	equ	4
out	equ	1
;=========================== Constants =============================
wasRep	equ	0
min_per	equ	d'6'
max_per	equ	d'12'	;not including
min_tone	equ	d'5'	;100 mS
ovf_tone	equ	d'2'
max_tone	equ	d'75'	;1.5 s
tone_limit	equ	d'15'
valueGPIO	equ	B'00000000'
modeGPIO	equ	B'00111100'
optval	equ	B'11011111'
intval	equ	B'00100000'
valueadcon1	equ	B'00000111'
;===============REGISTER BITS=======================================
;FLAGS
tmr_ovf	equ		0
tone_ok	equ	1
;GPIO
pbx	equ		0
line	equ		3
in	equ		2
tone	equ		1


;=========================== RAM ====================================
	CBLOCK	20h
	flags
	tone_cnt
	changes
	time1
	copyGPIO
	counter_low
	counter_high
	tone_on
	tone_off
	cycles
	ENDC

; ========================================================================
	

	

	org	0
	goto	start
	
	org	4
	bcf	INTCON,T0IF
	bsf	flags,tmr_ovf
	bsf	changes,4
;	call	ind1
	return
		
	

;========================================================================

start:
	call	init	;ports etc.
	clrf	tone_cnt
	

lp102:
	btfss	GPIO,line	
	goto	lp102
	movlw	d'1'; 0.3 seconds off-hook
	movwf	counter_high
	clrf	counter_low
chk_low:
	btfss	GPIO,line
	goto	lp102
	decfsz	counter_low	
	goto	chk_low
	decfsz	counter_high	
	goto	chk_low
wait_tone1:
	btfss	GPIO,line
	goto	lp102
	call	tone_detect
	btfss	flags,tone_ok
	goto	wait_tone1
;remove
;	bsf	copyGPIO,busy
;	movf	copyGPIO,0
;	movwf	GPIO
	clrf	cycles
wt56:
	movlw	d'128'
	movwf	counter_low
	clrf	tone_on
	clrf	tone_off

wait_2s_tone:
;	call	no_busy1
	call	tone_detect	;16ms
	btfss	flags,tone_ok
	goto	comp55
	incf		tone_on
	decfsz	counter_low
	goto	wait_2s_tone
comp55:
	movf	counter_low,1
	btfsc	STATUS,Z
	goto	long_tone
	movlw	min_tone
	subwf	tone_on,0
	btfss	STATUS, C	
	goto	no_busy
	movlw	max_tone
	subwf	tone_on,0
	btfsc	STATUS, C	
	goto	no_busy
	movlw	d'128'
	movwf	counter_low
wait_2s_pause:
;	call	no_busy1
	call	tone_detect
	btfsc	flags,tone_ok
	goto	comp56
	btfsc	flags,tmr_ovf
	incf	tone_off	
	incf	tone_off
	decfsz	counter_low
	goto	wait_2s_pause
comp56:
	movf	counter_low,1
	btfsc	STATUS,Z
	goto	no_busy
	movlw	min_tone
	subwf	tone_off,0
	btfss	STATUS, C	
	goto	no_busy
	movlw	max_tone
	subwf	tone_off,0
	btfsc	STATUS, C	
	goto	long_pause
	incf	cycles
	btfss	cycles,3 ; 8 successive busy cycles
	goto	wt56
comp57:
	clrf	tone_cnt
;	call	no_busy1
	movf	tone_on,0
	subwf	tone_off,1
	btfss	STATUS, C	
	goto	busy1
	subwf	tone_off,1
	btfss	STATUS, C	
	goto	busy1	
long_pause:
	clrf	tone_cnt
long_tone:
	incf	tone_cnt
	btfsc	tone_cnt,4
	goto	busy1
no_busy:
	bcf		copyGPIO, pbx
	movf	copyGPIO,0
	movwf	GPIO
	goto	wait_tone1
;remove
no_busy1:
;	bsf	copyGPIO,busy
	movf	copyGPIO,0
	movwf	GPIO
;	bcf	copyGPIO,busy
	movf	copyGPIO,0
	movwf	GPIO
	return
busy1:
	clrf	tone_cnt
;	bsf	copyGPIO,busy
	bsf	copyGPIO, pbx
	movf	copyGPIO,0
	movwf	GPIO
	movlw	7
	movwf	counter_high
	clrf	counter_low
wt100:
	decfsz	counter_low	
	goto	wt100
	decfsz	counter_high	
	goto	wt100
;	bcf	copyGPIO,busy
;	bsf	copyGPIO, pbx
;	movf	copyGPIO,0
;	movwf	GPIO
	bcf	copyGPIO, pbx
	goto	wait_tone1
ind1:
	bsf	GPIO,3
	nop
	nop
	nop
	bcf	GPIO,3
	return

tone_detect:
	movlw	2	;2-for timer reload 
	clrf	changes
	bcf	flags, tmr_ovf
	bcf	flags, tone_ok
	movwf	TMR0
	bsf	INTCON,GIE	;timer interrupt enable
lp222:
	btfsc	changes,4 ; 16 semiperiods passed
	goto	no_tone
	btfsc	GPIO, in ; |_
	goto	lp222
rise220:
	btfsc	changes,4 ; 16 semiperiods passed
	goto	no_tone
	btfss	GPIO, in ; _|	;exit by timer or GPIO interrupt
	goto	rise220
	movwf	TMR0
fall221:
	btfsc	changes,4 ; 16 semiperiods passed
	goto	calc45
	btfsc	GPIO, in
	goto	fall221
	incf	changes
rise221:
	btfsc	changes,4 ; 16 semiperiods passed
	goto	calc45
	btfss	GPIO, in
	goto	rise221
	incf	changes
;last modif
	goto	fall221
calc45:	
	bcf	INTCON,GIE	;timer interrupt disable
	movf	TMR0,0
	movwf	time1
	decf	time1	;  1 command correction for w transfer
	decf	time1	;  2 command correction for int dis
	btfsc	flags, tmr_ovf
	goto	no_tone	
div55: 
	bcf	STATUS, C
	rrf	time1, 1
	bcf	STATUS, C
	rrf	time1, 1
	bcf	STATUS, C
	rrf	time1, 1
	bcf	STATUS, C
	rrf	time1, 1
comp66:
	call	ind1
	movlw	min_per
	subwf	time1,0
	btfss	STATUS, C	
	goto	no_tone
	movlw	max_per
	subwf	time1,0
	btfsc	STATUS, C	
	goto	no_tone
	bsf		copyGPIO, tone
	movf	copyGPIO,0
	movwf	GPIO
	bsf		flags, tone_ok
	return
no_tone:
	bcf		copyGPIO, tone
	movf	copyGPIO,0
	movwf	GPIO
	bcf		flags,tone_ok
	return

init:
;	clrf	ADCON0
	movlw	B'00000100'
	movwf	copyGPIO
	bsf	STATUS, RP0
	movlw	optval
	movwf	OPTION_REG
	movlw	modeGPIO	
	movwf	TRISIO
	movlw	intval
	movwf	INTCON
	movlw	B'00000111'
;	movwf	ADCON1
	clrf	PIE1
	bcf	STATUS, RP0
	movlw	valueGPIO
	movwf	GPIO
	return

	org	2007h
	dw	_CP_OFF & _WDT_OFF & _PWRTE_ON & _LP_OSC & _MCLRE_OFF
	
	end
