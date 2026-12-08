#if PIC16F84
; PIC 16F84
; 0C..4F - register file
#else
#endif

#if PIC16F84
RAMportA		SET	0x0C	;
#else
#endif

#if PIC16F84
RAMportB		SET	0x0D	;
#else
#endif

#if PIC16F84
temp			SET	0x0E	; for local temp use
#else
#endif

#if PIC16F84
Flag			SET	0x0F	;
#else
#endif

#if PIC16F84
KeepW			SET	0x10	;
#else
#endif

#if PIC16F84
DelayVal00		SET	0x11	;
DelayVal01		SET	0x12	;
EE_AddressL		SET	0x13
EE_DataL		SET	0x14
EE_Command		SET	0x15
ByteCounter		SET	0x16
Flag			SET	0x17
#else
#endif
; Flag bits:
_Success		SET	0x0


#if PIC16F84
EE_Buffer		SET	0x30	;
#else
#endif

