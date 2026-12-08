; Date: 2002-1130
;------- Project '' -------
; Status: initial

#define CLOCK	D'4000000'
#define	PIC16F628	1
#define DEBUG	0

; settings only for PC terminal
#define PARITY	0

; 0 is for ADM202JN
#define T_TX_INVERTED	0
#define T_RX_INVERTED	0

		TITLE	"PROJECT"
		LIST P=16F628
#include <p16f628.inc>        ; processor specific variable definitions
	__CONFIG _CP_ALL & _WDT_OFF & _BODEN_OFF & _PWRTE_ON & _XT_OSC & _MCLRE_OFF & _LVP_OFF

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
#if 0
aaa:
		CALL	T_GetChar
		CALL	T_SendChar
		MOVLW	0x55
		CALL	T_SendChar
		goto	aaa
#endif

;--------------------------------------------------------------------
MainCycle:
			CLRWDT
		CALL	T_GetChar
		MOVWF	KeyCode
		MOVLW	'1'
		SUBWF	KeyCode,w
		BTFSC	STATUS,Z
		GOTO	Command01
			CALL	LCD_StatusRead
			CALL	DisplayHexValue
MainCycleC:
			GOTO	MainCycle

;--------------------------------------------------------------------
Command01:
			CALL	LCD_DisplayInit
			GOTO	MainCycleC

;--------------------------------------------------------------------
_HomeAddress		EQU	0x0200
_GraphicsAreaSet	EQU	D'240'/D'8'
_TextHomeAddress	EQU	0x0000
_TextAreaSet		SET	_GraphicsAreaSet

LCD_DisplayInit:

; send set 'GRAPHICS HOME ADDRESS' command
LCD_DisplayInit01:
			CALL	LCD_ReadyCheck
			BTFSS	STATUS,Z
			GOTO	LCD_DisplayInit01
			MOVLW	LOW	_HomeAddress
			CALL	LCD_SendData
LCD_DisplayInit02:
			CALL	LCD_ReadyCheck
			BTFSS	STATUS,Z
			GOTO	LCD_DisplayInit02
			MOVLW	HIGH	_HomeAddress
			CALL	LCD_SendData
LCD_DisplayInit03:
			CALL	LCD_ReadyCheck
			BTFSS	STATUS,Z
			GOTO	LCD_DisplayInit03

			MOVLW	0x42			; command code
			CALL	LCD_SendCommand

; send set 'GRAPHICS AREA SET' command
LCD_DisplayInit04:
			CALL	LCD_ReadyCheck
			BTFSS	STATUS,Z
			GOTO	LCD_DisplayInit04
			MOVLW	LOW	_GraphicsAreaSet
			CALL	LCD_SendData
LCD_DisplayInit05:
			CALL	LCD_ReadyCheck
			BTFSS	STATUS,Z
			GOTO	LCD_DisplayInit05
			MOVLW	HIGH	_GraphicsAreaSet
			CALL	LCD_SendData
LCD_DisplayInit06:
			CALL	LCD_ReadyCheck
			BTFSS	STATUS,Z
			GOTO	LCD_DisplayInit06

			MOVLW	0x43			; command code
			CALL	LCD_SendCommand

; send set 'TEXT HOME ADDRESS' command
LCD_DisplayInit07:
			CALL	LCD_ReadyCheck
			BTFSS	STATUS,Z
			GOTO	LCD_DisplayInit07
			MOVLW	LOW	_TextHomeAddress
			CALL	LCD_SendData
LCD_DisplayInit08:
			CALL	LCD_ReadyCheck
			BTFSS	STATUS,Z
			GOTO	LCD_DisplayInit08
			MOVLW	HIGH	_TextHomeAddress
			CALL	LCD_SendData
LCD_DisplayInit09:
			CALL	LCD_ReadyCheck
			BTFSS	STATUS,Z
			GOTO	LCD_DisplayInit09

			MOVLW	0x40			; command code
			CALL	LCD_SendCommand

; send set 'TEXT HOME ADDRESS' command
LCD_DisplayInit10:
			CALL	LCD_ReadyCheck
			BTFSS	STATUS,Z
			GOTO	LCD_DisplayInit10
			MOVLW	LOW	_TextAreaSet
			CALL	LCD_SendData
LCD_DisplayInit11:
			CALL	LCD_ReadyCheck
			BTFSS	STATUS,Z
			GOTO	LCD_DisplayInit11
			MOVLW	HIGH	_TextAreaSet
			CALL	LCD_SendData
LCD_DisplayInit12:
			CALL	LCD_ReadyCheck
			BTFSS	STATUS,Z
			GOTO	LCD_DisplayInit12

			MOVLW	0x41			; command code
			CALL	LCD_SendCommand

