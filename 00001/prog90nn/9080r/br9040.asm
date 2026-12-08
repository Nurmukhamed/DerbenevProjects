; Date: 14-May-2001 Rev.A
;------- Project 'ROHM BR9040 or 93LC46 Reader/Writer' -------
; Status: seems OK

#define CLOCK	9216000
#define AT93LC46	0

#define DEBUG	0
#define VERIFY	1
#define TEST 0

; for serial communications
#define PARITY	0


			TITLE	"PROJECT"
			LIST P=16F84
#include <p16F84.inc>        ; processor specific variable definitions
			 __CONFIG   _CP_OFF & _WDT_OFF & _PWRTE_ON & _HS_OSC

			INCLUDE	"ram.asm"
			INCLUDE	"pins.asm"
			INCLUDE "const.asm"

			ORG	0x0000

			GOTO	Start		; 0000
			NOP			; 0001
			NOP			; 0002
			NOP			; 0003
			GOTO	IntHandle	; 0004

;--------------------------------------------------------------------
Start:
	
			CALL	PowerOnInit
#if TEST
	goto	Sel02
#endif

;--------------------------------------------------------------------
MainCycle:
			CALL	Init
MainCycle0:
			CALL	ShowMenu
MainCycle1:
			CALL	GreenLEDon
			CALL	Selection
			SUBLW	_ESC
			BTFSC	STATUS,Z
			GOTO	MainCycle0
			CALL	GreenLEDoff
			GOTO	MainCycle1

;--------------------------------------------------------------------
Test01:
			CALL	T_GetChar
			CALL	T_SendChar
			RETURN

;--------------------------------------------------------------------
Selection:
			CALL	GreenLEDoff
			CALL	T_GetChar
			MOVWF	temp
			CALL	GreenLEDon

			MOVF	temp,w
			SUBLW	'1'
			BTFSC	STATUS,Z
			GOTO	Sel01

			MOVF	temp,w
			SUBLW	'2'
			BTFSC	STATUS,Z
			GOTO	Sel02

			MOVF	temp,w
			SUBLW	'3'
			BTFSC	STATUS,Z
			GOTO	Sel03

			MOVF	temp,w
			SUBLW	'4'
			BTFSC	STATUS,Z
			GOTO	Sel04

			MOVF	temp,w
			SUBLW	'5'
			BTFSC	STATUS,Z
			GOTO	Sel05

			MOVF	temp,w
			SUBLW	'6'
			BTFSC	STATUS,Z
			GOTO	Sel06

			MOVF	temp,w
			RETURN
;--------------------------------------------------------------------
Sel01:
			CALL	ER_ReadAllData
			RETURN
;--------------------------------------------------------------------
Sel02:
			CALL	EE_ReadAllData
			RETURN
;--------------------------------------------------------------------
Sel03:
			CALL	ShowMenuItem01
			CALL	GetAreaNumber
			CALL	CopyEEtoER
			RETURN
;--------------------------------------------------------------------
Sel04:
			CALL	ShowMenuItem01
			CALL	GetAreaNumber
			CALL	CopyERtoEE
			RETURN
;--------------------------------------------------------------------
Sel05:
;;			CALL	ER_EraseAllData
			RETURN
;--------------------------------------------------------------------
Sel06:
			CALL	EE_EraseAllData
			RETURN

;--------------------------------------------------------------------
; Get Area number from terminal
; out: zero flag is set 
GetAreaNumber:
			CLRF	AreaNumber
GetAreaNumber01:
			CALL	T_GetChar
			CALL	T_SendChar
			CALL	ConvertCharToDigit
			BTFSC	STATUS,Z
			GOTO	GetAreaNumberErr

			MOVWF	temp
			SUBLW	_CR
			BTFSC	STATUS,Z
			GOTO	GetAreaNumber02
			
; AreaNumber*=D'10'
			MOVF	AreaNumber,w
			ADDWF	AreaNumber,w
			ADDWF	AreaNumber,w
			ADDWF	AreaNumber,w
			ADDWF	AreaNumber,w
			MOVWF	AreaNumber
			ADDWF	AreaNumber,f

			MOVF	temp,w
			ADDWF	AreaNumber,f
; check for range
			MOVLW	D'64'	; Size of AT25256/ Size of BR9040
			SUBWF	AreaNumber,w
			BTFSC	STATUS,C
			GOTO	GetAreaNumberErr
			GOTO	GetAreaNumber01
GetAreaNumber02:
; Enter key was pressed
			MOVF	AreaNumber,w
			BCF	STATUS,Z
			RETURN
GetAreaNumberErr:
			ANDLW	0x00		; set zero flag
			RETURN

;--------------------------------------------------------------------
; in: w='0'..'9' (valid range), and _CR
; out:	w=0x00.. 0x09, _CR
; 	w=0x00 (sero flag is set if out of range error)
; OK
ConvertCharToDigit:
			MOVWF	temp
; check for _CR
			SUBLW	_CR
			BTFSC	STATUS,Z
			GOTO	ConvertCharToDigitCR

			MOVF	temp,w
			SUBLW	'0'-1
			BTFSC	STATUS,C
			GOTO	ConvertCharToDigitErr

			MOVF	temp,w
			SUBLW	'9'
			BTFSS	STATUS,C
			GOTO	ConvertCharToDigitErr

			MOVLW	'0'
			SUBWF	temp,w
ConvertCharToDigitRet:
			BCF	STATUS,Z	; reset zero flag
			RETURN
ConvertCharToDigitErr:
			ANDLW	0x00	; set zero flag
			RETURN
ConvertCharToDigitCR:
			MOVF	temp,w
			GOTO	ConvertCharToDigitRet

;--------------------------------------------------------------------
Init:
; initialize variables and ports
#if AT93LC46
			BCF	RAMportB,_EE_DI
			BCF	RAMportB,_EE_CS
			BCF	RAMportB,_EE_SK
