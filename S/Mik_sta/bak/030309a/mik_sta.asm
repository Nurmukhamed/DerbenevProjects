; Date: 2003-0309
;------- Project 'Mikohn data static display (LED 7-segment)' -------
; Status: initial

#define DEBUG	0
#define CLOCK D'9216000'

#define PIC16F628	1

; settings only for PC terminal
#define PARITY	0

; 0 is for HIN202 (MAX232)
#define T_TX_INVERTED	0
#define T_RX_INVERTED	0

#define PARITY422	0
#define T_RX422_INVERTED	0

#define	TEST_MODE	0

		TITLE	"PROJECT"
		LIST P=16F628
#include <p16f628.inc>        ; processor specific variable definitions
	__CONFIG _CP_ALL & _WDT_OFF & _BODEN_OFF & _PWRTE_ON & _HS_OSC & _MCLRE_OFF & _LVP_OFF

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

#if 0
		CALL	T_GetChar
		CALL	GreenLEDon
		CALL	T_SendChar
		MOVLW	' '
		CALL	T_SendChar
		CALL	GreenLEDoff
#endif
			CALL	Init
;--------------------------------------------------------------------
MainCycle:
			CLRWDT
#if !TEST_MODE
MainCycle01:
			CALL	GetMikohnData
			BTFSC	Flag,_DataError
			GOTO	MainCycle01
			CALL	VerifyMikohnData
			BTFSC	Flag,_DataError
			GOTO	MainCycle01
#endif
		CALL	GreenLEDon
			CALL	SendDataToDisplay
			CALL	Delay1s
		CALL	GreenLEDoff
#if TEST_MODE
			CALL	IncDataAreaBCD
#endif
			CALL	Delay1s
			GOTO	MainCycle

;--------------------------------------------------------------------
; send data to P5x7m01 hardware project
; in: DataArea
; length: _DataAreaLength
SendDigitalData:
			CALL	GreenLEDon
; reset data line
			BCF	PORTB,_PDAT
; wait for HIGH _PCLK
SendDigitalData01:
			BTFSC	PORTB,_PCLK
			GOTO	SendDigitalData02
;
			GOTO	SendDigitalData01
SendDigitalData02:
; set _PDAT
			BSF	PORTB,_PDAT
; wait for low _PCLK
SendDigitalData03:
			BTFSS	PORTB,_PCLK
			GOTO	SendDigitalData04
;
			GOTO	SendDigitalData03
SendDigitalData04:
			MOVLW	DataArea
			MOVWF	FSR
			MOVLW	_DataAreaLength
			MOVWF	ByteCounter
; cycle
SendDigitalDataC:
; wait for low-to-high on _PCLK
SendDigitalData05_0:
			BTFSC	PORTB,_PCLK
			GOTO	SendDigitalData05h_0
;
			GOTO	SendDigitalData05_0
SendDigitalData05h_0:
; prepare data
			BTFSS	INDF,0
			BCF	PORTB,_PDAT
			BTFSC	INDF,0
			BSF	PORTB,_PDAT
; wait for high-to-low on _PCLK
SendDigitalData05a_0:
			BTFSS	PORTB,_PCLK
			GOTO	SendDigitalData05l_0
;
			GOTO	SendDigitalData05a_0
SendDigitalData05l_0:
; wait for low-to-high on _PCLK
SendDigitalData05_1:
			BTFSC	PORTB,_PCLK
			GOTO	SendDigitalData05h_1
;
			GOTO	SendDigitalData05_1
SendDigitalData05h_1:
; prepare data
			BTFSS	INDF,1
			BCF	PORTB,_PDAT
			BTFSC	INDF,1
			BSF	PORTB,_PDAT
; wait for high-to-low on _PCLK
SendDigitalData05a_1:
			BTFSS	PORTB,_PCLK
			GOTO	SendDigitalData05l_1
;
			GOTO	SendDigitalData05a_1
SendDigitalData05l_1:
; wait for low-to-high on _PCLK
SendDigitalData05_2:
			BTFSC	PORTB,_PCLK
			GOTO	SendDigitalData05h_2
