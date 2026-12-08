#if PIC16F84
; PIC 16F84
; 0C..4F - register file
#else
; PIC 16C54
; 07..1F - register file
#endif

; Working memory locations to generate series of pseudo-random pulses
#if PIC16F84
Wrk0			SET	0x0C
#else
Wrk0			SET	0x07
#endif

#if PIC16F84
TablePointer		SET	0x0D
#else
TablePointer		SET	0x08
#endif

#if PIC16F84
RAMportA		SET	0x0E
RAMportB		SET	0x0F
#else
RAMportA		SET	0x09
RAMportB		SET	0x0A
#endif

#if PIC16F84
temp			SET	16h	; for local temp use
#else
temp			SET	29h	; for local temp use
#endif


