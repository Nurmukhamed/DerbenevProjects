;--------------------------------------------------------------------
; Hardware serial communication routines for PIC18Fxx20
; Date: 2005-0527
;--------------------------------------------------------------------
#define SERIAL1_BAUD_RATE	D'9600'
#define SERIAL2_BAUD_RATE	D'9600'

; calculate SPBRG value = ((CLOCK/HW_BAUD_RATE)/16)-1
; considering BRGH=1

#define SERIAL1_SPBRG_VALUE	(CLOCK/SERIAL1_BAUD_RATE/D'16'-1)
#define SERIAL2_SPBRG_VALUE	(CLOCK/SERIAL2_BAUD_RATE/D'16'-1)

;--------------------------------------------------------------------
; PBX/DEVICE PORT
InitSerial1:
		BSF	TRISC,_RX1
		BCF	TRISC,_TX1

		MOVLW	SERIAL1_SPBRG_VALUE
		MOVWF	SPBRG1

; enable serial port
		BSF	RCSTA1,SPEN

; enable 8-bit reception
		BCF	RCSTA1,RX9

; enable interrupts if needed
; RC1IE
; $$$

; enable reception
		BCF	RCSTA1,CREN

		RETURN

;--------------------------------------------------------------------
; MODEM PORT
InitSerial2:

		BSF	TRISG,_RX2
		BCF	TRISG,_TX2
		BSF	RCSTA2,SPEN
		RETURN
