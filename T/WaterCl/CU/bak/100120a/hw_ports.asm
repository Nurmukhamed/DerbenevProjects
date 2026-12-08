;--------------------------------------------------------------------
; DD7 input register

_DD7_0_NotStartButton		EQU	0x0	;
_DD7_1_NotStopButton		EQU	0x1	;
_DD7_2_NotManualButton		EQU	0x2	;
_DD7_3_NotK6_Button		EQU	0x3	;
_DD7_4_NotK5_Button		EQU	0x4	;
_DD7_5_NotK4_Button		EQU	0x5	;
_DD7_6_NotUsed			EQU	0x6	; not used
_DD7_7_NotUsed			EQU	0x7	; not used

;--------------------------------------------------------------------
; DD8 input register
_DD8_0_VentilationStatus 	EQU	0x0	; 
_DD8_1_DstReservoirOverflow 	EQU	0x1	;
_DD8_2_ProductQualitySensor	EQU	0x2	;
_DD8_3_E_LowerLevel 		EQU	0x3	;
_DD8_4_E_SaltLevel		EQU	0x4	;
_DD8_5_E_UpperLevel		EQU	0x5	;
_DD8_6_E_Overflow		EQU	0x6	;
_DD8_7_Reserved			EQU	0x7	;

;--------------------------------------------------------------------
; DD6 output register
_DD6_0_K4_Green		 	EQU	0x0	; 
_DD6_1_K5_Green	 		EQU	0x1	;
_DD6_2_K6_Green			EQU	0x2	;
_DD6_3_LED_LevelMin 		EQU	0x3	;
_DD6_4_LED_LevelSalt		EQU	0x4	;
_DD6_5_LED_LevelMax		EQU	0x5	;
_DD6_6_K6_Red			EQU	0x6	;
;_DD6_7_LED_Work			EQU	0x7	;	???
