#if PIC16F84
; PIC 16F84
; 0C..4F - register file
#else
; PIC 16C622A
; 20..7F - register file
#endif

#if PIC16F84
PrevPBX0		SET	0Ch
#else
PrevPBX0		SET	20h
#endif

#if PIC16F84
PrevPBX5		SET	0Dh
#else
PrevPBX5		SET	21h
#endif

#if PIC16F84
BitMask			SET	0Eh
#else
BitMask			SET	22h
#endif

#if PIC16F84
TimeCounter		SET	0Fh	; 
#else
TimeCounter		SET	23h	; 
#endif

#if PIC16F84
BitCounter		SET	10h	; 
#else
BitCounter		SET	24h	; 
#endif

#if PIC16F84
ByteCounter		SET	11h	;BitCounter
#else
ByteCounter		SET	25h	;BitCounter
#endif

#if PIC16F84
CurrentChar		SET	12h	;BitMask
#else
CurrentChar		SET	26h	;BitMask
#endif

#if PIC16F84
RAMportB		SET	13h	; equ CurrentChar
#else
RAMportB		SET	26h	; equ CurrentChar
#endif

#if PIC16F84
CycleCounter		SET	14h
#else
CycleCounter		SET	27h
#endif

#if PIC16F84
TimeCounter26		SET	15h
#else
TimeCounter26		SET	28h
#endif

#if PIC16F84
temp			SET	16h	; for local temp use
#else
temp			SET	29h	; for local temp use
#endif

#if PIC16F84
Flag			SET	17h
#else
Flag			SET	2Ah
#endif
; Flag Bits:
_CallerIDisOk		EQU	0
_Parity			EQU	1
_PhoneParityError	EQU	2
_PbxParityError		EQU	3
_OkToDisplay		EQU	4
_Confirmation		EQU	5
_EQ			EQU	6
_DeviceID_Check		EQU	7

#if PIC16F84
IntMask			SET	18h	; used by CollectData
#else
IntMask			SET	2Bh	; used by CollectData
#endif

#if PIC16F84
PinMask			SET	19h	; used by SendData
#else
PinMask			SET	2Ch	; used by SendData
#endif

#if PIC16F84
NumberOfCycles		SET	1Ah
#else
NumberOfCycles		SET	2Dh
#endif

#if PIC16F84
DeviceID		SET	1Bh
#else
DeviceID		SET	2Eh
#endif

#if PIC16F84
QueueLength		SET	1Ch
#else
QueueLength		SET	2Fh
#endif

#if PIC16F84
Timeout			SET	1Dh
#else
Timeout			SET	30h
#endif

#if PIC16F84
CurrentNumber		SET	1Eh
#else
CurrentNumber		SET	31h
#endif

#if PIC16F84
Flag1			SET	1Fh
#else
Flag1			SET	32h
#endif

_CallerID_Activated	EQU	.0
_ShowVersionInfo	EQU	.1

#if PIC16F84
RingTimeoutH		SET	20h
#else
RingTimeoutH		SET	33h
#endif

#if PIC16F84
RingTimeoutL		SET	21h
#else
RingTimeoutL		SET	34h
#endif

#if PIC16F84
RingCode		SET	22h
#else
RingCode		SET	35h
#endif

#if PIC16F84
Signature		SET	23h	; power-on signature
#else
Signature		SET	36h	; power-on signature
#endif

#if PIC16F84
;
NumbersArea0		SET	24h	; memory for 1 number
;			EQU	24h	; number 00
;			EQU	25h
;			EQU	26h
;			EQU	27h
NumbersArea0End		SET	27h
#else
NumbersArea0		SET	38h	; memory for 2 numbers
;			EQU	38h	; number 08
;			EQU	39h
;			EQU	3Ah
;			EQU	3Bh

;			EQU	3Ch	; number 09
;			EQU	3Dh
;			EQU	3Eh
;			EQU	3Fh
NumbersArea0End		SET	3Fh
#endif

#if PIC16F84
MaxNumber		SET	00h	; for 1 number
#else
MaxNumber		SET	09h	; for 8+2 numbers (00,01,..07, 08,09)
#endif

#if PIC16F84
;
NumbersArea		SET	28h
;			EQU	28h	; number 00
;			EQU	29h
;			EQU	2Ah
;			EQU	2Bh
NumbersAreaEnd		SET	2Bh
#else
NumbersArea		SET	20h	; in Bank 1 (!)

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
NumbersAreaEnd		SET	3Fh
#endif

#if PIC16F84
; nothing to do
#else
; 40h .. 6Bh reserved for Caller ID
; Data Buffer
#endif

#if PIC16F84
PhoneDataBuf		SET	2Ch	; for 19 bits (4 bytes required)
;			EQU	2Dh
;			EQU	2Eh
;			EQU	2Fh
PBXdataBuf		SET	30h	; for 47 bits (7 bytes required)
;			EQU	31h
;			EQU	32h
;			EQU	33h
;			EQU	34h
;			EQU	35h
;			EQU	36h
#else
PhoneDataBuf		SET	75h	; for 19 bits (4 bytes required)
;			EQU	76h
;			EQU	77h
;			EQU	78h
PBXdataBuf		SET	79h	; for 47 bits (7 bytes required)
;			EQU	7Ah
;			EQU	7Bh
;			EQU	7Ch
;			EQU	7Dh
;			EQU	7Eh
;			EQU	7Fh
#endif

;			EQU	70h..7fh ; 16x1 symbols

;=========================== RAM ====================================

#if PIC16F84
	CBLOCK 37h
;aonbuf
ab1, ab2, ab3, ab4, ab5, ab6, ab7, ab8
	ENDC
#else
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
;;LCD_tmp
	ENDC	; 40h+2Bh=6Bh

max		equ	fi1
maxptr		equ	fi2
curind		equ	fi3
max1ind		equ	fi4
max2ind		equ	fi5
wcdlcntr	equ	fi6
#endif

; ========================================================================

	

