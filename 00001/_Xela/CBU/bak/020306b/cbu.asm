; Date: 06-Mar-2002 Rev. A
; <CBU Project>
; Status: initial

; Schematics: n/a

; F=4MHz 
; 1 command=1 mks
#define CLOCK D'4000000'
#define DEBUG	0

; for serial communications
; 0 for HIN202
#define T_TX_INVERTED	0
#define T_RX_INVERTED	0

#define PARITY	0

			TITLE	"Project"
			LIST P=16F873
#include <p16F873.inc>        ; processor specific variable definitions
	__CONFIG _CP_ALL & _XT_OSC & _WDT_OFF & _DEBUG_OFF & _WRT_ENABLE_OFF & _CPD_ON & _LVP_OFF & _BODEN_OFF & _PWRTE_ON

			INCLUDE	"const.asm"
			INCLUDE	"ram.asm"
			INCLUDE	"pins.asm"

			ORG	0x0000

			CLRF    PCLATH		; ensure page bits are cleared
			GOTO	Start		; 0000

			ORG	0x0004
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit
; movlw	.12
; call DTMF_Gen
			CALL	StartupLED_Flash

#if 1
aaa:
	CALL	T_GetChar
	MOVWF	SelectCode

	MOVLW	'0'
	SUBWF	SelectCode,w
	BTFSC	STATUS,Z
	CALL	OH_Off
	
	MOVLW	'1'
	SUBWF	SelectCode,w
	BTFSC	STATUS,Z
	CALL	OH_On

	MOVLW	' '
	SUBWF	SelectCode,w
	BTFSS	STATUS,Z
	GOTO	Sk1
 CALL	RedLEDon
 movlw	.12
 call DTMF_Gen
 CALL	RedLEDoff
Sk1:
	goto	aaa
		call	Test
#endif

;			CALL	CheckTerminalActivity
;			BTFSC	STATUS,Z
;			CALL	TerminalMenu	; data on PC serial port detected

			CALL	RedLEDon
;--------------------------------------------------------------------
; set initial state
;			CALL	SetInitState
;--------------------------------------------------------------------
Begin:
			CLRWDT
			CALL	Branch
			GOTO	Begin

;--------------------------------------------------------------------
Test:
			CALL	RedLEDon
Test1:
			CALL	V60_On
		MOVLW	'1'
		CALL	T_SendChar
			CALL	Delay500ms
;			CALL	V60_Off
		MOVLW	'0'
		CALL	T_SendChar
			CALL	Delay500ms
			GOTO	Test1
;--------------------------------------------------------------------
StartupLED_Flash:
			CALL	RedLEDon
			CALL	Delay500ms
			CALL	RedLEDoff
			CALL	Delay500ms
			CALL	RedLEDon
			CALL	Delay500ms
			CALL	RedLEDoff
			CALL	Delay500ms
			RETURN

;--------------------------------------------------------------------
; in: W=digit code (0x1..0xA)
DTMF_Gen:
			MOVWF	DTMF_Code
			CALL	GetDTMF_Mask
			MOVWF	BitMask
			MOVF	DTMF_Code,w
			CALL	GetScanMask
			MOVWF	ScanMask
; reprogram PORTC to out according to the mask
			XORLW	0xFF
			ANDLW	_Init_C1
; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
			MOVWF	PORTC	; TRISC		; Set data direction for PORTC
			BCF	STATUS,RP0

#if CLOCK!=D'4000000'
	ERROR	"Unsupported Clock Frequency"
#endif
_DTMF_DelayConst	EQU	D'2000'		; for 40ms=2000*20mks
			MOVLW	HIGH	_DTMF_DelayConst
			MOVWF	DelayCounterH
			MOVLW	LOW	_DTMF_DelayConst
			MOVWF	DelayCounterL
DTMF_Gen01:
; transfer level from input to output just like for usual keyscan
			MOVF	PORTC,w
			ANDWF	ScanMask,w
			BTFSS	STATUS,Z
			GOTO	Level0
; Level1
			MOVLW	0xFF
			XORWF	BitMask,w
			IORWF	PORTC,f
			GOTO	CCC1
Level0:
			MOVF	BitMask,w
			ANDWF	PORTC,f
			GOTO	CCC1