; send set 'MODE SET' command
LCD_DisplayInit13:
			CALL	LCD_ReadyCheck
			BTFSS	STATUS,Z
			GOTO	LCD_DisplayInit13

			MOVLW	0x80
			CALL	LCD_SendCommand
; send set 'DISPLAY MODE' command
LCD_DisplayInit14:
			CALL	LCD_ReadyCheck
			BTFSS	STATUS,Z
			GOTO	LCD_DisplayInit14

			MOVLW	0x9F
			CALL	LCD_SendCommand

			RETURN

;--------------------------------------------------------------------
; out: zero flag is set if ready
LCD_ReadyCheck:
			CALL	LCD_StatusRead
			ANDLW	(1<<_Ready0)|(1<<_Ready1)
			SUBLW	(1<<_Ready0)|(1<<_Ready1)
			BTFSS	STATUS,Z
			GOTO	LCD_ReadyCheckNR
; ready
			BSF	STATUS,Z
			RETLW	0x00
; not ready
LCD_ReadyCheckNR:
			BCF	STATUS,Z
			RETLW	0x01

;--------------------------------------------------------------------
LCD_StatusRead:
			CALL	DeactivateCE
			CALL	SetCommandMode
			CALL	DeactivateWR
			CALL	SetDataDirLCDtoPIC
			CALL	ActivateRD
			CALL	ActivateCE
			MOVF	PORTB,w
			MOVWF	Status
			CALL	DeactivateCE
			CALL	DeactivateRD
			CALL	SetDataDirPICtoLCD
			MOVF	Status,w
			RETURN

;--------------------------------------------------------------------
; in: W=command
LCD_SendCommand:
			MOVWF	Command
			CALL	SetDataDirPICtoLCD
			MOVF	Command,w
			MOVWF	PORTB
			CALL	SetCommandMode
			CALL	DeactivateRD
			CALL	ActivateWR
			CALL	ActivateCE
			CALL	DeactivateCE
			CALL	DeactivateWR
			CALL	SetDataDirLCDtoPIC
			RETURN

;--------------------------------------------------------------------
; in: W=data
LCD_SendData:
			MOVWF	Command
			CALL	SetDataDirPICtoLCD
			MOVF	Command,w
			MOVWF	PORTB
			CALL	SetDataMode
			CALL	DeactivateRD
			CALL	ActivateWR
			CALL	ActivateCE
			CALL	DeactivateCE
			CALL	DeactivateWR
			CALL	SetDataDirLCDtoPIC
			RETURN

;--------------------------------------------------------------------
ActivateRD:
			BCF	RAMportA,_NotRD
			GOTO	UpdatePortA
;--------------------------------------------------------------------
DeactivateRD:
			BSF	RAMportA,_NotRD
			GOTO	UpdatePortA
;--------------------------------------------------------------------
ActivateWR:
			BCF	RAMportA,_NotWR
			GOTO	UpdatePortA
;--------------------------------------------------------------------
DeactivateWR:
			BSF	RAMportA,_NotWR
			GOTO	UpdatePortA
;--------------------------------------------------------------------
SetCommandMode:
			BSF	RAMportA,_Command
			GOTO	UpdatePortA
;--------------------------------------------------------------------
SetDataMode:
			BCF	RAMportA,_Command
			GOTO	UpdatePortA
;--------------------------------------------------------------------
ActivateCE:
			BCF	RAMportA,_NotCE
			GOTO	UpdatePortA
;--------------------------------------------------------------------
DeactivateCE:
			BSF	RAMportA,_NotCE
			GOTO	UpdatePortA

;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

;----------------- Display Hexadecimal Value (Byte) -----------------
DisplayHexValue:
			MOVWF	HexValue
			SWAPF	HexValue,w
			ANDLW	0Fh
			SUBLW	.10-1
			BTFSC	STATUS,C
			GOTO	Number
; Letter (A..F)
			XORLW	0FFh
			ADDLW	'A'
			GOTO	Number1
Number:
			ADDLW	0F6h	; =-10
			XORLW	0FFh
			ADDLW	'0'
Number1:
			CALL	T_SendChar
LowerBits:
			MOVF	HexValue,w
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
			CALL	T_SendChar
LowerBitsL:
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
			CLRWDT
#if T_RX_INVERTED
			BTFSS	PORTA,_TRX
#else
			BTFSC	PORTA,_TRX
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
			BTFSS	PORTA,_TRX
#else
			BTFSC	PORTA,_TRX
#endif
			GOTO	T_RX_Error_
			CALL	RS232_Delay2R
