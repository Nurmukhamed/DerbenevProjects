; Date: 2005-0408
;--------- Project 'L\TS_x8 - 8-channel temperature sensor' ---------
;--------------------------------------------------------------------
; Status: partially functional

#define CLOCK	D'7372800'
#define	PIC16F628A	1
#define DEBUG	0


			TITLE	"PROJECT"
			LIST P=16F648A
#include <p16f648a.inc>        ; processor specific variable definitions
	__CONFIG _CP_ON & _WDT_ON & _BODEN_ON & _PWRTE_ON & _HS_OSC & _MCLRE_OFF & _LVP_OFF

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
		  	CALL	InitSerialHW
		CALL	ActLEDon
		CALL	Delay1s
		CALL	ActLEDoff
#if 0
	MOVLW	0x02
	MOVWF	DSMAG
			MOVLW	HIGH	DS1820_TablePlus
			MOVWF	DataSetAddrH
			MOVLW	LOW	DS1820_TablePlus
			MOVWF	DataSetAddrL
; *2 (element size)
			MOVF	DSMAG,w
			ADDWF	DataSetAddrL,f
			BTFSC	STATUS,C
			INCF	DataSetAddrH,f

			MOVF	DSMAG,w
			ADDWF	DataSetAddrL,f
			BTFSC	STATUS,C
			INCF	DataSetAddrH,f
	CALL	GetDataByte
	GOTO	$

; DEBUG
Loop:
	MOVLW	0x00
	MOVWF	DSSIGN
	MOVLW	0x2D
	MOVWF	DSMAG
			MOVLW	EnvTemperatureText
			MOVWF	FSR
	CALL	ConvertTemperatureToText

	CLRWDT
	CALL	MeasureTemperatureT0	
		GOTO	Loop
#endif

;--------------------------------------------------------------------
MainLoop:
			CLRWDT
TerminalActivityDetected00:
; Display prompt
			CALL	T_DisplayCRLF
			MOVLW	'>'
			CALL	T_SendChar
			MOVLW	' '
			CALL	T_SendChar
; enter user text to buffer
			MOVLW	TerminalTextBuffer
			MOVWF	FSR
TerminalActivityDetected01:
			CALL	T_GetChar
;			CALL	GetByteFromTerm
;			BTFSS	STATUS,Z
;			GOTO	TerminalActivityDetected00	; Error
; received OK
			MOVWF	TempChar
			SUBLW	ESC
			BTFSC	STATUS,Z
			GOTO	TerminalActivityDetected00 ; TerminalActivityDetectedFinESC
			MOVF	TempChar,w
			SUBLW	CR
			BTFSC	STATUS,Z
			GOTO	TerminalActivityDetectedFinCR
			MOVF	TempChar,w
			SUBLW	BS
			BTFSC	STATUS,Z
			GOTO	TerminalActivityDetectedBS
			MOVF	TempChar,w
			CALL	VerifyChar
			BTFSS	STATUS,Z
			GOTO	TerminalActivityDetected01

		CALL	ActLEDon
			MOVF	TempChar,w
			CALL	T_SendChar
		CALL	ActLEDoff
; place current char to buffer
			MOVF	TempChar,w
			MOVWF	INDF
			INCF	FSR,f
; verify range
		MOVLW	TerminalTextBuffer+_TerminalTextBufferLength
		SUBWF	FSR,w
		BTFSS	STATUS,C
		GOTO	TerminalActivityDetected02a
; buffer overflow (>=max)
		DECF	FSR,f
		MOVF	INDF,w
		CLRF	INDF
		INCF	FSR,f

		MOVLW	0x08
		CALL	T_SendChar
		MOVLW	' '
		CALL	T_SendChar
		MOVLW	0x08
		CALL	T_SendChar
TerminalActivityDetected02a:
		
			GOTO	TerminalActivityDetected01
TerminalActivityDetectedBS:
; verify range
		MOVLW	TerminalTextBuffer+0x00
		SUBWF	FSR,w
		BTFSC	STATUS,Z
		GOTO	TerminalActivityDetectedBS2		; first position - do nothing
TerminalActivityDetectedBS1:
		MOVF	INDF,w
		DECF	FSR,f

		MOVLW	0x08
		CALL	T_SendChar
		MOVLW	' '
		CALL	T_SendChar
		MOVLW	0x08
		CALL	T_SendChar
TerminalActivityDetectedBS2:
			GOTO	TerminalActivityDetected01
			
TerminalActivityDetectedFinCR:
			CLRF	INDF
			INCF	FSR,f
; display string number
;$$$$$$
		CALL	T_DisplayCRLF

			MOVLW	TerminalTextBuffer
			MOVWF	FSR
			CALL	ParseCommand
#if 0
		MOVLW	'U'
 		CALL	HW_SerialSendByteW
Loop01:
	CLRWDT
		CALL	CheckTX_Status
		BTFSS	STATUS,Z
		GOTO	Loop01

LoopRX:	CALL	CheckRX_Status
	 	MOVWF	temp
		SUBLW	0xFF
		BTFSC	STATUS,Z
		GOTO	LoopRX		; data not ready
		CALL	ReceiveByte
#endif

			GOTO	MainLoop
;			GOTO	MainCycle

;--------------------------------------------------------------------
ActLEDon:
			BSF	RAMportA,_ActLED
			GOTO	UpdatePortA
;--------------------------------------------------------------------
ActLEDoff:
			BCF	RAMportA,_ActLED
			GOTO	UpdatePortA
;--------------------------------------------------------------------
UpdatePortA:
			MOVF	RAMportA,w
			MOVWF	PORTA
			RETURN

;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
#include	"ser16hw.asm"

;--------------------------------------------------------------------
#include	"delays.asm"

;--------------------------------------------------------------------
T_DisplayCRLF:
			MOVLW	CR
			CALL	T_SendChar
			MOVLW	LF
			GOTO	T_SendChar

;--------------------------------------------------------------------
; out: zero flag is set if char is valid
; mod: temp
VerifyChar:
			MOVWF	temp
			MOVLW	' '
			SUBWF	temp,w
			BTFSS	STATUS,C
			GOTO	VerifyCharErr
			MOVLW	0x7F
			SUBWF	temp,w
			BTFSC	STATUS,C
			GOTO	VerifyCharErr
VerifyCharOk:
			MOVF	temp,w
			BSF	STATUS,Z
			RETURN
VerifyCharErr:
			MOVF	temp,w
			BCF	STATUS,Z
			RETURN

;--------------------------------------------------------------------
; in: FSR-command buffer (zero-terminated)
ParseCommand:
; verify "AT" prefix
			MOVF	INDF,w
			CALL	ToUpper
			SUBLW	'A'
			BTFSS	STATUS,Z
			GOTO	ParseCommandError

			INCF	FSR,f
			MOVF	INDF,w
			CALL	ToUpper
			SUBLW	'T'
			BTFSS	STATUS,Z
			GOTO	ParseCommandError

			INCF	FSR,f
			MOVF	INDF,w
			CALL	ToUpper
			SUBLW	'R'
			BTFSS	STATUS,Z
			GOTO	ParseCommandError

			INCF	FSR,f
			MOVF	INDF,w
			CALL	ToUpper
			SUBLW	'T'
			BTFSC	STATUS,Z
			GOTO	ParseCommandATRT

			GOTO	ParseCommandError
ParseCommandError:
; unrecognized command
			MOVLW	'?'
			CALL	T_SendChar
			CALL	T_DisplayCRLF
#if 0
			MOVLW	HIGH	UnrecognizedCommandMessage
			MOVWF	TBLPTRH
			MOVLW	LOW	UnrecognizedCommandMessage
			MOVWF	TBLPTRL
			CALL	T_DisplayMessage
#endif
ParseCommandRet:
			RETURN

;--------------------------------------------------------------------
ParseCommandATRT:
			INCF	FSR,f
			MOVF	INDF,w
			CALL	ToUpper
			SUBLW	'A'
			BTFSC	STATUS,Z
			GOTO	ParseCommandATRTA

			MOVF	INDF,w
			CALL	ToUpper
			SUBLW	'L'
			BTFSC	STATUS,Z
			GOTO	ParseCommandATRTL
;$$$
			RETURN
;--------------------------------------------------------------------
ParseCommandATRTA:
DisplayAllSensors:
;0
			CALL	CheckDS1820_0
			BCF	SensorPresenseFlag,0
			BTFSC	STATUS,Z
			BSF	SensorPresenseFlag,0
;1
			CALL	CheckDS1820_1
			BCF	SensorPresenseFlag,1
			BTFSC	STATUS,Z
			BSF	SensorPresenseFlag,1
;2
			CALL	CheckDS1820_2
			BCF	SensorPresenseFlag,2
			BTFSC	STATUS,Z
			BSF	SensorPresenseFlag,2
;3
			CALL	CheckDS1820_3
			BCF	SensorPresenseFlag,3
			BTFSC	STATUS,Z
			BSF	SensorPresenseFlag,3
;4
			CALL	CheckDS1820_4
			BCF	SensorPresenseFlag,4
			BTFSC	STATUS,Z
			BSF	SensorPresenseFlag,4
;5
			CALL	CheckDS1820_5
			BCF	SensorPresenseFlag,5
			BTFSC	STATUS,Z
			BSF	SensorPresenseFlag,5
;6
			CALL	CheckDS1820_6
			BCF	SensorPresenseFlag,6
			BTFSC	STATUS,Z
			BSF	SensorPresenseFlag,6
;7
			CALL	CheckDS1820_7
			BCF	SensorPresenseFlag,7
			BTFSC	STATUS,Z
			BSF	SensorPresenseFlag,7

			CALL	ReadDS1820_0_FirstCmd
			CALL	ReadDS1820_1_FirstCmd
			CALL	ReadDS1820_2_FirstCmd
			CALL	ReadDS1820_3_FirstCmd
			CALL	ReadDS1820_4_FirstCmd
			CALL	ReadDS1820_5_FirstCmd
			CALL	ReadDS1820_6_FirstCmd
			CALL	ReadDS1820_7_FirstCmd
; Delay 
			CALL	Delay1000ms

;0
			BTFSC	SensorPresenseFlag,0
			CALL	MeasureTemperatureT0
			BTFSS	SensorPresenseFlag,0
			CALL	DisplayNA
#if 1
			MOVLW	','
			CALL	T_SendChar
;1
			BTFSC	SensorPresenseFlag,1
			CALL	MeasureTemperatureT1
			BTFSS	SensorPresenseFlag,1
			CALL	DisplayNA
#endif
#if 1
			MOVLW	','
			CALL	T_SendChar
;2
			BTFSC	SensorPresenseFlag,2
			CALL	MeasureTemperatureT2
			BTFSS	SensorPresenseFlag,2
			CALL	DisplayNA
#endif
#if 1
			MOVLW	','
			CALL	T_SendChar
;3
			BTFSC	SensorPresenseFlag,3
			CALL	MeasureTemperatureT3
			BTFSS	SensorPresenseFlag,3
			CALL	DisplayNA
#endif
#if 1
			MOVLW	','
			CALL	T_SendChar
;4
			BTFSC	SensorPresenseFlag,4
			CALL	MeasureTemperatureT4
			BTFSS	SensorPresenseFlag,4
			CALL	DisplayNA
#endif
#if 1
			MOVLW	','
			CALL	T_SendChar
;5
			BTFSC	SensorPresenseFlag,5
			CALL	MeasureTemperatureT5
			BTFSS	SensorPresenseFlag,5
			CALL	DisplayNA
#endif
#if 1
			MOVLW	','
			CALL	T_SendChar
