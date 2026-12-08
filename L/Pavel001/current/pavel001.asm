; Date: 14-Oct-2002 Rev. A
; <Pavel001 Project>

; Status: initial

; Schematics: N/A

#define DEBUG 0

; F=9.216MHz 
; 1 command=.434027778 mks
#define CLOCK D'9216000'

; PIC16F628 (test version) of PIC16F870 (final version)
#define PIC16F628	1

; settings only for PC terminal
#define PARITY	0

; 0 is for ADM202JN
#define T_TX_INVERTED	0
#define T_RX_INVERTED	0

			TITLE	"Project"
#if PIC16F628
			LIST P=16F628
#include <p16F628.inc>        ; processor specific variable definitions
	__CONFIG _CP_ALL & _WDT_OFF & _BODEN_OFF & _PWRTE_ON & _HS_OSC & _MCLRE_ON & _LVP_OFF
#else
			LIST P=16F870
#include <p16f870.inc>        ; processor specific variable definitions
	__CONFIG _CP_OFF & _XT_OSC & _WDT_OFF & _DEBUG_OFF & _WRT_ENABLE_OFF & _CPD_OFF & _LVP_OFF & _BODEN_OFF & _PWRTE_ON
#endif

			INCLUDE	"const.asm"
			INCLUDE	"ram.asm"
			INCLUDE	"pins.asm"

			ORG	0x0000
Boot:
			CLRF    PCLATH		; ensure page bits are cleared
			GOTO	Start		; 0000

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit
			CALL	Init

;	MOVLW	'0'
;	CALL	ConvertCharToHex
;	GOTO	$

;			CALL	RedLEDon
;			CALL	DelayLED
;			CALL	RedLEDoff

; Main Cycle
MainProcess:
			MOVLW	RX_Buffer
			MOVWF	FSR
MainProcess1:
			CALL	T_GetChar
			CALL	T_SendChar
			MOVWF	temp
			MOVWF	INDF
			INCF	FSR,f
			MOVLW	RX_Buffer+_RX_BufferLength
			SUBWF	FSR,w
			BTFSC	STATUS,Z
			GOTO	OverflowError
; check for CR
			MOVLW	CR
			SUBWF	temp,w
			BTFSC	STATUS,Z
			GOTO	ParseCommand
			
			GOTO	MainProcess1
;--------------------------------------------------------------------
ParseCommand:
			MOVLW	RX_Buffer
			MOVWF	FSR
			MOVF	INDF,w
			MOVWF	temp
			MOVLW	'A'
			SUBWF	temp,w
			BTFSC	STATUS,Z
			GOTO	ParseCommand_A
			GOTO	MainProcess
ParseCommand_A:
			INCF	FSR,f
			MOVLW	'T'
			SUBWF	INDF,w
			BTFSS	STATUS,Z
			GOTO	ParseError
			INCF	FSR,f
			MOVLW	CR
			SUBWF	INDF,w
			BTFSC	STATUS,Z
			GOTO	Ok
; AT
			MOVLW	'V'
			SUBWF	INDF,w
			BTFSC	STATUS,Z
			GOTO	Send_V
			MOVLW	'R'
			SUBWF	INDF,w
			BTFSC	STATUS,Z
			GOTO	Send_R
			MOVLW	'W'
			SUBWF	INDF,w
			BTFSC	STATUS,Z
			GOTO	Get_W
			GOTO	ParseError


;--------------------------------------------------------------------
Send_R:
			CALL	SendCR_LF
;;			MOVF	PORTB,w
	MOVLW	0x23
			CALL	DisplayHexValue
			CALL	SendCR_LF
			GOTO	Ok
;--------------------------------------------------------------------
Send_V:
			CALL	SendCR_LF
			MOVF	RAMportC,w
			CALL	DisplayHexValue
			CALL	SendCR_LF
			GOTO	Ok
;--------------------------------------------------------------------
Get_W:
; get hex value
			CLRF	Number
; process first digit
			INCF	FSR,f
			MOVLW	CR
			SUBWF	INDF,w
			BTFSC	STATUS,Z
			GOTO	GetHex01
			MOVF	INDF,w
			CALL	ConvertCharToHex
			BTFSC	STATUS,Z
			GOTO	GetHexErr

			ADDWF	Number,f
; process second digit
			INCF	FSR,f
			MOVLW	CR
			SUBWF	INDF,w
			BTFSC	STATUS,Z
			GOTO	GetHex01
			MOVF	INDF,w
			CALL	ConvertCharToHex
			BTFSC	STATUS,Z
			GOTO	GetHexErr

			MOVWF	temp
