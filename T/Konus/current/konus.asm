; Date: 2003-0630
;------- Project '' -------
; Status: initial

#define CLOCK	D'4000000'
#define	PIC16F870	1
#define DEBUG	0


			TITLE	"PROJECT"

			LIST P=16F870
#include <p16f870.inc>        ; processor specific variable definitions
	__CONFIG _CP_ALL & _XT_OSC & _WDT_OFF & _DEBUG_OFF & _WRT_ENABLE_OFF & _CPD_OFF & _LVP_OFF & _BODEN_ON & _PWRTE_ON

#include		"ram.asm"
#include		"pins.asm"
#include		"const.asm"

			ORG	0000h

			GOTO	Start		; 0000
			NOP			; 0001
			NOP			; 0002
			NOP			; 0003
			GOTO	IntHandle	; 0004

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit

;--------------------------------------------------------------------
MainCycle:
			CLRWDT
			CALL	GetADC_Data
			CALL	CalculateResult
;	CALL	ShowHexResult
#if 0
; test
	MOVLW	0x00
	CALL	GetLED_Digit
	MOVWF	Digit0
	MOVLW	0x01
	CALL	GetLED_Digit
	MOVWF	Digit1
	MOVLW	0x02
	CALL	GetLED_Digit
	MOVWF	Digit2
	MOVLW	0x03
	CALL	GetLED_Digit
	MOVWF	Digit3
	MOVLW	0x04
	CALL	GetLED_Digit
	MOVWF	Digit4
#endif
			CALL	Delay
			GOTO	MainCycle
;--------------------------------------------------------------------
ShowHexResult:
			MOVLW	0x0F
			ANDWF	ADC_DataL,w
			CALL	GetLED_Digit
			MOVWF	Digit0
			SWAPF	ADC_DataL,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit1

			MOVLW	0x0F
			ANDWF	ADC_DataH,w
			CALL	GetLED_Digit
			MOVWF	Digit2
			SWAPF	ADC_DataH,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit3

			CALL	GetSym_Space
			MOVWF	Digit4

			RETURN
;--------------------------------------------------------------------
; in: ADC_DataH, ADC_DataL
CalculateResult:
; check range of ADC data
			MOVLW	0xFC
			ANDWF	ADC_DataH,w
			BTFSS	STATUS,Z
			GOTO	CalculateResultOutOfRange
; source data OK
#if 1
			CALL	EE_TableDecoding
	MOVF	TableDataH,w
	MOVWF	ADC_DataH
	MOVF	TableDataL,w
	MOVWF	ADC_DataL
			MOVLW	0xFF
			SUBWF	ADC_DataH,w
			BTFSS	STATUS,Z
			GOTO	OK_01
			MOVLW	0xFF
			SUBWF	ADC_DataL,w
			BTFSC	STATUS,Z
			GOTO	CalculateResultOutOfRange
OK_01:
;
#endif
			MOVF	ADC_DataH,w
			MOVWF	ResultH
			MOVF	ADC_DataL,w
			MOVWF	ResultL
			CALL	Bin2BCD
; range check
			MOVLW	0xF0
			ANDWF	bcd1,w
			BTFSS	STATUS,Z
			GOTO	CalculateResultOutOfRange
; update screen data
			MOVLW	0x0F
			ANDWF	bcd3,w
			CALL	GetLED_Digit
			MOVWF	Digit0
			SWAPF	bcd3,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit1

			MOVLW	0x0F
			ANDWF	bcd2,w
			CALL	GetLED_Digit
			MOVWF	Digit2
			SWAPF	bcd2,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit3

			MOVLW	0x0F
			ANDWF	bcd1,w
			CALL	GetLED_Digit
			MOVWF	Digit4
; remove leading zeroes
			MOVLW	0x00
			CALL	GetLED_Digit
			MOVWF	temp
; 4
			MOVF	temp,w
			SUBWF	Digit4,w
			BTFSS	STATUS,Z
			GOTO	rmz_Fin
; 
			CALL	GetSym_Space
			MOVWF	Digit4
; 3
			MOVF	temp,w
			SUBWF	Digit3,w
			BTFSS	STATUS,Z
			GOTO	rmz_Fin
