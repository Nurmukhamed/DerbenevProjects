; Date: 2003-06011A
; <CAR_AL01\Me_Int Project>

; Status: 

#define CLOCK   D'4000000'
;#define CLOCK   D'9216000'
#define PIC16F819	1
		TITLE	"PROJECT"
		LIST P=16F819
#include <p16f819.inc>        ; processor specific variable definitions
	__CONFIG _CP_OFF & _MCLR_OFF & _PWRTE_ON & _WDT_OFF & _HS_OSC & _DEBUG_OFF & _WRT_ENABLE_OFF & _CPD_OFF & _LVP_OFF & _BODEN_ON

#INCLUDE	"const.asm"
#INCLUDE	"ram.asm"
#INCLUDE	"pins.asm"

    		ORG	0x0000
;PowerOn:
    		clrf   STATUS
    		movlw  0x00
    		movwf  PCLATH
    		goto   Start
		ORG 0x0004
		GOTO    IntHandle
;--------------------------------------------------------------------
IntHandle:
            CLRF    INTCON
            RETFIE

;--------------------------------------------------------------------
Start:
            CALL    PowerOnInit
            CALL    InitSerial
            CALL    InitSerialMe
#if 1
; test
CharBuffer	EQU	0x60
PDU_Buffer	EQU	0x70
	MOVLW	PDU_Buffer+0
	MOVWF	FSR
		MOVLW	0xD6
	MOVWF	INDF
	INCF	FSR,f
		MOVLW	0xF0
	MOVWF	INDF
	INCF	FSR,f
		MOVLW	0x1C
	MOVWF	INDF
	INCF	FSR,f
		MOVLW	0x0D
	MOVWF	INDF
	INCF	FSR,f
		MOVLW	0x9A
	MOVWF	INDF
	INCF	FSR,f
		MOVLW	0x8F
	MOVWF	INDF
	INCF	FSR,f
		MOVLW	0xD1
	MOVWF	INDF
	INCF	FSR,f

	call	PDU_Decode
	call	PDU_Encode
	call	PDU_Decode
	goto	$
#endif

Begin:
            CLRWDT
            CALL    T_GetChar
;	CALL	ResponseTest

	CALL	QueryME_AT
	MOVLW   '+'		; "OK"
	BTFSS   STATUS,Z
	MOVLW   '-'		;
	CALL    T_SendChar
#if 0
	CALL	GetByteFromME_Init
        CALL    M_SendChar
	CALL	GetByteFromME	; Z=1 if timeout
	BTFSC   STATUS,Z
	MOVLW   '-'		;
	CALL    T_SendChar
#endif
;            CALL    MeasureVoltage
;            CALL    CalculateVoltage
;            CALL    DisplayVoltage
            GOTO    Begin
;--------------------------------------------------------------------
; in: PDU_Buffer - Buffer of 7 bytes (x8 bits)
; out: CharBuffer (8 chars of 7-bit each)
;-	eight characters in seven octets:
;-	bits number:	
;	7	6	5	4	3	2	1	0
;	2g	1a	1b	1c	1d	1e	1f	1g
;	3f	3g	2a	2b	2c	2d	2e	2f
;	4e	4f	4g	3a	3b	3c	3d	3e
;	5d	5e	5f	5g	4a	4b	4c	4d
;	6c	6d	6e	6f	6g	5a	5b	5c
;	7b	7c	7d	7e	7f	7g	6a	6b
;	8a	8b	8c	8d	8e	8f	8g	7a
PDU_Decode:
			MOVLW	CharBuffer+0
			MOVWF	FSR
			MOVLW	0x08
			MOVWF	ByteCounter
PDU_Decode01:
			MOVF	PDU_Buffer+0,w
			ANDLW	0x7F
			MOVWF	INDF
			CALL	ShiftPDU
			INCF	FSR,f
			DECFSZ	ByteCounter,f
			GOTO	PDU_Decode01
			RETURN
