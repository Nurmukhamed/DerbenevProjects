; Date: 04-Aug-2002 Rev. A
;------ Project 'Domophone Control Panel' ------
; Status:
; F=4.194304MHz
#define CLOCK D'4194304'

; settings only for PC terminal
#define PARITY	0

; 0 is for ADM202JN
#define T_TX_INVERTED	0
#define T_RX_INVERTED	0

#include <p16F877.inc>        ; processor specific variable definitions

	 __CONFIG   _CP_OFF & _WDT_OFF & _BODEN_ON & _PWRTE_ON & _XT_OSC & _WRT_ENABLE_ON & _LVP_OFF & _DEBUG_OFF & _CPD_OFF

			LIST P=16F877

			INCLUDE	"Ram.asm"
			INCLUDE	"pins.asm"
			INCLUDE "const.asm"

			ORG	0000h

			CLRF    PCLATH            ; ensure page bits are cleared
			GOTO	Start		; 0000
;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit
			CALL	Selftest
			CALL	RingSwitchDis
			CALL	SetInitState
; $$$
aaa:
	CALL	T_GetChar
	CALL	Process
	CALL	T_SendChar
	GOTO	aaa

	goto	CriticalError

Process:
		MOVWF	temp
		MOVLW	'1'
		SUBWF	temp,w
		BTFSC	STATUS,Z
		GOTO	PhonePowerOn
		MOVLW	'2'
		SUBWF	temp,w
		BTFSC	STATUS,Z
		GOTO	PhonePowerOff
		MOVLW	'3'
		SUBWF	temp,w
		BTFSC	STATUS,Z
		GOTO	RingRelayOn
		MOVLW	'4'
		SUBWF	temp,w
		BTFSC	STATUS,Z
		GOTO	RingRelayOff
		RETURN

;--------------------------------------------------------------------
Selftest:
; check 5V (bus power) presense
			BTFSS	PORTD,_PWR_Aok
			GOTO	NoExtPower
; check phone voltage DC-DC converter and LS (LineState) sensor
			CALL	KeyboardLEDon
			CALL	RingRelayOn
			CALL	RingSwitchDis
			CALL	PhonePowerOn
;
			CALL	Delay20ms
			CALL	GetLineState
			BTFSC	STATUS,Z
			GOTO	NoPhoneVoltage
			CALL	KeyboardLEDoff

			CALL	PhonePowerOff
			CALL	RingRelayOff
			RETURN
;--------------------------------------------------------------------
NoExtPower:
			MOVLW	_NoExtPower
			GOTO	CriticalError
;--------------------------------------------------------------------
NoPhoneVoltage:
			MOVLW	_NoPhoneVoltage
			GOTO	CriticalError

;--------------------------------------------------------------------
; Checks line voltage (status)
; Z flag is set if low line voltage (when PBX connects to the line)
; Timing: 10 commands (including CALL)
GetLineState:
			MOVWF	KeepW		; keep accumulator
			SWAPF	KeepW,f		;

			ANDLW	0x00		; set zero flag
			BTFSC	PORTB,_LS	; 
			ADDLW	0x01		; reset zero flag
			SWAPF	KeepW,w		; restore accumulator
			RETURN

;--------------------------------------------------------------------
RingSwitchDis:
; disconnected state
			BSF	RAMportB,_A
			BSF	RAMportB,_B
	 		BCF	RAMportB,_C
			BCF	RAMportB,_D
			CALL	UpdatePortB
			RETURN
;--------------------------------------------------------------------
RingSwitchPlus:
; positive state
			BCF	RAMportB,_A
			BSF	RAMportB,_B
	 		BCF	RAMportB,_C
			BSF	RAMportB,_D
			CALL	UpdatePortB
			RETURN

;--------------------------------------------------------------------
RingSwitchMinus:
; negative state
			BSF	RAMportB,_A
			BCF	RAMportB,_B
	 		BSF	RAMportB,_C
			BCF	RAMportB,_D
			CALL	UpdatePortB
			RETURN

;--------------------------------------------------------------------
Main:
			CLRWDT
			CALL	Branch
			GOTO	Main