;
			CALL	GetSym_Space
			MOVWF	Digit3
; 2
			MOVF	temp,w
			SUBWF	Digit2,w
			BTFSS	STATUS,Z
			GOTO	rmz_Fin
;
			CALL	GetSym_Space
			MOVWF	Digit2
; 1
			MOVF	temp,w
			SUBWF	Digit1,w
			BTFSS	STATUS,Z
			GOTO	rmz_Fin
;
			CALL	GetSym_Space
			MOVWF	Digit1
rmz_Fin:

			RETURN
CalculateResultOutOfRange:
			CALL	GetSym_Minus
			CALL	FillScreen
			RETURN

;--------------------------------------------------------------------
_DelayConst1		EQU	0x1800
Delay:
			MOVLW	HIGH	_DelayConst1
			MOVWF	DelayValH
			MOVLW	LOW	_DelayConst1
			MOVWF	DelayValL
Delay_01:
			CALL	RefreshScreen

			DECF	DelayValL,f
			MOVLW	0xFF
			SUBWF	DelayValL,w
			BTFSS	STATUS,Z
			GOTO	Delay_01
			DECF	DelayValH,f
			MOVLW	0xFF
			SUBWF	DelayValH,w
			BTFSS	STATUS,Z
			GOTO	Delay_01
DelayRet:
			RETURN

;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
_NumberOfSamples		EQU	D'16'
; out: ADC_DataH(MSB), ADC_DataL(MSB)
GetADC_Data:
			CLRF	ADC_DataH_temp
			CLRF	ADC_DataL_temp
			MOVLW	_NumberOfSamples
			MOVWF	SampleCounter
GetADC_Data01:
			CALL	GetADC_A0
			MOVF	ADC_DataS+0,w
			ADDWF	ADC_DataL_temp,f
			BTFSC	STATUS,C
			INCF	ADC_DataH_temp,f
			MOVF	ADC_DataS+1,w
			ADDWF	ADC_DataH_temp,f

			DECFSZ	SampleCounter,f
			GOTO	GetADC_Data01
#if _NumberOfSamples==D'16'
; result is /16
			SWAPF	ADC_DataL_temp,w
			ANDLW	0x0F
			MOVWF	ADC_DataL
			SWAPF	ADC_DataH_temp,w
			ANDLW	0xF0
			IORWF	ADC_DataL,f
;
			SWAPF	ADC_DataH_temp,w
			ANDLW	0x0F
			MOVWF	ADC_DataH
#else
	ERROR	"Unsupported value"
#endif
			RETURN

;--------------------------------------------------------------------
_ADC_Timeout		EQU	0xFFFF
; out: ADC_DataS+0(LSB), ADC_DataS+1(MSB)
GetADC_A0:
			BCF	PIR1,ADIF
;			MOVLW	(1<<ADON)		; OSC/2 - does not work correctly
;			MOVLW	(1<<ADON)|(1<<ADCS1)|(1<<ADCS0)	; RC - works ok
;			MOVLW	(1<<ADON)|(1<<ADCS1)	; OSC/32 - ok
			MOVLW	(1<<ADON)|(1<<ADCS0)	; OSC/8 - ok
			MOVWF	ADCON0
			GOTO	$+1
			BSF	ADCON0,GO
;
			MOVLW	HIGH	_ADC_Timeout
			MOVWF	ADC_CounterH
			MOVLW	LOW	_ADC_Timeout
			MOVWF	ADC_CounterL
GetADC_A0_01:
			BTFSS	ADCON0,NOT_DONE
			GOTO	GetADC_A0_02
;	can do something here while waiting
			DECF	ADC_CounterL,f
			MOVLW	0xFF
			SUBWF	ADC_CounterL,w
			BTFSC	STATUS,Z
			DECF	ADC_CounterL,f
			MOVF	ADC_CounterL,w
			IORWF	ADC_CounterH,w
			BTFSC	STATUS,Z
			GOTO	ADC_TimeoutError
			GOTO	GetADC_A0_01
GetADC_A0_02:
; get result
			MOVF	ADRESH,w
			MOVWF	ADC_DataS+1
			BSF	STATUS,RP0
			MOVF	ADRESL & 0x7F,w
			BCF	STATUS,RP0
			MOVWF	ADC_DataS+0
			RETURN