;
			GOTO	SendDigitalData05_2
SendDigitalData05h_2:
; prepare data
			BTFSS	INDF,2
			BCF	PORTB,_PDAT
			BTFSC	INDF,2
			BSF	PORTB,_PDAT
; wait for high-to-low on _PCLK
SendDigitalData05a_2:
			BTFSS	PORTB,_PCLK
			GOTO	SendDigitalData05l_2
;
			GOTO	SendDigitalData05a_2
SendDigitalData05l_2:
; wait for low-to-high on _PCLK
SendDigitalData05_3:
			BTFSC	PORTB,_PCLK
			GOTO	SendDigitalData05h_3
;
			GOTO	SendDigitalData05_3
SendDigitalData05h_3:
; prepare data
			BTFSS	INDF,3
			BCF	PORTB,_PDAT
			BTFSC	INDF,3
			BSF	PORTB,_PDAT
; wait for high-to-low on _PCLK
SendDigitalData05a_3:
			BTFSS	PORTB,_PCLK
			GOTO	SendDigitalData05l_3
;
			GOTO	SendDigitalData05a_3
SendDigitalData05l_3:
; wait for low-to-high on _PCLK
SendDigitalData05_4:
			BTFSC	PORTB,_PCLK
			GOTO	SendDigitalData05h_4
;
			GOTO	SendDigitalData05_4
SendDigitalData05h_4:
; prepare data
			BTFSS	INDF,4
			BCF	PORTB,_PDAT
			BTFSC	INDF,4
			BSF	PORTB,_PDAT
; wait for high-to-low on _PCLK
SendDigitalData05a_4:
			BTFSS	PORTB,_PCLK
			GOTO	SendDigitalData05l_4
;
			GOTO	SendDigitalData05a_4
SendDigitalData05l_4:
; wait for low-to-high on _PCLK
SendDigitalData05_5:
			BTFSC	PORTB,_PCLK
			GOTO	SendDigitalData05h_5
;
			GOTO	SendDigitalData05_5
SendDigitalData05h_5:
; prepare data
			BTFSS	INDF,5
			BCF	PORTB,_PDAT
			BTFSC	INDF,5
			BSF	PORTB,_PDAT
; wait for high-to-low on _PCLK
SendDigitalData05a_5:
			BTFSS	PORTB,_PCLK
			GOTO	SendDigitalData05l_5
;
			GOTO	SendDigitalData05a_5
SendDigitalData05l_5:
; wait for low-to-high on _PCLK
SendDigitalData05_6:
			BTFSC	PORTB,_PCLK
			GOTO	SendDigitalData05h_6
;
			GOTO	SendDigitalData05_6
SendDigitalData05h_6:
; prepare data
			BTFSS	INDF,6
			BCF	PORTB,_PDAT
			BTFSC	INDF,6
			BSF	PORTB,_PDAT
; wait for high-to-low on _PCLK
SendDigitalData05a_6:
			BTFSS	PORTB,_PCLK
			GOTO	SendDigitalData05l_6
;
			GOTO	SendDigitalData05a_6
SendDigitalData05l_6:
; wait for low-to-high on _PCLK
SendDigitalData05_7:
			BTFSC	PORTB,_PCLK
			GOTO	SendDigitalData05h_7
;
			GOTO	SendDigitalData05_7
SendDigitalData05h_7:
; prepare data
			BTFSS	INDF,7
			BCF	PORTB,_PDAT
			BTFSC	INDF,7
			BSF	PORTB,_PDAT
; wait for high-to-low on _PCLK
SendDigitalData05a_7:
			BTFSS	PORTB,_PCLK
			GOTO	SendDigitalData05l_7
;
			GOTO	SendDigitalData05a_7
SendDigitalData05l_7:

			INCF	FSR,f
			DECFSZ	ByteCounter,f
			GOTO	SendDigitalDataC
;
			CALL	GreenLEDoff
			RETURN

;--------------------------------------------------------------------
SendDataToDisplay:
			MOVLW	'#'
			CALL	T_SendChar