#else
			BCF	RAMportB,_EE_DI
			BSF	RAMportB,_EE_NOT_WC
			BSF	RAMportB,_EE_NOT_CS
			BSF	RAMportB,_EE_NOT_SK
#endif

			BCF	RAMportB,_ER_SCK
			BCF	RAMportB,_ER_SI
			CALL	UpdatePortB

			BSF	RAMportA,_ER_NOT_CS
			BCF	RAMportA,_GreenLED

			BCF	RAMportA,_TTX
			CALL	UpdatePortA
			RETURN

;--------------------------------------------------------------------
GreenLEDon:
			BSF	RAMportA,_GreenLED
			GOTO	UpdatePortA

;--------------------------------------------------------------------
GreenLEDoff:
			BCF	RAMportA,_GreenLED
			GOTO	UpdatePortA

;--------------------------------------------------------------------
;----------- Update PORTA based on memory mirror cell ---------------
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

;--------------------------------------------------------------------
; Controller to PC terminal communications
; _TTX pin on PORTA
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
			BTFSC	STATUS,Z	;*
			GOTO	T_TX_OUT01_
			NOP
			BCF	RAMportA,_TTX
			MOVF	RAMportA,w
			MOVWF	PORTA
			GOTO	RS232_Delay2
T_TX_OUT01_:		
			BSF	RAMportA,_TTX
			MOVF	RAMportA,w
			MOVWF	PORTA
			GOTO	RS232_Delay2

;--------------------------------------------------------------------
InitSerial:
			RETURN
		
;--------------------------------------------------------------------
#if CLOCK==9216000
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
RS232_Delay2:
; delay half pariod of required frequency
; for 9.216MHz resonator and 9600 bits/sec
; 1 command=.434027778 mks
; Period T=1000000/9600=104.166mks or 240 commands
#if CLOCK==9216000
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

;--------------------------------------------------------------------
; Controller to PC terminal communications
; get character from serial port
; _TRX pin on PORTA
T_GetChar:
; software implemented communication routines
; Wait for start pulse
; check RX line
T_SW_GetCharW_:
			BTFSS	PORTA,_TRX
			GOTO	T_SW_GetCharW_
T_GetChar_:
#if PARITY
			BSF	Flag,_Parity
#endif
			CLRF	RX_TempChar
			CALL	RS232_Delay
; check RX line
			BTFSS	PORTA,_TRX
			GOTO	T_RX_Error_
			CALL	RS232_Delay2
; Get 8 bits
; 0
			BTFSS	PORTA,_TRX
			BSF	RX_TempChar,0
			CALL	RS232_Delay2
; 1
			BTFSS	PORTA,_TRX
			BSF	RX_TempChar,1
			CALL	RS232_Delay2
; 2
			BTFSS	PORTA,_TRX
			BSF	RX_TempChar,2
			CALL	RS232_Delay2
; 3
			BTFSS	PORTA,_TRX
			BSF	RX_TempChar,3
			CALL	RS232_Delay2
; 4
			BTFSS	PORTA,_TRX
			BSF	RX_TempChar,4
			CALL	RS232_Delay2
; 5
			BTFSS	PORTA,_TRX
			BSF	RX_TempChar,5
			CALL	RS232_Delay2
; 6
			BTFSS	PORTA,_TRX
			BSF	RX_TempChar,6
			CALL	RS232_Delay2
; 7
			BTFSS	PORTA,_TRX
			BSF	RX_TempChar,7
			CALL	RS232_Delay2

#if PARITY
			BTFSS	PORTA,_TRX
			BCF	Flag,_Parity
			CALL	RS232_Delay2
#endif
; Check Stop bit - should be always 1
			BTFSC	PORTA,_TRX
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
IntHandle:
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
PowerOnInit:
; Set Bank 0 (00h-7fh)
			BCF	STATUS,RP1
			BCF	STATUS,RP0
; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
			MOVLW	_Init_A
			MOVWF	PORTA	; TRISA		; Set data direction for PORTA
			MOVLW	_Init_B
			MOVWF	PORTB	; TRISB		; Set data direction for PORTB
			BCF	STATUS,RP0
			RETURN
;--------------------------------------------------------------------
MenuMessage:
			RETLW	_CR
			RETLW	_LF
#if AT93LC46
			RETLW	'9'
			RETLW	'3'
			RETLW	'L'
			RETLW	'C'
			RETLW	'4'
			RETLW	'6'
#else
			RETLW	'B'
			RETLW	'R'
			RETLW	'9'
			RETLW	'0'
			RETLW	'4'
			RETLW	'0'
#endif
			RETLW	' '
			RETLW	'R'
			RETLW	'e'
			RETLW	'a'
			RETLW	'd'
			RETLW	'e'
			RETLW	'r'
			RETLW	_CR
			RETLW	_LF
			RETLW	'1'
			RETLW	'-'
			RETLW	'R'
			RETLW	'e'
			RETLW	'a'
			RETLW	'd'
			RETLW	' '
			RETLW	'A'
			RETLW	'T'
			RETLW	'2'
			RETLW	'5'
			RETLW	'2'
			RETLW	'5'
			RETLW	'6'
			RETLW	_CR
			RETLW	_LF
			RETLW	'2'
			RETLW	'-'
			RETLW	'R'
			RETLW	'e'
			RETLW	'a'
			RETLW	'd'
			RETLW	' '
#if AT93LC46
			RETLW	'9'
			RETLW	'3'
			RETLW	'L'
			RETLW	'C'
			RETLW	'4'
			RETLW	'6'
#else
			RETLW	'B'
			RETLW	'R'
			RETLW	'9'
			RETLW	'0'
			RETLW	'4'
			RETLW	'0'
#endif
			RETLW	_CR
			RETLW	_LF
			RETLW	'3'
			RETLW	'-'
			RETLW	'C'
			RETLW	'o'
			RETLW	'p'
			RETLW	'y'
			RETLW	' '
