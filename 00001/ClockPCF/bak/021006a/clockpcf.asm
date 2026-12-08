; Date: 05-Oct-2002
;------- Project 'Real-time clock using IC PCF8583(Philips)' -------
; Status: initial

#define DEBUG	0
#define CLOCK	D'6400000'

			TITLE	"PROJECT"
			LIST P=16F870
#include <p16f870.inc>        ; processor specific variable definitions
	__CONFIG _CP_OFF & _XT_OSC & _WDT_OFF & _DEBUG_OFF & _WRT_ENABLE_OFF & _CPD_OFF & _LVP_OFF & _BODEN_OFF & _PWRTE_ON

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

;--------------------------------------------------------------------
MainCycle:
			CLRWDT
			GOTO	Test
			GOTO	MainCycle

;--------------------------------------------------------------------
Test:
			CLRWDT
		MOVLW	0x01
		MOVWF	PCF_Address
		CALL	ReadByteFromPCF

			MOVF	PCF_Data,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit0

			SWAPF	PCF_Data,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	Digit1

			MOVLW	_SpaceSign
			CALL	LED_DisplayDigit
			MOVWF	Digit2
			MOVWF	Digit3

			CALL	RefreshScreen
			GOTO	Test
#if 0
			MOVLW	0x01
			CALL	LED_DisplayDigit
			MOVWF	Digit0
			MOVLW	0x02
			CALL	LED_DisplayDigit
			MOVWF	Digit1
			MOVLW	0x03
			CALL	LED_DisplayDigit
			MOVWF	Digit2
			MOVLW	0x04
			CALL	LED_DisplayDigit
			MOVWF	Digit3
Test1:
			CLRWDT
			CALL	RefreshScreen
			GOTO	Test1
#endif			
;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
CriticalError:
			MOVLW	0x0E
			CALL	LED_DisplayDigit
			MOVWF	Digit0
			MOVLW	_SpaceSign
			CALL	LED_DisplayDigit
			MOVWF	Digit1
			MOVWF	Digit2
			MOVWF	Digit3
CriticalError1:
			CLRWDT
			CALL	RefreshScreen
			GOTO	CriticalError1

;--------------------------------------------------------------------
RefreshScreen:
			INCF	RefreshCounter,f
			MOVLW	D'4'	; number of digits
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
			MOVLW	(1<<_NotSelect0)|(1<<_NotSelect1)|(1<<_NotSelect2)|(1<<_NotSelect3)
			IORWF	RAMportB,f
			CALL	UpdatePortB
			RETURN
Select0:
			MOVLW	(1<<_NotSelect1)|(1<<_NotSelect2)|(1<<_NotSelect3)
			IORWF	RAMportB,f
			BCF	RAMportB,_NotSelect0
			CALL	UpdatePortB
			RETURN
Select1:
			MOVLW	(1<<_NotSelect0)|(1<<_NotSelect2)|(1<<_NotSelect3)
			IORWF	RAMportB,f
			BCF	RAMportB,_NotSelect1
			CALL	UpdatePortB
			RETURN
Select2:
			MOVLW	(1<<_NotSelect0)|(1<<_NotSelect1)|(1<<_NotSelect3)
			IORWF	RAMportB,f
			BCF	RAMportB,_NotSelect2
			CALL	UpdatePortB
			RETURN
Select3:
			MOVLW	(1<<_NotSelect0)|(1<<_NotSelect1)|(1<<_NotSelect2)
			IORWF	RAMportB,f
			BCF	RAMportB,_NotSelect3
			CALL	UpdatePortB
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
			RETLW	B'01110111'^0xFF		; A	0A
			RETLW	B'01111100'^0xFF		; b	0B
			RETLW	B'00111001'^0xFF		; c	0C
			RETLW	B'01011110'^0xFF		; d	0D
			RETLW	B'01111001'^0xFF		; e	0E
			RETLW	B'01110001'^0xFF		; f	0F
			RETLW	B'00000000'^0xFF		; ' '	10
			RETLW	B'01000000'^0xFF		; '-'	11
			RETLW	B'01100011'^0xFF		; 'o' (upper)	12
			RETLW	B'00111110'^0xFF		; 'U'	13 Out of Range
