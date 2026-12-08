;--------------------------------------------------------------------
; External RAM Buffered routines
; Date: 2006-0608

#if 0
; for testing
; Serial1 RX
#define _ER_SERIAL1_RX_BufferBegin      0x00100
#define _ER_SERIAL1_RX_BufferEnd        0x003FF
#define _ER_SERIAL1_RX_BufferLength     (_ER_SERIAL1_RX_BufferEnd-_ER_SERIAL1_RX_BufferBegin+1)
#endif

#if 0
; for testing
; Serial1 TX
#define _ER_SERIAL1_TX_BufferBegin      0x00400
#define _ER_SERIAL1_TX_BufferEnd        0x004FF
#define _ER_SERIAL1_TX_BufferLength     (_ER_SERIAL1_TX_BufferEnd-_ER_SERIAL1_TX_BufferBegin+1)
#endif

#if 1
; Serial1 RX
#define _ER_SERIAL1_RX_BufferBegin      0x00000
#define _ER_SERIAL1_RX_BufferEnd        (D'32'*D'1024'-1)
#define _ER_SERIAL1_RX_BufferLength     (_ER_SERIAL1_RX_BufferEnd-_ER_SERIAL1_RX_BufferBegin+1)
#endif

; Serial2 RX
#define _ER_SERIAL2_RX_BufferBegin      (D'32'*D'1024')
#define _ER_SERIAL2_RX_BufferEnd        (D'64'*D'1024'-1)
#define _ER_SERIAL2_RX_BufferLength     (_ER_SERIAL2_RX_BufferEnd-_ER_SERIAL2_RX_BufferBegin+1)


#if 1
; Serial1 TX
#define _ER_SERIAL1_TX_BufferBegin      (D'64'*D'1024')
#define _ER_SERIAL1_TX_BufferEnd        (D'74'*D'1024'-1)
#define _ER_SERIAL1_TX_BufferLength     (_ER_SERIAL1_TX_BufferEnd-_ER_SERIAL1_TX_BufferBegin+1)
#endif

; Serial2 TX
#define _ER_SERIAL2_TX_BufferBegin      (D'74'*D'1024')
#define _ER_SERIAL2_TX_BufferEnd        (D'84'*D'1024'-1)
#define _ER_SERIAL2_TX_BufferLength     (_ER_SERIAL1_TX_BufferEnd-_ER_SERIAL1_TX_BufferBegin+1)

; Modem RX
#define _ER_MDM_RX_BufferBegin          (D'84'*D'1024')
#define _ER_MDM_RX_BufferEnd            (D'94'*D'1024'-1)
#define _ER_MDM_RX_BufferLength         (_ER_MDM_RX_BufferEnd-_ER_MDM_RX_BufferBegin+1)

; Modem TX
#define _ER_MDM_TX_BufferBegin          (D'94'*D'1024')
#define _ER_MDM_TX_BufferEnd            (D'104'*D'1024'-1)
#define _ER_MDM_TX_BufferLength         (_ER_MDM_TX_BufferEnd-_ER_MDM_TX_BufferBegin+1)

; Events
#define _ER_EventsBufferBegin           (D'104'*D'1024')
#define _ER_EventsBufferEnd             (D'128'*D'1024'-1)
#define _ER_EventsBufferLength          (_ER_EventsBufferEnd-_ER_EventsBufferBegin+1)

