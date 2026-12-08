
;Date: 26-Sep-1998 20:00 Rev. A
;----- Project 'Infrared remote control unit' -----
; Emulation for SAMSUNG SK-5314M TV
; F=8MHz
; Notes:

	TITLE	"Project 'INFRARED Remote Control Unit'"
	LIST P=16F84

	INCLUDE	"PicReg.equ"
 	INCLUDE	"Ram.asm"
	INCLUDE	"Pins.asm"
	INCLUDE "Const.asm"

_ResetVector	set	00h
TRUE	equ	1
FALSE	equ	0

DEBUG_MODE	set	FALSE
	ORG	_ResetVector

	GOTO	Start



;--------------------- Main program ---------------------------------
Start:
;--------- Debug -------------------
; if (DEBUG_MODE)
	CALL	PowerOnInit
MainCycle:
 if !(DEBUG_MODE)
	CALL	ReadKey
	CALL	GreenLEDon
	CALL	Beep
	CALL	GreenLEDoff
 endif
	BSF	Flag,_ActivateLED
	CALL	L2_PulseGen
	BCF	Flag,_ActivateLED
	CALL	L2_PulseGen

	CALL	IRCommand1

;	BSF	Flag,_ActivateLED
;	CALL	L1_PulseGen
;	BCF	Flag,_ActivateLED
;	CALL	L1_PulseGen

;	BSF	Flag,_ActivateLED
;	CALL	L0_PulseGen
;	BCF	Flag,_ActivateLED
;	CALL	L0_PulseGen
	GOTO	MainCycle

IRCommand1:
	MOVLW	HIGH	COMMAND1
	MOVWF	HighMessageAddr
	MOVLW	LOW	COMMAND1
	MOVWF	LowMessageAddr
	CALL	PutIRCommand
	RETURN

;----------------- Initialization on power-on -------------------
PowerOnInit:
;Set Bank 0 (00h-7fh)
		BCF	STATUS,RP1
		BCF	STATUS,RP0

;Set Bank 1 (80h -ffh)
		BSF	STATUS,RP0
		MOVLW	_Init_A
		MOVWF	TRISA		;Set data direction for Port_A
		MOVLW	_Init_B0
		MOVWF	TRISB		;Set data direction for Port_B
		BCF	STATUS,RP0
		CLRF	RAMportA
		CLRF	RAMportB
		CALL	UpdatePortA
		CALL	UpdatePortB
		RETURN

;--------------------------------------------------------------------		
RedLEDon:
		BSF	RAMportB,_RedLEDon	; light red LED on
		CALL	UpdatePortB
		RETURN

;----------------------------------------------------------------------
RedLEDoff:
		BCF	RAMportB,_RedLEDon	; light red LED off
		CALL	UpdatePortB
		RETURN

;--------------------------------------------------------------------		
GreenLEDon:
		BSF	RAMportB,_GreenLEDon	; green LED on
		CALL	UpdatePortB
		RETURN

;----------------------------------------------------------------------
GreenLEDoff:
		BCF	RAMportB,_GreenLEDon	; green LED off
		CALL	UpdatePortB
		RETURN

;----------------------------------------------------------------------
GreenLEDtoggle:
		BTFSS	RAMportB,_GreenLEDon
		GOTO	GreenLEDset
		CALL	GreenLEDoff
		GOTO	GLT1
GreenLEDset:
		CALL	GreenLEDon
GLT1:
		RETURN


;-------------- Update port A using memory mirror copy ------------
UpdatePortA:
		MOVWF	RAMportTemp
		MOVF	RAMportA,w
		MOVWF	Port_A
		MOVF	RAMportTemp,w
		RETURN

;-------------- Update port B using memory mirror copy ------------
UpdatePortB:
		MOVWF	RAMportTemp
		MOVF	RAMportB,w
		MOVWF	Port_B
		MOVF	RAMportTemp,w
		RETURN

