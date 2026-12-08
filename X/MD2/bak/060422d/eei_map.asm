;--------------------------------------------------------------------
; Internal EEPROM configuration parameters
; Date: 2005-0828
;--------------------------------------------------------------------
#if PIC_TYPE==PIC18F6722
; 0x0000..0x03FF
#endif
;--------------------------------------------------------------------
_EEi_ChecksumValue              EQU     0x5AA5

_EEi_Checksum                   EQU     0x0000  ; word
_EEi_LastError                  EQU     0x0002
_EEi_LAST_ERROR                 EQU     _EEi_LastError

_PasswordLength                 EQU     0x07+1  ; 7 chars +0x00 for EOL
_EEi_SYSTEM_PASSWORD            EQU     0x0008
_EEi_SITE_ID                    EQU     0x0010  ; 47+1 chars
_EEi_SITE_ID_Length             EQU     D'47'

_EEi_CONFIG_PASSWORD            EQU     0x0040
_EEi_MODEM_INIT_STRING          EQU     0x0050  ; 32 chars
_EEi_DIALOUT_STRING             EQU     0x0070  ; 32 chars
_EEi_PASSWORD_TO_SEB            EQU     0x0090  ; up to 15 chars
_EEi_PASSWORD_FROM_SEB          EQU     0x00A0  ; up to 15 chars

_EEi_PORT_RESPONSE1             EQU     0x00C0  ; byte
_EEi_PORT_RESPONSE2             EQU     0x00C1  ; byte
_EEi_DIALOUT_RETRIES            EQU     0x00C2  ; byte
_EEi_COM1_NAME                  EQU     0x00D0
_EEi_COM2_NAME                  EQU     0x00E0
_EEi_COM1_MODE                  EQU     0x00C3
_EEi_COM2_MODE                  EQU     0x00C4
_EEi_COM1_RESPONSE              EQU     0x00C5  ; byte
_EEi_COM2_RESPONSE              EQU     0x00C6  ; byte
_EEi_HOST_MODE                  EQU     0x00C7

_EEi_SERIAL_NUMBER_Length       EQU     D'15'
_EEi_SERIAL_NUMBER              EQU     0x00D0  ; 15 chars

_EEi_SERIAL1_BAUDRATE           EQU     0x00E0  ; string - 7 chars
_EEi_SERIAL2_BAUDRATE           EQU     0x00E8  ; string - 7 chars

_EEi_SERIAL1_SPBRG              EQU     0x00F0  ; byte
_EEi_SERIAL2_SPBRG              EQU     0x00F1  ; byte

_EEi_UpdateX_Flag               EQU     0x00F2  ; byte

_EEi_SENSOR_ID01                EQU     0x0100
_EEi_SENSOR_ID02                EQU     0x0110
_EEi_SENSOR_ID03                EQU     0x0120
_EEi_SENSOR_ID04                EQU     0x0130
_EEi_SENSOR_ID05                EQU     0x0140
_EEi_SENSOR_ID06                EQU     0x0150
_EEi_SENSOR_ID07                EQU     0x0160
_EEi_SENSOR_ID08                        EQU     0x0170
_EEi_SENSOR_ID09                        EQU     0x0180
_EEi_SENSOR_ID10                        EQU     0x0190
_EEi_SENSOR_ID11                        EQU     0x01A0
_EEi_SENSOR_ID12                        EQU     0x01B0
_EEi_SENSOR_ID13                        EQU     0x01C0
_EEi_SENSOR_ID14                        EQU     0x01D0
_EEi_SENSOR_ID15                        EQU     0x01E0
_EEi_SENSOR_ID16                        EQU     0x01F0

_EEi_SENSOR_ID17                        EQU     0x0200
_EEi_SENSOR_ID18                        EQU     0x0210
_EEi_SENSOR_ID19                        EQU     0x0220
_EEi_SENSOR_ID20                        EQU     0x0230
_EEi_SENSOR_ID21                        EQU     0x0240
_EEi_SENSOR_ID22                        EQU     0x0250
_EEi_SENSOR_ID23                        EQU     0x0260
_EEi_SENSOR_ID24                        EQU     0x0270
_EEi_SENSOR_ID25                        EQU     0x0280
_EEi_SENSOR_ID26                        EQU     0x0290
_EEi_SENSOR_ID27                        EQU     0x02A0
_EEi_SENSOR_ID28                        EQU     0x02B0
_EEi_SENSOR_ID29                        EQU     0x02C0
_EEi_SENSOR_ID30                        EQU     0x02D0
_EEi_SENSOR_ID31                        EQU     0x02E0
_EEi_SENSOR_ID32                        EQU     0x02F0

_EEi_SENSOR_RESPONSE01          EQU     0x0300
_EEi_SENSOR_RESPONSE02          EQU     0x0301
_EEi_SENSOR_RESPONSE03          EQU     0x0302
_EEi_SENSOR_RESPONSE04          EQU     0x0303
_EEi_SENSOR_RESPONSE05          EQU     0x0304
_EEi_SENSOR_RESPONSE06          EQU     0x0305
_EEi_SENSOR_RESPONSE07          EQU     0x0306
_EEi_SENSOR_RESPONSE08          EQU     0x0307
_EEi_SENSOR_RESPONSE09          EQU     0x0308
_EEi_SENSOR_RESPONSE10          EQU     0x0309
_EEi_SENSOR_RESPONSE11          EQU     0x030A
_EEi_SENSOR_RESPONSE12          EQU     0x030B
_EEi_SENSOR_RESPONSE13          EQU     0x030C
_EEi_SENSOR_RESPONSE14          EQU     0x030D
_EEi_SENSOR_RESPONSE15          EQU     0x030E
_EEi_SENSOR_RESPONSE16          EQU     0x030F
_EEi_SENSOR_RESPONSE17          EQU     0x0310
_EEi_SENSOR_RESPONSE18          EQU     0x0311
_EEi_SENSOR_RESPONSE19          EQU     0x0312
_EEi_SENSOR_RESPONSE20          EQU     0x0313
_EEi_SENSOR_RESPONSE21          EQU     0x0314
_EEi_SENSOR_RESPONSE22          EQU     0x0315
_EEi_SENSOR_RESPONSE23          EQU     0x0316
_EEi_SENSOR_RESPONSE24          EQU     0x0317
_EEi_SENSOR_RESPONSE25          EQU     0x0318
_EEi_SENSOR_RESPONSE26          EQU     0x0319
_EEi_SENSOR_RESPONSE27          EQU     0x031A
_EEi_SENSOR_RESPONSE28          EQU     0x031B
_EEi_SENSOR_RESPONSE29          EQU     0x031C
_EEi_SENSOR_RESPONSE30          EQU     0x031D
_EEi_SENSOR_RESPONSE31          EQU     0x031E
_EEi_SENSOR_RESPONSE32          EQU     0x031F