CCC1:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1

			DECF	DelayCounterL,f
			MOVLW	0xFF
			SUBWF	DelayCounterL,w
			BTFSS	STATUS,Z
			GOTO	DTMF_Gen02
			DECF	DelayCounterH,f
			MOVLW	0xFF
			SUBWF	DelayCounterH,w
			BTFSS	STATUS,Z
			GOTO	DTMF_Gen01
			GOTO	DTMF_Gen03
DTMF_Gen02:
			NOP
			GOTO	$+1
			GOTO	DTMF_Gen01
DTMF_Gen03:

; reprogram PORTC to original state
; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
			MOVLW	_Init_C1
			MOVWF	PORTC	; TRISC		; Set data direction for PORTC
			BCF	STATUS,RP0

;		CALL	Delay50ms

			RETURN

;--------------------------------------------------------------------
GetDTMF_Mask:
			MOVWF	temp
			MOVF	temp,f
			BTFSC	STATUS,Z
			GOTO	BranchError
			MOVLW	D'12'+1	;number of digits in DTMF
			SUBWF	temp,w			;W:=temp-nn
			BTFSC	STATUS,C
			GOTO	BranchError		;C=0 if (-)
			MOVF	temp,w
			MOVWF	Offset

	 		MOVLW	LOW DTMF_MaskTable1	;
			ADDWF	Offset,f		; Offset is [00..10h]
			MOVLW	HIGH DTMF_MaskTable1
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	Offset,w		
			MOVWF	PCL			; load computed offset in PCL
DTMF_MaskTable1:
			RETLW	0x00		; not used
			RETLW	0x01^0xFF
			RETLW	0x01^0xFF
			RETLW	0x01^0xFF
			RETLW	0x02^0xFF
			RETLW	0x02^0xFF
			RETLW	0x02^0xFF
			RETLW	0x04^0xFF
			RETLW	0x04^0xFF
			RETLW	0x04^0xFF
			RETLW	0x08^0xFF
			RETLW	0x08^0xFF
			RETLW	0x08^0xFF

;--------------------------------------------------------------------
GetScanMask:
			MOVWF	temp
			MOVF	temp,f
			BTFSC	STATUS,Z
			GOTO	BranchError
			MOVLW	D'12'+1	;number of digits in DTMF
			SUBWF	temp,w			;W:=temp-nn
			BTFSC	STATUS,C
			GOTO	BranchError		;C=0 if (-)
			MOVF	temp,w
			MOVWF	Offset

	 		MOVLW	LOW DTMF_ScanTable1	;
			ADDWF	Offset,f		; Offset is [00..10h]
			MOVLW	HIGH DTMF_ScanTable1
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	Offset,w		
			MOVWF	PCL			; load computed offset in PCL
DTMF_ScanTable1:
			RETLW	0x00		; not used
			RETLW	(1<<_C1)
			RETLW	(1<<_C2)
			RETLW	(1<<_C3)
			RETLW	(1<<_C1)
			RETLW	(1<<_C2)
			RETLW	(1<<_C3)
			RETLW	(1<<_C1)
			RETLW	(1<<_C2)
			RETLW	(1<<_C3)
			RETLW	(1<<_C2)
			RETLW	(1<<_C1)
			RETLW	(1<<_C3)

;-------------- Branch - go to specified state ---------------------
Branch:
			MOVLW	_MaxNumberOfStates+1	;number of states
			SUBWF	State,w			;W:=State-nn
			BTFSC	STATUS,C
			GOTO	BranchError		;C=0 if (-)
			MOVF	State,w
			MOVWF	Offset

	 		MOVLW	LOW Branch_Table1	;
			ADDWF	Offset,f		; Offset is [00..10h]
			MOVLW	HIGH Branch_Table1
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	Offset,w		
			MOVWF	PCL			; load computed offset in PCL
BranchError:
			MOVLW	0xE1		; 'E1' error code
			GOTO	CriticalError
Branch_Table1:

_Effect01		EQU	D'0'
			GOTO	Effect01_State
_Effect02		EQU	D'1'
			GOTO	Effect02_State
_Effect03		EQU	D'2'
			GOTO	Effect03_State
_ErrorState		EQU	D'3'
			GOTO	ErrorState
_MaxNumberOfStates	EQU	.4

; Set the state specified in W register
SetState:
			MOVWF	State
			RETURN