;--------------------------------------------------------------------
; shift PDU buffer 7 times to get next char (7 bits in PDU_Buffer+0)
ShiftPDU:
			MOVLW	0x07
			MOVWF	temp
ShiftPDU_01:
			BCF	STATUS,C
			RRF	PDU_Buffer+6,f
			RRF	PDU_Buffer+5,f
			RRF	PDU_Buffer+4,f
			RRF	PDU_Buffer+3,f
			RRF	PDU_Buffer+2,f
			RRF	PDU_Buffer+1,f
			RRF	PDU_Buffer+0,f
			DECFSZ	temp,f
			GOTO	ShiftPDU_01
			RETURN

;--------------------------------------------------------------------
; in: CharBuffer (8 chars of 7-bit each)
; out: PDU_Buffer - Buffer of 7 bytes (x8 bits)
;-	eight characters in seven octets:
;-	bits number:	
;	7	6	5	4	3	2	1	0
;	2g	1a	1b	1c	1d	1e	1f	1g
;	3f	3g	2a	2b	2c	2d	2e	2f
;	4e	4f	4g	3a	3b	3c	3d	3e
;	5d	5e	5f	5g	4a	4b	4c	4d
;	6c	6d	6e	6f	6g	5a	5b	5c
;	7b	7c	7d	7e	7f	7g	6a	6b
;	8a	8b	8c	8d	8e	8f	8g	7a
PDU_Encode:
			MOVLW	CharBuffer+0
			MOVWF	FSR
			MOVLW	0x08
			MOVWF	ByteCounter
PDU_Encode01:
			CALL	ShiftPDU

			RLF		INDF,w
			ANDLW	0xFE			; allow only 7-bit chars
			IORWF	PDU_Buffer+6,f

			INCF	FSR,f
			DECFSZ	ByteCounter,f
			GOTO	PDU_Encode01
			RETURN
;--------------------------------------------------------------------
ResponseTest:
#if 1
; Send "AT" command
; "AT"
			MOVLW	HIGH	DataSet01
			MOVWF	DataSetAddrH
			MOVLW	LOW	DataSet01
			MOVWF	DataSetAddrL
			MOVLW	_DataSet01Length
			MOVWF	DataSetLength

			CALL	SendDataSet
			BTFSC	STATUS,Z
			GOTO	QueryME_AT_Err
; result is OK
;		RETLW	0xFF
; check response
			CALL	GetPhoneResponse
			BTFSC	STATUS,Z
			GOTO	QueryME_AT_Err
		CALL	PrintReadBuffer
;		RETLW	0xFF
			MOVLW	HIGH	DataSet01R
			MOVWF	DataSetAddrH
			MOVLW	LOW	DataSet01R
			MOVWF	DataSetAddrL
			MOVLW	_DataSet01R_Length
			MOVWF	DataSetLength
			CALL	VerifyDataSet
			BTFSS	STATUS,Z
 retlw 0xAA	;		GOTO	QueryME_AT_Err
	retlw	0x55 ;			GOTO	ReturnZero
#endif
			MOVLW	ME_ReadBuffer
			MOVWF	FSR
			CLRF	INDF
			INCF	FSR,f
			CLRF	INDF

			CALL	GetByteFromME_Init
			MOVLW	'A'
		        CALL    M_SendChar
			CALL	GetByteFromME	; Z=1 if timeout
			BTFSC	STATUS,Z
			GOTO	ResponseTestError01
			CALL	GetByteFromME_Init
			MOVLW	'T'
		        CALL    M_SendChar
			CALL	GetByteFromME	; Z=1 if timeout
			BTFSC	STATUS,Z
			GOTO	ResponseTestError02
			CALL	GetByteFromME_Init
			MOVLW	CR
		        CALL    M_SendChar
			CALL	GetByteFromME	; Z=1 if timeout
			BTFSC	STATUS,Z
			GOTO	ResponseTestError03

