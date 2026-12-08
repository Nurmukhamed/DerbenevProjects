; Date: 2005-0211
;------- Project 'NK2280i Keyboard Interface' -------
; Status: in progress

#define CLOCK	D'7372800'
#define	PIC16F870	1
#define DEBUG	0
			TITLE	"PROJECT"

			LIST P=16F870
#include <p16f870.inc>        ; processor specific variable definitions
	__CONFIG _CP_OFF & _HS_OSC & _WDT_OFF & _DEBUG_OFF & _WRT_ENABLE_OFF & _CPD_OFF & _LVP_OFF & _BODEN_ON & _PWRTE_ON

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
; in: w=0x00..0x07
; out: Zero flag is set if OK
GetBitMask:
			MOVWF	Offset
; range check
		MOVLW	0x07+1	; maximum value
		SUBWF	Offset,w
		BTFSC	STATUS,C
		GOTO	GetBitmaskError
			MOVLW	LOW	BitMaskTable	;
			ADDWF	Offset,f
			MOVLW	HIGH	BitMaskTable
			BTFSC	STATUS,C
			ADDLW	0x01
			MOVWF	PCLATH

			MOVF	Offset,w
#if (BitMaskTable>>8)!=(BitMaskTableEnd>>8)
	Error "Segment Error"
#endif
; Result is OK
			BSF	STATUS,Z
			MOVWF	PCL			; load computed offset in PCL
BitMaskTable:
			RETLW	0x01
			RETLW	0x02
			RETLW	0x04
			RETLW	0x08
			RETLW	0x10
			RETLW	0x20
			RETLW	0x40
			RETLW	0x80
BitMaskTableEnd:
GetBitmaskError:
; Result is Error
			BCF	STATUS,Z
			RETLW	0x00

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit
			CALL	InitPorts
			CALL	ActLED_Off
			CALL	PowerupDelay

			BCF	Flag,_LED_On
			CALL	ClearElapsedTime
			CALL	SetLED_Timeout
			CALL	UpdateLED
MainCycleInit:
			BCF	Flag,_DialingInProgress
			MOVLW	_StatusReady
			MOVWF	ReplyByte
			CALL	GetReadyForInterrupts
;--------------------------------------------------------------------
MainCycle:
			CLRWDT
#if 1
; check dialout counter
			BTFSS	Flag,_DialingInProgress
			GOTO	MainCycle00a

			MOVF	DialDurationCounterL,w
			IORWF	DialDurationCounterH,w
			BTFSC	STATUS,Z
			GOTO	MainCycle00b
			DECF	DialDurationCounterL,f
			INCF	DialDurationCounterL,w
			BTFSC	STATUS,Z
			DECF	DialDurationCounterH,f
			GOTO	MainCycle00a
MainCycle00b:
; dialout finished - turn buttons off
			CALL	ButtonRelease
; update status
			MOVLW	_StatusReady
			MOVWF	ReplyByte
; reset flag
			BCF	Flag,_DialingInProgress

;			GOTO	MainCycle00a
MainCycle00a:
#endif

#if 1
; update LED
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z
			GOTO	MainCycle02
			CALL	ClearElapsedTime
			CALL	SetLED_Timeout		; toggle LED
			CALL	UpdateLED
MainCycle02:
#endif

#if 1
; Data processing code here
; $$$
			BTFSS	ISR_Flag,_TransferCompleted
			GOTO	MainCycle02c
; Transfer cycle completed, check validity
			MOVLW	_SyncByte
			SUBWF	SyncByte,w
;;			BTFSS	STATUS,Z
;;			GOTO	MainCycle02_Error	; transfer error
; sync byte verified
; check command byte
			MOVF	CommandByte,w
			BTFSS	STATUS,Z
			GOTO	MainCycle00c
; NOP command (just send status)
			GOTO	MainCycle02b
MainCycle00c:

; 0x01..0x0E - button to press (as specified in the file const.asm)
; $$$ range check
; update status
			MOVLW	_StatusDialing
			MOVWF	ReplyByte
			BSF	Flag,_DialingInProgress
