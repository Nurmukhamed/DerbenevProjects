;--------------------------------------------------------------------
;------------------------- Pins descriptions ------------------------

; PORTA
_PA_SEL0                	EQU     0x0     ; Out
_PA_SEL1			EQU     0x1	; Out
_PA_SEL_EN	        	EQU     0x2     ; Out
_PA3_Tank1_LED_LevelOverflow    EQU     0x3     ; Heater and LED
_PA_TempSensor          	EQU     0x4     ; input
_PA5_Tank2_LED_Overflow    	EQU     0x5     ; ???

_Init_A                 	EQU     (1<<_PA_TempSensor)

; PORTB
_PB_LED_SEL1            	EQU     0x0	; out
_PB_LED_SEL2            	EQU     0x1	; out
_PB_LED_SEL_EN          	EQU     0x2	; out
_PB_LED_SEL0            	EQU     0x3	; out
_PB_RG_OUT1             	EQU     0x4	; out
_PB_LV_ICSP             	EQU     0x5     ; ICSP_PGM
_PB_ICSP_CLK            	EQU     0x6     ; ICSP_CLK
_PB_ICSP_DAT            	EQU     0x7     ; ICSP_DAT

_Init_B                 	EQU     0x00

; PORTC
_PC_NotRG_OUT_EN        	EQU     0x0     ; out
_PC_SPEAKER             	EQU     0x1     ; out (PWM)
_PC_STATUS_LED          	EQU     0x2     ; out
_PC_IN_FR               	EQU     0x3     ; in
_PC_SW_FR			EQU     0x4     ; out - select source
_PC_LE            		EQU     0x5     ; out
_PC_TX                  	EQU     0x6     ; out - not used here
_PC_RX                  	EQU     0x7     ; in  - not used here

_Init_C                 	EQU     (1<<_PC_RX)|(1<<_PC_IN_FR)

; PORTD
_PD_LED_SEG_A           	EQU     0x0     ; out
_PD_LED_SEG_B           	EQU     0x1     ; out
_PD_LED_SEG_C           	EQU     0x2     ; out
_PD_LED_SEG_D           	EQU     0x3     ; out
_PD_LED_SEG_E           	EQU     0x4     ; out
_PD_LED_SEG_F           	EQU     0x5     ; out
_PD_LED_SEG_G           	EQU     0x6     ; out
_PD_LED_SEG_H           	EQU     0x7     ; out 

_Init_D                 	EQU     0x00    ; out

; PORTE
; LED_REG
_PE_Heater			EQU     0x0     ; out
_PE_LED_T2_LevelFull    	EQU     0x1     ; out
_PE_LED_T2_LevelMin     	EQU     0x2     ; out
                        	
_Init_E                 	EQU     0x00    ; out
;--------------------------------------------------------------------
