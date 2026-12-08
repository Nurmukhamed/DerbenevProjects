; Date: 22-July-1999 Rev. A
;------------------- Project 'Panasonic PBX protocol analyzer' -------
; F=10MHz
; 1 command=.4 mks or .8 mks
; RC=On, WDT=OFF
#include <p16F84.inc>        ; processor specific variable definitions
	 __CONFIG   _CP_OFF & _WDT_OFF & _PWRTE_ON & _HS_OSC
		TITLE	"Project 'Panasonic PBX protocol analyzer'"
		LIST P=16F84

		INCLUDE	"PicReg.equ"
		INCLUDE	"Ram.asm"
		INCLUDE	"Pins.asm"
		INCLUDE "Const.asm"

TRUE	equ	1
FALSE	equ	0

		ORG	0000h


		GOTO	Start		; 0000
		NOP			; 0001
		NOP			; 0002
		NOP			; 0003
		GOTO	Interrupt	; 0004

;--------------------------------------------------------------------
Start:
		CALL	PowerOnInit
		CALL	InitSerialPort
;		GOTO	Test
Begin:
		CALL	Wait
		CALL	RedLEDoff
		CALL	GreenLEDoff
		CALL	GetAllData
		CALL	GreenLEDon
Begin1:
		CALL	ErrorCheck
		CALL	SendDataRS232
		CALL	RedLEDoff
		GOTO	Begin

;--------------------------------------------------------------------
SetInitialBuffer000:
		MOVLW	DataBuf+0
		MOVWF	FSR
		MOVLW	00h
		MOVWF	INDF0
		INCF	FSR,f
		MOVLW	00h
		MOVWF	INDF0
		INCF	FSR,f
		MOVLW	00h
		MOVWF	INDF0
		RETURN
;--------------------------------------------------------------------
SetInitialBuffer001:
		MOVLW	DataBuf+0
		MOVWF	FSR
		MOVLW	080h
		MOVWF	INDF0
		INCF	FSR,f
		MOVLW	000h
		MOVWF	INDF0
		INCF	FSR,f
		MOVLW	020h
		MOVWF	INDF0
		RETURN
;--------------------------------------------------------------------
SetInitialBuffer002:
		MOVLW	DataBuf+0
		MOVWF	FSR
		MOVLW	0FFh
		MOVWF	INDF0
		INCF	FSR,f
		MOVLW	0FFh
		MOVWF	INDF0
		INCF	FSR,f
		MOVLW	0E0h
		MOVWF	INDF0
		RETURN
;--------------------------------------------------------------------
SetInitialBuffer:
		MOVLW	DataBuf+0
		MOVWF	FSR
		MOVLW	0FFh
		MOVWF	INDF0
		INCF	FSR,f
		MOVWF	INDF0
		INCF	FSR,f
		ANDLW	0E0h
		MOVWF	INDF0
		RETURN
;--------------------------------------------------------------------
ButtonCheck:
		MOVLW	0
		BTFSS	Port_B,_GetButton
		GOTO	ButtonCheck1
		MOVLW	1
ButtonCheck1:
		IORLW	0
		RETURN

;--------------------------------------------------------------------
;StartUp:
;		MOVLW	.10
;		MOVWF	CycleCounter
;CycleUp1:
;		CALL	GreenLEDon
;		CALL	SendData2PBX
;		CALL	GreenLEDoff
;		CALL	RedLEDon
;		CALL	SendData2Phone
;		CALL	RedLEDoff
;		CALL	Delay50ms
;		DECFSZ	CycleCounter,f
;		GOTO	CycleUp1
;		RETURN

;--------------------------------------------------------------------
WaitForPulseFromPBX:
; waiting for a pulse to appear
WaitForPulseFromPBX1:
		BCF	Port_B,_ResetA
		BSF	Port_B,_ResetA	; reset trigger
		BTFSS	Port_B,_GetLatchA
		GOTO	WaitForPulseFromPBX1
; waiting for the pulse to finish
WaitForPulseFromPBX2:
		BCF	Port_B,_ResetA
		BSF	Port_B,_ResetA	; reset trigger
		BTFSC	Port_B,_GetLatchA
		GOTO	WaitForPulseFromPBX2
		RETURN

;--------------------------------------------------------------------
WaitForPulseFromPhone:
; waiting for a pulse to appear
WaitForPulseFromPhone1:
		BCF	Port_B,_ResetB
		BSF	Port_B,_ResetB	; reset trigger
		BTFSS	Port_B,_GetLatchB
		GOTO	WaitForPulseFromPhone1
; waiting for the pulse to finish
WaitForPulseFromPhone2:
		BCF	Port_B,_ResetB
		BSF	Port_B,_ResetB	; reset trigger
		BTFSC	Port_B,_GetLatchB
		GOTO	WaitForPulseFromPhone2
		RETURN

;--------------------------------------------------------------------
ErrorCheck:
		CALL	RedLEDoff
		BTFSS	DataBuf+.10,6		; position of confirmation bit
		CALL	RedLEDon
		BCF	Flag,_Error
		BTFSS	DataBuf+.10,6		; position of confirmation bit
		BSF	Flag,_Error
		RETURN

;--------------------------------------------------------------------
ClearBuffer:
		MOVLW	DataBuf
		MOVWF	FSR
		MOVLW	BufferLength
		MOVWF	BitCounter
ClearBufferCycle:
		MOVLW	0
		MOVWF	INDF0
		INCF	FSR,f
		DECFSZ	BitCounter,f
		GOTO	ClearBufferCycle
		RETURN

;--------------------------------------------------------------------
SendDataRS232:
		CALL	GreenLEDon

		CLRF	CharCounter
;		MOVLW	'#'
;		CALL	RS232_PutChar1
		MOVLW	DataBuf+0	;2
		MOVWF	FSR
		MOVLW	.9
		MOVWF	ByteCounter
SendDataCycle:
		MOVF	INDF0,w
		CALL	RS232_DisplayBits
		INCF	FSR,f
		DECFSZ	ByteCounter,f
		GOTO	SendDataCycle
		BTFSC	Flag,_Error
		GOTO	SendDataCycle1
		MOVLW	'*'
		CALL	RS232_PutChar1
SendDataCycle1:
		MOVLW	0dh
		CALL	RS232_PutChar1
		MOVLW	0Ah
		CALL	RS232_PutChar1

		CALL	GreenLEDoff
		RETURN

;--------------------------------------------------------------------
RS232_DisplayBits:
		MOVWF	temp

		MOVLW	'0'
		BTFSC	temp,7
		MOVLW	'1'
		CALL	RS232_PutChar1

		MOVLW	'0'
		BTFSC	temp,6
		MOVLW	'1'
		CALL	RS232_PutChar1

		MOVLW	'0'
		BTFSC	temp,5
		MOVLW	'1'
		CALL	RS232_PutChar1

		MOVLW	'0'
		BTFSC	temp,4
		MOVLW	'1'
		CALL	RS232_PutChar1

		MOVLW	'0'
		BTFSC	temp,3
		MOVLW	'1'
		CALL	RS232_PutChar1

		MOVLW	'0'
		BTFSC	temp,2
		MOVLW	'1'
		CALL	RS232_PutChar1

		MOVLW	'0'
		BTFSC	temp,1
		MOVLW	'1'
		CALL	RS232_PutChar1

		MOVLW	'0'
		BTFSC	temp,0
		MOVLW	'1'
		CALL	RS232_PutChar1

		MOVF	temp,w
		RETURN
		