; out: Flag,_TimeoutRS232
			CALL	T_GetChar
			BTFSC	Flag,_TimeoutRS232
			GOTO	SendDataToDisplayRet	; no response
; verify response
			SUBLW	_CR
			BTFSS	STATUS,Z
			GOTO	SendDataToDisplayRet	; incorrect response

			MOVLW	DataArea
			MOVWF	FSR
SendDataToDisplay01:
			MOVF	INDF,w
			CALL	T_SendChar
			INCF	FSR,f
			MOVLW	DataArea+_DataAreaLength
			SUBWF	FSR,w
			BTFSS	STATUS,Z
			GOTO	SendDataToDisplay01
SendDataToDisplayRet:
			RETURN
;--------------------------------------------------------------------
CriticalError:
			CALL	GreenLEDon
			CALL	Delay1s
			CALL	GreenLEDon
			CALL	Delay1s
			GOTO	Start
;			RETURN

;--------------------------------------------------------------------
GetMikohnData:
			BCF	Flag,_DataError
			CALL	T_GetChar422
			SUBLW	_Sig00
			BTFSS	STATUS,Z
			GOTO	GetMikohnDataSigErr

			CALL	T_GetChar422
			SUBLW	_Sig01
			BTFSS	STATUS,Z
			GOTO	GetMikohnDataSigErr

			CALL	T_GetChar422
			SUBLW	_Sig02
			BTFSS	STATUS,Z
			GOTO	GetMikohnDataSigErr

			CALL	T_GetChar422
			SUBLW	_Sig03
			BTFSS	STATUS,Z
			GOTO	GetMikohnDataSigErr

			CALL	T_GetChar422
			SUBLW	_Sig04
			BTFSS	STATUS,Z
			GOTO	GetMikohnDataSigErr

			CALL	T_GetChar422
			SUBLW	_Sig05
			BTFSS	STATUS,Z
			GOTO	GetMikohnDataSigErr

			CALL	T_GetChar422
			SUBLW	_Sig06
			BTFSS	STATUS,Z
			GOTO	GetMikohnDataSigErr

			CALL	T_GetChar422
			SUBLW	_Sig07
			BTFSS	STATUS,Z
			GOTO	GetMikohnDataSigErr

			CALL	T_GetChar422
			SUBLW	_Sig08
			BTFSS	STATUS,Z
			GOTO	GetMikohnDataSigErr

			CALL	T_GetChar422
			SUBLW	_Sig09
			BTFSS	STATUS,Z
			GOTO	GetMikohnDataSigErr

			CALL	T_GetChar422
			SUBLW	_Sig0A
			BTFSS	STATUS,Z
			GOTO	GetMikohnDataSigErr

			CALL	T_GetChar422
			SUBLW	0x00			; 
			BTFSS	STATUS,Z
			GOTO	GetMikohnDataErr

			CALL	T_GetChar422
			SUBLW	0x00			; 
			BTFSS	STATUS,Z
			GOTO	GetMikohnDataErr

			CALL	T_GetChar422
			MOVWF	DataArea+00
			CALL	T_GetChar422
			MOVWF	DataArea+01
			CALL	T_GetChar422
			MOVWF	DataArea+02
			CALL	T_GetChar422
			MOVWF	DataArea+03

			CALL	T_GetChar422
			CALL	T_GetChar422
			CALL	T_GetChar422
			CALL	T_GetChar422
			CALL	T_GetChar422
			CALL	T_GetChar422
			RETURN
GetMikohnDataSigErr:
GetMikohnDataErr:
			CLRF	DataArea+00
			CLRF	DataArea+01
			CLRF	DataArea+02
			CLRF	DataArea+03
			BSF	Flag,_DataError
			RETURN
;--------------------------------------------------------------------
VerifyMikohnData:
			BCF	Flag,_DataError
; 0
			SWAPF	DataArea+00,w
			ANDLW	0x0F
			CALL	VerifyDigit
			BTFSS	STATUS,Z
			GOTO	VerifyMikohnDataErr
			MOVF	DataArea+00,w
			ANDLW	0x0F
			CALL	VerifyDigit
			BTFSS	STATUS,Z
			GOTO	VerifyMikohnDataErr
