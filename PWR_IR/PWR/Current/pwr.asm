; Date: 02-May-2005 Rev. A
; <PWR_IR Project - PWR (SLAVE) PART>
;--------- Project '7-channel IR controlled power regulator' ---------
; 
; Status: seems OK

; Schematics: N/A

#define PIC16F628	1

#define T_RX_INVERTED	0
#define T_TX_INVERTED	0

#define CLOCK	D'8000000'
#define DEBUG	0

;			TITLE	""
#if PIC16F628
			LIST P=16F628
#include <p16f628.inc>        ; processor specific variable definitions
	__CONFIG _CP_ALL & _WDT_ON & _BODEN_ON & _PWRTE_ON & _HS_OSC & _MCLRE_OFF & _LVP_OFF
#endif

			INCLUDE	"Ram.asm"
			INCLUDE	"Pins.asm"
			INCLUDE "Const.asm"

			ORG	0000h
			CLRF    PCLATH		; ensure page bits are cleared
			GOTO	Start		; 0001
			NOP			; 0002
			NOP			; 0003
			GOTO	IntHandle	; 0004

;--------------------------------------------------------------------
Start:
			CALL	PowerOnInit
			CALL	StartupDelay
; Set power levels to zero at power-on
	
;	call	GetChar_
#if 1
			MOVLW	0x00
			CALL	GetTimingValue
			MOVWF	PowerLevel0
			MOVWF	PowerLevel1
			MOVWF	PowerLevel2
			MOVWF	PowerLevel3
			MOVWF	PowerLevel4
			MOVWF	PowerLevel5
			MOVWF	PowerLevel6
#else
			MOVLW	D'10'
			CALL	GetTimingValue
			MOVWF	PowerLevel0
			MOVLW	D'20'
			CALL	GetTimingValue
			MOVWF	PowerLevel1
			MOVLW	D'30'
			CALL	GetTimingValue
			MOVWF	PowerLevel2
			MOVLW	D'40'
			CALL	GetTimingValue
			MOVWF	PowerLevel3
			MOVLW	D'50'
			CALL	GetTimingValue
			MOVWF	PowerLevel4
			MOVLW	D'60'
			CALL	GetTimingValue
			MOVWF	PowerLevel5
			MOVLW	D'70'
			CALL	GetTimingValue
			MOVWF	PowerLevel6
#endif

Start01:
; turn off the LEDs
			BCF	RAMportA,_GreenLED
			BCF	RAMportA,_RedLED
			MOVF	RAMportA,w
			MOVWF	PORTA

			BCF 	Flag,_IntComplete	; reset flag
			CALL	EnableInterrupts
; turn off outputs
			MOVLW	((1<<_OUT0)|(1<<_OUT1)|(1<<_OUT2)|(1<<_OUT3)|(1<<_OUT4)|(1<<_OUT5)|(1<<_OUT6))^0xFF
			ANDWF	RAMportB,f
			MOVF	RAMportB,w
			MOVWF	PORTB
; $$$
#if 0
TEST:
	CLRWDT
	CALL	GetPowerLevels
	goto	TEST

	CALL	GetByteFromMaster
	BTFSS	STATUS,Z
	GOTO	T_OK

	MOVLW	'T'
	CALL	SendChar
	GOTO	TEST
T_OK:
	CALL	SendChar
	GOTO	TEST
#endif

; wait for zero crossing voltage to begin
WaitForZeroToBegin:
			CLRWDT
			BTFSC	PORTA,_ZeroDet
			GOTO	WaitForZeroToBegin
;--------------------------------------------------------------------
ProcessInit:
; initialize pwm counter
			MOVLW	0x01
			MOVWF	PowerLevelCounter
;
			MOVLW	_FillValue		; 
			MOVWF	FillInterval
;
			CLRF	PrevPortState
; turn off outputs
			MOVLW	((1<<_OUT0)|(1<<_OUT1)|(1<<_OUT2)|(1<<_OUT3)|(1<<_OUT4)|(1<<_OUT5)|(1<<_OUT6))^0xFF
			ANDWF	RAMportB,f
			MOVF	RAMportB,w
			MOVWF	PORTB