ADC_TimeoutError:
; clear result
	MOVLW   0x00
	MOVWF   ADC_DataS+0
	MOVWF   ADC_DataS+0
			MOVLW   _ADC_TimeoutError
			GOTO	CriticalError

;--------------------------------------------------------------------
RefreshScreen:
; 
	MOVLW	(1<<_ChargePump)
	XORWF	RAMportB,f

			CLRWDT
			INCF	RefreshCounter,f
			MOVLW	D'5'	; number of digits
			SUBWF	RefreshCounter,w
			BTFSC	STATUS,Z
			CLRF	RefreshCounter

			MOVF	RefreshCounter,w
			MOVWF	Offset
			SUBLW	D'5'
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
			GOTO	Refresh4
Refresh0:
			CALL	SelectNone
			GOTO	$+1
			MOVF	Digit0,w
			MOVWF	PORTC
			CALL	Select0
			RETURN
Refresh1:
			CALL	SelectNone
			GOTO	$+1
			MOVF	Digit1,w
			MOVWF	PORTC
			CALL	Select1
			RETURN
Refresh2:
			CALL	SelectNone
			GOTO	$+1
			MOVF	Digit2,w
			MOVWF	PORTC
			CALL	Select2
			RETURN
Refresh3:
			CALL	SelectNone
			GOTO	$+1
			MOVF	Digit3,w
			MOVWF	PORTC
			CALL	Select3
			RETURN
Refresh4:
			CALL	SelectNone
			GOTO	$+1
			MOVF	Digit4,w
			MOVWF	PORTC
			CALL	Select4
			RETURN


;--------------------------------------------------------------------
SelectNone:
			MOVLW	(1<<_NotSelect0)|(1<<_NotSelect1)|(1<<_NotSelect2)|(1<<_NotSelect3)|(1<<_NotSelect4)
			IORWF	RAMportB,f
			GOTO	UpdatePortB
Select0:
			MOVLW	(1<<_NotSelect1)|(1<<_NotSelect2)|(1<<_NotSelect3)|(1<<_NotSelect4)
			IORWF	RAMportB,f
			BCF	RAMportB,_NotSelect0
			GOTO	UpdatePortB
Select1:
			MOVLW	(1<<_NotSelect0)|(1<<_NotSelect2)|(1<<_NotSelect3)|(1<<_NotSelect4)
			IORWF	RAMportB,f
			BCF	RAMportB,_NotSelect1
			GOTO	UpdatePortB
Select2:
			MOVLW	(1<<_NotSelect0)|(1<<_NotSelect1)|(1<<_NotSelect3)|(1<<_NotSelect4)
			IORWF	RAMportB,f
			BCF	RAMportB,_NotSelect2
			GOTO	UpdatePortB
Select3:
			MOVLW	(1<<_NotSelect0)|(1<<_NotSelect1)|(1<<_NotSelect2)|(1<<_NotSelect4)
			IORWF	RAMportB,f
			BCF	RAMportB,_NotSelect3
			GOTO	UpdatePortB
Select4:
			MOVLW	(1<<_NotSelect0)|(1<<_NotSelect1)|(1<<_NotSelect2)|(1<<_NotSelect3)
			IORWF	RAMportB,f
			BCF	RAMportB,_NotSelect4
			GOTO	UpdatePortB

;--------------------------------------------------------------------
FillScreen:
			MOVWF	Digit4
			MOVWF	Digit3
			MOVWF	Digit2
			MOVWF	Digit1
			MOVWF	Digit0
			RETURN

;--------------------------------------------------------------------
; Binary to BCD converter

; in: ResultH, ResultL
; out: bcd1, bcd2, bvd3
; used RAM locations: bcd1, bcd2, bcd3, temp

Bin2BCD:
			movlw .16 
			movwf temp
			clrf bcd1
			clrf bcd2
			clrf bcd3
			GOTO	BIN2BCD_Start

