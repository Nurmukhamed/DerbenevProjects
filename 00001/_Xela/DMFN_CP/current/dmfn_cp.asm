; Date: 20-Aug-2002 Rev. A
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
;	call	InKey
	CALL	T_GetChar
;	CALL	ReadAllEE
	CALL	Process
;	CALL	T_SendChar
	goto	aaa

;	CLRF	EE_AddressH
;	CLRF	EE_AddressL
;	MOVLW	0x56
;	MOVWF	EE_DataL
;	CALL	WriteByteToEE

;	INCF	EE_AddressL,f
;	MOVLW	0x65
;	MOVWF	EE_DataL
;	CALL	WriteByteToEE

;	GOTO	$

;	goto	CriticalError

;--------------------------------------------------------------------
TestRingType1:
		CALL	DoRingPulse
		CALL	DoRingPulse
		CALL	DoRingPulse
		CALL	DoRingPulse
		CALL	DoRingPulse
		CALL	DoRingPulse
		CALL	DoRingPulse
		CALL	DoRingPulse
		CALL	Delay320ms
		CALL	DoRingPulse
		CALL	DoRingPulse
		CALL	DoRingPulse
		CALL	DoRingPulse
		CALL	DoRingPulse
		CALL	DoRingPulse
		CALL	DoRingPulse
		CALL	DoRingPulse
		CALL	Delay1s
		CALL	Delay1s
		CALL	Delay1s
		CALL	Delay1s
		GOTO	TestRingType1
DoRingPulse:
		CALL	RingSwitchDis
		CALL	RingSwitchPlus
		CALL	Delay20ms
		CALL	RingSwitchDis
		CALL	RingSwitchMinus
		CALL	Delay20ms
		RETURN

;--------------------------------------------------------------------
Delay320ms:
		CALL	Delay20ms
		CALL	Delay20ms
		CALL	Delay20ms
		CALL	Delay20ms
		CALL	Delay20ms

		CALL	Delay20ms
		CALL	Delay20ms
		CALL	Delay20ms
		CALL	Delay20ms
		CALL	Delay20ms

		CALL	Delay20ms
		CALL	Delay20ms
		CALL	Delay20ms
		CALL	Delay20ms
		CALL	Delay20ms
		CALL	Delay20ms

		CALL	Delay20ms
		RETURN

;--------------------------------------------------------------------
Delay1s:
		MOVLW	D'50'
		MOVWF	DelayVal02
Delay1s01:
		CALL	Delay20ms
		DECFSZ	DelayVal02,f
		GOTO	Delay1s01
		RETURN

;--------------------------------------------------------------------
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
		MOVLW	'5'
		SUBWF	temp,w
		BTFSC	STATUS,Z
		GOTO	RingSwitchPlus
		MOVLW	'6'
		SUBWF	temp,w
		BTFSC	STATUS,Z
		GOTO	RingSwitchMinus
		MOVLW	'q'
		SUBWF	temp,w
		BTFSC	STATUS,Z
		GOTO	TestRingType1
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
			CALL	Delay20ms
			CALL	Delay20ms
;			CALL	Delay20ms
;			CALL	Delay20ms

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
ReadAllEE:
	CLRF	EE_AddressH
	CLRF	EE_AddressL

ReadAllEE0:
	CALL	ReadByteFromEE
	CALL	T_SendChar
	INCF	EE_AddressL,f
	BTFSS	STATUS,Z
	GOTO	ReadAllEE1
	INCF	EE_AddressH,f
	MOVLW	(HIGH _EE_MaxAddress)+1
	SUBWF	EE_AddressH,w
	BTFSC	STATUS,C
	GOTO	ReadAllEE_Ret
ReadAllEE1:
	GOTO	ReadAllEE0
ReadAllEE_Ret:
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
; 24LC08 command set:
_EE_WRITE		EQU	B'10100000'
_EE_READ		EQU	B'10100001'

