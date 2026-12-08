;PIC 16C622A
;20..7F - register file
_RAM_BeginAddr		EQU	20h
_RAM_EndAddr		EQU	6fh	; RAM area before LCD data buffer

PrevPBX0		EQU	20h
PrevPBX5		EQU	21h

BitMask			EQU	22h
TimeCounter		EQU	23h	; 
BitCounter		EQU	24h	; 
ByteCounter		EQU	25h	;BitCounter

CurrentChar		EQU	26h	;BitMask
RAMportB		EQU	26h	; equ CurrentChar

CycleCounter		EQU	27h
TimeCounter26		EQU	28h
temp			EQU	29h	; for local temp use

Flag			EQU	2Ah
_CallerIDisOk		EQU	0
_Parity			EQU	1
_PhoneParityError	EQU	2
_PbxParityError		EQU	3
_OkToDisplay		EQU	4
_Confirmation		EQU	5
_EQ			EQU	6
_DeviceID_Check		EQU	7

IntMask			EQU	2Bh	; used by CollectData
PinMask			EQU	2Ch	; used by SendData

NumberOfCycles		EQU	2Dh

DeviceID		EQU	2Eh
QueueLength		EQU	2Fh
Timeout			EQU	30h
CurrentNumber		EQU	31h
Flag1			EQU	32h
_CallerID_Activated	EQU	.0

RingTimeoutH		EQU	33h
RingTimeoutL		EQU	34h
RingCode		EQU	35h

; 40h .. 6Ch reserved for Caller ID

NumbersArea0		EQU	38h	; memory for 2 numbers
;			EQU	38h	; number 08
;			EQU	39h
;			EQU	3Ah
;			EQU	3Bh

;			EQU	3Ch	; number 09
;			EQU	3Dh
;			EQU	3Eh
;			EQU	3Fh
NumbersArea0End		EQU	3Fh

; in Bank 1 (!)
MaxNumber		EQU	09h	; for 8+2 numbers (00,01,..07, 08,09)
NumbersArea		EQU	20h

;			EQU	20h	; number 00
;			EQU	21h
;			EQU	22h
;			EQU	23h

;			EQU	24h	; number 01
;			EQU	25h
;			EQU	26h
;			EQU	27h

;			EQU	28h	; number 02
;			EQU	29h
;			EQU	2Ah
;			EQU	2Bh

;			EQU	2Ch	; number 03
;			EQU	2Dh
;			EQU	2Eh
;			EQU	2Fh

;			EQU	30h	; number 04
;			EQU	31h
;			EQU	32h
;			EQU	33h

;			EQU	34h	; number 05
;			EQU	35h
;			EQU	36h
;			EQU	37h

;			EQU	38h	; number 06
;			EQU	39h
;			EQU	3Ah
;			EQU	3Bh

;			EQU	3Ch	; number 07
;			EQU	3Dh
;			EQU	3Eh
;			EQU	3Fh
NumbersAreaEnd		EQU	3Fh

; Data Buffer
PhoneDataBuf		EQU	75h	; for 19 bits (4 bytes required)
;			EQU	76h
;			EQU	77h
;			EQU	78h
PBXdataBuf		EQU	79h	; for 47 bits (7 bytes required)
;			EQU	7Ah
;			EQU	7Bh
;			EQU	7Ch
;			EQU	7Dh
;			EQU	7Eh
;			EQU	7Fh

; for data to be displayed on a telephone
;LCD_DataBuf		EQU	70h
;			EQU	70h..7fh ; 16x1 symbols

;=========================== RAM ====================================

	CBLOCK 40h
fi1
fi2
fi3
fi4
fi5
fi6
sin1
cos1
sin2
cos2
sin3
cos3
sin4
cos4
sin5
cos5
sin6
cos6

smfr
;;temp
smplcnt
tmrcnt
atmptcntr
dgtcntr
rqcnt
prev
curdgt
prevdgt
dtemp
dcntr
dlcntr1
dlcntr2
diaux
cbuf
aonbuf, ab1, ab2, ab3, ab4, ab5, ab6, ab7, ab8, ab9, ab10
LCD_tmp
	ENDC	; 40h+2Ch=6Ch




max		equ	fi1
maxptr		equ	fi2
curind		equ	fi3
max1ind		equ	fi4
max2ind		equ	fi5
wcdlcntr	equ	fi6


; ========================================================================

	