#if AT93LC46
			RETLW	'9'
			RETLW	'3'
			RETLW	'L'
			RETLW	'C'
			RETLW	'4'
			RETLW	'6'
#else
			RETLW	'B'
			RETLW	'R'
			RETLW	'9'
			RETLW	'0'
			RETLW	'4'
			RETLW	'0'
#endif
			RETLW	' '
			RETLW	't'
			RETLW	'o'
			RETLW	' '
			RETLW	'2'
			RETLW	'5'
			RETLW	'2'
			RETLW	'5'
			RETLW	'6'
			RETLW	_CR
			RETLW	_LF
			RETLW	'4'
			RETLW	'-'
			RETLW	'C'
			RETLW	'o'
			RETLW	'p'
			RETLW	'y'
			RETLW	' '
			RETLW	'2'
			RETLW	'5'
			RETLW	'2'
			RETLW	'5'
			RETLW	'6'
			RETLW	'('
#if AT93LC46
			RETLW	'1'
#else
			RETLW	'4'
#endif
			RETLW	'K'
			RETLW	')'
			RETLW	't'
			RETLW	'o'
			RETLW	' '
#if AT93LC46
			RETLW	'9'
			RETLW	'3'
			RETLW	'L'
			RETLW	'C'
			RETLW	'4'
			RETLW	'6'
#else
			RETLW	'B'
			RETLW	'R'
			RETLW	'9'
			RETLW	'0'
			RETLW	'4'
			RETLW	'0'
#endif
			RETLW	_CR
			RETLW	_LF
			RETLW	'5'
			RETLW	'-'
			RETLW	'E'
			RETLW	'r'
			RETLW	'a'
			RETLW	's'
			RETLW	'e'
			RETLW	' '
			RETLW	'2'
			RETLW	'5'
			RETLW	'2'
			RETLW	'5'
			RETLW	'6'
			RETLW	_CR
			RETLW	_LF
			RETLW	'6'
			RETLW	'-'
			RETLW	'E'
			RETLW	'r'
			RETLW	'a'
			RETLW	's'
			RETLW	'e'
			RETLW	' '
#if AT93LC46
			RETLW	'9'
			RETLW	'3'
			RETLW	'L'
			RETLW	'C'
			RETLW	'4'
			RETLW	'6'
#else
			RETLW	'B'
			RETLW	'R'
			RETLW	'9'
			RETLW	'0'
			RETLW	'4'
			RETLW	'0'
#endif
			RETLW	_CR
			RETLW	_LF
_MenuMessageLength	EQU	$-MenuMessage

;--------------------------------------------------------------------
ItemMessage01:
			RETLW	_CR
			RETLW	_LF
			RETLW	'E'
			RETLW	'n'
			RETLW	't'
			RETLW	'e'
			RETLW	'r'
			RETLW	' '
			RETLW	'a'
			RETLW	'r'
			RETLW	'e'
			RETLW	'a'
			RETLW	' '
			RETLW	'n'
			RETLW	'u'
			RETLW	'm'
			RETLW	'b'
			RETLW	'e'
			RETLW	'r'
			RETLW	' '
			RETLW	'('
			RETLW	'0'
			RETLW	'0'
			RETLW	'.'
			RETLW	'.'
			RETLW	'6'
			RETLW	'3'
			RETLW	')'
			RETLW	':'
			RETLW	' '
_ItemMessage01_Length	EQU	$-ItemMessage01

;--------------------------------------------------------------------
WrireErrorMessage:
			RETLW	_CR
			RETLW	_LF
			RETLW	'W'
			RETLW	'r'
			RETLW	'i'
			RETLW	't'
			RETLW	'e'
			RETLW	' '
			RETLW	'E'
			RETLW	'r'
			RETLW	'r'
			RETLW	'o'
			RETLW	'r'
			RETLW	_CR
			RETLW	_LF
_WrireErrorMessageLength	EQU	$-WrireErrorMessage

;--------------------------------------------------------------------
ShowMenu:
			MOVLW	HIGH	MenuMessage
			MOVWF	DataSetAddrH
			MOVLW	LOW	MenuMessage
			MOVWF	DataSetAddrL
			MOVLW	_MenuMessageLength
			MOVWF	DataSetLength

			CALL	SendDataSerial
			RETURN

;--------------------------------------------------------------------
ShowMenuItem01:
			MOVLW	HIGH	ItemMessage01
			MOVWF	DataSetAddrH
			MOVLW	LOW	ItemMessage01
			MOVWF	DataSetAddrL
			MOVLW	_ItemMessage01_Length
			MOVWF	DataSetLength

			CALL	SendDataSerial
			RETURN

;--------------------------------------------------------------------
ShowWriteErrorMessage:
			MOVLW	HIGH	WrireErrorMessage
			MOVWF	DataSetAddrH
			MOVLW	LOW	WrireErrorMessage
			MOVWF	DataSetAddrL
			MOVLW	_WrireErrorMessageLength
			MOVWF	DataSetLength

			CALL	SendDataSerial
			RETURN

;--------------------------------------------------------------------
; in: DataSetAddrH, DataSetAddrL, DataSetLength
SendDataSerial:
			CLRF	ByteCounter	; pointer
SendDataSerial01:
; get data byte from program memory
			MOVF	ByteCounter,w
			CALL	GetDataByte
			CALL	T_SendChar

			INCF	ByteCounter,f
			INCF	ByteCounter,w
			SUBWF	DataSetLength,w
			BTFSC	STATUS,C
			GOTO	SendDataSerial01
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
			ADDLW	1
			MOVWF	PCLATH
			MOVF	Offset,w		
			MOVWF	PCL			; load computed offset in PCL

;--------------------------------------------------------------------
DelayLED:
; 250ms
			MOVLW	D'250'
			MOVWF	DelayTemp2
			GOTO	Delay100ms01
