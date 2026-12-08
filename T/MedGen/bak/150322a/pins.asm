;--------------------------------------------------------------------
;------------------------- Pins descriptions ------------------------

; PORTA
_PA_RA0 	        EQU     0x0     ; in (ACD port)
_PA_RA1			EQU     0x1	; in (ADC port)
_PA_RA2		        EQU     0x2     ; Out
_PA_RA3                 EQU     0x3     ; not used/out
_PA_RA4                 EQU     0x4     ; not used/out
_PA_AMP_On              EQU     0x5     ; out

_Init_A                 EQU     (1<<_PA_RA0)|(1<<_PA_RA1)

; PORTB
_PB_ENCODER_A           EQU     0x0	; in
_PB_ENCODER_B           EQU     0x1	; in
_PB_ENCODER_BTN         EQU     0x2	; in
_PB_MCP_SCL	  	EQU     0x3	; out
_PB_SQW		        EQU     0x4	; in	(Do not Modify this bit - it is IOC0 interrupt on change)
_PB_LV_ICSP             EQU     0x5     ; ICSP_PGM
_PB_ICSP_CLK            EQU     0x6     ; ICSP_CLK
_PB_ICSP_DAT            EQU     0x7     ; ICSP_DAT

_Init_B                 EQU     (1<<_PB_ENCODER_A)|(1<<_PB_ENCODER_B)|(1<<_PB_ENCODER_BTN)|(1<<_PB_SQW)

; PORTC
_PC_MCP_CS	        EQU     0x0     ; out
_PC_SPEAKER             EQU     0x1     ; out (PWM)
_PC_STATUS_LED          EQU     0x2     ; out
_PC_DS_SCL              EQU     0x3     ; out    /RTC - HW specific, do not move to other bit locations
_PC_DS_SDA		EQU     0x4     ; in/out /RTC - HW specific, do not move to other bit locations
_PC_StartStopButton     EQU     0x5     ; in
_PC_RG_LE               EQU     0x6     ; out
_PC_PC7                 EQU     0x7     ; not used/out

;_Init_C                 EQU     (1<<_PC_StartStopButton)|(1<<_PC_DS_SDA)|(1<<_PC_DS_SCL) ; SCL and SDA both must be inputs for HW I2C
_Init_C                 EQU     (1<<_PC_StartStopButton)

; PORTD
_LCD_DATA_PORT		EQU	PORTD
_PD_LCD_DB0             EQU     0x0     ; out
_PD_LCD_DB1             EQU     0x1     ; out
_PD_LCD_DB2             EQU     0x2     ; out
_PD_LCD_DB3             EQU     0x3     ; out
_PD_LCD_DB4             EQU     0x4     ; out
_PD_LCD_DB5             EQU     0x5     ; out
_PD_LCD_DB6             EQU     0x6     ; out
_PD_LCD_DB7             EQU     0x7     ; out 

_Init_D                 EQU     0x00    ; out

; PORTE
; LED_REG
_PE_LCD_RS              EQU     0x0     ; out
_PE_LCD_RD_WR           EQU     0x1     ; out
_PE_LCD_E               EQU     0x2     ; out

_Init_E                 EQU     0x00    ; out
;--------------------------------------------------------------------
