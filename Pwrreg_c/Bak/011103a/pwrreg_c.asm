; Date: 03-Nov-2001 Rev. A
; <PWRREG_C Project>
;--------- Project '7-channel controlled power regulator' ---------
; Status: initial

; Schematics: N/A

#define CLOCK	D'8000000'

#include <p16F84.inc>        ; processor specific variable definitions
	 __CONFIG   _CP_OFF & _WDT_OFF & _PWRTE_ON & _XT_OSC

;			TITLE	""
			LIST P=16F84

			INCLUDE	"Ram.asm"
			INCLUDE	"Pins.asm"
			INCLUDE "Const.asm"

			ORG	0000h

			GOTO	Start		; 0000
			NOP			; 0001
			NOP			; 0002
			NOP			; 0003
			GOTO	IntHandle	; 0004
;--------------------------------------------------------------------
IntHandle:
			CLRF	INTCON
			RETFIE

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit
Process:
; turn off outputs
			MOVLW	((1<<_OUT0)|(1<<_OUT1)|(1<<_OUT2)|(1<<_OUT3)|(1<<_OUT4)|(1<<_OUT5)|(1<<_OUT6))^0xFF
			ANDWF	RAMportB,f
			MOVF	RAMportB,w
			MOVWF	PORTB
; wait for zero crossing voltage to begin
WaitForZeroToBegin:
			BTFSC	PORTA,_ZeroDet
			GOTO	WaitForZeroToBegin
ProcessInit:
; initialize pwm counter
			MOVLW	0x01
			MOVWF	PowerLevelCounter

; wait for zero crossing voltage to finish
WaitForZeroToFinish:
			BTFSS	PORTA,_ZeroDet
			GOTO	WaitForZeroToFinish
ProcessDo:
; Process channel 0
			BCF	RAMportB,_OUT0
			MOVF	PowerLevel0,w
			SUBWF	PowerLevelCounter,w
			BTFSC	STATUS,C
			BSF	RAMportB,_OUT0
; Process channel 1
			BCF	RAMportB,_OUT1
			MOVF	PowerLevel1,w
			SUBWF	PowerLevelCounter,w
			BTFSC	STATUS,C
			BSF	RAMportB,_OUT1
; Process channel 2
			BCF	RAMportB,_OUT2
			MOVF	PowerLevel2,w
			SUBWF	PowerLevelCounter,w
			BTFSC	STATUS,C
			BSF	RAMportB,_OUT2
; Process channel 3
			BCF	RAMportB,_OUT3
			MOVF	PowerLevel3,w
			SUBWF	PowerLevelCounter,w
			BTFSC	STATUS,C
			BSF	RAMportB,_OUT3
; Process channel 4
			BCF	RAMportB,_OUT4
			MOVF	PowerLevel4,w
			SUBWF	PowerLevelCounter,w
			BTFSC	STATUS,C
			BSF	RAMportB,_OUT4
; Process channel 5
			BCF	RAMportB,_OUT5
			MOVF	PowerLevel5,w
			SUBWF	PowerLevelCounter,w
			BTFSC	STATUS,C
			BSF	RAMportB,_OUT5
; Process channel 6
			BCF	RAMportB,_OUT6
			MOVF	PowerLevel6,w
			SUBWF	PowerLevelCounter,w
			BTFSC	STATUS,C
			BSF	RAMportB,_OUT6
; Update outputs
			MOVF	RAMportB,w
			MOVWF	PORTB

			CLRWDT
; Increment PWM counter
			INCF	PowerLevelCounter,f
			MOVLW	_MaxPWM_Value
			SUBWF	PowerLevelCounter,w
			MOVLW	_MaxPWM_Value
			BTFSC	STATUS,Z
			MOVWF	PowerLevelCounter
; Check for zero crossing voltage
#if 1
; LED flashing
			DECFSZ	FlashCounterL,f
			MOVLW	0xFF
			SUBWF	FlashCounterL,w
			BTFSS	STATUS,Z
			GOTO	SkipFlash01
			DECF	FlashCounterH,f
			MOVLW	0xFF
			SUBWF	FlashCounterH,w
			BTFSS	STATUS,Z
			GOTO	SkipFlash02
; reload counter
			MOVLW	LOW	_FlashCounter
			MOVWF	FlashCounterL
			MOVLW	HIGH	_FlashCounter
			MOVWF	FlashCounterH
; opdate LED
			MOVLW	(1<<_RedLED)
			XORWF	RAMportA,f
			MOVF	RAMportA,w
			MOVWF	PORTA
			GOTO	Flash01
