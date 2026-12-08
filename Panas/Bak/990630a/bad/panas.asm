; Date: 30-June-1999 Rev. A
;------------------- Project 'Panasonic PBX protocol analyzer' -------
; F=10MHz
; 1 command=.4 mks or .8 mks
; RC=On, WDT=OFF
fuses
; #include <p16F84.in        ; processor specific variable definitions
;	 __CONFIG   _CP_OFF & _WDT_ON & _PWRTE_ON & _RC_OSC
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

Start:
		CALL	PowerOnInit
		CALL	InitSerialPort
Begin:
;		CALL	Wait
		CALL	TestGetData
		CALL	SendData
		GOTO	Begin

;--------------------------------------------------------------------
GetData:
		CALL	ClearBuffer
; waiting for the 'START SIGNAL' to appear
WaitForStart:
		BTFSS	Port_B,_GetA
		GOTO	WaitForStart
; waiting for the 'START SIGNAL' to finish
WaitForStart1:
		BTFSC	Port_B,_GetA
		GOTO	WaitForStart1
; Collect RealData
		CALL	Delay25_6mks
		CALL	Delay3_2mks	; right to the pulse middle
		BTFSS	Port_B,_GetB
		BSF	DataBuf+0,7	; 00
		CALL	Delay2_4mks

		CALL	Delay25_6mks
		CALL	Delay3_2mks	; right to the pulse middle
		BTFSS	Port_B,_GetB
		BSF	DataBuf+0,6	; 01
		CALL	Delay2_4mks

		CALL	Delay25_6mks
		CALL	Delay3_2mks	; right to the pulse middle
		BTFSS	Port_B,_GetB
		BSF	DataBuf+0,5	; 02
		CALL	Delay2_4mks

		CALL	Delay25_6mks
		CALL	Delay3_2mks	; right to the pulse middle
		BTFSS	Port_B,_GetB
		BSF	DataBuf+0,4	; 03
		CALL	Delay2_4mks

		CALL	Delay25_6mks
		CALL	Delay3_2mks	; right to the pulse middle
		BTFSS	Port_B,_GetB
		BSF	DataBuf+0,3	; 04
		CALL	Delay2_4mks

		CALL	Delay25_6mks
		CALL	Delay3_2mks	; right to the pulse middle
		BTFSS	Port_B,_GetB
		BSF	DataBuf+0,2	; 05
		CALL	Delay2_4mks

		CALL	Delay25_6mks
		CALL	Delay3_2mks	; right to the pulse middle
		BTFSS	Port_B,_GetB
		BSF	DataBuf+0,1	; 06
		CALL	Delay2_4mks

		CALL	Delay25_6mks
		CALL	Delay3_2mks	; right to the pulse middle
		BTFSS	Port_B,_GetB
		BSF	DataBuf+0,0	; 07
		CALL	Delay2_4mks

		RETURN

;--------------------------------------------------------------------
ClearBuffer:
		MOVLW	DataBuf
		MOVWF	FSR
		MOVLW	BufferLength
		MOVWF	BitCounter
ClearBufferCycle:
		MOVLW	'0'
		MOVWF	INDF0
		INCF	FSR,f
		DECFSZ	BitCounter,f
		GOTO	ClearBufferCycle
		RETURN

;--------------------------------------------------------------------
SendData:
		CALL	GreenLEDon
		MOVLW	'#'
		CALL	RS232_PutChar1
		MOVLW	DataBuf
		MOVWF	FSR
		MOVLW	BufferLength
		MOVWF	BitCounter
SendDataCycle:
		MOVF	INDF0,w
		CALL	RS232_PutChar1
		INCF	FSR,f
		DECFSZ	BitCounter,f
		GOTO	SendDataCycle
		MOVLW	0dh
		CALL	RS232_PutChar1
		MOVLW	0Ah
		CALL	RS232_PutChar1
		CALL	GreenLEDoff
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
Wait:	; waiting 'clean' state to beging
		MOVLW	.200
		MOVWF	TimeCounter
