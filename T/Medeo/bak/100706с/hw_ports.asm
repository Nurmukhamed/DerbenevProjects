;--------------------------------------------------------------------
; DD6 input register

;_DD6_0_NotStartButton		EQU	0x0	;
;_DD6_2_NotHeaterButton		EQU	0x1	;
;_DD6_1_NotManualButton		EQU	0x2	;
;_DD6_3_NotZ1_Button		EQU	0x3	;
;_DD6_4_NotZ2_Button		EQU	0x4	;
;_DD6_5_NotHWP_Button		EQU	0x5	;
_DD6_6_SRC_Overflow		EQU	0x6	;
;_DD6_7_SRC_Overflow		EQU	0x7	; not used

;--------------------------------------------------------------------
; DD8 output register
_DD8_0_Z1 		 	EQU	0x0	; 
_DD8_1_Z2 	 		EQU	0x1	;
_DD8_2_HWP			EQU	0x2	;
_DD8_3_SRC_LED_LevelOverflow	EQU	0x3	;
_DD8_4_SRC_LED_LevelFull	EQU	0x4	;
_DD8_5_SRC_LED_LevelMin		EQU	0x5	;
_DD8_6_Tank1_LED_LevelFull	EQU	0x6	;
_DD8_7_Tank1_LED_LevelMin	EQU	0x7	;

;--------------------------------------------------------------------
; DD9 input register
_DD9_0_Tank1_LevelMin	 	EQU	0x0	; 
_DD9_1_Tank1_LevelFull	 	EQU	0x1	;
_DD9_2_Tank1_Overflow		EQU	0x2	;
_DD9_3_Tank2_LevelMin 		EQU	0x3	;
_DD9_4_Tank2_LevelFull		EQU	0x4	;
_DD9_5_Tank2_Overflow		EQU	0x5	;
_DD9_6_SourceLevelMin		EQU	0x6	;
_DD9_7_SourceLevelFull		EQU	0x7	;
