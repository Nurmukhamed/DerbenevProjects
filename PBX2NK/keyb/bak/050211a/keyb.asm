; Date: 2005-0207
;------- Project 'NK2280i Keyboard Interface' -------
; Status: 

#define CLOCK	D'7372800'
#define	PIC16F870	1
#define DEBUG	0


			TITLE	"PROJECT"

			LIST P=16F870
#include <p16f870.inc>        ; processor specific variable definitions
	__CONFIG _CP_ALL & _HS_OSC & _WDT_OFF & _DEBUG_OFF & _WRT_ENABLE_OFF & _CPD_OFF & _LVP_OFF & _BODEN_ON & _PWRTE_ON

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
			BSF	STATUS,C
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
			BCF	STATUS,C
			RETLW	0x00

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit
			CALL	InitPorts
			CALL	ActLED_Off
			CALL	PowerupDelay
			CALL	GetReadyForInterrupts
#if DEBUG
a1:
		MOVLW	0x00
		CALL	ButtonPress
		MOVLW	0x01
		CALL	ButtonPress
		MOVLW	0x02
		CALL	ButtonPress
		MOVLW	0x03
		CALL	ButtonPress
		MOVLW	0x04
		CALL	ButtonPress
		MOVLW	0x05
		CALL	ButtonPress
		MOVLW	0x06
		CALL	ButtonPress
		MOVLW	0x07
		CALL	ButtonPress
		MOVLW	0x08
		CALL	ButtonPress
		MOVLW	0x09
		CALL	ButtonPress
		MOVLW	0x0A
		CALL	ButtonPress
		MOVLW	0x0B
		CALL	ButtonPress
		MOVLW	0x0C
		CALL	ButtonPress
		MOVLW	0x0D
		CALL	ButtonPress
			MOVLW	0x0E
			CALL	ButtonPress
		GOTO	a1
aaa:
			CALL	IntHandle
			GOTO	aaa
#endif
			BCF	Flag,_LED_On
			CALL	ClearElapsedTime
			CALL	SetLED_Timeout
			CALL	UpdateLED
;--------------------------------------------------------------------
MainCycle:
			CLRWDT
			BTFSS	Flag,_TransferCompleted
			GOTO	MainCycle01
			CALL	GetReadyForInterrupts
MainCycle01:
#if 1
; update LED
			CALL	IncElapsedTime
			CALL	TimeoutCheck
			BTFSS	STATUS,Z
			GOTO	MainCycle02
			CALL	ClearElapsedTime
			CALL	SetLED_Timeout
			CALL	UpdateLED
MainCycle02:
#endif
#if 1
; Data processing code here
; $$$			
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
			BTFSC	STATUS,Z
; timeout occured - 'RESET'
			CALL	GetReadyForInterrupts
			CALL	PreloadCounter
;			GOTO	MainCycle04
MainCycle04:
			GOTO	MainCycle
;--------------------------------------------------------------------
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
			GOTO	DecCounterRet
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
SetLED_Timeout:
			MOVLW	(1<<_LED_On)
			XORWF	Flag,f
			BTFSS	Flag,_LED_On
			CALL	SetLED_OffTimeout
			BTFSC	Flag,_LED_On
			CALL	SetLED_OnTimeout

			RETURN
;--------------------------------------------------------------------
; mod: SyncByte, CommandByte, ReplyByte, BitMask, DataPointer, [NOP]
; mod: Flag: _InterruptOccured,_TransferCompleted
IntHandle:
; read KDATA bit
			BCF	Flag,_DataBit
			BTFSC	KDATA
			BSF	Flag,_DataBit
#if !DEBUG
; keep registers
			MOVWF	IntKeepW
			SWAPF	STATUS,w
			CLRF	STATUS		; set page 0
			MOVWF	IntKeepStatus
;			MOVF	PCLATH,w
;			MOVWF	IntKeepPCLATH
;			CLRF	PCLATH		; set page 0
#endif
; ISR code is here
; read current bit to desired location
			MOVF	DataPointer,w
			BTFSS	STATUS,Z
			GOTO	IntHandle02