;6
			BTFSC	SensorPresenseFlag,6
			CALL	MeasureTemperatureT6
			BTFSS	SensorPresenseFlag,6
			CALL	DisplayNA
#endif
#if 1
			MOVLW	','
			CALL	T_SendChar
;7
			BTFSC	SensorPresenseFlag,7
			CALL	MeasureTemperatureT7
			BTFSS	SensorPresenseFlag,7
			CALL	DisplayNA
#endif

			CALL	T_DisplayCRLF
			RETURN

;--------------------------------------------------------------------
DisplayNA:
			RETURN
;--------------------------------------------------------------------
ParseCommandATRTL:
			CALL	DisplayAllSensors

		CALL	CheckRX_Status
	 	MOVWF	temp
		SUBLW	0xFF
		BTFSC	STATUS,Z
		GOTO	ParseCommandATRTL	; data not ready

			RETURN
;--------------------------------------------------------------------
MeasureTemperatureT0:
			CALL	ReadDS1820_0
			BTFSS	STATUS,Z
			GOTO	MeasureTemperatureT0_Error
; Results 
#if 0
			MOVLW	'T'
			CALL	T_SendChar
			MOVLW	'0'
			CALL	T_SendChar
			MOVLW	':'
			CALL	T_SendChar
			MOVF	DSSIGN,w
			CALL	T_DisplayHexValue
			MOVF	DSMAG,W
			CALL	T_DisplayHexValue
			CALL	T_DisplayCRLF
#endif
#if 1
; check sign
			MOVF	DSSIGN,f
			BCF	STATUS,C
			BTFSS	STATUS,Z
			BSF	STATUS,C
			RRF	DSMAG,w

; Display temperature on terminal and place to [FSR]
			MOVLW	EnvTemperatureText
			MOVWF	FSR
			CALL	ConvertTemperatureToText
			MOVLW	EnvTemperatureText
			MOVWF	FSR
			CALL	T_DisplayMessageFSR

#endif
			GOTO	MeasureTemperatureT0_Ret
MeasureTemperatureT0_Error:
			MOVLW	'N'
			CALL	T_SendChar
			MOVLW	'A'
			CALL	T_SendChar
;			CALL	T_DisplayCRLF
			GOTO	MeasureTemperatureT0_Ret
MeasureTemperatureT0_Ret:
			RETURN

;--------------------------------------------------------------------
; Check Sensor presense
CheckDS1820_0:
; initialize ports (High-Z)
		BSF	DSPORT0_RAM,DSBIT0
		MOVF	DSPORT0_RAM,w
		MOVWF	DSPORT0_OUT
			BSF	STATUS,RP0
			BSF	DSTRIS0,DSBIT0
			BCF	STATUS,RP0
			CALL	Delay720us
; Generate "START"
			BSF	STATUS,RP0
			BCF	DSTRIS0,DSBIT0
			BCF	STATUS,RP0
		BCF	DSPORT0_RAM,DSBIT0
		MOVF	DSPORT0_RAM,w
		MOVWF	DSPORT0_OUT
			CALL	Delay720us
; Deactivate RESET
			BSF	STATUS,RP0
			BSF	DSTRIS0,DSBIT0
			BCF	STATUS,RP0
		BSF	DSPORT0_RAM,DSBIT0
		MOVF	DSPORT0_RAM,w
		MOVWF	DSPORT0_OUT
; Wait
			CALL	Delay60us
; Check PRESENSE Pulse (Should be LOW if Present)
			BTFSC	DSPORT0_IN,DSBIT0
			GOTO	ReadDS1820_0_NA

			CALL	Delay720us
; Check presense (Should be HIGH if Present)
			BTFSS	DSPORT0_IN,DSBIT0
			GOTO	ReadDS1820_0_NA
; DS1820 PRESENSE verified OK
; 
			BSF	STATUS,Z
			RETLW	0x00
;--------------------------------------------------------------------
ReadDS1820_0_FirstCmd:
			CALL	DisableInterrupts
			CALL	Delay1000us
; init parameters
				MOVLW	0xCC			; Skip PROM command
			CALL	SendCmdToDS1820_0

			CALL	Delay1000ms
				MOVLW	0x44			; StartConvertion
			CALL	SendCmdToDS1820_0
			RETURN
;--------------------------------------------------------------------
; out: zero flag is set if OK (Results: DSSIGN, DSMAG)
ReadDS1820_0:
;			CALL	Delay1000ms

			CALL	ReadDataFromDS1820_0
			SUBLW	0xFF
			BTFSS	STATUS,Z
			GOTO	ReadDS1820_0_NR
; Device is READY

; Generate "START"
			BSF	STATUS,RP0
			BCF	DSTRIS0,DSBIT0
			BCF	STATUS,RP0
		BCF	DSPORT0_RAM,DSBIT0
		MOVF	DSPORT0_RAM,w
		MOVWF	DSPORT0_OUT
			CALL	Delay720us
; Deactivate RESET
			BSF	STATUS,RP0
			BSF	DSTRIS0,DSBIT0
			BCF	STATUS,RP0
		BSF	DSPORT0_RAM,DSBIT0
		MOVF	DSPORT0_RAM,w
		MOVWF	DSPORT0_OUT
; Wait
#if 0
			CALL	Delay60us
; Check PRESENSE Pulse (Should be LOW if Present)
			BTFSC	DSPORT0_IN,DSBIT0
			GOTO	ReadDS1820_0_NA
#endif
			CALL	Delay720us
#if 0
; Check presense (Should be HIGH if Present)
			BTFSS	DSPORT0_IN,DSBIT0
			GOTO	ReadDS1820_0_NA
; DS1820 PRESENSE verified OK
#endif
				MOVLW	0xCC			; Skip PROM command
			CALL	SendCmdToDS1820_0

				MOVLW	0xBE			; Read SCRATCHPAD
			CALL	SendCmdToDS1820_0

			CALL	ReadDataFromDS1820_0
			MOVWF	DSMAG

			CALL	ReadDataFromDS1820_0
			MOVWF	DSSIGN

; Set HIGH-Z
			BSF	STATUS,RP0
			BSF	DSTRIS0,DSBIT0
			BCF	STATUS,RP0

			GOTO	ReadDS1820_0_OK
; Sensor not present
ReadDS1820_0_NA:
			BCF	STATUS,Z
			RETLW	0xFF
ReadDS1820_0_NR:
			MOVF	DS1820_ReadData,w
			CALL	T_DisplayHexValue
			MOVLW	' '
			CALL	T_SendChar
			MOVLW	'N'
			CALL	T_SendChar
			MOVLW	'R'
			CALL	T_SendChar
;			CALL	T_DisplayCRLF
			BCF	STATUS,Z
			RETLW	0xFE
ReadDS1820_0_OK:
			BSF	STATUS,Z
			RETLW	0x00
;--------------------------------------------------------------------
; out: DS1820_ReadData
ReadDataFromDS1820_0:
			MOVLW	0x00
			MOVWF	DS1820_ReadData
				MOVLW	0x08
				MOVWF	DS1820_BitCounter
ReadDataFromDS1820_0a:
; Set LOW level
		BCF	DSPORT0_RAM,DSBIT0
		MOVF	DSPORT0_RAM,w
		MOVWF	DSPORT0_OUT
			BSF	STATUS,RP0
			BCF	DSTRIS0,DSBIT0
			BCF	STATUS,RP0
; delay 1us min
			GOTO	$+1
			GOTO	$+1
; set HighZ
			BSF	STATUS,RP0
			BSF	DSTRIS0,DSBIT0
			BCF	STATUS,RP0

			CALL	DelayN16
; Read Data bit
				BCF	STATUS,C
				BTFSC	DSPORT0_IN,DSBIT0
				BSF	STATUS,C

				RRF	DS1820_ReadData,f
; wait between bits
			CALL	Delay1000us

; check if all bits processed
				DECFSZ	DS1820_BitCounter,f
				GOTO	ReadDataFromDS1820_0a
; Place result to WREG
			MOVF	DS1820_ReadData,w
			RETURN
;--------------------------------------------------------------------
; in: W: DS1820_Command
SendCmdToDS1820_0:
			MOVWF	DS1820_Command
				MOVLW	0x08
				MOVWF	DS1820_BitCounter
SendCmdToDS1820_0a:
; Set LOW level
		BCF	DSPORT0_RAM,DSBIT0
		MOVF	DSPORT0_RAM,w
		MOVWF	DSPORT0_OUT
			BSF	STATUS,RP0
			BCF	DSTRIS0,DSBIT0
			BCF	STATUS,RP0
; Delay 1us min (7us here)
			CALL	DelayN13
; check if data=1 then set HIGH-Z
				BCF	STATUS,C
				RRF	DS1820_Command,f
				MOVF	DS1820_Command,w
				BTFSS	STATUS,C
				GOTO	SendCmdToDS1820_0b
			BSF	STATUS,RP0
				BSF	DSTRIS0,DSBIT0
			BCF	STATUS,RP0
SendCmdToDS1820_0b:
; Delay 60us min (111 cmd @ 7.3728MHz)
				CALL	Delay60us
; set data HIGH-Z anyway
			BSF	STATUS,RP0
				BSF	DSTRIS0,DSBIT0
			BCF	STATUS,RP0
; wait between bits
			CALL	Delay1000us
; check if all bits processed
				DECF	DS1820_BitCounter,f
				MOVF	DS1820_BitCounter,w
				BTFSS	STATUS,Z
				GOTO	SendCmdToDS1820_0a
;
			RETURN

;--------------------------------------------------------------------
MeasureTemperatureT1:
			CALL	ReadDS1820_1
			BTFSS	STATUS,Z
			GOTO	MeasureTemperatureT1_Error
; Results 
#if 0
			MOVLW	'T'
			CALL	T_SendChar
			MOVLW	'1'
			CALL	T_SendChar
			MOVLW	':'
			CALL	T_SendChar
			MOVF	DSSIGN,w
			CALL	T_DisplayHexValue
			MOVF	DSMAG,W
			CALL	T_DisplayHexValue
			CALL	T_DisplayCRLF
#endif
#if 1
; check sign
			MOVF	DSSIGN,f
			BCF	STATUS,C
			BTFSS	STATUS,Z
			BSF	STATUS,C
			RRF	DSMAG,w

; Display temperature on terminal and place to [FSR]
			MOVLW	EnvTemperatureText
			MOVWF	FSR
			CALL	ConvertTemperatureToText
			MOVLW	EnvTemperatureText
			MOVWF	FSR
			CALL	T_DisplayMessageFSR

#endif
			GOTO	MeasureTemperatureT1_Ret
MeasureTemperatureT1_Error:
			MOVLW	'N'
			CALL	T_SendChar
			MOVLW	'A'
			CALL	T_SendChar
;			CALL	T_DisplayCRLF
			GOTO	MeasureTemperatureT1_Ret
MeasureTemperatureT1_Ret:
			RETURN

;--------------------------------------------------------------------
; Check Sensor presense
CheckDS1820_1:
; initialize ports (High-Z)
		BSF	DSPORT1_RAM,DSBIT1
		MOVF	DSPORT1_RAM,w
		MOVWF	DSPORT1_OUT
			BSF	STATUS,RP0
			BSF	DSTRIS1,DSBIT1
			BCF	STATUS,RP0
			CALL	Delay720us
; Generate "START"
			BSF	STATUS,RP0
			BCF	DSTRIS1,DSBIT1
			BCF	STATUS,RP0
		BCF	DSPORT1_RAM,DSBIT1
		MOVF	DSPORT1_RAM,w
		MOVWF	DSPORT1_OUT
			CALL	Delay720us
