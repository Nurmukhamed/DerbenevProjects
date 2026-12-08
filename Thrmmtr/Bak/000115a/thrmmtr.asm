; Date: 13-Jan-2000 23:00 Rev. A
;------------------- Project 'Thermometer' --------------------
; F=4MHz
#define	CLOCK_Freq	.1000000	; OSC/4
#include <p16F84.inc>        ; processor specific variable definitions
	 __CONFIG   _CP_OFF & _WDT_OFF & _PWRTE_ON & _XT_OSC

; (1)Init->(2)Pause1->(3)ShowTemperature->(2)

;		TITLE	"Project"
		LIST P=16F84

		INCLUDE	"PicReg.equ"
		INCLUDE	"Ram.asm"
		INCLUDE	"Pins.asm"
		INCLUDE "Const.asm"

		ORG	0000h

		GOTO	Start		; 0000
		NOP			; 0001
		NOP			; 0002
		NOP			; 0003
		GOTO	Start		; 0004

#define DEBUG	1	; 0==FALSE

Start:
		CALL	PowerOnInit
		MOVLW	_Init
		CALL	SetState
Begin:
		CALL	Branch
		GOTO	Begin

;--------------------------------------------------------------------
ShowDelay:
		MOVWF	DelayTemp
		MOVLW	.100
		MOVWF	DelayValue
Dly1:		DECFSZ	DelayValue,f
		GOTO	Dly1
		MOVF	DelayTemp,w
		RETURN

;--------------------------------------------------------------------
Delay:
		MOVWF	DelayTemp
		MOVLW	.220
		MOVWF	DelayValue
Dly:		DECF	DelayValue,f
		BTFSS	STATUS,Z
		GOTO	Dly
		MOVF	DelayTemp,w
		RETURN

;-------------- Branch - go to specified state ---------------------
Branch:
		MOVLW	_MaxNumberOfStates+1	;number of states
		SUBWF	State,w			;W:=State-nn
		BTFSC	STATUS,C
		GOTO	BranchError		;C=0 if (-)
		MOVF	State,w
		MOVWF	Offset

 		MOVLW	LOW Branch_Table1	;
		ADDWF	Offset,1		; Offset is [00..10h]
		MOVLW	HIGH Branch_Table1
		BTFSC	STATUS,C
		ADDLW	1
		MOVWF	PCLATH
		MOVF	Offset,w		
		MOVWF	PCL			; load computed offset in PCL
BranchError:
;		MOVLW	_StateError
CriticalError:
		INCF	Port_B,f
		GOTO	CriticalError
Branch_Table1:

_Init			EQU	0
			GOTO	Init			;0
_ShowTemperature	EQU	1
			GOTO	ShowTemperature
_Pause1			EQU	2
			GOTO	Pause1
_MaxNumberOfStates	EQU	3

;Set the state specified in W register
SetState:
		MOVWF	State
		RETURN

;--------------------------------------------------------------------
Init:
		CALL	ClearElapsedTime
		CALL	SetPauseTimeout
		MOVLW	_Pause1
		CALL	SetState
		RETURN

;--------------------------------------------------------------------
Pause1:
		CALL	SelectNone
		CALL	IncElapsedTime
		CALL	TimeoutCheck
		BTFSS	STATUS,Z
		GOTO	Pause1Ret

; change state to ShowTemperature
		CALL	SetTemperatureTimeout
		CALL	MeasureTemperature
		MOVLW	_ShowTemperature
		CALL	SetState
		CALL	ClearElapsedTime
Pause1Ret:
		RETURN

;--------------------------------------------------------------------
MeasureTemperature:
;Convert Result (Low byte) to BCD [00.99]
		CALL	SelectNone
		CALL	GetTemperature

		BTFSS	DSSIGN,7	; check the sign
		GOTO	MeasureTempPlus
; Negative temperarture
		MOVF	DSMAG,w
		XORLW	0xFF
		ADDLW	0x01
MeasureTempPlus:
		CALL	Bin2BCD

		SWAPF	BCD_Result,w
		ANDLW	0Fh
		CALL	LED_DisplayDigit
		MOVWF	DisplayDigit3
		MOVF	BCD_Result,w
		ANDLW	0Fh
		CALL	LED_DisplayDigit
		MOVWF	DisplayDigit2

		MOVLW	12h			; 'o' sign
		CALL	LED_DisplayDigit
		MOVWF	DisplayDigit1

		MOVLW	0Ch			; 'C' sign
		CALL	LED_DisplayDigit
		MOVWF	DisplayDigit0
		RETURN

