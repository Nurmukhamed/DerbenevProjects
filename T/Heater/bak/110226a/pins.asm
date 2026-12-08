;--------------------------------------------------------------------
;------------------------- Pins descriptions ------------------------

; PORTA
_PA0    	        EQU     0x0     ; IN (AN)
_PA1			EQU     0x1	; IN (AN)
_PA2		        EQU     0x2     ; out (not used)
_RA3	                EQU     0x3     ; IN (Vref)
_PA4	                EQU     0x4     ; out (not used)
_PA_STATUS_LED          EQU     0x5     ; out

_Init_A                 EQU     (1<<_PA0)|(1<<_PA1)

; PORTB
_PB_BTN0	        EQU     0x0	; in
_PB_BTN1	        EQU     0x1	; in
_PB_BTN2	        EQU     0x2	; in
_PB_BTN3	        EQU     0x3	; in
_PB_BTN4	        EQU     0x4	; in
_PB_LV_ICSP             EQU     0x5     ; ICSP_PGM
_PB_ICSP_CLK            EQU     0x6     ; ICSP_CLK
_PB_ICSP_DAT            EQU     0x7     ; ICSP_DAT

_Init_B                 EQU     (1<<_PB_BTN0)|(1<<_PB_BTN1)|(1<<_PB_BTN2)|(1<<_PB_BTN3)|(1<<_PB_BTN4)

; PORTC
_PC_Speaker	        EQU     0x0     ; out
_PC_PWM_C1	        EQU     0x1     ; out (PWM)
_PC_PWM_C2	        EQU     0x2     ; out (PWM)
_PC_RC3                 EQU     0x3     ; out/not used
_PC_RC4			EQU     0x4     ; out/not used
_PC_RC5            	EQU     0x5     ; out/not used
_PC_RC6                 EQU     0x6     ; out/not used
_PC_RC7                 EQU     0x7     ; out/not used

_Init_C                 EQU     0x00

; PORTD
_PD_LED_SEG_A           EQU     0x0     ; out
_PD_LED_SEG_B           EQU     0x1     ; out
_PD_LED_SEG_C           EQU     0x2     ; out
_PD_LED_SEG_D           EQU     0x3     ; out
_PD_LED_SEG_E           EQU     0x4     ; out
_PD_LED_SEG_F           EQU     0x5     ; out
_PD_LED_SEG_G           EQU     0x6     ; out
_PD_LED_SEG_H           EQU     0x7     ; out 

_Init_D                 EQU     0x00    ; out

; PORTE
; LED_REG
_PE_LED_SEL0		EQU     0x0     ; out
_PE_LED_SEL1		EQU     0x1     ; out
_PE_LED_SEL2            EQU     0x2     ; out

_Init_E                 EQU     0x00    ; out
;--------------------------------------------------------------------