; Deactivate RESET
			BSF	STATUS,RP0
			BSF	DSTRIS1,DSBIT1
			BCF	STATUS,RP0
		BSF	DSPORT1_RAM,DSBIT1
		MOVF	DSPORT1_RAM,w
		MOVWF	DSPORT1_OUT
; Wait
			CALL	Delay60us
; Check PRESENSE Pulse (Should be LOW if Present)
			BTFSC	DSPORT1_IN,DSBIT1
			GOTO	ReadDS1820_1_NA

			CALL	Delay720us
; Check presense (Should be HIGH if Present)
			BTFSS	DSPORT1_IN,DSBIT1
			GOTO	ReadDS1820_1_NA
; DS1820 PRESENSE verified OK
; 
			BSF	STATUS,Z
			RETLW	0x00
;--------------------------------------------------------------------
ReadDS1820_1_FirstCmd:
			CALL	DisableInterrupts
			CALL	Delay1000us
; init parameters
				MOVLW	0xCC			; Skip PROM command
			CALL	SendCmdToDS1820_1

			CALL	Delay1000ms
				MOVLW	0x44			; StartConvertion
			CALL	SendCmdToDS1820_1
			RETURN
;--------------------------------------------------------------------
; out: zero flag is set if OK (Results: DSSIGN, DSMAG)
ReadDS1820_1:
;			CALL	Delay1000ms

			CALL	ReadDataFromDS1820_1
			SUBLW	0xFF
			BTFSS	STATUS,Z
			GOTO	ReadDS1820_1_NR
; Device is READY

; Generate "START"
			BSF	STATUS,RP0
			BCF	DSTRIS1,DSBIT1
			BCF	STATUS,RP0
		BCF	DSPORT1_RAM,DSBIT1
		MOVF	DSPORT1_RAM,w
		MOVWF	DSPORT1_OUT
			CALL	Delay720us
; Deactivate RESET
			BSF	STATUS,RP0
			BSF	DSTRIS1,DSBIT1
			BCF	STATUS,RP0
		BSF	DSPORT1_RAM,DSBIT1
		MOVF	DSPORT1_RAM,w
		MOVWF	DSPORT1_OUT
; Wait
#if 0
			CALL	Delay60us
; Check PRESENSE Pulse (Should be LOW if Present)
			BTFSC	DSPORT1_IN,DSBIT1
			GOTO	ReadDS1820_1_NA
#endif
			CALL	Delay720us
#if 0
; Check presense (Should be HIGH if Present)
			BTFSS	DSPORT1_IN,DSBIT1
			GOTO	ReadDS1820_1_NA
; DS1820 PRESENSE verified OK
#endif
				MOVLW	0xCC			; Skip PROM command
			CALL	SendCmdToDS1820_1

				MOVLW	0xBE			; Read SCRATCHPAD
			CALL	SendCmdToDS1820_1

			CALL	ReadDataFromDS1820_1
			MOVWF	DSMAG

			CALL	ReadDataFromDS1820_1
			MOVWF	DSSIGN

; Set HIGH-Z
			BSF	STATUS,RP0
			BSF	DSTRIS1,DSBIT1
			BCF	STATUS,RP0

			GOTO	ReadDS1820_1_OK
; Sensor not present
ReadDS1820_1_NA:
			BCF	STATUS,Z
			RETLW	0xFF
ReadDS1820_1_NR:
			MOVF	DS1820_ReadData,w
			CALL	T_DisplayHexValue
			MOVLW	' '
			CALL	T_SendChar
			MOVLW	'N'
			CALL	T_SendChar
			MOVLW	'R'
			CALL	T_SendChar
;			CALL	T_DisplayCRLF
			BCF	STATUS,Z
			RETLW	0xFE
ReadDS1820_1_OK:
			BSF	STATUS,Z
			RETLW	0x00
;--------------------------------------------------------------------
; out: DS1820_ReadData
ReadDataFromDS1820_1:
			MOVLW	0x00
			MOVWF	DS1820_ReadData
				MOVLW	0x08
				MOVWF	DS1820_BitCounter
ReadDataFromDS1820_1a:
; Set LOW level
		BCF	DSPORT1_RAM,DSBIT1
		MOVF	DSPORT1_RAM,w
		MOVWF	DSPORT1_OUT
			BSF	STATUS,RP0
			BCF	DSTRIS1,DSBIT1
			BCF	STATUS,RP0
; delay 1us min
			GOTO	$+1
			GOTO	$+1
; set HighZ
			BSF	STATUS,RP0
			BSF	DSTRIS1,DSBIT1
			BCF	STATUS,RP0

			CALL	DelayN16
; Read Data bit
				BCF	STATUS,C
				BTFSC	DSPORT1_IN,DSBIT1
				BSF	STATUS,C

				RRF	DS1820_ReadData,f
; wait between bits
			CALL	Delay1000us

; check if all bits processed
				DECFSZ	DS1820_BitCounter,f
				GOTO	ReadDataFromDS1820_1a
; Place result to WREG
			MOVF	DS1820_ReadData,w
			RETURN
;--------------------------------------------------------------------
; in: W: DS1820_Command
SendCmdToDS1820_1:
			MOVWF	DS1820_Command
				MOVLW	0x08
				MOVWF	DS1820_BitCounter
SendCmdToDS1820_1a:
; Set LOW level
		BCF	DSPORT1_RAM,DSBIT1
		MOVF	DSPORT1_RAM,w
		MOVWF	DSPORT1_OUT
			BSF	STATUS,RP0
			BCF	DSTRIS1,DSBIT1
			BCF	STATUS,RP0
; Delay 1us min (7us here)
			CALL	DelayN13
; check if data=1 then set HIGH-Z
				BCF	STATUS,C
				RRF	DS1820_Command,f
				MOVF	DS1820_Command,w
				BTFSS	STATUS,C
				GOTO	SendCmdToDS1820_1b
			BSF	STATUS,RP0
				BSF	DSTRIS1,DSBIT1
			BCF	STATUS,RP0
SendCmdToDS1820_1b:
; Delay 60us min (111 cmd @ 7.3728MHz)
				CALL	Delay60us
; set data HIGH-Z anyway
			BSF	STATUS,RP0
				BSF	DSTRIS1,DSBIT1
			BCF	STATUS,RP0
; wait between bits
			CALL	Delay1000us
; check if all bits processed
				DECF	DS1820_BitCounter,f
				MOVF	DS1820_BitCounter,w
				BTFSS	STATUS,Z
				GOTO	SendCmdToDS1820_1a
;
			RETURN

;--------------------------------------------------------------------
MeasureTemperatureT2:
			CALL	ReadDS1820_2
			BTFSS	STATUS,Z
			GOTO	MeasureTemperatureT2_Error
; Results 
#if 0
			MOVLW	'T'
			CALL	T_SendChar
			MOVLW	'1'
			CALL	T_SendChar
			MOVLW	':'
			CALL	T_SendChar
			MOVF	DSSIGN,w
			CALL	T_DisplayHexValue
			MOVF	DSMAG,W
			CALL	T_DisplayHexValue
			CALL	T_DisplayCRLF
#endif
#if 1
; check sign
			MOVF	DSSIGN,f
			BCF	STATUS,C
			BTFSS	STATUS,Z
			BSF	STATUS,C
			RRF	DSMAG,w

; Display temperature on terminal and place to [FSR]
			MOVLW	EnvTemperatureText
			MOVWF	FSR
			CALL	ConvertTemperatureToText
			MOVLW	EnvTemperatureText
			MOVWF	FSR
			CALL	T_DisplayMessageFSR

#endif
			GOTO	MeasureTemperatureT2_Ret
MeasureTemperatureT2_Error:
			MOVLW	'N'
			CALL	T_SendChar
			MOVLW	'A'
			CALL	T_SendChar
;			CALL	T_DisplayCRLF
			GOTO	MeasureTemperatureT2_Ret
MeasureTemperatureT2_Ret:
			RETURN

;--------------------------------------------------------------------
; Check Sensor presense
CheckDS1820_2:
; initialize ports (High-Z)
		BSF	DSPORT2_RAM,DSBIT2
		MOVF	DSPORT2_RAM,w
		MOVWF	DSPORT2_OUT
			BSF	STATUS,RP0
			BSF	DSTRIS2,DSBIT2
			BCF	STATUS,RP0
			CALL	Delay720us
; Generate "START"
			BSF	STATUS,RP0
			BCF	DSTRIS2,DSBIT2
			BCF	STATUS,RP0
		BCF	DSPORT2_RAM,DSBIT2
		MOVF	DSPORT2_RAM,w
		MOVWF	DSPORT2_OUT
			CALL	Delay720us
; Deactivate RESET
			BSF	STATUS,RP0
			BSF	DSTRIS2,DSBIT2
			BCF	STATUS,RP0
		BSF	DSPORT2_RAM,DSBIT2
		MOVF	DSPORT2_RAM,w
		MOVWF	DSPORT2_OUT
; Wait
			CALL	Delay60us
; Check PRESENSE Pulse (Should be LOW if Present)
			BTFSC	DSPORT2_IN,DSBIT2
			GOTO	ReadDS1820_2_NA

			CALL	Delay720us
; Check presense (Should be HIGH if Present)
			BTFSS	DSPORT2_IN,DSBIT2
			GOTO	ReadDS1820_2_NA
; DS1820 PRESENSE verified OK
; 
			BSF	STATUS,Z
			RETLW	0x00
;--------------------------------------------------------------------
ReadDS1820_2_FirstCmd:
			CALL	DisableInterrupts
			CALL	Delay1000us
; init parameters
				MOVLW	0xCC			; Skip PROM command
			CALL	SendCmdToDS1820_2

			CALL	Delay1000ms
				MOVLW	0x44			; StartConvertion
			CALL	SendCmdToDS1820_2
			RETURN
;--------------------------------------------------------------------
; out: zero flag is set if OK (Results: DSSIGN, DSMAG)
ReadDS1820_2:
;			CALL	Delay1000ms

			CALL	ReadDataFromDS1820_2
			SUBLW	0xFF
			BTFSS	STATUS,Z
			GOTO	ReadDS1820_2_NR
; Device is READY

; Generate "START"
			BSF	STATUS,RP0
			BCF	DSTRIS2,DSBIT2
			BCF	STATUS,RP0
		BCF	DSPORT2_RAM,DSBIT2
		MOVF	DSPORT2_RAM,w
		MOVWF	DSPORT2_OUT
			CALL	Delay720us
; Deactivate RESET
			BSF	STATUS,RP0
			BSF	DSTRIS2,DSBIT2
			BCF	STATUS,RP0
		BSF	DSPORT2_RAM,DSBIT2
		MOVF	DSPORT2_RAM,w
		MOVWF	DSPORT2_OUT
; Wait
#if 0
			CALL	Delay60us
; Check PRESENSE Pulse (Should be LOW if Present)
			BTFSC	DSPORT2_IN,DSBIT2
			GOTO	ReadDS1820_2_NA
#endif
			CALL	Delay720us
#if 0
; Check presense (Should be HIGH if Present)
			BTFSS	DSPORT2_IN,DSBIT2
			GOTO	ReadDS1820_2_NA
; DS1820 PRESENSE verified OK
#endif
				MOVLW	0xCC			; Skip PROM command
			CALL	SendCmdToDS1820_2

				MOVLW	0xBE			; Read SCRATCHPAD
			CALL	SendCmdToDS1820_2

			CALL	ReadDataFromDS1820_2
			MOVWF	DSMAG

			CALL	ReadDataFromDS1820_2
			MOVWF	DSSIGN

; Set HIGH-Z
			BSF	STATUS,RP0
			BSF	DSTRIS2,DSBIT2
			BCF	STATUS,RP0

			GOTO	ReadDS1820_2_OK