;--------------------------------------------------------------------
Delay:
		MOVWF	DelayTemp
		MOVLW	.220
		MoVWF	DelayValue
Dly:		DECF	DelayValue,f
		BTFSS	STATUS,Z
		GOTO	Dly
		MOVF	DelayTemp,w
		RETURN

;--------------------------------------------------------------------
; 'clean' state should last more than (32mks * (19+47 pulses)=2112mks)
Wait:	; waiting 'clean' state to begin
		MOVLW	.100
		MOVWF	WaitTimeCounter
Wait00:
		BCF	Port_B,_ResetA
		BSF	Port_B,_ResetA	; reset trigger
		CALL	Delay25_6mks
		CALL	Delay25_6mks
		BTFSC	Port_B,_GetLatchA	; 0.4mks
		GOTO	Wait		; 0.8mks

		DECFSZ	WaitTimeCounter,f
		GOTO	Wait00
		RETURN

;--------------------------------------------------------------------
; Skip the garbage that PBX is sending when no phone connected
SkipIdleState:	; waiting 'clean' state to begin
SkipIdleState00:
;		CLRF	SkipTimeCounter1
;		INCF	SkipTimeCounter1,w
;		SUBLW	.200			;
;		BTFSC	STATUS,C
;		INCF	SkipTimeCounter1,f

		MOVLW	.50	; 130*1.5/50=6 ?
		MOVWF	SkipTimeCounter
SkipIdleState0:
		BCF	Port_B,_ResetA
		BSF	Port_B,_ResetA	; reset trigger
		CALL	Delay25_6mks
		CALL	Delay25_6mks
		CALL	Delay25_6mks
		BTFSS	Port_B,_GetLatchA	; 0.4mks
		GOTO	SkipIdleState00		; 0.8mks

		DECFSZ	SkipTimeCounter,f
		GOTO	SkipIdleState0

		RETURN

;--------------------------------------------------------------------
GetAllData:
		CALL	ClearBuffer
		MOVLW	DataBuf
		MOVWF	FSR

; assume that the first bit is always 1
		MOVLW	80h
		IORWF	INDF0,f

		MOVLW	40h
		MOVWF	BitMask
		MOVLW	.11
		MOVWF	TimeCounter
		MOVLW	.19-1
		MOVWF	BitCounter

; waiting for the 'START SIGNAL' to appear
		CALL	WaitForPulseFromPBX

;		CALL	Delay25_6mks

; waiting for the first signal from phone
		CALL	WaitForPulseFromPhone
;		BCF	Port_B,_ResetB
;		BSF	Port_B,_ResetB	; reset trigger

;		CALL	Delay25_6mks
;--------------------------------------------------------------------
; Set beginning position right in the middle between pulses
; This is (32-6.4)/2=12.8 mks

		MOVLW	.6
		MOVWF	temp
Dly12mks:
		NOP				; 0.4mks
		NOP				; 0.4mks
; dec time counter
		DECFSZ	temp,f		; 0.4mks
		GOTO	Dly12mks			; 0.8mks this cycle is 14mks
		NOP			; 12 mks total

;--------------------------------------------------------------------
; Collect Data from PHONE to PBX
Cycle000:
Cycle00:
		NOP				; 0.4mks
		NOP				; 0.4mks
; dec time counter
		DECFSZ	TimeCounter,f		; 0.4mks
		GOTO	Cycle00			; 0.8mks this cycle is 26.0mks
		NOP

; Timeout for current bit expired
		BTFSC	Port_B,_GetLatchB		; check the trigger
		GOTO	ThisIs1
; Current bit is zero
		BCF	Port_B,_ResetB
		BSF	Port_B,_ResetB	; reset trigger
		NOP
		NOP
		NOP

		MOVLW	.12
		MOVWF	TimeCounter

		BCF	STATUS,C
		RRF	BitMask,f
		BTFSS	STATUS,C	; if 8 bits processed
		GOTO	Next02a
		INCF	FSR,f
		BSF	BitMask,7	; should be 80h
		NOP
		NOP
		NOP
		GOTO	Next01
Next02a:
		NOP
		NOP
		NOP
Next01:
		DECFSZ	BitCounter,f
		GOTO	Cycle000	
		GOTO	Finish
ThisIs1:
		BCF	Port_B,_ResetB
		BSF	Port_B,_ResetB	; reset trigger

		MOVLW	.12
		MOVWF	TimeCounter
		MOVF	BitMask,w
		IORWF	INDF0,f		; set current bit
		BCF	STATUS,C
		RRF	BitMask,f
		BTFSS	STATUS,C	; if 8 bits processed
		GOTO	Next02
		INCF	FSR,f
		BSF	BitMask,7	; should be 80h
		GOTO	Next01
Next02:
		NOP
		GOTO	Next01
Finish:

;		CALL	Delay25_6mks
;		CALL	Delay25_6mks

;--------------------------------------------------------------------
; waiting for the 'START SIGNAL' to appear
		CALL	WaitForPulseFromPBX
;		BCF	Port_B,_ResetA
;		BSF	Port_B,_ResetA	; reset trigger

;--------------------------------------------------------------------
; Set beginning position right in the middle between pulses
; This is (32-6.4)/2=12.8 mks

		MOVLW	.6
		MOVWF	temp
Dly12mksA:
		NOP				; 0.4mks
		NOP				; 0.4mks
; dec time counter
		DECFSZ	temp,f		; 0.4mks
		GOTO	Dly12mksA			; 0.8mks this cycle is 14mks
		NOP			; 12 mks total

;--------------------------------------------------------------------
; assume that the first bit is always 1
		MOVLW	10h
		IORWF	INDF0,f

		MOVLW	08h
		MOVWF	BitMask

		MOVLW	.11
		MOVWF	TimeCounter
		MOVLW	.54	; .47 normally
		MOVWF	BitCounter

; Collect Data from PBX to PHONE
nCycle000:
nCycle00:
		NOP				; 0.4mks
		NOP				; 0.4mks
; dec time counter
		DECFSZ	TimeCounter,f		; 0.4mks
		GOTO	nCycle00			; 0.8mks
		NOP

; Timeout for current bit expired
		BTFSC	Port_B,_GetLatchA		; check the trigger
		GOTO	nThisIs1
; Current bit is zero
		BCF	Port_B,_ResetA
		BSF	Port_B,_ResetA	; reset trigger
		NOP
		NOP
		NOP

		MOVLW	.12
		MOVWF	TimeCounter

		BCF	STATUS,C
		RRF	BitMask,f
		BTFSS	STATUS,C	; if 8 bits processed
		GOTO	nNext02a
		NOP
		INCF	FSR,f
		BSF	BitMask,7	; should be 80h
		NOP
		NOP
		GOTO	nNext01
nNext02a:
		NOP
		NOP
		NOP
nNext01:
		DECFSZ	BitCounter,f
		GOTO	nCycle000	
		GOTO	nFinish
nThisIs1:
		BCF	Port_B,_ResetA
		BSF	Port_B,_ResetA	; reset trigger

		MOVLW	.12
		MOVWF	TimeCounter
		MOVF	BitMask,w
		IORWF	INDF0,f		; set current bit
		BCF	STATUS,C
		RRF	BitMask,f
		BTFSS	STATUS,C	; if 8 bits processed
		GOTO	nNext02
		INCF	FSR,f
		BSF	BitMask,7	; should be 80h
		GOTO	nNext01		
nNext02:
		NOP
		GOTO	nNext01
nFinish:
;--------------------------------------------------------------------
		MOVLW	.11
		MOVWF	TimeCounter
		MOVLW	.8
		MOVWF	BitCounter
		NOP