Wait00:
		BTFSS	Port_B,_GetB
		GOTO	Wait
;
		DECFSZ	TimeCounter,f
		GOTO	Wait00
		RETURN

;--------------------------------------------------------------------
_Time1		EQU	.16
_Time2		EQU	.14

TestGetData:
		CALL	ClearBuffer
		MOVLW	DataBuf
		MOVWF	FSR
		MOVLW	_Time1
		MOVWF	TimeCounter
;		MOVLW	BufferLength+1
;		MOVWF	BitCounter
; waiting for the 'START SIGNAL' to appear
TWaitForStart:
		BTFSC	Port_B,_GetB
		GOTO	TWaitForStart
; waiting for the 'START SIGNAL' to finish
TWaitForStart1:
		BTFSS	Port_B,_GetB
		GOTO	TWaitForStart1
; Collect RealData
CycleBit0:
		BTFSS	Port_B,_GetB		; 0.4mks
		GOTO	Next00			;
; dec time counter
		DECFSZ	TimeCounter,f		; 0.4mks
		GOTO	CycleBit0			;
; Timeout for current bit expired
; Current bit is zero
		MOVLW	_Time1
		MOVWF	TimeCounter
		BCF	INDF0,7
Next01:
		DECFSZ	BitCounter,f
		GOTO	CycleBit0	
		GOTO	Finish0
Next00:
		MOVLW	_Time2
		MOVWF	TimeCounter
		BSF	INDF0,7
Next02:
		BTFSS	Port_B,_GetB
		GOTO	Next02			; wait till the end of current pulse
		GOTO	Next01		
Finish0:
; Process bit 1
		MOVLW	_Time1
		MOVWF	TimeCounter
CycleBit1:
		BTFSS	Port_B,_GetB		; 0.4mks
		GOTO	Next10			;
; dec time counter
		DECFSZ	TimeCounter,f		; 0.4mks
		GOTO	CycleBit1		;
; Timeout for current bit expired
; Current bit is zero
		MOVLW	_Time1
		MOVWF	TimeCounter
		BCF	INDF0,6
Next11:
		DECFSZ	BitCounter,f
		GOTO	CycleBit1
		GOTO	Finish1
Next10:
		MOVLW	_Time2
		MOVWF	TimeCounter
		BSF	INDF0,6
Next12:
		BTFSS	Port_B,_GetB
		GOTO	Next12			; wait till the end of current pulse
		GOTO	Next11
Finish1:
; Process bit 2
		MOVLW	_Time1
		MOVWF	TimeCounter
CycleBit2:
		BTFSS	Port_B,_GetB		; 0.4mks
		GOTO	Next20			;
; dec time counter
		DECFSZ	TimeCounter,f		; 0.4mks
		GOTO	CycleBit2		;
; Timeout for current bit expired
; Current bit is zero
		MOVLW	_Time1
		MOVWF	TimeCounter
		BCF	INDF0,5
Next21:
		DECFSZ	BitCounter,f
		GOTO	CycleBit2
		GOTO	Finish2
Next20:
		MOVLW	_Time2
		MOVWF	TimeCounter
		BSF	INDF0,5
Next22:
		BTFSS	Port_B,_GetB
		GOTO	Next22			; wait till the end of current pulse
		GOTO	Next21
Finish2:
; Process bit 3
		MOVLW	_Time1
		MOVWF	TimeCounter
CycleBit3:
		BTFSS	Port_B,_GetB		; 0.4mks
		GOTO	Next30			;
; dec time counter
		DECFSZ	TimeCounter,f		; 0.4mks
		GOTO	CycleBit3		;
; Timeout for current bit expired
; Current bit is zero
		MOVLW	_Time1
		MOVWF	TimeCounter
		BCF	INDF0,4
Next31:
		DECFSZ	BitCounter,f
		GOTO	CycleBit3
		GOTO	Finish3