; Sensor not present
ReadDS1820_2_NA:
			BCF	STATUS,Z
			RETLW	0xFF
ReadDS1820_2_NR:
			MOVF	DS1820_ReadData,w
			CALL	T_DisplayHexValue
			MOVLW	' '
			CALL	T_SendChar
			MOVLW	'N'
			CALL	T_SendChar
			MOVLW	'R'
			CALL	T_SendChar
;			CALL	T_DisplayCRLF
			BCF	STATUS,Z
			RETLW	0xFE
ReadDS1820_2_OK:
			BSF	STATUS,Z
			RETLW	0x00
;--------------------------------------------------------------------
; out: DS1820_ReadData
ReadDataFromDS1820_2:
			MOVLW	0x00
			MOVWF	DS1820_ReadData
				MOVLW	0x08
				MOVWF	DS1820_BitCounter
ReadDataFromDS1820_2a:
; Set LOW level
		BCF	DSPORT2_RAM,DSBIT2
		MOVF	DSPORT2_RAM,w
		MOVWF	DSPORT2_OUT
			BSF	STATUS,RP0
			BCF	DSTRIS2,DSBIT2
			BCF	STATUS,RP0
; delay 1us min
			GOTO	$+1
			GOTO	$+1
; set HighZ
			BSF	STATUS,RP0
			BSF	DSTRIS2,DSBIT2
			BCF	STATUS,RP0

			CALL	DelayN16
; Read Data bit
				BCF	STATUS,C
				BTFSC	DSPORT2_IN,DSBIT2
				BSF	STATUS,C

				RRF	DS1820_ReadData,f
; wait between bits
			CALL	Delay1000us

; check if all bits processed
				DECFSZ	DS1820_BitCounter,f
				GOTO	ReadDataFromDS1820_2a
; Place result to WREG
			MOVF	DS1820_ReadData,w
			RETURN
;--------------------------------------------------------------------
; in: W: DS1820_Command
SendCmdToDS1820_2:
			MOVWF	DS1820_Command
				MOVLW	0x08
				MOVWF	DS1820_BitCounter
SendCmdToDS1820_2a:
; Set LOW level
		BCF	DSPORT2_RAM,DSBIT2
		MOVF	DSPORT2_RAM,w
		MOVWF	DSPORT2_OUT
			BSF	STATUS,RP0
			BCF	DSTRIS2,DSBIT2
			BCF	STATUS,RP0
; Delay 1us min (7us here)
			CALL	DelayN13
; check if data=1 then set HIGH-Z
				BCF	STATUS,C
				RRF	DS1820_Command,f
				MOVF	DS1820_Command,w
				BTFSS	STATUS,C
				GOTO	SendCmdToDS1820_2b
			BSF	STATUS,RP0
				BSF	DSTRIS2,DSBIT2
			BCF	STATUS,RP0
SendCmdToDS1820_2b:
; Delay 60us min (111 cmd @ 7.3728MHz)
				CALL	Delay60us
; set data HIGH-Z anyway
			BSF	STATUS,RP0
				BSF	DSTRIS2,DSBIT2
			BCF	STATUS,RP0
; wait between bits
			CALL	Delay1000us
; check if all bits processed
				DECF	DS1820_BitCounter,f
				MOVF	DS1820_BitCounter,w
				BTFSS	STATUS,Z
				GOTO	SendCmdToDS1820_2a
;
			RETURN

;--------------------------------------------------------------------
MeasureTemperatureT3:
			CALL	ReadDS1820_3
			BTFSS	STATUS,Z
			GOTO	MeasureTemperatureT3_Error
; Results 
#if 0
			MOVLW	'T'
			CALL	T_SendChar
			MOVLW	'3'
			CALL	T_SendChar
			MOVLW	':'
			CALL	T_SendChar
			MOVF	DSSIGN,w
			CALL	T_DisplayHexValue
			MOVF	DSMAG,W
			CALL	T_DisplayHexValue
			CALL	T_DisplayCRLF
#endif
#if 1
; check sign
			MOVF	DSSIGN,f
			BCF	STATUS,C
			BTFSS	STATUS,Z
			BSF	STATUS,C
			RRF	DSMAG,w

; Display temperature on terminal and place to [FSR]
			MOVLW	EnvTemperatureText
			MOVWF	FSR
			CALL	ConvertTemperatureToText
			MOVLW	EnvTemperatureText
			MOVWF	FSR
			CALL	T_DisplayMessageFSR

#endif
			GOTO	MeasureTemperatureT3_Ret
MeasureTemperatureT3_Error:
			MOVLW	'N'
			CALL	T_SendChar
			MOVLW	'A'
			CALL	T_SendChar
;			CALL	T_DisplayCRLF
			GOTO	MeasureTemperatureT3_Ret
MeasureTemperatureT3_Ret:
			RETURN

;--------------------------------------------------------------------
; Check Sensor presense
CheckDS1820_3:
; initialize ports (High-Z)
		BSF	DSPORT3_RAM,DSBIT3
		MOVF	DSPORT3_RAM,w
		MOVWF	DSPORT3_OUT
			BSF	STATUS,RP0
			BSF	DSTRIS3,DSBIT3
			BCF	STATUS,RP0
			CALL	Delay720us
; Generate "START"
			BSF	STATUS,RP0
			BCF	DSTRIS3,DSBIT3
			BCF	STATUS,RP0
		BCF	DSPORT3_RAM,DSBIT3
		MOVF	DSPORT3_RAM,w
		MOVWF	DSPORT3_OUT
			CALL	Delay720us
; Deactivate RESET
			BSF	STATUS,RP0
			BSF	DSTRIS3,DSBIT3
			BCF	STATUS,RP0
		BSF	DSPORT3_RAM,DSBIT3
		MOVF	DSPORT3_RAM,w
		MOVWF	DSPORT3_OUT
; Wait
			CALL	Delay60us
; Check PRESENSE Pulse (Should be LOW if Present)
			BTFSC	DSPORT3_IN,DSBIT3
			GOTO	ReadDS1820_3_NA

			CALL	Delay720us
; Check presense (Should be HIGH if Present)
			BTFSS	DSPORT3_IN,DSBIT3
			GOTO	ReadDS1820_3_NA
; DS1820 PRESENSE verified OK
; 
			BSF	STATUS,Z
			RETLW	0x00
;--------------------------------------------------------------------
ReadDS1820_3_FirstCmd:
			CALL	DisableInterrupts
			CALL	Delay1000us
; init parameters
				MOVLW	0xCC			; Skip PROM command
			CALL	SendCmdToDS1820_3

			CALL	Delay1000ms
				MOVLW	0x44			; StartConvertion
			CALL	SendCmdToDS1820_3
			RETURN
;--------------------------------------------------------------------
; out: zero flag is set if OK (Results: DSSIGN, DSMAG)
ReadDS1820_3:
;			CALL	Delay1000ms

			CALL	ReadDataFromDS1820_3
			SUBLW	0xFF
			BTFSS	STATUS,Z
			GOTO	ReadDS1820_3_NR
; Device is READY

; Generate "START"
			BSF	STATUS,RP0
			BCF	DSTRIS3,DSBIT3
			BCF	STATUS,RP0
		BCF	DSPORT3_RAM,DSBIT3
		MOVF	DSPORT3_RAM,w
		MOVWF	DSPORT3_OUT
			CALL	Delay720us
; Deactivate RESET
			BSF	STATUS,RP0
			BSF	DSTRIS3,DSBIT3
			BCF	STATUS,RP0
		BSF	DSPORT3_RAM,DSBIT3
		MOVF	DSPORT3_RAM,w
		MOVWF	DSPORT3_OUT
; Wait
#if 0
			CALL	Delay60us
; Check PRESENSE Pulse (Should be LOW if Present)
			BTFSC	DSPORT3_IN,DSBIT3
			GOTO	ReadDS1820_3_NA
#endif
			CALL	Delay720us
#if 0
; Check presense (Should be HIGH if Present)
			BTFSS	DSPORT3_IN,DSBIT3
			GOTO	ReadDS1820_3_NA
; DS1820 PRESENSE verified OK
#endif
				MOVLW	0xCC			; Skip PROM command
			CALL	SendCmdToDS1820_3

				MOVLW	0xBE			; Read SCRATCHPAD
			CALL	SendCmdToDS1820_3

			CALL	ReadDataFromDS1820_3
			MOVWF	DSMAG

			CALL	ReadDataFromDS1820_3
			MOVWF	DSSIGN

; Set HIGH-Z
			BSF	STATUS,RP0
			BSF	DSTRIS3,DSBIT3
			BCF	STATUS,RP0

			GOTO	ReadDS1820_3_OK
; Sensor not present
ReadDS1820_3_NA:
			BCF	STATUS,Z
			RETLW	0xFF
ReadDS1820_3_NR:
			MOVF	DS1820_ReadData,w
			CALL	T_DisplayHexValue
			MOVLW	' '
			CALL	T_SendChar
			MOVLW	'N'
			CALL	T_SendChar
			MOVLW	'R'
			CALL	T_SendChar
;			CALL	T_DisplayCRLF
			BCF	STATUS,Z
			RETLW	0xFE
ReadDS1820_3_OK:
			BSF	STATUS,Z
			RETLW	0x00
;--------------------------------------------------------------------
; out: DS1820_ReadData
ReadDataFromDS1820_3:
			MOVLW	0x00
			MOVWF	DS1820_ReadData
				MOVLW	0x08
				MOVWF	DS1820_BitCounter
ReadDataFromDS1820_3a:
; Set LOW level
		BCF	DSPORT3_RAM,DSBIT3
		MOVF	DSPORT3_RAM,w
		MOVWF	DSPORT3_OUT
			BSF	STATUS,RP0
			BCF	DSTRIS3,DSBIT3
			BCF	STATUS,RP0
; delay 1us min
			GOTO	$+1
			GOTO	$+1
; set HighZ
			BSF	STATUS,RP0
			BSF	DSTRIS3,DSBIT3
			BCF	STATUS,RP0

			CALL	DelayN16
; Read Data bit
				BCF	STATUS,C
				BTFSC	DSPORT3_IN,DSBIT3
				BSF	STATUS,C

				RRF	DS1820_ReadData,f
; wait between bits
			CALL	Delay1000us

; check if all bits processed
				DECFSZ	DS1820_BitCounter,f
				GOTO	ReadDataFromDS1820_3a
; Place result to WREG
			MOVF	DS1820_ReadData,w
			RETURN
;--------------------------------------------------------------------
; in: W: DS1820_Command
SendCmdToDS1820_3:
			MOVWF	DS1820_Command
				MOVLW	0x08
				MOVWF	DS1820_BitCounter
SendCmdToDS1820_3a:
; Set LOW level
		BCF	DSPORT3_RAM,DSBIT3
		MOVF	DSPORT3_RAM,w
		MOVWF	DSPORT3_OUT
			BSF	STATUS,RP0
			BCF	DSTRIS3,DSBIT3
			BCF	STATUS,RP0
; Delay 1us min (7us here)
			CALL	DelayN13
; check if data=1 then set HIGH-Z
				BCF	STATUS,C
				RRF	DS1820_Command,f
				MOVF	DS1820_Command,w
				BTFSS	STATUS,C
				GOTO	SendCmdToDS1820_3b
			BSF	STATUS,RP0
				BSF	DSTRIS3,DSBIT3
			BCF	STATUS,RP0
SendCmdToDS1820_3b:
; Delay 60us min (111 cmd @ 7.3728MHz)
				CALL	Delay60us
; set data HIGH-Z anyway
			BSF	STATUS,RP0
				BSF	DSTRIS3,DSBIT3
			BCF	STATUS,RP0