;--------------------------------------------------------------------
;Delay100ms:
;			MOVLW	D'1'
;			MOVWF	DelayTemp2
;			GOTO	Delay100ms01
;--------------------------------------------------------------------
;DelayRest1:
;			MOVLW	D'200'
;			MOVWF	DelayTemp2
;			GOTO	Delay100ms01
;DelayRest:
; 255ms
;			MOVLW	D'255'
;			MOVWF	DelayTemp2
Delay100ms01:
			GOTO	$+1
			GOTO	$+1
; Delay1ms
#if CLOCK==9216000
; =1000mks=2304 commands
; 2(call)+4+17+23*99+2(return)
			MOVLW	D'100'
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
#else
		ERROR
#endif
			DECFSZ	DelayTemp2,f
			GOTO	Delay100ms01
			RETURN
;--------------------------------------------------------------------
; AT25256 command set:
_WREN		EQU	B'00000110'
_RDSR		EQU	B'00000101'	; Read Status Register
_WRDI		EQU	B'00000100'	; Reset Write Enable Latch
_READ		EQU	B'00000011'
_WRITE		EQU	B'00000010'

;--------------------------------------------------------------------
; Copy data from BR9040 to AT25256 (4K=256x16=512 bytes only)
;
CopyEEtoER:
;			CLRF	ER_AddressH
; set initial address based on AreaNumber
; * 512
			MOVF	AreaNumber,w
			ADDWF	AreaNumber,w
			MOVWF	ER_AddressH

			CLRF	ER_AddressL

			CALL	ER_ResetClock
; init for BR9040
			CLRF	EE_AddressH
			CLRF	EE_AddressL
#if AT93LC46
; not used
#else
			CALL	EE_DisableWC
#endif
			CALL	EE_ResetClock
CopyEEtoER01:
			CALL	ReadWordFromEE
;xxxx
;# send data to terminal
;		MOVF	EE_DataH,w
;		MOVF	EE_DataL,w

; end of read BR9040
; writing H byte of BR9040

			MOVF	EE_DataH,w
			CALL	WriteByteToER
; increment address of 25256
			INCF	ER_AddressL,f
			BTFSC	STATUS,Z
			INCF	ER_AddressH,f

; writing L byte of BR9040
			MOVF	EE_DataL,w
			CALL	WriteByteToER
; WRITE verification BEGIN
#if VERIFY
; decrement address of 25256
			DECF	ER_AddressL,f
			MOVLW	0xFF
			SUBWF	ER_AddressL,w
			BTFSC	STATUS,Z
			DECF	ER_AddressH,f

; read 25256
			CALL	ReadByteFromER

			SUBWF	EE_DataH,w
			BTFSS	STATUS,Z
			GOTO	CopyEEtoER_Err	; H byte is not equal with 25256 contents

; increment address of 25256
			INCF	ER_AddressL,f
			BTFSC	STATUS,Z
			INCF	ER_AddressH,f

; read 25256
			CALL	ReadByteFromER

			SUBWF	EE_DataL,w
			BTFSS	STATUS,Z
			GOTO	CopyEEtoER_Err	; L byte is not equal with 25256 contents
			GOTO	CopyEEtoER_Ok	
CopyEEtoER_Err:
			CALL	ShowWriteErrorMessage
			GOTO	CopyEEtoER_Ret
CopyEEtoER_Ok:
#endif
; WRITE verification END
; increment address of 25256
			INCF	ER_AddressL,f
			BTFSC	STATUS,Z
			INCF	ER_AddressH,f

; check for address
; compare higher bytes
			MOVLW	HIGH	_EE_MaxAddress
			SUBWF	EE_AddressH,w
			BTFSS	STATUS,Z
			GOTO	CopyEEtoER02	; continue
; compare lower bytes
			MOVLW	LOW	_EE_MaxAddress
			SUBWF	EE_AddressL,w
			BTFSS	STATUS,Z
			GOTO	CopyEEtoER02	; continue
; maximum address has been reached
			GOTO	CopyEEtoER_Ret
; increment addresses
CopyEEtoER02:
			INCF	EE_AddressL,f
			BTFSC	STATUS,Z
			INCF	EE_AddressH,f

			GOTO	CopyEEtoER01	; continue to process next address
CopyEEtoER_Ret:
;	CALL	ER_DeselectChip
;	CALL	EE_DeselectChip

			RETURN

;--------------------------------------------------------------------
; Copy 25256(first 512 bytes) to BR9040
; 256x16=4098bit=512bytes
CopyERtoEE:
; init for 25256
;			CLRF	ER_AddressH
; set initial address based on AreaNumber
; * 512
			MOVF	AreaNumber,w
			ADDWF	AreaNumber,w
			MOVWF	ER_AddressH
			CLRF	ER_AddressL

			CALL	ER_ResetClock
; init for BR9040
			CLRF	EE_AddressH
			CLRF	EE_AddressL

#if AT93LC46
; not used
#else
			CALL	EE_DisableWC
#endif
			CALL	EE_ResetClock

			CALL	EE_EnableWrite
;
CopyERtoEE01:
; read H byte from 25256
			CALL	ReadByteFromER
			MOVWF	EE_DataH

; increment address of 25256
			INCF	ER_AddressL,f
			BTFSC	STATUS,Z
			INCF	ER_AddressH,f
; read L byte from 25256
			CALL	ReadByteFromER
			MOVWF	EE_DataL
; increment address of 25256
			INCF	ER_AddressL,f
			BTFSC	STATUS,Z
			INCF	ER_AddressH,f

			CALL	WriteWordToEE
#if VERIFY
			BTFSC	STATUS,Z
			GOTO	CopyERtoEE_Err
#endif
; VERIFY EE data BEGIN
#if VERIFY
			MOVF	EE_DataH,w
			MOVWF	EE_TempH
			MOVF	EE_DataL,w
			MOVWF	EE_TempL
			CALL	ReadWordFromEE