Next30:
		MOVLW	_Time2
		MOVWF	TimeCounter
		BSF	INDF0,4
Next32:
		BTFSS	Port_B,_GetB
		GOTO	Next32			; wait till the end of current pulse
		GOTO	Next31
Finish3:
; Process bit 4
		MOVLW	_Time1
		MOVWF	TimeCounter
CycleBit4:
		BTFSS	Port_B,_GetB		; 0.4mks
		GOTO	Next40			;
; dec time counter
		DECFSZ	TimeCounter,f		; 0.4mks
		GOTO	CycleBit4		;
; Timeout for current bit expired
; Current bit is zero
		MOVLW	_Time1
		MOVWF	TimeCounter
		BCF	INDF0,3
Next41:
		DECFSZ	BitCounter,f
		GOTO	CycleBit4
		GOTO	Finish4
Next40:
		MOVLW	_Time2
		MOVWF	TimeCounter
		BSF	INDF0,3
Next42:
		BTFSS	Port_B,_GetB
		GOTO	Next42			; wait till the end of current pulse
		GOTO	Next41
Finish4:
; Process bit 5
		MOVLW	_Time1
		MOVWF	TimeCounter
CycleBit5:
		BTFSS	Port_B,_GetB		; 0.4mks
		GOTO	Next50			;
; dec time counter
		DECFSZ	TimeCounter,f		; 0.4mks
		GOTO	CycleBit5		;
; Timeout for current bit expired
; Current bit is zero
		MOVLW	_Time1
		MOVWF	TimeCounter
		BCF	INDF0,2
Next51:
		DECFSZ	BitCounter,f
		GOTO	CycleBit5
		GOTO	Finish5
Next50:
		MOVLW	_Time2
		MOVWF	TimeCounter
		BSF	INDF0,2
Next52:
		BTFSS	Port_B,_GetB
		GOTO	Next52			; wait till the end of current pulse
		GOTO	Next51
Finish5:
; Process bit 6
		MOVLW	_Time1
		MOVWF	TimeCounter
CycleBit6:
		BTFSS	Port_B,_GetB		; 0.4mks
		GOTO	Next60			;
; dec time counter
		DECFSZ	TimeCounter,f		; 0.4mks
		GOTO	CycleBit6		;
; Timeout for current bit expired
; Current bit is zero
		MOVLW	_Time1
		MOVWF	TimeCounter
		BCF	INDF0,1
Next61:
		DECFSZ	BitCounter,f
		GOTO	CycleBit6
		GOTO	Finish6
Next60:
		MOVLW	_Time2
		MOVWF	TimeCounter
		BSF	INDF0,1
Next62:
		BTFSS	Port_B,_GetB
		GOTO	Next62			; wait till the end of current pulse
		GOTO	Next61
Finish6:
; Process bit 1
		MOVLW	_Time1
		MOVWF	TimeCounter
CycleBit7:
		BTFSS	Port_B,_GetB		; 0.4mks
		GOTO	Next70			;
; dec time counter
		DECFSZ	TimeCounter,f		; 0.4mks
		GOTO	CycleBit7		;
; Timeout for current bit expired
; Current bit is zero
		MOVLW	_Time1
		MOVWF	TimeCounter
		BCF	INDF0,0
Next71:
		DECFSZ	BitCounter,f
		GOTO	CycleBit7
		GOTO	Finish7
Next70:
		MOVLW	_Time2
		MOVWF	TimeCounter
		BSF	INDF0,0
Next72:
		BTFSS	Port_B,_GetB
		GOTO	Next72			; wait till the end of current pulse
		GOTO	Next71
Finish7:

		
		RETURN

SetCurrentBitToZero:
		MOVLW	'0'
		MOVWF	INDF0
		INCF	FSR,f
		RETURN