#if !DEBUG
; wait for zero crossing voltage to finish
WaitForZeroToFinish:
			CLRWDT
			BTFSS	PORTA,_ZeroDet
			GOTO	WaitForZeroToFinish
#endif
ProcessDo:
; Process channel 0
			BCF	RAMportB,_OUT0
			MOVF	PowerLevel0,w
			SUBWF	PowerLevelCounter,w
			BTFSC	STATUS,C
			BSF	RAMportB,_OUT0
; Reset output if zero power level
	MOVLW	_ZeroPowerTimingValue
	SUBWF	PowerLevel0,w
	BTFSC	STATUS,Z
	BCF	RAMportB,_OUT0
; Process channel 1
			BCF	RAMportB,_OUT1
			MOVF	PowerLevel1,w
			SUBWF	PowerLevelCounter,w
			BTFSC	STATUS,C
			BSF	RAMportB,_OUT1
; Reset output if zero power level
	MOVLW	_ZeroPowerTimingValue
	SUBWF	PowerLevel1,w
	BTFSC	STATUS,Z
	BCF	RAMportB,_OUT1
; Process channel 2
			BCF	RAMportB,_OUT2
			MOVF	PowerLevel2,w
			SUBWF	PowerLevelCounter,w
			BTFSC	STATUS,C
			BSF	RAMportB,_OUT2
; Reset output if zero power level
	MOVLW	_ZeroPowerTimingValue
	SUBWF	PowerLevel2,w
	BTFSC	STATUS,Z
	BCF	RAMportB,_OUT2
; Process channel 3
			BCF	RAMportB,_OUT3
			MOVF	PowerLevel3,w
			SUBWF	PowerLevelCounter,w
			BTFSC	STATUS,C
			BSF	RAMportB,_OUT3
; Reset output if zero power level
	MOVLW	_ZeroPowerTimingValue
	SUBWF	PowerLevel3,w
	BTFSC	STATUS,Z
	BCF	RAMportB,_OUT3
; Process channel 4
			BCF	RAMportB,_OUT4
			MOVF	PowerLevel4,w
			SUBWF	PowerLevelCounter,w
			BTFSC	STATUS,C
			BSF	RAMportB,_OUT4
; Reset output if zero power level
	MOVLW	_ZeroPowerTimingValue
	SUBWF	PowerLevel4,w
	BTFSC	STATUS,Z
	BCF	RAMportB,_OUT4
; Process channel 5
			BCF	RAMportB,_OUT5
			MOVF	PowerLevel5,w
			SUBWF	PowerLevelCounter,w
			BTFSC	STATUS,C
			BSF	RAMportB,_OUT5
; Reset output if zero power level
	MOVLW	_ZeroPowerTimingValue
	SUBWF	PowerLevel5,w
	BTFSC	STATUS,Z
	BCF	RAMportB,_OUT5
; Process channel 6
			BCF	RAMportB,_OUT6
			MOVF	PowerLevel6,w
			SUBWF	PowerLevelCounter,w
			BTFSC	STATUS,C
			BSF	RAMportB,_OUT6
; Reset output if zero power level
	MOVLW	_ZeroPowerTimingValue
	SUBWF	PowerLevel6,w
	BTFSC	STATUS,Z
	BCF	RAMportB,_OUT6
; Update outputs
			MOVF	PrevPortState,w
			XORWF	RAMportB,w
			MOVWF	PORTB

			MOVF	RAMportB,w
			MOVWF	PrevPortState
; 
			DECFSZ	FillInterval,f
			GOTO	AA1
			CLRF	PrevPortState
			MOVLW	_FillValue	; 
			MOVWF	FillInterval
			GOTO	AA2
AA1:
			GOTO	$+1
			GOTO	$+1
AA2:
			CLRWDT
; Increment PWM counter
			INCF	PowerLevelCounter,f
			MOVLW	_MaxPWM_Value
			SUBWF	PowerLevelCounter,w
			MOVLW	_MaxPWM_Value
			BTFSC	STATUS,Z
			MOVWF	PowerLevelCounter