;			CALL	GetByteFromME_Init
;			CALL	GetByteFromME	; Z=1 if timeout
	CALL	M_GetChar
			BTFSC	STATUS,Z
			GOTO	ResponseTestError04
			MOVWF	INDF
			INCF	FSR,f
;			CALL	GetByteFromME_Init
;			CALL	GetByteFromME	; Z=1 if timeout
	CALL	M_GetChar
			BTFSC	STATUS,Z
			GOTO	ResponseTestError05
		GOTO	T_SendChar
			MOVWF	INDF
			INCF	FSR,f
			CLRF	INDF

;	CALL	PrintReadBuffer

; current byte received OK
			RETLW	0xFF
ResponseTestError01:
			RETLW	0xE1
ResponseTestError02:
			RETLW	0xE2
ResponseTestError03:
			RETLW	0xE3
ResponseTestError04:
			RETLW	0xE4
ResponseTestError05:
			RETLW	0xE5
;--------------------------------------------------------------------
; Query ME status (Response to AT command - should be "OK" response)
; out: zero flag is set if ME is responding (with "OK")
QueryME_AT:
; Send "AT" command
; "AT"
			MOVLW	HIGH	DataSet01
			MOVWF	DataSetAddrH
			MOVLW	LOW	DataSet01
			MOVWF	DataSetAddrL
			MOVLW	_DataSet01Length
			MOVWF	DataSetLength

			CALL	SendDataSet
			BTFSC	STATUS,Z
			GOTO	QueryME_AT_Err
; check response
			CALL	GetPhoneResponse
			BTFSC	STATUS,Z
			GOTO	QueryME_AT_Err

			MOVLW	HIGH	DataSet01R
			MOVWF	DataSetAddrH
			MOVLW	LOW	DataSet01R
			MOVWF	DataSetAddrL
			MOVLW	_DataSet01R_Length
			MOVWF	DataSetLength
			CALL	VerifyDataSet
			BTFSS	STATUS,Z
			GOTO	QueryME_AT_Err
			GOTO	ReturnZero
QueryME_AT_Err:
			GOTO	ReturnOne

;--------------------------------------------------------------------
; Place phone data into ME_ReadBuffer
; out: zero flag is set if error (buffer is empty or overflow)
GetPhoneResponse:
			MOVLW	ME_ReadBuffer
			MOVWF	FSR
			CLRF	PhoneDataCounter
GetPhoneResponse01:
			CALL	M_GetChar	; Z=1 if timeout
			BTFSC	STATUS,Z
			GOTO	GetPhoneResponse02	; timeout
; current byte received OK
			MOVWF	INDF
			INCF	FSR,f
			INCF	PhoneDataCounter,f
; check for overflow
			MOVLW	ME_ReadBuffer+_ME_ReadBufferLength+1
			SUBWF	FSR,w
			BTFSS	STATUS,Z
			GOTO	GetPhoneResponse01
; overflow condition
			CLRF	INDF
			GOTO	ReturnZero
GetPhoneResponse02:
; zero-terminate buffer
			CLRF	INDF
; check for empty-buffer condition
			MOVLW	ME_ReadBuffer
			SUBWF	FSR,w
			BTFSC	STATUS,Z
			GOTO	ReturnZero	; empty buffer
			GOTO	ReturnOne

;--------------------------------------------------------------------
; Print phone data to terminal
PrintReadBuffer:
			MOVLW	ME_ReadBuffer
			MOVWF	FSR
PrintReadBuffer01:
			MOVF	INDF,w
			BTFSC	STATUS,Z
			GOTO	PrintReadBuffer02	; finish
; print current byte
			CALL	T_SendChar
			INCF	FSR,f
; check for overflow
			MOVLW	ME_ReadBuffer+_ME_ReadBufferLength+1
			SUBWF	FSR,w
			BTFSS	STATUS,Z
			GOTO	PrintReadBuffer01
; overflow condition
PrintReadBuffer02:
			RETURN

;--------------------------------------------------------------------
ReturnOne:
			BCF		STATUS,Z
			RETLW	0x01