;--------------------------------------------------------------------
; Fixed Timing: 14 cycles (Not incl. CALL)
Branch:
			MOVLW	_NumberOfStates
			SUBWF	State,w			; W:=State-nn
			BTFSC	STATUS,C
			GOTO	BranchError		; C=0 if (-)
			MOVF	State,w
			MOVWF	Offset

			MOVLW	LOW Branch_Table1		;
			ADDWF	Offset,f		; Offset is [00..10h]
			MOVLW	HIGH Branch_Table1
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	Offset,w		
			MOVWF	PCL			; load computed offset in PCL
Branch_Table1:
_Init			EQU	0x00
			GOTO	InitState		; 0
BranchTable1_End	EQU	$
_NumberOfStates		EQU	BranchTable1_End-Branch_Table1
BranchError:		
; System error
			MOVLW	_BranchError	; error code
			GOTO	CriticalError

;--------------------------------------------------------------------
SetInitState:
			MOVLW	_Init
			GOTO	SetState

;--------------------------------------------------------------------
SetState:
			MOVWF	State
			RETURN

;--------------------------------------------------------------------
InitState:
			RETURN

;--------------------------------------------------------------------
CriticalError:
			MOVWF	ErrorCode

; Dispaly error message on the terminal
			MOVLW	HIGH	ErrorMessageString
			MOVWF	DataSetAddrH
			MOVLW	LOW	ErrorMessageString
			MOVWF	DataSetAddrL
			MOVLW	_ErrorMessageStringLength
			MOVWF	DataSetLength

			CALL	DisplayMessage
			MOVF	ErrorCode,w
			CALL	DisplayHexValue

CriticalError01:
			CALL	Delay20ms			; 20ms
			CALL	KeyboardLEDon
			CALL	Delay20ms			; 20ms
			CALL	KeyboardLEDoff
			GOTO	CriticalError01

;--------------------------------------------------------------------
KeyboardLEDon:
			BSF	RAMportC,_KeyboardLED
			GOTO	UpdatePortC

;--------------------------------------------------------------------
KeyboardLEDoff:
			BCF	RAMportC,_KeyboardLED
			GOTO	UpdatePortC

;--------------------------------------------------------------------
PhonePowerOn:
			BSF	RAMportB,_PV_ON
			GOTO	UpdatePortB

;--------------------------------------------------------------------
PhonePowerOff:
			BCF	RAMportB,_PV_ON
			GOTO	UpdatePortB

;--------------------------------------------------------------------
RingRelayOn:
			BSF	RAMportB,_RORL
			GOTO	UpdatePortB

;--------------------------------------------------------------------
RingRelayOff:
			BCF	RAMportB,_RORL
			GOTO	UpdatePortB

;--------------------------------------------------------------------
Delay20ms:
			CALL	Delay1ms
			CALL	Delay1ms
			CALL	Delay1ms
			CALL	Delay1ms
			CALL	Delay1ms
			CALL	Delay1ms
			CALL	Delay1ms
			CALL	Delay1ms
			CALL	Delay1ms
			CALL	Delay1ms

			CALL	Delay1ms
			CALL	Delay1ms
			CALL	Delay1ms
			CALL	Delay1ms
			CALL	Delay1ms
			CALL	Delay1ms
			CALL	Delay1ms
			CALL	Delay1ms
			CALL	Delay1ms
			CALL	Delay1ms
			RETURN

;--------------------------------------------------------------------
Delay1ms:
#if CLOCK == D'4194304'
; 1048.576 commands
			MOVLW	D'104'
			MOVWF	DelayVal01
Delay1ms01:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			NOP
			DECFSZ	DelayVal01,f
			GOTO	Delay1ms01	; 10 commands this cycle
			NOP

			GOTO	$+1
			GOTO	$+1
			NOP
#else
	ERROR	"Unsupported Clock"
#endif
			RETURN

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
;------- Update PortC based on memory mirror cell ------------
UpdatePortC:
			MOVWF	RAMportCtemp
			MOVF	RAMportC,w
			MOVWF	PORTC
			MOVF	RAMportCtemp,w
			RETURN