SetCurrentBitToOne:
		MOVLW	'1'
		MOVWF	INDF0
		INCF	FSR,f
		RETURN


		BTFSS	Port_B,_GetB		; 0.4mks
		BSF	DataBuf+0,7	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+0,6	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+0,5	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+0,4	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+0,3	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+0,2	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+0,1	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+0,0	; 00

;1
		BTFSS	Port_B,_GetB		; 0.4mks
		BSF	DataBuf+1,7	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+1,6	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+1,5	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+1,4	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+1,3	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+1,2	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+1,1	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+1,0	; 00
;2
		BTFSS	Port_B,_GetB		; 0.4mks
		BSF	DataBuf+2,7	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+2,6	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+2,5	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+2,4	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+2,3	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+2,2	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+2,1	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+2,0	; 00
;3
		BTFSS	Port_B,_GetB		; 0.4mks
		BSF	DataBuf+3,7	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+3,6	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+3,5	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+3,4	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+3,3	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+3,2	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+3,1	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+3,0	; 00
;4
		BTFSS	Port_B,_GetB		; 0.4mks
		BSF	DataBuf+4,7	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+4,6	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+4,5	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+4,4	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+4,3	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+4,2	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+4,1	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+4,0	; 00
;5
		BTFSS	Port_B,_GetB		; 0.4mks
		BSF	DataBuf+5,7	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+5,6	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+5,5	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+5,4	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+5,3	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+5,2	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+5,1	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+5,0	; 00
;6
		BTFSS	Port_B,_GetB		; 0.4mks
		BSF	DataBuf+6,7	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+6,6	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+6,5	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+6,4	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+6,3	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+6,2	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+6,1	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+6,0	; 00
;7
		BTFSS	Port_B,_GetB		; 0.4mks
		BSF	DataBuf+7,7	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+7,6	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+7,5	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+7,4	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+7,3	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+7,2	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+7,1	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+7,0	; 00
;8
		BTFSS	Port_B,_GetB		; 0.4mks
		BSF	DataBuf+8,7	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+8,6	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+8,5	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+8,4	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+8,3	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+8,2	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+8,1	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+8,0	; 00

;9
		BTFSS	Port_B,_GetB		; 0.4mks
		BSF	DataBuf+9,7	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+9,6	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+9,5	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+9,4	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+9,3	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+9,2	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+9,1	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+9,0	; 00

;10
		BTFSS	Port_B,_GetB		; 0.4mks
		BSF	DataBuf+.10,7	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+.10,6	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+.10,5	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+.10,4	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+.10,3	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+.10,2	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+.10,1	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+.10,0	; 00
;11
		BTFSS	Port_B,_GetB		; 0.4mks
		BSF	DataBuf+.11,7	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+.11,6	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+.11,5	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+.11,4	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+.11,3	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+.11,2	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+.11,1	; 00
		BTFSS	Port_B,_GetB
		BSF	DataBuf+.11,0	; 00

		RETURN

;--------------------------------------------------------------------
GetA:
		BTFSS	Port_B,_GetA		; 0.4mks
		BSF	DataBuf+0,7	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+0,6	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+0,5	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+0,4	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+0,3	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+0,2	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+0,1	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+0,0	; 00

;1
		BTFSS	Port_B,_GetA		; 0.4mks
		BSF	DataBuf+1,7	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+1,6	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+1,5	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+1,4	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+1,3	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+1,2	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+1,1	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+1,0	; 00
;2
		BTFSS	Port_B,_GetA		; 0.4mks
		BSF	DataBuf+2,7	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+2,6	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+2,5	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+2,4	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+2,3	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+2,2	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+2,1	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+2,0	; 00
;3
		BTFSS	Port_B,_GetA		; 0.4mks
		BSF	DataBuf+3,7	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+3,6	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+3,5	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+3,4	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+3,3	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+3,2	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+3,1	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+3,0	; 00
;4
		BTFSS	Port_B,_GetA		; 0.4mks
		BSF	DataBuf+4,7	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+4,6	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+4,5	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+4,4	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+4,3	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+4,2	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+4,1	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+4,0	; 00