;--------------------------------------------------------------------
ReturnZero:
			BSF		STATUS,Z
			RETLW	0x00

;--------------------------------------------------------------------
; in: DataSetAddrH, DataSetAddrL, DataSetLength
; in: (FSR)-zero-terminated data
; out: Z=1 if data is the same (compare successful)
VerifyDataSet:
			CLRF	ByteCounter	; pointer
			MOVLW	ME_ReadBuffer
			MOVWF	FSR
VerifyDataSet01:
			MOVF	INDF,f
			BTFSC	STATUS,Z
			GOTO	VerifyDataSetError	; end of data

			MOVF	ByteCounter,w
			CALL	GetDataByte
			MOVWF	DataTemp

; compare with current byte from program memory array
			SUBWF	INDF,w
			BTFSS	STATUS,Z
			GOTO	VerifyDataSetError
; compare OK
			INCF	FSR,f
			INCF	ByteCounter,f
			INCF	ByteCounter,w
			SUBWF	DataSetLength,w
			BTFSC	STATUS,C
			GOTO	VerifyDataSet01
; all data verified OK
			GOTO	ReturnZero
VerifyDataSetError:
			GOTO	ReturnOne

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
			MOVWF	PCL

;--------------------------------------------------------------------
; in: DataSetAddrH, DataSetAddrL, DataSetLength
; out: Z=1 if there's an error during sending data
SendDataSet:
			CLRF	ByteCounter	; pointer
SendDataSet01:
; get data byte from program memory
			MOVF	ByteCounter,w
			CALL	GetDataByte

			CALL	GetByteFromME_Init
		        CALL    M_SendChar
			CALL	GetByteFromME	; Z=1 if timeout
			BTFSC	STATUS,Z
			GOTO	SendDataSetError

			INCF	ByteCounter,f
			INCF	ByteCounter,w
			SUBWF	DataSetLength,w
			BTFSC	STATUS,C
			GOTO	SendDataSet01
			GOTO	ReturnOne
SendDataSetError:
			GOTO	ReturnZero

;--------------------------------------------------------------------
PowerOnInit:
; Set Bank 0 (00h-7fh)
				BCF	STATUS,RP1
				BCF	STATUS,RP0
#if PIC16F819
; Set PORTA to proper operations
				BSF	STATUS,RP0
;				MOVLW	(1<<ADFM)|(1<<PCFG2)|(1<<PCFG1)
				MOVLW	(1<<ADFM)|(1<<PCFG3)|(1<<PCFG2)|(1<<PCFG0)
				MOVWF	ADCON1	& 0x7F
				BCF	STATUS,RP0
#endif
; Set Bank 1 (80h -ffh)
				BSF	STATUS,RP0
				MOVLW	_Init_A
				MOVWF	PORTA	; TRISA		; Set data direction for PORTA
				MOVLW	_Init_B
				MOVWF	PORTB	; TRISB		; Set data direction for PORTB
				BCF	STATUS,RP0
				RETURN

;--------------------------------------------------------------------
#include "bin2bcd.asm"
;--------------------------------------------------------------------
#include "rs232sw.asm"
;--------------------------------------------------------------------
#include "rs232me.asm"
;--------------------------------------------------------------------
; displays ResultS.ResultD (in decimal)
DisplayVoltage:
#if 1
; display hex data
            MOVF    ADC_DataS+1,w
            CALL    DisplayHexValue 
            MOVF    ADC_DataS+0,w
            CALL    DisplayHexValue 
            MOVLW   '-'
            CALL    T_SendChar
#endif
; 
            MOVF    ResultS+0,w
            SUBLW   _MaxVoltage
            BTFSS   STATUS,C
            GOTO    DisplayVoltageOutOfRange
            SUBLW   _MaxVoltage
            CALL    Bin2BCD
            CALL    DisplayHexValue
            MOVLW   '.'
            CALL    T_SendChar
            MOVF    ResultD+0,w
            SUBLW   D'99'
            BTFSS   STATUS,C
            GOTO    DisplayVoltageOutOfRange
            SUBLW   D'99'
            CALL    Bin2BCD
            CALL    DisplayHexValue
            MOVLW   0x0D
            CALL    T_SendChar
            MOVLW   0x0A
            CALL    T_SendChar
            RETURN
