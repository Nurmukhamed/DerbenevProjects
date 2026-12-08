;--------------------------------------------------------------------
; DD13 input register

_DD13_7_Ventilation		EQU	0x7	; Состояние вентиляции
_DD13_6_DestResLevelOverflow	EQU	0x6	; Перелив ёмкости готового раствора ГПХН
_DD13_5_PumpCurrentSensor	EQU	0x5	; Датчик тока насоса
_DD13_4_FlowSensor		EQU	0x4	; Датчик потока

;--------------------------------------------------------------------
; DD14 input register
_DD14_6_SourceResLevelOverflow 	EQU	0x6	; act. LOW
_DD14_5_SourceResLevelMin 	EQU	0x5	; act. LOW
_DD14_4_SourceResLevel25p	EQU	0x4	; act. LOW
_DD14_3_SourceResLevel50p	EQU	0x3	; act. LOW
_DD14_2_SourceResLevel75p	EQU	0x2	; act. LOW
_DD14_1_SourceResLevel100p	EQU	0x1	; act. LOW
_DD14_0_Reserved		EQU	0x1	; not used currently
_DD14_7_SourceResDensitySensor	EQU	0x7

;--------------------------------------------------------------------
; DD15 input register
_DD15_0_DestResLevel13p 	EQU	0x0	; act. LOW
_DD15_1_DestResLevel25p 	EQU	0x1	; act. LOW
_DD15_2_DestResLevel38p 	EQU	0x2	; act. LOW
_DD15_3_DestResLevel50p 	EQU	0x3	; act. LOW
_DD15_4_DestResLevel63p 	EQU	0x4	; act. LOW
_DD15_5_DestResLevel75p 	EQU	0x5	; act. LOW
_DD15_6_DestResLevel88p 	EQU	0x6	; act. LOW
_DD15_7_DestResLevel100p 	EQU	0x7	; act. LOW

;--------------------------------------------------------------------
; DD17 output register
_DD17_7_LED_ManualMode	 	EQU	0x7
_DD17_6_K8_Green	 	EQU	0x6
_DD17_5_K7_Green	 	EQU	0x5
_DD17_4_VentilationOn	 	EQU	0x4
_DD17_3_N2_Green	 	EQU	0x3
_DD17_2_N2_Red		 	EQU	0x2
_DD17_1_K9_Green	 	EQU	0x1
_DD17_0_LED_SourceResOverflow 	EQU	0x0

;--------------------------------------------------------------------
; DD18 output register
_DD18_N1_LED_Red		EQU	0x0
_DD18_N1_Green			EQU	0x1
_DD18_K3_LED_Red		EQU	0x2
_DD18_K3_Green			EQU	0x3
_DD18_K2_LED_Red		EQU	0x4
_DD18_K2_Green			EQU	0x5
_DD18_6_DestResLevelOverflow	EQU	0x6
_DD18_K1_Green			EQU	0x7

;--------------------------------------------------------------------
; DD19 output register
_DD19_0_LED_K7_Red		EQU	0x0
_DD19_1_LED_K8_Red		EQU	0x1
_DD19_2_LED_SourceResLevelMin	EQU	0x2
_DD19_3_LED_SourceResLevel25p	EQU	0x3
_DD19_4_LED_SourceResLevel50p	EQU	0x4
_DD19_5_LED_SourceResLevel75p	EQU	0x5
_DD19_6_LED_SourceResLevel100p	EQU	0x6
_DD19_7_NotUsed			EQU	0x7

;--------------------------------------------------------------------
; DD20 output register
; Destination Reservoir Levels
_DD20_0_DestResLevel13p 	EQU	0x0	; 
_DD20_1_DestResLevel25p 	EQU	0x1	; 
_DD20_2_DestResLevel38p 	EQU	0x2	; 
_DD20_3_DestResLevel50p 	EQU	0x3	; 
_DD20_4_DestResLevel63p 	EQU	0x4	; 
_DD20_5_DestResLevel75p 	EQU	0x5	; 
_DD20_6_DestResLevel88p 	EQU	0x6	; 
_DD20_7_DestResLevel100p 	EQU	0x7	; 