; verify H byte
			MOVF	EE_TempH,w
			SUBWF	EE_DataH,w
			BTFSS	STATUS,Z
			GOTO	CopyERtoEE_Err	; H byte is not equal with BR9040 contents
; verify L byte
			MOVF	EE_TempL,w
			SUBWF	EE_DataL,w
			BTFSS	STATUS,Z
			GOTO	CopyERtoEE_Err	; H byte is not equal with BR9040 contents
			GOTO	CopyERtoEE_Ok	
CopyERtoEE_Err:
			CALL	ShowWriteErrorMessage
			GOTO	CopyERtoEERet
CopyERtoEE_Ok:
#endif
; VERIFY EE data END

; check for address
; compare higher bytes
			MOVLW	HIGH	_EE_MaxAddress
			SUBWF	EE_AddressH,w
			BTFSS	STATUS,Z
			GOTO	CopyERtoEE02
; compare lower bytes
			MOVLW	LOW	_EE_MaxAddress
			SUBWF	EE_AddressL,w
			BTFSS	STATUS,Z
			GOTO	CopyERtoEE02
; maximum address has been reached
			GOTO	CopyERtoEERet
; increment address of BR9040
CopyERtoEE02:
			INCF	EE_AddressL,f
			BTFSC	STATUS,Z
			INCF	EE_AddressH,f
			GOTO	CopyERtoEE01	; continue to process next address
CopyERtoEERet:
;	CALL	EE_DeselectChip
			RETURN

;--------------------------------------------------------------------
; AT25256 EEPROM Erase All Data (fill with 0xFF)
ER_EraseAllData:
			CLRF	ER_AddressH
			CLRF	ER_AddressL

			CALL	ER_ResetClock
ER_EraseAllData01:
			MOVLW	0xFF
			CALL	WriteByteToER
; check for address
; compare higher bytes
			MOVLW	HIGH	_ER_MaxAddress
			SUBWF	ER_AddressH,w
			BTFSS	STATUS,Z
			GOTO	ER_EraseAllData02
; compare lower bytes
			MOVLW	LOW	_ER_MaxAddress
			SUBWF	ER_AddressL,w
			BTFSS	STATUS,Z
			GOTO	ER_EraseAllData02
; maximum address has been reached
			GOTO	ER_EraseAllDataRet
; increment address
ER_EraseAllData02:
			INCF	ER_AddressL,f
			BTFSC	STATUS,Z
			INCF	ER_AddressH,f
			GOTO	ER_EraseAllData01	; continue to process next address
ER_EraseAllDataRet:
;	CALL	ER_DeselectChip

			RETURN

;--------------------------------------------------------------------
; AT25256 EEPROM Read Status Register
; out: w=Status Register contents
_NOT_RDY	EQU	0x0		; Ready flag (1 if programming cycle in process)
ER_ReadStatusReg:
			CALL	ER_ResetClock
			CALL	ER_SelectChip

			MOVLW	_RDSR
			CALL	SendER_Command
			CALL	GetER_Data8
			CALL	ER_DeselectChip
			RETURN

;--------------------------------------------------------------------
; AT25256 EEPROM Read
; out: Data Sent to terminal
_ER_MaxAddress	EQU	0x7FFF
ER_ReadAllData:
			CLRF	ER_AddressH
			CLRF	ER_AddressL

			CALL	ER_ResetClock
ER_ReadAllData01:
			CALL	ReadByteFromER
			CALL	T_SendChar
; check for address
; compare higher bytes
			MOVLW	HIGH	_ER_MaxAddress
			SUBWF	ER_AddressH,w
			BTFSS	STATUS,Z
			GOTO	ER_ReadAllData02
; compare lower bytes
			MOVLW	LOW	_ER_MaxAddress
			SUBWF	ER_AddressL,w
			BTFSS	STATUS,Z
			GOTO	ER_ReadAllData02
; maximum address has been reached
			GOTO	ER_ReadAllDataRet
; increment address
ER_ReadAllData02:
			INCF	ER_AddressL,f
			BTFSC	STATUS,Z
			INCF	ER_AddressH,f
			GOTO	ER_ReadAllData01	; continue to process next address
ER_ReadAllDataRet:
;	CALL	ER_DeselectChip
			RETURN

;--------------------------------------------------------------------
; read byte from 25256
; in: ER_AddressH, ER_AddressL
; out: w
ReadByteFromER:
			CALL	ER_SelectChip
			MOVLW	_READ
			CALL	SendER_Command
; send 16-bit (15 are valid) of address
			MOVF	ER_AddressH,w
			CALL	SendER_Command
			MOVF	ER_AddressL,w
			CALL	SendER_Command

			CALL	GetER_Data8
			CALL	ER_DeselectChip
; remember the result
			RETURN

;--------------------------------------------------------------------
; Write byte to 25256
; in: ER_AddressH, ER_AddressL
; in: W=data
; out: Zero flag is set if timeout (write error)
WriteByteToER:
			MOVWF	ER_Data
; enable write
			CALL	ER_SelectChip
			MOVLW	_WREN
			CALL	SendER_Command
			CALL	ER_DeselectChip

			CALL	ER_SelectChip
			MOVLW	_WRITE
			CALL	SendER_Command
; send 16-bit (15 are valid) of address
			MOVF	ER_AddressH,w
			CALL	SendER_Command
			MOVF	ER_AddressL,w
			CALL	SendER_Command

; send data to fill
			MOVF	ER_Data,w
			CALL	SendER_Command
			CALL	ER_DeselectChip
; check write complete flag
			CALL	SetWriteTimeout
			CALL	ClearElapsedTime
ER_EraseAllData01a:
			CALL	ER_ReadStatusReg
			ANDLW	1<<_NOT_RDY
			BTFSC	STATUS,Z
			GOTO	ER_EraseAllData01b