DisplayVoltageOutOfRange:
; $$$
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
MeasureVoltage:
#if 0
_TestADC    EQU D'100'
            MOVLW   HIGH    _TestADC
            MOVWF   ADC_DataS+1
            MOVLW   LOW    _TestADC
            MOVWF   ADC_DataS+0
            RETURN
#endif
;--------------------------------------------------------------------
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
			MOVWF	ADC_DataS+0
			SWAPF	ADC_DataH_temp,w
			ANDLW	0xF0
			IORWF	ADC_DataS+0,f
;
			SWAPF	ADC_DataH_temp,w
			ANDLW	0x0F
			MOVWF	ADC_DataH_temp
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
			MOVF	ADRESL,w
			BCF	STATUS,RP0
			MOVWF	ADC_DataS+0
			RETURN

ADC_TimeoutError:
; clear result
            MOVLW   0x00
            MOVWF   ADC_DataS+0
            MOVWF   ADC_DataS+0
; $$$ 
            MOVLW   _ADC_TimeoutError
; place error processing code here
            RETURN

;--------------------------------------------------------------------
; in: ADC_DataS+0(LSB), ADC_DataS+1(MSB)
; out: ResultS.ResultD
; out: ResultS+0(LSB),ResultS+1(MSB) - voltage (integer)
; out: ResultD+0(LSB), ResultD+1(MSB) - voltage (below dot)
CalculateVoltage:
_MaxVal		EQU	_MaxVoltage		; word
L0x02A1:
; 522 = 0x020A
;		movlw  0x0A
;		movwf  ADC_DataS+0
;		movlw  0x02
;		movwf  ADC_DataS+1
		movlw  LOW	_MaxVal		; D'25'
		movwf  TempArg0+0
		movlw  HIGH	_MaxVal		; 0x00
		movwf  TempArg0+1
		movf   ADC_DataS+1,W
		movwf  TempArg1+1
		movf   ADC_DataS+0,W
		movwf  TempArg1+0
		call   L0x028C		; multiply by _MaxVal
		movf   TempResult0+0,W
		movwf  TempArg1+0
		movf   TempResult0+1,W
		movwf  TempArg1+1
		movlw  0xFF		; 0x03FF=1023 - for 10-bit ADC
		movwf  TempArg0+0
		movlw  0x03		; 
		movwf  TempArg0+1
		call   L0x0317		; divide by 1023
		movf   TempResult0+0,W
		movwf  ResultS+0
		movf   TempResult0+1,W
		movwf  ResultS+1
; got integer result

; ADC_DataL(longint)=ADC_DataS(int)
		movf    ADC_DataS+0,w
		movwf  ADC_DataL+0
		movf    ADC_DataS+1,w
		movwf  ADC_DataL+1
		movlw  0x00
		movwf  ADC_DataL+2
		movlw  0x00
		movwf  ADC_DataL+3
#if 0
; ADC_DataL=522 (0x020A)
		movlw  0x0A
		movwf  ADC_DataL+0
		movlw  0x02
		movwf  ADC_DataL+1
		movlw  0x00
		movwf  ADC_DataL+2
		movlw  0x00
		movwf  ADC_DataL+3
; ResultL=0x12345678
		movlw  0x78
		movwf  ResultL+0
		movlw  0x56
		movwf  ResultL+1
		movlw  0x34
		movwf  ResultL+2
		movlw  0x12
		movwf  ResultL+3
