;--------------------------------------------------------------------
; External RAM Buffered routines
; Date: 2006-0608

; Serial1 RX
#define	_ER_SERIAL1_RX_BufferBegin	EQU	0x00000
#define	_ER_SERIAL1_RX_BufferEnd	EQU	(D'32'*D'1024'-1)
#define	_ER_SERIAL1_RX_BufferLength	EQU	(_ER_SERIAL1_RX_BufferEnd-_ER_SERIAL1_RX_BufferBegin+1)

; Serial2 RX
#define	_ER_SERIAL2_RX_BufferBegin	EQU	(D'32'*D'1024')
#define	_ER_SERIAL2_RX_BufferEnd	EQU	(D'64'*D'1024'-1)
#define	_ER_SERIAL2_RX_BufferLength	EQU	(_ER_SERIAL2_RX_BufferEnd-_ER_SERIAL2_RX_BufferBegin+1)

; Serial1 TX
#define	_ER_SERIAL1_TX_BufferBegin	EQU	(D'64'*D'1024')
#define	_ER_SERIAL1_TX_BufferEnd	EQU	(D'74'*D'1024'-1)
#define	_ER_SERIAL1_TX_BufferLength	EQU	(_ER_SERIAL1_TX_BufferEnd-_ER_SERIAL1_TX_BufferBegin+1)

; Serial2 TX
#define	_ER_SERIAL2_TX_BufferBegin	EQU	(D'74'*D'1024')
#define	_ER_SERIAL2_TX_BufferEnd	EQU	(D'84'*D'1024'-1)
#define	_ER_SERIAL2_TX_BufferLength	EQU	(_ER_SERIAL1_TX_BufferEnd-_ER_SERIAL1_TX_BufferBegin+1)

; Modem RX
#define	_ER_MDM_RX_BufferBegin		EQU	(D'84'*D'1024')
#define	_ER_MDM_RX_BufferEnd		EQU	(D'94'*D'1024'-1)
#define	_ER_MDM_RX_BufferLength		EQU	(_ER_MDM_RX_BufferEnd-_ER_MDM_RX_BufferBegin+1)

; Modem TX
#define	_ER_MDM_TX_BufferBegin		EQU	(D'94'*D'1024')
#define	_ER_MDM_TX_BufferEnd		EQU	(D'104'*D'1024'-1)
#define	_ER_MDM_TX_BufferLength		EQU	(_ER_MDM_TX_BufferEnd-_ER_MDM_TX_BufferBegin+1)

; Events
#define	_ER_EventsBufferBegin		EQU	(D'104'*D'1024')
#define	_ER_EventsBufferEnd		EQU	(D'128'*D'1024'-1)
#define _ER_EventsBufferLength		EQU	(_ER_EventsBufferEnd-_ER_EventsBufferBegin+1)