; Check for zero crossing voltage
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
; update LED
			MOVLW	(1<<_GreenLED)
			XORWF	RAMportA,f
			MOVF	RAMportA,w
			MOVWF	PORTA
			GOTO	Flash01
SkipFlash01:
			BTFSS	PORTA,_ZeroDet
			GOTO	ProcessInit
			BTFSS	PORTA,_ZeroDet
			GOTO	ProcessInit
			NOP
SkipFlash02:
			NOP
			BTFSS	PORTA,_ZeroDet
			GOTO	ProcessInit
			BTFSS	PORTA,_ZeroDet
			GOTO	ProcessInit
			BTFSS	PORTA,_ZeroDet
			GOTO	ProcessInit
			BTFSS	PORTA,_ZeroDet
			GOTO	ProcessInit
Flash01:
			BTFSS	PORTA,_ZeroDet
			GOTO	ProcessInit

; re-enable interrupt handling
			BTFSC 	Flag,_IntComplete
			GOTO	Start01
			GOTO	ProcessDo	; 80 cycles (40ms @ 8MHz clock)

;--------------------------------------------------------------------
GetPowerLevels:
; channel 0
			CALL	GetByteFromMaster
			BTFSC	STATUS,Z
			GOTO	GetPowerLevelsRet
			CALL	GetTimingValue
			MOVWF	PowerLevel0
; channel 1
			CALL	GetByteFromMaster
			BTFSC	STATUS,Z
			GOTO	GetPowerLevelsRet
			CALL	GetTimingValue
			MOVWF	PowerLevel1
; channel 2
			CALL	GetByteFromMaster
			BTFSC	STATUS,Z
			GOTO	GetPowerLevelsRet
			CALL	GetTimingValue
			MOVWF	PowerLevel2
; channel 3
			CALL	GetByteFromMaster
			BTFSC	STATUS,Z
			GOTO	GetPowerLevelsRet
			CALL	GetTimingValue
			MOVWF	PowerLevel3
; channel 4
			CALL	GetByteFromMaster
			BTFSC	STATUS,Z
			GOTO	GetPowerLevelsRet
			CALL	GetTimingValue
			MOVWF	PowerLevel4
; channel 5
			CALL	GetByteFromMaster
			BTFSC	STATUS,Z
			GOTO	GetPowerLevelsRet
			CALL	GetTimingValue
			MOVWF	PowerLevel5
; channel 6
			CALL	GetByteFromMaster
			BTFSC	STATUS,Z
			GOTO	GetPowerLevelsRet
			CALL	GetTimingValue
			MOVWF	PowerLevel6
GetPowerLevelsRet:
			RETURN

;--------------------------------------------------------------------
; Get current byte from the serial port
; Z=1 if timeout
_Timeout		EQU	0x3020	; 50ms ? (appx) timeout
_TimeoutG		EQU	0x00	; 0
GetByteFromMaster:
; Set timeout value
			MOVLW	_TimeoutG
			MOVWF	TimeoutG
			MOVLW	HIGH	_Timeout
			MOVWF	TimeoutH
			MOVLW	LOW	_Timeout
			MOVWF	TimeoutL
GetByteFromME01:
			CLRWDT
			CALL	CheckRX_Status
			BTFSC	STATUS,Z
			GOTO	GetByteFromME02	; still no data from the master
			GOTO	GetByteFromME03
GetByteFromME02:
; Check timeout
			DECF	TimeoutL,f
			MOVLW	0xFF
			SUBWF	TimeoutL,w
			BTFSS	STATUS,Z
			GOTO	GetByteFromME01	; continue waiting
			DECF	TimeoutH,f
			MOVLW	0xFF
			SUBWF	TimeoutH,w
			BTFSS	STATUS,Z
			GOTO	GetByteFromME01	; continue waiting
			DECF	TimeoutG,f
			MOVLW	0xFF
			SUBWF	TimeoutG,w
			BTFSS	STATUS,Z
			GOTO	GetByteFromME01	; continue waiting