; initialize dialling process
; turn LED on
			BSF	Flag,_LED_On
			CALL	ClearElapsedTime
			CALL	SetLED_TimeoutDial
			CALL	UpdateLED

			MOVF	CommandByte,w
;;			CALL	ButtonPress
; initialize duration counter
			MOVLW	HIGH	_DialoutDuration
			MOVWF	DialDurationCounterH
			MOVLW	LOW	_DialoutDuration
			MOVWF	DialDurationCounterL

			GOTO	MainCycle02b
MainCycle02_Error:
#if 1
; REMOVE LATER
; $$$
		CLRF	INTCON
; write to EEPROm for testing and halt
		MOVLW	0x00
		MOVWF	EE_Address
		MOVF	SyncByte,w
		MOVWF	EE_Data
		CALL	EE_Write

		INCF	EE_Address,f
		MOVF	CommandByte,w
		MOVWF	EE_Data
		CALL	EE_Write

		INCF	EE_Address,f
		MOVF	ReplyByte,w
		MOVWF	EE_Data
		CALL	EE_Write

		CALL	ActLED_On
aaa:
		CLRF	INTCON
		CLRWDT
		GOTO	aaa
#endif
MainCycle02b:
			CALL	GetReadyForInterrupts
			GOTO	MainCycle02c
MainCycle02c:
#endif

; check RESET condition (KCLOCK is HIGH and longer than specified duration)
			BTFSC	PORTB,_KCLOCK
			GOTO	MainCycle03
; LOW
			CALL	PreloadCounter
			GOTO	MainCycle04
MainCycle03:
; HIGH
			CALL	DecCounter
			BTFSS	STATUS,Z
			GOTO	MainCycle04
; timeout occured - 'RESET'

#if 1
; RESET_TEST
; re-initialize LED
			BSF	Flag,_LED_On
			CALL	ClearElapsedTime
			CALL	SetLED_Timeout01
			CALL	UpdateLED
#endif
			CALL	PreloadCounter
			GOTO	MainCycleInit	; MainCycle04
MainCycle04:
#if 1
; Check INIT condition (prepare for data) 
; KCLOCK is LOW and longer than specified duration
; $$$
#endif

			GOTO	MainCycle
;--------------------------------------------------------------------
#include	"eeprom.asm"
;--------------------------------------------------------------------
; for RESET
_CounterValue		EQU	D'50000'
PreloadCounter:
			MOVLW	HIGH	_CounterValue
			MOVWF	CounterH
			MOVLW	LOW	_CounterValue
			MOVWF	CounterL
			RETURN
;--------------------------------------------------------------------
; out: zero flag is set if 0x0000
DecCounter:
; skip if 0x0000
			MOVF	CounterH,w
			IORWF	CounterL,w
			BTFSC	STATUS,Z
			GOTO	DecCounterRet	; 0x0000
			DECF	CounterL,f
			INCF	CounterL,w
			BTFSC	STATUS,Z
			DECF	CounterH,f
			BCF	STATUS,Z
DecCounterRet:
			RETURN

;--------------------------------------------------------------------
UpdateLED:
			BTFSC	Flag,_LED_On
			BSF	RAMportA,_ActLED
			BTFSS	Flag,_LED_On
			BCF	RAMportA,_ActLED
			GOTO	UpdatePortA

;--------------------------------------------------------------------
; toggle LED
SetLED_Timeout:
			MOVLW	(1<<_LED_On)
			XORWF	Flag,f
			BTFSS	Flag,_LED_On
			CALL	SetLED_OffTimeout
			BTFSC	Flag,_LED_On
			CALL	SetLED_OnTimeout

			RETURN
;--------------------------------------------------------------------
; mod: SyncByte, CommandByte, ReplyByte, ISR_BitMask, DataPointer, [NOP]
; mod: ISR_Flag: _InterruptOccured,_TransferCompleted
IntHandle:
; read KDATA bit
			BCF	ISR_Flag,_DataBit
			BTFSC	KDATA
			BSF	ISR_Flag,_DataBit
