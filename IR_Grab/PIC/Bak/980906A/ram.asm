;PIC 16F84
;0C..4F - register file

; Variables
RAMportA		EQU	0Ch	; Memory register for PortA
RAMportB		EQU	0Dh	; Memory register for PortA
RAMportTemp		EQU	0Eh	; temp register for WREG, used by Delay5ms,
temp			EQU	0Fh	; common temp var - used by display control procedures

;---- These variables reserved for PC communications -----
CommandReg		EQU	10h	;
DataInReg		EQU	11h	;
StatusReg		EQU	12h	;
DataOutReg		EQU	13h	;

LCDdataW		EQU	14h	; used by PutData2LED
LCDbyte			EQU	15h	; used by PutByte2LED
Counter			EQU	16h
PortBstatus		EQU	17h	; used by LCDbusyCheck
KeepPortAstatus		EQU	18h	; used by LCDbusyCheck
KeepPortBstatus		EQU	19h	; used by LCDbusyCheck

DDRAMaddr		EQU	1Ah	;

; Used by Win2LCD
InputCode		EQU	1Bh
Offset:			EQU	1Ch

; Used by DisplayGreetings
CharCounter		EQU	1Dh
Offset1:		EQU	1Eh

temp1			EQU	20h	; used by Delay5ms
temp2			EQU	21h	; used by Delay5ms
temp3			EQU	22h	; used by Delay100ms
temp4			EQU	23h	; used by Delay100ms
temp5			EQU	24h	; used by Delay1s
temp6			EQU	25h	; used by Delay1s
temp7			EQU	26h	; used by InKey
temp8			EQU	27h	; used by InKey
temp11			EQU	28h	; used by DisplayXXXmessage
temp12			EQU	29h	; used by RS232_PutChar1
KeyCode			EQU	2Ah	; used by InKey
KeySelMask		EQU	2Bh	; used by InKey
temp9			EQU	2Ch	; used by Beep
Freq			EQU	2Dh	; used by Beep
TempFreq		EQU	2Eh	; used by Beep
BeepLengthH		EQU	2Fh	; used by Beep
BeepLengthL		EQU	30h	; used by Beep
BCD_Result		EQU	31h	; used by Bin2BCD
BCD_temp		EQU	32h	; used by Bin2BCD
temp10			EQU	33h	; used by Bin2BCD
BCD_Value		EQU	34h
KeyTimeCount		EQU	35h	; used by ReadKey
ReadKeyCode		EQU	36h	; used by ReadKey
Flag			EQU	37h	; used by ReadKey and other Programs
_KeyPressed		EQU	0	; bit 0 - used by ReadKey
_EchoToPC		EQU	1	; bit 1 - LCD messages are echoed to PC

; if not zero then if LCD is busy then Red LED is On
_RedLEDmode		EQU	1	; bit 1 - used by LCDbusyCheck 

HighMessageAddr		EQU	38h	; used by DisplayMessage
LowMessageAddr		EQU	39h	; used by DisplayMessage
LEDflashCount		EQU	3Ah	; used by TestMenu

		CBLOCK	0x3A
			TxReg			; Transmit Data Holding/Shift Reg
			RxReg			; Rcv Data Holding Reg
                        RxTemp
			SerialStatus		; Txmt & Rev Status/Control Reg
			BitCount
			ExtraBitCount		; Parity & Stop Bit Count
			SaveWReg		; temp hold reg of WREG on INT
                        SaveStatus		; temp hold reg of STATUS Reg on INT
;                    	stemp1, stemp2
		ENDC

tmp1			EQU	42h		; used by Run_LCD_Command
;var2			EQU	46h

		CBLOCK	0x42
			TimeCounter0H
			TimeCounter0L
			TimeCounter1H
			TimeCounter1L
			TimeCounter2H
			TimeCounter2L
			TimeCounter3H
			TimeCounter3L
			TimeCounter4H
			TimeCounter4L
			TimeCounter5H
			TimeCounter5L
			TimeCounter6H
			TimeCounter6L
		ENDC
	TimeCounter5G	EQU	38h
;
