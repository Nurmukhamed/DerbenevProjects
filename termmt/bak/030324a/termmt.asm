; Date: 2003-0324
;------- Project 'TERMMT' -------
; Status: looks ok

#define CLOCK	D'4000000'
#define	PIC16F628	1


			TITLE	"PROJECT"
			LIST P=16F628
#include <p16f628.inc>        ; processor specific variable definitions
	__CONFIG _CP_ALL & _WDT_ON & _BODEN_ON & _PWRTE_ON & _HS_OSC & _MCLRE_OFF & _LVP_OFF

			INCLUDE	"ram.asm"
			INCLUDE	"pins.asm"
			INCLUDE "const.asm"

			ORG	0000h

			GOTO	Start		; 0000
			NOP			; 0001
			NOP			; 0002
			NOP			; 0003
			GOTO	IntHandle	; 0004

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit
;			CALL	PowerupDelay
			MOVLW	_MinusSign
			CALL	GetLED_Digit
			CALL	FillScreen
			CALL	UpdateScreen

;--------------------------------------------------------------------
			CALL	SetTimeout
			CALL	ClearElapsedTime
MainCycle:
			CLRWDT
#if 1
			CALL	NEWTEMP
			IORLW	0x00
			BTFSS	STATUS,Z
			GOTO	MainCycle01
#else
; test
		MOVLW	0x00
		MOVWF	DSSIGN
		MOVLW	D'1'
		MOVWF	DSMAG
#endif
; update screen
			CALL	ShowTemperature
			CALL	UpdateScreen
			CALL	ClearElapsedTime
			GOTO	MainCycle
MainCycle01:
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z
			GOTO	MainCycle

		
			MOVLW	_MinusSign
			CALL	GetLED_Digit
			CALL	FillScreen
			CALL	UpdateScreen

			CALL	ClearElapsedTime
			GOTO	MainCycle

;--------------------------------------------------------------------
ShowTemperature:
; check temperature range (00..99 degrees C)
			MOVF	DSSIGN,f
			BTFSS	STATUS,Z
			GOTO	ShowTemperatureMinus
; Check t<=99
			RRF	DSMAG,w
			ANDLW	0x7F
			MOVWF	temp
			MOVLW	D'100'
			SUBWF	temp,w
			BTFSC	STATUS,C
			GOTO	ShowTemperaturePlus02
; t<100 degrees
			MOVLW	D'9'+1
			SUBWF	temp,w
			BTFSC	STATUS,C
			GOTO	ShowTemperaturePlus01
; t<=9 [0..+9] degrees
			MOVF	temp,w
			CALL	Bin2BCD
			MOVWF	Temperature
; Display ' N.No'
			MOVLW	_SpaceSign
			CALL	GetLED_Digit
			MOVWF	Digit3

			MOVF	Temperature,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			CALL	ActivateSegmentH
			MOVWF	Digit2
; check if we have '.0' or '.5' degrees
			MOVLW	0x00
			BTFSC	DSMAG,0
			MOVLW	0x05
			CALL	GetLED_Digit
			MOVWF	Digit1

			MOVLW	_O_Sign		; Degree symbol
			CALL	GetLED_Digit
			MOVWF	Digit0

			CALL	UpdateScreen

			GOTO	ShowTemperatureRet
ShowTemperaturePlus01:
			MOVF	temp,w
			CALL	Bin2BCD
			MOVWF	Temperature
; Display 'NN.No'
			SWAPF	Temperature,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit3

			MOVF	Temperature,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			CALL	ActivateSegmentH
			MOVWF	Digit2

; check if we have '.0' or '.5' degrees
			MOVLW	0x00
			BTFSC	DSMAG,0
			MOVLW	0x05
			CALL	GetLED_Digit
			MOVWF	Digit1
		
			MOVLW	_O_Sign		; Degree symbol
			CALL	GetLED_Digit
			MOVWF	Digit0

			CALL	UpdateScreen
			GOTO	ShowTemperatureRet
; t>=100
ShowTemperaturePlus02:
; Check t<125
			RRF	DSMAG,w
			ANDLW	0x7F
			MOVWF	temp
			MOVLW	D'125'
			SUBWF	temp,w
			BTFSC	STATUS,C
			GOTO	ShowTemperaturePlus03
