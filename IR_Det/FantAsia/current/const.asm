;--------------------------------------------------------------------
_CycleTime		EQU	D'30'	; Software time unit for Detection
;--------------------------------------------------------------------
; For IR recognition
_HighCountValue	EQU	0x8000	;;0x02B9*D'70'/D'100'	; D'10000'/_CycleTime ; timeout

_ProcessIR_DataError	EQU	0x00

; Start pulse parameters:
; FANTASIA AIR CONDITIONER Remote control

#define	PERCENT_TOLERANCE	D'35'

; 0x00CD +/- nn%
_StartPulseLengthMin	EQU	0x00CD*(D'100'-PERCENT_TOLERANCE)/D'100'
_StartPulseLengthMax	EQU	0x00CD*(D'100'+PERCENT_TOLERANCE)/D'100'

; 0x00EF +/- nn%
_StartPauseLengthMin	EQU	0x00EF*(D'100'-PERCENT_TOLERANCE)/D'100'
_StartPauseLengthMax	EQU	0x00EF*(D'100'+PERCENT_TOLERANCE)/D'100'

; Data pulse parameters:

; 0x20 +/- nn%
_SyncPulseLengthMin	EQU	0x20*(D'100'-PERCENT_TOLERANCE)/D'100'
_SyncPulseLengthMax	EQU	0x20*(D'100'+PERCENT_TOLERANCE)/D'100'

; 0x28 +/- nn%
_ZeroBitPauseLengthMin	EQU	0x28*(D'100'-PERCENT_TOLERANCE)/D'100'
_ZeroBitPauseLengthMax	EQU	0x28*(D'100'+PERCENT_TOLERANCE)/D'100'

; 0x6C +/- nn%
_OneBitPauseLengthMin	EQU	0x6C*(D'100'-PERCENT_TOLERANCE)/D'100'
_OneBitPauseLengthMax	EQU	0x6C*(D'100'+PERCENT_TOLERANCE)/D'100'