;--------------------------------------------------------------------
Effect01_State:
Effect02_State:
Effect03_State:
			RETURN
ErrorState:
			GOTO	CriticalError

;--------------------------------------------------------------------
CheckT_RX_Status:
; Zero flag is SET when data is NOT ready
; software implementation
; checks presense of START pulse in this case
			MOVWF	temp
			SWAPF	temp,f
			MOVLW	0x01
#if T_RX_INVERTED
			BTFSS	PORTB,_TRX
#else
			BTFSC	PORTB,_TRX
#endif
			MOVLW	0x00
			IORLW	0x00		; check for zero
			SWAPF	temp,w		; no flags affected
			RETURN

;--------------------------------------------------------------------
; Controller to PC terminal communications
; get character from serial port
; _TRX pin on PORTB
T_GetChar:
; software implemented communication routines
; Wait for start pulse
; check RX line
T_SW_GetCharW_:
			CLRWDT
#if T_RX_INVERTED
			BTFSS	PORTB,_TRX
#else
			BTFSC	PORTB,_TRX
#endif
			GOTO	T_SW_GetCharW_
T_GetChar_:
#if PARITY
			BSF	Flag,_Parity
#endif
			CLRF	RX_TempChar
			CALL	RS232_DelayH
; check RX line
#if T_RX_INVERTED
			BTFSS	PORTB,_TRX
#else
			BTFSC	PORTB,_TRX
#endif
			GOTO	T_RX_Error_
			CALL	RS232_Delay2R
; Get 8 bits
; 0
#if T_RX_INVERTED
			BTFSS	PORTB,_TRX
#else
			BTFSC	PORTB,_TRX
#endif
			BSF	RX_TempChar,0
			CALL	RS232_Delay2R
; 1
#if T_RX_INVERTED
			BTFSS	PORTB,_TRX
#else
			BTFSC	PORTB,_TRX
#endif
			BSF	RX_TempChar,1
			CALL	RS232_Delay2R
; 2
#if T_RX_INVERTED
			BTFSS	PORTB,_TRX
#else
			BTFSC	PORTB,_TRX
#endif
			BSF	RX_TempChar,2
			CALL	RS232_Delay2R
; 3
#if T_RX_INVERTED
			BTFSS	PORTB,_TRX
#else
			BTFSC	PORTB,_TRX
#endif
			BSF	RX_TempChar,3
			CALL	RS232_Delay2R
; 4
#if T_RX_INVERTED
			BTFSS	PORTB,_TRX
#else
			BTFSC	PORTB,_TRX
#endif
			BSF	RX_TempChar,4
			CALL	RS232_Delay2R
; 5
#if T_RX_INVERTED
			BTFSS	PORTB,_TRX
#else
			BTFSC	PORTB,_TRX
#endif
			BSF	RX_TempChar,5
			CALL	RS232_Delay2R
; 6
#if T_RX_INVERTED
			BTFSS	PORTB,_TRX
#else
			BTFSC	PORTB,_TRX
#endif
			BSF	RX_TempChar,6
			CALL	RS232_Delay2R
; 7
#if T_RX_INVERTED
			BTFSS	PORTB,_TRX
#else
			BTFSC	PORTB,_TRX
#endif
			BSF	RX_TempChar,7
			CALL	RS232_Delay2R

#if PARITY
#if T_RX_INVERTED
			BTFSS	PORTB,_TRX
#else
			BTFSC	PORTB,_TRX
#endif
			BCF	Flag,_Parity
			CALL	RS232_Delay2R
#endif
; Check Stop bit - should be always 1
#if T_RX_INVERTED
			BTFSC	PORTB,_TRX
#else
			BTFSS	PORTB,_TRX
#endif
			GOTO	T_RX_Error_

#if PARITY
; calculate parity bit
			MOVF	RX_TempChar,w
			MOVWF	temp
			SWAPF	temp,w
			XORWF	temp,f

			MOVF	temp,w
			RRF	temp,f
			RRF	temp,f
			XORWF	temp,f

			MOVF	temp,w
			RRF	temp,f
			XORWF	temp,f

; check parity validity
			MOVF	temp,w
			XORWF	Flag,w
			ANDLW	0x01
			BTFSS	STATUS,Z
			GOTO	T_RX_Error_
; do nothing
#endif
T_RX_Error_:
			MOVF	RX_TempChar,w
			RETURN