; t<125 degrees
			MOVLW	D'100'
			SUBWF	temp,w
			CALL	Bin2BCD
			MOVWF	Temperature
; Display 'NNNo'
			MOVLW	0x1
			CALL	GetLED_Digit
			MOVWF	Digit3

			SWAPF	Temperature,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit2

			MOVF	Temperature,w
			ANDLW	0x0F
			CALL	GetLED_Digit
#if 0
			CALL	ActivateSegmentH
#endif
			MOVWF	Digit1
#if 0
; check if we have '.0' or '.5' degrees
			MOVLW	0x00
			BTFSC	DSMAG,0
			MOVLW	0x05
#else
			MOVLW	_O_Sign		;
#endif
			CALL	GetLED_Digit
			MOVWF	Digit0
			CALL	UpdateScreen
			GOTO	ShowTemperatureRet
ShowTemperaturePlus03:
; t>=125
; show 'hhho'
			CALL	GetSym_H
			MOVWF	Digit3
			MOVWF	Digit2
			MOVWF	Digit1
			MOVLW	_O_Sign		;
			CALL	GetLED_Digit
			MOVWF	Digit0
			CALL	UpdateScreen
			GOTO	ShowTemperatureRet
; negative temperature
ShowTemperatureMinus:
; convert to positive
			MOVLW	0xFF
			XORWF	DSMAG,f
			INCF	DSMAG,f

			RRF	DSMAG,w
			ANDLW	0x7F
			MOVWF	temp
			MOVLW	D'55'
			SUBWF	temp,w
			BTFSC	STATUS,C
			GOTO	ShowTemperatureMinus02
; t<55 [0..-54] degrees
			MOVLW	D'9'+1
			SUBWF	temp,w
			BTFSC	STATUS,C
			GOTO	ShowTemperatureMinus01
; t<=9 [-1..-9] degrees
			MOVF	temp,w
			CALL	Bin2BCD
			MOVWF	Temperature
; Display '-N.No'
			MOVLW	_MinusSign
			CALL	GetLED_Digit
			MOVWF	Digit3

			MOVF	Temperature,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			CALL	ActivateSegmentH
			MOVWF	Digit2
; check if we have '.0' or '.5' degrees
			MOVLW	0x00
			BTFSC	DSMAG,0
			MOVLW	0x05
			CALL	GetLED_Digit
			MOVWF	Digit1

			MOVLW	_O_Sign		; Degree symbol
			CALL	GetLED_Digit
			MOVWF	Digit0

			CALL	UpdateScreen

			GOTO	ShowTemperatureRet
ShowTemperatureMinus01:
			MOVF	temp,w
			CALL	Bin2BCD
			MOVWF	Temperature
; Display '-NNo'
			MOVLW	_MinusSign		;
			CALL	GetLED_Digit
			MOVWF	Digit3

			SWAPF	Temperature,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit2

			MOVF	Temperature,w
			ANDLW	0x0F
			CALL	GetLED_Digit
#if 0
			CALL	ActivateSegmentH
#endif
			MOVWF	Digit1
#if 0
; check if we have '.0' or '.5' degrees
			MOVLW	0x00
			BTFSC	DSMAG,0
			MOVLW	0x05
#else
			MOVLW	_O_Sign
#endif
			CALL	GetLED_Digit
			MOVWF	Digit0
			CALL	UpdateScreen

#if 0
			CALL	GetSym_L
			CALL	FillScreen
			CALL	UpdateScreen
#else

#endif
			GOTO	ShowTemperatureRet
ShowTemperatureMinus02:
; t>=55 [-55..] degrees
; show 'LLLo'
			CALL	GetSym_L
			MOVWF	Digit3
			MOVWF	Digit2
			MOVWF	Digit1
			MOVLW	_O_Sign		;
			CALL	GetLED_Digit
			MOVWF	Digit0
			CALL	UpdateScreen
			GOTO	ShowTemperatureRet

ShowTemperatureRangeError:
			CALL	GetSym_H
			CALL	FillScreen
			CALL	UpdateScreen
			GOTO	ShowTemperatureRet