; 8192bits/8=1024bytes
;_EE_MaxAddress	EQU	0xFF	; length in bytes
_EE_MaxAddress	EQU	0x3FF	; actually used only 8 bytes

;--------------------------------------------------------------------
SetDataDirPICtoEE:
; set data bit for OUT (from the PIC)
			BSF	STATUS,RP0	; select bank 1
			MOVLW	_Init_A1
			MOVWF	PORTA		; TRISA
			BCF	STATUS,RP0	; select bank 0
			RETURN

;--------------------------------------------------------------------
SetDataDirEEtoPIC:
; set data bit for IN (from the EE)
			BSF	STATUS,RP0	; select bank 1
			MOVLW	_Init_A2
			MOVWF	PORTA		; TRISA
			BCF	STATUS,RP0	; select bank 0
			RETURN

;--------------------------------------------------------------------
; Generate START bit
EE_Start:
			CALL	SetDataDirPICtoEE
			CALL	EE_SetData
			CALL	EE_ResetClock

			CALL	EE_SetClock
			CALL	EE_ResetData		; data line goes low
							; during high clock
			CALL	EE_Delay
			CALL	EE_ResetClock

			RETURN

;--------------------------------------------------------------------
; Generate STOP bit
EE_Stop:
			CALL	SetDataDirPICtoEE
			CALL	EE_ResetData
			CALL	EE_SetClock
			CALL	EE_SetData		; data line goes high
							; during high clock
			CALL	EE_Delay
			CALL	EE_ResetClock

			RETURN
;--------------------------------------------------------------------
EE_Delay:
			GOTO	DelayN20

;--------------------------------------------------------------------
; in: EE_AddressL, EE_AddressH
; out: EE_DataL
ReadByteFromEE:
			CALL	EE_Start	; start bit

		MOVF	EE_AddressH,w
		ADDWF	EE_AddressH,w
		ANDLW	0x03<<1
		IORLW	_EE_WRITE	; "DUMMY WRITE"
			CALL	SendEE_Command

			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError

; send 8-bit (8 bits are valid) of address
			MOVF	EE_AddressL,w
			CALL	SendEE_Command
			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError

			CALL	EE_Start	; start bit

		MOVF	EE_AddressH,w
		ADDWF	EE_AddressH,w
		ANDLW	0x03<<1
		IORLW	_EE_READ	; READ
			CALL	SendEE_Command

			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError

			CALL	SetDataDirEEtoPIC
			CALL	GetEE_Data8
			CALL	CheckEE_Ack	; there's no ACK this time
			CALL	EE_Stop		; stop bit
			MOVF	EE_DataL,w
			RETURN

;--------------------------------------------------------------------
; in: EE_AddressL, EE_AddressH
;     EE_DataL
WriteByteToEE:
			CALL	EE_Start	; start bit

		MOVF	EE_AddressH,w
		ADDWF	EE_AddressH,w
		ANDLW	0x03<<1
		IORLW	_EE_WRITE	; write
			CALL	SendEE_Command

			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError

; send 8-bit (8 bits are valid) of address
			MOVF	EE_AddressL,w
			CALL	SendEE_Command
			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError

;			CALL	EE_Start	; start bit

; send data
			MOVF	EE_DataL,w
			CALL	SendEE_Command

			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError

			CALL	SetDataDirEEtoPIC
			CALL	EE_Stop		; stop bit
#if 1
; Polling procedure to check if WRITE command is finished
; polling for a low ACK bit
			MOVLW	D'40'
			MOVWF	PollCounter
Polling:
			CALL	EE_Start	; start bit

			MOVF	EE_AddressH,w
			ADDWF	EE_AddressH,w
			ANDLW	0x03<<1
			IORLW	_EE_WRITE	; "DUMMY WRITE"
			CALL	SendEE_Command

			CALL	CheckEE_Ack
			BTFSC	STATUS,Z
			GOTO	PollingOk

			DECFSZ	PollCounter,f
			GOTO	Polling
			GOTO	EE_PollingError