; Collect Data from PHONE to PBX (Confirmation pulse)
mCycle000:
mCycle00:
		NOP				; 0.4mks
		NOP				; 0.4mks
; dec time counter
		DECFSZ	TimeCounter,f		; 0.4mks
		GOTO	mCycle00			; 0.8mks
; Timeout for current bit expired
		BTFSC	Port_B,_GetLatchB		; check the trigger
		GOTO	mThisIs1
; Current bit is zero
		BCF	Port_B,_ResetB
		BSF	Port_B,_ResetB	; reset trigger
		NOP
		NOP
		NOP

		MOVLW	.12
		MOVWF	TimeCounter

		BCF	STATUS,C
		RRF	BitMask,f
		BTFSS	STATUS,C	; if 8 bits processed
		GOTO	mNext02a
		INCF	FSR,f
		BSF	BitMask,7	; should be 80h
		NOP
		NOP
		NOP
		GOTO	mNext01
mNext02a:
		NOP
		NOP
		NOP
mNext01:
		DECFSZ	BitCounter,f
		GOTO	mCycle000	
		GOTO	mFinish
mThisIs1:
		BCF	Port_B,_ResetB
		BSF	Port_B,_ResetB	; reset trigger

		MOVLW	.12
		MOVWF	TimeCounter
		MOVF	BitMask,w
		IORWF	INDF0,f		; set current bit
		BCF	STATUS,C
		RRF	BitMask,f
		BTFSS	STATUS,C	; if 8 bits processed
		GOTO	mNext02
		INCF	FSR,f
		BSF	BitMask,7	; should be 80h
		GOTO	mNext01		
mNext02:
		NOP
		GOTO	mNext01
mFinish:

		RETURN

;--------------------------------------------------------------------
SendData2PBX:
; clear receive buffer
		MOVLW	DataBuf+2
		MOVWF	FSR
		MOVLW	0E0h
		ANDWF	INDF0,f
		INCF	FSR,f
		CLRF	INDF0
		INCF	FSR,f
		CLRF	INDF0
		INCF	FSR,f
		CLRF	INDF0
		INCF	FSR,f
		CLRF	INDF0
		INCF	FSR,f
		CLRF	INDF0
		INCF	FSR,f
		CLRF	INDF0
		INCF	FSR,f
		CLRF	INDF0
		INCF	FSR,f
		CLRF	INDF0

;		CALL	ButtonCheck
;		BTFSC	STATUS,Z
		CALL	WaitForPulseFromPBX
;--------------------------------------------------------------------
; Some delay
; This is (32-6.4)/2=12.8 mks

		MOVLW	.6
		MOVWF	temp
SDly12mks:
		NOP				; 0.4mks
		NOP				; 0.4mks
; dec time counter
		DECFSZ	temp,f		; 0.4mks
		GOTO	SDly12mks			; 0.8mks this cycle is 14mks
		NOP			; 12 mks total

;--------------------------------------------------------------------
SendData2PBX_:
		MOVLW	DataBuf
		MOVWF	FSR
		MOVLW	80h
		MOVWF	BitMask
		MOVLW	.19
		MOVWF	BitCounter

		MOVLW	.13
		MOVWF	TimeCounter
;--------------------------------------------------------------------
; Send Data
Send2PBXCycle000:
Send2PBXCycle00:
		NOP				; 0.4mks
		NOP				; 0.4mks
; dec time counter
		DECFSZ	TimeCounter,f		; 0.4mks
		GOTO	Send2PBXCycle00			; 0.8mks - one loop is 2 mks
		NOP
; Timeout for current bit expired

		MOVF	INDF0,w		; get current byte from buffer
		ANDWF	BitMask,w
		BTFSS	STATUS,Z	;SS
		GOTO	SendOne2PBX
;Send Zero
		NOP
		BSF	RAMportA,_Pulse2PBX
		MOVF	RAMportA,w
		MOVWF	Port_A
		GOTO	SendNext2PBX
SendOne2PBX:
		BCF	RAMportA,_Pulse2PBX
		MOVF	RAMportA,w
		MOVWF	Port_A
		GOTO	SendNext2PBX

SendNext2PBX:
		CALL	Delay6_4mks
;		MOVLW	.3
;		MOVWF	TimeCounter
;Dly6mks2PBX:
;		NOP				; 0.4mks
;		NOP				; 0.4mks
;		DECFSZ	TimeCounter,f		; 0.4mks
;		GOTO	Dly6mks2PBX		; 0.8mks = 2.0 mks for one loop
;		NOP

		BSF	RAMportA,_Pulse2PBX
		MOVF	RAMportA,w
		MOVWF	Port_A

		MOVLW	.7
		MOVWF	TimeCounter

		BCF	STATUS,C
		RRF	BitMask,f
		BTFSS	STATUS,C	; if 8 bits processed
		GOTO	SendNext02a2PBX
		INCF	FSR,f
		BSF	BitMask,7	; should be 80h
		NOP
		GOTO	SendNext012PBX
SendNext02a2PBX:
		NOP
		NOP
		NOP
		NOP
SendNext012PBX:
		NOP
		DECFSZ	BitCounter,f
		GOTO	Send2PBXCycle000
		GOTO	SendFinish2PBX
SendFinish2PBX:
		BSF	RAMportA,_Pulse2PBX
		MOVF	RAMportA,w
		MOVWF	Port_A
;--------------------------------------------------------------------
;now get data from PBX to phone

		CALL	WaitForPulseFromPBX

;--------------------------------------------------------------------
; Set beginning position right in the middle between pulses
; This is (32-6.4)/2=12.8 mks

		MOVLW	.6
		MOVWF	temp
Dly12mks1:
		NOP				; 0.4mks
		NOP				; 0.4mks
; dec time counter
		DECFSZ	temp,f		; 0.4mks
		GOTO	Dly12mks1			; 0.8mks this cycle is 14mks
		NOP			; 12 mks total

		MOVLW	.11
		MOVWF	TimeCounter
		MOVLW	.61
		MOVWF	BitCounter

; Collect Data from PBX to PHONE
pCycle000:
pCycle00:
		NOP				; 0.4mks
		NOP				; 0.4mks
; dec time counter
		DECFSZ	TimeCounter,f		; 0.4mks
		GOTO	pCycle00			; 0.8mks
		NOP

; Timeout for current bit expired
		BTFSC	Port_B,_GetLatchA		; check the trigger
		GOTO	pThisIs1
; Current bit is zero
		BCF	Port_B,_ResetA
		BSF	Port_B,_ResetA	; reset trigger
		NOP
		NOP
		NOP

		MOVLW	.12
		MOVWF	TimeCounter

		BCF	STATUS,C
		RRF	BitMask,f
		BTFSS	STATUS,C	; if 8 bits processed
		GOTO	pNext02a
		NOP
		INCF	FSR,f
		BSF	BitMask,7	; should be 80h
		NOP
		NOP
		GOTO	pNext01
pNext02a:
		NOP
		NOP
		NOP
pNext01:
		DECFSZ	BitCounter,f
		GOTO	pCycle000	
		GOTO	pFinish
pThisIs1:
		BCF	Port_B,_ResetA
		BSF	Port_B,_ResetA	; reset trigger

		MOVLW	.12
		MOVWF	TimeCounter
		MOVF	BitMask,w
		IORWF	INDF0,f		; set current bit
		BCF	STATUS,C
		RRF	BitMask,f
		BTFSS	STATUS,C	; if 8 bits processed
		GOTO	pNext02
		INCF	FSR,f
		BSF	BitMask,7	; should be 80h
		GOTO	pNext01		
