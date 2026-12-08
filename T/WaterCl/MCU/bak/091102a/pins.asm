;--------------------------------------------------------------------
;------------------------- Pins descriptions ------------------------

; PORTA
_PA_InputPhaseA_Voltage EQU     0x0     ; Analog input
_PA_InputPhaseB_Voltage EQU     0x1	; Analog input
_PA_VREF_MINUS          EQU     0x2     ; Analog input
_PA_VREF_PLUS           EQU     0x3     ; Analog input
_PA_RA4                 EQU     0x4     ; not used here
_PA_InputPhaseC_Voltage EQU     0x5     ; Analog input

_Init_A                 EQU     (1<<_PA_InputPhaseA_Voltage)|(1<<_PA_InputPhaseB_Voltage)|(1<<_PA_VREF_MINUS)|(1<<_PA_VREF_PLUS)|(1<<_PA_InputPhaseC_Voltage)    ; for in

; PORTB
_PB_CSEL2               EQU     0x0	; out
_PB_CSEL1               EQU     0x1	; out
_PB_PCF_INT             EQU     0x2	; in
_PB_EE_SDA              EQU     0x3	; in/out
_PB_EE_SCL              EQU     0x4	; out
_PB_LV_ICSP             EQU     0x5     ; ICSP_PGM
_PB_ICSP_CLK            EQU     0x6     ; ICSP_CLK
_PB_ICSP_DAT            EQU     0x7     ; ICSP_DAT

_Init_B                 EQU     (1<<_PB_PCF_INT)|(1<<_PB_EE_SDA)|(1<<_PB_LV_ICSP)|(1<<_PB_ICSP_CLK)|(1<<_PB_ICSP_DAT)	; for in

; PORTC
_PC_STATUS_LED          EQU     0x0     ; out
_PC_PC1		        EQU     0x1     ; not used == out
_PC_SPEAKER             EQU     0x2     ; out
_PC_PCF_SCL             EQU     0x3     ; out
_PC_PCF_SDA		EQU     0x4     ; in/out
_PC_CSEL0               EQU     0x5     ; out
_PC_TX1                 EQU     0x6     ; out
_PC_RX1                 EQU     0x7     ; in

_Init_C                 EQU     (1<<_PC_PCF_SDA)|(1<<_PC_RX1)

; PORTD
_PD_LED_SEL0            EQU     0x0     ; out
_PD_LED_SEL1            EQU     0x1     ; out
_PD_LED_SEL2            EQU     0x2     ; out
_PD_LED_SEL_EN          EQU     0x3     ; out
_PD_M_RG_EN             EQU     0x4     ; out
_PD_MSEL_EN             EQU     0x5     ; out
_PD_MSEL1               EQU     0x6     ; out
_PD_MSEL0               EQU     0x7     ; out 

_Init_D                 EQU     0x00    ; out

; PORTE
; LED_REG
_PE0                    EQU     0x0     ; out
_PE1                    EQU     0x1     ; out
_PE2                    EQU     0x2     ; out
_PE3                    EQU     0x3     ; out
_PE4                    EQU     0x4     ; out
_PE5                    EQU     0x5     ; out
_PE6                    EQU     0x6     ; out
_PE7                    EQU     0x7     ; out

_Init_E                 EQU     0x00    ; out

; PORTF
; Input data register
_PF0                    EQU     0x0     ; in
_PF1                    EQU     0x1     ; in
_PF2                    EQU     0x2     ; in
_PF3                    EQU     0x3     ; in
_PF4                    EQU     0x4     ; in
_PF5                    EQU     0x5     ; in
_PF6                    EQU     0x6     ; in
_PF7                    EQU     0x7     ; in

_Init_F                 EQU     0xFF    ; in

; PORTG
_PG_LE                  EQU     0x0     ; out
_PG_TX2                 EQU     0x1     ; out
_PG_RX2                 EQU     0x2     ; in
_PG_DC_A1               EQU     0x3     ; out
_PG_DC_A0               EQU     0x4     ; out

_Init_G                 EQU     (1<<_PG_RX2)
;--------------------------------------------------------------------