;--------------------------------------------------------------------
;------- Update PortD based on memory mirror cell ------------
UpdatePortD:
			MOVWF	RAMportDtemp
			MOVF	RAMportD,w
			MOVWF	PORTD
			MOVF	RAMportDtemp,w
			RETURN

;--------------------------------------------------------------------
PowerOnInit:
			BSF	STATUS,RP0	; select bank 1
; configure AN0..AN7 for digital operation
			MOVLW	(1<<ADFM)|(1<<PCFG1)|(1<<PCFG2)	; B'10000110'
			MOVWF	ADCON1

			MOVLW	_Init_A1
			MOVWF	PORTA		; TRISA
			MOVLW	_Init_B
			MOVWF	PORTB		; TRISB
			MOVLW	_Init_C
			MOVWF	PORTC		; TRISC
			MOVLW	_Init_D
			MOVWF	PORTD		; TRISD
			MOVLW	_Init_E
			MOVWF	PORTE		; TRISE
			BCF	STATUS,RP0	; select bank 0

; initialize variables
			RETURN
;--------------------------------------------------------------------
DelayN20:		GOTO	$+1
DelayN18:		GOTO	$+1
			GOTO	$+1
			GOTO	$+1
DelayN12:		GOTO	$+1
DelayN10:		GOTO	$+1
DelayN08:		GOTO	$+1
			GOTO	$+1
			RETURN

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
			BCF	RAMportD,_RS232_TX
			MOVF	RAMportD,w
			MOVWF	PORTD
			GOTO	RS232_Delay2
T_TX_OUT01_:		
			BSF	RAMportD,_RS232_TX
			MOVF	RAMportD,w
			MOVWF	PORTD
			GOTO	RS232_Delay2

;--------------------------------------------------------------------
; delay half period of required frequency
RS232_DelayH:	; -6 commands here (incl. CALL)
;#if !DEBUG
; half period == 54.6 (55) commands
			MOVLW	.4
			MOVWF	temp
RS232_Delay01:
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			NOP		; 1
			DECFSZ	temp,f	; 3
			GOTO	RS232_Delay01	;
			NOP		;

			NOP
			GOTO	$+1
;#endif
			RETURN

;--------------------------------------------------------------------
RS232_Delay2R:
			CALL	DelayN08
;--------------------------------------------------------------------
RS232_Delay2:
; delay full period of required frequency
; for 9600 bits/sec
#if CLOCK==D'4194304'
; OK
#else
	Error "Different Clock Speed"
#endif
;#if !DEBUG
; period == 109 commands ; -10 here (including CALL)
			MOVLW	.9
			MOVWF	temp
RS232_Delay2_01:
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			NOP		; 1
			DECFSZ	temp,f	; 3
			GOTO	RS232_Delay2_01	;
			NOP		;

			NOP
			GOTO	$+1
;#endif
			RETURN

;--------------------------------------------------------------------
; Controller to PC communications
; get character from serial port
T_GetChar:
; software implemented communication routines
; Wait for start pulse
			CLRWDT
#if T_RX_INVERTED
			BTFSS	PORTD,_RS232_RX
#else
			BTFSC	PORTD,_RS232_RX
#endif
			GOTO	T_GetChar
T_GetChar_:
#if PARITY
			BSF	Flag,_Parity
#endif
			CLRF	RX_TempChar
			CALL	RS232_DelayH
; check RX line
#if T_RX_INVERTED
			BTFSS	PORTD,_RS232_RX
#else
			BTFSC	PORTD,_RS232_RX
#endif
			GOTO	T_RX_Error_
			CALL	RS232_Delay2R
; Get 8 bits
; 0
#if T_RX_INVERTED
			BTFSS	PORTD,_RS232_RX
#else
			BTFSC	PORTD,_RS232_RX
#endif
			BSF	RX_TempChar,0
			CALL	RS232_Delay2R
; 1
#if T_RX_INVERTED
			BTFSS	PORTD,_RS232_RX
#else
			BTFSC	PORTD,_RS232_RX