pNext02:
		NOP
		GOTO	pNext01
pFinish:
; Send confirmation pulse
		MOVLW	.80
		MOVWF	TimeCounter
Dly001:
		NOP				; 0.4mks
		NOP				; 0.4mks
		DECFSZ	TimeCounter,f		; 0.4mks
		GOTO	Dly001			; 0.8mks = 2.0 mks for one loop
		NOP

		BSF	RAMportA,_Pulse2PBX
		MOVF	RAMportA,w
		MOVWF	Port_A
		BCF	RAMportA,_Pulse2PBX
		MOVF	RAMportA,w
		MOVWF	Port_A
		CALL	Delay6_4mks
		BSF	RAMportA,_Pulse2PBX
		MOVF	RAMportA,w
		MOVWF	Port_A
		RETURN

;--------------------------------------------------------------------
SendData2PBX_1:
		MOVLW	DataBuf
		MOVWF	FSR
		MOVLW	80h
		MOVWF	BitMask
		MOVLW	.19
		MOVWF	BitCounter

		MOVLW	.13
		MOVWF	TimeCounter
;--------------------------------------------------------------------
; Send Data
Send2PBXCycle0001:
Send2PBXCycle001:
		NOP				; 0.4mks
		NOP				; 0.4mks
; dec time counter
		DECFSZ	TimeCounter,f		; 0.4mks
		GOTO	Send2PBXCycle001			; 0.8mks - one loop is 2 mks
		NOP
; Timeout for current bit expired

		MOVF	INDF0,w		; get current byte from buffer
		ANDWF	BitMask,w
		BTFSS	STATUS,Z	;SS
		GOTO	SendOne2PBX1
;Send Zero
		NOP
		BSF	RAMportA,_Pulse2PBX
		MOVF	RAMportA,w
		MOVWF	Port_A
		GOTO	SendNext2PBX1
SendOne2PBX1:
		BCF	RAMportA,_Pulse2PBX
		MOVF	RAMportA,w
		MOVWF	Port_A
		GOTO	SendNext2PBX1

SendNext2PBX1:
		CALL	Delay6_4mks
;		MOVLW	.3
;		MOVWF	TimeCounter
;Dly6mks2PBX1:
;		NOP				; 0.4mks
;		NOP				; 0.4mks
;		DECFSZ	TimeCounter,f		; 0.4mks
;		GOTO	Dly6mks2PBX1		; 0.8mks = 2.0 mks for one loop
;		NOP

		BSF	RAMportA,_Pulse2PBX
		MOVF	RAMportA,w
		MOVWF	Port_A

		MOVLW	.7
		MOVWF	TimeCounter

		BCF	STATUS,C
		RRF	BitMask,f
		BTFSS	STATUS,C	; if 8 bits processed
		GOTO	SendNext02a2PBX1
		INCF	FSR,f
		BSF	BitMask,7	; should be 80h
		NOP
		GOTO	SendNext012PBX1
SendNext02a2PBX1:
		NOP
		NOP
		NOP
		NOP
SendNext012PBX1:
		NOP
		DECFSZ	BitCounter,f
		GOTO	Send2PBXCycle0001
		GOTO	SendFinish2PBX1
SendFinish2PBX1:
		BSF	RAMportA,_Pulse2PBX
		MOVF	RAMportA,w
		MOVWF	Port_A
		RETURN

;--------------------------------------------------------------------
SendData2Phone:
; and get data from it, too
		MOVLW	DataBuf
		MOVWF	FSR
; Clear incoming buffer
		MOVLW	0
		MOVWF	INDF0
		INCF	FSR,f
		MOVWF	INDF0
		INCF	FSR,f
;		MOVF	INDF0,w
;		ANDLW	1fh
		MOVWF	INDF0
		MOVLW	DataBuf
		MOVWF	FSR

; assume that the first bit is always 1
		MOVLW	80h
		IORWF	INDF0,f		; set current bit

		MOVLW	.19
		MOVWF	BitCounter
		MOVLW	40h
		MOVWF	BitMask

; goto _test_
;--------------------------------------------------------------------
;Send 'START' signal

		BSF	RAMportA,_Pulse2Phone
		MOVF	RAMportA,w
		MOVWF	Port_A
		BCF	RAMportA,_Pulse2Phone
		MOVF	RAMportA,w
		MOVWF	Port_A

		CALL	Delay6_4mks
;		MOVLW	.3
;		MOVWF	TimeCounter
;Dly000:
;		NOP				; 0.4mks
;		NOP				; 0.4mks
;		DECFSZ	TimeCounter,f		; 0.4mks
;		GOTO	Dly000			; 0.8mks = 2.0 mks for one loop
;		NOP

		BSF	RAMportA,_Pulse2Phone
		MOVF	RAMportA,w
		MOVWF	Port_A
; !!!

		BCF	Port_B,_ResetB
		BSF	Port_B,_ResetB	; reset trigger

		CALL	WaitForPulseFromPhone

;		MOVLW	.32
;		MOVWF	TimeCounter
;Dly001:
;		NOP				; 0.4mks
;		NOP				; 0.4mks
;		DECFSZ	TimeCounter,f		; 0.4mks
;		GOTO	Dly001			; 0.8mks = 2.0 mks for one loop
;		NOP

;--------------------------------------------------------------------
; read data from the phone to PBX
		MOVLW	.11
		MOVWF	TimeCounter

GetCycle000:
GetCycle00:
		NOP				; 0.4mks
		NOP				; 0.4mks
; dec time counter
		DECFSZ	TimeCounter,f		; 0.4mks
		GOTO	GetCycle00			; 0.8mks this cycle is 26.0mks
		NOP

; Timeout for current bit expired
		BTFSC	Port_B,_GetLatchB		; check the trigger
		GOTO	GetThisIs1
; Current bit is zero
;	BCF	Port_B,_TestB
		BCF	Port_B,_ResetB
		BSF	Port_B,_ResetB	; reset trigger
		NOP
		NOP
		NOP

		MOVLW	.12
		MOVWF	TimeCounter

		BCF	STATUS,C
		RRF	BitMask,f
		BTFSS	STATUS,C	; if 8 bits processed
		GOTO	GetNext02a
		INCF	FSR,f
		BSF	BitMask,7	; should be 80h
		NOP
		NOP
		NOP
		GOTO	GetNext01
GetNext02a:
		NOP
		NOP
		NOP
GetNext01:
;	BCF	Port_B,_TestB
		DECFSZ	BitCounter,f
		GOTO	GetCycle000	
		GOTO	GetFinish
GetThisIs1:
;	BSF	Port_B,_TestB
		BCF	Port_B,_ResetB
		BSF	Port_B,_ResetB	; reset trigger

		MOVLW	.12
		MOVWF	TimeCounter
		MOVF	BitMask,w
		IORWF	INDF0,f		; set current bit
		BCF	STATUS,C
		RRF	BitMask,f
		BTFSS	STATUS,C	; if 8 bits processed
		GOTO	GetNext02
		INCF	FSR,f
		BSF	BitMask,7	; should be 80h
		GOTO	GetNext01
GetNext02:
		NOP
		GOTO	GetNext01
GetFinish:
 goto bbb
;--------------------------------------------------------------------
; Delay before sending data to the phone
; delay 32*2=64mks
; expect to get answer from phone during this time
; USED ONLY FOR DEBUGGING

		MOVLW	.16	; /4
		MOVWF	TimeCounter