; write in process
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z
			GOTO	ER_EraseAllData01a
; In ElapsedTime>Timeout then we're here
; Write error
			GOTO	WriteByteToER_Err
; write completed
ER_EraseAllData01b:
; reset sero flag - result os OK
			MOVLW	0x01
			IORLW	0x00			
			RETURN
WriteByteToER_Err:
; set zero flag
			ANDLW	0x00
			RETURN

;--------------------------------------------------------------------
SendER_Command:
			MOVWF	ER_Command
			MOVLW	0x08
			MOVWF	ByteCounter
SendER_Cmd01:
			BTFSS	ER_Command,7
			CALL	ER_ResetData
			BTFSC	ER_Command,7
			CALL	ER_SetData
			RLF	ER_Command,f
			CALL	ER_SetClock
			CALL	ER_ResetClock
			DECFSZ	ByteCounter,f
			GOTO	SendER_Cmd01
			RETURN

;--------------------------------------------------------------------
; out: W=Data
GetER_Data8:
			CLRF	ER_Data
			MOVLW	0x08
			MOVWF	ByteCounter
GetER_Data8a:
			BCF	STATUS,C
			RLF	ER_Data,f

			BTFSC	PORTA,_ER_SO	; 
			BSF	ER_Data,0

			CALL	ER_SetClock
			CALL	ER_ResetClock
			DECFSZ	ByteCounter,f
			GOTO	GetER_Data8a
			MOVF	ER_Data,w
			RETURN

;====================================================================
; Pin voltage procedures for AT25256 EEPROM
;--------------------------------------------------------------------
ER_SelectChip:
			BCF	RAMportA,_ER_NOT_CS
			GOTO	UpdatePortA
;--------------------------------------------------------------------
ER_DeselectChip:
			BSF	RAMportA,_ER_NOT_CS
			GOTO	UpdatePortA
;--------------------------------------------------------------------
ER_SetData:
			BSF	RAMportB,_ER_SI
			GOTO	UpdatePortB
;--------------------------------------------------------------------
ER_ResetData:
			BCF	RAMportB,_ER_SI
			GOTO	UpdatePortB
;--------------------------------------------------------------------
ER_SetClock:
			BSF	RAMportB,_ER_SCK
			GOTO	UpdatePortB
;--------------------------------------------------------------------
ER_ResetClock:
			BCF	RAMportB,_ER_SCK
			GOTO	UpdatePortB
;--------------------------------------------------------------------

#if AT93LC46
;--------------------------------------------------------------------
; AT93LC46 command set (only bits 7,6,5 are valid):
_EE_READ		EQU	B'11000000'
_EE_EWEN		EQU	B'10000000'	;
; and 2 highest bits of the adress should be '1'

_EE_ERASE		EQU	B'11100000'	;
_EE_WRITE		EQU	B'10100000'	; Erase/Write Enabled

_EE_EWDS		EQU	B'10100000'	; Erase/Write Disable
; and 2 highest bits of the adress should be '0'

#else
;--------------------------------------------------------------------
; BR9040 command set:
_EE_READ		EQU	B'10101000'
_EE_WRITE		EQU	B'10100100'	;
_EE_EWEN		EQU	B'10100011'	; Erase/Write Enabled
_EE_EWDS		EQU	B'10100000'	; Erase/Write Disable
#endif
;--------------------------------------------------------------------
#if AT93LC46
; AT93LC46 EEPROM Read
; 64x16=1024bit=128bytes
; out: Data Sent to terminal
_EE_MaxAddress	EQU	0x03F	; length in words (16 bits)
#else
; BR9040 EEPROM Read
; 256x16=4096bit=512bytes
; out: Data Sent to terminal
;_EE_MaxAddress	EQU	0x0FF	; length in words (16 bits)
; for BR9080
_EE_MaxAddress	EQU	0x1FF	; length in words (16 bits)
#endif
EE_ReadAllData:
			CLRF	EE_AddressH
			CLRF	EE_AddressL

#if AT93LC46
; not used
#else
			CALL	EE_DisableWC
#endif

			CALL	EE_ResetClock
EE_ReadAllData01:
			CALL	ReadWordFromEE
; send data to terminal
			MOVF	EE_DataH,w
			CALL	T_SendChar
			MOVF	EE_DataL,w
			CALL	T_SendChar
; check for address
; compare higher bytes
			MOVLW	HIGH	_EE_MaxAddress
			SUBWF	EE_AddressH,w
			BTFSS	STATUS,Z
			GOTO	EE_ReadAllData02
; compare lower bytes
			MOVLW	LOW	_EE_MaxAddress
			SUBWF	EE_AddressL,w
			BTFSS	STATUS,Z
			GOTO	EE_ReadAllData02
; maximum address has been reached
			GOTO	EE_ReadAllDataRet
; increment address
EE_ReadAllData02:
			INCF	EE_AddressL,f
			BTFSC	STATUS,Z
			INCF	EE_AddressH,f
			GOTO	EE_ReadAllData01	; continue to process next address
EE_ReadAllDataRet:
;	CALL	EE_DeselectChip
			RETURN

;--------------------------------------------------------------------
; BR9040 EEPROM Erase All Data
; 256x16=4098bit=512bytes
EE_EraseAllData:
			CLRF	EE_AddressH
			CLRF	EE_AddressL

#if AT93LC46
; not used
#else
			CALL	EE_DisableWC
#endif
			CALL	EE_ResetClock

; Enable Write
			CALL	EE_EnableWrite
;
EE_EraseAllData01:
			MOVLW	0xFF
			MOVWF	EE_DataH
			MOVWF	EE_DataL
			CALL	WriteWordToEE
			BTFSC	STATUS,Z
			GOTO	EE_EraseAllData_Err

; check for address
; compare higher bytes
			MOVLW	HIGH	_EE_MaxAddress
			SUBWF	EE_AddressH,w
			BTFSS	STATUS,Z
			GOTO	EE_EraseAllData02