; wait between bits
			CALL	Delay1000us
; check if all bits processed
				DECF	DS1820_BitCounter,f
				MOVF	DS1820_BitCounter,w
				BTFSS	STATUS,Z
				GOTO	SendCmdToDS1820_3a
;
			RETURN

;--------------------------------------------------------------------
MeasureTemperatureT4:
			CALL	ReadDS1820_4
			BTFSS	STATUS,Z
			GOTO	MeasureTemperatureT4_Error
; Results 
#if 0
			MOVLW	'T'
			CALL	T_SendChar
			MOVLW	'4'
			CALL	T_SendChar
			MOVLW	':'
			CALL	T_SendChar
			MOVF	DSSIGN,w
			CALL	T_DisplayHexValue
			MOVF	DSMAG,W
			CALL	T_DisplayHexValue
			CALL	T_DisplayCRLF
#endif
#if 1
; check sign
			MOVF	DSSIGN,f
			BCF	STATUS,C
			BTFSS	STATUS,Z
			BSF	STATUS,C
			RRF	DSMAG,w

; Display temperature on terminal and place to [FSR]
			MOVLW	EnvTemperatureText
			MOVWF	FSR
			CALL	ConvertTemperatureToText
			MOVLW	EnvTemperatureText
			MOVWF	FSR
			CALL	T_DisplayMessageFSR

#endif
			GOTO	MeasureTemperatureT4_Ret
MeasureTemperatureT4_Error:
			MOVLW	'N'
			CALL	T_SendChar
			MOVLW	'A'
			CALL	T_SendChar
;			CALL	T_DisplayCRLF
			GOTO	MeasureTemperatureT4_Ret
MeasureTemperatureT4_Ret:
			RETURN

;--------------------------------------------------------------------
; Check Sensor presense
CheckDS1820_4:
; initialize ports (High-Z)
		BSF	DSPORT4_RAM,DSBIT4
		MOVF	DSPORT4_RAM,w
		MOVWF	DSPORT4_OUT
			BSF	STATUS,RP0
			BSF	DSTRIS4,DSBIT4
			BCF	STATUS,RP0
			CALL	Delay720us
; Generate "START"
			BSF	STATUS,RP0
			BCF	DSTRIS4,DSBIT4
			BCF	STATUS,RP0
		BCF	DSPORT4_RAM,DSBIT4
		MOVF	DSPORT4_RAM,w
		MOVWF	DSPORT4_OUT
			CALL	Delay720us
; Deactivate RESET
			BSF	STATUS,RP0
			BSF	DSTRIS4,DSBIT4
			BCF	STATUS,RP0
		BSF	DSPORT4_RAM,DSBIT4
		MOVF	DSPORT4_RAM,w
		MOVWF	DSPORT4_OUT
; Wait
			CALL	Delay60us
; Check PRESENSE Pulse (Should be LOW if Present)
			BTFSC	DSPORT4_IN,DSBIT4
			GOTO	ReadDS1820_4_NA

			CALL	Delay720us
; Check presense (Should be HIGH if Present)
			BTFSS	DSPORT4_IN,DSBIT4
			GOTO	ReadDS1820_4_NA
; DS1820 PRESENSE verified OK
; 
			BSF	STATUS,Z
			RETLW	0x00
;--------------------------------------------------------------------
ReadDS1820_4_FirstCmd:
			CALL	DisableInterrupts
			CALL	Delay1000us
; init parameters
				MOVLW	0xCC			; Skip PROM command
			CALL	SendCmdToDS1820_4

			CALL	Delay1000ms
				MOVLW	0x44			; StartConvertion
			CALL	SendCmdToDS1820_4
			RETURN
;--------------------------------------------------------------------
; out: zero flag is set if OK (Results: DSSIGN, DSMAG)
ReadDS1820_4:
;			CALL	Delay1000ms

			CALL	ReadDataFromDS1820_4
			SUBLW	0xFF
			BTFSS	STATUS,Z
			GOTO	ReadDS1820_4_NR
; Device is READY

; Generate "START"
			BSF	STATUS,RP0
			BCF	DSTRIS4,DSBIT4
			BCF	STATUS,RP0
		BCF	DSPORT4_RAM,DSBIT4
		MOVF	DSPORT4_RAM,w
		MOVWF	DSPORT4_OUT
			CALL	Delay720us
; Deactivate RESET
			BSF	STATUS,RP0
			BSF	DSTRIS4,DSBIT4
			BCF	STATUS,RP0
		BSF	DSPORT4_RAM,DSBIT4
		MOVF	DSPORT4_RAM,w
		MOVWF	DSPORT4_OUT
; Wait
#if 0
			CALL	Delay60us
; Check PRESENSE Pulse (Should be LOW if Present)
			BTFSC	DSPORT4_IN,DSBIT4
			GOTO	ReadDS1820_4_NA
#endif
			CALL	Delay720us
#if 0
; Check presense (Should be HIGH if Present)
			BTFSS	DSPORT4_IN,DSBIT4
			GOTO	ReadDS1820_4_NA
; DS1820 PRESENSE verified OK
#endif
				MOVLW	0xCC			; Skip PROM command
			CALL	SendCmdToDS1820_4

				MOVLW	0xBE			; Read SCRATCHPAD
			CALL	SendCmdToDS1820_4

			CALL	ReadDataFromDS1820_4
			MOVWF	DSMAG

			CALL	ReadDataFromDS1820_4
			MOVWF	DSSIGN

; Set HIGH-Z
			BSF	STATUS,RP0
			BSF	DSTRIS4,DSBIT4
			BCF	STATUS,RP0

			GOTO	ReadDS1820_4_OK
; Sensor not present
ReadDS1820_4_NA:
			BCF	STATUS,Z
			RETLW	0xFF
ReadDS1820_4_NR:
			MOVF	DS1820_ReadData,w
			CALL	T_DisplayHexValue
			MOVLW	' '
			CALL	T_SendChar
			MOVLW	'N'
			CALL	T_SendChar
			MOVLW	'R'
			CALL	T_SendChar
;			CALL	T_DisplayCRLF
			BCF	STATUS,Z
			RETLW	0xFE
ReadDS1820_4_OK:
			BSF	STATUS,Z
			RETLW	0x00
;--------------------------------------------------------------------
; out: DS1820_ReadData
ReadDataFromDS1820_4:
			MOVLW	0x00
			MOVWF	DS1820_ReadData
				MOVLW	0x08
				MOVWF	DS1820_BitCounter
ReadDataFromDS1820_4a:
; Set LOW level
		BCF	DSPORT4_RAM,DSBIT4
		MOVF	DSPORT4_RAM,w
		MOVWF	DSPORT4_OUT
			BSF	STATUS,RP0
			BCF	DSTRIS4,DSBIT4
			BCF	STATUS,RP0
; delay 1us min
			GOTO	$+1
			GOTO	$+1
; set HighZ
			BSF	STATUS,RP0
			BSF	DSTRIS4,DSBIT4
			BCF	STATUS,RP0

			CALL	DelayN16
; Read Data bit
				BCF	STATUS,C
				BTFSC	DSPORT4_IN,DSBIT4
				BSF	STATUS,C

				RRF	DS1820_ReadData,f
; wait between bits
			CALL	Delay1000us

; check if all bits processed
				DECFSZ	DS1820_BitCounter,f
				GOTO	ReadDataFromDS1820_4a
; Place result to WREG
			MOVF	DS1820_ReadData,w
			RETURN
;--------------------------------------------------------------------
; in: W: DS1820_Command
SendCmdToDS1820_4:
			MOVWF	DS1820_Command
				MOVLW	0x08
				MOVWF	DS1820_BitCounter
SendCmdToDS1820_4a:
; Set LOW level
		BCF	DSPORT4_RAM,DSBIT4
		MOVF	DSPORT4_RAM,w
		MOVWF	DSPORT4_OUT
			BSF	STATUS,RP0
			BCF	DSTRIS4,DSBIT4
			BCF	STATUS,RP0
; Delay 1us min (7us here)
			CALL	DelayN13
; check if data=1 then set HIGH-Z
				BCF	STATUS,C
				RRF	DS1820_Command,f
				MOVF	DS1820_Command,w
				BTFSS	STATUS,C
				GOTO	SendCmdToDS1820_4b
			BSF	STATUS,RP0
				BSF	DSTRIS4,DSBIT4
			BCF	STATUS,RP0
SendCmdToDS1820_4b:
; Delay 60us min (111 cmd @ 7.3728MHz)
				CALL	Delay60us
; set data HIGH-Z anyway
			BSF	STATUS,RP0
				BSF	DSTRIS4,DSBIT4
			BCF	STATUS,RP0
; wait between bits
			CALL	Delay1000us
; check if all bits processed
				DECF	DS1820_BitCounter,f
				MOVF	DS1820_BitCounter,w
				BTFSS	STATUS,Z
				GOTO	SendCmdToDS1820_4a
;
			RETURN

;--------------------------------------------------------------------
MeasureTemperatureT5:
			CALL	ReadDS1820_5
			BTFSS	STATUS,Z
			GOTO	MeasureTemperatureT5_Error
; Results 
#if 0
			MOVLW	'T'
			CALL	T_SendChar
			MOVLW	'5'
			CALL	T_SendChar
			MOVLW	':'
			CALL	T_SendChar
			MOVF	DSSIGN,w
			CALL	T_DisplayHexValue
			MOVF	DSMAG,W
			CALL	T_DisplayHexValue
			CALL	T_DisplayCRLF
#endif
#if 1
; check sign
			MOVF	DSSIGN,f
			BCF	STATUS,C
			BTFSS	STATUS,Z
			BSF	STATUS,C
			RRF	DSMAG,w

; Display temperature on terminal and place to [FSR]
			MOVLW	EnvTemperatureText
			MOVWF	FSR
			CALL	ConvertTemperatureToText
			MOVLW	EnvTemperatureText
			MOVWF	FSR
			CALL	T_DisplayMessageFSR

#endif
			GOTO	MeasureTemperatureT5_Ret
MeasureTemperatureT5_Error:
			MOVLW	'N'
			CALL	T_SendChar
			MOVLW	'A'
			CALL	T_SendChar
;			CALL	T_DisplayCRLF
			GOTO	MeasureTemperatureT5_Ret
MeasureTemperatureT5_Ret:
			RETURN

;--------------------------------------------------------------------
; Check Sensor presense
CheckDS1820_5:
; initialize ports (High-Z)
		BSF	DSPORT5_RAM,DSBIT5
		MOVF	DSPORT5_RAM,w
		MOVWF	DSPORT5_OUT
			BSF	STATUS,RP0
			BSF	DSTRIS5,DSBIT5
			BCF	STATUS,RP0
			CALL	Delay720us
; Generate "START"
			BSF	STATUS,RP0
			BCF	DSTRIS5,DSBIT5
			BCF	STATUS,RP0
		BCF	DSPORT5_RAM,DSBIT5
		MOVF	DSPORT5_RAM,w
		MOVWF	DSPORT5_OUT
			CALL	Delay720us
; Deactivate RESET
			BSF	STATUS,RP0
			BSF	DSTRIS5,DSBIT5
			BCF	STATUS,RP0
		BSF	DSPORT5_RAM,DSBIT5
		MOVF	DSPORT5_RAM,w
		MOVWF	DSPORT5_OUT
; Wait
			CALL	Delay60us
; Check PRESENSE Pulse (Should be LOW if Present)
			BTFSC	DSPORT5_IN,DSBIT5
			GOTO	ReadDS1820_5_NA

			CALL	Delay720us
; Check presense (Should be HIGH if Present)
			BTFSS	DSPORT5_IN,DSBIT5
			GOTO	ReadDS1820_5_NA