; 1
			SWAPF	DataArea+01,w
			ANDLW	0x0F
			CALL	VerifyDigit
			BTFSS	STATUS,Z
			GOTO	VerifyMikohnDataErr
			MOVF	DataArea+01,w
			ANDLW	0x0F
			CALL	VerifyDigit
			BTFSS	STATUS,Z
			GOTO	VerifyMikohnDataErr
; 2
			SWAPF	DataArea+02,w
			ANDLW	0x0F
			CALL	VerifyDigit
			BTFSS	STATUS,Z
			GOTO	VerifyMikohnDataErr
			MOVF	DataArea+02,w
			ANDLW	0x0F
			CALL	VerifyDigit
			BTFSS	STATUS,Z
			GOTO	VerifyMikohnDataErr
; 3
			SWAPF	DataArea+03,w
			ANDLW	0x0F
			CALL	VerifyDigit
			BTFSS	STATUS,Z
			GOTO	VerifyMikohnDataErr
			MOVF	DataArea+03,w
			ANDLW	0x0F
			CALL	VerifyDigit
			BTFSS	STATUS,Z
			GOTO	VerifyMikohnDataErr

; ok
			RETURN
VerifyMikohnDataErr:
			BSF	Flag,_DataError
			RETURN

;--------------------------------------------------------------------
; out: zero flag is set if OK
VerifyDigit:
;			MOVWF	temp
			SUBLW	0x09
			BTFSS	STATUS,C
			GOTO	VerifyDigitErr
			ANDLW	0x00
			RETURN
VerifyDigitErr:
			BCF	STATUS,Z
			RETURN

;--------------------------------------------------------------------
IntHandle:
		CLRF	INTCON
		RETFIE

;--------------------------------------------------------------------
#if CLOCK==D'9216000'
; 23040 ~=192*120
#else
	ERROR "Unsupported clock speed"
#endif
Delay10ms:
			MOVLW	D'192'
			MOVWF	DelayVal01
Delay10ms01:
			MOVLW	D'11'
			MOVWF	DelayVal02
Delay10ms02:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			NOP
			DECFSZ	DelayVal02,f
			GOTO	Delay10ms02
			NOP
			GOTO	$+1
			GOTO	$+1
			DECFSZ	DelayVal01,f
			GOTO	Delay10ms01
			RETURN
;--------------------------------------------------------------------
Delay100ms:
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			CALL	Delay10ms
			RETURN

;--------------------------------------------------------------------
Delay1s:
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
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
		MOVLW	_Init_A
		MOVWF	PORTA	; TRISA		; Set data direction for PORTA
		MOVLW	_Init_B
		MOVWF	PORTB	; TRISB		; Set data direction for PORTB
		BCF	STATUS,RP0

		CLRF	PORTA		;
		CLRF	PORTB		;
		CLRF	RAMportA
		CLRF	RAMportB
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
; get character from RS422 serial port
; _RS422IN pin on PORTB
T_GetChar422:
; software implemented communication routines
; Wait for start pulse
; check RX line
T_SW_GetCharW_422:
#if T_RX422_INVERTED
			BTFSS	PORTB,_RS422IN
#else
			BTFSC	PORTB,_RS422IN
#endif
			GOTO	T_SW_GetCharW_422
;T_GetChar_:
#if PARITY422
			BSF	Flag,_Parity
#endif
			CLRF	RX_TempChar
			CALL	RS422_Delay
; check RX line
#if T_RX422_INVERTED
			BTFSS	PORTB,_RS422IN
#else
			BTFSC	PORTB,_RS422IN
#endif
			GOTO	T_RX422_Error
			CALL	RS422_Delay2R
; Get 8 bits
; 0
#if T_RX422_INVERTED
			BTFSS	PORTB,_RS422IN
#else
			BTFSC	PORTB,_RS422IN
#endif
			BSF	RX_TempChar,0
			CALL	RS422_Delay2R
; 1
#if T_RX422_INVERTED
			BTFSS	PORTB,_RS422IN
#else
			BTFSC	PORTB,_RS422IN