#endif
; _MaxVal*100=2500 = 0x09C4
		movlw  LOW  (_MaxVal*D'100')
		movwf  TempResult0+0
		movlw  HIGH  (_MaxVal*D'100')
		movwf  TempResult0+1
		movlw  0x00
		movwf  TempResult1+0
		movlw  0x00
		movwf  TempResult1+1

		movf   ADC_DataL+0,W
		movwf  TempArg1+0
		movf   ADC_DataL+1,W
		movwf  TempArg1+1
		movf   ADC_DataL+2,W
		movwf  TempArg0+0
		movf   ADC_DataL+3,W
		movwf  TempArg0+1
		call   L0x03C3		; multiply (long) ?

; 1023=0x03FF
		movlw  0xFF
		movwf  TempResult0+0
		movlw  0x03
		movwf  TempResult0+1
		movlw  0x00
		movwf  TempResult1+0
		movlw  0x00
		movwf  TempResult1+1
		call   L0x034E		; divide ?

		movf   TempArg1+0,W
		movwf  ResultL+0
		movf   TempArg1+1,W
		movwf  ResultL+1
		movf   TempArg0+0,W
		movwf  ResultL+2
		movf   TempArg0+1,W
		movwf  ResultL+3

		movlw  0x64		; D'100'
		movwf  TempArg0+0
		movlw  0x00
		movwf  TempArg0+1
		movf   ResultS+1,W
		movwf  TempArg1+1
		movf   ResultS+0,W
		movwf  TempArg1+0
		call   L0x028C		; multiply

; subtract
		movf   ResultL+1,W
		movwf  TempArg1+1
		movf   ResultL+0,W
		movwf  TempArg1+0
		movf   TempResult0+0,W
		subwf  TempArg1+0,f
		btfss  STATUS,C
		decf   TempArg1+1,f
		movf   TempResult0+1,W
		subwf  TempArg1+1,f
		movf   TempArg1+0,W
		movwf  ResultD+0
		movf   TempArg1+1,W
		movwf  ResultD+1
; got ResultD
		goto   L0x0315
;--------------------------------------------------------------------
L0x0305:
; got results here
#if 0
		movf   ResultL+0,W
		movwf  ResultL+0
		movf   ResultL+1,W
		movwf  ResultL+1
		movf   ResultL+2,W
		movwf  ResultL+2
		movf   ResultL+3,W
		movwf  ResultL+3
		movf   ResultS+0,W
		movwf  ResultS+0
		movf   ResultS+1,W
		movwf  ResultS+1
		movf   ResultD+0,W
		movwf  ResultD+0
		movf   ResultD+1,W
		movwf  ResultD+1
#endif
        RETURN
L0x0315:
; finished here
		goto   L0x0305
;--------------------------------------------------------------------
L0x028C:
		clrf   TempResult0+0
		clrf   TempResult0+1
L0x028E:
		bcf    STATUS,C
		rrf    TempArg0+1,f
		rrf    TempArg0+0,f
		btfss  STATUS,C
		goto   L0x0299
		movf   TempArg1+0,W
		addwf  TempResult0+0,f
		movf   TempArg1+1,W
		btfsc  STATUS,C
		incf   TempArg1+1,W
		addwf  TempResult0+1,f
L0x0299:
		bcf    STATUS,C
		rlf    TempArg1+0,f
		rlf    TempArg1+1,f
		movf   TempArg0+0,W
		iorwf  TempArg0+1,W
		btfss  STATUS,Z
		goto   L0x028E
		retlw  0x00
;--------------------------------------------------------------------
L0x0317:
		clrf   TempResult1+0
		clrf   TempResult0+0
		clrf   TempResult0+1
		movf   TempArg0+0,W
		iorwf  TempArg0+1,W
		btfsc  STATUS,Z
		retlw  0x00
		movlw  0x1F	; D'31'
		iorwf  TempResult1+0,f
		bcf    STATUS,C
L0x0321:
	 	incf   TempResult1+0,f
		rlf    TempArg0+0,f
		rlf    TempArg0+1,f
		btfss  STATUS,C
		goto   L0x0321