;------------- Pulse Generation --------------------
;
PulseGen:
	MOVWF	TimeCounterL
	BTFSS	Flag,_GenHighState
	GOTO	GenLowState	
GenHighState:
	CALL	InitCounter
	BCF	Flag,_Finished
	CALL	GreenLEDoff
GenHigh0:
	BTFSC	Flag,_Finished
	GOTO	GenHigh1x
	CALL	Dly
	CALL	DecCounter
	GOTO	GenHigh0
GenHigh1x:
	CALL	GreenLEDoff
	RETURN
;-------------- Generate Low (Active) State ---------------
GenLowState:
; initializing values
	CALL	InitCounter
	BCF	Flag,_Finished
	CALL	InitLowLevelHFCounter
	CALL	InitHighLevelHFCounter
	BSF	Flag,_LowLevel
	CALL	GreenLEDon
GenLow0:
	BTFSC	Flag,_Finished
	GOTO	GenLow1x
	CALL	DlyU
	CALL	DecCounterL
	GOTO	GenLow0
GenLow1x:
	CALL	GreenLEDoff
	RETURN

DecCounter:
	DECF	TimeCounterL,f
	BTFSC	STATUS,Z
	BSF	Flag,_Finished
	RETURN	

DecCounterL:
;	CALL	UpdateHighFreqCounters
	DECF	TimeCounterL,f
	BTFSC	STATUS,Z
	BSF	Flag,_Finished
	RETURN	
InitCounter:
;	MOVF	TimeCounterLinit,w
;	MOVWF	TimeCounterL
	RETURN

; Delay Procedure
Dly:
;	MOVF	DelayValue,w
	MOVLW	.10
	MOVWF	Dly_temp
Dl:
	DECF	Dly_temp,f
	BTFSS	STATUS,Z
	GOTO	Dl
	RETURN

DlyU:
;	MOVF	DelayValue,w
	MOVLW	.10
	MOVWF	Dly_temp
DlU:
	CALL	UpdateHighFreqCounters
	DECF	Dly_temp,f
	BTFSS	STATUS,Z
	GOTO	DlU
	RETURN

UpdateHighFreqCounters:
	BTFSC	Flag,_LowLevel
	GOTO	DecLowLevelCounter
	GOTO	DecHighLevelCounter
DecLowLevelCounter:
	DECF	LowLevelHFCounter,f
	BTFSS	STATUS,Z
	RETURN
;	GOTO	DLLC1
	BCF	Flag,_LowLevel
;	CALL	InitHighLevelHFCounter
;	MOVF	HighLevelHFCounterValue,w
 movlw .1
	MOVWF	HighLevelHFCounter
;	GOTO	GreenLEDtoggle
		BTFSS	RAMportB,_GreenLEDon
		GOTO	GLEDon
		BCF	RAMportB,_GreenLEDon
		MOVF	RAMportB,w
		MOVWF	Port_B
	RETURN
GLEDon:
		BSF	RAMportB,_GreenLEDon
		MOVF	RAMportB,w
		MOVWF	Port_B
	RETURN
;	CALL	GreenLEDtoggle
;DLLC1:
;	RETURN
DecHighLevelCounter:
	DECF	HighLevelHFCounter,f
	BTFSS	STATUS,Z
	RETURN
;	GOTO	DHLC1
	BSF	Flag,_LowLevel
	CALL	InitLowLevelHFCounter
;	GOTO	GreenLEDtoggle
;	CALL	GreenLEDtoggle

;DHLC1:
	RETURN

InitLowLevelHFCounter:
;	MOVF	LowLevelHFCounterValue,w
 movlw	.1
	MOVWF	LowLevelHFCounter
	RETURN
InitHighLevelHFCounter:
;	MOVF	HighLevelHFCounterValue,w
 movlw .1
	MOVWF	HighLevelHFCounter
	RETURN

;---------------- Put the whole IR command ----------------------------
; in: HighMessageAddr, LowMessageAddr - message address
;  Message should consist of 'RETLW <char>' commands, followed by 'RETLW 0'
PutIRCommand:
		CLRF	CharCounter		; Clear position
