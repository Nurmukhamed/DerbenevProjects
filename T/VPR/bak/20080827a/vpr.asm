; Date: 2008-0827
;------- Project '' -------
; Status: in progress

#define CLOCK	D'4000000'
#define	PIC16F688	1
#define DEBUG	0

			LIST P=16F688

#include <p16f688.inc>        ; processor specific variable definitions
;	__CONFIG _CP & _WDT_OFF & _BODEN_OFF & _PWRTE_ON & _HS_OSC & _MCLRE_OFF
	__CONFIG _WDT_OFF & _BOD_OFF & _PWRTE_ON & _INTRC_OSC_NOCLKOUT & _MCLRE_OFF & _IESO_OFF & _FCMEN_OFF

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
	

			TITLE	"PROJECT"		CALL	LED_RefreshInit
			CALL	RelayOff
			CALL	ADC_Init
			CALL	InitButton0
			CALL	InitButton1
; clear display
			CALL	GetSym_Space
			MOVWF	Digit0
			MOVWF	Digit1
			MOVWF	Digit2

			BCF	LED_Flags,_FlashDigit0
			BCF	LED_Flags,_FlashDigit1
			BCF	LED_Flags,_FlashDigit2

			CALL	CheckEE_Valiity
#if 0
 movlw	high 0x0123
 movwf ADC_DataH
 movlw	low 0x0123
 movwf ADC_DataL

			MOVF	ADC_MaxH,w
			SUBWF	ADC_DataH,w
			BTFSS	STATUS,Z
			GOTO	aADC_WaitFinNZ
			MOVF	ADC_MaxL,w
			SUBWF	ADC_DataL,w
aADC_WaitFinNZ:
			BTFSS	STATUS,C
			GOTO	aADC_WaitFin1
; keep maximum value
			MOVF	ADC_DataH,w
			MOVWF	ADC_MaxH
			MOVF	ADC_DataL,w
			MOVWF	ADC_MaxL
aADC_WaitFin1:


		MOVLW	HIGH	D'1024'
		MOVWF	ADC_DataH
		MOVLW	LOW	D'1024'
		MOVWF	ADC_DataL
		CALL	CalculateResult

	MOVLW	0x2A
	GOTO	CriticalError
; TEST
			MOVLW	0x00
			CALL	GetLED_Digit
			MOVWF	Digit0
			MOVLW	0x01
			CALL	GetLED_Digit
			MOVWF	Digit1
			MOVLW	0x02
			CALL	GetLED_Digit
			MOVWF	Digit2
#endif

;--------------------------------------------------------------------
MainCycle:
			CLRWDT
			CALL	ADC_Process
			CALL	LED_Refresh
			CALL	CheckButton0
			CALL	CheckButton1
			CALL	MainProcess
			GOTO	MainCycle

;--------------------------------------------------------------------
MainProcess:
; one-time update only to improve speed
			BTFSS	LED_Flags,_ADC_ResultUpdated
			GOTO	MainProcess1
			BCF	LED_Flags,_ADC_ResultUpdated
			CALL	CopyVoltageToLED

MainProcess1:
			BCF	LED_Flags,_FlashDigit0
			BTFSC	Button1_Flags,_ButtonCurrentlyPressed
			BSF	LED_Flags,_FlashDigit0

			BSF	Digit1,7	; H
			BTFSC	Button0_Flags,_ButtonCurrentlyPressed
			BCF	Digit1,7	; H

			RETURN

;--------------------------------------------------------------------
; write ADC value (VoltageH, VoltageL to LED area in decimal)
CopyVoltageToLED:
			MOVF	VoltageH,w
			MOVWF	BinH
			MOVF	VoltageL,w
			MOVWF	BinL
			BCF	STATUS,C
			RRF	BinH,f
			RRF	BinL,f
			CALL	BIN2BCD
			MOVF	bcd1,f
			BTFSS	STATUS,Z
			GOTO	ResultRangeError
			SWAPF	bcd2,w
			ANDLW	0x0F
			BTFSS	STATUS,Z
			GOTO	ResultRangeError
			MOVF	bcd3,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit0
			SWAPF	bcd3,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit1
			MOVF	bcd2,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit2
			RETURN			

