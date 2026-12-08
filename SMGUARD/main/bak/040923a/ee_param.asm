; EEPROM parameters

; Type (0x00 = boolean (Y/N), 0x01= byte, 0x02=integer (word),
;  0x03=string (zero-terminated))
; Length (max) of data
; Pointer to EEPROM
#define	TYPE_BOOLEAN	0x00
#define TYPE_BYTE	0x01
#define TYPE_WORD	0x02
#define TYPE_STRING	0x03

; 0x00=internal, 0x01=external
#define EE_INT	0x00
#define EE_EXT	0x01
