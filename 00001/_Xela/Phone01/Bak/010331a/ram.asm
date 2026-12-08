#if PIC16F84
; PIC 16F84
; 0C..4F - register file
#else
; PIC 12C508A
; 07..1F - register file
#endif

#if PIC16F84
RAMportB		SET	0x0C	;
#else
RAM_GPIO		SET	0x07	;
#endif

#if PIC16F84
ElapsedTimeH		SET	0x0D	;
ElapsedTimeL		SET	0x0E	;
#else
ElapsedTimeH		SET	0x08	;
ElapsedTimeL		SET	0x09	;
#endif

#if PIC16F84
TimeoutH		SET	0x0F	;
TimeoutL		SET	0x10	;
#else
TimeoutH		SET	0x0A	;
TimeoutL		SET	0x0B	;
#endif