;--------------------------------------------------------------------
; Controller to PC terminal communications
; _TTX pin on PORTB
;--------------------------------------------------------------------
; send char to serial port
T_SendChar:
; software implemented serial communications

			MOVWF	TempChar	; remember value
; assume that TX is 1 initially

#if PARITY
; Calculate parity bit (if needed)
			BCF	Flag,_Parity
			MOVWF	temp
			SWAPF	temp,w
			XORWF	temp,f

			MOVF	temp,w
			RRF	temp,f
			RRF	temp,f
			XORWF	temp,f

			MOVF	temp,w
			RRF	temp,f
			XORWF	temp,f
			BTFSS	temp,0
			BSF	Flag,_Parity	; set parity bit
#endif
; Send 'Start' bit
			ANDLW	0x00
			CALL	T_TX_Out_

			MOVLW	0x01
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x02
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x04
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x08
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x10
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x20
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x40
			ANDWF	TempChar,w
			CALL	T_TX_Out_
			MOVLW	0x80
			ANDWF	TempChar,w
			CALL	T_TX_Out_

#if PARITY
; send PARITY bit
			MOVLW	(1<<_Parity)	; just test bit
			ANDWF	Flag,w
			CALL	T_TX_Out_
#endif
; Send 'Stop' bit
			MOVLW	0x01
			BCF	STATUS,Z
			CALL	T_TX_Out_
; set TX back to 1
			MOVF	TempChar,w
			RETURN

;--------------------------------------------------------------------
T_TX_Out_:
#if T_TX_INVERTED
			BTFSC	STATUS,Z		; *
#else
			BTFSS	STATUS,Z		; *
#endif
			GOTO	T_TX_OUT01_
			NOP
			BCF	RAMportB,_TTX
			MOVF	RAMportB,w
			MOVWF	PORTB
			GOTO	RS232_Delay2T
T_TX_OUT01_:		
			BSF	RAMportB,_TTX
			MOVF	RAMportB,w
			MOVWF	PORTB
			GOTO	RS232_Delay2T

;--------------------------------------------------------------------
RS232_Delay2R:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	RS232_Delay2T
;--------------------------------------------------------------------
RS232_Delay2T:
; delay for one period of required frequency
#if CLOCK==D'4000000'
; OK
#else
	Error "Different Clock Speed"
#endif
;#if !DEBUG
; period == 104 commands ; half of it is here
			MOVLW	.8
			MOVWF	temp
RS232_Delay2T_01:
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			CLRWDT		; 1
			DECFSZ	temp,f	; 3
			GOTO	RS232_Delay2T_01	;
			NOP		;

			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
;#endif
			RETURN
;--------------------------------------------------------------------
; 49 clk = 52-3
RS232_DelayH:
; delay half of period of required frequency
#if CLOCK==D'4000000'
; OK
#else
	Error "Different Clock Speed"
#endif
;#if !DEBUG
; period == 104 commands ; half of it is here
			MOVLW	.4
			MOVWF	temp
RS232_DelayH_01:
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			CLRWDT		; 1
			DECFSZ	temp,f	; 3
			GOTO	RS232_DelayH_01	;
			NOP		;

			GOTO	$+1
			NOP
;#endif
			RETURN

;------------------ Initialization on power-on ----------------------
PowerOnInit:
; disable interrupts
			CLRF	INTCON
			CLRF	PORTA
; turn off comparators
;			MOVLW	(1<<CM0)|(1<<CM1)|(1<<CM2)
;			MOVWF	CMCON

; Set Bank 0 (00h-7fh)
			BCF	STATUS,RP1
			BCF	STATUS,RP0

; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
			MOVLW	_Init_A
			MOVWF	PORTA	; TRISA		; Set data direction for PORTA
			MOVLW	_Init_B
			MOVWF	PORTB	; TRISB		; Set data direction for PORTB
			MOVLW	_Init_C1
			MOVWF	PORTC	; TRISC		; Set data direction for PORTC
			BCF	STATUS,RP0

#if T_TX_INVERTED
			MOVLW	0x00	; (1<<_TX1)	;^
#else
			MOVLW	1<<_TTX
#endif
			MOVWF	RAMportB
			MOVWF	PORTB

; initialize variables
			RETURN

