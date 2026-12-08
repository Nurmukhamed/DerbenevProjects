
; ---------------------------------- Pins ------------------------------------

;			Описание выводов

	; Port A

LCD_Dat		equ	0	; o
Relay_Pin	equ	1	; o
LCD_Clk		equ	2	; o
Starter_Pin	equ	3	; o
;		equ	4	; i

Init_A		equ	b'00010000'


	; Port B

Sound_Pin 	equ	0	; o
Red_Led 	equ	1	; o
Yellow_Led 	equ	2	; o
Green_Led	equ	3	; o
Net1		equ	4	; i
Net2		equ	5	; i
Gen2		equ	6	; i
Gen1		equ	7	; i

Init_B		equ	b'11110000'	; RB.5, RB.6 (keys) -- blocked


;------------------------- Macros for Pins Control ---------------------------


Green_Led_On	macro
		bcf	Port_B, Green_Led
		endm

Green_Led_Off	macro
		bsf	Port_B, Green_Led
		endm

Yellow_Led_On	macro
		bcf	Port_B, Yellow_Led
		endm

Yellow_Led_Off	macro
		bsf	Port_B, Yellow_Led
		endm

Red_Led_On	macro
		bcf	Port_B, Red_Led
		endm

Red_Led_Off	macro
		bsf	Port_B, Red_Led
		endm

Starter_On	macro
		bsf	Port_A, Starter_Pin
		endm

Starter_Off	macro
		bcf	Port_A, Starter_Pin
		endm

Relay_On	macro
		bsf	Port_A, Relay_Pin
		endm

Relay_Off	macro
		bcf	Port_A, Relay_Pin
		endm

if_Relay_then	macro
		btfsc	Port_A, Relay_Pin
		endm

if_not_Relay_then	macro
		btfss	Port_A, Relay_Pin
		endm


if_Gen1_then		macro
		btfss	Port_B, Gen1
		endm

if_not_Gen1_then	macro
		btfsc	Port_B, Gen1
		endm

if_Gen2_then		macro
		btfss	Port_B, Gen2
		endm

if_not_Gen2_then	macro
		btfsc	Port_B, Gen2
		endm

if_Net1_then		macro
		btfss	Port_B, Net1
		endm

if_not_Net1_then	macro
		btfsc	Port_B, Net1
		endm

if_Net2_then		macro
		btfss	Port_B, Net2
		endm

if_not_Net2_then	macro
		btfsc	Port_B, Net2
		endm


