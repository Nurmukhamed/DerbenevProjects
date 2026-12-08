;
;--------------------------------------------------------------------
; for 60 seconds
_MaxFuncValue	EQU	D'600'		; in 100ms intervals

_ActiveTimeInterval0	EQU	D'3000'	; in 100ms intervals
_ActiveTimeInterval0G	EQU	D'0'	;

_OneHour		SET	D'36000'	; in 100ms intervals

_Time1			SET	_OneHour*5
_ActiveTimeInterval1	EQU	_Time1 & 0xFFFF	; in 100ms intervals
_ActiveTimeInterval1G	EQU	_Time1>>D'16' & 0xFF	;

_Time2			SET	_OneHour*7
_ActiveTimeInterval2	EQU	_Time2 & 0xFFFF	; in 100ms intervals
_ActiveTimeInterval2G	EQU	_Time2>>D'16' & 0xFF	;

_Time3			SET	_OneHour*9
_ActiveTimeInterval3	EQU	_Time3 & 0xFFFF	; in 100ms intervals
_ActiveTimeInterval3G	EQU	_Time3>>D'16' & 0xFF	;