#if 1
; test in hex
			SWAPF	DSSIGN,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit3

			MOVF	DSSIGN,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit2

			SWAPF	DSMAG,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit1

			MOVF	DSMAG,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit0
#else

#endif
ShowTemperatureRet:
			RETURN

;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
_SetTimeout		EQU	D'3500'		; D'700' is minimum for DS1820 to be ready
_SetTimeoutG		EQU	D'0'
SetTimeout:
			MOVLW	_SetTimeoutG
			MOVWF	TimeoutG
			MOVLW	HIGH	_SetTimeout
			MOVWF	TimeoutH
			MOVLW	LOW	_SetTimeout
			MOVWF	TimeoutL
			RETURN
;--------------------------------------------------------------------
; Timing: 7 (including CALL)
ClearElapsedTime:
			CLRF	ElapsedTimeG
			CLRF	ElapsedTimeH
			CLRF	ElapsedTimeL
			RETURN

;--------------------------------------------------------------------
; Timing: 9 commands (incl. CALL)
IncElapsedTime:
			INCFSZ	ElapsedTimeL,f
			GOTO	IE0
			INCFSZ	ElapsedTimeH,f
			GOTO	IncElapsedTimeRet
			INCF	ElapsedTimeG,f
			RETURN
IE0:
			GOTO	IncElapsedTimeRet
IncElapsedTimeRet:
			RETURN
;--------------------------------------------------------------------
; Fixed timing: 25 cycles (incl. CALL)
TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare highest bytes
			MOVF	TimeoutG,w		;
			SUBWF	ElapsedTimeG,w		; W:=ElapsedTimeG-nn
			BTFSS	STATUS,C
			GOTO	TE_ExitG		; C=0 if (-) ElapsedTimeH<SpecifiedTimeH
			BTFSS	STATUS,Z
			GOTO	TE_TimeoutG		; ElapsedTimeH>SpecifiedTimeH
			NOP
; Compare higher bytes
; 18 cycles (incl. CALL)
;TimeoutCheck:
			MOVF	TimeoutH,w		;
			SUBWF	ElapsedTimeH,w		; W:=ElapsedTimeH-nn
			BTFSS	STATUS,C
			GOTO	TE_Exit01		; C=0 if (-) ElapsedTimeH<SpecifiedTimeH
			BTFSC	STATUS,Z
			GOTO	CompareL
			GOTO	Timeout01		; ElapsedTimeH>SpecifiedTimeH
Timeout01:
			GOTO	$+1
			GOTO	Timeout
TE_TimeoutG:
			GOTO	$+1
TE_ExitG:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			NOP
TE_Exit01:
			GOTO	$+1
			GOTO	$+1
			NOP
			GOTO	TE_Exit
CompareL:
; Compare lower bytes
			MOVF	TimeoutL,W		;
			SUBWF	ElapsedTimeL,w		;W:=ElapsedTimeL-nn
			BTFSS	STATUS,C		;C=0 of (-) ElapsedTimeL<SpecifiedTimeL
			GOTO	TE_Exit
			NOP
; If ElapsedTime>Timeout Value then we're here
Timeout:
			NOP
			ANDLW	0x00
			RETURN			; Timeout has been reached
TE_Exit:
			MOVLW	0x01
			IORLW	0x00		; Timeout hasn't been reached
			RETURN

;--------------------------------------------------------------------
; in: w=xxxxnnnn
; out: w='0'..'9' or 'A'..'F'
GetHexChar:
			ANDLW	0Fh
			SUBLW	.10-1
			BTFSC	STATUS,C
			GOTO	NumberL
; Letter (A..F)
			XORLW	0FFh
			ADDLW	'A'
			GOTO	NumberL1
NumberL:
			ADDLW	0F6h	; =-10
			XORLW	0FFh
			ADDLW	'0'
NumberL1:
			RETURN

;--------------------------------------------------------------------
UpdateScreen:
			CALL	SelectNone
			MOVF	Digit0,w
			MOVWF	PORTB
			CALL	Select0
			MOVF	Digit1,w
			MOVWF	PORTB
			CALL	Select1
			MOVF	Digit2,w
			MOVWF	PORTB
			CALL	Select2
			MOVF	Digit3,w
			MOVWF	PORTB
			CALL	Select3
			RETURN