L0x0326:
		rrf    TempArg0+1,f
		rrf    TempArg0+0,f
		movf   TempArg0+1,W
		subwf  TempArg1+1,W
		btfss  STATUS,Z
		goto   L0x032E
		movf   TempArg0+0,W
		subwf  TempArg1+0,W
L0x032E:
		btfss  STATUS,C
		goto   L0x0336
		movf   TempArg0+0,W
		subwf  TempArg1+0,f
		movf   TempArg0+1,W
		btfss  STATUS,C
		incf   TempArg0+1,W
		subwf  TempArg1+1,f
L0x0336:
		rlf    TempResult0+0,f
		rlf    TempResult0+1,f
		decfsz TempResult1+0,f
		btfsc  TempResult1+0,0x5
		goto   L0x0326
		btfss  TempResult1+0,0x7
		goto   L0x0342
		comf   TempResult0+0,f
		incf   TempResult0+0,f
		btfsc  STATUS,Z
		decf   TempResult0+1,f
		comf   TempResult0+1,f
L0x0342:
		movf   TempResult0+0,W
		movwf  TempArg0+0
		movf   TempResult0+1,W
		movwf  TempArg0+1
		btfss  TempResult1+0,0x6
		retlw  0x00
		comf   TempArg1+0,f
		incf   TempArg1+0,f
		btfsc  STATUS,Z
		decf   TempArg1+1,f
		comf   TempArg1+1,f
		retlw  0x00
L0x034E:
		clrf   FSR
		clrf   TempByte4
		clrf   TempByte0
		clrf   TempByte1
		clrf   TempByte2
		clrf   TempByte3
		movf   TempResult0+0,W
		iorwf  TempResult0+1,W
		iorwf  TempResult1+0,W
		iorwf  TempResult1+1,W
		btfsc  STATUS,Z
		retlw  0x00
		movlw  0xC0
		andwf  TempByte4,f
		goto   L0x0363
L0x035D:
		bcf    STATUS,C
		rlf    TempResult0+0,f
		rlf    TempResult0+1,f
		rlf    TempResult1+0,f
		rlf    TempResult1+1,f
		incf   TempByte4,f
L0x0363:
		btfss  TempResult1+1,0x7
		goto   L0x035D
		incf   TempByte4,f
L0x0366:
		bcf    STATUS,C
		rlf    TempByte0,f
		rlf    TempByte1,f
		rlf    TempByte2,f
		rlf    TempByte3,f
		movf   TempResult1+1,W
		subwf  TempArg0+1,W
		btfss  STATUS,Z
		goto   L0x0379
		movf   TempResult1+0,W
		subwf  TempArg0+0,W
		btfss  STATUS,Z
		goto   L0x0379
		movf   TempResult0+1,W
		subwf  TempArg1+1,W
		btfss  STATUS,Z
		goto   L0x0379
		movf   TempResult0+0,W
		subwf  TempArg1+0,W
L0x0379:
		btfss  STATUS,C
		goto   L0x038A
		bsf    TempByte0,0x0
		movf   TempResult0+0,W
		subwf  TempArg1+0,f
		movf   TempResult0+1,W
		btfss  STATUS,C
		incfsz TempResult0+1,W
		subwf  TempArg1+1,f
		movf   TempResult1+0,W
		btfss  STATUS,C
		incfsz TempResult1+0,W
		subwf  TempArg0+0,f
		movf   TempResult1+1,W
		btfss  STATUS,C
		incfsz TempResult1+1,W
		subwf  TempArg0+1,f
L0x038A:
		bcf    STATUS,C
		rrf    TempResult1+1,f
		rrf    TempResult1+0,f
		rrf    TempResult0+1,f
		rrf    TempResult0+0,f
		decf   TempByte4,f
		movf   TempByte4,W
		andlw  0x3F
		btfss  STATUS,Z
		goto   L0x0366
		btfss  TempByte4,0x6
		goto   L0x03A3
		bcf    STATUS,C
		movlw  0xFF
		addwf  TempArg1+0,f
		comf   TempArg1+0,f
		btfss  STATUS,C
		addwf  TempArg1+1,f
		comf   TempArg1+1,f
		btfss  STATUS,C
		addwf  TempArg0+0,f
		comf   TempArg0+0,f
		btfss  STATUS,C
		addwf  TempArg0+1,f
		comf   TempArg0+1,f
