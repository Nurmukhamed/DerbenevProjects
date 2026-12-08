; Date: 2003-0116
;------- Project 'ClimaAnlage' -------
; Status: initial

#define CLOCK	D'8000000'
#define DEBUG	0


			TITLE	"PROJECT"
			LIST P=16F870
#include <p16F870.inc>        ; processor specific variable definitions
		__CONFIG _CP_ALL & _XT_OSC & _WDT_OFF & _DEBUG_OFF & _WRT_ENABLE_OFF & _CPD_OFF & _LVP_OFF & _BODEN_OFF & _PWRTE_ON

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
			CALL	Init
			CALL	DisableOut
;--------------------------------------------------------------------
MainCycle:
			BCF 	Flag,_IntComplete	; reset flag
			CALL	EnableInterrupts
MainCycle01:
			CLRWDT
			CALL	RefreshScreen
; re-enable interrupt handling
			BTFSS 	Flag,_IntComplete
			GOTO	MainCycle01
			CALL	ProcessIR
			GOTO	MainCycle

;--------------------------------------------------------------------
ProcessIR:
			MOVLW	_Power
			SUBWF	IR_Data,w
			BTFSS	STATUS,Z
			GOTO	ProcessIR_01
 
			MOVLW	1<<_PowerOn
			XORWF	Flag,f
			BTFSS	Flag,_PowerOn
			CALL	DisableOut
			BTFSC	Flag,_PowerOn
			CALL	EnableOut
ProcessIR_01:
			RETURN
;--------------------------------------------------------------------
Init:
			BCF	Flag,_IntComplete
			BCF	Flag,_PowerOn
			RETURN

;--------------------------------------------------------------------
EnableOut:
			BSF	RAMportB,_Out
			GOTO	UpdatePortB

;--------------------------------------------------------------------
DisableOut:
			BCF	RAMportB,_Out
			GOTO	UpdatePortB

;--------------------------------------------------------------------
CriticalError:
			MOVWF	ErrorCode
			MOVLW	0x0E
			CALL	LED_DisplayDigit
			MOVWF	Digit3
			MOVLW	_SpaceSign
			CALL	LED_DisplayDigit
			MOVWF	Digit2
; Display ErrorCode as hex
			SWAPF	ErrorCode,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit1
			MOVF	ErrorCode,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit0
CriticalError1:
			CLRWDT
			CALL	RefreshScreen
			GOTO	CriticalError1

;--------------------------------------------------------------------
RefreshScreen:
			INCF	RefreshCounter,f
			MOVLW	D'6'	; number of digits
			SUBWF	RefreshCounter,w
			BTFSC	STATUS,Z
			CLRF	RefreshCounter

			MOVF	RefreshCounter,w
			MOVWF	Offset
			SUBLW	D'3'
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
			GOTO	Refresh0
			GOTO	Refresh1
			GOTO	Refresh2
			GOTO	Refresh3
Refresh0:
			CALL	SelectNone
			MOVF	Digit0,w
			MOVWF	PORTC
			CALL	Select0
			RETURN
Refresh1:
			CALL	SelectNone
			MOVF	Digit1,w
			MOVWF	PORTC
			CALL	Select1
			RETURN
Refresh2:
			CALL	SelectNone
			MOVF	Digit2,w
			MOVWF	PORTC
			CALL	Select2
			RETURN
Refresh3:
			CALL	SelectNone
			MOVF	Digit3,w
			MOVWF	PORTC
			CALL	Select3
			RETURN

SelectNone:
			MOVLW	(1<<_NotSelect0)|(1<<_NotSelect1)|(1<<_NotSelect2)|(1<<_NotSelect3)|(1<<_NotSelect4)|(1<<_NotSelect5)
			IORWF	RAMportB,f
			GOTO	UpdatePortB
Select0:
			MOVLW	(1<<_NotSelect1)|(1<<_NotSelect2)|(1<<_NotSelect3)|(1<<_NotSelect4)|(1<<_NotSelect5)
			IORWF	RAMportB,f
			BCF	RAMportB,_NotSelect0
			GOTO	UpdatePortB
Select1:
			MOVLW	(1<<_NotSelect0)|(1<<_NotSelect2)|(1<<_NotSelect3)|(1<<_NotSelect4)|(1<<_NotSelect5)
			IORWF	RAMportB,f
			BCF	RAMportB,_NotSelect1
			GOTO	UpdatePortB
Select2:
			MOVLW	(1<<_NotSelect0)|(1<<_NotSelect1)|(1<<_NotSelect3)|(1<<_NotSelect4)|(1<<_NotSelect5)
			IORWF	RAMportB,f
			BCF	RAMportB,_NotSelect2
			GOTO	UpdatePortB