; Number*16
			SWAPF	Number,f
			MOVLW	0xF0
			ANDWF	Number,f

			MOVF	temp,w
			ADDWF	Number,f
GetHex01:
			MOVF	Number,w
			MOVWF	RAMportC
			CALL	SendCR_LF
			GOTO	Ok
GetHexErr:
			GOTO	SendError

;--------------------------------------------------------------------
; in: W=char (should be '0'..'9' or 'A'..'F')
; out: digit (hex) 00..0F
; out: zero flag is set if error (incorrect input)
ConvertCharToHex:
			MOVWF	temp

			MOVLW	'0'
			SUBWF	temp,w
			BTFSS	STATUS,C
			GOTO	ConvertCharToHexErr

			MOVLW	'9'+1
			SUBWF	temp,w
			BTFSC	STATUS,C
			GOTO	ConvertCharToHex01
; char is in range '0'..'9'
			MOVLW	'0'
			SUBWF	temp,w
			GOTO	ConvertCharToHexOk
ConvertCharToHex01:
			MOVLW	'A'
			SUBWF	temp,w
			BTFSS	STATUS,C
			GOTO	ConvertCharToHexErr

			MOVLW	'F'+1
			SUBWF	temp,w
			BTFSC	STATUS,C
			GOTO	ConvertCharToHex01
; char is in range 'A'..'F'
			MOVLW	'A'
			SUBWF	temp,w
			ADDLW	0x0A
			GOTO	ConvertCharToHexOk

; Result is OK
ConvertCharToHexOk:
			BCF	STATUS,Z
			RETURN
ConvertCharToHexErr:
			GOTO	ReturnZero

;--------------------------------------------------------------------
OverflowError:
ParseError:
			CALL	SendError
			GOTO	MainProcess
;--------------------------------------------------------------------
Ok:
			CALL	SendOk
			GOTO	MainProcess
;--------------------------------------------------------------------
SendOk:
			MOVLW	'O'
			CALL	T_SendChar
			MOVLW	'K'
			CALL	T_SendChar
			GOTO	SendCR_LF

;--------------------------------------------------------------------
SendError:
			MOVLW	'E'
			CALL	T_SendChar
			MOVLW	'R'
			CALL	T_SendChar
			MOVLW	'R'
			CALL	T_SendChar
			MOVLW	'O'
			CALL	T_SendChar
			MOVLW	'R'
			CALL	T_SendChar
			GOTO	SendCR_LF

;--------------------------------------------------------------------
SendCR_LF:
			MOVLW	CR
			CALL	T_SendChar
			MOVLW	LF
			GOTO	T_SendChar

;--------------------------------------------------------------------
ReturnZero:
			ANDLW	0x00	; set zero flag
			RETURN
			
;--------------------------------------------------------------------
ReturnOne:
			MOVLW	0x01
UpdateZeroFlag:
			IORLW	0x00
			RETURN

;--------------------------------------------------------------------
#if CLOCK==D'9216000'
; OK
#else
	Error "Different Clock Speed"
#endif
RS232_Delay:	; 114 commands here (incl. CALL)
;#if !DEBUG
; half period == 120 commands
			MOVLW	.10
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
			GOTO	$+1

			GOTO	$+1
			GOTO	$+1
;#endif
			RETURN

;--------------------------------------------------------------------
RS232_Delay2R:
			CALL	DelayN08
;--------------------------------------------------------------------
RS232_Delay2:
; delay full period of required frequency
; for 9.216MHz resonator and 9600 bits/sec
; 1 command=.434027778 mks
; Period T=1000000/9600=104.166mks or 240 commands
#if CLOCK==D'9216000'
; OK
#else
	Error "Different Clock Speed"
#endif
;#if !DEBUG
; period == 240 commands ; 230 here (including CALL)
			MOVLW	.22
			MOVWF	temp
RS232_Delay2_01:
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			NOP		; 1
			DECFSZ	temp,f	; 3
			GOTO	RS232_Delay2_01	;
			NOP		;

			GOTO	$+1
			GOTO	$+1
;#endif
			RETURN


; Controller to PC terminal communications
; _TTX pin on PORTB
;--------------------------------------------------------------------
; send char to serial port
T_SendChar:
#if DEBUG	
		RETURN
#endif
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
			GOTO	RS232_Delay2
