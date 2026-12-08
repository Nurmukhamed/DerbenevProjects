#if CLOCK==D'4000000'
; 10000 =83*120+36+2+2
Delay10ms:
			MOVLW	D'83'
			MOVWF	DelayVal01
Delay10ms01:
			MOVLW	D'11'
			MOVWF	DelayVal02
Delay10ms02:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			CLRWDT
			DECFSZ	DelayVal02,f
			GOTO	Delay10ms02
			NOP
			GOTO	$+1
			GOTO	$+1
			DECFSZ	DelayVal01,f
			GOTO	Delay10ms01
; 36
			MOVLW	D'8'
			MOVWF	DelayVal02
Delay10ms03:
			CLRWDT
			DECFSZ	DelayVal02,f
			GOTO	Delay10ms03
			NOP
			GOTO	$+1
			RETURN
#else
	ERROR	"Unsupported clock value
#endif

#if CLOCK==D'4000000'
; 10000 =83*120+36+2+2
IntDelay10ms:
			MOVLW	D'83'
			MOVWF	IntDelayVal01
IntDelay10ms01:
			MOVLW	D'11'
			MOVWF	IntDelayVal02
IntDelay10ms02:
			GOTO	$+1
			GOTO	$+1
			GOTO	$+1
			CLRWDT
			DECFSZ	IntDelayVal02,f
			GOTO	IntDelay10ms02
			NOP
			GOTO	$+1
			GOTO	$+1
			DECFSZ	IntDelayVal01,f
			GOTO	IntDelay10ms01
; 36
			MOVLW	D'8'
			MOVWF	IntDelayVal02
IntDelay10ms03:
			CLRWDT
			DECFSZ	IntDelayVal02,f
			GOTO	IntDelay10ms03
			NOP
			GOTO	$+1
			RETURN
#else
	ERROR	"Unsupported clock value
#endif