;--------------------------------------------------------------------
Select0:
			MOVLW	((1<<_Select0)|(1<<_Select1)|(1<<_Select2)|(1<<_Select3))^0xFF
			ANDWF	RAMportA,f
			MOVLW	(1<<_Select0)
			IORWF	RAMportA,f
			CALL	UpdatePortA
			GOTO	SelectNone

;--------------------------------------------------------------------
Select1:
			MOVLW	((1<<_Select0)|(1<<_Select1)|(1<<_Select2)|(1<<_Select3))^0xFF
			ANDWF	RAMportA,f
			MOVLW	(1<<_Select1)
			IORWF	RAMportA,f
			CALL	UpdatePortA
			GOTO	SelectNone

;--------------------------------------------------------------------
Select2:
			MOVLW	((1<<_Select0)|(1<<_Select1)|(1<<_Select2)|(1<<_Select3))^0xFF
			ANDWF	RAMportA,f
			MOVLW	(1<<_Select2)
			IORWF	RAMportA,f
			CALL	UpdatePortA
			GOTO	SelectNone

;--------------------------------------------------------------------
Select3:
			MOVLW	((1<<_Select0)|(1<<_Select1)|(1<<_Select2)|(1<<_Select3))^0xFF
			ANDWF	RAMportA,f
			MOVLW	(1<<_Select3)
			IORWF	RAMportA,f
			CALL	UpdatePortA
			GOTO	SelectNone

;--------------------------------------------------------------------
SelectNone:
			MOVLW	((1<<_Select0)|(1<<_Select1)|(1<<_Select2)|(1<<_Select3))^0xFF
			ANDWF	RAMportA,f
			GOTO	UpdatePortA
			
;--------------------------------------------------------------------
FillScreen:
			MOVWF	Digit3
			MOVWF	Digit2
			MOVWF	Digit1
			MOVWF	Digit0
			RETURN

;--------------------------------------------------------------------
ActivateSegmentH:
#if 1	; COMMON_ANODE
			ANDLW	(1<<_SegH)^0xFF
#else
			IORWF	(1<<_SegH)
#endif
			RETURN

;--------------------------------------------------------------------
GetLED_Digit:
			MOVWF	LED_Digit
;			MOVF	LED_Digit,w		; check for range
				SUBLW	LED_Table1_end-LED_Table1-1
			BTFSS	STATUS,C
			GOTO	LEDerror		;C=0 if (-)
			MOVF	LED_Digit,w
LEDok1:
			MOVWF	Offset
			CALL	LED1
;			BTFSS	ElapsedTimeL,0
;			IORLW	80h		; Set segment H
;			MOVWF	_LED_Data
			RETURN	

LEDerror:		MOVLW	LED_Table1_end-LED_Table1-1 ;last value from table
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
			RETLW	B'00111111'^0xFF		; 0	00
			RETLW	B'00000110'^0xFF		; 1	01
			RETLW	B'01011011'^0xFF		; 2	02
			RETLW	B'01001111'^0xFF		; 3	03
			RETLW	B'01100110'^0xFF		; 4	04
			RETLW	B'01101101'^0xFF		; 5	05
			RETLW	B'01111101'^0xFF		; 6	06
			RETLW	B'00100111'^0xFF		; 7	07
			RETLW	B'01111111'^0xFF		; 8	08
			RETLW	B'01101111'^0xFF		; 9	09
GetSym_A:		RETLW	B'01110111'^0xFF		; A	0A
			RETLW	B'01111100'^0xFF		; b	0B
GetSym_C:		RETLW	B'00111001'^0xFF		; C	0C
GetSym_d:		RETLW	B'01011110'^0xFF		; d	0D
			RETLW	B'01111001'^0xFF		; e	0E
			RETLW	B'01110001'^0xFF		; f	0F
GetSym_Space:		RETLW	B'00000000'^0xFF		; ' '	10
GetSym_Minus:		RETLW	B'01000000'^0xFF		; '-'	11
			RETLW	B'01100011'^0xFF		; 'o' (upper)	12
			RETLW	B'00111110'^0xFF		; 'U'	13 Out of Range
LED_Table1_end:
_SpaceSign		EQU	10h			; ' '
_MinusSign		EQU	11h			; '-'
_O_Sign			EQU	12h			; 'o'
_U_Sign			EQU	13h			; 'U'

