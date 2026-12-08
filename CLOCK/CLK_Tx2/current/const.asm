;--------------------------------------------------------------------
_ShowTimeInterval       EQU     D'5'
_ShowT1_Interval        EQU     D'2'

;--------------------------------------------------------------------
; Error codes
_MainBranchError        EQU     0xE2
_ButtonProcBranchError  EQU     0xE3

_BCD_RangeError         EQU     0xE4
_BCD_OverflowError      EQU     0xE5

_DataOutOfRangeError    EQU     0xE6

;--------------------------------------------------------------------
_TrapError01            EQU     0xA1

;--------------------------------------------------------------------
_PCF_NoAckErrorR        EQU     0xE6
_PCF_NoAckErrorW        EQU     0xE7

;--------------------------------------------------------------------
_BrightnessValueOutOfRange	EQU	0xE8