;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
#include	"led7seg.asm"
#include	"refresh.asm"
#include	"buttons.asm"
#include	"bin2bcd1.asm"
#include	"adc688.asm"
#include	"ee688.asm"
#include	"eeprom.asm"

;--------------------------------------------------------------------
UpdateLatch:
; initial state
                        MOVWF   temp
                        MOVF    RAMportC,w
                        BCF     RAMportC,_SH_CP
                        BCF     RAMportC,_ST_CP
                        MOVF    RAMportC,w
                        MOVWF   PORTC
; 7
                        BCF     RAMportC,_DATA
                        BTFSC   temp,7
                        BSF     RAMportC,_DATA
                        MOVF    RAMportC,w
                        MOVWF   PORTC
; latch bit 7
                        BSF     RAMportC,_SH_CP
                        MOVF    RAMportC,w
                        MOVWF   PORTC
                        BCF     RAMportC,_SH_CP
                        MOVF    RAMportC,w
                        MOVWF   PORTC
; 6
                        BCF     RAMportC,_DATA
                        BTFSC   temp,6
                        BSF     RAMportC,_DATA
                        MOVF    RAMportC,w
                        MOVWF   PORTC
; latch bit 6
                        BSF     RAMportC,_SH_CP
                        MOVF    RAMportC,w
                        MOVWF   PORTC
                        BCF     RAMportC,_SH_CP
                        MOVF    RAMportC,w
                        MOVWF   PORTC
; 5
                        BCF     RAMportC,_DATA
                        BTFSC   temp,5
                        BSF     RAMportC,_DATA
                        MOVF    RAMportC,w
                        MOVWF   PORTC
; latch bit 5
                        BSF     RAMportC,_SH_CP
                        MOVF    RAMportC,w
                        MOVWF   PORTC
                        BCF     RAMportC,_SH_CP
                        MOVF    RAMportC,w
                        MOVWF   PORTC
; 4
                        BCF     RAMportC,_DATA
                        BTFSC   temp,4
                        BSF     RAMportC,_DATA
                        MOVF    RAMportC,w
                        MOVWF   PORTC
; latch bit 4
                        BSF     RAMportC,_SH_CP
                        MOVF    RAMportC,w
                        MOVWF   PORTC
                        BCF     RAMportC,_SH_CP
                        MOVF    RAMportC,w
                        MOVWF   PORTC
; 3
                        BCF     RAMportC,_DATA
                        BTFSC   temp,3
                        BSF     RAMportC,_DATA
                        MOVF    RAMportC,w
                        MOVWF   PORTC
; latch bit 3
                        BSF     RAMportC,_SH_CP
                        MOVF    RAMportC,w
                        MOVWF   PORTC
                        BCF     RAMportC,_SH_CP
                        MOVF    RAMportC,w
                        MOVWF   PORTC
; 2
                        BCF     RAMportC,_DATA
                        BTFSC   temp,2
                        BSF     RAMportC,_DATA
                        MOVF    RAMportC,w
                        MOVWF   PORTC
; latch bit 2
                        BSF     RAMportC,_SH_CP
                        MOVF    RAMportC,w
                        MOVWF   PORTC
                        BCF     RAMportC,_SH_CP
                        MOVF    RAMportC,w
                        MOVWF   PORTC

; 1
                        BCF     RAMportC,_DATA
                        BTFSC   temp,1
                        BSF     RAMportC,_DATA
                        MOVF    RAMportC,w
                        MOVWF   PORTC
; latch bit 1
                        BSF     RAMportC,_SH_CP
                        MOVF    RAMportC,w
                        MOVWF   PORTC
                        BCF     RAMportC,_SH_CP
                        MOVF    RAMportC,w
                        MOVWF   PORTC