PollingOk:
; Testing shows that PollCounter value is D'37' here

#endif
			MOVF	EE_DataL,w
			RETURN

;--------------------------------------------------------------------
EE_PollingError:
			MOVLW	_EE_PollingError
			GOTO	CriticalError
;--------------------------------------------------------------------
EE_NoAckError:
			MOVLW	_EE_NoAckError
			GOTO	CriticalError

;--------------------------------------------------------------------
; out: zero flag is set if OK
CheckEE_Ack:
			BCF	Flag,_Success
			CALL	SetDataDirEEtoPIC
			CALL	EE_SetData

			CALL	EE_SetClock
			BTFSS	PORTA,_EE_SDA
			BSF	Flag,_Success
			CALL	EE_ResetClock
			CALL	SetDataDirPICtoEE
			BTFSC	Flag,_Success
			GOTO	ReturnZero
CheckEE_AckNone:
			MOVLW	0x01	; reset zero flag
			GOTO	UpdateZeroFlag

;--------------------------------------------------------------------
; in: W=command
; 8 bits are to be sent as:
; 7 6 5 4 3 2 1 0
SendEE_Command:
			MOVWF	EE_Command
			MOVLW	0x08
			MOVWF	ByteCounter
SendEE_Cmd01:
			BTFSS	EE_Command,7
			CALL	EE_ResetData
			BTFSC	EE_Command,7
			CALL	EE_SetData
			RLF	EE_Command,f
			CALL	EE_SetClock
			CALL	EE_ResetClock
			DECFSZ	ByteCounter,f
			GOTO	SendEE_Cmd01
			RETURN

;--------------------------------------------------------------------
; out: EE_DataL
GetEE_Data8:
			CALL	SetDataDirEEtoPIC
			CALL	EE_SetData
; get bits 0..7
			CLRF	EE_DataL
			MOVLW	0x08
			MOVWF	ByteCounter
GetEE_Data8a:
			BCF	STATUS,C
			RLF	EE_DataL,f

			CALL	EE_SetClock

			BTFSC	PORTA,_EE_SDA	; 
			BSF	EE_DataL,0

			CALL	EE_ResetClock

			DECFSZ	ByteCounter,f
			GOTO	GetEE_Data8a
			GOTO	SetDataDirPICtoEE

;--------------------------------------------------------------------
EE_SetData:
			BSF	RAMportA,_EE_SDA
			GOTO	UpdatePortA
;--------------------------------------------------------------------
EE_ResetData:
			BCF	RAMportA,_EE_SDA
			GOTO	UpdatePortA
;--------------------------------------------------------------------
EE_SetClock:
			BSF	RAMportA,_EE_SCL
			CALL	UpdatePortA
			GOTO	EE_Delay

;--------------------------------------------------------------------
EE_ResetClock:
			BCF	RAMportA,_EE_SCL
			CALL	UpdatePortA
			GOTO	EE_Delay

#if 1
;------------------------------ Keyboard scan procedure --------------------------
; Returns key code or 0ffh if no key pressed
InKey:
		MOVF	RAMportC,w	; Keep port state for portC
		MOVWF	tempC


		CLRF	KeyCode
		MOVLW	(1<<_R2)|(1<<_R3)|(1<<_R4)
		MOVWF	KeySelMask
InKey1:
		MOVLW	((1<<_R1)|(1<<_R2)|(1<<_R3)|(1<<_R4))^0xFF
		ANDWF	RAMportC,w
		MOVWF	RAMportC
		MOVF	KeySelMask,w
		ANDLW	(1<<_R1)|(1<<_R2)|(1<<_R3)|(1<<_R4)
		IORWF	RAMportC,f
		CALL	UpdatePortC	; Select current row
		MOVF	PORTC,w	; get
		ANDLW	(1<<_C1)|(1<<_C2)|(1<<_C3)
		MOVWF	RAMportC
		BTFSS	RAMportC,_C1
		GOTO	InKeyRet	; pressed
		INCF	KeyCode,f
		BTFSS	RAMportC,_C2
		GOTO	InKeyRet	; pressed
		INCF	KeyCode,f
		BTFSS	RAMportC,_C3
		GOTO	InKeyRet	; pressed