LED_Table1_end:
_SpaceSign		EQU	10h			; ' '
_MinusSign		EQU	11h			; '-'
_O_Sign			EQU	12h			; 'o'
_U_Sign			EQU	13h			; 'U'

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
; PCF8583 registers description
_PCF_ControlReg		EQU	0x00	; initialized by 0x00
_Reg0_TimerFlag		EQU	0x0
_Reg0_AlarmFlag		EQU	0x1
_Reg0_AlarmEnable	EQU	0x2
_Reg0_MaskFlag		EQU	0x3
_Reg0_FuncMode		EQU	0x4

_PCF_SecondsRT		EQU	0x01	; 1/10, 1/100th sec
_PCF_Seconds		EQU	0x02
_PCF_Minutes		EQU	0x03
_PCF_Hours		EQU	0x04
_PCF_Days		EQU	0x05
_PCF_Months		EQU	0x06

; COMMANDS
_PCF_READ		EQU	B'10100001'	; SLAVE address (bit1=A0=0)
_PCF_WRITE		EQU	B'10100000'	; SLAVE address (bit1=A0=0)

;--------------------------------------------------------------------
; in: PCF_Address
; out: PCF_Data
ReadByteFromPCF:
			CALL	PCF_Start	; start bit

			MOVLW	_PCF_WRITE
			CALL	SendPCF_Command

			CALL	CheckPCF_Ack
;;			BTFSS	STATUS,Z
;;			GOTO	PCF_NoAckError

; send address
			MOVF	PCF_Address,w
			CALL	SendPCF_Command
			CALL	CheckPCF_Ack
;;			BTFSS	STATUS,Z
;;			GOTO	PCF_NoAckError

			CALL	PCF_Start	; start bit

			MOVLW	_PCF_READ
			CALL	SendPCF_Command

			CALL	CheckPCF_Ack
;;			BTFSS	STATUS,Z
;;			GOTO	PCF_NoAckError

			CALL	SetDataDirPCFtoPIC
			CALL	GetPCF_Data8
			CALL	CheckPCF_Ack	; there's no ACK this time
			CALL	PCF_Stop		; stop bit
			MOVF	PCF_Data,w
			RETURN

;--------------------------------------------------------------------
; in: PCF_Address
;     PCF_Data
WriteByteToPCF:
			CALL	PCF_Start	; start bit

			MOVLW	_PCF_WRITE
			CALL	SendPCF_Command

			CALL	CheckPCF_Ack
;;			BTFSS	STATUS,Z
;;			GOTO	PCF_NoAckError

; send address
			MOVF	PCF_Address,w
			CALL	SendPCF_Command
			CALL	CheckPCF_Ack
;;			BTFSS	STATUS,Z
;;			GOTO	PCF_NoAckError

			CALL	SetDataDirPCFtoPIC
			CALL	GetPCF_Data8
			CALL	CheckPCF_Ack	; there's no ACK this time
			CALL	PCF_Stop		; stop bit
			MOVF	PCF_Data,w
			RETURN

;--------------------------------------------------------------------
PCF_NoAckError:
			MOVLW	_PCF_NoAckError
			GOTO	CriticalError

;--------------------------------------------------------------------
; out: PCF_Data
GetPCF_Data8:
			CALL	SetDataDirPCFtoPIC
			CALL	PCF_SetData
; get bits 0..7
			CLRF	PCF_Data
			MOVLW	0x08
			MOVWF	ByteCounter
GetPCF_Data8a:
			BCF	STATUS,C
			RLF	PCF_Data,f

			CALL	PCF_SetClock

			BTFSC	PORTA,_PCF_SDA	; 
			BSF	PCF_Data,0

			CALL	PCF_ResetClock

			DECFSZ	ByteCounter,f
			GOTO	GetPCF_Data8a
			GOTO	SetDataDirPICtoPCF

;--------------------------------------------------------------------
; in: W=command
; 8 bits are to be sent as:
; 7 6 5 4 3 2 1 0
SendPCF_Command:
			MOVWF	PCF_Command
			MOVLW	0x08
			MOVWF	ByteCounter