SkipFlash01:
			GOTO	$+1
			GOTO	$+1
			NOP
SkipFlash02:
			NOP
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	Flash01
Flash01:
#esle
			BTFSS	PORTA,_ZeroDet
			GOTO	ProcessInit
			BTFSS	PORTA,_ZeroDet
			GOTO	ProcessInit
			BTFSS	PORTA,_ZeroDet
			GOTO	ProcessInit
			BTFSS	PORTA,_ZeroDet
			GOTO	ProcessInit
			BTFSS	PORTA,_ZeroDet
			GOTO	ProcessInit
			BTFSS	PORTA,_ZeroDet
			GOTO	ProcessInit
			BTFSS	PORTA,_ZeroDet
			GOTO	ProcessInit
			BTFSS	PORTA,_ZeroDet
			GOTO	ProcessInit
			BTFSS	PORTA,_ZeroDet
			GOTO	ProcessInit
			BTFSS	PORTA,_ZeroDet
			GOTO	ProcessInit
#endif
			BTFSS	PORTA,_ZeroDet
			GOTO	ProcessInit
			BTFSS	PORTA,_ZeroDet
			GOTO	ProcessInit
			BTFSS	PORTA,_ZeroDet
			GOTO	ProcessInit
			BTFSS	PORTA,_ZeroDet
			GOTO	ProcessInit
			BTFSS	PORTA,_ZeroDet
			GOTO	ProcessInit
			BTFSS	PORTA,_ZeroDet
			GOTO	ProcessInit
			BTFSS	PORTA,_ZeroDet
			GOTO	ProcessInit
			GOTO	ProcessDo	; 80 cycles (40ms @ 8MHz clock)

;--------------------------------------------------------------------
GetTimingValue:
			MOVWF	Offset
			SUBLW	.100
			MOVWF	Offset
		
			MOVF	Offset,w		; check for range
			SUBLW	TimingTableEnd-TimingTable-1
			BTFSS	STATUS,C
			GOTO	GetTimingVAlueError		;C=0 if (-)

			MOVLW	LOW TimingTable		;
			ADDWF	Offset,f		; Offset is [00..10h]
			MOVLW	HIGH TimingTable
			BTFSC	STATUS,C
			ADDLW	1
			MOVWF	PCLATH
			MOVF	Offset,w		
			MOVWF	PCL			; load computed offset in PCL
GetTimingVAlueError:
			RETLW	0x01
; Values in 40mks intervals
TimingTable:
			RETLW	.1
			RETLW	.16
			RETLW	.23
			RETLW	.28
			RETLW	.32
			RETLW	.36
			RETLW	.39
			RETLW	.43
			RETLW	.46
			RETLW	.48
			RETLW	.51

			RETLW	.54
			RETLW	.56
			RETLW	.59
			RETLW	.61
			RETLW	.63
			RETLW	.65
			RETLW	.68
			RETLW	.70
			RETLW	.72
			RETLW	.74

			RETLW	.76
			RETLW	.78
			RETLW	.80
			RETLW	.81
			RETLW	.83
			RETLW	.85
			RETLW	.87
			RETLW	.89
			RETLW	.91
			RETLW	.92

			RETLW	.94
			RETLW	.96
			RETLW	.97
			RETLW	.99
			RETLW	.101
			RETLW	.102
			RETLW	.104
			RETLW	.106
			RETLW	.107
			RETLW	.109

			RETLW	.111
			RETLW	.112
			RETLW	.114
			RETLW	.115
			RETLW	.117
			RETLW	.119
			RETLW	.120
			RETLW	.122
			RETLW	.123
			RETLW	.125
			RETLW	.127

			RETLW	.128
			RETLW	.130
			RETLW	.131
			RETLW	.133
			RETLW	.135
			RETLW	.136
			RETLW	.138
			RETLW	.139
			RETLW	.141
			RETLW	.143

			RETLW	.144
			RETLW	.146
			RETLW	.148
			RETLW	.149
			RETLW	.151
			RETLW	.153
			RETLW	.154
			RETLW	.156
			RETLW	.158
			RETLW	.159

			RETLW	.161
			RETLW	.163
			RETLW	.165
			RETLW	.167
			RETLW	.169
			RETLW	.170
			RETLW	.172
			RETLW	.174
			RETLW	.176
			RETLW	.178

			RETLW	.180
			RETLW	.182
			RETLW	.185
			RETLW	.187
			RETLW	.189
			RETLW	.191
			RETLW	.194
			RETLW	.196
			RETLW	.199
			RETLW	.202

			RETLW	.204
			RETLW	.207
			RETLW	.211
			RETLW	.214
			RETLW	.218
			RETLW	.222
			RETLW	.227
			RETLW	.234