; Not pressed - select next line of keys
		INCF	KeyCode,f
		BCF	STATUS,C	; clear carry flag

		MOVLW	(1<<_R1)|(1<<_R2)|(1<<_R3)
		SUBWF	KeySelMask,w
		BTFSC	STATUS,Z	; if scan finished
		GOTO	InKey2
		BCF	STATUS,C
		RLF	KeySelMask,f
		BSF	KeySelMask,_R1
		GOTO	InKey1
InKey2:
; Nothing pressed - 0FFh return code
		MOVLW	0FFh
		MOVWF	KeyCode
InKeyRet:
		MOVF	tempC,w
		MOVWF	RAMportC
		CALL	UpdatePortC

		MOVF	KeyCode,w
		ADDLW	1
		BTFSC	STATUS,Z	; if nothing pressed
		GOTO	InKeyRet1
		
		MOVLW	LOW KeyCodesTable	;
		ADDWF	KeyCode,f		; Offset is
		MOVLW	HIGH KeyCodesTable
		BTFSC	STATUS,C
		ADDLW	1
		MOVWF	PCLATH
		MOVF	KeyCode,w		
		CALL	GotoPCL
		MOVWF	KeyCode
InKeyRet1:
		MOVF	KeyCode,w
		RETURN
GotoPCL:	MOVWF	PCL			; load computed offset in PCL

_Enter		EQU	0Dh	; ENTER key
_BackSpace	EQU	08h

KeyCodesTable:
#if 1
		RETLW	'1'
		RETLW	'2'
		RETLW	'3'
		RETLW	'4'

		RETLW	'5'
		RETLW	'6'
		RETLW	'7'
		RETLW	'8'

		RETLW	'9'
		RETLW	'*'
		RETLW	'0'
		RETLW	'#'
#else
		RETLW	'1'	;'4'
		RETLW	'5'	;'3'
		RETLW	_BackSpace	;'2'
		RETLW	'2'	;'1'

		RETLW	'6'	;_Enter
		RETLW	'9'	;'0'
		RETLW	'3'	;'9'
		RETLW	'7'	;_BackSpace

		RETLW	'0'	;'8'
		RETLW	'4'	;'7'
		RETLW	'8'	;'6'
		RETLW	_Enter	;'5'
#endif
;------------------------- End of Keyboard scan procedure ----------------------

;------------------------- Read Key procedure ----------------------------------
ReadKey:
		MOVLW	_MinKeyPressedTime
		MOVWF	KeyTimeCount
		BCF	Flag,_KeyPressed
RK0:
		CALL	InKey
		MOVWF	ReadKeyCode
		SUBLW	0FFh
		BTFSC	STATUS,Z
		GOTO	RK00		; Wait unlil a key is pressed
		GOTO	RK10
RK00:
; 0ffh - key is not pressed
		BSF	Flag,_KeyPressed
		GOTO	RK0
RK10:
; check KeyPressed flag
; if clear - keyboard was pressed since previous press - ignore that event
		BTFSS	Flag,_KeyPressed
		GOTO	RK0
RK1:
		CALL	InKey
		SUBWF	ReadKeyCode,w
		BTFSS	STATUS,Z
		GOTO	RK2
; values are equal, verify the minimum time
		DECFSZ	KeyTimeCount,f
		GOTO	RK1
		GOTO	RKret
RK2:
		GOTO	RK0
RKret:
; key is pressed, get the key value and return
		MOVF	ReadKeyCode,w
		RETURN

#endif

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

