;--------------------------------------------------------------------
_CycleTime		EQU	D'30'	; Software time unit for Detection
;--------------------------------------------------------------------
; For IR recognition
_HighCountValue	EQU	0x02B9*D'70'/D'100'	; D'10000'/_CycleTime ; timeout

_ProcessIR_DataError	EQU	0x00

; Start pulse parameters:
; SAMSUNG AIR CONDITIONER Remote control

#define	PERCENT_TOLERANCE	D'35'

; 0x009D +/- nn%
_StartPulseLengthMin	EQU	0x009D*(D'100'-PERCENT_TOLERANCE)/D'100'
_StartPulseLengthMax	EQU	0x009D*(D'100'+PERCENT_TOLERANCE)/D'100'

; 0x008E +/- nn%
_StartPauseLengthMin	EQU	0x008E*(D'100'-PERCENT_TOLERANCE)/D'100'
_StartPauseLengthMax	EQU	0x008E*(D'100'+PERCENT_TOLERANCE)/D'100'

; Data pulse parameters:

; 0x19 +/- nn%
_SyncPulseLengthMin	EQU	0x19*(D'100'-PERCENT_TOLERANCE)/D'100'
_SyncPulseLengthMax	EQU	0x19*(D'100'+PERCENT_TOLERANCE)/D'100'

; 0x0D +/- nn%
_ZeroBitPauseLengthMin	EQU	0x0D*(D'100'-PERCENT_TOLERANCE)/D'100'
_ZeroBitPauseLengthMax	EQU	0x0D*(D'100'+PERCENT_TOLERANCE)/D'100'

; 0x33 +/- nn%
_OneBitPauseLengthMin	EQU	0x33*(D'100'-PERCENT_TOLERANCE)/D'100'
_OneBitPauseLengthMax	EQU	0x33*(D'100'+PERCENT_TOLERANCE)/D'100'