; timeout expired
			MOVLW	0x00
			BSF	STATUS,Z
			GOTO	GetByteFromMEFin
GetByteFromME03:
; get serial data
			GOTO	GetChar_
GetChar_Ret:
			BCF	STATUS,Z
;			GOTO	GetByteFromMEFin
GetByteFromMEFin:
			RETURN

;--------------------------------------------------------------------
; get character from serial port
; RX1 pin on PORTB
; software implemented communication routines
; Wait for start pulse
; check RX line
GetChar_:
			CALL	RS232_Delay
			CLRF	RX_TempChar
; check RX line
; should be START pulse
#if T_RX_INVERTED
			BTFSS	PORTA,_PowerData	;^
#else
			BTFSC	PORTA,_PowerData	;^
#endif
			GOTO	RX_Error_
			CALL	RS232_Delay2R
; Get 8 bits
; 0
#if T_RX_INVERTED
			BTFSS	PORTA,_PowerData	;^
#else
			BTFSC	PORTA,_PowerData	;^
#endif
			BSF	RX_TempChar,0
			CALL	RS232_Delay2R
; 1
#if T_RX_INVERTED
			BTFSS	PORTA,_PowerData	;^
#else
			BTFSC	PORTA,_PowerData	;^
#endif
			BSF	RX_TempChar,1
			CALL	RS232_Delay2R
; 2
#if T_RX_INVERTED
			BTFSS	PORTA,_PowerData	;^
#else
			BTFSC	PORTA,_PowerData	;^
#endif
			BSF	RX_TempChar,2
			CALL	RS232_Delay2R
; 3
#if T_RX_INVERTED
			BTFSS	PORTA,_PowerData	;^
#else
			BTFSC	PORTA,_PowerData	;^
#endif
			BSF	RX_TempChar,3
			CALL	RS232_Delay2R
; 4
#if T_RX_INVERTED
			BTFSS	PORTA,_PowerData	;^
#else
			BTFSC	PORTA,_PowerData	;^
#endif
			BSF	RX_TempChar,4
			CALL	RS232_Delay2R
; 5
#if T_RX_INVERTED
			BTFSS	PORTA,_PowerData	;^
#else
			BTFSC	PORTA,_PowerData	;^
#endif
			BSF	RX_TempChar,5
			CALL	RS232_Delay2R
; 6
#if T_RX_INVERTED
			BTFSS	PORTA,_PowerData	;^
#else
			BTFSC	PORTA,_PowerData	;^
#endif
			BSF	RX_TempChar,6
			CALL	RS232_Delay2R
; 7
#if T_RX_INVERTED
			BTFSS	PORTA,_PowerData	;^
#else
			BTFSC	PORTA,_PowerData	;^
#endif
			BSF	RX_TempChar,7
			CALL	RS232_Delay2R

#if 0
; Check Stop bit - should be always 1
#if T_RX_INVERTED
			BTFSC	PORTA,_PowerData	;^
#else
			BTFSS	PORTA,_PowerData	;^
#endif
			GOTO	RX_Error_
; do nothing
#endif
			MOVF	RX_TempChar,w
			GOTO	GetChar_Ret	; RETURN
RX_Error_:
			MOVLW	0x00
			GOTO	GetChar_Ret	; RETURN

;--------------------------------------------------------------------
CheckRX_Status:
; Zero flag is SET when data is NOT ready
; software implementation
; checks presense of START pulse in this case
			MOVWF	temp
			SWAPF	temp,f
			MOVLW	0x01
#if T_RX_INVERTED
			BTFSS	PORTA,_PowerData	;^
#else
			BTFSC	PORTA,_PowerData	;^
#endif
			MOVLW	0x00
			IORLW	0x00		; check for zero
			SWAPF	temp,w		; no flags affected
			RETURN

#if CLOCK==D'8000000'
; OK
#else
	Error "Different Clock Speed"
#endif
RS232_Delay:	; 
; half period == 104 commands
			MOVLW	.10-1
			MOVWF	temp