DM1:
		MOVF	CharCounter,w
		MOVWF	Offset1
		CALL	MsgTableLookup
		IORLW	0
		BTFSC	STATUS,Z
		GOTO	RetDM
		MOVWF	CommandByte

		CALL	SendCurrentBit
		CALL	SendCurrentBit
		CALL	SendCurrentBit
		CALL	SendCurrentBit

		CALL	SendCurrentBit
		CALL	SendCurrentBit
		CALL	SendCurrentBit
		CALL	SendCurrentBit

		INCF	CharCounter,f
		GOTO	DM1
RetDM:
		BSF	Flag,_ActivateLED
		MOVLW	1
		CALL	PGen		; Generate Low (Active) state

		RETURN	
SendCurrentBit:
		BSF	Flag,_ActivateLED
		MOVLW	1
		CALL	PGen		; Generate Low (Active) state

		BCF	Flag,_ActivateLED
		MOVLW	1
		BTFSC	CommandByte,7
		ADDLW	1
		CALL	PGen		;
		RLF	CommandByte,f
		RETURN

MsgTableLookup:
		MOVF	LowMessageAddr,w	;
		ADDWF	Offset1,f		; Offset is
		MOVF	HighMessageAddr,w	;
		BTFSC	STATUS,C
		ADDLW	1
		MOVWF	PCLATH
		MOVF	Offset1,w		
		MOVWF	PCL			; load computed offset in PCL

PGen:
		ADDLW	-1
		BTFSC	STATUS,Z
		GOTO	L0_PulseGen
		GOTO	L1_PulseGen

;------------------------------ Keyboard scan procedure --------------------------
; Returns key code or 0ffh if no key pressed
InKey:
		MOVF	RAMportA,w	; Keep port state for portA
		MOVWF	temp7
		MOVF	RAMportB,w
		MOVWF	temp8

;		CALL	ResetE

		CLRF	KeyCode
		MOVLW	0FEH
		MOVWF	KeySelMask
;Reprogram portB for reading data
		BSF	STATUS,RP0
		MOVLW	_Init_B1
		MOVWF	TRISB		;Set data direction for Port_B (input mode)
		BCF	STATUS,RP0
InKey1:
		MOVLW	B'11110000'
		ANDWF	RAMportA,f
		MOVF	KeySelMask,w
		ANDLW	B'00000111'
		IORWF	RAMportA,f
		CALL	UpdatePortA	; Select current row
		MOVF	Port_B,w	; Get bits 7..4
		ANDLW	B'11110000'
		MOVWF	RAMportB
		SWAPF	RAMportB,f
		RRF	RAMportB,f
		BTFSS	STATUS,C
		GOTO	InKeyRet	; pressed
		INCF	KeyCode,f
		RRF	RAMportB,f
		BTFSS	STATUS,C
		GOTO	InKeyRet	; pressed
		INCF	KeyCode,f
		RRF	RAMportB,f
		BTFSS	STATUS,C
		GOTO	InKeyRet	; pressed
		INCF	KeyCode,f
		RRF	RAMportB,f
		BTFSS	STATUS,C
		GOTO	InKeyRet	; pressed
; Not pressed - select next line of keys
		INCF	KeyCode,f
		BSF	STATUS,C	; Set carry flag
		RLF	KeySelMask,f
		BTFSC	KeySelMask,3	; if scan finished
		GOTO	InKey1
; Nothing pressed - 0FFh return code
		MOVLW	0FFh
		MOVWF	KeyCode
