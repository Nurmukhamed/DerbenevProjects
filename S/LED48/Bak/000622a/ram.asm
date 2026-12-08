#if PIC16F84
; PIC 16F84
; 0C..4F - register file
#else
; PIC 16C54
; 07..1F - register file
#endif

; Working memory locations
#if PIC16F84
WrkA			SET	0x0C
WrkB			SET	0x0D
#else
WrkA			SET	0x07
WrkB			SET	0x08
#endif

#if PIC16F84
RAMportA		SET	0x0E
RAMportB		SET	0x0F
#else
RAMportA		SET	0x09
RAMportB		SET	0x0A
#endif

#if PIC16F84
DelayValue		SET	0x10
DelayVal		SET	0x11
DelayInt		SET	0x12
#else
DelayValue		SET	0x0B
DelayVal		SET	0x0C
DelayInt		SET	0x0D
#endif

#if PIC16F84
TimeoutG		SET	0x13
TimeoutH		SET	0x14
TimeoutL		SET	0x15
ElapsedTimeG		SET	0x16
ElapsedTimeH		SET	0x17
ElapsedTimeL		SET	0x18
#else
TimeoutG		SET	0x0E
TimeoutH		SET	0x0F
TimeoutL		SET	0x10
ElapsedTimeG		SET	0x11
ElapsedTimeH		SET	0x12
ElapsedTimeL		SET	0x13
#endif

#if PIC16F84
temp			SET	0x19	; for local temp use
#else
temp			SET	0x14	; for local temp use
#endif

#if PIC16F84
Offset			SET	0x1A
#else
Offset			SET	0x15
#endif

#if PIC16F84
EffectNumber		SET	0x1B
#else
EffectNumber		SET	0x16
#endif

#if PIC16F84
WrkR0			SET	0x1C
WrkR1			SET	0x1D
WrkR2			SET	0x1E
WrkR3			SET	0x1F
WrkR4			SET	0x20
WrkR5			SET	0x21
#else
WrkR0			SET	0x17
WrkR1			SET	0x18
WrkR2			SET	0x19
WrkR3			SET	0x1A
WrkR4			SET	0x1B
WrkR5			SET	0x1C
#endif