; 0
                        BCF     RAMportC,_DATA
                        BTFSC   temp,0
                        BSF     RAMportC,_DATA
                        MOVF    RAMportC,w
                        MOVWF   PORTC
; latch bit 0
                        BSF     RAMportC,_SH_CP
                        MOVF    RAMportC,w
                        MOVWF   PORTC
                        BCF     RAMportC,_SH_CP
                        MOVF    RAMportC,w
                        MOVWF   PORTC
; latch final value
                        BSF     RAMportC,_ST_CP
                        MOVF    RAMportC,w
                        MOVWF   PORTC
                        BCF     RAMportC,_ST_CP
                        MOVF    RAMportC,w
                        MOVWF   PORTC


                        RETURN

;--------------------------------------------------------------------
CriticalError:
			MOVWF	ErrorCode
			MOVLW	0x0E
			CALL	GetLED_Digit
			CALL	SetSegH
			MOVWF	Digit2
; show error code
			MOVF	ErrorCode,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit0
			SWAPF	ErrorCode,w
			ANDLW	0x0F
			CALL	GetLED_Digit
			MOVWF	Digit1
CriticalErrorLoop:
			CLRWDT
			CALL	LED_Refresh
			GOTO	CriticalErrorLoop
						
;--------------------------------------------------------------------
RelayOn:
			BSF	RAMportA,_Relay
			MOVF	RAMportA,w
			MOVWF	PORTA
			RETURN
;--------------------------------------------------------------------
RelayOff:
			BCF	RAMportA,_Relay
			MOVF	RAMportA,w
			MOVWF	PORTA
			RETURN
			
;--------------------------------------------------------------------
; in: ADC_DataH, ADC_DataL
; out: ResultVoltage
CalculateResult:
;			CLRF	ADC_ResultG
			MOVF	ADC_DataH,w
			MOVWF	ADC_ResultH
			MOVF	ADC_DataL,w
			MOVWF	ADC_ResultL
; ADC_Result*=2
			MOVF	ADC_ResultH,w
			ADDWF	ADC_ResultH,f
			MOVF	ADC_ResultL,w
			ADDWF	ADC_ResultL,f
			BTFSC	STATUS,C
			INCF	ADC_ResultH,f
; ADC_Result*=2
			MOVF	ADC_ResultH,w
			ADDWF	ADC_ResultH,f
			MOVF	ADC_ResultL,w
			ADDWF	ADC_ResultL,f
			BTFSC	STATUS,C
			INCF	ADC_ResultH,f
; +ADC_Data
			MOVF	ADC_DataH,w
			ADDWF	ADC_ResultH,f
			MOVF	ADC_DataL,w
			ADDWF	ADC_ResultL,f
			BTFSC	STATUS,C
			INCF	ADC_ResultH,f
;
			MOVF	ADC_ResultH,w
			MOVWF	TempH
			MOVF	ADC_ResultL,w
			MOVWF	TempL
; ADC_Result*=2
			MOVF	ADC_ResultH,w
			ADDWF	ADC_ResultH,f
			MOVF	ADC_ResultL,w
			ADDWF	ADC_ResultL,f
			BTFSC	STATUS,C
			INCF	ADC_ResultH,f
; ADC_Result*=2
			MOVF	ADC_ResultH,w
			ADDWF	ADC_ResultH,f
			MOVF	ADC_ResultL,w
			ADDWF	ADC_ResultL,f
			BTFSC	STATUS,C
			INCF	ADC_ResultH,f
; +Temp
			MOVF	TempH,w
			ADDWF	ADC_ResultH,f
			MOVF	TempL,w
			ADDWF	ADC_ResultL,f
			BTFSC	STATUS,C
			INCF	ADC_ResultH,f
