;--------------------------------------------------------------------
; CY7C109B SRAM Routines
; Date: 2005-0820
;--------------------------------------------------------------------

;--------------------------------------------------------------------
; Used RAM locations:
; SRAM_AddressG		EQU	BASERAM+0x00
; SRAM_AddressH		EQU	BASERAM+0x01
; SRAM_AddressL		EQU	BASERAM+0x02
; SRAM_Data		EQU	BASERAM+0x03

;--------------------------------------------------------------------
SRAM_Init:
; initialize ports
; CS
		BSF	LATC,_NOT_SRAM_CS
		BCF	TRISC,_NOT_SRAM_CS
; WE
		BSF	LATC,_NOT_SRAM_WE
		BCF	TRISC,_NOT_SRAM_WE	; OUT

; OE
		BSF	LATC,_NOT_SRAM_OE
		BCF	TRISC,_NOT_SRAM_OE	; OUT
; A00..A07
		MOVLW	0x00	; OUT
		MOVWF	TRISE
; A08..A15
		MOVLW	0x00	; OUT
		MOVWF	TRISF
; A16
		BCF	TRISC,_SRAM_A16
		BCF	LATC,_SRAM_A16
; D0..D7
		MOVLW	0xFF	; IN
		MOVWF	TRISB
		RETURN

;--------------------------------------------------------------------
; in: SRAM_AddressG, SRAM_AddressH, SRAM_AddressL
; out: SRAM_Data=w
SRAM_Read:
; CS
		BSF	LATC,_NOT_SRAM_CS
		BCF	TRISC,_NOT_SRAM_CS
; WE
		BSF	LATC,_NOT_SRAM_WE
		BCF	TRISC,_NOT_SRAM_WE	; OUT

; OE
		BSF	LATC,_NOT_SRAM_OE
		BCF	TRISC,_NOT_SRAM_OE	; OUT
; A00..A07
		MOVLW	0x00	; OUT
		MOVWF	TRISE
; A08..A15
		MOVLW	0x00	; OUT
		MOVWF	TRISF
; A16
		BCF	TRISC,_SRAM_A16
; D0..D7
		MOVLW	0xFF	; IN
		MOVWF	TRISB
; Set Address bits
; A16
		BCF	LATC,_SRAM_A16
		BTFSC	SRAM_AddressG,0
		BSF	LATC,_SRAM_A16
; A08..A15
		MOVF	SRAM_AddressH,w
		MOVWF	LATF
; A00..A07
		MOVF	SRAM_AddressL,w
		MOVWF	LATE
; Activate CS
		BCF	LATC,_NOT_SRAM_CS
		NOP
; Activate OE
		BCF	LATC,_NOT_SRAM_OE
		NOP
; Read Data
		MOVF	PORTB,w
		MOVWF	SRAM_Data
; Deactivate OE
		BSF	LATC,_NOT_SRAM_OE
		NOP
; Deactivate CS
		BCF	LATC,_NOT_SRAM_CS
; Restore Data
		MOVF	SRAM_Data
		RETURN
;--------------------------------------------------------------------
; $$$
SRAM_Write:
		RETURN

;--------------------------------------------------------------------
IncSRAM_Address:
		INCF	SRAM_AddressL,f
		BNZ	IncSRAM_AddressRet
		INCF	SRAM_AddressH,f
		BNZ	IncSRAM_AddressRet
		INCF	SRAM_AddressG,f
IncSRAM_AddressRet:
		RETURN