GetSym_L:		RETLW	B'00111000'^0xFF		; L
GetSym_n:		RETLW	B'01010100'^0xFF		; n
GetSym_c:		RETLW	B'01011000'^0xFF		; c
GetSym_P:		RETLW	B'01110011'^0xFF		; 'P'
GetSym_H:		RETLW	B'01110110'^0xFF		; 'H'

;--------------------------------------------------------------------
UpdatePortA:
			MOVWF	RAMportAtemp
			MOVF	RAMportA,w
			MOVWF	PORTA
			MOVF	RAMportAtemp,w
			RETURN
;--------------------------------------------------------------------
UpdatePortB:
			MOVWF	RAMportBtemp
			MOVF	RAMportB,w
			MOVWF	PORTB
			MOVF	RAMportBtemp,w
			RETURN

;--------------------------------------------------------------------
PowerOnInit:
#if PIC16F628
; turn off comparators
			MOVLW	(1<<CM0)|(1<<CM1)|(1<<CM2)
			MOVWF	CMCON
#endif
; Set Bank 0 (00h-7fh)
			BCF	STATUS,RP1
			BCF	STATUS,RP0
; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
			MOVLW	_Init_A1
			MOVWF	PORTA	; TRISA		; Set data direction for PORTA
			MOVLW	_Init_B
			MOVWF	PORTB	; TRISB		; Set data direction for PORTB
			BCF	STATUS,RP0

			CLRF	PORTA		;
			CLRF	PORTB		;
			CLRF	RAMportA
			CLRF	RAMportB
			RETURN

#if 0
;--------------------------------------------------------------------
; out: Z=0 if error
DS1820_Reset:
			CALL	SetDataDirPICtoDS
; 			
			BCF	RAMportA,_DS1820
			CALL	UpdatePortA
			CALL	Delay720mks	; min 480, max 960

			CALL	SetDataDirDStoPIC
; wait 15..60mks [60]
; Presense pulse 60..240mks [150]
			CALL	Delay210mks
; should be low
			BTFSC	PORTA,_DS1820
			GOTO	DS1820_ResetErr
			CALL	Delay180mks

			GOTO	ReturnZero
DS1820_ResetErr:
			GOTO	ReturnOne

;--------------------------------------------------------------------
SetDataDirDStoPIC:
; set data bit for IN (from the DS1820)
			BSF	STATUS,RP0	; select bank 1
			MOVLW	_Init_A1
			MOVWF	PORTA		; TRISA
			BCF	STATUS,RP0	; select bank 0
			RETURN

;--------------------------------------------------------------------
SetDataDirPICtoDS:
; set data bit for OUT (from the PIC)
			BSF	STATUS,RP0	; select bank 1
			MOVLW	_Init_A2
			MOVWF	PORTA		; TRISB
			BCF	STATUS,RP0	; select bank 0
			RETURN
#endif

;--------------------------------------------------------------------
DSBIT			EQU	_DS1820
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
	

;--------------------------------------------------------------------

	;	DS1820 MACROS

DQLOW:	MACRO
	BCF	PORTA,DSBIT	; DQ BIT READY LO
	BSF	STATUS,RP0
	BCF	TRISA,DSBIT	; DQ BIT NOW O/P
	BCF	STATUS,RP0
	ENDM


DQHIZ:	MACRO
	BSF	STATUS,RP0
	BSF	TRISA,DSBIT	; DQ BIT NOW I/P
	BCF	STATUS,RP0
	ENDM


PAUSE:	MACRO	DLYF
	MOVLW	(DLYF / .5) - .1
	MOVWF	TMP0
	CALL	DLY5N
	ENDM


;--------------------------------------------------------------------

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
		MOVF	PORTA,W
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
		BSF	PORTA,DSBIT	; DQ HI IF BIT WAS 1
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
		MOVF	PORTA,W
;		CALL	EnableInterrupts
		ANDLW	1 << DSBIT	; ->0 IF DATA BIT LOW
		ADDLW	.255		; C IF W > 0
		RRF	TMP2,f
		PAUSE	.60
		DECFSZ	TMP1,f
		GOTO	DSRXLP
		MOVF	TMP2,W
		RETURN