; keep registers
			MOVWF	IntKeepW
			SWAPF	STATUS,w
			CLRF	STATUS		; set page 0
			MOVWF	IntKeepStatus
			MOVF	PCLATH,w
			MOVWF	IntKeepPCLATH
			CLRF	PCLATH		; set page 0

; check what kind of interrupt is here
;			BTFSS	INTCON,INTF
;			GOTO	IntHandleFin	; 
; clear interrupt flag
			BCF	INTCON,INTF
; ISR code is here
; read current bit to desired location
			MOVF	DataPointer,w
			BTFSS	STATUS,Z
			GOTO	IntHandle02
; current is Sync byte
			BTFSS	ISR_Flag,_DataBit
			GOTO	IntHandle01a	; '0'
; '1'
; check overflow condition
			MOVF	ISR_BitMask,w
			BTFSC	STATUS,Z
			GOTO	IntHandle01_Error
			IORWF	SyncByte,f
IntHandle01a:
			BCF	STATUS,C
			RRF	ISR_BitMask,f
; check if next byte
			BTFSS	STATUS,C
			GOTO	IntHandleFin
			BSF	ISR_BitMask,7	; prepare the mask for second byte
			INCF	DataPointer,f
			GOTO	IntHandleFin
IntHandle01_Error:
; $$$
			GOTO	IntHandleFin
IntHandle02:
; check if current position is CommandByte
			DECF	DataPointer,w
			BTFSS	STATUS,Z
			GOTO	IntHandle03
; current is Command byte
			BTFSS	ISR_Flag,_DataBit
			GOTO	IntHandle02a	; '0'
; '1'
; check overflow condition
			MOVF	ISR_BitMask,w
			BTFSC	STATUS,Z
			GOTO	IntHandle01_Error
			IORWF	CommandByte,f
IntHandle02a:
			BCF	STATUS,C
			RRF	ISR_BitMask,f
; check if next byte
			BTFSS	STATUS,C
			GOTO	IntHandleFin
			BSF	ISR_BitMask,7	; prepare the mask for second byte
			INCF	DataPointer,f
			GOTO	IntHandleFin
IntHandle03:
; check if current position is ReplyByte
			MOVLW	0x02
			SUBWF	DataPointer,w
			BTFSS	STATUS,Z
			GOTO	IntHandle04
; verify sync byte validity
			MOVLW	_SyncByte
			SUBWF	SyncByte,w
			BTFSS	STATUS,Z
			GOTO	IntHandleFin01
; sync byte valid

; Reply - Change port to output
			BSF	STATUS,RP0	; bank1
			BCF	KDATA
			BCF	STATUS,RP0	; bank0
;	MOVLW	0xCC
;	MOVWF	ReplyByte

; check overflow condition
			MOVF	ISR_BitMask,w
			BTFSC	STATUS,Z
			GOTO	IntHandle01_Error
		ANDWF	SyncByte,w
;;			ANDWF	ReplyByte,w
; set data
		BTFSS	STATUS,Z
		BSF	KDATA
		BTFSC	STATUS,Z
		BCF	KDATA

			BCF	STATUS,C
			RRF	ISR_BitMask,f
; check if next byte
			BTFSS	STATUS,C
			GOTO	IntHandleFin
			BSF	ISR_BitMask,7	; prepare the mask for second byte
			INCF	DataPointer,f
; check 
			GOTO	IntHandleFin
IntHandle04:
; finished all [NOP] - set KDATA for INPUT
			BSF	STATUS,RP0	; bank1
			BSF	KDATA
			BCF	STATUS,RP0	; bank0

; set flag
IntHandleFin01:
			BSF	ISR_Flag,_TransferCompleted
			GOTO	IntHandleFin
