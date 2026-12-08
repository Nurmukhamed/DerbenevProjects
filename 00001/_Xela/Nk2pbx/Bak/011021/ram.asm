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
temp			SET	0x0D	; for local temp use
#else
temp			SET	0x08	; for local temp use
#endif

#if PIC16F84
FlashCounterL		SET	0x0E
FlashCounterH		SET	0x0F
#else
FlashCounterL		SET	0x09
FlashCounterH		SET	0x0A
#endif