; DS1820 PRESENSE verified OK
; 
			BSF	STATUS,Z
			RETLW	0x00
;--------------------------------------------------------------------
ReadDS1820_5_FirstCmd:
			CALL	DisableInterrupts
			CALL	Delay1000us
; init parameters
				MOVLW	0xCC			; Skip PROM command
			CALL	SendCmdToDS1820_5

			CALL	Delay1000ms
				MOVLW	0x44			; StartConvertion
			CALL	SendCmdToDS1820_5
			RETURN
;--------------------------------------------------------------------
; out: zero flag is set if OK (Results: DSSIGN, DSMAG)
ReadDS1820_5:
;			CALL	Delay1000ms

			CALL	ReadDataFromDS1820_5
			SUBLW	0xFF
			BTFSS	STATUS,Z
			GOTO	ReadDS1820_5_NR
; Device is READY

; Generate "START"
			BSF	STATUS,RP0
			BCF	DSTRIS5,DSBIT5
			BCF	STATUS,RP0
		BCF	DSPORT5_RAM,DSBIT5
		MOVF	DSPORT5_RAM,w
		MOVWF	DSPORT5_OUT
			CALL	Delay720us
; Deactivate RESET
			BSF	STATUS,RP0
			BSF	DSTRIS5,DSBIT5
			BCF	STATUS,RP0
		BSF	DSPORT5_RAM,DSBIT5
		MOVF	DSPORT5_RAM,w
		MOVWF	DSPORT5_OUT
; Wait
#if 0
			CALL	Delay60us
; Check PRESENSE Pulse (Should be LOW if Present)
			BTFSC	DSPORT5_IN,DSBIT5
			GOTO	ReadDS1820_5_NA
#endif
			CALL	Delay720us
#if 0
; Check presense (Should be HIGH if Present)
			BTFSS	DSPORT5_IN,DSBIT5
			GOTO	ReadDS1820_5_NA
; DS1820 PRESENSE verified OK
#endif
				MOVLW	0xCC			; Skip PROM command
			CALL	SendCmdToDS1820_5

				MOVLW	0xBE			; Read SCRATCHPAD
			CALL	SendCmdToDS1820_5

			CALL	ReadDataFromDS1820_5
			MOVWF	DSMAG

			CALL	ReadDataFromDS1820_5
			MOVWF	DSSIGN

; Set HIGH-Z
			BSF	STATUS,RP0
			BSF	DSTRIS5,DSBIT5
			BCF	STATUS,RP0

			GOTO	ReadDS1820_5_OK
; Sensor not present
ReadDS1820_5_NA:
			BCF	STATUS,Z
			RETLW	0xFF
ReadDS1820_5_NR:
			MOVF	DS1820_ReadData,w
			CALL	T_DisplayHexValue
			MOVLW	' '
			CALL	T_SendChar
			MOVLW	'N'
			CALL	T_SendChar
			MOVLW	'R'
			CALL	T_SendChar
;			CALL	T_DisplayCRLF
			BCF	STATUS,Z
			RETLW	0xFE
ReadDS1820_5_OK:
			BSF	STATUS,Z
			RETLW	0x00
;--------------------------------------------------------------------
; out: DS1820_ReadData
ReadDataFromDS1820_5:
			MOVLW	0x00
			MOVWF	DS1820_ReadData
				MOVLW	0x08
				MOVWF	DS1820_BitCounter
ReadDataFromDS1820_5a:
; Set LOW level
		BCF	DSPORT5_RAM,DSBIT5
		MOVF	DSPORT5_RAM,w
		MOVWF	DSPORT5_OUT
			BSF	STATUS,RP0
			BCF	DSTRIS5,DSBIT5
			BCF	STATUS,RP0
; delay 1us min
			GOTO	$+1
			GOTO	$+1
; set HighZ
			BSF	STATUS,RP0
			BSF	DSTRIS5,DSBIT5
			BCF	STATUS,RP0

			CALL	DelayN16
; Read Data bit
				BCF	STATUS,C
				BTFSC	DSPORT5_IN,DSBIT5
				BSF	STATUS,C

				RRF	DS1820_ReadData,f
; wait between bits
			CALL	Delay1000us

; check if all bits processed
				DECFSZ	DS1820_BitCounter,f
				GOTO	ReadDataFromDS1820_5a
; Place result to WREG
			MOVF	DS1820_ReadData,w
			RETURN
;--------------------------------------------------------------------
; in: W: DS1820_Command
SendCmdToDS1820_5:
			MOVWF	DS1820_Command
				MOVLW	0x08
				MOVWF	DS1820_BitCounter
SendCmdToDS1820_5a:
; Set LOW level
		BCF	DSPORT5_RAM,DSBIT5
		MOVF	DSPORT5_RAM,w
		MOVWF	DSPORT5_OUT
			BSF	STATUS,RP0
			BCF	DSTRIS5,DSBIT5
			BCF	STATUS,RP0
; Delay 1us min (7us here)
			CALL	DelayN13
; check if data=1 then set HIGH-Z
				BCF	STATUS,C
				RRF	DS1820_Command,f
				MOVF	DS1820_Command,w
				BTFSS	STATUS,C
				GOTO	SendCmdToDS1820_5b
			BSF	STATUS,RP0
				BSF	DSTRIS5,DSBIT5
			BCF	STATUS,RP0
SendCmdToDS1820_5b:
; Delay 60us min (111 cmd @ 7.3728MHz)
				CALL	Delay60us
; set data HIGH-Z anyway
			BSF	STATUS,RP0
				BSF	DSTRIS5,DSBIT5
			BCF	STATUS,RP0
; wait between bits
			CALL	Delay1000us
; check if all bits processed
				DECF	DS1820_BitCounter,f
				MOVF	DS1820_BitCounter,w
				BTFSS	STATUS,Z
				GOTO	SendCmdToDS1820_5a
;
			RETURN

;--------------------------------------------------------------------
MeasureTemperatureT6:
			CALL	ReadDS1820_6
			BTFSS	STATUS,Z
			GOTO	MeasureTemperatureT6_Error
; Results 
#if 0
			MOVLW	'T'
			CALL	T_SendChar
			MOVLW	'6'
			CALL	T_SendChar
			MOVLW	':'
			CALL	T_SendChar
			MOVF	DSSIGN,w
			CALL	T_DisplayHexValue
			MOVF	DSMAG,W
			CALL	T_DisplayHexValue
			CALL	T_DisplayCRLF
#endif
#if 1
; check sign
			MOVF	DSSIGN,f
			BCF	STATUS,C
			BTFSS	STATUS,Z
			BSF	STATUS,C
			RRF	DSMAG,w

; Display temperature on terminal and place to [FSR]
			MOVLW	EnvTemperatureText
			MOVWF	FSR
			CALL	ConvertTemperatureToText
			MOVLW	EnvTemperatureText
			MOVWF	FSR
			CALL	T_DisplayMessageFSR

#endif
			GOTO	MeasureTemperatureT6_Ret
MeasureTemperatureT6_Error:
			MOVLW	'N'
			CALL	T_SendChar
			MOVLW	'A'
			CALL	T_SendChar
;			CALL	T_DisplayCRLF
			GOTO	MeasureTemperatureT6_Ret
MeasureTemperatureT6_Ret:
			RETURN

;--------------------------------------------------------------------
; Check Sensor presense
CheckDS1820_6:
; initialize ports (High-Z)
		BSF	DSPORT6_RAM,DSBIT6
		MOVF	DSPORT6_RAM,w
		MOVWF	DSPORT6_OUT
			BSF	STATUS,RP0
			BSF	DSTRIS6,DSBIT6
			BCF	STATUS,RP0
			CALL	Delay720us
; Generate "START"
			BSF	STATUS,RP0
			BCF	DSTRIS6,DSBIT6
			BCF	STATUS,RP0
		BCF	DSPORT6_RAM,DSBIT6
		MOVF	DSPORT6_RAM,w
		MOVWF	DSPORT6_OUT
			CALL	Delay720us
; Deactivate RESET
			BSF	STATUS,RP0
			BSF	DSTRIS6,DSBIT6
			BCF	STATUS,RP0
		BSF	DSPORT6_RAM,DSBIT6
		MOVF	DSPORT6_RAM,w
		MOVWF	DSPORT6_OUT
; Wait
			CALL	Delay60us
; Check PRESENSE Pulse (Should be LOW if Present)
			BTFSC	DSPORT6_IN,DSBIT6
			GOTO	ReadDS1820_6_NA

			CALL	Delay720us
; Check presense (Should be HIGH if Present)
			BTFSS	DSPORT6_IN,DSBIT6
			GOTO	ReadDS1820_6_NA
; DS1820 PRESENSE verified OK
; 
			BSF	STATUS,Z
			RETLW	0x00
;--------------------------------------------------------------------
ReadDS1820_6_FirstCmd:
			CALL	DisableInterrupts
			CALL	Delay1000us
; init parameters
				MOVLW	0xCC			; Skip PROM command
			CALL	SendCmdToDS1820_6

			CALL	Delay1000ms
				MOVLW	0x44			; StartConvertion
			CALL	SendCmdToDS1820_6
			RETURN
;--------------------------------------------------------------------
; out: zero flag is set if OK (Results: DSSIGN, DSMAG)
ReadDS1820_6:
;			CALL	Delay1000ms

			CALL	ReadDataFromDS1820_6
			SUBLW	0xFF
			BTFSS	STATUS,Z
			GOTO	ReadDS1820_6_NR
; Device is READY

; Generate "START"
			BSF	STATUS,RP0
			BCF	DSTRIS6,DSBIT6
			BCF	STATUS,RP0
		BCF	DSPORT6_RAM,DSBIT6
		MOVF	DSPORT6_RAM,w
		MOVWF	DSPORT6_OUT
			CALL	Delay720us
; Deactivate RESET
			BSF	STATUS,RP0
			BSF	DSTRIS6,DSBIT6
			BCF	STATUS,RP0
		BSF	DSPORT6_RAM,DSBIT6
		MOVF	DSPORT6_RAM,w
		MOVWF	DSPORT6_OUT
; Wait
#if 0
			CALL	Delay60us
; Check PRESENSE Pulse (Should be LOW if Present)
			BTFSC	DSPORT6_IN,DSBIT6
			GOTO	ReadDS1820_6_NA
#endif
			CALL	Delay720us
#if 0
; Check presense (Should be HIGH if Present)
			BTFSS	DSPORT6_IN,DSBIT6
			GOTO	ReadDS1820_6_NA
; DS1820 PRESENSE verified OK
#endif
				MOVLW	0xCC			; Skip PROM command
			CALL	SendCmdToDS1820_6

				MOVLW	0xBE			; Read SCRATCHPAD
			CALL	SendCmdToDS1820_6

			CALL	ReadDataFromDS1820_6
			MOVWF	DSMAG

			CALL	ReadDataFromDS1820_6
			MOVWF	DSSIGN

; Set HIGH-Z
			BSF	STATUS,RP0
			BSF	DSTRIS6,DSBIT6
			BCF	STATUS,RP0

			GOTO	ReadDS1820_6_OK
; Sensor not present
ReadDS1820_6_NA:
			BCF	STATUS,Z
			RETLW	0xFF
ReadDS1820_6_NR:
			MOVF	DS1820_ReadData,w
			CALL	T_DisplayHexValue
			MOVLW	' '
			CALL	T_SendChar
			MOVLW	'N'
			CALL	T_SendChar
			MOVLW	'R'
			CALL	T_SendChar
;			CALL	T_DisplayCRLF
			BCF	STATUS,Z
			RETLW	0xFE
ReadDS1820_6_OK:
			BSF	STATUS,Z
			RETLW	0x00