; Get 8 bits
; 0
#if T_RX_INVERTED
			BTFSS	PORTA,_TRX
#else
			BTFSC	PORTA,_TRX
#endif
			BSF	RX_TempChar,0
			CALL	RS232_Delay2R
; 1
#if T_RX_INVERTED
			BTFSS	PORTA,_TRX
#else
			BTFSC	PORTA,_TRX
#endif
			BSF	RX_TempChar,1
			CALL	RS232_Delay2R
; 2
#if T_RX_INVERTED
			BTFSS	PORTA,_TRX
#else
			BTFSC	PORTA,_TRX
#endif
			BSF	RX_TempChar,2
			CALL	RS232_Delay2R
; 3
#if T_RX_INVERTED
			BTFSS	PORTA,_TRX
#else
			BTFSC	PORTA,_TRX
#endif
			BSF	RX_TempChar,3
			CALL	RS232_Delay2R
; 4
#if T_RX_INVERTED
			BTFSS	PORTA,_TRX
#else
			BTFSC	PORTA,_TRX
#endif
			BSF	RX_TempChar,4
			CALL	RS232_Delay2R
; 5
#if T_RX_INVERTED
			BTFSS	PORTA,_TRX
#else
			BTFSC	PORTA,_TRX
#endif
			BSF	RX_TempChar,5
			CALL	RS232_Delay2R
; 6
#if T_RX_INVERTED
			BTFSS	PORTA,_TRX
#else
			BTFSC	PORTA,_TRX
#endif
			BSF	RX_TempChar,6
			CALL	RS232_Delay2R
; 7
#if T_RX_INVERTED
			BTFSS	PORTA,_TRX
#else
			BTFSC	PORTA,_TRX
#endif
			BSF	RX_TempChar,7
			CALL	RS232_Delay2R

#if PARITY
#if T_RX_INVERTED
			BTFSS	PORTA,_TRX
#else
			BTFSC	PORTA,_TRX
#endif
			BCF	Flag,_Parity
			CALL	RS232_Delay2R
#endif
; Check Stop bit - should be always 1
#if T_RX_INVERTED
			BTFSC	PORTA,_TRX
#else
			BTFSS	PORTA,_TRX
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

#if CLOCK==D'4000000'
; OK
#else
	Error "Different Clock Speed"
#endif
RS232_Delay:	; 114 commands here (incl. CALL)
;#if !DEBUG
; half period == 120 commands
			MOVLW	.10-.4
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
;			GOTO	$+1

;			GOTO	$+1
;			GOTO	$+1
;#endif
			RETURN

;--------------------------------------------------------------------
RS232_Delay2R:
			CALL	DelayN08
;--------------------------------------------------------------------
RS232_Delay2:
; delay full period of required frequency
; for 4.000MHz resonator and 9600 bits/sec
; 1 command=1 mks
; Period T=4000000/9600=104.1667 commands
#if CLOCK==D'4000000'
; OK
#else
	Error "Different Clock Speed"
#endif
;#if !DEBUG
; period == 240-136 commands ; 230-136 here (including CALL)
			MOVLW	.22-.14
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
			BCF	RAMportA,_TTX
			MOVF	RAMportA,w
			MOVWF	PORTA
			GOTO	RS232_Delay2
T_TX_OUT01_:		
			BSF	RAMportA,_TTX
			MOVF	RAMportA,w
			MOVWF	PORTA
			GOTO	RS232_Delay2

			RETURN

;--------------------------------------------------------------------
DelayN08:
			GOTO	$+1
			GOTO	$+1
			RETURN

;--------------------------------------------------------------------
Init:
#if T_TX_INVERTED
			MOVLW	0x00	; (1<<_TX1)	;^
#else
			MOVLW	1<<_TTX
#endif
			MOVWF	RAMportA
			CALL	UpdatePortA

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
SetDataDirPICtoLCD:
; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
			MOVLW	_Init_B
			MOVWF	PORTB	; TRISB		; Set data direction for PORTB
			BCF	STATUS,RP0		; back to bank 0
			RETURN

;--------------------------------------------------------------------
SetDataDirLCDtoPIC:
; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
			MOVLW	_Init_B1
			MOVWF	PORTB	; TRISB		; Set data direction for PORTB
			BCF	STATUS,RP0		; back to bank 0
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
			MOVLW	_Init_B1
			MOVWF	PORTB	; TRISB		; Set data direction for PORTB
			BCF	STATUS,RP0

			CLRF	PORTA		;
			CLRF	PORTB		;
			CLRF	RAMportA
			CLRF	RAMportB
			RETURN

			END
