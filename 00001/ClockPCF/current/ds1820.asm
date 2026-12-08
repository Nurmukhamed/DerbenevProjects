;#define CLOCK D'4000000'
;#if CLOCK!=D'4000000'
;	ERROR	"Unsupported clock value"
;#endif

#define DS1820PORT	PORTB
#define _DS1820BIT	_DS1820

;--------------------------------------------------------------------
; used routines:
; Delay10mks
;--------------------------------------------------------------------
; used RAM locations
#if 0
DelayTemp			EQU	BASERAM+0x00
DSMAG				EQU	BASERAM+0x00
DSSIGN				EQU	BASERAM+0x00
DS1820TX_Data			EQU	BASERAM+0x00
DS1820RX_Data			EQU	DS1820RX_Data
#endif

;--------------------------------------------------------------------
;#if CLOCK=D'4000000'
Delay10mks:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			RETURN
;#endif

#if 1
;--------------------------------------------------------------------
; out: zero flag is set if OK response
DS1820_Reset:
			CALL	SetDataDirPICtoDS
; 			
			BCF	RAMportB,_DS1820
			CALL	UpdatePortB
			MOVLW	D'72'		; =480+(960-480)/2
			MOVWF	DelayTemp
DS1820_Reset01:
			CALL	Delay10mks
			DECFSZ	DelayTemp,f
			GOTO	DS1820_Reset01

			CALL	SetDataDirDStoPIC
; wait 15..60mks [60]
; Presense pulse 60..240mks [150]
			CLRF	DelayTemp
DS1820_Reset02:
			CALL	Delay10mks
; should be low
			BTFSS	DS1820PORT,_DS1820BIT
			GOTO	DS1820_Reset02a		; got response

			INCF	DelayTemp,f
			MOVLW	D'6'+1		; 60mks
			SUBWF	DelayTemp,w
			BTFSS	STATUS,C
			GOTO	DS1820_Reset02
; no response detected - error
			GOTO	ReturnOne
; found response pulse (low level)
DS1820_Reset02a:
; delay 480mks (minimun)
			MOVLW	D'48'
			MOVWF	DelayTemp
DS1820_Reset03:
			CALL	Delay10mks
			DECFSZ	DelayTemp,f
			GOTO	DS1820_Reset03
; now we should have high level
			BTFSS	DS1820PORT,_DS1820BIT
			GOTO	DS1820_ResetErr
; 
			GOTO	ReturnZero
DS1820_ResetErr:
			GOTO	ReturnOne

;--------------------------------------------------------------------
SetDataDirDStoPIC:
; set data bit for IN (from the DS1820)
			BSF	STATUS,RP0	; select bank 1
			BSF	DS1820PORT,_DS1820BIT	; TRIS
			BCF	STATUS,RP0	; select bank 0
			RETURN

;--------------------------------------------------------------------
SetDataDirPICtoDS:
; set data bit for OUT (from the PIC)
			BSF	STATUS,RP0	; select bank 1
			BCF	DS1820PORT,_DS1820BIT	; TRIS
			BCF	STATUS,RP0	; select bank 0
			RETURN
#endif

;--------------------------------------------------------------------
;++++++++++++++++++++++++++++++++++++++++++++++++++++++
; The following code was modified a little from the original
; (see below)