;--------------------------------------------------------------------
; out: DS1820_ReadData
ReadDataFromDS1820_6:
			MOVLW	0x00
			MOVWF	DS1820_ReadData
				MOVLW	0x08
				MOVWF	DS1820_BitCounter
ReadDataFromDS1820_6a:
; Set LOW level
		BCF	DSPORT6_RAM,DSBIT6
		MOVF	DSPORT6_RAM,w
		MOVWF	DSPORT6_OUT
			BSF	STATUS,RP0
			BCF	DSTRIS6,DSBIT6
			BCF	STATUS,RP0
; delay 1us min
			GOTO	$+1
			GOTO	$+1
; set HighZ
			BSF	STATUS,RP0
			BSF	DSTRIS6,DSBIT6
			BCF	STATUS,RP0

			CALL	DelayN16
; Read Data bit
				BCF	STATUS,C
				BTFSC	DSPORT6_IN,DSBIT6
				BSF	STATUS,C

				RRF	DS1820_ReadData,f
; wait between bits
			CALL	Delay1000us

; check if all bits processed
				DECFSZ	DS1820_BitCounter,f
				GOTO	ReadDataFromDS1820_6a
; Place result to WREG
			MOVF	DS1820_ReadData,w
			RETURN
;--------------------------------------------------------------------
; in: W: DS1820_Command
SendCmdToDS1820_6:
			MOVWF	DS1820_Command
				MOVLW	0x08
				MOVWF	DS1820_BitCounter
SendCmdToDS1820_6a:
; Set LOW level
		BCF	DSPORT6_RAM,DSBIT6
		MOVF	DSPORT6_RAM,w
		MOVWF	DSPORT6_OUT
			BSF	STATUS,RP0
			BCF	DSTRIS6,DSBIT6
			BCF	STATUS,RP0
; Delay 1us min (7us here)
		CALL	DelayN13
; check if data=1 then set HIGH-Z
				BCF	STATUS,C
				RRF	DS1820_Command,f
				MOVF	DS1820_Command,w
				BTFSS	STATUS,C
				GOTO	SendCmdToDS1820_6b
			BSF	STATUS,RP0
				BSF	DSTRIS6,DSBIT6
			BCF	STATUS,RP0
SendCmdToDS1820_6b:
; Delay 60us min (111 cmd @ 7.3728MHz)
				CALL	Delay60us
; set data HIGH-Z anyway
			BSF	STATUS,RP0
				BSF	DSTRIS6,DSBIT6
			BCF	STATUS,RP0
; wait between bits
			CALL	Delay1000us
; check if all bits processed
				DECF	DS1820_BitCounter,f
				MOVF	DS1820_BitCounter,w
				BTFSS	STATUS,Z
				GOTO	SendCmdToDS1820_6a
;
			RETURN

;--------------------------------------------------------------------
MeasureTemperatureT7:
			CALL	ReadDS1820_7
			BTFSS	STATUS,Z
			GOTO	MeasureTemperatureT7_Error
; Results 
#if 0
			MOVLW	'T'
			CALL	T_SendChar
			MOVLW	'7'
			CALL	T_SendChar
			MOVLW	':'
			CALL	T_SendChar
			MOVF	DSSIGN,w
			CALL	T_DisplayHexValue
			MOVF	DSMAG,W
			CALL	T_DisplayHexValue
			CALL	T_DisplayCRLF
#endif
#if 1
; check sign
			MOVF	DSSIGN,f
			BCF	STATUS,C
			BTFSS	STATUS,Z
			BSF	STATUS,C
			RRF	DSMAG,w

; Display temperature on terminal and place to [FSR]
			MOVLW	EnvTemperatureText
			MOVWF	FSR
			CALL	ConvertTemperatureToText
			MOVLW	EnvTemperatureText
			MOVWF	FSR
			CALL	T_DisplayMessageFSR

#endif
			GOTO	MeasureTemperatureT7_Ret
MeasureTemperatureT7_Error:
			MOVLW	'N'
			CALL	T_SendChar
			MOVLW	'A'
			CALL	T_SendChar
;			CALL	T_DisplayCRLF
			GOTO	MeasureTemperatureT7_Ret
MeasureTemperatureT7_Ret:
			RETURN

;--------------------------------------------------------------------
; Check Sensor presense
CheckDS1820_7:
; initialize ports (High-Z)
		BSF	DSPORT7_RAM,DSBIT7
		MOVF	DSPORT7_RAM,w
		MOVWF	DSPORT7_OUT
			BSF	STATUS,RP0
			BSF	DSTRIS7,DSBIT7
			BCF	STATUS,RP0
			CALL	Delay720us
; Generate "START"
			BSF	STATUS,RP0
			BCF	DSTRIS7,DSBIT7
			BCF	STATUS,RP0
		BCF	DSPORT7_RAM,DSBIT7
		MOVF	DSPORT7_RAM,w
		MOVWF	DSPORT7_OUT
			CALL	Delay720us
; Deactivate RESET
			BSF	STATUS,RP0
			BSF	DSTRIS7,DSBIT7
			BCF	STATUS,RP0
		BSF	DSPORT7_RAM,DSBIT7
		MOVF	DSPORT7_RAM,w
		MOVWF	DSPORT7_OUT
; Wait
			CALL	Delay60us
; Check PRESENSE Pulse (Should be LOW if Present)
			BTFSC	DSPORT7_IN,DSBIT7
			GOTO	ReadDS1820_7_NA

			CALL	Delay720us
; Check presense (Should be HIGH if Present)
			BTFSS	DSPORT7_IN,DSBIT7
			GOTO	ReadDS1820_7_NA
; DS1820 PRESENSE verified OK
; 
			BSF	STATUS,Z
			RETLW	0x00
;--------------------------------------------------------------------
ReadDS1820_7_FirstCmd:
			CALL	DisableInterrupts
			CALL	Delay1000us
; init parameters
				MOVLW	0xCC			; Skip PROM command
			CALL	SendCmdToDS1820_7

			CALL	Delay1000ms
				MOVLW	0x44			; StartConvertion
			CALL	SendCmdToDS1820_7
			RETURN
;--------------------------------------------------------------------
; out: zero flag is set if OK (Results: DSSIGN, DSMAG)
ReadDS1820_7:
;			CALL	Delay1000ms

			CALL	ReadDataFromDS1820_7
			SUBLW	0xFF
			BTFSS	STATUS,Z
			GOTO	ReadDS1820_7_NR
; Device is READY

; Generate "START"
			BSF	STATUS,RP0
			BCF	DSTRIS7,DSBIT7
			BCF	STATUS,RP0
		BCF	DSPORT7_RAM,DSBIT7
		MOVF	DSPORT7_RAM,w
		MOVWF	DSPORT7_OUT
			CALL	Delay720us
; Deactivate RESET
			BSF	STATUS,RP0
			BSF	DSTRIS7,DSBIT7
			BCF	STATUS,RP0
		BSF	DSPORT7_RAM,DSBIT7
		MOVF	DSPORT7_RAM,w
		MOVWF	DSPORT7_OUT
; Wait
#if 0
			CALL	Delay60us
; Check PRESENSE Pulse (Should be LOW if Present)
			BTFSC	DSPORT7_IN,DSBIT7
			GOTO	ReadDS1820_7_NA
#endif
			CALL	Delay720us
#if 0
; Check presense (Should be HIGH if Present)
			BTFSS	DSPORT7_IN,DSBIT7
			GOTO	ReadDS1820_7_NA
; DS1820 PRESENSE verified OK
#endif
				MOVLW	0xCC			; Skip PROM command
			CALL	SendCmdToDS1820_7

				MOVLW	0xBE			; Read SCRATCHPAD
			CALL	SendCmdToDS1820_7

			CALL	ReadDataFromDS1820_7
			MOVWF	DSMAG

			CALL	ReadDataFromDS1820_7
			MOVWF	DSSIGN

; Set HIGH-Z
			BSF	STATUS,RP0
			BSF	DSTRIS7,DSBIT7
			BCF	STATUS,RP0

			GOTO	ReadDS1820_7_OK
; Sensor not present
ReadDS1820_7_NA:
			BCF	STATUS,Z
			RETLW	0xFF
ReadDS1820_7_NR:
			MOVF	DS1820_ReadData,w
			CALL	T_DisplayHexValue
			MOVLW	' '
			CALL	T_SendChar
			MOVLW	'N'
			CALL	T_SendChar
			MOVLW	'R'
			CALL	T_SendChar
;			CALL	T_DisplayCRLF
			BCF	STATUS,Z
			RETLW	0xFE
ReadDS1820_7_OK:
			BSF	STATUS,Z
			RETLW	0x00
;--------------------------------------------------------------------
; out: DS1820_ReadData
ReadDataFromDS1820_7:
			MOVLW	0x00
			MOVWF	DS1820_ReadData
				MOVLW	0x08
				MOVWF	DS1820_BitCounter
ReadDataFromDS1820_7a:
; Set LOW level
		BCF	DSPORT7_RAM,DSBIT7
		MOVF	DSPORT7_RAM,w
		MOVWF	DSPORT7_OUT
			BSF	STATUS,RP0
			BCF	DSTRIS7,DSBIT7
			BCF	STATUS,RP0
; delay 1us min
			GOTO	$+1
			GOTO	$+1
; set HighZ
			BSF	STATUS,RP0
			BSF	DSTRIS7,DSBIT7
			BCF	STATUS,RP0

			CALL	DelayN16
; Read Data bit
				BCF	STATUS,C
				BTFSC	DSPORT7_IN,DSBIT7
				BSF	STATUS,C

				RRF	DS1820_ReadData,f
; wait between bits
			CALL	Delay1000us

; check if all bits processed
				DECFSZ	DS1820_BitCounter,f
				GOTO	ReadDataFromDS1820_7a
; Place result to WREG
			MOVF	DS1820_ReadData,w
			RETURN
;--------------------------------------------------------------------
; in: W: DS1820_Command
SendCmdToDS1820_7:
			MOVWF	DS1820_Command
				MOVLW	0x08
				MOVWF	DS1820_BitCounter
SendCmdToDS1820_7a:
; Set LOW level
		BCF	DSPORT7_RAM,DSBIT7
		MOVF	DSPORT7_RAM,w
		MOVWF	DSPORT7_OUT
			BSF	STATUS,RP0
			BCF	DSTRIS7,DSBIT7
			BCF	STATUS,RP0
; Delay 1us min (7us here)
			CALL	DelayN13
; check if data=1 then set HIGH-Z
				BCF	STATUS,C
				RRF	DS1820_Command,f
				MOVF	DS1820_Command,w
				BTFSS	STATUS,C
				GOTO	SendCmdToDS1820_7b
			BSF	STATUS,RP0
				BSF	DSTRIS7,DSBIT7
			BCF	STATUS,RP0
SendCmdToDS1820_7b:
; Delay 60us min (111 cmd @ 7.3728MHz)
				CALL	Delay60us
; set data HIGH-Z anyway
			BSF	STATUS,RP0
				BSF	DSTRIS7,DSBIT7
			BCF	STATUS,RP0
; wait between bits
			CALL	Delay1000us
; check if all bits processed
				DECF	DS1820_BitCounter,f
				MOVF	DS1820_BitCounter,w
				BTFSS	STATUS,Z
				GOTO	SendCmdToDS1820_7a
;
			RETURN

;--------------------------------------------------------------------
DelayN16:
			GOTO	$+1
			NOP
;--------------------------------------------------------------------
; 13x cmd
DelayN13:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			NOP
			RETURN

;--------------------------------------------------------------------
Delay60us:
#if CLOCK==D'7372800'
; 111cmd
			MOVLW	D'10'
			MOVWF	DelayValueL