IntHandleFin:
;			BSF	ISR_Flag,_InterruptOccured
; restore registers
			MOVF	IntKeepPCLATH,w
			MOVWF	PCLATH
			SWAPF	IntKeepStatus,w
			MOVWF	STATUS
			SWAPF	IntKeepW,f
			SWAPF	IntKeepW,w
			RETFIE

;--------------------------------------------------------------------
IntClearPointers:
; disable interrupts
			BCF	INTCON,GIE
			CLRF	SyncByte
			CLRF	CommandByte
			CLRF	DataPointer
; enable interrupts
			BSF	INTCON,GIE
			RETURN
;--------------------------------------------------------------------
GetReadyForInterrupts:
; initialize variables
			CLRF	SyncByte
			CLRF	CommandByte
			CLRF	DataPointer

			MOVLW	0x80
			MOVWF	ISR_BitMask

			BCF	ISR_Flag,_TransferCompleted

; set "falling edge" for RB0 interrupt
			BSF	STATUS,RP0
			BCF	OPTION_REG & 0x7F,INTEDG
			BCF	STATUS,RP0
; disable interrupts
;		BCF	INTCON,GIE
;		BCF	INTCON,INTE
			CLRF	INTCON
; another time for sure
			BTFSC	INTCON,GIE
			BCF	INTCON,GIE
; reset result flag
			BCF	INTCON,INTF
; re-enable interrupts
			BSF	INTCON,INTE
			BSF	INTCON,GIE
			RETURN

;--------------------------------------------------------------------
ActLED_Off:
			BCF	RAMportA,_ActLED
			GOTO	UpdatePortA

;--------------------------------------------------------------------
ActLED_On:
			BSF	RAMportA,_ActLED
			GOTO	UpdatePortA

;--------------------------------------------------------------------
InitPorts:
			MOVLW	((1<<_Button01)|(1<<_Button02)|(1<<_Button03)|(1<<_Button04)|(1<<_Button05)|(1<<_Button06))^0xFF
			ANDWF	RAMportB,f
			CALL	UpdatePortB
			MOVLW	((1<<_Button07)|(1<<_Button08)|(1<<_Button09)|(1<<_Button10)|(1<<_Button11)|(1<<_Button12)|(1<<_Button13)|(1<<_Button14))^0xFF
			ANDWF	RAMportC,f
			CALL	UpdatePortC
			RETURN

;--------------------------------------------------------------------
UpdatePortA:
			MOVF	RAMportA,w
			MOVWF	PORTA
			RETURN
;--------------------------------------------------------------------
UpdatePortB:
			MOVF	RAMportB,w
			MOVWF	PORTB
			RETURN
;--------------------------------------------------------------------
UpdatePortC:
			MOVF	RAMportC,w
			MOVWF	PORTC
			RETURN


;--------------------------------------------------------------------
_LED_OnTimeout		EQU	D'1000'		;
_LED_OnTimeoutG		EQU	D'0'
SetLED_OnTimeout:
			MOVLW	_LED_OnTimeoutG
			MOVWF	TimeoutG
			MOVLW	HIGH	_LED_OnTimeout
			MOVWF	TimeoutH
			MOVLW	LOW	_LED_OnTimeout
			MOVWF	TimeoutL
			RETURN
;--------------------------------------------------------------------
_LED_OffTimeout		EQU	D'1000'		;
_LED_OffTimeoutG	EQU	D'3'
SetLED_OffTimeout:
			MOVLW	_LED_OffTimeoutG
			MOVWF	TimeoutG
			MOVLW	HIGH	_LED_OffTimeout
			MOVWF	TimeoutH
			MOVLW	LOW	_LED_OffTimeout
			MOVWF	TimeoutL
			RETURN
;--------------------------------------------------------------------
_LED_Timeout01		EQU	D'50000'		;
_LED_Timeout01G		EQU	D'0'
SetLED_Timeout01:
			MOVLW	_LED_Timeout01G
			MOVWF	TimeoutG
			MOVLW	HIGH	_LED_Timeout01
			MOVWF	TimeoutH
			MOVLW	LOW	_LED_Timeout01
			MOVWF	TimeoutL
			RETURN