InKeyRet:
; Reprogram portB for writing
		BSF	STATUS,RP0
		MOVLW	_Init_B0
		MOVWF	TRISB		;Set data direction for Port_B
		BCF	STATUS,RP0

		MOVF	temp7,w		; Restore ports
		MOVWF	RAMportA
		MOVF	temp8,w
		MOVWF	RAMportB
		CALL	UpdatePortA
		CALL	UpdatePortB
		MOVF	KeyCode,w
		ADDLW	1
		BTFSC	STATUS,Z	; if nothing pressed
		GOTO	InKeyRet1
		
		MOVLW	LOW KeyCodesTable	;
		ADDWF	KeyCode,f		; Offset is
		MOVLW	HIGH KeyCodesTable
		BTFSC	STATUS,C
		ADDLW	1
		MOVWF	PCLATH
		MOVF	KeyCode,w		
		CALL	GotoPCL
		MOVWF	KeyCode
InKeyRet1:
		MOVF	KeyCode,w
		RETURN
GotoPCL:	MOVWF	PCL			; load computed offset in PCL

_Enter		EQU	0Dh	; ENTER key
_BackSpace	EQU	08h

KeyCodesTable:
		RETLW	'4'
		RETLW	'3'
		RETLW	'2'
		RETLW	'1'

		RETLW	_Enter
		RETLW	'0'
		RETLW	'9'
		RETLW	_BackSpace

		RETLW	'8'
		RETLW	'7'
		RETLW	'6'
		RETLW	'5'
;------------------------- End of Keyboard scan procedure ----------------------

;------------------------- Read Key procedure ----------------------------------
ReadKey:
		MOVLW	_MinKeyPressedTime
		MOVWF	KeyTimeCount
		BCF	Flag,_KeyPressed
RK0:
		CALL	InKey
		MOVWF	ReadKeyCode
		SUBLW	0FFh
		BTFSC	STATUS,Z
		GOTO	RK00		; Wait unlil a key is pressed
		GOTO	RK10
RK00:
; 0ffh - key is not pressed
		BSF	Flag,_KeyPressed
		GOTO	RK0
RK10:
; check KeyPressed flag
; if clear - keyboard was pressed since previous press - ignore that event
		BTFSS	Flag,_KeyPressed
		GOTO	RK0
RK1:
		CALL	InKey
		SUBWF	ReadKeyCode,w
		BTFSS	STATUS,Z
		GOTO	RK2
; values are equal, verify the minimum time
		DECFSZ	KeyTimeCount,f
		GOTO	RK1
		GOTO	RKret
RK2:
		GOTO	RK0
RKret:
; key is pressed, get the key value and return
		MOVF	ReadKeyCode,w
		RETURN

;===============================================================================
;------------ Beep procedure ---------------
; Input paremeters: Freq, Length(2 bytes)
Beep:
; return
		MOVWF	temp9
		MOVLW	.200
		MOVWF	Freq
		MOVLW	.70
		MOVWF	BeepLengthH
		MOVLW	.255
		MOVWF	BeepLengthL

		MOVF	RAMportB,w
		MOVWF	temp8

BeepCycleInt0:
		MOVF	Freq,w
		MOVWF	TempFreq
BeepCycleInt:
		DECFSZ	BeepLengthL,f
		GOTO	BC1
		DECFSZ	BeepLengthH,f
		GOTO	BC1
		GOTO	BC3
BC1:
		INCFSZ	TempFreq,f
		GOTO	BeepCycleInt
		MOVF	RAMportB,w
		XORLW	B'00000010'
		MOVWF	RAMportB
		MOVWF	Port_B
		GOTO	BeepCycleInt0
BC3:
		MOVF	temp8,w
		MOVWF	RAMportB
		CALL	UpdatePortB
		MOVF	temp9,w
		RETURN

COMMAND1:
; 'Mute'
		RETLW	B'11100000'
		RETLW	B'11100000'
		RETLW	B'11110000'
		RETLW	B'00001111'
		RETLW	0
COMMAND2:
; 'ON/OFF'
		RETLW	B'11100000'
		RETLW	B'11100000'
		RETLW	B'01000000'
		RETLW	B'10111111'
		RETLW	0