T_TX_OUT01_:		
			BSF	RAMportB,_TTX
			MOVF	RAMportB,w
			MOVWF	PORTB
			GOTO	RS232_Delay2

;--------------------------------------------------------------------
DelayN08:		GOTO	$+1
			GOTO	$+1
			RETURN
;--------------------------------------------------------------------
DelayLED:
; 600ms
			MOVLW	D'6'
			MOVWF	DelayTemp2
			GOTO	Delay100ms01
;--------------------------------------------------------------------
Delay100ms01:
#if CLOCK==D'9216000'
; =1000mks=2304 commands
; 2(call)+4+17+23*99+2(return)
			movlw	D'100'
			movwf	DelayTemp3
Delay100ms02:
			MOVLW	D'99'
			MOVWF	DelayTemp1
			GOTO	Delay100mks02
Delay100mks01:
			GOTO	$+1
			GOTO	$+1
Delay100mks02:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			DECFSZ	DelayTemp1,f
			GOTO	Delay100mks01	; 23 commands this cycle

			decfsz	DelayTemp3,f
			goto	Delay100ms02
#else
		ERROR "Unsupported clock speed"
#endif
			DECFSZ	DelayTemp2,f
			GOTO	Delay100ms01

			RETURN

;--------------------------------------------------------------------
CheckT_RX_Status:
; Zero flag is SET when data is NOT ready
; software implementation
; checks presense of START pulse in this case
			MOVWF	temp
			SWAPF	temp,f
			MOVLW	0x01
#if T_TX_INVERTED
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
#if DEBUG	
		RETLW	' '
#endif
; software implemented communication routines
; Wait for start pulse
; check RX line
T_SW_GetCharW_:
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
			CALL	RS232_Delay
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
;----------------- Display Hexadecimal Value (Byte) -----------------
DisplayHexValue:
			MOVWF	HexValue
			SWAPF	HexValue,w
; process higher 4 bits
			CALL	DisplayHex01
; Process lower 4 Bits
			MOVF	HexValue,w
			CALL	DisplayHex01
			MOVF	HexValue,w
			RETURN

;--------------------------------------------------------------------
DisplayHex01:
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
			GOTO	T_SendChar


;--------------------------------------------------------------------
; Timing: 11 commands
RedLEDon:
			BCF	RAMportB,_RedLED		; 1
			GOTO	UpdatePortB		; 8

;--------------------------------------------------------------------
; Timing: 11 commands
RedLEDoff:
			BSF	RAMportB,_RedLED		; 1
			GOTO	UpdatePortB		; 8

;--------------------------------------------------------------------
;----------- Update PORTA based on memory mirror cell ---------------
; Timing: 8
UpdatePortA:
			MOVWF	temp
			MOVF	RAMportA,w
			MOVWF	PORTA
			MOVF	temp,w
			RETURN

;--------------------------------------------------------------------
;----------- Update PORTB based on memory mirror cell ---------------
UpdatePortB:
			MOVWF	temp
			MOVF	RAMportB,w
			MOVWF	PORTB
			MOVF	temp,w
			RETURN

#if !PIC16F628
;--------------------------------------------------------------------
;----------- Update PORTB based on memory mirror cell ---------------
UpdatePortC:
			MOVWF	temp
			MOVF	RAMportC,w
			MOVWF	PORTC
			MOVF	temp,w
			RETURN
#endif
;--------------------------------------------------------------------
PowerOnInit:
; disable interrupts
			CLRF	INTCON
			CLRF	PORTA
; turn off comparators
			MOVLW	(1<<CM0)|(1<<CM1)|(1<<CM2)
			MOVWF	CMCON

			BSF	STATUS,RP0	; select bank 1

			MOVLW	_Init_A
			MOVWF	PORTA		; TRISA
			MOVLW	_Init_B
			MOVWF	PORTB		; TRISB
			BCF	STATUS,RP0	; select bank 0

			RETURN

;--------------------------------------------------------------------
Init:
			CLRF	RAMportA
#if T_TX_INVERTED
			MOVLW	0x00	; (1<<_TX1)	;^
#else
			MOVLW	1<<_TTX
#endif
			MOVWF	RAMportB
#if !PIC16F628
			CLRF	RAMportC
#endif
; initialize variables and ports
			CALL	UpdatePortA
			CALL	UpdatePortB
#if !PIC16F628
			CALL	UpdatePortC
#endif

			RETURN


			END