#endif
			BSF	RX_TempChar,1
			CALL	RS422_Delay2R
; 2
#if T_RX422_INVERTED
			BTFSS	PORTB,_RS422IN
#else
			BTFSC	PORTB,_RS422IN
#endif
			BSF	RX_TempChar,2
			CALL	RS422_Delay2R
; 3
#if T_RX422_INVERTED
			BTFSS	PORTB,_RS422IN
#else
			BTFSC	PORTB,_RS422IN
#endif
			BSF	RX_TempChar,3
			CALL	RS422_Delay2R
; 4
#if T_RX422_INVERTED
			BTFSS	PORTB,_RS422IN
#else
			BTFSC	PORTB,_RS422IN
#endif
			BSF	RX_TempChar,4
			CALL	RS422_Delay2R
; 5
#if T_RX422_INVERTED
			BTFSS	PORTB,_RS422IN
#else
			BTFSC	PORTB,_RS422IN
#endif
			BSF	RX_TempChar,5
			CALL	RS422_Delay2R
; 6
#if T_RX422_INVERTED
			BTFSS	PORTB,_RS422IN
#else
			BTFSC	PORTB,_RS422IN
#endif
			BSF	RX_TempChar,6
			CALL	RS422_Delay2R
; 7
#if T_RX422_INVERTED
			BTFSS	PORTB,_RS422IN
#else
			BTFSC	PORTB,_RS422IN
#endif
			BSF	RX_TempChar,7
			CALL	RS422_Delay2R

#if PARITY422
#if T_RX_INVERTED
			BTFSS	PORTB,_RS422IN
#else
			BTFSC	PORTB,_RS422IN
#endif
			BCF	Flag,_Parity
			CALL	RS422_Delay2R
#endif
; Check Stop bit - should be always 1
#if T_RX422_INVERTED
			BTFSC	PORTB,_RS422IN
#else
			BTFSS	PORTB,_RS422IN
#endif
			GOTO	T_RX422_Error

#if PARITY422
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
			GOTO	T_RX422_Error_
; do nothing
#endif
			MOVF	RX_TempChar,w
			GOTO	T_RX422_Ret
T_RX422_Error:
			MOVLW	0x00
T_RX422_Ret:
			RETURN

;--------------------------------------------------------------------
_WaitTime232		EQU	0xFFFF
; Controller to PC terminal communications
; get character from serial port
; _TRX pin on PORTB
; out: Flag,_TimeoutRS232
T_GetChar:
; software implemented communication routines
			MOVLW	HIGH	_WaitTime232
			MOVWF	TimeoutCounterH
			MOVLW	LOW	_WaitTime232
			MOVWF	TimeoutCounterL
; Wait for start pulse
; check RX line
T_SW_GetCharW_:
#if T_RX_INVERTED
			BTFSC	PORTB,_TRX
#else
			BTFSS	PORTB,_TRX
#endif
			GOTO	T_GetChar_
; check for timeout
			MOVF	TimeoutCounterH,w
			IORWF	TimeoutCounterL,w
			BTFSS	STATUS,Z
			GOTO	T_SW_GetCharW_01
; timeout
			BSF	Flag,_TimeoutRS232
			MOVLW	0x00
			RETURN
T_SW_GetCharW_01:
			DECF	TimeoutCounterL,f
			MOVLW	0xFF
			SUBWF	TimeoutCounterL,w
			BTFSS	STATUS,Z
			GOTO	T_SW_GetCharW_02
			DECF	TimeoutCounterH,f
T_SW_GetCharW_02:
			CLRWDT
			GOTO	T_SW_GetCharW_
T_GetChar_:
; clear timeout flag
			BCF	Flag,_TimeoutRS232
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

#if CLOCK==D'9216000'
; OK
#else
	Error "Different Clock Speed"
#endif
RS232_Delay:	; 114 commands here (incl. CALL)
;#if !DEBUG
; half period == 120 commands (9600) or 480 commands (2400)
			MOVLW	D'10'+D'36'	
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
#if CLOCK==D'9216000'
; OK
#else
	Error "Different Clock Speed"