;		RETLW	.10	;DelayValue
;		RETLW	TCarrierLow
;		RETLW	TCarrierHigh
;		RETLW	.200
;		RETLW	.200
;		RETLW	0ch
;		RETLW	1Bh
;		RETLW	0ch
;		RETLW	1Bh
;		RETLW	0

;--------------------------------------------------------------------------------
; Generates 8* 0.5ms = 4ms
; in: Flag,_ActivateLED
L2_PulseGen:
 if (DEBUG_MODE)
	RETURN
 endif
		CALL	L0_PulseGen
		CALL	L0_PulseGen
		CALL	L0_PulseGen
		CALL	L0_PulseGen
		CALL	L0_PulseGen
		CALL	L0_PulseGen
		CALL	L0_PulseGen
		CALL	L0_PulseGen
		RETURN
		
;--------------------------------------------------------------------------------
; Generates 3* 0.5ms = 1.5ms
; in: Flag,_ActivateLED
L1_PulseGen:
 if (DEBUG_MODE)
	RETURN
 endif
		CALL	L0_PulseGen
		CALL	L0_PulseGen
		CALL	L0_PulseGen
		RETURN
		
;--------------------------------------------------------------------------------
; Generates 0.5ms = 500mks =20*(10+15) mks
; in: Flag,_ActivateLED
L0_PulseGen:
 if (DEBUG_MODE)
	RETURN
 endif
		CALL	IRLEDon10mks	;1
		CALL	IRLEDoff15mks
		CALL	IRLEDon10mks
		CALL	IRLEDoff15mks
		CALL	IRLEDon10mks
		CALL	IRLEDoff15mks
		CALL	IRLEDon10mks
		CALL	IRLEDoff15mks
		CALL	IRLEDon10mks
		CALL	IRLEDoff15mks

		CALL	IRLEDon10mks	;6
		CALL	IRLEDoff15mks
		CALL	IRLEDon10mks
		CALL	IRLEDoff15mks
		CALL	IRLEDon10mks
		CALL	IRLEDoff15mks
		CALL	IRLEDon10mks
		CALL	IRLEDoff15mks
		CALL	IRLEDon10mks
		CALL	IRLEDoff15mks

		CALL	IRLEDon10mks	;11
		CALL	IRLEDoff15mks
		CALL	IRLEDon10mks
		CALL	IRLEDoff15mks
		CALL	IRLEDon10mks
		CALL	IRLEDoff15mks
		CALL	IRLEDon10mks
		CALL	IRLEDoff15mks
		CALL	IRLEDon10mks
		CALL	IRLEDoff15mks

		CALL	IRLEDon10mks	;16
		CALL	IRLEDoff15mks
		CALL	IRLEDon10mks
		CALL	IRLEDoff15mks
		CALL	IRLEDon10mks
		CALL	IRLEDoff15mks
		CALL	IRLEDon10mks
		CALL	IRLEDoff15mks
		CALL	IRLEDon10mks
		CALL	IRLEDoff15mks

		RETURN

;--------------------------------------------------------------------		
; Turn the IR LED on for 10mks
IRLEDon10mks:
		BSF	RAMportB,_GreenLEDon	; IR LED on
		MOVF	RAMportB,w
		BTFSC	Flag,_ActivateLED
		MOVWF	Port_B
		NOP
		NOP
		NOP
		NOP
		NOP
		NOP
		NOP
		NOP
		NOP
		NOP
		NOP
		NOP
		NOP
		NOP
		RETURN
;--------------------------------------------------------------------		
; Turn the IR LED off for 15mks
IRLEDoff15mks:
		BCF	RAMportB,_GreenLEDon	; IR LED on
		MOVF	RAMportB,w
		BTFSC	Flag,_ActivateLED
		MOVWF	Port_B
		NOP
		NOP
		NOP
		NOP
		NOP
		NOP
		NOP
		NOP
		NOP
		NOP
		NOP
		NOP
		NOP
		NOP
		NOP
		NOP
		NOP
		NOP
		NOP
		NOP
		NOP
		NOP
		NOP
		NOP
		RETURN

		END