;--------------------------------------------------------------------
ShowTemperature:
		CALL	SelectNone
		MOVLW	B'000000101'	; '-' sign
		BTFSS	DSSIGN,7	; check the sign
		IORLW	B'000001010'	; '+' sign
		MOVWF	_LED_Data
		CALL	Select4
		CALL	ShowDelay

;--------------------------------------------
		CALL	SelectNone
;;		MOVF	DisplayDigit0,w
;
;;		MOVWF	_LED_Data
;;		CALL	Select3
;;		CALL	SelectNone
;;		MOVF	DisplayDigit1,w
;
;;		MOVWF	_LED_Data
;;		CALL	Select2
;;		CALL	SelectNone
		MOVF	DisplayDigit2,w
;
		MOVWF	_LED_Data
		CALL	Select1
		CALL	ShowDelay
		CALL	SelectNone
		MOVF	DisplayDigit3,w
;
		MOVWF	_LED_Data
		CALL	Select0
		CALL	ShowDelay
		CALL	SelectNone

;xxx
		CALL	IncElapsedTime
		CALL	TimeoutCheck
		BTFSS	STATUS,Z
		GOTO	ShowTemperatureRet
; change state
		MOVLW	_Pause1
		CALL	SetState

		CALL	SetPauseTimeout
		CALL	ClearElapsedTime

ShowTemperatureRet:
		RETURN

;--------------------------------------------------------------------
GetTemperature:
	CALL	NEWTEMP
	ADDLW	0
	BTFSC	STATUS,Z
	GOTO	NotReady
	RRF	DSMAG,w
	ANDLW	7fh	
	GOTO	Ready
	GOTO	NotReady
Ready:
	MOVWF	CurrentTemperature
	GOTO	GetTemperature1
NotReady:
	GOTO	GetTemperature
;----------------
GetTemperature1:
	MOVF	CurrentTemperature,w
	RETURN

;--------------------------------------------------------------------
;------- Update PortA based on memory mirror cell ------------
UpdatePortA:
		MOVWF	RAMportAtemp
		MOVF	RAMportA,w
		MOVWF	Port_A
		MOVF	RAMportAtemp,w
		RETURN
;--------------------------------------------------------------------
;------- Update PortB based on memory mirror cell ------------
UpdatePortB:
		MOVWF	RAMportBtemp
		MOVF	RAMportB,w
		MOVWF	Port_B
		MOVF	RAMportBtemp,w
		RETURN

;--------------------------------------------------------------------
SetTemperatureTimeout:
		MOVLW	_TemperatureTimeoutG
		MOVWF	TimeoutG
		MOVLW	_TemperatureTimeoutH
		MOVWF	TimeoutH
		MOVLW	_TemperatureTimeoutL
		MOVWF	TimeoutL
		RETURN

;--------------------------------------------------------------------
SetPauseTimeout:
		MOVLW	_PauseTimeoutG
		MOVWF	TimeoutG
		MOVLW	_PauseTimeoutH
		MOVWF	TimeoutH
		MOVLW	_PauseTimeoutL
		MOVWF	TimeoutL
		RETURN

;------------------ Clear Elapsed Time --------------------------
ClearElapsedTime:
		CLRF	ElapsedTimeL
		CLRF	ElapsedTimeH
		CLRF	ElapsedTimeG
		RETURN

;------------------ Increment Elapsed Time --------------------------
IncElapsedTime:
		INCFSZ	ElapsedTimeL,f
		GOTO	IE0
		INCFSZ	ElapsedTimeH,f
		GOTO	IE0
		INCF	ElapsedTimeG,f
IE0:
		RETURN

;--------------------- Timeout Check --------------------------
TimeoutCheck:
;Compare ElapsedTime And specified Time
;Compare highest bytes
		MOVF	TimeoutG,W		;
		SUBWF	ElapsedTimeG,w		;W:=ElapsedTimeG-nn
		BTFSS	STATUS,Z
		GOTO	Cmpr_notz
;Compare higher bytes
		MOVF	TimeoutH,W		;
		SUBWF	ElapsedTimeH,w		;W:=ElapsedTimeH-nn
		BTFSS	STATUS,Z
		GOTO	Cmpr_notz
;Compare lower bytes
		MOVF	TimeoutL,W		;
		SUBWF	ElapsedTimeL,w		;W:=ElapsedTimeL-nn
Cmpr_notz:
		BTFSS	STATUS,C		;C=0 of (-) ElapsedTimeL<SpecifiedTimeL
		GOTO	TE_Exit
;If ElapsedTime>Timeout Value then we're here
Timeout:
		ANDLW	0
		RETURN			; Timeout has been reached
