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

_EEi_LAST_ERROR			EQU     _EEi_LastError

;--------------------------------------------------------------------
_EEi_EE_DataPointer	        EQU     0x0010	; to increase EEPROM lifetime
_EEi_EE_DataPointer1	        EQU     0x0011	; to increase EEPROM lifetime

;--------------------------------------------------------------------
; do not modify these values
_EEi_WriteCounterRel		EQU	0x0	; relative position
_EEi_E_ProcessNumberRel		EQU	0x1	; relative position
_EEi_E_TimerH_Rel		EQU	0x2	; relative position - Hours done (High)
_EEi_E_TimerL_Rel		EQU	0x3	; relative position - Hours done (Low)

_EEi_DataAreaBegin		EQU	0x0020
_EEi_DataAreaEnd		EQU	0x002F	;0x009F

_DataAreaLengthInBytes		EQU	_EEi_DataAreaEnd+1-_EEi_DataAreaBegin
_DataAreaLengthInBlocks		EQU	_DataAreaLengthInBytes/4

;--------------------------------------------------------------------
; Elapsed time (E) in 15-minutes intervals
_EEi_WriteCounter1_Rel		EQU	0x0	; relative position
_EEi_E_TimingCounterRel		EQU	0x1	; relative position
_EEi_DataArea2_Begin		EQU	0x00A0
_EEi_DataArea2_End		EQU	0x00DF	;0x009F
_DataArea2_LengthInBytes	EQU	_EEi_DataArea2_End+1-_EEi_DataArea2_Begin
_DataArea2_LengthInBlocks	EQU	_DataArea2_LengthInBytes/2

;--------------------------------------------------------------------
_EEi_SERIAL_BAUDRATE            EQU     0x00E0  ; string - 7 chars

_EEi_SERIAL_SPBRG_H             EQU     0x00F0  ; byte
_EEi_SERIAL_SPBRG_L             EQU     0x00F1  ; byte

_EEi_STATUS	                EQU     0x00F2	; byte
_EEi_STATUS_Length              EQU     D'1'

_EEi_E_TimeHours                EQU     0x00F3	; byte
_EEi_E_TimeHoursLength          EQU     D'1'

_EEi_E_TimeMinutes	        EQU     0x00F4	; byte
_EEi_E_TimeMinutesLength        EQU     D'1'

_EEi_E_CAS_TimeHours	        EQU     0x00F5	; byte
_EEi_E_CAS_TimeHoursLength    	EQU     D'1'

_EEi_E_CAS_TimeMinutes	        EQU     0x00F6	; byte
_EEi_E_CAS_TimeMinutesLength    EQU     D'1'
