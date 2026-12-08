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

_EEi_E_Level			EQU     0x0003	; byte

;--------------------------------------------------------------------
_EEi_EE_DataPointer	        EQU     0x0010	; to increase EEPROM lifetime
_EEi_EE_T_DataPointer	        EQU     0x0011	; to increase EEPROM lifetime

;--------------------------------------------------------------------
; E_Resource area - do not modify these values
_EEi_WriteCounterRel		EQU	0x0	; relative position
_EEi_E_ProcessNumberRel		EQU	0x1	; relative position
_EEi_E_TimerH_Rel		EQU	0x2	; relative position - Hours done (High)
_EEi_E_TimerL_Rel		EQU	0x3	; relative position - Hours done (Low)

_EEi_DataAreaBegin		EQU	0x0020
_EEi_DataAreaEnd		EQU	0x009F	;0x009F

_DataAreaLengthInBytes		EQU	_EEi_DataAreaEnd+1-_EEi_DataAreaBegin
_DataAreaLengthInBlocks		EQU	_DataAreaLengthInBytes/4

;--------------------------------------------------------------------
; E_Timer status EEPROM Area
; do not modify these values
_EEi_T_WriteCounterRel		EQU	0x0	; relative position
_EEi_T_TimingCounterRel		EQU	0x1	; relative position - timing in _E_TimingUnit=15 min intervals

_EEi_T_DataAreaBegin		EQU	0x00A0
_EEi_T_DataAreaEnd		EQU	0x00DF	;

_T_DataAreaLengthInBytes	EQU	_EEi_T_DataAreaEnd+1-_EEi_T_DataAreaBegin
_T_DataAreaLengthInBlocks	EQU	_T_DataAreaLengthInBytes/2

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

_EEi_MAX_CAS_TIME	        EQU     0x00F5	; word H,L
;_EEi_E_MAX_CAS_TIME_Length    	EQU     D'2'
