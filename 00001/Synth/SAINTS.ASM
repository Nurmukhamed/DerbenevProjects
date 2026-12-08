_Music	EQU	.1

; F=10 MHz
;**************************************************************************************
;*
;* saints.asm
;*
;**************************************************************************************
;*
;* multi-channel music, using pulse width modulation
;*
;**************************************************************************************

;*
;* device and config options
;*

		LIST		P=16F84

#include <p16f84.inc>

		__config	h'3FFA'

;*
;* definitions
;*

BLOCKSIZE	equ		d'4000'

;*
;* registers
;*

; note values/frequencies
note1		equ		h'0c'
note1hi		equ		h'0d'
note2		equ		h'0e'
note2hi		equ		h'0f'
note3		equ		h'10'
note3hi		equ		h'11'

noteptr		equ		h'12'		; song position
channel		equ		h'13'		; current channel
total		equ		h'14'		; total accumulated amplitude

val1		equ		h'15'
val1hi		equ		h'16'
val2		equ		h'17'
val2hi		equ		h'18'
val3		equ		h'19'
val3hi		equ		h'1a'

blockct		equ		h'1b'
blockcthi	equ		h'1c'

waitct		equ		h'1d'
waitct2		equ		h'1e'

;*
;* code
;*

		org		0

;**************************************************************************************
;*
;* start/intvec
;*
;**************************************************************************************
;*
;* CPU startup/interrupt entry pts
;*
;**************************************************************************************

start		clrf		INTCON
		goto		main
		nop
		nop

intvec		goto		intvec
		nop
		nop
		nop


;**************************************************************************************
;*
;* main
;*
;**************************************************************************************
;*
;*
;*
;**************************************************************************************

main
		;*
		;* Initialise IO ports
		;*

		bsf		STATUS,RP0		; select bank 1

		movlw		b'11111111'
		movwf		TRISA			; port A = all inputs
		clrf		TRISB			; port B = all outputs

		;*
		;* Initialise TMR0
		;*

;		movlw		b'11001000'		; no prescale on tmr0
;		movwf		OPTION_REG		; write into option register
		bcf		STATUS,RP0		; select bank 0

		;*
		;* init tune
		;*

start_tune
		clrf		noteptr			; reset song position

		;*
		;* main tune loop
		;*

tune_loop
		movlw		note1			; set ptr to note1
		movwf		FSR
		movlw		d'3'			; set channel count
		movwf		channel

		;*
		;* get frequencies for this block
		;*

channel_loop
		call		tunedata		; fetch note
		movwf		INDF			; store value
		btfsc		INDF,7			; test for bit 7 - end of tune marker
		goto		start_tune		; restart
		rlf		INDF,f			; get note value*2
		call		freqdata		; get high byte of frequency
		incf		FSR,f			; advance to second location
		movwf		INDF			; write high byte
		decf		FSR,f			; return to first location
		incf		INDF,f			; get note value*2+1
 		call		freqdata		; get low byte of frequency
		movwf	 	INDF			; write low byte
		incf		FSR,f			; advance ptr
		incf		FSR,f
		incf		noteptr,f		; advance note ptr
		decfsz		channel,f		; process all 3 channels
		goto		channel_loop

		;*
 		;* output BLOCKSIZE x 5 samples @ 44100
		;*

		movlw		(BLOCKSIZE >> 8)
		movwf		blockcthi
		movlw		(BLOCKSIZE & h'FF')
		movwf		blockct

block_loop	bcf		PORTB,_Music		; lower output
		clrf		total			; clear total

		movf		note1,w			; get lo inc
		addwf		val1,f			; add to lo
		btfsc		STATUS,C		; carry?
		incf		val1hi,f		; inc hi if so
		movf		note1hi,w		; get hi inc
		addwf		val1hi,f		; add to hi
		btfsc		val1hi,7		; test 32768 bit
		incf		total,f

		movf		note2,w			; get lo inc
		addwf		val2,f			; add to lo
		btfsc		STATUS,C		; carry?
		incf		val2hi,f		; inc hi if so
		movf		note2hi,w		; get hi inc
		addwf		val2hi,f		; add to hi
		btfsc		val2hi,7		; test 32768 bit
		incf		total,f

		movf		note3,w			; get lo inc
		addwf		val3,f			; add to lo
		btfsc		STATUS,C		; carry?
		incf		val3hi,f		; inc hi if so
		movf		note3hi,0		; get hi inc
		addwf		val3hi,f		; add to hi
		btfsc		val3hi,7		; test 32768 bit
		incf		total,f

		movlw		d'4'			; set wait ctr
		movwf		waitct
		decf		total,f			; total is 255 to 2

waitloop:
		bsf		PORTB,_Music
		btfsc		total,7			; test overflow
		bcf		PORTB,_Music

		; 23 ticks...
		movlw		d'7'
		movwf		waitct2
waitloop2	decfsz		waitct2,f
		goto		waitloop2

		decf		total,f
		decfsz		waitct,f
		goto		waitloop

		decfsz		blockct,f
		goto		block_loop
		decfsz		blockcthi,f
		goto		block_loop

		goto		tune_loop


;**************************************************************************************
;*
;* tunedata
;*
;**************************************************************************************
;*
;* table containing three channel note info for tune - fetch from noteptr
;*
;**************************************************************************************

		org		d'512'
tunedata	movlw		(tunedatatable >> 8)
		movwf		PCLATH
		movf		noteptr,0
		addlw		(tunedatatable & h'ff')
		movwf		PCL

tunedatatable
		#include	"tune.asm"


;**************************************************************************************
;*
;* freqdata
;*
;**************************************************************************************
;*
;* table for converting notes to frequencies - read from INDF
;*
;**************************************************************************************

		org		d'768'

freqdata	movlw		(freqdatatable >> 8)
		movwf		PCLATH
		movf		INDF,0
		addlw		(freqdatatable & h'ff')
		movwf		PCL

freqdatatable
		#include	"freq.asm"

;**************************************************************************************
;*
;*
;*
;**************************************************************************************
;*
;*
;*
;**************************************************************************************

;**************************************************************************************
;*
;*
;*
;**************************************************************************************
;*
;*
;*
;**************************************************************************************


		end

;*
;* data
;*

;*
;* end
;*