SendData2PhoneDl1:
		NOP				; 0.4mks
		NOP				; 0.4mks
		NOP				; 0.4mks
		NOP				; 0.4mks
		NOP				; 0.4mks

		NOP				; 0.4mks
		NOP				; 0.4mks
		DECFSZ	TimeCounter,f		; 0.4mks
		GOTO	SendData2PhoneDl1	; 0.8mks = 4.0 mks for one loop
		NOP
;--------------------------------------------------------------------
_test_:
bbb:
		MOVLW	DataBuf+2
		MOVWF	FSR
		MOVLW	02h	;80h
		MOVWF	BitMask

		MOVLW	.50	;.19
		MOVWF	BitCounter

		MOVLW	.13
		MOVWF	TimeCounter
; Send Data
SendCycle000:
SendCycle00:
		NOP				; 0.4mks
		NOP				; 0.4mks
; dec time counter
		DECFSZ	TimeCounter,f		; 0.4mks
		GOTO	SendCycle00			; 0.8mks - one loop is 2 mks
		NOP
; Timeout for current bit expired

		MOVF	INDF0,w		; get current byte from buffer
		ANDWF	BitMask,w
		BTFSS	STATUS,Z	;SS
		GOTO	SendOne
;Send Zero
		NOP
		BSF	RAMportA,_Pulse2Phone
		MOVF	RAMportA,w
		MOVWF	Port_A
		GOTO	SendNext
SendOne:
		BCF	RAMportA,_Pulse2Phone
		MOVF	RAMportA,w
		MOVWF	Port_A
		GOTO	SendNext

SendNext:
		CALL	Delay6_4mks
;		MOVLW	.3
;		MOVWF	TimeCounter
;Dly6mks:
;		NOP				; 0.4mks
;		NOP				; 0.4mks
;		DECFSZ	TimeCounter,f		; 0.4mks
;		GOTO	Dly6mks			; 0.8mks = 2.0 mks for one loop
;		NOP

		BSF	RAMportA,_Pulse2Phone
		MOVF	RAMportA,w
		MOVWF	Port_A

		MOVLW	.7
		MOVWF	TimeCounter

		BCF	STATUS,C
		RRF	BitMask,f
		BTFSS	STATUS,C	; if 8 bits processed
		GOTO	SendNext02a
		NOP
		INCF	FSR,f
		BSF	BitMask,7	; should be 80h
		GOTO	SendNext01
SendNext02a:
		NOP
		NOP
		NOP
		NOP
SendNext01:
		NOP
		DECFSZ	BitCounter,f
		GOTO	SendCycle000
		GOTO	SendFinish
SendFinish:
		BSF	RAMportA,_Pulse2Phone
		MOVF	RAMportA,w
		MOVWF	Port_A
; goto _test_

		RETURN

;--------------------------------------------------------------------
Test:
		CALL	SetInitialBuffer001
Test1:
		CALL	RedLEDon
		CALL	GreenLEDoff
		CALL	Wait
		CALL	RedLEDoff
		CALL	GreenLEDon
		CALL	SkipIdleState
;		CALL	GreenLEDoff
;		CALL	WaitForPulseFromPBX

;		BSF	RAMportB,_TestA
;		MOVF	RAMportB,w
;		MOVWF	Port_B
;		CALL	Delay6_4mks
;		BCF	RAMportB,_TestA
;		MOVF	RAMportB,w
;		MOVWF	Port_B
Test001:
;		CALL	SetInitialBuffer001
;		CALL	SendData2PBX
;		CALL	SetInitialBuffer002
		CALL	SendData2PBX
		CALL	SendData2Phone
		GOTO	Test001
;
;		CALL	Delay25_6mks
;		CALL	Delay25_6mks

;		CALL	GreenLEDoff
		GOTO	Test1

;--------------------------------------------------------------------
RedLEDon:
		BSF	RAMportA,_RedLED
		GOTO	UpdatePortA

;--------------------------------------------------------------------
RedLEDoff:
		BCF	RAMportA,_RedLED
		GOTO	UpdatePortA

;--------------------------------------------------------------------
GreenLEDon:
		BSF	RAMportA,_GreenLED
		GOTO	UpdatePortA

;--------------------------------------------------------------------
GreenLEDoff:
		BCF	RAMportA,_GreenLED
		GOTO	UpdatePortA

;--------------------------------------------------------------------
;------- Update PortA based on memory mirror cell ------------
UpdatePortA:
		MOVWF	RAMportAtemp
		MOVF	RAMportA,w
		MOVWF	Port_A
		MOVF	RAMportAtemp,w
		RETURN

;--------------------------------------------------------------------
;------- Update PortB based on memory mirror cell ------------
UpdatePortB:
		MOVWF	RAMportBtemp
		MOVF	RAMportB,w
		MOVWF	Port_B
		MOVF	RAMportBtemp,w
		RETURN

;--------------------------------------------------------------------
PowerOnInit:
; Set Bank 0 (00h-7fh)
		BCF	STATUS,RP1
		BCF	STATUS,RP0

; Set Bank 1 (80h -ffh)
		BSF	STATUS,RP0
		MOVLW	_Init_A
		MOVWF	TRISA		;Set data direction for Port_A
		MOVLW	_Init_B
		MOVWF	TRISB		;Set data direction for Port_B
		BCF	STATUS,RP0
		CLRF	Port_A		; turn off everything
		CLRF	Port_B		;
		RETURN

;--------------------------------------------------------------------
Delay6_4mks:
		NOP			; 0.4
		NOP			; 0.4
		NOP			; 0.4
		NOP			; 0.4
		NOP			; 0.4

		NOP			; 0.4
		NOP			; 0.4
		NOP			; 0.4
		NOP			; 0.4
		NOP			; 0.4

		NOP			; 0.4
		NOP			; 0.4
		NOP			; 0.4

		RETURN			; 0.8 + 0.8

;--------------------------------------------------------------------
Delay50ms:
		MOVLW	.98
		MOVWF	dly_temp
Dl_1:
		CALL	Delay25_6mks
		CALL	Delay25_6mks
		CALL	Delay25_6mks
		CALL	Delay25_6mks
		CALL	Delay25_6mks
		CALL	Delay25_6mks
		CALL	Delay25_6mks
		CALL	Delay25_6mks
		CALL	Delay25_6mks
		CALL	Delay25_6mks
		CALL	Delay25_6mks
		CALL	Delay25_6mks
		CALL	Delay25_6mks
		CALL	Delay25_6mks
		CALL	Delay25_6mks
		CALL	Delay25_6mks
		CALL	Delay25_6mks
		CALL	Delay25_6mks
		CALL	Delay25_6mks

		DECFSZ	dly_temp,f
		GOTO	Dl_1
		RETURN

;--------------------------------------------------------------------
Delay25_6mks:		; 25.6=32-6.4
		MOVLW	.6	; /4  = 24mks
		MOVWF	TimeCounter25_6
Delay25_6mksA:
		NOP				; 0.4mks
		NOP				; 0.4mks
		NOP				; 0.4mks
		NOP				; 0.4mks
		NOP				; 0.4mks

		NOP				; 0.4mks
		NOP				; 0.4mks
		DECFSZ	TimeCounter25_6,f		; 0.4mks
		GOTO	Delay25_6mksA		; 0.8mks = 4.0 mks for one loop
		NOP

		RETURN	; 24.8+0.8=25.6 mks

;-----------------------------------------------------------------------------
; Serial data format:
;  01234567
; 0xxxxxxxx1
; 0-Start bit (log 0=+12V)
; 1-Stop bit (log 1=-12V)

