;--------------------------------------------------------------------
; DD13 input register

_DD13_7_Ventilation		EQU	0x7	; Состояние вентиляции
_DD13_6_GPHN_Overflow		EQU	0x6	; Перелив ёмкости готового раствора ГПХН
_DD13_5_PumpCurrentSensor	EQU	0x5	; Датчик тока насоса
_DD13_4_FlowSensor		EQU	0x4	; Датчик потока

;--------------------------------------------------------------------
; DD14 input register
_DD14_6_SourceResLevelOverflow 	EQU	0x6
_DD14_5_SourceResLevelMin 	EQU	0x5
_DD14_4_SourceResLevel25p	EQU	0x4
_DD14_3_SourceResLevel50p	EQU	0x3
_DD14_2_SourceResLevel75p	EQU	0x2
_DD14_1_SourceResLevel100p	EQU	0x1

_DD14_7_SourceResDensitySensor	EQU	0x7