RS232_Delay01:
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			NOP		; 1
			DECFSZ	temp,f	; 3
			GOTO	RS232_Delay01	;
			NOP		;

;			GOTO	$+1
;			GOTO	$+1

;			GOTO	$+1
			GOTO	$+1
			RETURN

;--------------------------------------------------------------------
RS232_Delay2R:
			CALL	DelayN08
;--------------------------------------------------------------------
RS232_Delay2:
; delay half pariod of required frequency
; for 9.216MHz resonator and 9600 bits/sec
; 1 command=.434027778 mks
; Period T=1000000/9600=104.166mks or 208 commands
#if CLOCK==D'8000000'
; OK
#else
	Error "Different Clock Speed"
#endif
; period == 208 commands ; 230-32 here (including CALL)
			MOVLW	D'19'	;.22-3
			MOVWF	temp
RS232_Delay2_01:
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			GOTO	$+1	; 2
			NOP		; 1
			DECFSZ	temp,f	; 3
			GOTO	RS232_Delay2_01	;
			NOP		;

;-2			GOTO	$+1
			GOTO	$+1
			RETURN

;--------------------------------------------------------------------
DelayN08:
			GOTO	$+1
			GOTO	$+1
			RETURN

;--------------------------------------------------------------------
IntHandle:
; Disable Interrupts
			BCF	INTCON,GIE	; Disable all interrupts

; Keep WREG and STATUS register
			MOVWF	KeepW
			MOVF	STATUS,w
			MOVWF	KeepSTATUS
; turn off all power outputs
			MOVLW	((1<<_OUT0)|(1<<_OUT1)|(1<<_OUT2)|(1<<_OUT3)|(1<<_OUT4)|(1<<_OUT5)|(1<<_OUT6))^0xFF
			ANDWF	RAMportB,f
			MOVF	RAMportB,w
			MOVWF	PORTB
; turn off the LEDs
			BCF	RAMportA,_GreenLED
			BCF	RAMportA,_RedLED
			MOVF	RAMportA,w
			MOVWF	PORTA

			CALL	GetPowerLevels
; set interrupt complete flag
			BSF 	Flag,_IntComplete
; clear all interrupt flags
			CLRF	INTCON
; restore registers
			MOVF	KeepSTATUS,w
			MOVWF	STATUS
			SWAPF	KeepW,f		; restore WREG
			SWAPF	KeepW,w
			RETFIE

;--------------------------------------------------------------------
EnableInterrupts:
; preload TMR0
			MOVLW	0xFF
			MOVWF	TMR0
; enable TMR0 interrupt overflow
			MOVLW	(1<<GIE)|(1<<T0IE)
			MOVWF	INTCON
			RETURN

;--------------------------------------------------------------------
GetTimingValue:
			MOVWF	Offset
			SUBLW	D'100'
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
			RETLW	_MaxPWM_Value