;----------------------------- Serial port routines --------------------------
;- Derived from AN555 
;	TITLE           "RS232 Communications : Half Duplex : PIC16C8x"
;	SUBTITLE        "Software Implementation : Interrupt Driven"
;  Description :
;               Half Duplex RS-232 Mode Is implemented in Software.
;               Both Reception & Transmission are Interrupt driven
;               Only 1 peripheral (RTCC) used for both transmission & reception
;               RTCC is used for both timing generation (for bit transmission & bit polling)
;               and Start Bit Detection in reception mode.
;               This is explained in more detail in the Interrupt Subroutine.
;               Programmable Baud Rate (speed depnding on Input Clock Freq.), programmable
;               #of bits, Parity enable/disable, odd/even parity is implemented.
;                       Parity & Framing errors are detected on Reception
;
;                               RS-232 Parameters
;
;The RS-232 Parameters are defined as shown below:
;
;               _ClkIn          :       Input Clock Frequency of the processor
;                                       (NOTE : RC Clock Mode Is Not Suggested due to wide variations)
;               _BaudRate       :       Desired Baud Rate. Any valid value can be used.
;                                       The highest Baud Rate achievable depends on Input Clock Freq.
;                                       300 to 4800 Baud was tested using 4 Mhz Input Clock
;                                       300 to 19200 Baud was tested using 10 Mhz Input Clock
;                                       Higher rates can be obtained using higher Input Clock Frequencies.
;                                       Once the _BaudRate & _ClkIn are specified the program
;                                       automatically selectes all the appropiate timings
;               _DataBits       :       Can specify 1 to 8 Bits.
;               _StopBits       :       Limited to 1 Stop Bit. Must set it to 1.
;               _PARITY_ENABLE  :       Parity Enable Flag. Set it to TRUE or FALSE. If PARITY
;                                       is used, then set it to TRUE, else FALSE. See "_ODD_PARITY" flag
;                                       description below
;               _ODD_PARITY     :       Set it to TRUE or FALSE. If TRUE, then ODD PARITY is used, else
;                                       EVEN Parity Scheme is used.
;                                       This Flag is ignored if _PARITY_ENABLE is set to FALSE.
;                
;
;  Usage :
;               An example is given in the main program on how to Receive & Transmit Data
;               In the example, the processor waits until a command is received. The command is interpreted
;               as the A/D Channel Number of PIC16C71. Upon reception of a command, the desired A/D channel
;               is selected and after A/D conversion, the 8 Bit A/D data is transmitted back to the Host.
;
;                       The RS-232 Control/Status Reg's bits are explained below :
;
;       "SerialStatus"          : RS-232 Status/Control Register
;
;       Bit 0   :       _txmtProgress   (1 if transmission in progress, 0 if transmission is complete)
;                                       After a byte is transmitted by calling "PutChar" function, the
;                                       user's code can poll this bit to check if transmission is complete.
;                                       This bit is reset after the STOP bit has been transmitted
;       Bit 1   :       _txmtEnable     Set this bit to 1 on initialization to enable transmission.
;                                       This bit can be used to Abort a transmission while the transmitter
;                                       is in progress (i.e when _txmtProgress = 1)
;       Bit 2   :       _rcvProgress    Indicates that the receiver is in middle of reception.It is reset when
;                                       a byte is received.
;       Bit 3   :       _rcvOver        This bit indicates the completion of Reception of a Byte. The user's
;                                       code can poll this bit after calling "GetChar" function. Once "GetChar"
;                                       function is called, this bit is 1 and is set to 0 after reception of
;                                       a complete byte (parity bit if enabled & stop bit)
;       Bit 4   :       _ParityErr      A 1 indicates Parity Error on Reception (for both even & odd parity) 
;       Bit 5   :       _FrameErr       A 1 indicates Framing Error On Reception
;
;       Bit 6   :       _unused_        Unimplemented Bit
;
;       Bit 7   :       _parityBit      The 9 th bit of transmission or reception (status of PARITY bit
;                                       if parity is enabled)
;
;       To Transmit A Byte Of Data :
;                       1) Make sure _txmtProgress & _rcvOver bits are cleared
;                       2) Load TxReg with data to be transmitted
;                       3) CALL  PutChar function                   
;
;       To Receive A Byte Of Data :
;                       1) Make sure _txmtProgress & _rcvOver bits are cleared
;                       2) CALL GetChar function
;                       3) The received Byte is in TxReg after _rcvOver bit is cleared
;
;
;
;       Program:          RS232.ASM 
;       Revision Date:   
;	                  May 17,1994 Scott Fink    (Rev 2)
;	                        	Corrected 7 bit and parity operation, corrected stop bit generation, corrected
;                       		receive prescaler settings.  Protected against inadvertant WDT reset.
;                         1-16-97      Compatibility with MPASMWIN 1.40

;			July-26-1998	Deleted RTS/CTS functionality

;*********************************************************************************************************
;                               Setup RS-232 Parameters
;*********************************************************************************************************

_ClkIn          equ     .10000000         ; Input Clock Frequency is 4 Mhz
_BaudRate       set     .19200            ; Baud Rate (bits per second) is
; .2400 is maximum for .3580000Hz resonator

_DataBits       set     .8               ; 8 bit data, can be 1 to 8
_StopBits       set     .1               ; 1 Stop Bit, 2 Stop Bits is not implemented

#define _PARITY_ENABLE  FALSE           ; NO Parity
#define _ODD_PARITY     FALSE           ; EVEN Parity, if Parity enabled

;*****************************************************************************************
;				RS-232 Header File
;   PIC16C6X/7X/8X
;*****************************************************************************************

_ClkOut		equ	(_ClkIn >> 2)		; Instruction Cycle Freq = CLKIN/4 
;

_CyclesPerBit	set	(_ClkOut/_BaudRate)
_tempCompute	set	(_CyclesPerBit >> 8)
;
;*****************************************************************************************
;		Auto Generation Of Prescaler & Rtcc Values
;   Computed during Assembly Time
;*****************************************************************************************

;  At first set Default values for RtccPrescale & RtccPreLoad
;
RtccPrescale	set	0
RtccPreLoad	set	_CyclesPerBit
UsePrescale	set	FALSE

 if (_tempCompute >= 1)
RtccPrescale	set	0
RtccPreLoad	set	(_CyclesPerBit >> 1)

UsePrescale	set	TRUE
 endif

 if (_tempCompute >= .2)
RtccPrescale	set	1
RtccPreLoad	set	(_CyclesPerBit >> 2)
 endif

 if (_tempCompute >= .4)
RtccPrescale	set	2
RtccPreLoad	set	(_CyclesPerBit >> 3)
 endif

 if (_tempCompute >= .8)
RtccPrescale	set	3
RtccPreLoad	set	(_CyclesPerBit >> 4)
 endif


 if (_tempCompute >= .16)
RtccPrescale	set	4
RtccPreLoad	set	(_CyclesPerBit >> 5)
 endif


 if (_tempCompute >= .32)
RtccPrescale	set	5
RtccPreLoad	set	(_CyclesPerBit >> 6)
 endif

 
 if (_tempCompute >= .64)
RtccPrescale	set	6
RtccPreLoad	set	(_CyclesPerBit >> 7)
 endif


 if   (_tempCompute >= .128)
RtccPrescale	set	7
RtccPreLoad	set	(_CyclesPerBit >> 8)
 endif

