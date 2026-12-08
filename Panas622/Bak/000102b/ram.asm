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

; 30h .. 5Ch reserved for Caller ID

MaxNumber		EQU	05	; for 2 numbers (00,01)
NumbersArea		EQU	5Dh

;			EQU	5Dh	; number 00
;			EQU	5Eh
;			EQU	6Fh
;			EQU	60h

;			EQU	61h	; number 01
;			EQU	62h
;			EQU	63h
;			EQU	64h

;			EQU	65h	; number 02
;			EQU	66h
;			EQU	67h
;			EQU	68h

;			EQU	69h	; number 03
;			EQU	6Ah
;			EQU	6Bh
;			EQU	6Ch

;			EQU	6Dh	; number 04
;			EQU	6Eh
;			EQU	6Fh
;			EQU	70h

;			EQU	71h	; number 05
;			EQU	72h
;			EQU	73h
;			EQU	74h
NumbersAreaEnd		EQU	74h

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

	CBLOCK 30h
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
	ENDC	; 30h+2Ch=5Ch




max		equ	fi1
maxptr		equ	fi2
curind		equ	fi3
max1ind		equ	fi4
max2ind		equ	fi5
wcdlcntr	equ	fi6


; ========================================================================

	