; Values in 40mks intervals
TimingTable:
#if 1
; for 54mks timing
			RETLW	D'01'	; 100%
			RETLW	D'12'
			RETLW	D'17'
			RETLW	D'21'
			RETLW	D'24'
			RETLW	D'27'
			RETLW	D'29'
			RETLW	D'32'
			RETLW	D'34'
			RETLW	D'36'

			RETLW	D'38'	; 90%
			RETLW	D'40'
			RETLW	D'42'
			RETLW	D'43'
			RETLW	D'45'
			RETLW	D'47'
			RETLW	D'49'
			RETLW	D'50'
			RETLW	D'52'
			RETLW	D'53'

			RETLW	D'55'	; 80%
			RETLW	D'56'
			RETLW	D'58'
			RETLW	D'59'
			RETLW	D'60'
			RETLW	D'62'
			RETLW	D'63'
			RETLW	D'64'
			RETLW	D'66'
			RETLW	D'67'

			RETLW	D'68'	; 70%
			RETLW	D'70'
			RETLW	D'71'
			RETLW	D'72'
			RETLW	D'73'
			RETLW	D'75'
			RETLW	D'76'
			RETLW	D'77'
			RETLW	D'78'
			RETLW	D'80'

			RETLW	D'81'	; 60%
			RETLW	D'82'
			RETLW	D'83'
			RETLW	D'84'
			RETLW	D'86'
			RETLW	D'87'
			RETLW	D'88'
			RETLW	D'89'
			RETLW	D'90'
			RETLW	D'91'

			RETLW	D'93'	; 50%
			RETLW	D'94'
			RETLW	D'95'
			RETLW	D'96'
			RETLW	D'97'
			RETLW	D'98'
			RETLW	D'100'
			RETLW	D'101'
			RETLW	D'102'
			RETLW	D'103'

			RETLW	D'104'	; 40%
			RETLW	D'106'
			RETLW	D'107'
			RETLW	D'108'
			RETLW	D'109'
			RETLW	D'111'
			RETLW	D'112'
			RETLW	D'113'
			RETLW	D'114'
			RETLW	D'116'

			RETLW	D'117'	; 30%
			RETLW	D'118'
			RETLW	D'119'
			RETLW	D'121'
			RETLW	D'122'
			RETLW	D'123'
			RETLW	D'125'
			RETLW	D'126'
			RETLW	D'128'
			RETLW	D'129'

			RETLW	D'131'	; 20%
			RETLW	D'132'
			RETLW	D'134'
			RETLW	D'135'
			RETLW	D'137'
			RETLW	D'138'
			RETLW	D'140'
			RETLW	D'142'
			RETLW	D'143'
			RETLW	D'145'

			RETLW	D'147'	; 10%
			RETLW	D'149'
			RETLW	D'151'
			RETLW	D'154'
			RETLW	D'156'
			RETLW	D'159'
			RETLW	D'161'
_MaxPWM_Value		EQU	D'185'
_ZeroPowerTimingValue	EQU	_MaxPWM_Value
			RETLW	_MaxPWM_Value ; D'165' ; 3%
			RETLW	_MaxPWM_Value ; D'168' ; 2%
			RETLW	_MaxPWM_Value ; D'173' ; 1%
			RETLW	_MaxPWM_Value	; D'185' 0%
#endif
#if 0
; for 40mks timing
_ZeroPowerTimingValue	EQU	0x01
			RETLW	_ZeroPowerTimingValue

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
			RETLW	.250	;.234
_MaxPWM_Value		EQU	.250
			RETLW	_MaxPWM_Value
#endif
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
#if PIC16F628
; turn off comparators
			MOVLW	(1<<CM0)|(1<<CM1)|(1<<CM2)
			MOVWF	CMCON
#endif
			CLRF	PORTA		; turn off everything
			CLRF	PORTB		;
; Set Bank 1 (80h -ffh)
			BSF	STATUS,RP0
			MOVLW	_Init_A
			MOVWF	PORTA	; TRISA		;Set data direction for Port_A
			MOVLW	_Init_B
			MOVWF	PORTB	; TRISB		;Set data direction for Port_B
			BCF	STATUS,RP0
			CLRF	RAMportA
			CLRF	RAMportA
; set interrupt values
			CLRF	INTCON
			CLRWDT
			BSF	STATUS,RP0
; set TMR0 clock source to RA4/T0CKI
			MOVLW	(1<<NOT_RBPU)|(1<<PSA)|(1<<PS2)|(1<<PS1)|(1<<PS0)|(1<<T0CS)|(1<<T0SE)
			MOVWF	OPTION_REG
			BCF	STATUS,RP0

			MOVLW	LOW	_FlashCounter
			MOVWF	FlashCounterL
			MOVLW	HIGH	_FlashCounter
			MOVWF	FlashCounterH

			RETURN

;--------------------------------------------------------------------
CriticalError:
; Disable interrupts
CriticalErrorI:
			CLRF	INTCON
			MOVF	INTCON,f
			BTFSS	STATUS,Z
			GOTO	CriticalErrorI