adjdec:
			movlw 0x33
			addwf bcd1,f
			addwf bcd2,f
			addwf bcd3,f

			movlw 0x03
			btfss bcd1,3
			subwf bcd1,f
			btfss bcd2,3
			subwf bcd2,f
			btfss bcd3,3
			subwf bcd3,f

			movlw 0x30
			btfss bcd1,7
			subwf bcd1,f
			btfss bcd2,7
			subwf bcd2,f
			btfss bcd3,7
			subwf bcd3,f

BIN2BCD_Start:
			rlf ResultL,f
			rlf ResultH,f
			rlf bcd3,f
			rlf bcd2,f
			rlf bcd1,f
			decfsz temp,f
			goto adjdec

; we have BCD result in bcd1,bcd2,bcd3

			RETURN

;--------------------------------------------------------------------
; in: ADC_DataH, ADC_DataL
; out: TableDataH, TableDataL (binary)
EE_TableDecoding:
; $$$ check data range here
			MOVF	ADC_DataH,w
			MOVWF	EE_AddressH
			MOVF	ADC_DataL,w
			MOVWF	EE_AddressL
; Address*2
			BCF	STATUS,C
			RLF	EE_AddressL,f
			RLF	EE_AddressH,f

		CALL	SelectNone
			CALL	ReadByteFromEE
			MOVWF	TableDataL
			INCF	EE_AddressL,f
;		CALL	SelectNone
			CALL	ReadByteFromEE
			MOVWF	TableDataH
; convert BCD to binary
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
GetSym_A:		RETLW	B'01110111'		; A	0A
			RETLW	B'01111100'		; b	0B
GetSym_C:		RETLW	B'00111001'		; C	0C
GetSym_d:		RETLW	B'01011110'		; d	0D
			RETLW	B'01111001'		; e	0E
			RETLW	B'01110001'		; f	0F
GetSym_Space:		RETLW	B'00000000'		; ' '	10
GetSym_Minus:		RETLW	B'01000000'		; '-'	11
GetSym_Degree:		RETLW	B'01100011'		; 'o' (upper)	12
			RETLW	B'00111110'		; 'U'	13 Out of Range
LED_Table1_end:
_SpaceSign		EQU	10h			; ' '
_MinusSign		EQU	11h			; '-'
_O_Sign			EQU	12h			; 'o'
_U_Sign			EQU	13h			; 'U'

GetSym_L:		RETLW	B'00111000'		; L
GetSym_n:		RETLW	B'01010100'		; n
GetSym_c:		RETLW	B'01011000'		; c
GetSym_P:		RETLW	B'01110011'		; 'P'
GetSym_H:		RETLW	B'01110110'		; 'H'
GetSym_r:		RETLW	B'01010000'		; 'r'
GetSym_I:		RETLW	B'00110000'		; 'I'
GetSym_Y:		RETLW	B'01101110'		; 'Y'
GetSym_P_R:		RETLW	B'00110111'		; '¦'

;--------------------------------------------------------------------
CriticalError:
 
			MOVWF	ErrorCode
			MOVLW	0x0E
			CALL	GetLED_Digit
			MOVWF	Digit4
			CALL	GetSym_r
			MOVWF	Digit3
			MOVWF	Digit2
; display error code (hex)
			SWAPF	ErrorCode,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit1
			MOVF	ErrorCode,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit0			
CriticalError01:
			CLRWDT
			CALL	RefreshScreen
			GOTO	CriticalError01

;--------------------------------------------------------------------
#if CLOCK >D'4000000'
	ERROR	"Not supported clock"
#endif

#define EEPROM_24LC16	1
#define EE_SCL_PORT	PORTB
#define RAM_EE_SCL_PORT	RAMportB
#define EE_SDA_PORT	PORTB
#define RAM_EE_SDA_PORT	RAMportB

;--------------------------------------------------------------------
; 24LC16 command set:
_EE_WRITE		EQU	B'10100000'
_EE_READ		EQU	B'10100001'

; 8192bits/8=1024bytes
;_EE_MaxAddress	EQU	0xFF	; length in bytes
_EE_MaxAddress	EQU	0x3FF	; actually used only 8 bytes

;--------------------------------------------------------------------
SetDataDirPICtoEE:
; set data bit for OUT (from the PIC)
			BSF	STATUS,RP0	; select bank 1
			BCF	EE_SDA_PORT,_EE_SDA
			BCF	STATUS,RP0	; select bank 0
			RETURN