;--------------------------------------------------------------------
SetLED_TimeoutDial:
_LED_TimeoutDial	EQU	D'5000'		;
_LED_TimeoutDialG	EQU	D'0'
SetLED_TimeoutDial:
			MOVLW	_LED_TimeoutDialG
			MOVWF	TimeoutG
			MOVLW	HIGH	_LED_TimeoutDial
			MOVWF	TimeoutH
			MOVLW	LOW	_LED_TimeoutDial
			MOVWF	TimeoutL
			RETURN
;--------------------------------------------------------------------
; Timing: 7 (including CALL)
ClearElapsedTime:
			CLRF	ElapsedTimeG
			CLRF	ElapsedTimeH
			CLRF	ElapsedTimeL
			RETURN

;--------------------------------------------------------------------
; Timing: 9 commands (incl. CALL)
IncElapsedTime:
			INCFSZ	ElapsedTimeL,f
			GOTO	IE0
			INCFSZ	ElapsedTimeH,f
			GOTO	IncElapsedTimeRet
			INCF	ElapsedTimeG,f
			RETURN
IE0:
			GOTO	IncElapsedTimeRet
IncElapsedTimeRet:
			RETURN
;--------------------------------------------------------------------
; Fixed timing: 18 cycles (incl. CALL)
TimeoutCheck:
; Compare ElapsedTime And specified Time
; Compare highest bytes
			MOVF	TimeoutG,w		;
			SUBWF	ElapsedTimeG,w		; W:=ElapsedTimeG-nn
			BTFSS	STATUS,Z
			GOTO	L_TimeoutG		; ElapsedTimeH>SpecifiedTimeH
; Compare higher bytes
			MOVF	TimeoutH,w		;
			SUBWF	ElapsedTimeH,w		; W:=ElapsedTimeH-nn
			BTFSS	STATUS,Z
			GOTO	L_TimeoutL
; Compare lower bytes
			MOVF	TimeoutL,W		;
			SUBWF	ElapsedTimeL,w		;W:=ElapsedTimeL-nn
			BTFSS	STATUS,C
			GOTO	TE_Exit
			NOP
; If ElapsedTime>Timeout Value then we're here
			BSF	STATUS,Z
			RETLW	0x00		; Timeout has been reached
L_TimeoutG:
			GOTO	$+1
			GOTO	$+1
L_TimeoutL:
			NOP
			BTFSS	STATUS,C
			GOTO	TE_Exit
			NOP
			BSF	STATUS,Z
			RETLW	0x00		; Timeout has been reached
TE_Exit:
			BCF	STATUS,Z	; Timeout hasn't been reached
			RETLW	0xFF

;--------------------------------------------------------------------
; out: zero flag is set if OK
GetButtonPinNumber:
; Range check
		MOVWF	temp
		MOVLW	TableEnd-Table
		SUBWF	temp,w		; check for range
		BTFSC	STATUS,C
		GOTO	GetButtonPinNumberError		;C=0 if (-)

		MOVF	temp,w
		MOVWF	Offset
		MOVLW	LOW Table	;
		ADDWF	Offset,f		; Offset is [00..10h]

		MOVLW	HIGH Table
		BTFSC	STATUS,C
		ADDLW	0x01
		MOVWF	PCLATH
		MOVF	Offset,w
	BSF	STATUS,Z
#if (Table>>8)!=(TableEnd>>8)
	Error "Segment Error"
#endif
		MOVWF	PCL			; load computed offset in PCL

GetButtonPinNumberError:
	BCF	STATUS,Z	; Error
		RETLW	0x00

; get the next nearest address 0xNN00
		ORG	(((($>>8)&0xFF)+1)<<8)