; turn off everything
			MOVLW	((1<<_OUT0)|(1<<_OUT1)|(1<<_OUT2)|(1<<_OUT3)|(1<<_OUT4)|(1<<_OUT5)|(1<<_OUT6))^0xFF
			ANDWF	RAMportB,f
			MOVF	RAMportB,w
			MOVWF	PORTB

			CLRWDT
; LED flashing
			DECFSZ	FlashCounterL,f
			MOVLW	0xFF
			SUBWF	FlashCounterL,w
			BTFSS	STATUS,Z
			GOTO	CriticalError01
			DECF	FlashCounterH,f
			MOVLW	0xFF
			SUBWF	FlashCounterH,w
			BTFSS	STATUS,Z
			GOTO	CriticalError02
; reload counter
			MOVLW	LOW	_ErrorFlashCounter
			MOVWF	FlashCounterL
			MOVLW	HIGH	_ErrorFlashCounter
			MOVWF	FlashCounterH
; update LED
			MOVLW	(1<<_GreenLED)|(1<<_RedLED)
			XORWF	RAMportA,f
			MOVF	RAMportA,w
			MOVWF	PORTA
			GOTO	CriticalError03
CriticalError01:
			GOTO	$+1
			GOTO	$+1
			NOP
CriticalError02:
			NOP
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
CriticalError03:

			GOTO	CriticalError

;--------------------------------------------------------------------
Delay10ms:
			CALL	Delay1ms
			CALL	Delay1ms
			CALL	Delay1ms
			CALL	Delay1ms
			CALL	Delay1ms
			CALL	Delay1ms
			CALL	Delay1ms
			CALL	Delay1ms
			CALL	Delay1ms
			GOTO	Delay1ms

;--------------------------------------------------------------------
Delay1ms:
#if CLOCK==D'8000000'
; 2000 cycles
			MOVLW	D'199'
			MOVWF	DelayVal01
Delay1ms1:
			CLRWDT
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			DECFSZ	DelayVal01,f
			GOTO	Delay1ms1	; *10
			NOP

			GOTO	$+1
			GOTO	$+1
#else
	ERROR	"Need corrections"
#endif
			RETURN

#if 0
;--------------------------------------------------------------------
; send char to serial port
SendChar:
; software implemented serial communications
			MOVWF	TempChar	; remember value
; assume that TX is 1 initially

; Send 'Start' bit
			ANDLW	0x00
			CALL	TX_Out_

			MOVLW	0x01
			ANDWF	TempChar,w
			CALL	TX_Out_
			MOVLW	0x02
			ANDWF	TempChar,w
			CALL	TX_Out_
			MOVLW	0x04
			ANDWF	TempChar,w
			CALL	TX_Out_
			MOVLW	0x08
			ANDWF	TempChar,w
			CALL	TX_Out_
			MOVLW	0x10
			ANDWF	TempChar,w
			CALL	TX_Out_
			MOVLW	0x20
			ANDWF	TempChar,w
			CALL	TX_Out_
			MOVLW	0x40
			ANDWF	TempChar,w
			CALL	TX_Out_
			MOVLW	0x80
			ANDWF	TempChar,w
			CALL	TX_Out_

; Send 'Stop' bit
			CLRW
			ADDLW	0x01
			CALL	TX_Out_
; set TX back to 1
			MOVF	TempChar,w
			RETURN

;--------------------------------------------------------------------
TX_Out_:
#if T_TX_INVERTED
			BTFSC	STATUS,Z		; *
#else
			BTFSS	STATUS,Z		; *
#endif
			GOTO	TX_OUT01_
			NOP
			BCF	RAMportA,_TX1
			MOVF	RAMportA,w
			MOVWF	PORTA
			GOTO	RS232_Delay2
TX_OUT01_:		
			BSF	RAMportA,_TX1
			MOVF	RAMportA,w
			MOVWF	PORTA
			GOTO	RS232_Delay2
#endif


;--------------------------------------------------------------------
; startup delay 200ms
StartupDelay:
			MOVLW	D'20'
			MOVWF	Offset
StartupDelay01:
			CALL	Delay10ms
			DECFSZ	Offset,f
			GOTO	StartupDelay01
			RETURN

			END

