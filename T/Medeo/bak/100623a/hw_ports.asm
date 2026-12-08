;--------------------------------------------------------------------
; DD6 input register

_DD6_0_NotStartButton		EQU	0x0	;
_DD6_1_NotManualButton		EQU	0x1	;
_DD6_2_NotHeaterButton		EQU	0x2	;
_DD6_3_NotZ1_Button		EQU	0x3	;
_DD6_4_NotZ2_Button		EQU	0x4	;
_DD6_5_NotHWP_Button		EQU	0x5	;
_DD6_6_NotUsed			EQU	0x6	; not used
_DD6_7_NotUsed			EQU	0x7	; not used

;--------------------------------------------------------------------
; DD8 output register
_DD8_0_Z1 		 	EQU	0x0	; 
_DD8_1_Z2 	 		EQU	0x1	;
_DD8_2_HWP			EQU	0x2	;
_DD8_3_DST_LED_LevelMax		EQU	0x3	;
_DD8_4_DST_LED_LevelFull	EQU	0x4	;
_DD8_5_DST_LED_LevelMin		EQU	0x5	;
_DD8_6_Tank1_LED_LevelFull	EQU	0x6	;
_DD8_7_Tank1_LED_LevelMin	EQU	0x7	;

#if 0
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
#endif