TE_Exit:
		MOVLW	1
		IORLW	0			; Timeout hasn't been reached
		RETURN

PowerOnInit:
; Set Bank 0 (00h-7fh)
		BCF	STATUS,RP1
		BCF	STATUS,RP0

; Set Bank 1 (80h -ffh)
		BSF	STATUS,RP0
		MOVLW	_Init_A1
		MOVWF	TRISA		;Set data direction for Port_A
		MOVLW	_Init_B1
		MOVWF	TRISB		;Set data direction for Port_B
		BCF	STATUS,RP0
		CLRF	Port_A		; turn off everything
		CLRF	Port_B		;

		CLRF	ElapsedTimeL
		CLRF	ElapsedTimeH
		CLRF	ElapsedTimeG

		BCF	Flag,_Timeout
		RETURN

;--------------------------------------------------------------------
SelectDigit:
		MOVWF	select_temp
		SUBLW	.4
		BTFSS	STATUS,C
		GOTO	SelectNone
		MOVLW	LOW Select_Table1		;
		ADDWF	Offset,f		; Offset is [00..10h]
		MOVLW	HIGH Select_Table1
		BTFSC	STATUS,C
		ADDLW	1
		MOVWF	PCLATH
		MOVF	Offset,w		
		MOVWF	PCL			; load computed offset in PCL
Select_Table1:
		GOTO	Select0
		GOTO	Select1
		GOTO	Select2
		GOTO	Select3
SelectNone:
		MOVLW	0FFh
		MOVWF	RAMportA
		CALL	UpdatePortA
		RETURN
Select0:
		MOVLW	0FEh
		MOVWF	RAMportA
		CALL	UpdatePortA
		RETURN
Select1:
		MOVLW	0FDh
		MOVWF	RAMportA
		CALL	UpdatePortA
		RETURN
Select2:
		MOVLW	0FBh
		MOVWF	RAMportA
		CALL	UpdatePortA
		RETURN
Select3:
		MOVLW	0F7h
		MOVWF	RAMportA
		CALL	UpdatePortA
		RETURN

Select4:
		MOVLW	0EFh
		MOVWF	RAMportA
		CALL	UpdatePortA
		RETURN

;----------------- Bin to BCD Conversion ------------------
Bin2BCD:
		clrf	BCD_temp	;
		call	Display_100
		return
Display_100
		incf	BCD_temp,f
		addlw	.156		; == -100
		BTFSC	STATUS,C
		GOTO	Display_100	
		decf	BCD_temp,f
		addlw	.100
; error if WREG is not zero (overflow condition)

		clrf	BCD_temp
Display_10
		incf	BCD_temp,f
		addlw	.246		; == -10
		BTFSC	STATUS,C
		GOTO	Display_10
		decf	BCD_temp,f
		addlw	.10
		call	OutHighNibble		
		MOVWF	BCD_temp
		call	OutLowNibble		
		MOVF	BCD_Result,w
		return
OutHighNibble:	
		MOVWF	temp
		MOVF	BCD_temp,w
		MOVWF	BCD_Result
		ADDLW	0	; clear carry
		RLF	BCD_Result,f
		RLF	BCD_Result,f
		RLF	BCD_Result,f
		RLF	BCD_Result,f
		MOVF	temp,w
		RETURN
OutLowNibble:	
		MOVWF	temp
		MOVF	BCD_temp,w
		IORWF	BCD_Result,f
		MOVF	temp,w
		RETURN

;--------------------------------------------------------------------
LED_DisplayDigit:
		MOVWF	LED_Digit
;		MOVF	LED_Digit,w		; check for range
		SUBLW	LED_Table1_end-LED_Table1-1
		BTFSS	STATUS,C
		GOTO	LEDerror		;C=0 if (-)
		MOVF	LED_Digit,w
LEDok1:
		MOVWF	Offset
		CALL	LED1
;		BTFSS	ElapsedTimeL,0
;		IORLW	80h		; Set segment H
;		MOVWF	_LED_Data
		RETURN	

LEDerror:	MOVLW	LED_Table1_end-LED_Table1-1 ;last value from table
		GOTO	LEDok1

LED1:
		MOVLW	LOW LED_Table1		;
		ADDWF	Offset,f		; Offset is [00..10h]
		MOVLW	HIGH LED_Table1
		BTFSC	STATUS,C
		ADDLW	1
		MOVWF	PCLATH
		MOVF	Offset,w		
		MOVWF	PCL			; load computed offset in PCL