Delay60us01:
			CLRWDT
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			DECFSZ	DelayValueL,f
			GOTO	Delay60us01	; *10
			NOP

			GOTO	$+1
			GOTO	$+1
			NOP
#else
	Error "Unsupported CLOCK Value"
#endif
			RETURN

;--------------------------------------------------------------------
Delay150us:
#if CLOCK==D'7372800'
; about 276 cmd
			MOVLW	D'1'
			MOVWF	DelayValueH
Delay150us01:
			MOVLW	D'26'
			MOVWF	DelayValueL
Delay150us02:
			CLRWDT
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			DECFSZ	DelayValueL,f
			GOTO	Delay150us02	; *10
			NOP
			DECFSZ	DelayValueH,f
			GOTO	Delay150us01	; *10
			NOP
; 5x cmd
			GOTO	$+1
			GOTO	$+1
			NOP
#else
	Error "Unsupported CLOCK Value"
#endif
			RETURN
;--------------------------------------------------------------------
Delay720us:
#if CLOCK==D'7372800'
; about 1327 cmd
			MOVLW	D'2'
			MOVWF	DelayValueH
Delay720us01:
			MOVLW	D'65'
			MOVWF	DelayValueL
Delay720us02:
			CLRWDT
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			DECFSZ	DelayValueL,f
			GOTO	Delay720us02	; *10
			NOP

			DECFSZ	DelayValueH,f
			GOTO	Delay720us01	; *10
			NOP
; 11x cmd
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			NOP
#else
	Error "Unsupported CLOCK Value"
#endif
			RETURN
;--------------------------------------------------------------------
Delay1000us:
#if CLOCK==D'7372800'
; about 1843 cmd
			MOVLW	D'2'
			MOVWF	DelayValueH
Delay1000us01:
			MOVLW	D'91'
			MOVWF	DelayValueL
Delay1000us02:
			CLRWDT
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			DECFSZ	DelayValueL,f
			GOTO	Delay1000us02	; *10
			NOP
			DECFSZ	DelayValueH,f
			GOTO	Delay1000us01	; *10
			NOP
; 7x cmd
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			NOP
#else
	Error "Unsupported CLOCK Value"
#endif
			RETURN
;--------------------------------------------------------------------
Delay1000ms:
#if CLOCK==D'7372800'
; about 1843200 cmd
			MOVLW	D'245'
			MOVWF	DelayValueH
Delay1000ms01:
			MOVLW	D'245'
			MOVWF	DelayValueL
Delay1000ms02:
			CLRWDT
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			DECFSZ	DelayValueL,f
			GOTO	Delay1000ms02	; *10
			NOP
			DECFSZ	DelayValueH,f
			GOTO	Delay1000ms01	; *10
; $$$ 41219 cmd here to do
#else
	Error "Unsupported CLOCK Value"
#endif
			RETURN
;--------------------------------------------------------------------
;----------------- Display Hexadecimal Value (Byte) -----------------
T_DisplayHexValue:
			MOVWF	HexValue
			SWAPF	HexValue,w
; process higher 4 bits
			CALL	DisplayHex01T
; Process lower 4 Bits
			MOVF	HexValue,w
			CALL	DisplayHex01T
			MOVF	HexValue,w
			RETURN

;--------------------------------------------------------------------
DisplayHex01T:
			ANDLW	0Fh
			SUBLW	.10-1
			BTFSC	STATUS,C
			GOTO	NumberLT
; Letter (A..F)
			XORLW	0FFh
			ADDLW	'A'
			GOTO	NumberL1T
NumberLT:
			ADDLW	0F6h	; =-10
			XORLW	0FFh
			ADDLW	'0'
NumberL1T:
			GOTO	T_SendChar

;--------------------------------------------------------------------
; change register of English letters to uppercase
; in: W
; out:W
ToUpper:
			MOVWF	temp
			MOVLW	'a'
			SUBWF	temp,w
			BTFSS	STATUS,C
			GOTO	ToUpperErr
			MOVLW	'z'+1
			SUBWF	temp,w
			BTFSC	STATUS,C
			GOTO	ToUpperErr
			MOVLW	'a'-'A'
			SUBWF	temp,w
			RETURN
; no change otherwise
ToUpperErr:
			MOVF	temp,w
			RETURN

;--------------------------------------------------------------------
DisableInterrupts:
			BCF	INTCON,GIE
			BTFSC	INTCON,GIE
			GOTO	DisableInterrupts
			RETURN

;--------------------------------------------------------------------
; also adds result text to display on terminal (if needed)
; in: DSSIGN, DSMAG
; in: FSR-string address
; out: [FSR] - zero-terminated string
;  or 'NA' if error
ConvertTemperatureToText:
; verify tempareture data range
			MOVLW	0xFF
			SUBWF	DSSIGN,w
			BTFSS	STATUS,Z
			GOTO	ConvertTemperatureToTextVP
; '-' sign
; verify [0x92..0xFF]
			MOVLW	0x92
			SUBWF	DSMAG,w
			BTFSS	STATUS,C
			GOTO	ConvertTemperatureToTextError
; valid '-' range
			MOVLW	'-'
			MOVWF	INDF
			INCF	FSR,f
; get result from table
			MOVLW	HIGH	DS1820_TableMinus
			MOVWF	DataSetAddrH
			MOVLW	LOW	DS1820_TableMinus
			MOVWF	DataSetAddrL

			GOTO	ConvertTemperatureNxt
ConvertTemperatureToTextVP:
; verify valid '+' range [0x00..0xFA]
			MOVLW	0xFA+1
			SUBWF	DSMAG,w
			BTFSC	STATUS,C
			GOTO	ConvertTemperatureToTextError
; valid '+' range
			MOVLW	'+'
			MOVWF	INDF
			INCF	FSR,f
; get result from table
			MOVLW	HIGH	DS1820_TablePlus
			MOVWF	DataSetAddrH
			MOVLW	LOW	DS1820_TablePlus
			MOVWF	DataSetAddrL
ConvertTemperatureNxt:
; *2 (element size)
			MOVF	DSMAG,w
			ADDWF	DataSetAddrL,f
			BTFSC	STATUS,C
			INCF	DataSetAddrH,f

			MOVF	DSMAG,w
			ADDWF	DataSetAddrL,f
			BTFSC	STATUS,C
			INCF	DataSetAddrH,f

			MOVLW	0x00	; offset
			CALL	GetDataByte
			MOVF	Offset,w
			MOVWF	EnvTemperatureI
			
			MOVLW	0x01	; offset
			CALL	GetDataByte
			MOVF	Offset,w
			MOVWF	EnvTemperatureD

; we have valid result

; show temperature (exclude leading zeroes)
			BCF	Flag,_FirstEntry
			SWAPF	EnvTemperatureI,w
			ANDLW	0x0F
			BTFSS	STATUS,Z
			BSF	Flag,_FirstEntry	; not "0"
			
			BTFSS	Flag,_FirstEntry
			GOTO	ConvertTemperatureToTextVP1	; "0"
			CALL	ConvertHexToChar
			MOVWF	INDF
			INCF	FSR,f
ConvertTemperatureToTextVP1:
			MOVF	EnvTemperatureI,w
			ANDLW	0x0F
			BTFSS	STATUS,Z
			GOTO	ConvertTemperatureToTextVP1a
; "00"
			BTFSS	Flag,_FirstEntry
			GOTO	ConvertTemperatureToTextVP2
ConvertTemperatureToTextVP1a:
			CALL	ConvertHexToChar
			MOVWF	INDF
			INCF	FSR,f
ConvertTemperatureToTextVP2:
			SWAPF	EnvTemperatureD,w
			ANDLW	0x0F
			CALL	ConvertHexToChar
			MOVWF	INDF
			INCF	FSR,f
			MOVLW	'.'
			MOVWF	INDF
			INCF	FSR,f
			MOVF	EnvTemperatureD,w
			ANDLW	0x0F
			CALL	ConvertHexToChar
			MOVWF	INDF
			INCF	FSR,f
			GOTO	ConvertTemperatureToTextTZ
ConvertTemperatureToTextError:
			MOVLW	'N'
			MOVWF	INDF
			INCF	FSR,f
			MOVLW	'A'
			MOVWF	INDF
			INCF	FSR,f
ConvertTemperatureToTextTZ:
			MOVLW	0x00
			MOVWF	INDF
			INCF	FSR,f
			GOTO	ConvertTemperatureToTextRet
ConvertTemperatureToTextRet:
ConvertTemperatureToTextSk:
			RETURN

;--------------------------------------------------------------------
; in: w=0x00..0x0F (valid range)
; out:	w='0'..'9','A'..'F'
; out: zero flag is set if error
; used RAM: temp
; OK
ConvertHexToChar:
			MOVWF	temp
			SUBLW	0x0F
			BTFSS	STATUS,C
			GOTO	ConvertHexToCharErr

			MOVF	temp,w
			SUBLW	0x09
			BTFSS	STATUS,C
			GOTO	ConvertHexToChar1
			MOVLW	'0'
ConvertHexToChar0:
			ADDWF	temp,w
ConvertHexToCharRet:
			BCF	STATUS,Z
			RETURN
ConvertHexToChar1:
			MOVLW	'A'-0x0A
			GOTO	ConvertHexToChar0			
ConvertHexToCharErr:
			MOVF	temp,w
			BSF	STATUS,Z
			RETURN
;--------------------------------------------------------------------
; displays massage on the terminal
; in: [FSR] - zero-terminated message
T_DisplayMessageFSR:

T_DisplayMessageFSR_01:
				MOVF	INDF,w
				BTFSC	STATUS,Z
				GOTO	T_DisplayMessageFSR_Ret
				CALL	T_SendChar
				INCF	FSR,f
				GOTO	T_DisplayMessageFSR_01
T_DisplayMessageFSR_Ret:
				RETURN
;--------------------------------------------------------------------
PowerOnInit:
#if PIC16F628A
; turn off comparators
			CLRF	PORTA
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
			MOVLW	_Init_B
			MOVWF	PORTB	; TRISB		; Set data direction for PORTB
			BCF	STATUS,RP0

			CLRF	PORTA		;
			CLRF	RAMportA

			MOVLW	(1<<_TERM_TX)|(1<<_TERM_RX)
			MOVWF	RAMportB
			MOVWF	PORTB		;
			RETURN

;--------------------------------------------------------------------
; get current character from table in program memory
; in: DataSetAddrH, DataSetAddrL
; in: W=Offset
; out: Offset
GetDataByte:
; keep WREG
			MOVWF	Offset

			MOVLW	(GetDataByteP1>>8)
			MOVWF	PCLATH
			CALL	GetDataByteP1
; keep result
			MOVWF	Offset
			MOVLW	($+1)>>8
			MOVWF	PCLATH
			RETURN
#if $>=0x800
	ERROR	"Source has to be modified"
#endif

; PIC16F648A
			ORG	0x800
;--------------------------------------------------------------------
; get current character from table in program memory
; in: DataSetAddrH, DataSetAddrL
; in: W=offset
GetDataByteP1:
			MOVF	Offset,w
			MOVF	DataSetAddrL,w
			ADDWF	Offset,f	
			MOVF	DataSetAddrH,w
			BTFSC	STATUS,C
			ADDLW	1
;			CALL	GetDataByteP101
;			RETURN
GetDataByteP1_01:
			MOVWF	PCLATH
			MOVF	Offset,w
			MOVWF	PCL

;--------------------------------------------------------------------
#include	"1820tp.asm"
;--------------------------------------------------------------------
#include	"1820tm.asm"

;--------------------------------------------------------------------
			END
