;### Date: Mar-29-1998 21:22 ###
	TITLE	"VOUT SYSTEM by Evgeny Derbenyov"
	LIST 	P=17C44
;
ALUSTA			EQU	04h	;+
;Definitions of ALUSTA flags		;+
C			EQU	00h	;+ carry bit
Z			EQU	02h	;+ zero bit
WREG			EQU	0Ah	; Working register
;Bank select register
BSR			EQU	0fh	;+
PCL			EQU	02h	;+
PCLATH			EQU	03h	;+

;in bank 0
Port_B			EQU	12h	;+
DDRB			EQU	11h	;+ Data direction register for Port_B
;in bank 1
Port_C			EQU	11h	;+
DDRC			EQU	10h	;+
;Port D and its bits
DDRD			EQU	12h	;+
Port_D			EQU	13h	;+

ToneBit0		EQU	1	;for tone generation [out]
LineState0		EQU	0	;Line state (voltage) [in]

;Do not change these two lines
w			EQU	0	;+ Accumulator
f			EQU	1	;+ File register

;Indirect data memory address pointer 0
FSR0			EQU	04h	;+
INDF0			EQU	01h	;+ Indirect memory access register (not a physical register)

;Definitions Of Constants (Do not change numbers because they're used in table addressing)
_Init			EQU	00h	;+
_WaitingForReceiverUp	EQU	01h	;+
_WaitingForPulse	EQU	02h	;+
_GotUpperLevel		EQU	03h	;+
_GotLowerLevel		EQU	04h	;+
_DigitOutOfRange	EQU	05h	;+
_TooManyDigitsError	EQU	06h	;+
_NumberIsDialed		EQU	07h	;+
_Confirmation		EQU	08h	;+
_WaitForEnableButton	EQU	09h	;+
_NumberOutOfRange	EQU	0Ah	;+
_Lockup			EQU	0Bh	;+

_DialToneCountCN	EQU	.60	;+ Number of program cycles for dialtone generating
_ConfirmToneCountCN	EQU	.20	;+
_MaxNumberOfDigits	EQU	02h	;+Maximum number of digits allowed in number

;Definitions of variables for each phone
;### Variables for one phone. Variables for other phones are from 40H,50H,60H,.. C0H
State			EQU	30h	;+
NumberOfDigitsEntered	EQU	31h	;+
Digit			EQU	32h	;+

ElapsedTimeL		EQU	33h	; Low byte of ElapsedTime Count
ElapsedTimeH		EQU	34h	; High byte of ElapsedTime Count
ElapsedTimeG		EQU	35h	; Third byte of ElapsedTime Count
TimeoutL		EQU	36h	; Low byte of Timeout value
TimeoutH		EQU	37h	; High byte of timeout value
TimeoutG		EQU	38h	; Third byte of timeout value

TonePulseTime		EQU	39h	; Number of program cycles for dialtone generating 
ToneCountCN		EQU	3Ah

Flag			EQU	3Ch	; Flag variable and its bits
_TonePresent		EQU	0	; bit 0
_CheckDigitTimeout	EQU	1	; bit 1
_FirstDigitIsOne	EQU	2	; bit 2
_LCD_HeartBeat		EQU	3	; bit 3
Number			EQU	3Dh	;buffer 3Dh..3Eh for 2 digits of number
;3Fh - reserved
;## Total occupied RAM space is 30h .. CFh for variables of 10 phones

Channel			EQU	20h	;+ select phone 00..09
LCD_tmp			EQU	21h	;+
LCD_TimerL		EQU	22h	;+ Low byte of Timer value
LCD_TimerH		EQU	23h	;+ High byte of timer value
LCD_TimerG		EQU	24h	;+ Third byte of timer value
LCD_DigitsCounter	EQU	25h	;+
Offset			EQU	26h	;+ offset for table lookups
LCD_DataBuf		EQU	0D0h	;+ LCD Data Buffer for 16 symbols [D0..DF]

;Definitions of port bits (for input)
;Line State signals: 0-low voltage, 1-high voltage
;Port_C
LS0		EQU	0
LS1		EQU	1
LS2		EQU	2
LS3		EQU	3
LS4		EQU	4
LS5		EQU	5
LS6		EQU	6
LS7		EQU	7
;Port_D
LS8		EQU	2
LS9		EQU	3

;Definitions of port bits (for output)
;Tone generation
;Port_B
Tone0			EQU	0
Tone1			EQU	1
Tone2			EQU	2
Tone3			EQU	3
Tone4			EQU	4
Tone5			EQU	5
Tone6			EQU	6
Tone7			EQU	7

;Port_D
Tone8			EQU	8
Tone9			EQU	9
LCD_Dat			EQU	4	;+
LCD_Clk			EQU	5	;+

;Bank select bits of STATUS register
PR0		EQU	5h
PR1		EQU	6h

		ORG	0000h
START:
		CLRF	DDRB,f		;+ Program Port_B for output
		MOVLW	0FFh		;+
		MOVWF	DDRC		;+ Program Port_C for input
		MOVLW	B'11001100'	;

		CALL	GlobalInit

;########### Main loop ###############
Begin:	
	MOVLW	0
B1:	MOVWF	Channel
	CALL	MemCopy
	CALL	Branch
	CALL	LCD_DisplayBuff
	INCF	Channel,f
	MOVFP	Channel,WREG
	SUBLW	9		;C=0 if (-)
	BTFSC	STATUS,Z
	GOTO	B1
	GOTO	Begin

MemCopy:
	RETURN

;################# Branch - go to specified state ##############
Branch:
		MOVLW	0Bh+1
		SUBWF	State,w			;W:=State-nn
		BTFSC	STATUS,C
		GOTO	BranchError		;C=0 if (-)
		MOVF	State,w
		MOVWF	Offset

		MOVLW	LOW Branch_Table1		;
		ADDWF	Offset,1		; Offset is [00..10h]
		MOVLW	HIGH Branch_Table1
		BTFSC	STATUS,C
		ADDLW	1
		MOVWF	PCLAH
		MOVF	Offset,w		
		MOVWF	PCL			; load computed offset in PCL
Branch_Table1:

		GOTO	Init			;0
		GOTO	WaitingForReceiverUp	;1
		GOTO	WaitingForPulse		;2
		GOTO	GotUpperLevel		;3
		GOTO	GotLowerLevel		;4
		GOTO	DigitOutOfRange		;5
		GOTO	TooManyDigitsError	;6
		GOTO	NumberIsDialed		;7
		GOTO	Confirmation		;8
		GOTO	WaitForEnableButton	;9
		GOTO	NumberOutOfRange	;0Ah
		GOTO	Lockup			;0Bh
BranchError:		
;System error
;$$$ to be completed
		GOTO	BranchError

GlobalInit:
		RETURN

;###########################################################
Init:
;Initialization

		CLRF	Port_A
		CLRF	Port_B
		CLRF	LCD_TimerG
		CLRF	LCD_TimerH
		CLRF	LCD_TimerL
		BCF	Flag,_LCD_HeartBeat
;Fill LCD buffer with '-' (0eh)
		MOVLW	LCD_DataBuf
		MOVWF	FSR
		CLRF	LCD_DigitsCounter
FillNext:
		MOVLW	0Eh		;'-'
		MOVWF	INDF		;W:=[FSR]
		INCF	FSR,f
		INCF	LCD_DigitsCounter,1
		MOVF	LCD_DigitsCounter,w
		SUBLW	.16-1		; for 16 digits
		BTFSC	STATUS,C	;C=0 if (-)
		GOTO	FillNext

		CLRF	Number+0

Init1:
		CLRF	NumberOfDigitsEntered
		MOVLW	_WaitingForReceiverUp
		MOVWF	State
		BSF	Flag,_TonePresent
		MOVLW	_DialToneCountCN
		MOVWF	ToneCountCN

		CALL	ClearElapsedTime
;Set Timeout value
		CLRF	TimeoutG
		MOVLW	20h
		MOVWF	TimeoutH
		MOVLW	00h
		MOVWF	TimeoutL
		RETURN

;################# Get Line Status ##########################
;# On exit
;# 		Z flag =0 - Receiver Is Down (High voltage)
;# 		Z flag =1 - Receiver Is Up (Low voltage)
GetLineStatus:
		BTFSS	Port_A,LineState0
		GOTO	ReceiverIsUp
		MOVLW	1
		IORLW	0
		RETURN
ReceiverIsUp:
		CLRW
		RETURN
;############################################################

ToneGen:
		 BTFSS	Flag,_TonePresent
		 GOTO	SkipTone
;Generating Tone 
		 INCF	TonePulseTime,f
		 MOVF	TonePulseTime,w
		 SUBWF	ToneCountCN,w	;CN-W=>W
		 BTFSC	STATUS,C
		 GOTO	SkipTone
;In ToneCount>TonePulseTime then we're here
		 CLRF	TonePulseTime
;generate dialtone
		BTFSS	Port_A,ToneBit0
		GOTO	SetToneBit
		BCF	Port_A,ToneBit0
		GOTO	TG1
SetToneBit:	BSF	Port_A,ToneBit0
SkipTone:
TG1:
		RETURN

WaitingForReceiverUp:
 		CALL	GetLineStatus
		BTFSS	STATUS,Z
		GOTO	WaitingForReceiverUp1
;Receiver is Up if CPU goes here
		MOVLW	_WaitingForPulse
		MOVWF	State
		CLRF	TonePulseTime
WaitingForReceiverUp1:
		RETURN

WaitingForPulse:
		CALL	ToneGen
		CALL 	GetLineStatus
		BTFSC	STATUS,Z
		GOTO	WaitingForPulse1
;if high voltage (got a pulse)
; clear dialtone low output level
		BCF	Port_A,ToneBit0

		MOVLW	_GotUpperLevel
		MOVWF	State
		BCF	Flag,_TonePresent
		CLRF	Digit
		CALL	ClearElapsedTime
		
WaitingForPulse1:
		RETURN

GotUpperLevel:
;Increment ElapsedTime
		CALL	IncElapsedTime
		CALL 	GetLineStatus
		BTFSS	STATUS,Z
		GOTO	GotUpperLevel1
;if low voltage
		MOVLW	_GotLowerLevel
		MOVWF	State
		CALL	ClearElapsedTime
		BSF	Flag,_CheckDigitTimeout

		INCF	Digit,f
		MOVF	Digit,w
		SUBLW	0Ah		;W:=0Ah-W ;C=0 if (-)

		BTFSC	STATUS,C
		GOTO	GotUpperLevel1
;If > 10 pulses then error (too many pulses counted)
		MOVLW	_DigitOutOfRange
		MOVWF	State
		GOTO	GUL
GotUpperLevel1:
		CALL	TimeoutCheck
		IORLW	0
		BTFSS	STATUS,Z
		GOTO	GUL
;In ElapsedTime>Timeout then we're here
;Hang up
;if buffer not empty then halt (dialing finished)
		MOVF	LCD_DataBuf+0,w
		SUBLW	0Eh	;'-'
		BTFSC	STATUS,Z
		GOTO	GUL0
		MOVLW	_Lockup
		MOVWF	State
		RETURN
GUL0:
		BCF	Flag,_TonePresent
		MOVLW	_Init		;Go to the beginning
		MOVWF	State
GUL:
		RETURN

GotLowerLevel:
;Increment ElapsedTime
		CALL	IncElapsedTime

		MOVLW	3		;Set timeout for about 5 sec.
		MOVWF	TimeoutG
		CALL	TimeoutCheck
		IORLW	0
		BTFSS	STATUS,Z
		GOTO	GL1

;In ElapsedTime>Number Timeout then we're here
		CLRF	TimeoutG
		MOVF	NumberOfDigitsEntered,w
		SUBLW	1
		BTFSS	STATUS,Z
		GOTO	Conti1
		BTFSS	Flag,_FirstDigitIsOne
		GOTO	Conti1
;Dialed is '1' and number timeout expired

Conti1:
		MOVLW	1
		MOVWF	Digit
		MOVLW	_NumberIsDialed
		MOVWF	State

		MOVLW	1			;#
		MOVWF	TimeoutG		;#
		CLRF	TimeoutH		;#
		CLRF	TimeoutL		;#
		GOTO	GLR		

GL1:
		CLRF	TimeoutG
		BTFSS	Flag,_CheckDigitTimeout
		GOTO	GL2
		CALL	TimeoutCheck
		IORLW	0
		BTFSS	STATUS,Z
		GOTO	GL2

;If ElapsedTime>Digit Timeout Value then we're here (Current digit is dialed)
		MOVF	NumberOfDigitsEntered,w	;0 if first
		BTFSS	STATUS,Z
		GOTO	Second1
;If first digit
; if first digit=1 then wait for second digit (0)
		MOVF	Digit,w
		SUBLW	1
		BTFSC	STATUS,Z
		GOTO	Second	;if first digit=1, wait for second one
;Finish dialing (0,2..9) of first (and the only) digit
		MOVF	Digit,w
		SUBLW	.10	;Check for '0'
		BTFSS	STATUS,Z
		GOTO	Findl1
		CLRF	Digit		
Findl1:
		MOVLW	Number
		MOVWF	FSR
		MOVF	Digit,w
		MOVWF	INDF		;(FSR):=Digit
		INCF	NumberOfDigitsEntered,f
		MOVLW	_NumberIsDialed
		MOVWF	State
		GOTO	GLR

NumOutOfRange:
		MOVLW	_NumberOutOfRange
		MOVWF	State
		GOTO	GLR

Second:
;first digit is '1'
		BSF	Flag,_FirstDigitIsOne
Second1:
		MOVF	NumberOfDigitsEntered,w	;1 if second digit
		SUBLW	1
		BTFSS	STATUS,Z
		GOTO	Continue1

		MOVF	Digit,w
		SUBLW	0Ah
		BTFSS	STATUS,Z
		GOTO	NumOutOfRange
;Second digit dialed is '0'		
		MOVLW	0Ah	;number '10'
		MOVWF	Digit

		MOVLW	Number
		MOVWF	FSR
		MOVF	Digit,w
		MOVWF	INDF		;(FSR):=Digit
		MOVLW	_NumberIsDialed
		MOVWF	State
		GOTO	GLR

Continue1:
		BCF	Flag,_CheckDigitTimeout
		MOVLW	Number
		MOVWF	FSR
		MOVF	NumberOfDigitsEntered,w
		ADDWF	FSR,f
		MOVF	Digit,w
		MOVWF	INDF		;(FSR):=Digit
		CLRF	Digit		;Clear Counter for new digit
;for debugging
;Increment NumberOfDigitsEntered
		INCF	NumberOfDigitsEntered,f
		MOVF	NumberOfDigitsEntered,w
		SUBLW	_MaxNumberOfDigits	;MaxNumberOfDigits-NumberOfDigitsEntered
		BTFSC	STATUS,C
		GOTO	GL2
;In NumberOfDigitsEntered>_MaxNumberOfDigits then we're here
		MOVLW	_TooManyDigitsError
		MOVWF	State
		CALL	ClearElapsedTime	;#
		MOVLW	1			;#
		MOVWF	TimeoutG		;#
		CLRF	TimeoutH		;#
		CLRF	TimeoutL		;#
		GOTO	GLR
GL2:
 		CALL	GetLineStatus
		BTFSC	STATUS,Z
		GOTO	GL3
;if high voltage

		MOVLW	_GotUpperLevel
		MOVWF	State
		CALL	ClearElapsedTime
GL3:
GLR:
		RETURN

DigitOutOfRange:
		CALL 	GetLineStatus
		BTFSC	STATUS,Z
		RETURN
;if hang up then change state here
		MOVLW	_Init		;Go to the beginning
		MOVWF	State
		RETURN

Confirmation:
		CALL	ToneGen
		CALL	IncElapsedTime
		CALL	TimeoutCheck
		IORLW	0
		BTFSS	STATUS,Z
		RETURN
; if timeout of confirmation signal expired then disable signal
		BCF	Flag,_TonePresent
		MOVLW	_WaitForEnableButton
		MOVWF	State
		RETURN
Lockup:
;Do nothing - waiting for reset
		RETURN

WaitForEnableButton:
; Wait for enable signal by operator
;$$$ to be completed
;		CALL 	GetLineStatus
;		BTFSC	STATUS,Z
;		GOTO	WFE1
;if hang up then change state to Lockup
;		MOVLW	_Lockup
;		MOVWF	State
;		RETURN
;WFE1:		
		CLRF	NumberOfDigitsEntered
		MOVLW	_WaitingForPulse
		MOVWF	State
		BSF	Flag,_TonePresent
		MOVLW	_DialToneCountCN
		MOVWF	ToneCountCN

		CALL	ClearElapsedTime
;Set Timeout value
		CLRF	TimeoutG
		MOVLW	20h
		MOVWF	TimeoutH
		MOVLW	00h
		MOVWF	TimeoutL
		RETURN
			
NumberOutOfRange:
		CALL 	GetLineStatus
		BTFSC	STATUS,Z
		RETURN
;if hang up
;Change state here
		MOVLW	_Init		;Go to the beginning
		MOVWF	State
		RETURN

TooManyDigitsError:
		CALL	IncElapsedTime
		CALL	TimeoutCheck
		IORLW	0
		BTFSS	STATUS,Z
		RETURN
		CALL	ClearElapsedTime
		CALL 	GetLineStatus
		BTFSC	STATUS,Z
		RETURN
;if hang up then change state here
		MOVLW	_Init		;Go to the beginning
		MOVWF	State
		RETURN


;################# NumberIsDialed ##########################
NumberIsDialed:
		MOVLW	_Confirmation
		MOVWF	State
		BSF	Flag,_TonePresent
		MOVLW	_ConfirmToneCountCN
		MOVWF	ToneCountCN
		MOVLW	1
		MOVWF	TimeoutG
		CLRF	TimeoutH
		CLRF	TimeoutL
		CALL	ClearElapsedTime
;Put number to LCD buffer
		MOVF	Number+0,w
		MOVWF	LCD_DataBuf
		RETURN

;############## Clear Elapsed Time ###########################
ClearElapsedTime:
		CLRF	ElapsedTimeL
		CLRF	ElapsedTimeH
		CLRF	ElapsedTimeG
		RETURN

;############## Increment Elapsed Time ###########################
IncElapsedTime:
		INCFSZ	ElapsedTimeL,f
		GOTO	IE0
		INCFSZ	ElapsedTimeH,f
		GOTO	IE0
		INCF	ElapsedTimeG,f
IE0:
		RETURN

;############## Timeout Check ###########################
TimeoutCheck:
;Compare ElapsedTime And specified Time
;Compare highest bytes
		MOVF	TimeoutG,w		;
		SUBWF	ElapsedTimeG,w		;W:=ElapsedTimeG-nn
		BTFSS	STATUS,C
		GOTO	TE_Exit			;C=0 if (-) ElapsedTimeH<SpecifiedTimeH
		BTFSS	STATUS,Z
		GOTO	Timeout			;ElapsedTimeH>SpecifiedTimeH
;Compare higher bytes
		MOVF	TimeoutH,w		;
		SUBWF	ElapsedTimeH,w		;W:=ElapsedTimeH-nn
		BTFSS	STATUS,C
		GOTO	TE_Exit			;C=0 if (-) ElapsedTimeH<SpecifiedTimeH
		BTFSS	STATUS,Z
		GOTO	Timeout			;ElapsedTimeH>SpecifiedTimeH
CompareL:
;Compare lower bytes
		MOVF	TimeoutL,w		;
		SUBWF	ElapsedTimeL,w		;W:=ElapsedTimeL-nn
		BTFSS	STATUS,C		;C=0 of (-) ElapsedTimeL<SpecifiedTimeL
		GOTO	TE_Exit
;If ElapsedTime>Timeout Value then we're here
Timeout:
		RETLW	0			; Timeout has been reached
TE_Exit:
		RETLW	1			; Timeout hasn't been reached
		RETURN

;################## LCD ######################
; 5-bit mode for HT1616 LCD

LCD_DisplayBuff:	
;Check for timeout (Display is updated only when timeout expired)		
		INCF	LCD_TimerL,1
		BTFSS	STATUS,Z
		GOTO	Ret_LCD_Disp
		INCF	LCD_TimerH,1
		BTFSS	STATUS,Z
		GOTO	Ret_LCD_Disp
		INCF	LCD_TimerG,1
		MOVLW	.1		;Number of seconds (appx)
		SUBWF	LCD_TimerG,w	;C=0 if (-)
		BTFSS	STATUS,Z
		GOTO	Ret_LCD_Disp
;Check for Heartbeat flag '-'
		BTFSS	Flag,_LCD_HeartBeat
		GOTO	ResetHeartBeat
;if HeartBeat flag is set
		BCF	Flag,_LCD_HeartBeat
		MOVLW	0Eh	;'-'
		GOTO	HBContinue
ResetHeartBeat:
		BSF	Flag,_LCD_HeartBeat
		MOVLW	0Dh	;' '
HBContinue:
		MOVWF	LCD_DataBuf+.15		
;Clear LCD timer
		CLRF	LCD_TimerL
		CLRF	LCD_TimerH
		CLRF	LCD_TimerG
		CLRF	LCD_DigitsCounter
		MOVLW	LCD_DataBuf
		MOVWF	FSR
LCD_NextDigit:
		MOVF	INDF,w		;W:=[FSR]
		MOVWF	LCD_tmp
		CALL	LCD_DisplayDigit
		INCF	FSR,f
		INCF	LCD_DigitsCounter,f
		MOVF	LCD_DigitsCounter,w
		SUBLW	.16-1		; for 16 digits
		BTFSC	STATUS,C	;C=0 if (-)
		GOTO	LCD_NextDigit		

Ret_LCD_Disp:		
		RETURN

;Display current digit (displayed on the left; all other are shifted to the right)
LCD_DisplayDigit:
		MOVF	LCD_tmp,w
		SUBLW	0Fh			;W:=0Fh-nn
		BTFSS	STATUS,C
		GOTO	LCDerror		;C=0 if (-)
		MOVF	LCD_tmp,w
LCDok1:
		MOVWF	Offset
		CALL	LCD1
		MOVWF	LCD_tmp
		CALL	LCD_OutDigit
		RETURN	
LCDerror:	MOVLW	.10
		GOTO	LCDok1
LCD1:
		MOVLW	LOW LCD_Table1		;
		ADDWF	Offset,1		; Offset is [00..10h]
		MOVLW	HIGH LCD_Table1
		BTFSC	STATUS,C
		ADDLW	1
		MOVWF	PCLAH
		MOVF	Offset,w		
		MOVWF	PCL			; load computed offset in PCL
LCD_Table1:
		RETLW	B'00001010'		;0	00
		RETLW	B'00000001'		;1	01
		RETLW	B'00000010'		;2	02
		RETLW	B'00000011'		;3	03
		RETLW	B'00000100'		;4	04
		RETLW	B'00000101'		;5	05
		RETLW	B'00000110'		;6	06
		RETLW	B'00000111'		;7	07
		RETLW	B'00001000'		;8	08
		RETLW	B'00001001'		;9	09
		RETLW	B'00010000'		;A	0A
		RETLW	B'00010001'		;b	0B
		RETLW	B'00010100'		;E	0C
		RETLW	B'00000000'		;' '	0D
		RETLW	B'00001111'		;'-'	0E
		RETLW	B'00001111'		;'-'	0F
		RETLW	B'00011100'		;'U'	10
;#####################################################	
		
LCD_OutDigit:
		RLF	LCD_tmp,f
		RLF	LCD_tmp,f
		RLF	LCD_tmp,f
OutDigit_:
		CALL	RiseDat
		CALL	RiseClk
		RLF	LCD_tmp,1
		BTFSS	STATUS,C
		 CALL	DownDat
		CALL	DownClk
		CALL	RiseDat
		CALL	RiseClk
		RLF	LCD_tmp,1
		BTFSS	STATUS,C
		 CALL	DownDat
		CALL	DownClk
		CALL	RiseDat
		CALL	RiseClk
		RLF	LCD_tmp,1
		BTFSS	STATUS,C
		 CALL	DownDat
		CALL	DownClk
		CALL	RiseDat
		CALL	RiseClk
		RLF	LCD_tmp,1
		BTFSS	STATUS,C
		 CALL	DownDat
		CALL	DownClk
		CALL	RiseDat
		CALL	RiseClk
		RLF	LCD_tmp,1
		BTFSS	STATUS,C
		 CALL	DownDat
		CALL	DownClk

		CALL	DownDat
		RETURN

RiseDat:	BSF	Port_B, LCD_Dat
		GOTO	LCD_SyncDelay

RiseClk:	BSF	Port_B, LCD_Clk
		GOTO	LCD_SyncDelay

DownDat		BCF	Port_B, LCD_Dat
		GOTO	LCD_SyncDelay

DownClk		BCF	Port_B, LCD_Clk
		GOTO	LCD_SyncDelay
LCD_SyncDelay:
		MOVLW	6		;Minimum allowed is 6 (for 8MHz resonator)
		MOVWF	Offset
LCD_Dly:	
		DECFSZ	Offset,1
		GOTO	LCD_Dly
		RETURN
;TestDelay:
;		MOVLW	0ffh
;		MOVWF	ElapsedTimeL
;		MOVWF	ElapsedTimeH
;TD1:
;		DECFSZ	ElapsedTimeL,1
;		GOTO	TD1
;		DECFSZ	ElapsedTimeH,1
;		GOTO	TD1
;		RETURN

		END

