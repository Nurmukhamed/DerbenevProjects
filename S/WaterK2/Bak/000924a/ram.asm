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
SelectedLED		SET	0x0D
#else
SelectedLED		SET	0x08
#endif

#if PIC16F84
RAMportA		SET	0x0E
RAMportB		SET	0x0F
#else
RAMportA		SET	0x09
RAMportB		SET	0x0A
#endif

#if PIC16F84
LEDcounterL		SET	0x10
LEDcounterH		SET	0x11
#else
LEDcounterL		SET	0x0B
LEDcounterH		SET	0x0C
#endif

#if PIC16F84
temp			SET	0x12	; for local temp use
#else
temp			SET	0x0D	; for local temp use
#endif

#if PIC16F84
Counter			SET	0x13	;
#else
Counter			SET	0x0E	;
#endif

#if PIC16F84
DelayVal		SET	0x14	;
#else
DelayVal		SET	0x0F	;
#endif

#if PIC16F84
Stage			SET	0x15	;
#else
Stage			SET	0x10	;
#endif

#if PIC16F84
NumberOfCyclesH		SET	0x16	;
#else
NumberOfCyclesH		SET	0x11	;
#endif

#if PIC16F84
NumberOfCyclesL		SET	0x17	;
#else
NumberOfCyclesL		SET	0x12	;
#endif

#if PIC16F84
Flag			SET	0x18	;
#else
Flag			SET	0x13	;
#endif
_On			EQU	0x0