_MaxPWM_Value		EQU	.250
			RETLW	_MaxPWM_Value
TimingTableEnd:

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
PowerOnInit:
			CLRF	PORTA		; turn off everything
			CLRF	PORTB		;

; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
			MOVLW	_Init_A1
			MOVWF	PORTA	; TRISA		;Set data direction for Port_A
			MOVLW	_Init_B
			MOVWF	PORTB	; TRISB		;Set data direction for Port_B
			BCF	STATUS,RP0
			CLRF	RAMportA
			CLRF	RAMportA

			MOVLW	LOW	_FlashCounter
			MOVWF	FlashCounterL
			MOVLW	HIGH	_FlashCounter
			MOVWF	FlashCounterH

			RETURN

#if 0
;--------------------------------------------------------------------
ReturnZero:
			ANDLW	0x00	; set zero flag
			RETURN
			
;--------------------------------------------------------------------
ReturnOne:
			MOVLW	0x01
UpdateZeroFlag:
			IORLW	0x00
			RETURN

;--------------------------------------------------------------------
; 24LC02 command set:
_EE_WRITE		EQU	B'10100000'
_EE_READ		EQU	B'10100001'

_EE_Signature		EQU	0x55AA
; 2048bits/8=256bytes
;_EE_MaxAddress	EQU	0xFF	; length in bytes
_EE_MaxAddress	EQU	0x0F	; actually used only 8 bytes

;--------------------------------------------------------------------
; Read EEPROM Data to RAM and verify data integrity
; Read 16 bytes of data
ReadEE_AllData:
			MOVLW	EE_Buffer
			MOVWF	FSR

			CLRF	EE_AddressL
EE_ReadAllData01:
			CALL	ReadByteFromEE
; here are the data
			MOVF	EE_DataL,w
			MOVWF	INDF
; verify data (read again and compare)
			CALL	ReadByteFromEE
			MOVF	EE_DataL,w
			SUBWF	INDF,w
			BTFSS	STATUS,Z
			GOTO	ReadEE_AllDataErr
; data verified ok
			INCF	FSR,f
; check for address
; compare lower bytes
			MOVLW	LOW	_EE_MaxAddress
			SUBWF	EE_AddressL,w
			BTFSS	STATUS,Z
			GOTO	EE_ReadAllData02
; maximum address has been reached
			GOTO	EE_ReadAllDataRet
; increment address
EE_ReadAllData02:
			INCF	EE_AddressL,f
			GOTO	EE_ReadAllData01	; continue to process next address
ReadEE_AllDataErr:
			MOVLW	_EEPROM_ReadError
			GOTO	CriticalError
EE_SignatureError:
			MOVLW	_EE_SignatureError
			GOTO	CriticalError
EE_NoAckError:
			MOVLW	_EE_NoAckError
			GOTO	CriticalError
EE_ReadAllDataRet:
; verify EEPROM signature
			MOVLW	EE_Buffer
			MOVWF	FSR
			MOVLW	HIGH	_EE_Signature
			SUBWF	INDF,w
			BTFSS	STATUS,Z
			GOTO	EE_SignatureError
			INCF	FSR,f
			MOVLW	LOW	_EE_Signature
			SUBWF	INDF,w
			BTFSS	STATUS,Z
			GOTO	EE_SignatureError
; signature is OK
			RETURN

;--------------------------------------------------------------------
SetDataDirPICtoEE:
; set data bit for OUT (from the PIC)
			BSF	STATUS,RP0	; select bank 1
			MOVLW	_Init_A2
			MOVWF	PORTA		; TRISA
			BCF	STATUS,RP0	; select bank 0
			RETURN

;--------------------------------------------------------------------
SetDataDirEEtoPIC:
; set data bit for IN (from the EE)
			BSF	STATUS,RP0	; select bank 1
			MOVLW	_Init_A1
			MOVWF	PORTA		; TRISA
			BCF	STATUS,RP0	; select bank 0
			RETURN

;--------------------------------------------------------------------
; Generate START bit
EE_Start:
			CALL	SetDataDirPICtoEE
			CALL	EE_SetData
			CALL	EE_ResetClock

			CALL	EE_SetClock
			CALL	EE_ResetData		; data line goes low
							; during high clock
			CALL	EE_Delay
			CALL	EE_ResetClock

			RETURN

;--------------------------------------------------------------------
; Generate STOP bit
EE_Stop:
			CALL	SetDataDirPICtoEE
			CALL	EE_ResetData
			CALL	EE_SetClock
			CALL	EE_SetData		; data line goes high
							; during high clock
			CALL	EE_Delay
			CALL	EE_ResetClock

			RETURN
