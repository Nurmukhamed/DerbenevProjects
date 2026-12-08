; PIC 16F84
; 0C..4F - register file

; Working memory locations to generate series of pseudo-random pulses
RAMportA		SET	0x0C
RAMportB		SET	0x0D

OnInterval		SET	0x0E
StartPoint		SET	0x0F
StopPoint		SET	0x10

State			SET	0x11
TimeoutG		SET	0x12
TimeoutH		SET	0x13
TimeoutL		SET	0x14
ElapsedTimeG		SET	0x15
ElapsedTimeH		SET	0x16
ElapsedTimeL		SET	0x17

DelayValue		SET	0x18
DelayVal		SET	0x19
DelayInt		SET	0x1A

temp			SET	0x1B
Offset			SET	0x1C