; compare lower bytes
			MOVLW	LOW	_EE_MaxAddress
			SUBWF	EE_AddressL,w
			BTFSS	STATUS,Z
			GOTO	EE_EraseAllData02
; maximum address has been reached
			GOTO	EE_EraseAllDataRet
; increment address
EE_EraseAllData02:
			INCF	EE_AddressL,f
			BTFSC	STATUS,Z
			INCF	EE_AddressH,f
			GOTO	EE_EraseAllData01	; continue to process next address
EE_EraseAllDataRet:
;	CALL	EE_DeselectChip
			RETURN
EE_EraseAllData_Err:
			CALL	ShowWriteErrorMessage
			RETURN

;#if AT93LC46
;--------------------------------------------------------------------
; Write data to AT93LC46
; in: Address: EE_AddressH(not used), EE_AddressL
; in: Data: EE_DataH, EE_DataL
; out: Zero flag is set if timeout (write error)
;WriteWordToEE:
; $$$
;#else
;--------------------------------------------------------------------
; Write data to BR9040 (9080)
; in: Address: EE_AddressH, EE_AddressL
; in: Data: EE_DataH, EE_DataL
; out: Zero flag is set if timeout (write error)
WriteWordToEE:
			CALL	EE_SelectChip
#if AT93LC46
; not used
#else
			CALL	EE_EnableWC
#endif
			MOVLW	_EE_WRITE
			CALL	SendEE_Command80
; send 8-bit (8 bits are valid) of address
;		MOVF	EE_AddressH,w
;		CALL	SendEE_Address
			MOVF	EE_AddressL,w
			CALL	SendEE_Address

; send bit 8 of address (9080 only)
		BTFSS	EE_AddressH,0
		CALL	EE_ResetData
		BTFSC	EE_AddressH,0
		CALL	EE_SetData
		CALL	EE_SetClock
		CALL	EE_ResetClock

; send data L
			MOVF	EE_DataL,w
			CALL	SendEE_Data
; send data H
			MOVF	EE_DataH,w
			CALL	SendEE_Data

			CALL	SetWriteTimeout
			CALL	ClearElapsedTime
#if AT93LC46
; required for AT93LC46 to get status
			CALL	EE_DeselectChip
			CALL	EE_SelectChip
#endif
; Wait for write to complete
WriteWordToEE01a:
			CALL	GetEE_State
			BTFSS	STATUS,Z
			GOTO	WriteWordToEE01b
; write in process
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z
			GOTO	WriteWordToEE01a
; In ElapsedTime>Timeout then we're here
; Write error
			GOTO	WriteWordToEE_Err
; write completed
WriteWordToEE01b:

#if AT93LC46
; not used
#else
			CALL	EE_DisableWC
#endif

			CALL	EE_DeselectChip
;#endif
; result is OK
			MOVLW	0x01	; reset zero flag
			IORLW	0x00
			RETURN
WriteWordToEE_Err:
			ANDLW	0x00
			RETURN

#if AT93LC46
EE_EnableWrite:
; Enable Write for AT93LC46
			CALL	EE_SelectChip
			MOVLW	_EE_EWEN
			CALL	SendEE_Command80
; required to complete cycle (no valid data to read)
			MOVLW	B'00110000'	
			CALL	SendEE_Address
			CALL	EE_DeselectChip
#else
;--------------------------------------------------------------------
EE_EnableWrite:
; Enable Write for BR9040
			CALL	EE_SelectChip
			MOVLW	_EE_EWEN
			CALL	SendEE_Command
; required to complete cycle (no valid data to read)
			CALL	GetEE_Data16
			CALL	EE_DeselectChip
#endif
			RETURN

;--------------------------------------------------------------------
; in: EE_AddressH, EE_AddressL
; out: EE_DataH, EE_DataL
ReadWordFromEE:
			CALL	EE_SelectChip
			MOVLW	_EE_READ
			CALL	SendEE_Command80
; send 8-bit (8 bits are valid) of address
;		MOVF	EE_AddressH,w
;		CALL	SendEE_Address

			MOVF	EE_AddressL,w
			CALL	SendEE_Address

; send bit 8 of address (9080 only)
		BTFSS	EE_AddressH,0
		CALL	EE_ResetData
		BTFSC	EE_AddressH,0
		CALL	EE_SetData
		CALL	EE_SetClock
		CALL	EE_ResetClock


			CALL	GetEE_Data16
			CALL	EE_DeselectChip
			RETURN

;--------------------------------------------------------------------
; in: W=data
; all 8 bits are to be sent as:
; 7 6 5 4 3 2 1 0
SendEE_Data:
			MOVWF	EE_Command
			MOVLW	0x08
			MOVWF	ByteCounter
			GOTO	SendEE_Cmd01

;--------------------------------------------------------------------
; in: W=command
#if AT93LC46
; 3 bits are to be sent as:
; 7 6 5
#else
; all 8 bits are to be sent as:
; 7 6 5 4 3 2 1 0
#endif
SendEE_Command:
			MOVWF	EE_Command
#if AT93LC46
			MOVLW	0x03
#else
			MOVLW	0x08
#endif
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
; in: W=command
; all 8 bits are to be sent as:
; 7 6 5 4 3 2 1 0
SendEE_Command80:
			MOVWF	EE_Command
			MOVLW	0x07

			MOVWF	ByteCounter
SendEE_Cmd01a:
			BTFSS	EE_Command,7
			CALL	EE_ResetData
			BTFSC	EE_Command,7
			CALL	EE_SetData
			RLF	EE_Command,f
			CALL	EE_SetClock
			CALL	EE_ResetClock
			DECFSZ	ByteCounter,f
			GOTO	SendEE_Cmd01a
			RETURN

;--------------------------------------------------------------------
SendEE_Address:
			MOVWF	EE_Command