Select3:
			MOVLW	(1<<_NotSelect0)|(1<<_NotSelect1)|(1<<_NotSelect2)|(1<<_NotSelect4)|(1<<_NotSelect5)
			IORWF	RAMportB,f
			BCF	RAMportB,_NotSelect3
			GOTO	UpdatePortB
Select4:
			MOVLW	(1<<_NotSelect0)|(1<<_NotSelect1)|(1<<_NotSelect2)|(1<<_NotSelect3)|(1<<_NotSelect5)
			IORWF	RAMportB,f
			BCF	RAMportB,_NotSelect4
			GOTO	UpdatePortB
Select5:
			MOVLW	(1<<_NotSelect0)|(1<<_NotSelect1)|(1<<_NotSelect2)|(1<<_NotSelect3)|(1<<_NotSelect4)
			IORWF	RAMportB,f
			BCF	RAMportB,_NotSelect5
			GOTO	UpdatePortB

;--------------------------------------------------------------------
IntHandle:
; Disable Interrupts
			BCF	INTCON,GIE	; Disable all interrupts

; Keep WREG and STATUS register
			MOVWF	KeepW
			MOVF	STATUS,w
			MOVWF	KeepSTATUS
; turn off the LED
			MOVLW	(1<<_NotSelect0)|(1<<_NotSelect1)|(1<<_NotSelect2)|(1<<_NotSelect3)|(1<<_NotSelect4)|(1<<_NotSelect5)
			IORWF	RAMportB,f
			MOVF	RAMportB,w
			MOVWF	PORTB

			CALL	GetByteFromMaster
			BTFSC	STATUS,Z
			MOVLW	0xFF		; timeout
			MOVWF	IR_Data

; set interrupt complete flag
			BSF 	Flag,_IntComplete
; clear all interrupt flags
			CLRF	INTCON
; restore registers
			MOVF	KeepSTATUS,w
			MOVWF	STATUS
			SWAPF	KeepW,f		; restore WREG
			SWAPF	KeepW,w
			RETFIE

;--------------------------------------------------------------------
EnableInterrupts:
; preload TMR0
			MOVLW	0xFF
			MOVWF	TMR0
; enable TMR0 interrupt overflow
			MOVLW	(1<<GIE)|(1<<T0IE)
			MOVWF	INTCON
			RETURN

;--------------------------------------------------------------------
; Get current byte from the serial port
; Z=1 if timeout
_Timeout		EQU	0x3020	; 50ms ? (appx) timeout
_TimeoutG		EQU	0x00	; 0
;--------------------------------------------------------------------
GetByteFromMaster:
; Set timeout value
			MOVLW	_TimeoutG
			MOVWF	TimeoutG
			MOVLW	HIGH	_Timeout
			MOVWF	TimeoutH
			MOVLW	LOW	_Timeout
			MOVWF	TimeoutL
GetByteFromME01:
			CLRWDT
			CALL	CheckRX_Status
			BTFSC	STATUS,Z
			GOTO	GetByteFromME02	; still no data from the master
			GOTO	GetByteFromME03
GetByteFromME02:
; Check timeout
			DECF	TimeoutL,f
			MOVLW	0xFF
			SUBWF	TimeoutL,w
			BTFSS	STATUS,Z
			GOTO	GetByteFromME01	; continue waiting
			DECF	TimeoutH,f
			MOVLW	0xFF
			SUBWF	TimeoutH,w
			BTFSS	STATUS,Z
			GOTO	GetByteFromME01	; continue waiting
			DECF	TimeoutG,f
			MOVLW	0xFF
			SUBWF	TimeoutG,w
			BTFSS	STATUS,Z
			GOTO	GetByteFromME01	; continue waiting
; timeout expired
			MOVLW	0x00
			BSF	STATUS,Z
			GOTO	GetByteFromMEFin
GetByteFromME03:
; get serial data
			GOTO	GetChar
GetChar_Ret:
			BCF	STATUS,Z
;			GOTO	GetByteFromMEFin
GetByteFromMEFin:
			RETURN

;--------------------------------------------------------------------
; get character from serial port (IR processed data)
; _IR pin on PORTA
GetChar:
; software implemented communication routines
; check RX line
			CALL	RS232_Delay
			CLRF	RX_TempChar
; check RX line
; should be START pulse
			BTFSC	PORTA,_IR
			GOTO	RX_Error_
			CALL	RS232_Delay2R