;--------------------------------------------------------------------
SetDataDirEEtoPIC:
; set data bit for IN (from the EE)
			BSF	STATUS,RP0	; select bank 1
			BSF	EE_SDA_PORT,_EE_SDA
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
#if CLOCK>D'4000000'
	ERROR	"Unsupported Clock value"
#endif
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			RETURN

;--------------------------------------------------------------------
; in: EE_AddressL, EE_AddressH
; out: EE_DataL
ReadByteFromEE:
			CALL	EE_Start	; start bit

		MOVF	EE_AddressH,w
		ADDWF	EE_AddressH,w
#if EEPROM_24LC16
			ANDLW	0x07<<1
#else
	ERROR	"Not supported"
#endif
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
#if EEPROM_24LC16
			ANDLW	0x07<<1
#else
	ERROR	"Not supported"
#endif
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
#if EEPROM_24LC16
		ANDLW	0x07<<1
#else
	ERROR	"Not supported"
#endif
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
#if EEPROM_24LC16
			ANDLW	0x07<<1
#else
	ERROR	"Not supported"
#endif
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
			BTFSS	EE_SDA_PORT,_EE_SDA
			BSF	Flag,_Success
			CALL	EE_ResetClock
			CALL	SetDataDirPICtoEE
			BTFSC	Flag,_Success
			GOTO	ReturnZero
CheckEE_AckNone:
			BCF	STATUS,Z	; reset zero flag
			RETLW	0x01
;--------------------------------------------------------------------
ReturnZero:
			BSF	STATUS,Z
			RETLW	0x00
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

			BTFSC	EE_SDA_PORT,_EE_SDA	; 
			BSF	EE_DataL,0

			CALL	EE_ResetClock

			DECFSZ	ByteCounter,f
			GOTO	GetEE_Data8a
			GOTO	SetDataDirPICtoEE

;--------------------------------------------------------------------
EE_SetData:
			BSF	RAM_EE_SDA_PORT,_EE_SDA
			MOVF	RAM_EE_SDA_PORT,w
			MOVWF	EE_SDA_PORT
			RETURN
;--------------------------------------------------------------------
EE_ResetData:
			BCF	RAM_EE_SDA_PORT,_EE_SDA
			MOVF	RAM_EE_SDA_PORT,w
			MOVWF	EE_SDA_PORT
			RETURN
;--------------------------------------------------------------------
EE_SetClock:
			BSF	RAM_EE_SCL_PORT,_EE_SCL
			MOVF	RAM_EE_SCL_PORT,w
			MOVWF	EE_SCL_PORT
			GOTO	EE_Delay

;--------------------------------------------------------------------
EE_ResetClock:
			BCF	RAM_EE_SCL_PORT,_EE_SCL
			MOVF	RAM_EE_SCL_PORT,w
			MOVWF	EE_SCL_PORT
			GOTO	EE_Delay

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
; disable interrupts
			CLRF	INTCON

; Set Bank 0 (00h-7fh)
			BCF	STATUS,RP1
			BCF	STATUS,RP0

; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
; set operating mode for PORTA - digital operations
;			MOVLW	(1<<PCFG2)|(1<<PCFG1)

			MOVLW	(1<<ADFM)|(1<<PCFG0)|(1<<PCFG2)|(1<<PCFG3)
;			MOVLW	(1<<ADFM)|(1<<PCFG2)
			MOVWF	ADCON1 & 0x7F

; initialize ports
			MOVLW	_Init_A
			MOVWF	PORTA	; TRISA		; Set data direction for PORTA
			MOVLW	_Init_B
			MOVWF	PORTB	; TRISB		; Set data direction for PORTB
			MOVLW	_Init_C
			MOVWF	PORTC	; TRISC		; Set data direction for PORTC
			BCF	STATUS,RP0

			MOVLW	0x00
			MOVWF	RAMportA
			MOVWF	PORTA

			MOVLW	0x00
			MOVWF	RAMportB
			MOVWF	PORTB

			MOVLW	0x00
			MOVWF	RAMportC
			MOVWF	PORTC
; initialize variables

			RETURN

;--------------------------------------------------------------------
			END