#if AT93LC46
			MOVLW	0x06
#else
			MOVLW	0x08
#endif
			MOVWF	ByteCounter
SendEE_Addr01:
#if AT93LC46
			BTFSS	EE_Command,5
#else
			BTFSS	EE_Command,0
#endif
			CALL	EE_ResetData
#if AT93LC46
			BTFSC	EE_Command,5
#else
			BTFSC	EE_Command,0
#endif
			CALL	EE_SetData
#if AT93LC46
			RLF	EE_Command,f
#else
			RRF	EE_Command,f
#endif
			CALL	EE_SetClock
			CALL	EE_ResetClock
			DECFSZ	ByteCounter,f
			GOTO	SendEE_Addr01
			RETURN

;--------------------------------------------------------------------
; out: EE_DataH, EE_DataL
GetEE_Data16:
; get bits 0..7
			CLRF	EE_DataL
			MOVLW	0x08
			MOVWF	ByteCounter
GetEE_Data16a:
			BCF	STATUS,C
			RLF	EE_DataL,f

			CALL	EE_SetClock
			CALL	EE_ResetClock

			BTFSC	PORTB,_EE_DO	; 
			BSF	EE_DataL,0

			DECFSZ	ByteCounter,f
			GOTO	GetEE_Data16a

; get bits 8..15
			CLRF	EE_DataH
			MOVLW	0x08
			MOVWF	ByteCounter
GetEE_Data16b:
			BCF	STATUS,C
			RLF	EE_DataH,f

			CALL	EE_SetClock
			CALL	EE_ResetClock

			BTFSC	PORTB,_EE_DO	; 
			BSF	EE_DataH,0

			DECFSZ	ByteCounter,f
			GOTO	GetEE_Data16b
			RETURN

;--------------------------------------------------------------------
; Maximum allowed time to write to EEPROM
_WriteTimeout		EQU	0xFFFF

;--------------------------------------------------------------------
ClearElapsedTime:
			CLRF	ElapsedTimeH
			CLRF	ElapsedTimeL
			RETURN

;--------------------------------------------------------------------
SetWriteTimeout:
			MOVLW	HIGH	_WriteTimeout
			MOVWF	TimeoutH
			MOVLW	LOW	_WriteTimeout
			MOVWF	TimeoutL
			RETURN
;--------------------------------------------------------------------
IncElapsedTime:
			INCFSZ	ElapsedTimeL,f
			GOTO	IE0
			INCF	ElapsedTimeH,f
IE0:
			RETLW	0x00

;--------------------------------------------------------------------
TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare higher bytes
			MOVF	TimeoutH,W		;
			SUBWF	ElapsedTimeH,w		;W:=ElapsedTimeH-nn
			BTFSS	STATUS,Z
			GOTO	Cmpr_notz
; Compare lower bytes
			MOVF	TimeoutL,W		;
			SUBWF	ElapsedTimeL,w		;W:=ElapsedTimeL-nn
Cmpr_notz:
			BTFSS	STATUS,C		;C=0 of (-) ElapsedTimeL<SpecifiedTimeL
			GOTO	TE_Exit
; If ElapsedTime>Timeout Value then we're here
Timeout:
			ANDLW	0x00		; set zero flag
			RETLW	0x00
TE_Exit:
			MOVLW	0x01
			IORLW	0x00		; reset zero flag
			RETLW	0x01			; Timeout hasn't been reached


#if AT93LC46
;--------------------------------------------------------------------
; Get AT93LC46 state
; out:
; W=0x01  - device is READY
; W=0x00  - device is BUSY
GetEE_State:
			MOVLW	0x00
			BTFSC	PORTB,_EE_DO	; 
			ADDLW	0x01
			IORLW	0x00		; update zero flag
#else
;--------------------------------------------------------------------
; Get BR9040 state
; out:
; W=0x01  - device is READY
; W=0x00  - device is BUSY
GetEE_State:
			MOVLW	0x00
			BTFSC	PORTB,_EE_RDY	; 
			ADDLW	0x01
			IORLW	0x00		; update zero flag
#endif
			RETURN

;====================================================================
#if AT93LC46
; Pin voltage procedures for ATMEL AT93LC46 EEPROM
#else
; Pin voltage procedures for ROHM BR9040 EEPROM
#endif
;--------------------------------------------------------------------
EE_SelectChip:
#if AT93LC46
			BSF	RAMportB,_EE_CS
#else
			BCF	RAMportB,_EE_NOT_CS
#endif
			GOTO	UpdatePortB
;--------------------------------------------------------------------
EE_DeselectChip:
#if AT93LC46
			BCF	RAMportB,_EE_CS
#else
			BSF	RAMportB,_EE_NOT_CS
#endif
			GOTO	UpdatePortB
;--------------------------------------------------------------------
EE_SetData:
			BSF	RAMportB,_EE_DI
			GOTO	UpdatePortB
;--------------------------------------------------------------------
EE_ResetData:
			BCF	RAMportB,_EE_DI
			GOTO	UpdatePortB
;--------------------------------------------------------------------
EE_SetClock:
#if AT93LC46
			BSF	RAMportB,_EE_SK
#else
			BCF	RAMportB,_EE_NOT_SK
#endif
			GOTO	UpdatePortB

;--------------------------------------------------------------------
EE_ResetClock:
#if AT93LC46
			BCF	RAMportB,_EE_SK
#else
			BSF	RAMportB,_EE_NOT_SK
#endif
			GOTO	UpdatePortB
;--------------------------------------------------------------------
#if AT93LC46
; not used
#else
EE_EnableWC:
			BCF	RAMportB,_EE_NOT_WC
			GOTO	UpdatePortB
;--------------------------------------------------------------------
EE_DisableWC:
			BSF	RAMportB,_EE_NOT_WC
			GOTO	UpdatePortB
#endif
;--------------------------------------------------------------------

			END