; Get 8 bits
; 0
			BTFSC	PORTA,_IR
			BSF	RX_TempChar,0
			CALL	RS232_Delay2R
; 1
			BTFSC	PORTA,_IR
			BSF	RX_TempChar,1
			CALL	RS232_Delay2R
; 2
			BTFSC	PORTA,_IR
			BSF	RX_TempChar,2
			CALL	RS232_Delay2R
; 3
			BTFSC	PORTA,_IR
			BSF	RX_TempChar,3
			CALL	RS232_Delay2R
; 4
			BTFSC	PORTA,_IR
			BSF	RX_TempChar,4
			CALL	RS232_Delay2R
; 5
			BTFSC	PORTA,_IR
			BSF	RX_TempChar,5
			CALL	RS232_Delay2R
; 6
			BTFSC	PORTA,_IR
			BSF	RX_TempChar,6
			CALL	RS232_Delay2R
; 7
			BTFSC	PORTA,_IR
			BSF	RX_TempChar,7
			CALL	RS232_Delay2R

#if 1
; Check Stop bit - should be always 1
			BTFSS	PORTA,_IR
			GOTO	RX_Error_
; do nothing
#endif
			MOVF	RX_TempChar,w
			GOTO	GetChar_Ret	; RETURN
RX_Error_:
			MOVLW	0x00
			GOTO	GetChar_Ret	; RETURN

;--------------------------------------------------------------------
CheckRX_Status:
; Zero flag is SET when data is NOT ready
; software implementation
; checks presense of START pulse in this case
			MOVWF	temp
			SWAPF	temp,f
			MOVLW	0x01
			BTFSC	PORTA,_IR
			MOVLW	0x00
			IORLW	0x00		; check for zero
			SWAPF	temp,w		; no flags affected
			RETURN

#if CLOCK==D'8000000'
; OK
#else
	Error "Different Clock Speed"
#endif
RS232_Delay:	; 114 commands here (incl. CALL)
;#if !DEBUG
; half period == 104 commands
			MOVLW	.10-1
			MOVWF	temp
RS232_Delay01:
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			NOP		; 1
			DECFSZ	temp,f	; 3
			GOTO	RS232_Delay01	;
			NOP		;

			GOTO	$+1
;#endif
			RETURN

;--------------------------------------------------------------------
RS232_Delay2R:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
;--------------------------------------------------------------------
RS232_Delay2:
; delay full period of required frequency
; for 9.216MHz resonator and 9600 bits/sec
; 1 command=.434027778 mks
; Period T=1000000/9600=104.166mks or 240 commands
#if CLOCK==D'8000000'
; OK
#else
	Error "Different Clock Speed"
#endif
;#if !DEBUG
; period == 208 commands ; 230-32 here (including CALL)
			MOVLW	.22-3
			MOVWF	temp
RS232_Delay2_01:
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			NOP		; 1
			DECFSZ	temp,f	; 3
			GOTO	RS232_Delay2_01	;
			NOP		;

;-2			GOTO	$+1
			GOTO	$+1
;#endif
			RETURN

;--------------------------------------------------------------------
LED_DisplayDigit:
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
UpdatePortC:
			MOVWF	RAMportCtemp
			MOVF	RAMportC,w
			MOVWF	PORTC
			MOVF	RAMportCtemp,w
			RETURN

;--------------------------------------------------------------------
PowerOnInit:
; Set Bank 0 (00h-7fh)
			BCF	STATUS,RP1
			BCF	STATUS,RP0
; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
; set operating mode for PORTA - digital operations
			MOVLW	(1<<PCFG2)|(1<<PCFG1)
			MOVWF	ADCON1
			MOVLW	_Init_A
			MOVWF	PORTA	; TRISA		; Set data direction for PORTA
			MOVLW	_Init_B
			MOVWF	PORTB	; TRISB		; Set data direction for PORTB
			MOVLW	_Init_C
			MOVWF	PORTC	; TRISC		; Set data direction for PORTC
			BCF	STATUS,RP0

			CLRWDT
			BSF	STATUS,RP0
; set TMR0 clock source to RA4/T0CKI, high-to-low transition
			MOVLW	(1<<NOT_RBPU)|(1<<PSA)|(1<<PS2)|(1<<PS1)|(1<<PS0)|(1<<T0CS)|(1<<T0SE)
			MOVWF	OPTION_REG
			BCF	STATUS,RP0

			CLRF	RAMportA
			CLRF	RAMportB
			CLRF	RAMportC
; initialize variables
			CLRF	RefreshCounter
			RETURN

;--------------------------------------------------------------------
			END