;5
		BTFSS	Port_B,_GetA		; 0.4mks
		BSF	DataBuf+5,7	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+5,6	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+5,5	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+5,4	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+5,3	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+5,2	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+5,1	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+5,0	; 00
;6
		BTFSS	Port_B,_GetA		; 0.4mks
		BSF	DataBuf+6,7	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+6,6	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+6,5	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+6,4	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+6,3	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+6,2	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+6,1	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+6,0	; 00
;7
		BTFSS	Port_B,_GetA		; 0.4mks
		BSF	DataBuf+7,7	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+7,6	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+7,5	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+7,4	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+7,3	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+7,2	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+7,1	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+7,0	; 00
;8
		BTFSS	Port_B,_GetA		; 0.4mks
		BSF	DataBuf+8,7	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+8,6	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+8,5	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+8,4	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+8,3	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+8,2	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+8,1	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+8,0	; 00

;9
		BTFSS	Port_B,_GetA		; 0.4mks
		BSF	DataBuf+9,7	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+9,6	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+9,5	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+9,4	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+9,3	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+9,2	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+9,1	; 00
		BTFSS	Port_B,_GetA
		BSF	DataBuf+9,0	; 00

		RETURN

;--------------------------------------------------------------------
Test:
		CALL	RedLEDon
		MOVLW	'A'
		CALL	RS232_PutChar1
		MOVLW	'B'
		CALL	RS232_PutChar1
		MOVLW	'0'
		CALL	RS232_PutChar1
		MOVLW	'1'
		CALL	RS232_PutChar1
		MOVLW	'2'
		CALL	RS232_PutChar1
		MOVLW	'3'
		CALL	RS232_PutChar1
		MOVLW	'4'
		CALL	RS232_PutChar1
		MOVLW	'5'
		CALL	RS232_PutChar1
		MOVLW	'6'
		CALL	RS232_PutChar1
		MOVLW	'7'
		CALL	RS232_PutChar1
		MOVLW	'8'
		CALL	RS232_PutChar1
		MOVLW	'9'
		CALL	RS232_PutChar1
		MOVLW	'C'
		CALL	RS232_PutChar1
		MOVLW	'D'
		CALL	RS232_PutChar1
		MOVLW	'E'
		CALL	RS232_PutChar1
		MOVLW	'F'
		CALL	RS232_PutChar1
		CALL	RedLEDoff
		GOTO	Test

;--------------------------------------------------------------------
RedLEDon:
		BSF	Port_A,_RedLED
		RETURN

;--------------------------------------------------------------------
RedLEDoff:
		BCF	Port_A,_RedLED
		RETURN

;--------------------------------------------------------------------
GreenLEDon:
		BSF	Port_A,_GreenLED
		RETURN

;--------------------------------------------------------------------
GreenLEDoff:
		BCF	Port_A,_GreenLED
		RETURN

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
Delay3_2mks:
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
; currently 2.0 mks total

		NOP	; 0.4 mks (F=10MHz)
; currently 2.4 mks total

		RETURN	; 2.4+0.8=3.2 mks
;--------------------------------------------------------------------
Delay2_4mks:
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
; currently 1.6 mks total

		RETURN	; 1.6+0.8=2.4 mks

;--------------------------------------------------------------------
Delay25_6mks:		; 25.6=32-6.4
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
; currently 2.0 mks total
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
; currently 4.0 mks total
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
; currently 6.0 mks total
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
; currently 8.0 mks total
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
; currently 10.0 mks total
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
; currently 12.0 mks total
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
; currently 14.0 mks total
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
; currently 16.0 mks total
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
; currently 18.0 mks total
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
; currently 20.0 mks total
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
; currently 22.0 mks total
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
; currently 24.0 mks total
		NOP	; 0.4 mks (F=10MHz)
		NOP	; 0.4 mks (F=10MHz)
; currently 24.8 mks total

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