; /4
			BCF	STATUS,C
			RRF	ADC_ResultH,f
			RRF	ADC_ResultL,f
			BCF	STATUS,C
			RRF	ADC_ResultH,f
			RRF	ADC_ResultL,f
			RETURN

;--------------------------------------------------------------------
CheckEE_Valiity:
; verify checksum
			MOVLW	EE_ChecksumH
			MOVWF	EE_Address
			CALL	EE_Read
			SUBLW	HIGH	_EE_ChecksumValue
			BTFSS	STATUS,Z
			GOTO	CheckEE_ValiityErr
			MOVLW	EE_ChecksumL
			MOVWF	EE_Address
			CALL	EE_Read
			SUBLW	LOW	_EE_ChecksumValue
			BTFSS	STATUS,Z
			GOTO	CheckEE_ValiityErr
; checksum is OK
			RETURN
CheckEE_ValiityErr:
; set default values
; set checksum
			MOVLW	EE_ChecksumH
			MOVWF	EE_Address
			MOVLW	HIGH _EE_ChecksumValue
			MOVWF	EE_Data
			CALL	EE_Write
			MOVLW	EE_ChecksumL
			MOVWF	EE_Address
			MOVLW	LOW _EE_ChecksumValue
			MOVWF	EE_Data
			CALL	EE_Write
; Default MinVoltage
			MOVLW	EE_MinVoltageH
			MOVWF	EE_Address
			MOVLW	HIGH _DefaultMinVoltage
			MOVWF	EE_Data
			CALL	EE_Write
			MOVLW	EE_MinVoltageL
			MOVWF	EE_Address
			MOVLW	LOW _DefaultMinVoltage
			MOVWF	EE_Data
			CALL	EE_Write
; Default MaxVoltage
			MOVLW	EE_MaxVoltageH
			MOVWF	EE_Address
			MOVLW	HIGH _DefaultMaxVoltage
			MOVWF	EE_Data
			CALL	EE_Write
			MOVLW	EE_MaxVoltageL
			MOVWF	EE_Address
			MOVLW	LOW _DefaultMaxVoltage
			MOVWF	EE_Data
			CALL	EE_Write

			RETURN

;--------------------------------------------------------------------
PowerOnInit:
#if PIC16F688
; Set Bank 0 (00h-7fh)
			BCF	STATUS,RP1
			BCF	STATUS,RP0

			CLRF	INTCON

; turn off comparators
			CLRF	PORTA
			MOVLW	(1<<CM0)|(1<<CM1)|(1<<CM2)
			MOVWF	CMCON0

			CLRF	PIR1
; calibration
;			MOVLW	0xFF	; Maximum frequency
			MOVLW	0x80	; center frequency

;			BSF	STATUS,RP0
;	        	MOVWF	OSCCAL & 0x7F

;			MOVLW	(1<<NOT_GPPU)|(1<<INTEDG)|(1<<PSA)|(1<<PS2)|(1<<PS1)|(1<<PS0)
;			MOVWF	OPTION_REG & 0x7F
;			BCF	STATUS,RP0


; select internal 8MHz frequency
			BSF	STATUS,RP0
			MOVLW	(1<<IRCF2)|(1<<IRCF1)|(1<<IRCF0)|(1<<SCS)
			MOVWF	OSCCON
			BCF	STATUS,RP0

; initialize PORTC
			BCF	STATUS,RP0
			CLRF	PORTC
			BSF		STATUS,RP0
;			MOVLW	0x01				; set only one ANALOG input (RA0)
	MOVLW	0x00
			MOVWF	ANSEL				; set PORTC as DIGITAL I/O
			MOVLW	_Init_C
			MOVWF	PORTC	; TRISC		; Set data direction for PORTC
			BCF		STATUS,RP0			

#endif
; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
			MOVLW	_Init_A
			MOVWF	PORTA	; TRISA		; Set data direction for PORTA
			BCF	STATUS,RP0

			RETURN

;--------------------------------------------------------------------
			END
