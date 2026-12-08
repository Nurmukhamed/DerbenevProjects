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
_EEi_EE_DataPointer	        EQU     0x0005	; to increase EEPROM lifetime
_EEi_EE_T_DataPointer	        EQU     0x0006	; to increase EEPROM lifetime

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