LED_Table1:
		RETLW	B'00111111'		; 0	00
		RETLW	B'00000110'		; 1	01
		RETLW	B'01011011'		; 2	02
		RETLW	B'01001111'		; 3	03
		RETLW	B'01100110'		; 4	04
		RETLW	B'01101101'		; 5	05
		RETLW	B'01111101'		; 6	06
		RETLW	B'00100111'		; 7	07
		RETLW	B'01111111'		; 8	08
		RETLW	B'01101111'		; 9	09
		RETLW	B'01110111'		; A	0A
		RETLW	B'01111100'		; b	0B
		RETLW	B'00111001'		; c	0C
		RETLW	B'01011110'		; d	0D
		RETLW	B'01111001'		; e	0E
		RETLW	B'01110001'		; f	0F
		RETLW	B'00000000'		; ' '	10
		RETLW	B'01000000'		; '-'	11
		RETLW	B'01100011'		; 'o' (upper)	12
		RETLW	B'00111110'		; 'U'	13 Out of Range
LED_Table1_end:
_SpaceSign	EQU	10h			; ' '
_MinusSign	EQU	11h			; '-'
_O_Sign		EQU	12h			; 'o'
_U_Sign		EQU	13h			; 'U'


;++++++++++++++++++++++++++++++++++++++++++++++++++++++
; The following code was modified a little from the original
; (see below)

;http://www.thepicarchive.cwc.net/ds1820.asm
; --------------------------------------------------------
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
; --------------------------------------------------------

	;	DS1820 support for PIC16C84

	;	Requires DS1820 DQ pin connected to PORTB
	;	on pin DSBIT (DSBIT may be in the range 0..4)
	;	My hardware runs with DSBIT EQU 3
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
	RETURN			; W non zero = not ready

	;	Get current temperature reading
	;	and start the next conversion

GETEMP:	CALL	DSRESET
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
	CALL	DSRESET		; SEEN ENOUGH, RESTART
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
	CLRW			; W = 0 : DATA READY
	RETURN
BADTMP:
	MOVLW	.1		; W <> 0 : ERROR
	RETURN
	

; ---------------------------------------------------------

	;	DS1820 MACROS

DQLOW:	MACRO
	BCF	Port_B,DSBIT	; DQ BIT READY LO
	BSF	STATUS,RP0
	BCF	TRISB,DSBIT	; DQ BIT NOW O/P
	BCF	STATUS,RP0
	ENDM


DQHIZ:	MACRO
	BSF	STATUS,RP0
	BSF	TRISB,DSBIT	; DQ BIT NOW I/P
	BCF	STATUS,RP0
	ENDM


PAUSE:	MACRO	DLYF
	MOVLW	(DLYF / .5) - .1
	MOVWF	TMP0
	CALL	DLY5N
	ENDM


; ------------------------------------------------------------

	;	DS1820 SUBROUTINES


DLY5N:		NOP
		NOP
		DECFSZ	TMP0,f
		GOTO	DLY5N
		RETURN



DSRESET:
;	DESTROYS TMP0,1
;	RETURNS 0 IN W IF VALID RESPONSE
;
		DQLOW
		PAUSE	.600
;		CALL	DisableInterrupts
		DQHIZ
		PAUSE	.65		; WAIT 67us FOR RESP BIT
		NOP
		NOP
		MOVF	Port_B,W
;		CALL	EnableInterrupts
		ANDLW	1 << DSBIT
		MOVWF	TMP1
		PAUSE	.300
		MOVF	TMP1,W		; RESPONSE IN W
		RETURN



DSTX8:
		MOVWF	TMP2		; DATA TO TX
		MOVLW	.8
		MOVWF	TMP1		; LOOP COUNTER
DSTXLP:	
		DQLOW
		PAUSE	.10
		RRF	TMP2,f
		BTFSC	STATUS,C
		BSF	Port_B,DSBIT	; DQ HI IF BIT WAS 1
		PAUSE	.70
		DQHIZ
		NOP
		DECFSZ	TMP1,f
		GOTO	DSTXLP
		RETURN


DSRX8:		MOVLW	.8
		MOVWF	TMP1
DSRXLP:	
;		CALL	DisableInterrupts
		DQLOW
		PAUSE	.10
		DQHIZ
		NOP
		NOP
		MOVF	Port_B,W
;		CALL	EnableInterrupts
		ANDLW	1 << DSBIT	; ->0 IF DATA BIT LOW
		ADDLW	.255		; C IF W > 0
		RRF	TMP2,f
		PAUSE	.60
		DECFSZ	TMP1,f
		GOTO	DSRXLP
		MOVF	TMP2,W
		RETURN


;---------------------------------------------------------

		END

