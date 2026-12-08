;--------------------------------------------------------------------
; Internal EEPROM configuration parameters
; Date: 
;--------------------------------------------------------------------
#if PIC18F452
; 0x0000..0x00FF
#endif
;--------------------------------------------------------------------
_EEi_ChecksumValue              EQU     0x5AA5

_EEi_Checksum                   EQU     0x0000  ; word
_EEi_LastError                  EQU     0x0002

_EEi_TimingArea                 EQU     0x0010  ;
_EEi_TimingAreaEnd              EQU     0x002F  ;
_EE_TimingAreaSize		EQU	_EEi_TimingAreaEnd-_EEi_TimingArea+1

_EEi_LAST_ERROR			EQU     _EEi_LastError

