;--------------------------------------------------------------------
; Internal EEPROM configuration parameters
; Date: 
;--------------------------------------------------------------------
#if PIC18F46K22
; 0x0000..0x03FF
#endif
;--------------------------------------------------------------------
_EEi_ChecksumValue              EQU     0x5AA5

_EEi_Checksum                   EQU     0x0000  ; word
_EEi_LastError                  EQU     0x0002

_EEi_LAST_ERROR			EQU     _EEi_LastError

_EEi_Language			EQU     0x0003	; byte

;--------------------------------------------------------------------
_EEi_UT_DataPointer	        EQU     0x0005	; to increase EEPROM lifetime [byte]

; UpTime Limit
_EEi_MaxUpTime			EQU     0x0006	; word (HIGH, LOW)


_EEi_CurrentKeyNumber		EQU	0x0008	; byte [BCD]

;--------------------------------------------------------------------
; E_Resource area - do not modify these values
_EEi_MinutesRel			EQU	0x0	; relative position
_EEi_SecondsRel			EQU	0x1	; relative position
_EEi_AmplitudeRel		EQU	0x2	; relative position
_EEi_FrequencyRel		EQU	0x3	; relative position

_EEi_DataAreaBegin		EQU	0x0010
_EEi_DataAreaEnd		EQU	0x00FF	;
_NumberOfProfiles		EQU	((_EEi_DataAreaEnd+1-_EEi_DataAreaBegin)/4)	; D'60' profiles

_DataAreaLengthInBytes		EQU	_EEi_DataAreaEnd+1-_EEi_DataAreaBegin
_DataAreaLengthInBlocks		EQU	_DataAreaLengthInBytes/4
;--------------------------------------------------------------------


;--------------------------------------------------------------------
; Uptime area - do not modify these values
_EEi_WriteCounterRel		EQU	0x0	; relative position
_EEi_NotUsedRel			EQU	0x1	; relative position	; not used
_EEi_UpTimeHoursH_Rel		EQU	0x2	; relative position
_EEi_UpTimeHoursL_Rel		EQU	0x3	; relative position
_EEi_UpTimeMinutesRel		EQU	0x4	; relative position
_EEi_UpTimeSecondsRel		EQU	0x5	; relative position

_EEi_UT_DataAreaBegin		EQU	0x0110
_EEi_UT_DataAreaEnd		EQU	0x01FF	;
_NumberOfUT_Profiles		EQU	((_EEi_DataAreaEnd+1-_EEi_DataAreaBegin)/6)	; D'40' profiles

_UT_DataAreaLengthInBytes		EQU	_EEi_UT_DataAreaEnd+1-_EEi_UT_DataAreaBegin
_UT_DataAreaLengthInBlocks		EQU	_UT_DataAreaLengthInBytes/6
;--------------------------------------------------------------------
