;--------------------------------------------------------------------
;------------------------- Pins descriptions ------------------------

; PORTA
_PA_AN0                 EQU     0x0     ; in AN0
_PA_AN1			EQU     0x1	; in AN1
_PA_AN2		        EQU     0x2     ; in == analog GND
_PA_AN3                 EQU     0x3     ; in == Vref = 2.5V
_PA_AN4                 EQU     0x4     ; not used/out
_PA_AN5                 EQU     0x5     ; in AN2

_Init_A                 EQU     (1<<_PA_AN0)|(1<<_PA_AN1)|(1<<_PA_AN2)|(1<<_PA_AN3)|(1<<_PA_AN5)

; PORTB
_PB_D4		        EQU     0x0	; in
_PB_D3		        EQU     0x1	; out
_PB_D2		        EQU     0x2	; out
_PB_LED_SEL1            EQU     0x3	; out
_PB_LED_SEL0            EQU     0x4	; out
;_PB_LV_ICSP             EQU     0x5     ; ICSP_PGM
_PB_GenLED		EQU     0x5	; blue LED
;_PB_ICSP_CLK            EQU     0x6     ; ICSP_CLK
_PB_InverterLED		EQU     0x6
_PB_ManualLED		EQU	0x7	; PB_ICSP_DAT

_Init_B                 EQU     (1<<_PB_D4)

; PORTC
_PC_K3                  EQU     0x0     ; out
_PC_K2                  EQU     0x1     ; out
_PC_K4                  EQU     0x2     ; out
_PC_LED_LineA           EQU     0x3     ; out
_PC_LED_LineB		EQU     0x4     ; out
_PC_LED_LineC          	EQU     0x5     ; out
_PC_TX                  EQU     0x6     ; out
_PC_RX                  EQU     0x7     ; in

_Init_C                 EQU     (1<<_PC_RX)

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
_PE_K1			EQU     0x0     ; out
_PE_K5	                EQU     0x1     ; out
_PE_Button0             EQU     0x2     ; in

_Init_E                 EQU     (1<<_PE_Button0)
;--------------------------------------------------------------------