;
     if( (RtccPrescale == 0) && (RtccPreLoad < .60))
		messg	"Warning : Baud Rate May Be Too High For This Input Clock"
     endif
;
; Compute RTCC & Presclaer Values For 1.5 Times the Baud Rate for Start Bit Detection
;

_SBitCycles	set	(_ClkOut/_BaudRate) + ((_ClkOut/2)/_BaudRate)
_tempCompute	set	(_SBitCycles >> 8)

_BIT1_INIT	set	08
SBitPrescale	set	0
SBitRtccLoad	set	_SBitCycles


 if (_tempCompute >= 1)
SBitPrescale	set	0
SBitRtccLoad	set	(_SBitCycles >> 1)
_BIT1_INIT	set	0
 endif

 if (_tempCompute >= 2)
SBitPrescale	set	1
SBitRtccLoad	set	(_SBitCycles >> 2)
 endif

 if (_tempCompute >= 4)
SBitPrescale	set	2
SBitRtccLoad	set	(_SBitCycles >> 3)
 endif

 if (_tempCompute >= 8)
SBitPrescale	set	3
SBitRtccLoad	set	(_SBitCycles >> 4)
 endif


 if (_tempCompute >= .16)
SBitPrescale	set	4
SBitRtccLoad	set	(_SBitCycles >> 5)
 endif


 if (_tempCompute >= .32)
SBitPrescale	set	5
SBitRtccLoad	set	(_SBitCycles >> 6)
 endif


 if (_tempCompute >= .64)
SBitPrescale	set	6
SBitRtccLoad	set	(_SBitCycles >> 7)
 endif


 if   (_tempCompute >= .128)
SBitPrescale	set	7
SBitRtccLoad	set	(_SBitCycles >> 8)
 endif

    

;
;*****************************************************************************************
;
#define	_Cycle_Offset1	.24			;account for interrupt latency, call time

LOAD_RTCC	MACRO	Mode, K, Prescale

    if(UsePrescale == 0 && Mode == 0)
	movlw	-K + _Cycle_Offset1
    else
	movlw	-K + (_Cycle_Offset1 >> (Prescale+1))  ; Re Load RTCC init value + INT Latency Offset
    endif
	movwf	TMR0		; Note that Prescaler is cleared when RTCC is written

		ENDM
;*****************************************************************************************

;***************************************************************************************************

_OPTION_SBIT	set	0x38		; Increment on Ext Clock (falling edge), for START Bit Detect

  if UsePrescale
_OPTION_INIT	set	0x00		; Prescaler is used depending on Input Clock & Baud Rate
  else
_OPTION_INIT	set	0x0F
  endif

;*********************************************************************************************************
;                               RS-232 Routines
;;*********************************************************************************************************
;                               Interrupt Service Routine
;
; Only RTCC Inturrupt Is used. RTCC Inturrupt is used as timing for Serial Port Receive & Transmit
; Since RS-232 is implemented only as a Half Duplex System, The RTCC is shared by both Receive &
; Transmit Modules.
;       Transmission :
;                       RTCC is setup for Internal Clock increments and interrupt is generated when
;                       RTCC overflows. Prescaler is assigned, depending on The INPUT CLOCK & the
;                       desired BAUD RATE.
;       Reception :
;                       When put in receive mode, RTCC is setup for external clock mode (FALLING EDGE)
;                       and preloaded with 0xFF. When a Falling Edge is detected on RTCC Pin, RTCC 
;                       rolls over and an Interrupt is generated (thus Start Bit Detect). Once the start
;                       bit is detected, RTCC is changed to INTERNAL CLOCK mode and RTCC is preloaded
;                       with a certain value for regular timing interrupts to Poll RTCC Pin (i.e RX pin). 
;
;*********************************************************************************************************

Interrupt:
	btfss   INTCON,RTI_Flag
	retfie                          ; other interrupt, simply return & enable GIE
;
; Save Status On INT : WREG & STATUS Regs
;
	movwf   SaveWReg
	swapf   STATUS,W               ; affects no STATUS bits : Only way OUT to save STATUS Reg ?????
	movwf   SaveStatus
;
	btfsc   _txmtProgress
	goto    _TxmtNextBit            ; Txmt Next Bit
	btfsc   _rcvProgress
	goto    _RcvNextBit             ; Receive Next Bit
	goto    _SBitDetected           ; Must be start Bit     
;
RestoreIntStatus:
	swapf   SaveStatus,W
	movwf   STATUS                 ; restore STATUS Reg
	swapf   SaveWReg, F             ; save WREG
	swapf   SaveWReg,W              ; restore WREG
	bcf     INTCON,RTI_Flag
	retfie
;
;*********************************************************************************************************
;  
;  
;
; Configure TX Pin as output, make sure TX Pin Comes up in high state on Reset
; Configure, RX_Pin (RTCC pin) as Input, which is used to poll data on reception
;
;  Program Memory :     9 locations
;  Cycles         :     10
;*********************************************************************************************************
						
InitSerialPort:
	clrf    SerialStatus
	return
;
;*********************************************************************************************************

;*********************************************************************************************************
;				PutChar Function
;
;	Function to transmit A Byte Of Data
;	Before calling this routine, load the Byte to be transmitted into TxReg
;	Make sure _txmtProgress & _rcvOver bits (in Status Reg) are cleared before
;	calling this routine
;
;  Program Memory :	6 locations (10 locations if PARITY is Used)
;  Cycles	  :	8 (13 if PARITY is Used)
;
;*********************************************************************************************************
RS232_PutChar:
	bsf	_txmtEnable			; enable transmission
	bsf	_txmtProgress

	movlw	_DataBits+1
	movwf	BitCount
	movlw	1
	movwf	ExtraBitCount	

	decf	BitCount,f

	call	_TxmtStartBit
	bsf	INTCON,RTI_En				; Enable RTCC Overflow INT
	retfie					; return with _GIE Bit Set

RS232_PutChar1:
	MOVWF	temp12
	movwf   TxReg
	call    RS232_PutChar
	btfsc   _txmtProgress
	goto    $-1                     ; Loop Until Transmission Over, User Can Perform Other Jobs

		INCF	CharCounter,f
		MOVF	CharCounter,w
		SUBLW	.19
		BTFSS	STATUS,Z
		GOTO	RS_2
		MOVLW	' '		;
		call    RS232_PutChar
		btfsc   _txmtProgress
		goto    $-1                     ; Loop Until Transmission Over, User Can Perform Other Jobs
		GOTO	RS_E
RS_2:
		MOVF	CharCounter,w
		SUBLW	.19+.3
		BTFSS	STATUS,Z
		GOTO	RS_3
		MOVLW	' '		;
		call    RS232_PutChar
		btfsc   _txmtProgress
		goto    $-1                     ; Loop Until Transmission Over, User Can Perform Other Jobs
		GOTO	RS_E
RS_3:
		MOVF	CharCounter,w
		SUBLW	.19+.3+.47
		BTFSS	STATUS,Z
		GOTO	RS_E
		MOVLW	' '		;
		call    RS232_PutChar
		btfsc   _txmtProgress
		goto    $-1                     ; Loop Until Transmission Over, User Can Perform Other Jobs
		GOTO	RS_E
RS_E:
	MOVF	temp12,w
	RETURN
;
;*********************************************************************************************************
;			Internal Subroutine
; entered from Interrupt Service Routine when Start Bit Is detected.
;
;  Program Memory :   30 locations  (38 locations if PARITY is used)
;  Cycles	  :   15 Worst Case
;
;*********************************************************************************************************