#endif
RS422_Delay:	; 114 commands here (incl. CALL)
;#if !DEBUG
; half period == 120 commands
			MOVLW	.10
			MOVWF	temp
RS422_Delay01:
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			NOP		; 1
			DECFSZ	temp,f	; 3
			GOTO	RS422_Delay01	;
			NOP		;

			GOTO	$+1
			GOTO	$+1

			GOTO	$+1
			GOTO	$+1
;#endif
			RETURN

;--------------------------------------------------------------------
RS422_Delay2R:
			CALL	DelayN08
;--------------------------------------------------------------------
RS422_Delay2:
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
RS422_Delay2_01:
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			NOP		; 1
			DECFSZ	temp,f	; 3
			GOTO	RS422_Delay2_01	;
			NOP		;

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
; period == 240 commands ; 230 here (including CALL) (9600)
; 960 commands (2400)
			MOVLW	D'22'+D'72'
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


;--------------------------------------------------------------------
Init:
			CLRF	RAMportA
#if T_TX_INVERTED
			MOVLW	0x00	; (1<<_TX1)	;^
#else
			MOVLW	1<<_TTX
#endif
			MOVWF	RAMportB
; Clear DataArea
			MOVLW	DataArea
			MOVWF	FSR
Init01:
			CLRF	INDF
			INCF	FSR,f
			MOVLW	DataArea+_DataAreaLength
			SUBWF	FSR,w
			BTFSS	STATUS,Z
			GOTO	Init01
			RETURN

;--------------------------------------------------------------------
IncDataAreaBCD:
			MOVF	DataArea+03,w
			CALL	IncBCD
			MOVWF	DataArea+03
			SUBLW	0x00
			BTFSS	STATUS,Z
			GOTO	IncDataAreaBCD_Ret

			MOVF	DataArea+02,w
			CALL	IncBCD
			MOVWF	DataArea+02
			SUBLW	0x00
			BTFSS	STATUS,Z
			GOTO	IncDataAreaBCD_Ret

			MOVF	DataArea+01,w
			CALL	IncBCD
			MOVWF	DataArea+01
			SUBLW	0x00
			BTFSS	STATUS,Z
			GOTO	IncDataAreaBCD_Ret

			MOVF	DataArea+00,w
			CALL	IncBCD
			MOVWF	DataArea+00
			SUBLW	0x00
			BTFSS	STATUS,Z
			GOTO	IncDataAreaBCD_Ret
IncDataAreaBCD_Ret:
			RETURN

;--------------------------------------------------------------------
; increment W as BCD value
; Timing: 36 (including CALL)
IncBCD:
				MOVWF	temp
; check range
; L
				MOVLW	0x0F
				ANDWF	temp,w
				SUBLW	0x09
				BTFSS	STATUS,C
				GOTO	BCD_RangeError
; check H
				SWAPF	temp,w
				ANDLW	0x0F
				SUBLW	0x09
				BTFSS	STATUS,C
				GOTO	BCD_RangeError
; valid range (0..9)
				INCF	temp,f
				MOVLW	0x0F
				ANDWF	temp,w
				SUBLW	0x0A
				BTFSS	STATUS,Z
				GOTO	IncBCD_01
; overflow
				MOVLW	0xF0
				ANDWF	temp,f
				MOVLW	0x10
				ADDWF	temp,f
; check
				SWAPF	temp,w
				ANDLW	0x0F
				SUBLW	0x0A
				BTFSS	STATUS,Z
				GOTO	IncBCD_02
; overflow
				MOVLW	0x0F
				ANDWF	temp,f
				GOTO	IncBCD_03
IncBCD_01:
				NOP
				GOTO	$+1
				GOTO	$+1
				GOTO	$+1
				GOTO	$+1
				GOTO	$+1
				GOTO	IncBCD_Ret
IncBCD_02:
				NOP
				GOTO	$+1
IncBCD_03:
				NOP
IncBCD_Ret:
				MOVF	temp,w
				RETURN
;--------------------------------------------------------------------
BCD_RangeError:
				MOVLW	_BCD_RangeError
				GOTO	CriticalError

;--------------------------------------------------------------------
				END