;http://www.thepicarchive.cwc.net/ds1820.asm
;--------------------------------------------------------------------
;
; The Dallas Semi DS1820 digital Thermometer
;
; This part is *the* answer for 90% of all temperature
; measurement problems.  It comes in a 3 pin transistor
; style package (that's Vcc, Gnd & DataI/O), it's very low
; power, accurate, has half a degree C resolution, is easy
; to use, reads out directly in 9 bit binary degrees C
; and is extendable to any number of sensors on a
; 2 or 3-wire bus.  Its not a cheap part but then it isn't
; expensive either and if you talk nicely to Dallas they'll
; give you a sample.
;
; The interface is half-duplex serial and uses only *one*
; of your PIC's valuable IO pins.  The code that follows
; is a minimal implementation for just reading the temp-
; erature from a single DS1820 device.  More complex code
; would be required to read from multiple devices on a
; 2/3 wire bus, but this will get you started.
;
; BTW the chip also includes a little dollup of EEPROM.
;
; The part's data sheet is available from the Dallas web
; page: http://www.dalsemi.com
;
; Enjoy.  (As they say)
;
; Steve.Marchant@Nottingham.ac.uk
;
;--------------------------------------------------------------------

	;	DS1820 support for PIC16C84

	;	Requires DS1820 DQ pin connected to PORTB
	;	on pin _DS1820BIT
	;	Requires TMP0,1 & 2 temporary working files.
	;	Results are stored in DSSIGN and DSMAG files.
	;	DSSIGN is 0 if temp is +ve, FF if temp -ve.
	;	DSMAG contains the 8 bit temperature reading
	;	LSB = .5 degrees C, see Dallas Data Sheet.
	;	Just call NEWTEMP every time round in your
	;	main loop and test the W reg to see if
	;	new data is available.
	;	NOTE parts of this code are timing critical
	;	and must be run with INTERRUPTS turned OFF!
	;	see the INTSON and INTSOFF macros below.

NEWTEMP:

	;	Returns W<>0 if no new data ready yet
	;	or W=0 if a new measurement has been made
	;	Data will be saved to DSSIGN & DSMAG
	;	TMP0..2 will be destroyed
	;	Return W=0 if reading is OK
	;	or W=1 if an error is encountered.
	;	NOTE in this case DSMAG and DSSIGN will
	;	     be in an undefined state
	;
	CALL	DSRX8		; CHECK DS1820 STATUS
	ADDLW	.1		; 255=READY => 0=READY
	BTFSS	STATUS,Z	; Z set = READY
	GOTO	BADTMP	;	RETURN		; W non zero = not ready

	;	Get current temperature reading
	;	and start the next conversion

GETEMP:	
	CALL	DS1820_Reset	;DSRESET
	BTFSS	STATUS,Z	; Z BIT SET MEANS RESP. OK
	GOTO	BADTMP
	MOVLW	H'CC'		; SKIP PROM
	CALL	DSTX8
	MOVLW	H'BE'		; READ SCRATCH PAD
	CALL	DSTX8
	CALL	DSRX8		; MAGNITUDE
	MOVWF	DSMAG
	CALL	DSRX8		; SIGN (FF=-VE, 00=+VE)
	MOVWF	DSSIGN

	CALL	DS1820_Reset	;DSRESET		; SEEN ENOUGH, RESTART
	MOVLW	H'CC'		; SKIP PROM
	CALL	DSTX8
	MOVLW	H'44'		; START CONVERT
	CALL	DSTX8

	;
	;	IF DSSIGN NOT 255 OR 0 THEN ERROR
	;

	MOVF	DSSIGN,W
	BTFSC	STATUS,Z
	GOTO	OKTMP
	ADDLW	.1
	BTFSS	STATUS,Z
	GOTO	BADTMP
OKTMP:
	BSF	STATUS,Z		; W = 0 : DATA READY
	RETLW	0x00
BADTMP:
	BCF	STATUS,Z		; W <> 0 : ERROR
	RETLW	0x01
	

;--------------------------------------------------------------------

	;	DS1820 MACROS

DQLOW:	MACRO
	BCF	DS1820PORT,_DS1820BIT	; DQ BIT READY LO
	BSF	STATUS,RP0
	BCF	DS1820PORT,_DS1820BIT	; DQ BIT NOW O/P
	BCF	STATUS,RP0
	ENDM


DQHIZ:	MACRO
	BSF	STATUS,RP0
	BSF	DS1820PORT,_DS1820BIT	; DQ BIT NOW I/P
	BCF	STATUS,RP0
	ENDM


PAUSE:	MACRO	DLYF
	MOVLW	(DLYF / .5) - .1
	MOVWF	DelayTemp
	CALL	DLY5N
	ENDM


;--------------------------------------------------------------------

	;	DS1820 SUBROUTINES


DLY5N:		NOP
		NOP
		DECFSZ	DelayTemp,f
		GOTO	DLY5N
		RETURN

;--------------------------------------------------------------------
DSTX8:
		MOVWF	DS1820TX_Data		; DATA TO TX
		MOVLW	.8
		MOVWF	ByteCounter		; LOOP COUNTER
DSTXLP:	
		DQLOW
		CALL	Delay10mks	;		PAUSE	.10
		RRF	DS1820TX_Data,f
		BTFSC	STATUS,C
		BSF	DS1820PORT,_DS1820BIT	; DQ HI IF BIT WAS 1
		PAUSE	.70
		DQHIZ
		NOP
		DECFSZ	ByteCounter,f
		GOTO	DSTXLP
		RETURN


;--------------------------------------------------------------------
DSRX8:		MOVLW	.8
		MOVWF	ByteCounter
DSRXLP:	
;		CALL	DisableInterrupts
		DQLOW
		CALL	Delay10mks	;		PAUSE	.10
		DQHIZ
		NOP
		NOP
		MOVF	PORTB,W
;		CALL	EnableInterrupts
		ANDLW	1 << _DS1820BIT	; ->0 IF DATA BIT LOW
		ADDLW	.255		; C IF W > 0
		RRF	DS1820RX_Data,f
		PAUSE	.60
		DECFSZ	ByteCounter,f
		GOTO	DSRXLP
		MOVF	DS1820RX_Data,W
		RETURN
;--------------------------------------------------------------------