SendPCF_Cmd01:
			BTFSS	PCF_Command,7
			CALL	PCF_ResetData
			BTFSC	PCF_Command,7
			CALL	PCF_SetData
			RLF	PCF_Command,f
			CALL	PCF_SetClock
			CALL	PCF_ResetClock
			DECFSZ	ByteCounter,f
			GOTO	SendPCF_Cmd01
			RETURN

;--------------------------------------------------------------------
; out: zero flag is set if OK
CheckPCF_Ack:
			BCF	Flag,_Success
			CALL	SetDataDirPCFtoPIC
			CALL	PCF_SetData

			CALL	PCF_SetClock
			BTFSS	PORTA,_PCF_SDA
			BSF	Flag,_Success
			CALL	PCF_ResetClock
			CALL	SetDataDirPICtoPCF
			BTFSC	Flag,_Success
			GOTO	ReturnZero
;CheckPCF_AckNone:
			MOVLW	0x01	; reset zero flag
			GOTO	UpdateZeroFlag
ReturnZero:
			ANDLW	0x00
			RETURN
UpdateZeroFlag:
			IORLW	0x00
			RETURN
;--------------------------------------------------------------------
SetDataDirPICtoPCF:
; set data bit for OUT (from the PIC)
			BSF	STATUS,RP0	; select bank 1
			MOVLW	_Init_A2
			MOVWF	PORTA		; TRISA
			BCF	STATUS,RP0	; select bank 0
			RETURN

;--------------------------------------------------------------------
SetDataDirPCFtoPIC:
; set data bit for IN (from the PCF)
			BSF	STATUS,RP0	; select bank 1
			MOVLW	_Init_A1
			MOVWF	PORTA		; TRISA
			BCF	STATUS,RP0	; select bank 0
			RETURN

;--------------------------------------------------------------------
; Generate START bit
PCF_Start:
			CALL	SetDataDirPICtoPCF
			CALL	PCF_SetData
;;			CALL	PCF_ResetClock

			CALL	PCF_SetClock
			CALL	PCF_ResetData		; data line goes low
							; during high clock
			CALL	PCF_Delay
			CALL	PCF_ResetClock

			RETURN

;--------------------------------------------------------------------
; Generate STOP bit
PCF_Stop:
			CALL	SetDataDirPICtoPCF
			CALL	PCF_ResetData
			CALL	PCF_SetClock
			CALL	PCF_SetData		; data line goes high
							; during high clock
			CALL	PCF_Delay
			CALL	PCF_ResetClock

			RETURN

;--------------------------------------------------------------------
PCF_SetData:
			BSF	RAMportA,_PCF_SDA
			GOTO	UpdatePortA
;--------------------------------------------------------------------
PCF_ResetData:
			BCF	RAMportA,_PCF_SDA
			GOTO	UpdatePortA
;--------------------------------------------------------------------
PCF_SetClock:
			BSF	RAMportA,_PCF_SCL
			CALL	UpdatePortA
			GOTO	PCF_Delay

;--------------------------------------------------------------------
PCF_ResetClock:
			BCF	RAMportA,_PCF_SCL
			CALL	UpdatePortA
			GOTO	PCF_Delay

;--------------------------------------------------------------------
PCF_Delay:
#if CLOCK
; 16 clocks to reduce max. frequency to 100KHz
#else
	ERROR	"Unsupported clock value"
#endif
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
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
			MOVLW	(1<<PCFG2)|(1<<PCFG1)
			MOVWF	ADCON1

; initialize ports
			MOVLW	_Init_A1
			MOVWF	PORTA	; TRISA		; Set data direction for PORTA
			MOVLW	_Init_B
			MOVWF	PORTB	; TRISB		; Set data direction for PORTB
			MOVLW	_Init_C
			MOVWF	PORTC	; TRISC		; Set data direction for PORTC
			BCF	STATUS,RP0

			MOVLW	0x00
			MOVWF	RAMportA
			MOVWF	PORTA

			MOVLW	(1<<_NotSelect0)|(1<<_NotSelect1)|(1<<_NotSelect2)|(1<<_NotSelect3)
			MOVWF	RAMportB
			MOVWF	PORTB

			MOVLW	0x00
			MOVWF	RAMportC
			MOVWF	PORTC
; initialize variables
			CLRF	RefreshCounter
			RETURN

			END
