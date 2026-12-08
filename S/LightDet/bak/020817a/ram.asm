#if PIC16F628
; PIC 16F84
; 20..7F - register file
#else
; PIC 12C508A
; 07..1F - register file
#endif

#if PIC16F628
BASERAM		SET	0x20	;
#else
BASERAM		SET	0x07	;
#endif

#if PIC16F628
RAMportB		SET	BASERAM+0x00	;
#else
RAM_GPIO		SET	BASERAM+0x00	;
#endif

temp			SET	BASERAM+0x01
Mode			SET	BASERAM+0x02

TimeoutG		SET	BASERAM+0x03
TimeoutH		SET	BASERAM+0x04
TimeoutL		SET	BASERAM+0x05

ElapsedTimeG		SET	BASERAM+0x06
ElapsedTimeH		SET	BASERAM+0x07
ElapsedTimeL		SET	BASERAM+0x08

FuncValueH		SET	BASERAM+0x09
FuncValueL		SET	BASERAM+0x0A

Flag			SET	BASERAM+0x0B
_FuncResult		EQU	0x0
_SensorStatus		EQU	0x1

