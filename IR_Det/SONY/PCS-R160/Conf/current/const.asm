;--------------------------------------------------------------------
_CycleTime		EQU	D'30'	; Software time unit for Detection
;--------------------------------------------------------------------
; For IR recognition
_HighCountValue	EQU	D'10000'/_CycleTime ; for 10ms timeout

_ProcessIR_DataError	EQU	0x00


_StartPulseLengthMin	EQU	(D'2700'/_CycleTime)*D'80'/D'100'
_StartPulseLengthMax	EQU	(D'2700'/_CycleTime)*D'120'/D'100'

_ZeroBitPulseLengthMin	EQU	(D'600'/_CycleTime)*D'80'/D'100'
_ZeroBitPulseLengthMax	EQU	(D'600'/_CycleTime)*D'120'/D'100'

_OneBitPulseLengthMin	EQU	(D'1300'/_CycleTime)*D'80'/D'100'
_OneBitPulseLengthMax	EQU	(D'1300'/_CycleTime)*D'120'/D'100'

_PauseIntervalLengthMin	EQU	(D'600'/_CycleTime)*D'80'/D'100'
_PauseIntervalLengthMax	EQU	(D'600'/_CycleTime)*D'120'/D'100'