#endif
			BSF	RX_TempChar,1
			CALL	RS232_Delay2R
; 2
#if T_RX_INVERTED
			BTFSS	PORTD,_RS232_RX
#else
			BTFSC	PORTD,_RS232_RX
#endif
			BSF	RX_TempChar,2
			CALL	RS232_Delay2R
; 3
#if T_RX_INVERTED
			BTFSS	PORTD,_RS232_RX
#else
			BTFSC	PORTD,_RS232_RX
#endif
			BSF	RX_TempChar,3
			CALL	RS232_Delay2R
; 4
#if T_RX_INVERTED
			BTFSS	PORTD,_RS232_RX
#else
			BTFSC	PORTD,_RS232_RX
#endif
			BSF	RX_TempChar,4
			CALL	RS232_Delay2R
; 5
#if T_RX_INVERTED
			BTFSS	PORTD,_RS232_RX
#else
			BTFSC	PORTD,_RS232_RX
#endif
			BSF	RX_TempChar,5
			CALL	RS232_Delay2R
; 6
#if T_RX_INVERTED
			BTFSS	PORTD,_RS232_RX
#else
			BTFSC	PORTD,_RS232_RX
#endif
			BSF	RX_TempChar,6
			CALL	RS232_Delay2R
; 7
#if T_RX_INVERTED
			BTFSS	PORTD,_RS232_RX
#else
			BTFSC	PORTD,_RS232_RX
#endif
			BSF	RX_TempChar,7
			CALL	RS232_Delay2R

#if PARITY
#if T_RX_INVERTED
			BTFSS	PORTD,_RS232_RX
#else
			BTFSC	PORTD,_RS232_RX
#endif
			BCF	Flag,_Parity
			CALL	RS232_Delay2R
#endif
; Check Stop bit - should be always 1
#if T_RX_INVERTED
			BTFSC	PORTD,_RS232_RX
#else
			BTFSS	PORTD,_RS232_RX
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
			MOVF	RX_TempChar,w
			RETURN
T_RX_Error_:
			MOVLW	0x00
			RETURN

;--------------------------------------------------------------------
CheckRX_Status:
; Zero flag is SET when data is NOT ready
; software implementation
; checks presense of START pulse in this case
			MOVWF	temp
			SWAPF	temp,f
			MOVLW	0x01
			BTFSS	PORTD,_RS232_RX	;^
			MOVLW	0x00
			IORLW	0x00		; check for zero
			SWAPF	temp,w		; no flags affected
			RETURN

;--------------------------------------------------------------------
DisplayMessage:
			CLRF	ByteCounter	; pointer
DisplayMessage01:
; get data byte from program memory
			MOVF	ByteCounter,w
			CALL	GetDataByte
			CALL	T_SendChar

			INCF	ByteCounter,f
			INCF	ByteCounter,w
			SUBWF	DataSetLength,w
			BTFSC	STATUS,C
			GOTO	DisplayMessage01
			RETURN

;--------------------------------------------------------------------
; get current character from table in program memory
; in: W=offset
GetDataByte:
			MOVWF	Offset
			MOVF	DataSetAddrL,w
			ADDWF	Offset,f	
			MOVF	DataSetAddrH,w
			BTFSC	STATUS,C
			ADDLW	0x01
			MOVWF	PCLATH
			MOVF	Offset,w
			MOVWF	PCL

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
ErrorMessageString:
			RETLW	CR
			RETLW	LF
			RETLW	LF
			RETLW	'C'
			RETLW	'r'
			RETLW	'i'
			RETLW	't'
			RETLW	'i'
			RETLW	'c'
			RETLW	'a'
			RETLW	'l'
			RETLW	' '
			RETLW	'e'
			RETLW	'r'
			RETLW	'r'
			RETLW	'o'
			RETLW	'r'
			RETLW	'.'
			RETLW	' '
			RETLW	'C'
			RETLW	'o'
			RETLW	'd'
			RETLW	'e'
			RETLW	':'
			RETLW	' '
_ErrorMessageStringLength	EQU	$-ErrorMessageString
;--------------------------------------------------------------------

			END

