			TITLE	"PROJECT"
			LIST P=12F629
#include <p12f629.inc>        ; processor specific variable definitions
	__CONFIG  _CP_ON & _WDT_OFF & _BODEN_ON & _PWRTE_ON & _LP_OSC & _MCLRE_OFF

;ZQ=32000 Hz
;--------------------------------------------------------------------
; Constants
wasRep	equ	0
min_per	equ	d'6'
max_per	equ	d'12'	;not including
min_tone	equ	d'5'	;100 mS
ovf_tone	equ	d'2'
max_tone	equ	d'75'	;1.5 s
;tone_limit	equ	d'15'
optval	equ	B'11011111'
intval	equ	B'00100000'
; valueadcon1	equ	B'00000111'	; for PIC12F675

;--------------------------------------------------------------------
; bits
; FLAGS
tmr_ovf		equ	0x0
tone_ok		equ	0x1
; GPIO
_Busy	equ		0
;line	equ		3
in	equ		3
tone	equ		1
_LED	equ		2

;=========================== Constants =============================
valueGPIO	equ	B'00000000'
modeGPIO	equ	(1<<in)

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

;--------------------------------------------------------------------

;--------------------------------------------------------------------
	ORG	0x0000
	goto	start
;--------------------------------------------------------------------
; interrupt handler
	ORG	0x0004
;IntHandle:
	bcf	INTCON,T0IF
	bsf	flags,tmr_ovf
	bsf	changes,4
;	call	ind1
;	RETFIE
; return with interrupts disabled
	return

;--------------------------------------------------------------------

start:
	call	init	;ports etc.
	clrf	tone_cnt
	
#if 0
; wait for line to be active (OH)
lp102:
	btfss	GPIO,line	
	goto	lp102
	movlw	d'1'; 0.3 seconds off-hook
	movwf	counter_high
	clrf	counter_low
chk_low:
	btfss	GPIO,line
	goto	lp102
	decfsz	counter_low,f
	goto	chk_low
	decfsz	counter_high,f
	goto	chk_low
wait_tone1:
	btfss	GPIO,line
	goto	lp102
#endif
wait_tone1:
	BCF	copyGPIO,_Busy
	BCF	copyGPIO,_LED
	MOVF	copyGPIO,w
	MOVWF	GPIO

	call	tone_detect
	btfss	flags,tone_ok
	goto	wait_tone1
;remove
;	bsf	copyGPIO,_Busy
;	movf	copyGPIO,w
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
	incf	tone_on,f
	decfsz	counter_low,f
	goto	wait_2s_tone
comp55:
	movf	counter_low,f
	btfsc	STATUS,Z
	goto	long_tone
	movlw	min_tone
	subwf	tone_on,w
	btfss	STATUS,C	
	goto	no_busy  ; tone_on<min_tone
	movlw	max_tone
	subwf	tone_on,w
	btfsc	STATUS,C
	goto	no_busy  ; tone_on>=max_tone
	movlw	d'128'
	movwf	counter_low
wait_2s_pause:
;	call	no_busy1
	call	tone_detect
	btfsc	flags,tone_ok
	goto	comp56
	btfsc	flags,tmr_ovf
	incf	tone_off,f
	incf	tone_off,f
	decfsz	counter_low,f
	goto	wait_2s_pause
comp56:
	movf	counter_low,f
	btfsc	STATUS,Z
	goto	no_busy
	movlw	min_tone
	subwf	tone_off,w
	btfss	STATUS,C	
	goto	no_busy
	movlw	max_tone
	subwf	tone_off,w
	btfsc	STATUS, C	
	goto	long_pause
	incf	cycles,f
	btfss	cycles,2	;4 ;3= 8 successive busy cycles
	goto	wt56
;comp57:
	clrf	tone_cnt
;	call	no_busy1
	movf	tone_on,w
	subwf	tone_off,f
	btfss	STATUS, C	
	goto	busy1
	subwf	tone_off,w
	btfss	STATUS, C	
	goto	busy1	
long_pause:
	clrf	tone_cnt
long_tone:
	incf	tone_cnt,f
	btfsc	tone_cnt,4
	goto	busy1
no_busy:
#if 0
	BCF	copyGPIO,_Busy
	BCF	copyGPIO,_LED
	movf	copyGPIO,w
	movwf	GPIO
#endif
	goto	wait_tone1
;remove
no_busy1:
;	bsf	copyGPIO,_Busy
	movf	copyGPIO,w
	movwf	GPIO
;	bcf	copyGPIO,_Busy
	movf	copyGPIO,w
	movwf	GPIO
	return
busy1:
	clrf	tone_cnt
		bsf	copyGPIO,_LED
		bsf	copyGPIO,_Busy
;;	bsf	copyGPIO, pbx
	NOP
	movf	copyGPIO,w
	movwf	GPIO
	movlw	7
	movwf	counter_high
	clrf	counter_low
wt100:
	decfsz	counter_low,f
	goto	wt100
	decfsz	counter_high,f
	goto	wt100
		bcf	copyGPIO,_LED
		bcf	copyGPIO,_Busy
	movf	copyGPIO,w
	movwf	GPIO
	goto	wait_tone1
ind1:
	nop
;	bsf	GPIO,_LED
	nop
	nop
	nop
;	bcf	GPIO,_LED
	NOP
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
	incf	changes,f
rise221:
	btfsc	changes,4 ; 16 semiperiods passed
	goto	calc45
	btfss	GPIO, in
	goto	rise221
	incf	changes,f
;last modif
	goto	fall221
calc45:	
	bcf	INTCON,GIE	;timer interrupt disable
	movf	TMR0,w
	movwf	time1
	decf	time1,f	;  1 command correction for w transfer
	decf	time1,f	;  2 command correction for int dis
	btfsc	flags, tmr_ovf
	goto	no_tone	
; divide by 16
	bcf	STATUS, C
	rrf	time1,f
	bcf	STATUS,C
	rrf	time1,f
	bcf	STATUS,C
	rrf	time1,f
	bcf	STATUS,C
	rrf	time1,f
; comp66:
	call	ind1
	movlw	min_per
	subwf	time1,W
	btfss	STATUS, C
	goto	no_tone
	movlw	max_per
	subwf	time1,W
	btfsc	STATUS,C
	goto	no_tone
	bsf	copyGPIO, tone
	movf	copyGPIO,w
	movwf	GPIO
	bsf	flags, tone_ok
	return
no_tone:
	bcf	copyGPIO,tone
	movf	copyGPIO,w
	movwf	GPIO
	bcf	flags,tone_ok
	return

init:
;	clrf	ADCON0
	movlw	B'00000100'
	movwf	copyGPIO
	bsf	STATUS, RP0
	movlw	optval
	movwf	OPTION_REG & 0x7F
	movlw	modeGPIO	
	movwf	TRISIO	& 0x7F
	movlw	intval
	movwf	INTCON
;	movlw	B'00000111'
;	movwf	ADCON1
	clrf	PIE1	& 0x7F
	bcf	STATUS, RP0
	movlw	valueGPIO
	movwf	GPIO
	return

;	org	2007h
;	dw	_CP_OFF & _WDT_OFF & _PWRTE_ON & _LP_OSC & _MCLRE_OFF
	
	end