;--------------------------------------------------------------------
EE_Write:
			BCF	STATUS,RP0
			MOVF	EE_Address,w
			BSF	STATUS,RP0
			MOVWF	EEADR
			BCF	STATUS,RP0
			MOVF	EE_Data,w
			BSF	STATUS,RP0
			MOVWF	EEDATA
			BCF	STATUS,RP0
; write procedure
			BSF	STATUS,RP0
			BSF	EECON1,WREN
;			BCF	INTCON,GIE
			MOVLW	0x55
			MOVWF	EECON2
			MOVLW	0xAA
			MOVWF	EECON2
			BSF	EECON1,WR
			BCF	STATUS,RP0	; set bank 0

;			BSF	INTCON,GIE
; wait for WRITE to complete
EE_WriteW:
			CLRWDT
			BTFSS	PIR1,EEIF
			GOTO	EE_WriteW
; clear flag
			BCF	PIR1,EEIF
			RETURN

;--------------------------------------------------------------------
EE_Read:
			BCF	STATUS,RP0
			MOVF	EE_Address,w
			BSF	STATUS,RP0
			MOVWF	EEADR
			BCF	STATUS,RP0
			BSF	STATUS,RP0
			BSF	EECON1,RD
			NOP
			MOVF	EEDATA,w
			BCF	STATUS,RP0
			MOVWF	EE_Data
			RETURN

;--------------------------------------------------------------------
CriticalError:
			GOTO	CriticalError

;--------------------------------------------------------------------
_Delay50ms		EQU	D'1000'	; in 50-mks intervals
Delay50ms:
			MOVLW	HIGH	_Delay50ms
			MOVWF	DelayCounterH
			MOVLW	LOW	_Delay50ms
			MOVWF	DelayCounterL
			GOTO	Delay500ms01

;--------------------------------------------------------------------
_Delay500ms		EQU	D'10000'	; in 50-mks intervals
Delay500ms:
			MOVLW	HIGH	_Delay500ms
			MOVWF	DelayCounterH
			MOVLW	LOW	_Delay500ms
			MOVWF	DelayCounterL
Delay500ms01:
			CALL	Delay37mks
			DECF	DelayCounterL,f
			MOVLW	0xFF
			SUBWF	DelayCounterL,w
			BTFSS	STATUS,Z
			GOTO	Delay500ms02
			DECF	DelayCounterH,f
			MOVLW	0xFF
			SUBWF	DelayCounterH,w
			BTFSS	STATUS,Z
			GOTO	Delay500ms03
			GOTO	Delay500msRet
Delay500ms02:
			GOTO	$+1
			GOTO	$+1
			NOP
Delay500ms03:
			GOTO	Delay500ms01
Delay500msRet:
			RETURN

;--------------------------------------------------------------------
; 50 cycles (including CALL)
Delay50mks:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1

			GOTO	$+1
			NOP
Delay37mks:
			CLRWDT
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1

			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1

			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1

			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			RETURN

;--------------------------------------------------------------------
V60_On:
			BSF	RAMportB,_V60_On
			GOTO	UpdatePortB
;--------------------------------------------------------------------
V60_Off:
			BCF	RAMportB,_V60_On
			GOTO	UpdatePortB

;--------------------------------------------------------------------
OH_On:			BSF	RAMportA,_OH_Out
			GOTO	UpdatePortA

;--------------------------------------------------------------------
OH_Off:			BCF	RAMportA,_OH_Out
			GOTO	UpdatePortA

;--------------------------------------------------------------------
RedLEDon:
			BSF	RAMportB,_RedLED
			GOTO	UpdatePortB

;--------------------------------------------------------------------
RedLEDoff:
			BCF	RAMportB,_RedLED
			GOTO	UpdatePortB

;--------------------------------------------------------------------
;------- Update PortA based on memory mirror cell ------------
UpdatePortA:
			MOVWF	RAMportAtemp
			MOVF	RAMportA,w
			MOVWF	PORTA
			MOVF	RAMportAtemp,w
			RETURN

;--------------------------------------------------------------------
;------- Update PortB based on memory mirror cell ------------
UpdatePortB:
			MOVWF	RAMportBtemp
			MOVF	RAMportB,w
			MOVWF	PORTB
			MOVF	RAMportBtemp,w
			RETURN
;--------------------------------------------------------------------


			END