;--------------------------------------------------------------------
; Keyboard codes as specified in file const.asm
Table:
		RETLW	0xFF	; none
		RETLW	0x00	; 1
		RETLW	0x01	; 2
		RETLW	0x02	; 3
		RETLW	0x04	; 4
		RETLW	0x05	; 5
		RETLW	0x06	; 6
		RETLW	0x08	; 7
		RETLW	0x09	; 8
		RETLW	0x0A	; 9
		RETLW	0x0C	; 0
		RETLW	0x03	; ME_ButtonAsterisk
		RETLW	0x0D	; ME_ButtonNumber
		RETLW	0x07	; ME_ButtonCALL
		RETLW	0x0B	; ME_ButtonRELEASE
TableEnd:

;--------------------------------------------------------------------
; in: W: button code as specified in const.asm file
; mod: ButtonBitMask
ButtonPress:
; Recode button to hardware pin number
			CALL	GetButtonPinNumber
			BTFSS	STATUS,Z
			GOTO	ButtonPressError

			MOVWF	temp
; find out which port
			MOVLW	0x06
			SUBWF	temp,w
			BTFSS	STATUS,C
			GOTO	ButtonPress01
; temp>=0x06 >PORTC
			MOVLW	0x0D	; last allowed value
			SUBWF	temp,w
			BTFSC	STATUS,C
			GOTO	ButtonPressError
; 
		MOVLW	0x06
		SUBWF	temp,w
			MOVWF	temp		; remember new value
			CALL	GetBitMask
			MOVWF	temp
; update ports
; PORTC
			MOVWF	RAMportC
; none on PORTB
			MOVLW	((1<<_Button01)|(1<<_Button02)|(1<<_Button03)|(1<<_Button04)|(1<<_Button05)|(1<<_Button06))^0xFF
			ANDWF	RAMportB,f
; apply changes
			CALL	UpdatePortB
			CALL	UpdatePortC
			GOTO	ButtonPress02
ButtonPress01:
; temp<0x06 >PORTB
			MOVF	temp,w
			ADDLW	0x02		; valid bits are: RB2..RB7
			MOVWF	temp		; remember new value
			CALL	GetBitMask
; update ports
; PORTB
			MOVWF	temp
			MOVLW	((1<<_Button01)|(1<<_Button02)|(1<<_Button03)|(1<<_Button04)|(1<<_Button05)|(1<<_Button06))^0xFF
			ANDWF	RAMportB,f
			MOVF	temp,w
			IORWF	RAMportB,f
; none on PORTC
			MOVLW	((1<<_Button07)|(1<<_Button08)|(1<<_Button09)|(1<<_Button10)|(1<<_Button11)|(1<<_Button12)|(1<<_Button13)|(1<<_Button14))^0xFF
			MOVWF	RAMportC
; apply changes
			CALL	UpdatePortC
			CALL	UpdatePortB
;			GOTO	ButtonPress02
ButtonPress02:
			GOTO	ButtonPressRet
ButtonPressError:
			MOVLW	0x00
			BCF	STATUS,Z
			GOTO	ButtonPressRet
ButtonPressRet:
			RETURN
;--------------------------------------------------------------------
; Turns off all buttons
ButtonRelease:
; none on PORTB
			MOVLW	((1<<_Button01)|(1<<_Button02)|(1<<_Button03)|(1<<_Button04)|(1<<_Button05)|(1<<_Button06))^0xFF
			ANDWF	RAMportB,f
; none on PORTC
			MOVLW	((1<<_Button07)|(1<<_Button08)|(1<<_Button09)|(1<<_Button10)|(1<<_Button11)|(1<<_Button12)|(1<<_Button13)|(1<<_Button14))^0xFF
			MOVWF	RAMportC
; apply changes
			CALL	UpdatePortB
			CALL	UpdatePortC
			RETURN
;--------------------------------------------------------------------
; Some delay
PowerupDelay:
			MOVLW	0x30
			MOVWF	DelayValueH
PowerupDelay01:
			MOVLW	0xFF
			MOVWF	DelayValueL
			CLRWDT
PowerupDelay02:
			GOTO	$+1
			DECFSZ	DelayValueL,f
			GOTO	PowerupDelay02

			DECFSZ	DelayValueH,f
			GOTO	PowerupDelay01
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