;--------------------------------------------------------------------

#if 0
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
#endif

;--------------------------------------------------------------------
;---------------------- Bin to BCD Conversion -----------------------
; Timing: 13 (incl. CALL)
Bin2BCD:
#if 1
		MOVWF	BCD_temp
; Range check
		MOVLW	Bin2BCD_TableEnd-Bin2BCD_Table-1
		SUBWF	BCD_temp,w		; check for range
		BTFSC	STATUS,C

		GOTO	Bin2BCD_Error		;C=0 if (-)
		MOVF	BCD_temp,w
Bin2BCD_Ok1:
		MOVWF	Offset
		GOTO	Bin2BCD_Lookup

Bin2BCD_Error:	MOVLW	Bin2BCD_TableEnd-Bin2BCD_Table-1	; last value from table
		GOTO	Bin2BCD_Ok1

Bin2BCD_Lookup:
		MOVLW	LOW Bin2BCD_Table	;
		ADDWF	Offset,f		; Offset is [00..10h]
		MOVLW	HIGH Bin2BCD_Table
		BTFSC	STATUS,C
		ADDLW	0x01
		MOVWF	PCLATH

		MOVF	Offset,w
#if (Bin2BCD_Table>>8)!=(Bin2BCD_TableEnd>>8)
	Error "Segment Error"
#endif
		MOVWF	PCL			; load computed offset in PCL
#endif

; get the next nearest address 0xNN00
		ORG	(((($>>8)&0xFF)+1)<<8)
;--------------------------------------------------------------------
Bin2BCD_Table:
		RETLW	0x00
		RETLW	0x01
		RETLW	0x02
		RETLW	0x03
		RETLW	0x04
		RETLW	0x05
		RETLW	0x06
		RETLW	0x07
		RETLW	0x08
		RETLW	0x09
		RETLW	0x10
		RETLW	0x11
		RETLW	0x12
		RETLW	0x13
		RETLW	0x14
		RETLW	0x15
		RETLW	0x16
		RETLW	0x17
		RETLW	0x18
		RETLW	0x19
		RETLW	0x20
		RETLW	0x21
		RETLW	0x22
		RETLW	0x23
		RETLW	0x24
		RETLW	0x25
		RETLW	0x26
		RETLW	0x27
		RETLW	0x28
		RETLW	0x29
		RETLW	0x30
		RETLW	0x31
		RETLW	0x32
		RETLW	0x33
		RETLW	0x34
		RETLW	0x35
		RETLW	0x36
		RETLW	0x37
		RETLW	0x38
		RETLW	0x39
		RETLW	0x40
		RETLW	0x41
		RETLW	0x42
		RETLW	0x43
		RETLW	0x44
		RETLW	0x45
		RETLW	0x46
		RETLW	0x47
		RETLW	0x48
		RETLW	0x49
		RETLW	0x50
		RETLW	0x51
		RETLW	0x52
		RETLW	0x53
		RETLW	0x54
		RETLW	0x55
		RETLW	0x56
		RETLW	0x57
		RETLW	0x58
		RETLW	0x59
		RETLW	0x60
		RETLW	0x61
		RETLW	0x62
		RETLW	0x63
		RETLW	0x64
		RETLW	0x65
		RETLW	0x66
		RETLW	0x67
		RETLW	0x68
		RETLW	0x69
		RETLW	0x70
		RETLW	0x71
		RETLW	0x72
		RETLW	0x73
		RETLW	0x74
		RETLW	0x75
		RETLW	0x76
		RETLW	0x77
		RETLW	0x78
		RETLW	0x79
		RETLW	0x80
		RETLW	0x81
		RETLW	0x82
		RETLW	0x83
		RETLW	0x84
		RETLW	0x85
		RETLW	0x86
		RETLW	0x87
		RETLW	0x88
		RETLW	0x89
		RETLW	0x90
		RETLW	0x91
		RETLW	0x92
		RETLW	0x93
		RETLW	0x94
		RETLW	0x95
		RETLW	0x96
		RETLW	0x97
		RETLW	0x98
		RETLW	0x99
Bin2BCD_TableEnd:

;--------------------------------------------------------------------

		END