;--------------------------------------------------------------------
EE_Delay:
			RETURN

;--------------------------------------------------------------------
; in: EE_AddressL
; out: EE_DataL
ReadByteFromEE:
			CALL	EE_Start	; start bit

			MOVLW	_EE_WRITE	; "DUMMY WRITE"
			CALL	SendEE_Command

			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError

; send 8-bit (8 bits are valid) of address
			MOVF	EE_AddressL,w
			CALL	SendEE_Command
			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError

			CALL	EE_Start	; start bit

			MOVLW	_EE_READ	; READ
			CALL	SendEE_Command

			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError

			CALL	SetDataDirEEtoPIC
			CALL	GetEE_Data8
			CALL	CheckEE_Ack	; there's no ACK this time
			CALL	EE_Stop		; stop bit
			RETURN

;--------------------------------------------------------------------
; in: EE_AddressL
;     EE_DataL
WriteByteToEE:
			CALL	EE_Start	; start bit

			MOVLW	_EE_WRITE	; "DUMMY WRITE"
			CALL	SendEE_Command

			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError

; send 8-bit (8 bits are valid) of address
			MOVF	EE_AddressL,w
			CALL	SendEE_Command
			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError

			MOVF	EE_DataL,w
			CALL	SendEE_Command
			CALL	CheckEE_Ack
			BTFSS	STATUS,Z
			GOTO	EE_NoAckError

			CALL	SetDataDirEEtoPIC
			CALL	EE_Stop		; stop bit
			CALL	Delay10ms
			RETURN

;--------------------------------------------------------------------
Delay10ms:
#if CLOCK==D'455000'
			MOVLW	D'114'
			MOVWF	DelayVal00
Delay10ms1:
			CLRWDT
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			DECFSZ	DelayVal00,f
			GOTO	Delay10ms1	; *10
#else
	ERROR	"Need corrections"
#endif
			RETURN

;--------------------------------------------------------------------
; out: zero flag is set if OK
CheckEE_Ack:
			BCF	Flag,_Success
			CALL	SetDataDirEEtoPIC
			CALL	EE_SetData

			CALL	EE_SetClock
			BTFSS	PORTA,_EE_SDA
			BSF	Flag,_Success
			CALL	EE_ResetClock
			CALL	SetDataDirPICtoEE
			BTFSC	Flag,_Success
			GOTO	ReturnZero
CheckEE_AckNone:
			MOVLW	0x01	; reset zero flag
			GOTO	UpdateZeroFlag

;--------------------------------------------------------------------
; in: W=command
; 8 bits are to be sent as:
; 7 6 5 4 3 2 1 0
SendEE_Command:
			MOVWF	EE_Command
			MOVLW	0x08
			MOVWF	ByteCounter
SendEE_Cmd01:
			BTFSS	EE_Command,7
			CALL	EE_ResetData
			BTFSC	EE_Command,7
			CALL	EE_SetData
			RLF	EE_Command,f
			CALL	EE_SetClock
			CALL	EE_ResetClock
			DECFSZ	ByteCounter,f
			GOTO	SendEE_Cmd01
			RETURN

;--------------------------------------------------------------------
; out: EE_DataL
GetEE_Data8:
			CALL	SetDataDirEEtoPIC
			CALL	EE_SetData
; get bits 0..7
			CLRF	EE_DataL
			MOVLW	0x08
			MOVWF	ByteCounter
GetEE_Data8a:
			BCF	STATUS,C
			RLF	EE_DataL,f

			CALL	EE_SetClock

			BTFSC	PORTA,_EE_SDA	; 
			BSF	EE_DataL,0

			CALL	EE_ResetClock

			DECFSZ	ByteCounter,f
			GOTO	GetEE_Data8a
			GOTO	SetDataDirPICtoEE

;--------------------------------------------------------------------
EE_SetData:
			BSF	RAMportA,_EE_SDA
			GOTO	UpdatePortA
;--------------------------------------------------------------------
EE_ResetData:
			BCF	RAMportA,_EE_SDA
			GOTO	UpdatePortA
;--------------------------------------------------------------------
EE_SetClock:
			BSF	RAMportA,_EE_SCL
			CALL	UpdatePortA
			GOTO	EE_Delay

;--------------------------------------------------------------------
EE_ResetClock:
			BCF	RAMportA,_EE_SCL
			CALL	UpdatePortA
			GOTO	EE_Delay

;--------------------------------------------------------------------
#endif
			END

