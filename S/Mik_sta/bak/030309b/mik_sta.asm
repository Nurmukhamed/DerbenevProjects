; Date: 2003-0309
;------- Project 'Mikohn data static display (LED 7-segment)' -------
; Status: initial

#define DEBUG	0
#define CLOCK D'9216000'	;D'8000000'

#define PIC16F628	1

; settings only for PC terminal
#define PARITY	0

; 0 is for HIN202 (MAX232)

#define	TEST_MODE	1

		TITLE	"PROJECT"
		LIST P=16F628
#include <p16f628.inc>        ; processor specific variable definitions
	__CONFIG _CP_ALL & _WDT_ON & _BODEN_OFF & _PWRTE_ON & _HS_OSC & _MCLRE_OFF & _LVP_OFF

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
			CALL	PowerUpTest
#if TEST_MODE
			CALL	CopyDataAreaToScreen
			CALL	ClearDataArea
#endif
;--------------------------------------------------------------------
MainCycle:
			CLRWDT
#if TEST_MODE
			CALL	CopyDataAreaToScreen
			CALL	RemoveLeadingZeroes
			CALL	UpdateScreen
			CALL	IncDataAreaBCD
			CALL	Delay100ms
			CALL	Delay100ms
#endif
#if 0
	CALL	Delay1s
	MOVLW	0x01
	CALL	LED_DisplayDigit
	CALL	FillScreen

	CLRWDT
	CALL	Delay1s
	MOVLW	0x02
	CALL	LED_DisplayDigit
	CALL	FillScreen
#endif
			GOTO	MainCycle

;--------------------------------------------------------------------
; Replace zero symbol by space symbol
; in: ScreenArea[_ScreenAreaLength]
; used registers: FSR
; used RAM: TempChar, temp
RemoveLeadingZeroes:
			MOVLW	ScreenArea+_ScreenAreaLength-1	; last (leftmost) position
			MOVWF	FSR
			MOVLW	0x00
			CALL	LED_DisplayDigit
			MOVWF	TempChar
			MOVLW	_SpaceSign
			CALL	LED_DisplayDigit
			MOVWF	temp
RemoveLeadingZeroes01:
			MOVF	TempChar,w
			SUBWF	INDF,w
			BTFSS	STATUS,Z
			GOTO	RemoveLeadingZeroes02
; replace '0' by ' '
			MOVF	temp,w
			MOVWF	INDF
			DECF	FSR,f
			MOVLW	ScreenArea
			SUBWF	FSR,w
			BTFSS	STATUS,Z
			GOTO	RemoveLeadingZeroes01
RemoveLeadingZeroes02:
			RETURN

;--------------------------------------------------------------------
PowerUpTest:
			CALL	ClearScreen
			CALL	Delay1s
			CLRF	ByteCounter
PowerUpTest01:
			CALL	ClearScreen

			MOVLW	ScreenArea+0x00
			ADDWF	ByteCounter,w
			MOVWF	FSR
			
; set '-' to current position
			MOVLW	_MinusSign
			CALL	LED_DisplayDigit
			MOVWF	INDF

			CALL	UpdateScreen
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			INCF	ByteCounter,f
			MOVLW	_ScreenAreaLength
			SUBWF	ByteCounter,w
			BTFSS	STATUS,Z
			GOTO	PowerUpTest01

			CLRF	ByteCounter
PowerUpTest02:
; show '0'..'9' in all screen
			MOVF	ByteCounter,w
			CALL	LED_DisplayDigit
			CALL	FillScreen
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			CALL	Delay100ms
			INCF	ByteCounter,f
			MOVLW	D'10'
			SUBWF	ByteCounter,w
			BTFSS	STATUS,Z
			GOTO	PowerUpTest02

; clear screen
			CALL	ClearScreen
			CALL	Delay1s
			RETURN

;--------------------------------------------------------------------
CriticalError:

			GOTO	Start
;			RETURN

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
			CLRWDT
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
; Set Bank 0 (00h-7fh)
			BCF	STATUS,RP1
			BCF	STATUS,RP0
#if PIC16F628
; turn off comparators
			MOVLW	(1<<CM0)|(1<<CM1)|(1<<CM2)
			MOVWF	CMCON
#endif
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
Init:
			CLRF	RAMportA
			CLRF	RAMportB
			RETURN

;--------------------------------------------------------------------
CopyDataAreaToScreen:
			MOVLW	ScreenArea+0x00
			MOVWF	FSR

; 0,1
			MOVF	DataArea+0x03,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	INDF
			INCF	FSR,f
			SWAPF	DataArea+0x03,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	INDF
			INCF	FSR,f
; 2,3
			MOVF	DataArea+0x02,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	INDF
			INCF	FSR,f
			SWAPF	DataArea+0x02,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	INDF
			INCF	FSR,f
; 4,5
			MOVF	DataArea+0x01,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	INDF
			INCF	FSR,f
			SWAPF	DataArea+0x01,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	INDF
			INCF	FSR,f
; 6
			MOVF	DataArea+0x00,w
			ANDLW	0x0F
			CALL	LED_DisplayDigit
			MOVWF	INDF
			RETURN

#if TEST_MODE
;--------------------------------------------------------------------
ClearDataArea:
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

#endif		; TEST_MODE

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
			RETLW	B'01100011'		; 'o' (upper)	12
			RETLW	B'00111000'		; 'L'
			RETLW	B'00111110'		; 'U'	 Out of Range
LED_Table1_end:
_SpaceSign		EQU	10h			; ' '
_MinusSign		EQU	11h			; '-'
_O_Sign			EQU	12h			; 'o'
_L_Sign			EQU	13h			; 'L'
_U_Sign			EQU	14h			; 'U'

GetSym_n:		RETLW	B'01010100'		; n
GetSym_c:		RETLW	B'01011000'		; c
GetSym_P:		RETLW	B'01110011'		; 'P'

;--------------------------------------------------------------------
ClearScreen:
			MOVLW	_SpaceSign
			CALL	LED_DisplayDigit
			GOTO	FillScreen

;--------------------------------------------------------------------
FillScreen:
			MOVWF	temp		; value to full screen with
			MOVLW	ScreenArea
			MOVWF	FSR
			CLRF	Offset
FillScreen01:
			MOVF	temp,w
			MOVWF	INDF
			INCF	FSR,f
			INCF	Offset,f
			MOVLW	_ScreenAreaLength+1		; 
			SUBWF	Offset,w
			BTFSS	STATUS,Z
			GOTO	FillScreen01
			GOTO	UpdateScreen
;			RETURN

;--------------------------------------------------------------------
; Copies LED data from RAM to external LED registers
UpdateScreen:
			MOVLW	ScreenArea
			MOVWF	FSR
			CLRF	Offset
UpdateScreen01:
			MOVF	INDF,w
			MOVWF	PORTB
			MOVF	Offset,w
			CALL	UpdateCurrentReg

			INCF	FSR,f
			INCF	Offset,f
			MOVLW	_ScreenAreaLength+1		; 
			SUBWF	Offset,w
			BTFSS	STATUS,Z
			GOTO	UpdateScreen01
			RETURN

;--------------------------------------------------------------------
UpdateCurrentReg:
			MOVWF	RAMportA
			BCF	RAMportA,_EnableDC
			MOVF	RAMportA,w
			MOVWF	PORTA
			IORLW	(1<<_EnableDC)
			MOVWF	PORTA
			ANDLW	(1<<_EnableDC)^0xFF
			MOVWF	PORTA
			RETURN

;--------------------------------------------------------------------
;LED_DisplayDigit
;--------------------------------------------------------------------
				END