_TxmtNextBit:
	bcf	STATUS,RP0
	LOAD_RTCC  0,RtccPreLoad, RtccPrescale	; Macro to reload RTCC

	movf	BitCount, F			;done with data xmission?
	btfsc	STATUS,Z
	goto	_ParityOrStop			;yes, do parity or stop bit

	decf	BitCount, F
	goto	_NextTxmtBit			;no, send another

_ParityOrStop:
	movf	ExtraBitCount,f			;check if sending stop bit
	btfsc	STATUS,Z
	goto	DoneTxmt
	decf 	ExtraBitCount,f

_StopBit:
	bsf	RAMportB,_TX				; STOP Bit is High
	CALL	UpdatePortB
	goto	RestoreIntStatus
;	goto	DoneTxmt

_NextTxmtBit:
	bsf	STATUS,C
	rrf	TxReg, F
	btfss	STATUS,C
        bcf	RAMportB,_TX
	CALL	UpdatePortB
	btfsc	STATUS,C
	bsf	RAMportB,_TX
	CALL	UpdatePortB

	btfss	_txmtEnable
	bsf	INTCON,RTI_En				; disable further interrupts, Transmission Aborted

	goto	RestoreIntStatus

DoneTxmt
	bsf	RAMportB,_TX				;STOP Bit is High
	CALL	UpdatePortB
	bcf	INTCON,RTI_En				;disable further interrupts
	bcf	_txmtProgress			;indicates end of xmission
	goto	RestoreIntStatus
;
;*********************************************************************************************************
;			Internal Subroutine
; entered from Interrupt Service Routine when Start Bit Is detected.
;
;  Program Memory :	9 locations
;  Cycles	  :	10
;
;*********************************************************************************************************
_TxmtStartBit:
	bcf	STATUS,RP0
	clrf	TMR0
	clrwdt
	bsf	STATUS,RP0
	movlw	07h
	movwf	OPTIONREG
	bcf	STATUS,RP0
	clrf	TMR0
	bsf	STATUS,RP0
	movlw	0Fh
	movwf	OPTIONREG
	clrwdt
	movlw	(_OPTION_INIT | RtccPrescale)
	movwf	OPTIONREG				; Set Option Reg Located In Page 1
	bcf	STATUS,RP0				; make sure to select Page 0
	bcf	RAMportB,_TX				; Send Start Bit
	CALL	UpdatePortB
	movlw	-RtccPreLoad			; Prepare for Timing Interrupt
	movwf	TMR0
	bcf	INTCON,RTI_Flag
	return

;*****************************************************************************************
;			GetChar Function
;  Receives a Byte Of Data
;		When reception is complete, _rcvOver Bit is cleared
;		The received data is in RxReg
;
;  Program Memory :	15 locations (17 locations if PARITY is used)
;  Cycles	  :	16 (18 if PARITY is USED)
;
;*****************************************************************************************
GetChar:
	bcf	STATUS,RP0
	bsf	_rcvOver		; Enable Reception, this bit gets reset on Byte Rcv Complete

	movlw	_DataBits+1
	movwf	BitCount
	movlw	1
	movwf	ExtraBitCount	

        clrf	RxReg
	bcf	_FrameErr
        bcf	_ParityErr	     ; Init Parity & Framing Errors
	clrf	TMR0
	clrwdt
	bsf	STATUS,RP0
	movlw	07h
	movwf	OPTIONREG
	bcf	STATUS,RP0
	clrf	TMR0
	bsf	STATUS,RP0
	movlw	0Fh
	movwf	OPTIONREG
	clrwdt
        movlw	_OPTION_SBIT	     ; Inc On Ext Clk Falling Edge
	movwf	OPTIONREG		     ; Set Option Reg Located In Page 1
	bcf	STATUS,RP0		     ; make sure to select Page 0
	movlw	0xFF
	movwf	TMR0		     ; A Start Bit will roll over RTCC & Gen INT
	bcf	INTCON,RTI_Flag
	bsf	INTCON,RTI_En		     ; Enable RTCC Interrupt
	retfie			     ; Enable Global Interrupt

;*****************************************************************************************
;			Internal Subroutine
; entered from Interrupt Service Routine when Start Bit Is detected.
;
;  Program Memory :	14 locations
;  Cycles	  :	12 (worst case)
;
;*****************************************************************************************
_SBitDetected:
	bcf	STATUS,RP0
	btfsc	RX_Pin				; Make sure Start Bit Interrupt is not a Glitch
	goto	_FalseStartBit			; False Start Bit	
	bsf	_rcvProgress
	clrf	TMR0
	clrwdt
	bsf	STATUS,RP0
	movlw	07h
	movwf	OPTIONREG
	bcf	STATUS,RP0
	clrf	TMR0
	bsf	STATUS,RP0
	movlw	0Fh
	movwf	OPTIONREG
	clrwdt
	movlw	(_BIT1_INIT | SBitPrescale)	; Switch Back to INT Clock
	movwf	OPTIONREG				; Set Option Reg Located In Page 1
	bcf	STATUS,RP0				; make sure to select Page 0
	LOAD_RTCC  1,(SBitRtccLoad), SBitPrescale
	goto	RestoreIntStatus

_FalseStartBit:
	movlw	0xFF
        movwf	TMR0				; reload RTCC with 0xFF for start bit detection
	goto	RestoreIntStatus

;*****************************************************************************************
;			Internal Subroutine
; entered from Interrupt Service Routine when Start Bit Is detected.
;
;  Program Memory :	28 locations ( 43 locations with PARITY enabled)
;  Cycles	  :     24 Worst Case 
;
;*****************************************************************************************
_RcvNextBit:
	clrwdt
	bsf	STATUS,RP0
	movlw	07h
	movwf	OPTIONREG
	bcf	STATUS,RP0
	clrf	TMR0
	clrwdt
	bsf	STATUS,RP0
	movlw	07h
	movwf	OPTIONREG
	bcf	STATUS,RP0
	clrf	TMR0
	bsf	STATUS,RP0
	movlw	0Fh
	movwf	OPTIONREG
	clrwdt
	movlw	(_OPTION_INIT | RtccPrescale)	; Switch Back to INT Clock
	movwf	OPTIONREG				; Set Option Reg Located In Page 1

	bcf	STATUS,RP0
	movf	Port_A,W	; read RX pin immediately into WREG
	movwf	RxTemp
	LOAD_RTCC  0,RtccPreLoad, RtccPrescale	; Macro to reload RTCC
	movf	Port_A,W
	xorwf	RxTemp,W
	andlw	RX_MASK		; mask for only RX PIN (RA4)
	btfsc	STATUS,Z
	goto	_PinSampled	; both samples are same state
_SampleAgain:
	movf	Port_A,W
	movwf	RxTemp		; 2 out of 3 majority sampling done
_PinSampled:
	movf	BitCount,f
	btfsc	STATUS,Z
	goto	_RcvP_Or_S

	decfsz	BitCount, F
	goto	_NextRcvBit

_RcvP_Or_S:
_RcvStopBit:
	btfss	RX
	bsf	_FrameErr		; may be framing Error or Glitch        
	bcf	INTCON,RTI_En			; disable further interrupts
	bcf	_rcvProgress
	bcf	_rcvOver		; Byte Received, Can RCV/TXMT an other Byte

	goto	RestoreIntStatus

_NextRcvBit:
	bcf	STATUS,C
	btfsc	RX			; prepare bit for shift
	bsf	STATUS,C	
	rrf	RxReg, F		; shift in received data	
	goto	RestoreIntStatus


		END