L0x03A3:
		movf   TempArg1+0,W
		movwf  TempResult0+0
		movf   TempArg1+1,W
		movwf  TempResult0+1
		movf   TempArg0+0,W
		movwf  TempResult1+0
		movf   TempArg0+1,W
		movwf  TempResult1+1
		movf   TempByte0,W
		movwf  TempArg1+0
		movf   TempByte1,W
		movwf  TempArg1+1
		movf   TempByte2,W
		movwf  TempArg0+0
		movf   TempByte3,W
		movwf  TempArg0+1
		btfss  TempByte4,0x7
		goto   L0x03F1
		bcf    STATUS,C
		movlw  0xFF
		addwf  TempArg1+0,f
		comf   TempArg1+0,f
		btfss  STATUS,C
		addwf  TempArg1+1,f
		comf   TempArg1+1,f
		btfss  STATUS,C
		addwf  TempArg0+0,f
		comf   TempArg0+0,f
		btfss  STATUS,C
		addwf  TempArg0+1,f
		comf   TempArg0+1,f
		goto   L0x03F1
L0x03C3:
		clrf   FSR
		movf   TempArg1+0,W
		movwf  TempByte0
		movf   TempArg1+1,W
		movwf  TempByte1
		movf   TempArg0+0,W
		movwf  TempByte2
		movf   TempArg0+1,W
		movwf  TempByte3
		clrf   TempArg0+0
		clrf   TempArg0+1
		clrf   TempArg1+0
		clrf   TempArg1+1
L0x03D0:
		bcf    STATUS,C
		rrf    TempByte3,f
		rrf    TempByte2,f
		rrf    TempByte1,f
		rrf    TempByte0,f
		btfss  STATUS,C
		goto   L0x03E5
		movf   TempResult0+0,W
		addwf  TempArg1+0,f
		movf   TempResult0+1,W
		btfsc  STATUS,C
		incfsz TempResult0+1,W
		addwf  TempArg1+1,f
		movf   TempResult1+0,W
		btfsc  STATUS,C
		incfsz TempResult1+0,W
		addwf  TempArg0+0,f
		movf   TempResult1+1,W
		btfsc  STATUS,C
		incfsz TempResult1+1,W
		addwf  TempArg0+1,f
L0x03E5:
		movf   TempByte0,W
		iorwf  TempByte1,W
		iorwf  TempByte2,W
		iorwf  TempByte3,W
		btfsc  STATUS,Z
		goto   L0x03F1
		bcf    STATUS,C
		rlf    TempResult0+0,f
		rlf    TempResult0+1,f
		rlf    TempResult1+0,f
		rlf    TempResult1+1,f
		goto   L0x03D0
L0x03F1:
		movf   FSR,f
		btfsc  STATUS,Z
		retlw  0x00
		movf   TempArg0+1,W
		movwf  INDF
		decf   FSR,f
		movf   TempArg0+0,W
		movwf  INDF
		decf   FSR,f
		movf   TempArg1+1,W
		movwf  INDF
		decf   FSR,f
		movf   TempArg1+0,W
		movwf  INDF
		retlw  0x00

;--------------------------------------------------------------------
DataSet01:
			RETLW	'A'
			RETLW	'T'
			RETLW	CR
_DataSet01Length	EQU	$-DataSet01

DataSet01R:
			RETLW	CR
			RETLW	LF
			RETLW	'O'
			RETLW	'K'
			RETLW	CR
			RETLW	LF
_DataSet01R_Length	EQU	$-DataSet01R
;--------------------------------------------------------------------

		END