; current is Sync byte
			BTFSS	Flag,_DataBit
			GOTO	IntHandle01a	; '0'
; '1'
; check overflow condition
			MOVF	BitMask,w
			BTFSC	STATUS,Z
			GOTO	IntHandle01_Error
			IORWF	SyncByte,f
IntHandle01a:
			BCF	STATUS,C
			RRF	BitMask,f
; check if next byte
			BTFSS	STATUS,C
			GOTO	IntHandleFin
			BSF	BitMask,7	; prepare the mask for second byte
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
			BTFSS	Flag,_DataBit
			GOTO	IntHandle02a	; '0'
; '1'
; check overflow condition
			MOVF	BitMask,w
			BTFSC	STATUS,Z
			GOTO	IntHandle01_Error
			IORWF	CommandByte,f
IntHandle02a:
			BCF	STATUS,C
			RRF	BitMask,f
; check if next byte
			BTFSS	STATUS,C
			GOTO	IntHandleFin
			BSF	BitMask,7	; prepare the mask for second byte
			INCF	DataPointer,f
			GOTO	IntHandleFin
IntHandle03:
; check if current position is ReplyByte
			MOVLW	0x02
			SUBWF	DataPointer,w
			BTFSS	STATUS,Z
			GOTO	IntHandle04
; Reply - Change port to output
			BSF	STATUS,RP0	; bank1
			BCF	KDATA
			BCF	STATUS,RP0	; bank0

; check overflow condition
			MOVF	BitMask,w
			BTFSC	STATUS,Z
			GOTO	IntHandle01_Error
			ANDWF	ReplyByte,w
; set data
		BTFSS	STATUS,Z
		BSF	KDATA
		BTFSC	STATUS,Z
		BCF	KDATA

			BCF	STATUS,C
			RRF	BitMask,f
; check if next byte
			BTFSS	STATUS,C
			GOTO	IntHandleFin
			BSF	BitMask,7	; prepare the mask for second byte
			INCF	DataPointer,f
; check 
			GOTO	IntHandleFin
IntHandle04:
; finished all [NOP] - set KDATA for INPUT
			BSF	STATUS,RP0	; bank1
			BSF	KDATA
			BCF	STATUS,RP0	; bank0

; set flag
			BSF	Flag,_TransferCompleted
			GOTO	IntHandleFin
IntHandleFin:
			BSF	Flag,_InterruptOccured
#if !DEBUG
; restore registers
;			MOVF	IntKeepPCLATH,w
;			MOVWF	PCLATH
			SWAPF	IntKeepStatus,w
			MOVWF	STATUS
			SWAPF	IntKeepW,f
			SWAPF	IntKeepW,w
			RETFIE
#else
			RETURN
#endif

;--------------------------------------------------------------------
GetReadyForInterrupts:
; initialize variables
			CLRF	SyncByte
			CLRF	CommandByte
			MOVLW	0xFF
			MOVWF	ReplyByte
			MOVLW	0x80
			MOVWF	BitMask
			CLRF	DataPointer

; set "falling edge" for RB0 interrupt
			BSF	STATUS,RP0
			BCF	OPTION_REG & 0x7F,INTEDG
			BCF	STATUS,RP0
; disable interrupts
;			BCF	INTCON,GIE
;			BCF	INTCON,RBIE
			CLRF	INTCON
; another time for sure
			BTFSC	INTCON,GIE
			BCF	INTCON,GIE
; reset result flag
			BCF	INTCON,RBIF
; re-enable interrupts
			BSF	INTCON,RBIE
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
; in: W:0x00..0x0D
; mod: ButtonBitMask
ButtonPress:
			MOVWF	temp
; find out which port
			MOVLW	0x06
			SUBWF	temp,w
			BTFSS	STATUS,W
			GOTO	ButtonPress01
; temp>=0x06 >PORTC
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
